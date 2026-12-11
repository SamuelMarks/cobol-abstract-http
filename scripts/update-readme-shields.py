#!/usr/bin/env python3
"""Recompute live C89, COBOL, and Python doc and test coverage and update README shields.

Executes or reads the repository's documentation and test coverage verifiers, enforces
100.00% across all required granularities, and renders deterministic shields.io badges
between ``<!-- CAH-SHIELDS-START -->`` and ``<!-- CAH-SHIELDS-END -->`` in ``README.md``.
"""

from __future__ import annotations

import argparse
import dataclasses
import enum
import json
import pathlib
import re
import subprocess
import sys
from collections.abc import Sequence

START_MARKER = "<!-- CAH-SHIELDS-START -->"
END_MARKER = "<!-- CAH-SHIELDS-END -->"


class ShieldsErrorCode(enum.IntEnum):
    """Single unified error enum for README badge computation and verification."""

    OK = 0
    DOC_CHECK_FAILED = 1
    COV_RUN_FAILED = 2
    COV_PARSE_FAILED = 3
    BELOW_HUNDRED = 4
    README_INVALID = 5
    BADGE_DRIFT = 6


@dataclasses.dataclass(frozen=True)
class CoverageSummary:
    """Aggregated documentation and test coverage metrics across C89, COBOL, and Python.

    Attributes:
        doc_covered: Total documented entities across C89, COBOL, and Python.
        doc_total: Total auditable entities across C89, COBOL, and Python.
        c89_fn_pct: C89 function coverage percentage.
        c89_line_pct: C89 line coverage percentage.
        c89_branch_pct: C89 branch coverage percentage.
        cob_fn_cov: Covered COBOL function probes.
        cob_fn_tot: Total COBOL function probes.
        cob_line_cov: Covered COBOL executable line probes.
        cob_line_tot: Total COBOL executable line probes.
        cob_branch_cov: Covered COBOL branch probes.
        cob_branch_tot: Total COBOL branch probes.

    """

    doc_covered: int
    doc_total: int
    c89_fn_pct: float
    c89_line_pct: float
    c89_branch_pct: float
    cob_fn_cov: int
    cob_fn_tot: int
    cob_line_cov: int
    cob_line_tot: int
    cob_branch_cov: int
    cob_branch_tot: int

    def doc_pct(self) -> float:
        """Compute combined documentation coverage percentage.

        Returns:
            Combined percentage in ``[0.0, 100.0]``.

        """
        if self.doc_total <= 0:
            return 0.0
        return (100.0 * float(self.doc_covered)) / float(self.doc_total)

    def cob_pct(self) -> float:
        """Compute combined COBOL function, line, and branch coverage percentage.

        Returns:
            Combined COBOL probe coverage percentage in ``[0.0, 100.0]``.

        """
        tot = self.cob_fn_tot + self.cob_line_tot + self.cob_branch_tot
        cov = self.cob_fn_cov + self.cob_line_cov + self.cob_branch_cov
        if tot <= 0:
            return 0.0
        return (100.0 * float(cov)) / float(tot)

    def test_pct(self) -> float:
        """Compute overall minimum test coverage percentage across C89 and COBOL.

        Returns:
            Minimum percentage across all C89 and COBOL coverage dimensions.

        """
        if self.cob_fn_tot <= 0 or self.cob_line_tot <= 0 or self.cob_branch_tot <= 0:
            return 0.0
        cob_fn = (100.0 * float(self.cob_fn_cov)) / float(self.cob_fn_tot)
        cob_ln = (100.0 * float(self.cob_line_cov)) / float(self.cob_line_tot)
        cob_br = (100.0 * float(self.cob_branch_cov)) / float(self.cob_branch_tot)
        return min(
            self.c89_fn_pct,
            self.c89_line_pct,
            self.c89_branch_pct,
            cob_fn,
            cob_ln,
            cob_br,
        )

    def is_hundred_percent(self) -> bool:
        """Check whether every doc and test metric equals 100.00%.

        Returns:
            ``True`` when all doc and test metrics are 100.00%, else ``False``.

        """
        return (
            self.doc_total > 0
            and self.doc_covered == self.doc_total
            and self.c89_fn_pct >= 100.0
            and self.c89_line_pct >= 100.0
            and self.c89_branch_pct >= 100.0
            and self.cob_fn_tot > 0
            and self.cob_fn_cov == self.cob_fn_tot
            and self.cob_line_tot > 0
            and self.cob_line_cov == self.cob_line_tot
            and self.cob_branch_tot > 0
            and self.cob_branch_cov == self.cob_branch_tot
        )


def default_repo_root() -> pathlib.Path:
    """Return the repository root directory containing ``scripts/``.

    Returns:
        Absolute ``pathlib.Path`` of the repository root.

    """
    return pathlib.Path(__file__).resolve().parent.parent


def run_capture(cmd: Sequence[str], cwd: pathlib.Path) -> tuple[int, str]:
    """Execute ``cmd`` in ``cwd`` and capture combined stdout and stderr.

    Args:
        cmd: Argument vector to execute.
        cwd: Working directory for the child process.

    Returns:
        Tuple ``(returncode, combined_output)``.

    """
    proc = subprocess.run(
        list(cmd),
        cwd=str(cwd),
        capture_output=True,
        text=True,
        check=False,
    )
    return proc.returncode, proc.stdout + proc.stderr


def parse_ratio_lines(output: str, prefix: str) -> tuple[int, int]:
    """Parse ``covered/total`` integer pairs from verifier stdout lines.

    Args:
        output: Captured text output from a doc or coverage CLI tool.
        prefix: Bracketed prefix tag such as ``"[C-DOC]"`` or ``"[COB-DOC]"``.

    Returns:
        Tuple ``(covered_sum, total_sum)`` across all matching lines.

    """
    cov_sum = 0
    tot_sum = 0
    escaped = re.escape(prefix)
    pattern = re.compile(rf"{escaped}\s+\w+\s*:\s*(\d+)\s*/\s*(\d+)")
    for match in pattern.finditer(output):
        cov_sum += int(match.group(1))
        tot_sum += int(match.group(2))
    return cov_sum, tot_sum


def collect_doc_counts(root: pathlib.Path) -> tuple[ShieldsErrorCode, int, int]:
    """Run C89, COBOL, and Python documentation verifiers and sum entity counts.

    Args:
        root: Repository root directory.

    Returns:
        Tuple ``(status, covered_entities, total_entities)``.

    """
    cob_bin = root / "bin" / "cah-doc-check"
    if not cob_bin.is_file():
        rc_build, out_build = run_capture(["make", "build-tools"], root)
        if rc_build != 0:
            sys.stderr.write(out_build)
            return ShieldsErrorCode.DOC_CHECK_FAILED, 0, 0

    checks: list[tuple[list[str], str]] = [
        ([sys.executable, "scripts/check-c-docs.py"], "[C-DOC]"),
        ([str(cob_bin)], "[COB-DOC]"),
        ([sys.executable, "scripts/check-py-quality.py"], "[PY-DOC]"),
    ]
    cov_total = 0
    ent_total = 0
    for cmd, tag in checks:
        rc, out = run_capture(cmd, root)
        if rc != 0:
            sys.stderr.write(out)
            return ShieldsErrorCode.DOC_CHECK_FAILED, 0, 0
        cov, tot = parse_ratio_lines(out, tag)
        if tot == 0:
            return ShieldsErrorCode.DOC_CHECK_FAILED, 0, 0
        cov_total += cov
        ent_total += tot
    return ShieldsErrorCode.OK, cov_total, ent_total


def load_coverage_metrics(
    root: pathlib.Path, cov_dir: pathlib.Path
) -> tuple[ShieldsErrorCode, tuple[float, float, float, int, int, int, int, int, int]]:
    """Load C89 JSON and COBOL text coverage reports, running coverage if absent.

    Args:
        root: Repository root directory.
        cov_dir: Coverage build directory containing ``c89-coverage.json`` and
            ``cobol-coverage.txt``.

    Returns:
        Tuple ``(status, metrics_tuple)`` with C89 percentages and COBOL probe counts.

    """
    zero = (0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0)
    c89_json = cov_dir / "c89-coverage.json"
    cob_txt = cov_dir / "cobol-coverage.txt"
    if not c89_json.is_file() or not cob_txt.is_file():
        rc, out = run_capture(["bash", "scripts/run-coverage.sh"], root)
        if rc != 0:
            sys.stderr.write(out)
            return ShieldsErrorCode.COV_RUN_FAILED, zero

    try:
        c89_data = json.loads(c89_json.read_text(encoding="utf-8"))
        c89_fn = float(c89_data["function_percent"])
        c89_ln = float(c89_data["line_percent"])
        c89_br = float(c89_data["branch_percent"])
        cob_raw = cob_txt.read_text(encoding="utf-8")
    except (OSError, ValueError, KeyError, TypeError) as exc:
        print(f"ERROR: Failed to parse coverage summaries: {exc}", file=sys.stderr)
        return ShieldsErrorCode.COV_PARSE_FAILED, zero

    fn_m = re.search(r"\[COB-COV\]\s+function\s*:\s*(\d+)\s*/\s*(\d+)", cob_raw)
    ln_m = re.search(r"\[COB-COV\]\s+line\s*:\s*(\d+)\s*/\s*(\d+)", cob_raw)
    br_m = re.search(r"\[COB-COV\]\s+branch\s*:\s*(\d+)\s*/\s*(\d+)", cob_raw)
    if fn_m is None or ln_m is None or br_m is None:
        print(
            "ERROR: Incomplete [COB-COV] metrics in cobol-coverage.txt", file=sys.stderr
        )
        return ShieldsErrorCode.COV_PARSE_FAILED, zero

    return ShieldsErrorCode.OK, (
        c89_fn,
        c89_ln,
        c89_br,
        int(fn_m.group(1)),
        int(fn_m.group(2)),
        int(ln_m.group(1)),
        int(ln_m.group(2)),
        int(br_m.group(1)),
        int(br_m.group(2)),
    )


def render_shields_block(summary: CoverageSummary) -> str:
    """Render deterministic Markdown badge block for ``README.md``.

    Args:
        summary: Verified ``CoverageSummary`` metrics.

    Returns:
        Markdown block bounded by ``START_MARKER`` and ``END_MARKER``.

    """
    doc_pct = summary.doc_pct()
    test_pct = summary.test_pct()
    doc_color = "brightgreen" if doc_pct >= 100.0 else "red"
    test_color = "brightgreen" if test_pct >= 100.0 else "red"
    lines = [
        START_MARKER,
        (
            "[![CI & Pre-Commit Suite]("
            "https://github.com/SamuelMarks/cobol-abstract-http/"
            "actions/workflows/ci.yml/badge.svg)]("
            "https://github.com/SamuelMarks/cobol-abstract-http/"
            "actions/workflows/ci.yml)"
        ),
        (
            f"[![Doc Coverage](https://img.shields.io/badge/"
            f"doc%20coverage%20%28arg%2C%20fn%2C%20class%2C%20file%2C%20module%29-"
            f"{doc_pct:.2f}%25-{doc_color}.svg)]"
            f"(#build-lint-test--verify-10000-coverage)"
        ),
        (
            f"[![Test Coverage](https://img.shields.io/badge/"
            f"test%20coverage%20%28fn%2C%20line%2C%20branch%29-"
            f"{test_pct:.2f}%25-{test_color}.svg)]"
            f"(#build-lint-test--verify-10000-coverage)"
        ),
        (
            "[![COBOL Dialects](https://img.shields.io/badge/"
            "COBOL%20standards-1960--2023%20%2810%20of%2010%29-blue.svg)]"
            "(#10-standard-cobol-support-matrix-19602023)"
        ),
        (
            "[![C Bridge](https://img.shields.io/badge/"
            "FFI%20bridge-ISO%20C89%20%7C%20C90-informational.svg)]"
            "(ARCHITECTURE.md)"
        ),
        (
            "[![License](https://img.shields.io/badge/"
            "license-Apache--2.0%20OR%20MIT-brightgreen.svg)]"
            "(#license)"
        ),
        END_MARKER,
    ]
    return "\n".join(lines)


def update_readme_text(readme_text: str, block: str) -> tuple[ShieldsErrorCode, str]:
    """Replace the shield marker section inside ``readme_text`` with ``block``.

    Args:
        readme_text: Existing ``README.md`` UTF-8 contents.
        block: Rendered badge block including markers.

    Returns:
        Tuple ``(status, updated_readme_text)``.

    """
    start_idx = readme_text.find(START_MARKER)
    end_idx = readme_text.find(END_MARKER)
    if start_idx < 0 or end_idx < 0 or end_idx < start_idx:
        print(
            f"ERROR: README.md missing {START_MARKER} .. {END_MARKER} markers",
            file=sys.stderr,
        )
        return ShieldsErrorCode.README_INVALID, readme_text
    end_after = end_idx + len(END_MARKER)
    updated = readme_text[:start_idx] + block + readme_text[end_after:]
    return ShieldsErrorCode.OK, updated


def parse_args(argv: Sequence[str]) -> argparse.Namespace:
    """Parse command-line options for ``update-readme-shields.py``.

    Args:
        argv: Command-line arguments excluding ``sys.argv[0]``.

    Returns:
        Parsed ``argparse.Namespace``.

    """
    parser = argparse.ArgumentParser(
        prog="update-readme-shields.py",
        description="Verify 100.00%% doc/test coverage and update README.md badges.",
    )
    parser.add_argument(
        "--root",
        default=str(default_repo_root()),
        help="Repository root directory.",
    )
    parser.add_argument(
        "--cov-dir",
        default="build-cov",
        help="Coverage directory relative to --root (or absolute path).",
    )
    parser.add_argument(
        "--readme",
        default="README.md",
        help="README path relative to --root (or absolute path).",
    )
    parser.add_argument(
        "--check",
        action="store_true",
        help="Check that README.md badges are up-to-date without writing.",
    )
    return parser.parse_args(list(argv))


def main(argv: Sequence[str] | None = None) -> int:
    """Execute README shield recomputation and verification.

    Args:
        argv: Optional CLI argument list; defaults to ``sys.argv[1:]``.

    Returns:
        Process exit status from ``ShieldsErrorCode``.

    """
    ns = parse_args(sys.argv[1:] if argv is None else argv)
    root = pathlib.Path(ns.root).resolve()
    cov_arg = pathlib.Path(ns.cov_dir)
    cov_dir = cov_arg.resolve() if cov_arg.is_absolute() else (root / cov_arg).resolve()
    readme_arg = pathlib.Path(ns.readme)
    readme_path = (
        readme_arg.resolve()
        if readme_arg.is_absolute()
        else (root / readme_arg).resolve()
    )

    if not readme_path.is_file():
        print(f"ERROR: Missing README file: {readme_path}", file=sys.stderr)
        return int(ShieldsErrorCode.README_INVALID)

    doc_status, doc_cov, doc_tot = collect_doc_counts(root)
    if doc_status != ShieldsErrorCode.OK:
        return int(doc_status)

    cov_status, metrics = load_coverage_metrics(root, cov_dir)
    if cov_status != ShieldsErrorCode.OK:
        return int(cov_status)

    summary = CoverageSummary(
        doc_covered=doc_cov,
        doc_total=doc_tot,
        c89_fn_pct=metrics[0],
        c89_line_pct=metrics[1],
        c89_branch_pct=metrics[2],
        cob_fn_cov=metrics[3],
        cob_fn_tot=metrics[4],
        cob_line_cov=metrics[5],
        cob_line_tot=metrics[6],
        cob_branch_cov=metrics[7],
        cob_branch_tot=metrics[8],
    )
    if not summary.is_hundred_percent():
        print(
            f"ERROR: Coverage below 100.00% (doc={summary.doc_pct():.2f}%, "
            f"test={summary.test_pct():.2f}%)",
            file=sys.stderr,
        )
        return int(ShieldsErrorCode.BELOW_HUNDRED)

    block = render_shields_block(summary)
    orig_text = readme_path.read_text(encoding="utf-8")
    upd_status, new_text = update_readme_text(orig_text, block)
    if upd_status != ShieldsErrorCode.OK:
        return int(upd_status)

    if ns.check:
        if new_text != orig_text:
            print("ERROR: README.md shields are out of date.", file=sys.stderr)
            return int(ShieldsErrorCode.BADGE_DRIFT)
        print("[SHIELDS] PASS: README.md badges verified at 100.00%.")
        return int(ShieldsErrorCode.OK)

    if new_text != orig_text:
        readme_path.write_text(new_text, encoding="utf-8")
    print(
        f"[SHIELDS] Updated README.md badges: docs={summary.doc_pct():.2f}% "
        f"({doc_cov}/{doc_tot}), coverage={summary.test_pct():.2f}%."
    )
    return int(ShieldsErrorCode.OK)


if __name__ == "__main__":  # pragma: no cover
    sys.exit(main())
