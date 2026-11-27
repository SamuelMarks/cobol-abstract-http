#!/usr/bin/env python3
"""Deterministic multi-language code formatter and verifier for cobol-abstract-http.

Supports two modes modeled after ``cargo fmt`` and ``cargo fmt --check``:
  - ``--fix`` (default when omitted): formats C89 (via ``clang-format``), 10-dialect
    COBOL (Fixed/Dual 72-column and Free-format), Makefile, Markdown, JSON, Python,
    Shell, YAML, CMake, and configuration files in-place.
  - ``--check``: verifies canonical formatting, UTF-8 encoding, LF line endings,
    TAB rules, JSON syntax, and COBOL column limits without mutating files.
"""

from __future__ import annotations

import argparse
import dataclasses
import enum
import json
import pathlib
import shutil
import subprocess
import sys
from collections.abc import Sequence

LF = "\n"
CR = "\r"
CRLF = "\r\n"
TAB = "\t"
NUL = b"\x00"

IGNORED_DIRS = frozenset(
    {
        ".git",
        "bin",
        "lib",
        "cov",
        "build",
        "dist",
        "stage",
        "release-assets",
        "docs",
        "__pycache__",
        ".pytest_cache",
        ".ruff_cache",
        ".pre-commit-cache",
    }
)

C_SUFFIXES = frozenset({".c", ".h"})
COBOL_SUFFIXES = frozenset({".cbl", ".cob", ".cpy", ".CBL", ".COB", ".CPY"})
MAKEFILE_NAMES = frozenset({"Makefile", "GNUmakefile", "makefile"})
MARKDOWN_SUFFIXES = frozenset({".md", ".markdown"})
FOUR_SPACE_SUFFIXES = frozenset({".py", ".sh", ".bash", ".zsh"})

BINARY_SUFFIXES = frozenset(
    {
        ".a",
        ".o",
        ".obj",
        ".lo",
        ".so",
        ".dylib",
        ".dll",
        ".exe",
        ".lib",
        ".exp",
        ".pdb",
        ".ilk",
        ".gcno",
        ".gcda",
        ".gcov",
        ".profraw",
        ".profdata",
        ".tar",
        ".gz",
        ".tgz",
        ".bz2",
        ".xz",
        ".zst",
        ".zip",
        ".7z",
        ".png",
        ".jpg",
        ".jpeg",
        ".gif",
        ".webp",
        ".ico",
        ".pdf",
    }
)


class FormatErrorCode(enum.IntEnum):
    """Single unified error enum for formatting and verification operations."""

    OK = 0
    UNFORMATTED_FILE = 1
    INVALID_UTF8 = 2
    INVALID_JSON = 3
    COBOL_COLUMN_OVERFLOW = 4
    CLANG_FORMAT_FAILED = 5
    IO_FAILURE = 6


@dataclasses.dataclass(frozen=True)
class FormatDiagnostic:
    """Structured diagnostic produced by the formatter or verifier.

    Attributes:
        code: Canonical ``FormatErrorCode`` variant.
        path: Repository-relative file path string.
        line: 1-based line number (``0`` when file-scoped).
        detail: Human-readable diagnostic message.

    """

    code: FormatErrorCode
    path: str
    line: int
    detail: str

    def render(self) -> str:
        """Render the diagnostic as a deterministic single-line error string.

        Returns:
            Formatted error text suitable for ``stderr`` output.

        """
        loc = f"{self.path}:{self.line}" if self.line > 0 else self.path
        return f"[{self.code.name}] {loc}: {self.detail}"


def default_repo_root() -> pathlib.Path:
    """Return the repository root directory containing ``scripts/format-code.py``.

    Returns:
        Absolute ``pathlib.Path`` pointing to the repository root.

    """
    return pathlib.Path(__file__).resolve().parent.parent


def is_ignored_rel_path(rel_path: pathlib.Path) -> bool:
    """Determine whether a repository-relative path resides in an ignored directory.

    Args:
        rel_path: Repository-relative ``pathlib.Path`` to inspect.

    Returns:
        ``True`` if the path should be skipped during formatting, else ``False``.

    """
    if not rel_path.parts:
        return True
    top = rel_path.parts[0]
    if top.startswith(("build-", "build_")):
        return True
    return any(part in IGNORED_DIRS for part in rel_path.parts)


def is_makefile_path(rel_path: pathlib.Path) -> bool:
    """Determine whether ``rel_path`` is a Makefile requiring literal recipe TABs.

    Args:
        rel_path: Repository-relative file path.

    Returns:
        ``True`` if ``rel_path`` is a Makefile or ``.mk`` include, else ``False``.

    """
    return rel_path.name in MAKEFILE_NAMES or rel_path.suffix == ".mk"


def discover_files(
    root: pathlib.Path, explicit: Sequence[str], use_git: bool = True
) -> list[pathlib.Path]:
    """Discover sorted repository-relative source files to format or verify.

    Args:
        root: Repository root directory.
        explicit: Optional sequence of explicit CLI file or directory paths.
        use_git: Whether to query ``git ls-files`` when ``explicit`` is empty.

    Returns:
        Sorted list of unique repository-relative file paths.

    """
    resolved_root = root.resolve()
    if explicit:
        selected: list[pathlib.Path] = []
        for raw in explicit:
            candidate = pathlib.Path(raw)
            abs_p = (
                candidate.resolve()
                if candidate.is_absolute()
                else (resolved_root / candidate).resolve()
            )
            try:
                rel = abs_p.relative_to(resolved_root)
            except ValueError:
                continue
            if abs_p.is_file():
                if (
                    not is_ignored_rel_path(rel)
                    and rel.suffix.lower() not in BINARY_SUFFIXES
                ):
                    selected.append(rel)
            elif abs_p.is_dir():
                for child in abs_p.rglob("*"):
                    if not child.is_file():
                        continue
                    crel = child.resolve().relative_to(resolved_root)
                    if (
                        not is_ignored_rel_path(crel)
                        and crel.suffix.lower() not in BINARY_SUFFIXES
                    ):
                        selected.append(crel)
        return sorted(set(selected))

    if use_git:
        try:
            proc = subprocess.run(
                ["git", "ls-files", "-z", "--cached", "--others", "--exclude-standard"],
                cwd=str(resolved_root),
                capture_output=True,
                check=False,
            )
            if proc.returncode == 0 and proc.stdout:
                git_rels: list[pathlib.Path] = []
                for chunk in proc.stdout.split(NUL):
                    if not chunk:
                        continue
                    rel = pathlib.Path(chunk.decode("utf-8"))
                    if is_ignored_rel_path(rel):
                        continue
                    if rel.suffix.lower() in BINARY_SUFFIXES:
                        continue
                    if (resolved_root / rel).is_file():
                        git_rels.append(rel)
                if git_rels:
                    return sorted(set(git_rels))
        except OSError:
            pass

    fallback: list[pathlib.Path] = []
    for path in resolved_root.rglob("*"):
        if not path.is_file():
            continue
        rel = path.relative_to(resolved_root)
        if is_ignored_rel_path(rel):
            continue
        if rel.suffix.lower() in BINARY_SUFFIXES:
            continue
        fallback.append(rel)
    return sorted(set(fallback))


def normalize_newlines(text: str) -> str:
    r"""Normalize CRLF and standalone CR line endings to POSIX LF.

    Args:
        text: Input string with arbitrary line endings.

    Returns:
        String containing exclusively LF (``\n``) line separators.

    """
    return text.replace(CRLF, LF).replace(CR, LF)


def finalize_eof(lines: Sequence[str]) -> str:
    r"""Join lines with LF, strip trailing blank lines, and ensure one EOF LF.

    Args:
        lines: Sequence of normalized lines without trailing newline characters.

    Returns:
        Canonical text ending with a single ``\n`` (or ``""`` if empty).

    """
    trimmed = list(lines)
    while trimmed and trimmed[-1] == "":
        trimmed.pop()
    if not trimmed:
        return ""
    return LF.join(trimmed) + LF


def is_free_format_cobol(rel_path: pathlib.Path, norm_text: str) -> bool:
    """Detect whether a COBOL source or copybook uses ISO Free Format.

    Args:
        rel_path: Repository-relative COBOL path.
        norm_text: LF-normalized source text.

    Returns:
        ``True`` if the file uses ISO Free Format, ``False`` for Fixed/Dual format.

    """
    for line in norm_text.split(LF):
        stripped = line.strip()
        if not stripped:
            continue
        if stripped.upper().startswith(">>SOURCE FORMAT IS FREE"):
            return True
        break
    posix = rel_path.as_posix()
    return (
        "/cobol20" in posix
        or posix.startswith("generated/")
        and rel_path.suffix.lower() == ".cbl"
    )


def cobol_column_limit(rel_path: pathlib.Path, is_free: bool) -> int:
    """Determine the maximum allowed line width for a COBOL source file.

    Args:
        rel_path: Repository-relative COBOL path.
        is_free: Whether the file uses ISO Free Format.

    Returns:
        Maximum permitted character column count per line.

    """
    if not is_free:
        return 72
    if rel_path.parts and rel_path.parts[0] == "generated":
        return 255
    return 100


def format_cobol_text(
    rel_path: pathlib.Path, text: str
) -> tuple[str, list[FormatDiagnostic]]:
    """Format COBOL source/copybook text and validate dialect column bounds.

    Args:
        rel_path: Repository-relative COBOL file path.
        text: Decoded UTF-8 COBOL text.

    Returns:
        Tuple of ``(formatted_text, diagnostics)``.

    """
    norm = normalize_newlines(text)
    is_free = is_free_format_cobol(rel_path, norm)
    limit = cobol_column_limit(rel_path, is_free)
    out_lines = [line.expandtabs(4).rstrip(" ") for line in norm.split(LF)]
    formatted = finalize_eof(out_lines)
    diags: list[FormatDiagnostic] = []
    for lineno, line in enumerate(formatted.splitlines(), 1):
        if len(line) > limit:
            diags.append(
                FormatDiagnostic(
                    code=FormatErrorCode.COBOL_COLUMN_OVERFLOW,
                    path=rel_path.as_posix(),
                    line=lineno,
                    detail=f"COBOL line length {len(line)} exceeds {limit}-column limit",
                )
            )
    return formatted, diags


def format_c_text(
    root: pathlib.Path,
    rel_path: pathlib.Path,
    text: str,
    clang_format_bin: str | None,
) -> tuple[str | None, list[FormatDiagnostic]]:
    """Format C89 source or header text using ``clang-format`` when available.

    Args:
        root: Repository root directory containing ``.clang-format``.
        rel_path: Repository-relative C/header file path.
        text: Decoded UTF-8 C source text.
        clang_format_bin: Resolved path to ``clang-format`` executable, or ``None``.

    Returns:
        Tuple of ``(formatted_text_or_none, diagnostics)``.

    """
    norm = finalize_eof(
        [line.expandtabs(2).rstrip(" ") for line in normalize_newlines(text).split(LF)]
    )
    if not clang_format_bin or norm == "":
        return norm, []

    abs_target = root / rel_path
    proc = subprocess.run(
        [clang_format_bin, "--style=file", f"--assume-filename={abs_target}"],
        cwd=str(root),
        input=norm,
        capture_output=True,
        text=True,
        check=False,
    )
    if proc.returncode != 0:
        err_msg = proc.stderr.strip() or "clang-format exited with non-zero status"
        return None, [
            FormatDiagnostic(
                code=FormatErrorCode.CLANG_FORMAT_FAILED,
                path=rel_path.as_posix(),
                line=0,
                detail=err_msg,
            )
        ]
    return normalize_newlines(proc.stdout), []


def format_makefile_text(text: str) -> str:
    """Format Makefile content while preserving leading recipe TAB characters.

    Args:
        text: Decoded UTF-8 Makefile text.

    Returns:
        Canonical Makefile string.

    """
    norm = normalize_newlines(text)
    return finalize_eof([line.rstrip(" " + TAB) for line in norm.split(LF)])


def format_markdown_text(text: str) -> str:
    """Format Markdown content while preserving intentional two-space line breaks.

    Args:
        text: Decoded UTF-8 Markdown text.

    Returns:
        Canonical Markdown string.

    """
    norm = normalize_newlines(text)
    out_lines: list[str] = []
    for raw_line in norm.split(LF):
        expanded = raw_line.expandtabs(2)
        core = expanded.rstrip(" ")
        trailing = len(expanded) - len(core)
        if core and trailing == 2:
            out_lines.append(core + "  ")
        else:
            out_lines.append(core)
    return finalize_eof(out_lines)


def format_generic_text(text: str, tab_width: int) -> str:
    """Normalize LF line endings, expand TABs, strip trailing spaces, and fix EOF.

    Args:
        text: Decoded UTF-8 source text.
        tab_width: Space count per expanded TAB character.

    Returns:
        Canonical normalized text.

    """
    norm = normalize_newlines(text)
    return finalize_eof(
        [line.expandtabs(tab_width).rstrip(" ") for line in norm.split(LF)]
    )


def compute_formatted_bytes(
    root: pathlib.Path,
    rel_path: pathlib.Path,
    raw_bytes: bytes,
    clang_format_bin: str | None,
) -> tuple[bytes | None, list[FormatDiagnostic]]:
    """Compute canonical formatted bytes for ``rel_path`` and collect diagnostics.

    Args:
        root: Repository root directory.
        rel_path: Repository-relative file path.
        raw_bytes: Raw bytes read from disk.
        clang_format_bin: Optional path to ``clang-format`` binary.

    Returns:
        Tuple of ``(formatted_bytes_or_none, diagnostics)``.

    """
    try:
        text = raw_bytes.decode("utf-8")
    except UnicodeDecodeError:
        return None, [
            FormatDiagnostic(
                code=FormatErrorCode.INVALID_UTF8,
                path=rel_path.as_posix(),
                line=0,
                detail="invalid UTF-8 byte sequence",
            )
        ]

    if rel_path.suffix in C_SUFFIXES:
        c_out, c_diags = format_c_text(root, rel_path, text, clang_format_bin)
        if c_out is None:
            return None, c_diags
        return c_out.encode("utf-8"), c_diags

    if rel_path.suffix in COBOL_SUFFIXES:
        cob_out, cob_diags = format_cobol_text(rel_path, text)
        if rel_path.parts and rel_path.parts[0] == "generated":
            return raw_bytes, cob_diags
        return cob_out.encode("utf-8"), cob_diags

    if rel_path.suffix == ".json":
        try:
            parsed = json.loads(text)
        except ValueError as exc:
            return None, [
                FormatDiagnostic(
                    code=FormatErrorCode.INVALID_JSON,
                    path=rel_path.as_posix(),
                    line=0,
                    detail=f"invalid JSON ({exc})",
                )
            ]
        formatted_json = json.dumps(parsed, indent=2, ensure_ascii=False) + LF
        return formatted_json.encode("utf-8"), []

    if is_makefile_path(rel_path):
        return format_makefile_text(text).encode("utf-8"), []

    if rel_path.suffix in MARKDOWN_SUFFIXES:
        return format_markdown_text(text).encode("utf-8"), []

    tab_size = 4 if rel_path.suffix in FOUR_SPACE_SUFFIXES else 2
    return format_generic_text(text, tab_size).encode("utf-8"), []


def run_formatter(
    mode_fix: bool,
    explicit_files: Sequence[str],
    root: pathlib.Path | None = None,
    clang_format_bin: str | None = "AUTO",
    use_git: bool = True,
) -> tuple[FormatErrorCode, list[FormatDiagnostic]]:
    """Execute ``--fix`` or ``--check`` across target files in ``root``.

    Args:
        mode_fix: ``True`` to rewrite unformatted files in-place, ``False`` to check.
        explicit_files: Optional explicit file/directory arguments.
        root: Repository root override (defaults to ``default_repo_root()``).
        clang_format_bin: ``"AUTO"`` to discover ``clang-format`` on ``PATH``,
            explicit path string, or ``None`` to disable ``clang-format``.
        use_git: Whether to use ``git ls-files`` when ``explicit_files`` is empty.

    Returns:
        Tuple of ``(overall_error_code, diagnostics)``.

    """
    eff_root = default_repo_root() if root is None else root.resolve()
    resolved_cf = (
        shutil.which("clang-format") if clang_format_bin == "AUTO" else clang_format_bin
    )
    files = discover_files(eff_root, explicit_files, use_git=use_git)

    diagnostics: list[FormatDiagnostic] = []
    modified_count = 0

    for rel_path in files:
        abs_path = eff_root / rel_path
        try:
            raw_bytes = abs_path.read_bytes()
        except OSError as exc:
            diagnostics.append(
                FormatDiagnostic(
                    code=FormatErrorCode.IO_FAILURE,
                    path=rel_path.as_posix(),
                    line=0,
                    detail=f"unable to read file ({exc})",
                )
            )
            continue

        formatted_bytes, file_diags = compute_formatted_bytes(
            eff_root, rel_path, raw_bytes, resolved_cf
        )
        diagnostics.extend(file_diags)
        if formatted_bytes is None:
            continue

        if formatted_bytes != raw_bytes:
            if mode_fix:
                try:
                    abs_path.write_bytes(formatted_bytes)
                    modified_count += 1
                    print(f"[FMT-FIX] Formatted {rel_path.as_posix()}")
                except OSError as exc:
                    diagnostics.append(
                        FormatDiagnostic(
                            code=FormatErrorCode.IO_FAILURE,
                            path=rel_path.as_posix(),
                            line=0,
                            detail=f"unable to write file ({exc})",
                        )
                    )
            else:
                diagnostics.append(
                    FormatDiagnostic(
                        code=FormatErrorCode.UNFORMATTED_FILE,
                        path=rel_path.as_posix(),
                        line=0,
                        detail="file is not formatted (run `make fmt`)",
                    )
                )

    if diagnostics:
        for diag in diagnostics:
            print(f"ERROR: {diag.render()}", file=sys.stderr)
        return diagnostics[0].code, diagnostics

    if mode_fix:
        print(
            f"[OK] Format fix complete ({modified_count} updated, {len(files)} inspected)."
        )
    else:
        print(f"[OK] Format check passed across {len(files)} file(s).")
    return FormatErrorCode.OK, []


def parse_args(argv: Sequence[str]) -> argparse.Namespace:
    """Parse CLI arguments for ``format-code.py``.

    Args:
        argv: Command-line argument list excluding ``sys.argv[0]``.

    Returns:
        Parsed ``argparse.Namespace`` with ``fix``, ``check``, and ``files``.

    """
    parser = argparse.ArgumentParser(
        description="Auto-format (--fix) or verify formatting (--check) for cobol-abstract-http."
    )
    group = parser.add_mutually_exclusive_group(required=False)
    group.add_argument(
        "--fix",
        action="store_true",
        help="Automatically format files in-place (default when --check is omitted).",
    )
    group.add_argument(
        "--check",
        action="store_true",
        help="Verify formatting without modifying files; exit non-zero on drift.",
    )
    parser.add_argument(
        "files",
        nargs="*",
        help="Optional explicit file or directory paths (defaults to all repo files).",
    )
    return parser.parse_args(list(argv))


def main(argv: Sequence[str] | None = None) -> int:
    """CLI entry point returning ``0`` on success or non-zero on failure.

    Args:
        argv: Optional CLI argument list override for programmatic testing.

    Returns:
        Process exit status (``0`` for ``FormatErrorCode.OK``, ``1`` on failure).

    """
    args = parse_args(sys.argv[1:] if argv is None else argv)
    mode_fix = not args.check
    code, _ = run_formatter(mode_fix=mode_fix, explicit_files=args.files)
    return 0 if code == FormatErrorCode.OK else 1


if __name__ == "__main__":  # pragma: no cover
    sys.exit(main())
