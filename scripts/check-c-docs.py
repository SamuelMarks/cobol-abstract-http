#!/usr/bin/env python3
"""Verify 100.00% C89 documentation coverage using Doxygen XML and source checks.

Validates file, module, class, function, and arg granularities across all C89
headers, FFI bridge units, tool sources, and generated COBOL shims.
"""

from __future__ import annotations

import enum
import pathlib
import re
import shutil
import subprocess
import sys
import xml.etree.ElementTree as ET
from collections.abc import Sequence

TARGET_FILES: tuple[str, ...] = (
    "include/cah_ffi_umbrella.h",
    "include/cah_cobol_bridge.h",
    "include/cah_tool_io.h",
    "src/ffi/cah_cobol_registry.c",
    "src/ffi/cah_cobol_bridge.c",
    "src/ffi/cah_cobol_callbacks.c",
    "src/ffi/cah_cobol_comm60.c",
    "tools/cah_tool_io.c",
    "generated/c_abstract_http_cobol_shim.h",
    "generated/c_abstract_http_cobol_shim.c",
)


class CDocErrorCode(enum.IntEnum):
    """Single unified error enum for C89 Doxygen documentation verification."""

    OK = 0
    DOXYGEN_FAILED = 1
    UNDOCUMENTED_ENTITY = 2


def default_repo_root() -> pathlib.Path:
    """Return the repository root directory containing ``scripts/``.

    Returns:
        Absolute ``pathlib.Path`` of the repository root.

    """
    return pathlib.Path(__file__).resolve().parent.parent


def has_text(elem: ET.Element | None) -> bool:
    """Return True if an XML element has non-whitespace text content.

    Args:
        elem: Doxygen XML element or ``None``.

    Returns:
        ``True`` if ``elem`` contains non-whitespace text, else ``False``.

    """
    if elem is None:
        return False
    return bool("".join(elem.itertext()).strip())


def elem_text(elem: ET.Element | None) -> str:
    """Extract stripped concatenated text from an optional XML element.

    Args:
        elem: Doxygen XML element or ``None``.

    Returns:
        Stripped text content, or ``""`` when ``elem`` is ``None``.

    """
    if elem is None:
        return ""
    return "".join(elem.itertext()).strip()


def run_c_doc_check(
    root: pathlib.Path | None = None,
    target_files: Sequence[str] | None = None,
) -> CDocErrorCode:
    """Run Doxygen and verify 100.00% C89 doc coverage across all 5 metrics.

    Args:
        root: Optional repository root directory override.
        target_files: Optional repository-relative C89 files to audit.

    Returns:
        ``CDocErrorCode.OK`` when 100.00% documented, else a failure variant.

    """
    eff_root = default_repo_root() if root is None else root.resolve()
    eff_targets = TARGET_FILES if target_files is None else target_files
    proc = subprocess.run(
        ["doxygen", "Doxyfile"],
        cwd=str(eff_root),
        capture_output=True,
        text=True,
        check=False,
    )
    if proc.returncode < 0:
        shutil.rmtree(eff_root / "docs" / "html", ignore_errors=True)
        shutil.rmtree(eff_root / "docs" / "xml", ignore_errors=True)
        proc = subprocess.run(
            ["doxygen", "Doxyfile"],
            cwd=str(eff_root),
            capture_output=True,
            text=True,
            check=False,
        )
    if proc.returncode != 0:
        sys.stderr.write("[C-DOC] Doxygen failed with warnings/errors:\n")
        sys.stderr.write(proc.stdout + proc.stderr)
        return CDocErrorCode.DOXYGEN_FAILED

    totals = {"file": 0, "module": 0, "class": 0, "function": 0, "arg": 0}
    covered = {"file": 0, "module": 0, "class": 0, "function": 0, "arg": 0}
    errors: list[str] = []

    for rel in eff_targets:
        full = eff_root / rel
        if not full.is_file():
            errors.append(f"Missing C89 file: {rel}")
            continue
        src = full.read_text(encoding="utf-8")

        totals["file"] += 1
        if "@file" in src and "@brief" in src:
            covered["file"] += 1
        else:
            errors.append(f"{rel}: missing @file or @brief")

        totals["module"] += 1
        if re.search(r"@(defgroup|ingroup|module)\b", src):
            covered["module"] += 1
        else:
            errors.append(f"{rel}: missing @defgroup/@ingroup/@module")

    xml_dir = eff_root / "docs" / "xml"
    seen_compounds: set[str] = set()
    seen_members: set[str] = set()
    xml_files = sorted(xml_dir.glob("*.xml")) if xml_dir.is_dir() else []

    for xml_path in xml_files:
        if xml_path.name in ("index.xml", "combine.xslt"):
            continue
        tree = ET.parse(xml_path)
        xml_root = tree.getroot()
        for cdef in xml_root.findall("compounddef"):
            cid = cdef.get("id", "")
            kind = cdef.get("kind", "")
            cname = cdef.findtext("compoundname", "")
            if kind in ("struct", "union"):
                if cid in seen_compounds:
                    continue
                seen_compounds.add(cid)
                totals["class"] += 1
                if has_text(cdef.find("briefdescription")) or has_text(
                    cdef.find("detaileddescription")
                ):
                    covered["class"] += 1
                else:
                    errors.append(f"Undocumented {kind}: {cname}")
                for mdef in cdef.findall(".//memberdef[@kind='variable']"):
                    mname = mdef.findtext("name", "")
                    totals["class"] += 1
                    if has_text(mdef.find("briefdescription")) or has_text(
                        mdef.find("detaileddescription")
                    ):
                        covered["class"] += 1
                    else:
                        errors.append(f"Undocumented field {cname}::{mname}")

            elif kind in ("file", "group"):
                for mdef in cdef.findall(".//memberdef"):
                    mid = mdef.get("id", "")
                    if mid:
                        if mid in seen_members:
                            continue
                        seen_members.add(mid)
                    mkind = mdef.get("kind", "")
                    mname = mdef.findtext("name", "")
                    if mkind in ("enum", "typedef"):
                        totals["class"] += 1
                        if has_text(mdef.find("briefdescription")) or has_text(
                            mdef.find("detaileddescription")
                        ):
                            covered["class"] += 1
                        else:
                            errors.append(f"Undocumented {mkind}: {mname}")
                    elif mkind == "function":
                        totals["function"] += 1
                        has_brief = has_text(mdef.find("briefdescription")) or has_text(
                            mdef.find("detaileddescription")
                        )
                        ret_type = elem_text(mdef.find("type"))
                        has_ret = (ret_type == "void") or (
                            mdef.find(".//simplesect[@kind='return']") is not None
                        )
                        if has_brief and has_ret:
                            covered["function"] += 1
                        else:
                            errors.append(
                                f"Incomplete function doc (@brief/@return): {mname}"
                            )

                        param_docs: set[str] = set()
                        for pi in mdef.findall(".//parameteritem"):
                            for pn in pi.findall(".//parametername"):
                                if pn.text:
                                    param_docs.add(pn.text.strip())

                        for p in mdef.findall("param"):
                            ptype = elem_text(p.find("type"))
                            decl = p.findtext("declname", "").strip()
                            if ptype == "void" and not decl:
                                continue
                            totals["arg"] += 1
                            if decl and decl in param_docs:
                                covered["arg"] += 1
                            else:
                                errors.append(
                                    f"Undocumented parameter '{decl}' in {mname}"
                                )

    for key in ("file", "module", "class", "function", "arg"):
        tot = totals[key]
        cov = covered[key]
        pct = 100.0 if tot == 0 else (100.0 * cov / tot)
        print(f"[C-DOC] {key:8s}: {cov:4d}/{tot:4d} ({pct:6.2f}%)")
        if cov != tot:
            errors.append(f"C89 {key} doc coverage < 100.00%")

    if errors:
        for err in errors:
            sys.stderr.write(f"[C-DOC] ERROR: {err}\n")
        return CDocErrorCode.UNDOCUMENTED_ENTITY

    print("[C-DOC] PASS: 100.00% C89 doc coverage across all 5 granularities.")
    return CDocErrorCode.OK


def main(root: pathlib.Path | None = None) -> int:
    """CLI entry point returning ``0`` on 100% C89 doc coverage or ``1`` on failure.

    Args:
        root: Optional repository root directory override.

    Returns:
        Exit status code (``0`` on pass, ``1`` on failure).

    """
    code = run_c_doc_check(root=root)
    return 0 if code == CDocErrorCode.OK else 1


if __name__ == "__main__":  # pragma: no cover
    sys.exit(main())
