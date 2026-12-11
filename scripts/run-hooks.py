#!/usr/bin/env python3
"""Cross-platform pre-commit stage dispatcher for cobol-abstract-http.

Executes repository verification hooks portably across Linux, macOS, and Windows:
  - ``cobc-syntax``: verify ``c_abstract_http.cpy`` and ``cobol-abstract-http.cpy``
    compile cleanly under both Fixed (``-Wcolumn-overflow``) and Free GnuCOBOL
  - ``regen-ffi-check``: verify deterministic ``cdd-c`` FFI artifacts in ``generated/``
  - ``build``: configure and build CMake static/shared SDK, CLI tools, and tests
  - ``lint``: enforce C89 ``libclang`` enum returns, 100% C89/COBOL/Python docs,
    COBOL strong typing, and COBOL zero-panic / 72-column lint
  - ``doc-check``: verify 100% C89, COBOL, and Python documentation coverage
  - ``type-check``: verify COBOL handle tags, strong typedefs, and ``CAH-ERROR``
  - ``test``: run CTest suites and 100% branch-coverage Python script unit tests
  - ``coverage``: enforce 100.00% C89 and COBOL function, line, and branch coverage
  - ``shields``: recompute and update live 100.00% README coverage badges
  - ``sync-abi``: adapt ``generated/`` COBOL `long` fields on LLP64 Windows hosts
"""

from __future__ import annotations

import argparse
import ctypes
import enum
import importlib.util
import os
import pathlib
import shutil
import subprocess
import sys
import tempfile
from collections.abc import Sequence


class HookStageError(enum.IntEnum):
    """Single unified error enum for cross-platform pre-commit hook execution."""

    OK = 0
    COBC_SYNTAX_ERROR = 1
    FFI_DRIFT = 2
    BUILD_FAILED = 3
    LINT_FAILED = 4
    TEST_FAILED = 5
    COVERAGE_FAILED = 6
    SHIELDS_FAILED = 7


VALID_STAGES = (
    "cobc-syntax",
    "regen-ffi-check",
    "build",
    "lint",
    "doc-check",
    "type-check",
    "test",
    "coverage",
    "shields",
    "sync-abi",
)


def default_repo_root() -> pathlib.Path:
    """Return the absolute root directory of ``cobol-abstract-http``.

    Returns:
        Resolved repository root ``pathlib.Path``.

    """
    return pathlib.Path(__file__).resolve().parent.parent


def sanitized_env(is_windows: bool | None = None) -> dict[str, str]:
    """Return a copy of ``os.environ`` without git index overrides set by pre-commit.

    Args:
        is_windows: Optional platform override for testing Windows ``COB_CONFIG_DIR``
            resolution on POSIX hosts.

    Returns:
        Clean environment dictionary safe for nested ``git`` and ``cmake`` calls.

    """
    win = (os.name == "nt") if is_windows is None else is_windows
    env = dict(os.environ)
    for key in ("GIT_DIR", "GIT_INDEX_FILE", "GIT_WORK_TREE", "GIT_OBJECT_DIRECTORY"):
        env.pop(key, None)
    if win and "COB_CONFIG_DIR" not in env:
        cobc = shutil.which("cobc")
        if cobc:
            prefix = os.path.dirname(os.path.dirname(os.path.abspath(cobc)))
            cfg = os.path.join(prefix, "share", "gnucobol", "config")
            if os.path.isfile(os.path.join(cfg, "default.conf")):
                env["COB_CONFIG_DIR"] = cfg
    return env


def exec_step(
    cmd: Sequence[str], cwd: pathlib.Path, env: dict[str, str] | None = None
) -> int:
    """Run a child command streaming output and returning its exit code.

    Args:
        cmd: Command argv sequence.
        cwd: Working directory for command execution.
        env: Optional environment dictionary override.

    Returns:
        Subprocess exit code (``0`` on success).

    """
    proc = subprocess.run(
        list(cmd),
        cwd=str(cwd),
        env=sanitized_env() if env is None else env,
        check=False,
    )
    return proc.returncode


def sync_cobol_manifest(root: pathlib.Path) -> None:
    """Synchronize ``config/cobol-sources.lst`` across all COBOL source trees.

    Args:
        root: Repository root directory.

    """
    entries: list[str] = []
    for sub in ("include", "generated", "src", "tools", "tests"):
        base = root / sub
        if not base.is_dir():
            continue
        for item in base.rglob("*"):
            if item.is_file() and item.suffix in {".cbl", ".cob", ".cpy"}:
                entries.append(item.relative_to(root).as_posix())
    entries.sort()
    cfg_dir = root / "config"
    cfg_dir.mkdir(parents=True, exist_ok=True)
    lst_file = cfg_dir / "cobol-sources.lst"
    desired = "\n".join(entries) + ("\n" if entries else "")
    if not lst_file.is_file() or lst_file.read_text(encoding="utf-8") != desired:
        lst_file.write_text(desired, encoding="utf-8")


def resolve_tool_binary(root: pathlib.Path, build_dir: pathlib.Path, name: str) -> str:
    """Locate a compiled COBOL CLI verifier binary in ``build/bin`` or ``bin``.

    Args:
        root: Repository root directory.
        build_dir: Active CMake build directory.
        name: Base executable name (e.g. ``cah-doc-check``).

    Returns:
        Path string to the executable binary.

    """
    suffix = ".exe" if os.name == "nt" else ""
    for candidate in (
        build_dir / "bin" / f"{name}{suffix}",
        root / "bin" / f"{name}{suffix}",
    ):
        if candidate.is_file():
            return str(candidate)
    return str(build_dir / "bin" / f"{name}{suffix}")


def stage_cobc_syntax(root: pathlib.Path) -> HookStageError:
    """Verify master and generated copybooks under Fixed and Free GnuCOBOL modes.

    Args:
        root: Repository root directory.

    Returns:
        ``HookStageError.OK`` on clean compile, else ``COBC_SYNTAX_ERROR``.

    """
    cobc = shutil.which("cobc")
    if not cobc:
        print("ERROR: cobc executable not found on PATH", file=sys.stderr)
        return HookStageError.COBC_SYNTAX_ERROR

    program = (
        "       IDENTIFICATION DIVISION.\n"
        "       PROGRAM-ID. FXCHK.\n"
        "       DATA DIVISION.\n"
        "       WORKING-STORAGE SECTION.\n"
        '       COPY "c_abstract_http.cpy".\n'
        '       COPY "cobol-abstract-http.cpy".\n'
        "       PROCEDURE DIVISION.\n"
        "       MAIN-P.\n"
        "           GOBACK.\n"
        "       END PROGRAM FXCHK.\n"
    )
    with tempfile.TemporaryDirectory() as tmp:
        src = pathlib.Path(tmp) / "fixed_chk.cbl"
        src.write_text(program, encoding="utf-8")
        for mode_flags in (["--fixed", "-Wcolumn-overflow"], ["--free"]):
            rc = exec_step(
                [
                    cobc,
                    "-fsyntax-only",
                    *mode_flags,
                    "-Wall",
                    "-Wextra",
                    "-Werror",
                    "-I",
                    str(root / "include"),
                    "-I",
                    str(root / "generated"),
                    str(src),
                ],
                cwd=root,
            )
            if rc != 0:
                return HookStageError.COBC_SYNTAX_ERROR
    print("[COBC-SYNTAX] OK (Fixed & Free copybooks clean).")
    return HookStageError.OK


def stage_regen_ffi_check(
    root: pathlib.Path, is_windows: bool | None = None
) -> HookStageError:
    """Verify deterministic ``cdd-c`` FFI generation when upstream binary exists.

    Args:
        root: Repository root directory.
        is_windows: Optional override for Windows LLP64 host detection.

    Returns:
        ``HookStageError.OK`` when deterministic or skipped cleanly, else ``FFI_DRIFT``.

    """
    win = (os.name == "nt") if is_windows is None else is_windows
    suffix = ".exe" if win else ""
    cdd_bin = pathlib.Path(
        os.environ.get(
            "CDD_C_BIN", str(root.parent / "cdd-c" / "bin" / f"cdd-c{suffix}")
        )
    )
    cah_inc = (
        pathlib.Path(
            os.environ.get(
                "C_ABSTRACT_HTTP_SOURCE_DIR", str(root.parent / "c-abstract-http")
            )
        )
        / "include"
        / "c_abstract_http"
    )
    bash_bin = shutil.which("bash")
    if win or not cdd_bin.is_file() or not cah_inc.is_dir() or not bash_bin:
        print(
            "[REGEN-FFI] Upstream cdd-c binary not staged or LLP64 host; skipping regen diff."
        )
        return HookStageError.OK

    if exec_step([bash_bin, "scripts/regen-ffi.sh"], cwd=root) != 0:
        return HookStageError.FFI_DRIFT
    if (root / ".git").is_dir():
        if exec_step(["git", "diff", "--exit-code", "generated/"], cwd=root) != 0:
            return HookStageError.FFI_DRIFT
    return HookStageError.OK


def stage_build(root: pathlib.Path, build_dir: pathlib.Path) -> HookStageError:
    """Configure and build CMake static/shared libraries, CLI tools, and tests.

    Args:
        root: Repository root directory.
        build_dir: Target CMake build directory.

    Returns:
        ``HookStageError.OK`` on clean build, else ``BUILD_FAILED``.

    """
    sync_cobol_manifest(root)
    cmake = shutil.which("cmake")
    if not cmake:
        print("ERROR: cmake executable not found on PATH", file=sys.stderr)
        return HookStageError.BUILD_FAILED

    cfg_cmd = [
        cmake,
        "-S",
        str(root),
        "-B",
        str(build_dir),
        "-DCOBOL_ABSTRACT_HTTP_BUILD_TESTING=ON",
        "-DCOBOL_ABSTRACT_HTTP_BUILD_CLI_TOOLS=ON",
        "-DCOBOL_ABSTRACT_HTTP_STRICT_LINT=ON",
    ]
    if exec_step(cfg_cmd, cwd=root) != 0:
        return HookStageError.BUILD_FAILED
    if exec_step([cmake, "--build", str(build_dir), "--parallel", "4"], cwd=root) != 0:
        return HookStageError.BUILD_FAILED
    return HookStageError.OK


def stage_lint(root: pathlib.Path, build_dir: pathlib.Path) -> HookStageError:
    """Execute C89 enum-return, C89/COBOL/Python 100% docs, strong-type, and lint gates.

    Args:
        root: Repository root directory.
        build_dir: CMake build directory containing ``compile_commands.json`` and ``bin/``.

    Returns:
        ``HookStageError.OK`` when all gates pass, else ``LINT_FAILED``.

    """
    sync_cobol_manifest(root)
    if not (build_dir / "compile_commands.json").is_file():
        if stage_build(root, build_dir) != HookStageError.OK:
            return HookStageError.LINT_FAILED

    cdd_c_dir = pathlib.Path(
        os.environ.get("CDD_C_SOURCE_DIR", str(root.parent / "cdd-c"))
    )
    enum_script = cdd_c_dir / "scripts" / "check_enum_returns_clang.py"
    if enum_script.is_file() and importlib.util.find_spec("clang") is not None:
        if (
            exec_step(
                [
                    sys.executable,
                    str(enum_script),
                    "-p",
                    str(build_dir),
                    "src/ffi",
                    "include",
                    "tools",
                ],
                cwd=root,
            )
            != 0
        ):
            return HookStageError.LINT_FAILED

    if shutil.which("doxygen"):
        if exec_step([sys.executable, "scripts/check-c-docs.py"], cwd=root) != 0:
            return HookStageError.LINT_FAILED

    if exec_step([sys.executable, "scripts/check-py-quality.py"], cwd=root) != 0:
        return HookStageError.LINT_FAILED

    for tool_name in ("cah-doc-check", "cah-type-check", "cah-lint"):
        exe = resolve_tool_binary(root, build_dir, tool_name)
        if exec_step([exe], cwd=root) != 0:
            return HookStageError.LINT_FAILED

    return HookStageError.OK


def stage_test(root: pathlib.Path, build_dir: pathlib.Path) -> HookStageError:
    """Run CTest suites and enforce 100% line & branch coverage on Python scripts.

    Args:
        root: Repository root directory.
        build_dir: CMake build directory containing compiled test targets.

    Returns:
        ``HookStageError.OK`` when all suites pass, else ``TEST_FAILED``.

    """
    if not (build_dir / "CTestTestfile.cmake").is_file():
        if stage_build(root, build_dir) != HookStageError.OK:
            return HookStageError.TEST_FAILED

    ctest = shutil.which("ctest")
    if not ctest:
        print("ERROR: ctest executable not found on PATH", file=sys.stderr)
        return HookStageError.TEST_FAILED

    if (
        exec_step(
            [ctest, "--test-dir", str(build_dir), "--output-on-failure", "-j", "4"],
            cwd=root,
        )
        != 0
    ):
        return HookStageError.TEST_FAILED

    if (
        importlib.util.find_spec("coverage") is not None
        and os.environ.get("CAH_SKIP_NESTED_PYCOV") != "1"
    ):
        with tempfile.TemporaryDirectory() as tmp_cov:
            env = sanitized_env()
            env["COVERAGE_FILE"] = str(pathlib.Path(tmp_cov) / ".coverage")
            env["CAH_SKIP_NESTED_PYCOV"] = "1"
            cov_targets = (
                "*/scripts/check-c-docs.py,"
                "*/scripts/format-code.py,"
                "*/scripts/check-py-quality.py,"
                "*/scripts/run-hooks.py,"
                "*/scripts/update-readme-shields.py,"
                "scripts/check-c-docs.py,"
                "scripts/format-code.py,"
                "scripts/check-py-quality.py,"
                "scripts/run-hooks.py,"
                "scripts/update-readme-shields.py"
            )
            if (
                exec_step(
                    [
                        sys.executable,
                        "-m",
                        "coverage",
                        "run",
                        "--branch",
                        "--source=scripts",
                        "-m",
                        "unittest",
                        "discover",
                        "-s",
                        "tests/python",
                        "-p",
                        "test_*.py",
                    ],
                    cwd=root,
                    env=env,
                )
                != 0
            ):
                return HookStageError.TEST_FAILED
            if (
                exec_step(
                    [
                        sys.executable,
                        "-m",
                        "coverage",
                        "report",
                        f"--include={cov_targets}",
                        "--fail-under=100",
                        "--show-missing",
                    ],
                    cwd=root,
                    env=env,
                )
                != 0
            ):
                return HookStageError.TEST_FAILED

    return HookStageError.OK


def stage_doc_check(root: pathlib.Path, build_dir: pathlib.Path) -> HookStageError:
    """Verify 100.00% C89, COBOL, and Python documentation coverage.

    Args:
        root: Repository root directory.
        build_dir: CMake build directory containing ``cah-doc-check``.

    Returns:
        ``HookStageError.OK`` when all doc checks pass, else ``LINT_FAILED``.

    """
    sync_cobol_manifest(root)
    if not (build_dir / "compile_commands.json").is_file():
        if stage_build(root, build_dir) != HookStageError.OK:
            return HookStageError.LINT_FAILED
    if shutil.which("doxygen"):
        if exec_step([sys.executable, "scripts/check-c-docs.py"], cwd=root) != 0:
            return HookStageError.LINT_FAILED
    if exec_step([sys.executable, "scripts/check-py-quality.py"], cwd=root) != 0:
        return HookStageError.LINT_FAILED
    doc_exe = resolve_tool_binary(root, build_dir, "cah-doc-check")
    return (
        HookStageError.OK
        if exec_step([doc_exe], cwd=root) == 0
        else HookStageError.LINT_FAILED
    )


def stage_type_check(root: pathlib.Path, build_dir: pathlib.Path) -> HookStageError:
    """Verify COBOL handle magic tags, strong typedefs, and ``CAH-ERROR`` contracts.

    Args:
        root: Repository root directory.
        build_dir: CMake build directory containing ``cah-type-check``.

    Returns:
        ``HookStageError.OK`` when strong-typing checks pass, else ``LINT_FAILED``.

    """
    sync_cobol_manifest(root)
    if not (build_dir / "compile_commands.json").is_file():
        if stage_build(root, build_dir) != HookStageError.OK:
            return HookStageError.LINT_FAILED
    typ_exe = resolve_tool_binary(root, build_dir, "cah-type-check")
    return (
        HookStageError.OK
        if exec_step([typ_exe], cwd=root) == 0
        else HookStageError.LINT_FAILED
    )


def stage_coverage(root: pathlib.Path) -> HookStageError:
    """Execute unified 100.00% C89 and COBOL test coverage verification.

    Args:
        root: Repository root directory.

    Returns:
        ``HookStageError.OK`` on 100.00% coverage, else ``COVERAGE_FAILED``.

    """
    return (
        HookStageError.OK
        if exec_step(["bash", "scripts/run-coverage.sh"], cwd=root) == 0
        else HookStageError.COVERAGE_FAILED
    )


def stage_shields(root: pathlib.Path) -> HookStageError:
    """Recompute and update live 100.00% doc and test coverage badges in ``README.md``.

    Args:
        root: Repository root directory.

    Returns:
        ``HookStageError.OK`` on success, else ``SHIELDS_FAILED``.

    """
    return (
        HookStageError.OK
        if exec_step([sys.executable, "scripts/update-readme-shields.py"], cwd=root)
        == 0
        else HookStageError.SHIELDS_FAILED
    )


def stage_sync_abi(
    root: pathlib.Path, c_long_bytes: int | None = None
) -> HookStageError:
    """Adapt ``generated/`` COBOL ``long`` layouts on 64-bit Windows LLP64 hosts.

    Args:
        root: Repository root directory containing ``generated/``.
        c_long_bytes: Optional explicit ``sizeof(long)`` override for testing.

    Returns:
        ``HookStageError.OK`` on success, else ``FFI_DRIFT`` if files are missing.

    """
    eff_long = ctypes.sizeof(ctypes.c_long) if c_long_bytes is None else c_long_bytes
    if eff_long != 4:
        print(f"[SYNC-ABI] LP64 host (sizeof(long)={eff_long}); no adjustment needed.")
        return HookStageError.OK

    cpy_path = root / "generated" / "c_abstract_http.cpy"
    tst_path = root / "generated" / "cobol_abstract_http_raw_test.cbl"
    if not cpy_path.is_file() or not tst_path.is_file():
        print("ERROR: generated/ FFI files missing for LLP64 sync.", file=sys.stderr)
        return HookStageError.FFI_DRIFT

    cpy_txt = cpy_path.read_text(encoding="utf-8")
    if "05 CONFIG PIC X(208)." in cpy_txt:
        cpy_txt = cpy_txt.replace(
            "          05 EXPIRES USAGE BINARY-DOUBLE SIGNED.",
            "          05 EXPIRES USAGE BINARY-LONG SIGNED.",
            1,
        )
        cpy_txt = cpy_txt.replace(
            "          05 HTTP-ONLY USAGE BINARY-LONG SIGNED.",
            "          05 HTTP-ONLY USAGE BINARY-LONG SIGNED.\n"
            "      *> @field FILLER Explicit C ABI trailing padding.\n"
            "          05 FILLER PIC X(4).",
            1,
        )
        for fld in (
            "TIMEOUT-MS",
            "CONNECT-TIMEOUT-MS",
            "READ-TIMEOUT-MS",
            "WRITE-TIMEOUT-MS",
        ):
            cpy_txt = cpy_txt.replace(
                f"          05 {fld} USAGE BINARY-DOUBLE SIGNED.",
                f"          05 {fld} USAGE BINARY-LONG SIGNED.",
                1,
            )
        cpy_txt = cpy_txt.replace(
            "      *> @field FILLER Explicit C ABI alignment padding.\n"
            "          05 FILLER PIC X(4).\n"
            "      *> @field KEEP-ALIVE-IDLE-MS C ABI item.\n"
            "          05 KEEP-ALIVE-IDLE-MS USAGE BINARY-DOUBLE SIGNED.",
            "      *> @field KEEP-ALIVE-IDLE-MS C ABI item.\n"
            "          05 KEEP-ALIVE-IDLE-MS USAGE BINARY-LONG SIGNED.",
            1,
        )
        cpy_txt = cpy_txt.replace(
            "          05 CONFIG PIC X(208).",
            "          05 CONFIG PIC X(184).",
            1,
        )
        cpy_path.write_text(cpy_txt, encoding="utf-8")

    tst_txt = tst_path.read_text(encoding="utf-8")
    if "IF WS-ACTUAL-LEN NOT = 208" in tst_txt:
        tst_txt = tst_txt.replace(
            "MOVE FUNCTION BYTE-LENGTH(HTTP-CONFIG) TO WS-ACTUAL-LEN\n"
            "    IF WS-ACTUAL-LEN NOT = 208",
            "MOVE FUNCTION BYTE-LENGTH(HTTP-CONFIG) TO WS-ACTUAL-LEN\n"
            "    IF WS-ACTUAL-LEN NOT = 184",
            1,
        )
        tst_txt = tst_txt.replace(
            "MOVE FUNCTION BYTE-LENGTH(HTTP-CLIENT) TO WS-ACTUAL-LEN\n"
            "    IF WS-ACTUAL-LEN NOT = 272",
            "MOVE FUNCTION BYTE-LENGTH(HTTP-CLIENT) TO WS-ACTUAL-LEN\n"
            "    IF WS-ACTUAL-LEN NOT = 248",
            1,
        )
        tst_path.write_text(tst_txt, encoding="utf-8")

    print("[SYNC-ABI] Synchronized generated/ COBOL ABI records for LLP64.")
    return HookStageError.OK


def dispatch_stage(
    stage: str, root: pathlib.Path, build_dir: pathlib.Path
) -> HookStageError:
    """Dispatch ``stage`` to its implementation function.

    Args:
        stage: Validated stage name from ``VALID_STAGES``.
        root: Repository root directory.
        build_dir: Active CMake build directory.

    Returns:
        Resulting ``HookStageError`` enum code.

    """
    if stage == "cobc-syntax":
        return stage_cobc_syntax(root)
    if stage == "regen-ffi-check":
        return stage_regen_ffi_check(root)
    if stage == "build":
        return stage_build(root, build_dir)
    if stage == "lint":
        return stage_lint(root, build_dir)
    if stage == "doc-check":
        return stage_doc_check(root, build_dir)
    if stage == "type-check":
        return stage_type_check(root, build_dir)
    if stage == "test":
        return stage_test(root, build_dir)
    if stage == "coverage":
        return stage_coverage(root)
    if stage == "sync-abi":
        return stage_sync_abi(root)
    return stage_shields(root)


def parse_args(argv: Sequence[str]) -> argparse.Namespace:
    """Parse CLI arguments for ``run-hooks.py``.

    Args:
        argv: Command-line arguments excluding ``sys.argv[0]``.

    Returns:
        Parsed ``argparse.Namespace`` with ``stage`` and ``build_dir``.

    """
    parser = argparse.ArgumentParser(
        description="Cross-platform pre-commit hook runner for cobol-abstract-http."
    )
    parser.add_argument("stage", choices=VALID_STAGES, help="Hook stage to execute.")
    parser.add_argument(
        "--build-dir",
        default="build",
        help="CMake build directory relative to repository root (default: build).",
    )
    return parser.parse_args(list(argv))


def main(argv: Sequence[str] | None = None) -> int:
    """CLI entry point returning ``0`` on pass or non-zero ``HookStageError`` code.

    Args:
        argv: Optional CLI argument sequence override.

    Returns:
        Integer exit code.

    """
    args = parse_args(sys.argv[1:] if argv is None else argv)
    root = default_repo_root()
    bdir = pathlib.Path(args.build_dir)
    eff_build = bdir if bdir.is_absolute() else (root / bdir)
    code = dispatch_stage(args.stage, root, eff_build)
    return int(code)


if __name__ == "__main__":  # pragma: no cover
    sys.exit(main())
