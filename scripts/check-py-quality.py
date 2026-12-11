#!/usr/bin/env python3
"""Verify 100.00% Python documentation coverage and bytecode syntax compilation.

Scans every Python source file under ``scripts/`` and ``tests/python/`` using the
standard-library ``ast`` module to enforce 100.00% docstring coverage across:
  - ``module``: module-level docstring on every ``.py`` file
  - ``class``: docstring on every ``class`` definition
  - ``function``: docstring on every ``def`` / ``async def`` function and method
  - ``arg``: every non-``self``/``cls`` parameter documented in the docstring
"""

from __future__ import annotations

import argparse
import ast
import dataclasses
import enum
import pathlib
import py_compile
import re
import sys
from collections.abc import Sequence


class PyQualityErrorCode(enum.IntEnum):
    """Single unified error enum for Python documentation and syntax verification."""

    OK = 0
    SYNTAX_ERROR = 1
    MISSING_MODULE_DOC = 2
    MISSING_CLASS_DOC = 3
    MISSING_FUNCTION_DOC = 4
    MISSING_ARG_DOC = 5
    IO_ERROR = 6


@dataclasses.dataclass(frozen=True)
class PyQualityViolation:
    """Structured violation emitted when Python doc or syntax checks fail.

    Attributes:
        code: Canonical ``PyQualityErrorCode`` variant.
        path: Repository-relative path string.
        line: 1-based line number.
        message: Diagnostic explanation.

    """

    code: PyQualityErrorCode
    path: str
    line: int
    message: str

    def render(self) -> str:
        """Format the violation as a deterministic single-line error message.

        Returns:
            Formatted diagnostic string.

        """
        return f"[PY-DOC:{self.code.name}] {self.path}:{self.line}: {self.message}"


def default_repo_root() -> pathlib.Path:
    """Return the repository root directory containing ``scripts/``.

    Returns:
        Absolute ``pathlib.Path`` of the repository root.

    """
    return pathlib.Path(__file__).resolve().parent.parent


def collect_python_files(
    root: pathlib.Path, explicit: Sequence[str]
) -> list[pathlib.Path]:
    """Collect sorted repository-relative Python files to inspect.

    Args:
        root: Repository root directory.
        explicit: Optional explicit CLI paths (defaults to ``scripts`` and ``tests/python``).

    Returns:
        Sorted list of repository-relative ``.py`` paths.

    """
    resolved_root = root.resolve()
    targets = list(explicit) if explicit else ["scripts", "tests/python"]
    found: list[pathlib.Path] = []
    for item in targets:
        cand = pathlib.Path(item)
        abs_p = (
            cand.resolve() if cand.is_absolute() else (resolved_root / cand).resolve()
        )
        if abs_p.is_file() and abs_p.suffix == ".py":
            found.append(abs_p.relative_to(resolved_root))
        elif abs_p.is_dir():
            for child in sorted(abs_p.rglob("*.py")):
                if "__pycache__" not in child.parts:
                    found.append(child.resolve().relative_to(resolved_root))
    return sorted(set(found))


def extract_function_params(node: ast.AST) -> list[str]:
    """Extract parameter names requiring documentation from a function AST node.

    Args:
        node: ``ast.FunctionDef`` or ``ast.AsyncFunctionDef`` node.

    Returns:
        Ordered list of parameter identifiers excluding ``self`` and ``cls``.

    """
    assert isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef))
    raw_args: list[ast.arg] = (
        list(node.args.posonlyargs) + list(node.args.args) + list(node.args.kwonlyargs)
    )
    if node.args.vararg is not None:
        raw_args.append(node.args.vararg)
    if node.args.kwarg is not None:
        raw_args.append(node.args.kwarg)
    return [a.arg for a in raw_args if a.arg not in ("self", "cls")]


def param_is_documented(docstring: str, param_name: str) -> bool:
    """Check whether ``param_name`` is documented inside ``docstring``.

    Args:
        docstring: Non-empty function/method docstring text.
        param_name: Parameter identifier to locate.

    Returns:
        ``True`` if ``param_name`` is referenced as a documented parameter.

    """
    escaped = re.escape(param_name)
    patterns = (
        rf"(?m)^[ \t]*\*{{0,2}}{escaped}[ \t]*(?:\([^)]*\))?[ \t]*:",
        rf":param[ \t]+{escaped}\b",
        rf"@param(?:\[[a-z,]+\])?[ \t]+{escaped}\b",
        rf"``{escaped}``",
        rf"`{escaped}`",
    )
    return any(re.search(pat, docstring) is not None for pat in patterns)


def audit_python_file(
    root: pathlib.Path,
    rel_path: pathlib.Path,
    totals: dict[str, int],
    covered: dict[str, int],
) -> list[PyQualityViolation]:
    """Audit a single Python source file for syntax and 100% docstring coverage.

    Args:
        root: Repository root directory.
        rel_path: Repository-relative path to the ``.py`` file.
        totals: Mutable counter dictionary tracking total items per metric.
        covered: Mutable counter dictionary tracking covered items per metric.

    Returns:
        List of ``PyQualityViolation`` records (empty when 100% compliant).

    """
    abs_path = root / rel_path
    rel_str = rel_path.as_posix()
    violations: list[PyQualityViolation] = []

    try:
        source = abs_path.read_text(encoding="utf-8")
    except OSError as exc:
        return [
            PyQualityViolation(
                code=PyQualityErrorCode.IO_ERROR,
                path=rel_str,
                line=1,
                message=f"unable to read file ({exc})",
            )
        ]

    try:
        py_compile.compile(str(abs_path), doraise=True)
        tree = ast.parse(source, filename=rel_str)
    except (py_compile.PyCompileError, SyntaxError) as exc:
        return [
            PyQualityViolation(
                code=PyQualityErrorCode.SYNTAX_ERROR,
                path=rel_str,
                line=1,
                message=f"Python syntax error ({exc})",
            )
        ]

    totals["module"] += 1
    mod_doc = ast.get_docstring(tree)
    if mod_doc and mod_doc.strip():
        covered["module"] += 1
    else:
        violations.append(
            PyQualityViolation(
                code=PyQualityErrorCode.MISSING_MODULE_DOC,
                path=rel_str,
                line=1,
                message="missing module docstring",
            )
        )

    for node in ast.walk(tree):
        if isinstance(node, ast.ClassDef):
            totals["class"] += 1
            cls_doc = ast.get_docstring(node)
            if cls_doc and cls_doc.strip():
                covered["class"] += 1
            else:
                violations.append(
                    PyQualityViolation(
                        code=PyQualityErrorCode.MISSING_CLASS_DOC,
                        path=rel_str,
                        line=node.lineno,
                        message=f"undocumented class '{node.name}'",
                    )
                )
        elif isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
            totals["function"] += 1
            fn_doc = ast.get_docstring(node)
            if fn_doc and fn_doc.strip():
                covered["function"] += 1
            else:
                violations.append(
                    PyQualityViolation(
                        code=PyQualityErrorCode.MISSING_FUNCTION_DOC,
                        path=rel_str,
                        line=node.lineno,
                        message=f"undocumented function '{node.name}'",
                    )
                )
            for param in extract_function_params(node):
                totals["arg"] += 1
                if fn_doc and param_is_documented(fn_doc, param):
                    covered["arg"] += 1
                else:
                    violations.append(
                        PyQualityViolation(
                            code=PyQualityErrorCode.MISSING_ARG_DOC,
                            path=rel_str,
                            line=node.lineno,
                            message=f"undocumented parameter '{param}' in '{node.name}'",
                        )
                    )

    return violations


def run_audit(
    explicit_paths: Sequence[str], root: pathlib.Path | None = None
) -> tuple[PyQualityErrorCode, list[PyQualityViolation]]:
    """Run syntax and 100% docstring coverage checks across discovered Python files.

    Args:
        explicit_paths: Optional explicit file or directory paths.
        root: Optional repository root override.

    Returns:
        Tuple of ``(status_code, violations)``.

    """
    eff_root = default_repo_root() if root is None else root.resolve()
    files = collect_python_files(eff_root, explicit_paths)
    totals = {"module": 0, "class": 0, "function": 0, "arg": 0}
    covered = {"module": 0, "class": 0, "function": 0, "arg": 0}
    violations: list[PyQualityViolation] = []

    for rel_path in files:
        violations.extend(audit_python_file(eff_root, rel_path, totals, covered))

    for metric in ("module", "class", "function", "arg"):
        tot = totals[metric]
        cov = covered[metric]
        pct = 100.0 if tot == 0 else (100.0 * cov / tot)
        print(f"[PY-DOC] {metric:8s}: {cov:4d}/{tot:4d} ({pct:6.2f}%)")

    if violations:
        for violation in violations:
            print(violation.render(), file=sys.stderr)
        return violations[0].code, violations

    print(f"[PY-DOC] PASS: 100.00% Python doc coverage across {len(files)} file(s).")
    return PyQualityErrorCode.OK, []


def parse_args(argv: Sequence[str]) -> argparse.Namespace:
    """Parse CLI arguments for ``check-py-quality.py``.

    Args:
        argv: Command-line argument sequence excluding ``sys.argv[0]``.

    Returns:
        Parsed ``argparse.Namespace`` containing ``paths``.

    """
    parser = argparse.ArgumentParser(
        description="Verify 100%% Python docstring coverage and syntax compilation."
    )
    parser.add_argument(
        "paths",
        nargs="*",
        help="Optional Python file or directory paths to inspect.",
    )
    return parser.parse_args(list(argv))


def main(argv: Sequence[str] | None = None) -> int:
    """CLI entry point returning ``0`` on 100% compliance or ``1`` on failure.

    Args:
        argv: Optional CLI argument sequence override.

    Returns:
        Exit status code (``0`` on pass, ``1`` on violation).

    """
    args = parse_args(sys.argv[1:] if argv is None else argv)
    code, _ = run_audit(args.paths)
    return 0 if code == PyQualityErrorCode.OK else 1


if __name__ == "__main__":  # pragma: no cover
    sys.exit(main())
