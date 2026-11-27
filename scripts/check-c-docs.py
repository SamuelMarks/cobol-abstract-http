#!/usr/bin/env python3
"""Verify 100.00% C89 documentation coverage using Doxygen XML and source checks.

Validates file, module, class, function, and arg granularities across all C89
headers, FFI bridge units, tool sources, and generated COBOL shims.
"""

from __future__ import annotations

import glob
import os
import re
import subprocess
import sys
import xml.etree.ElementTree as ET

REPO_ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

TARGET_FILES = [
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
]


def has_text(elem):
    """Return True if an XML element has non-whitespace text content.

    Args:
        elem: Doxygen XML element or ``None``.

    Returns:
        ``True`` if ``elem`` contains non-whitespace text, else ``False``.

    """
    if elem is None:
        return False
    return bool("".join(elem.itertext()).strip())


def main():
    """Run Doxygen and verify 100.00% C89 doc coverage across all 5 metrics."""
    os.chdir(REPO_ROOT)
    proc = subprocess.run(
        ["doxygen", "Doxyfile"], capture_output=True, text=True, check=False
    )
    if proc.returncode != 0:
        sys.stderr.write("[C-DOC] Doxygen failed with warnings/errors:\n")
        sys.stderr.write(proc.stdout + proc.stderr)
        return 1

    totals = {"file": 0, "module": 0, "class": 0, "function": 0, "arg": 0}
    covered = {"file": 0, "module": 0, "class": 0, "function": 0, "arg": 0}
    errors = []

    for rel in TARGET_FILES:
        full = os.path.join(REPO_ROOT, rel)
        if not os.path.isfile(full):
            errors.append("Missing C89 file: " + rel)
            continue
        with open(full, encoding="utf-8") as handle:
            src = handle.read()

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

    xml_dir = os.path.join(REPO_ROOT, "docs", "xml")
    seen_compounds = set()
    seen_members = set()
    for xml_path in sorted(glob.glob(os.path.join(xml_dir, "*.xml"))):
        base = os.path.basename(xml_path)
        if base in ("index.xml", "combine.xslt"):
            continue
        tree = ET.parse(xml_path)
        root = tree.getroot()
        for cdef in root.findall("compounddef"):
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

            if kind in ("file", "group"):
                for mdef in cdef.findall(".//memberdef"):
                    mid = mdef.get("id", "")
                    if mid and mid in seen_members:
                        continue
                    if mid:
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
                        ret_type = (
                            "".join(mdef.find("type").itertext()).strip()
                            if mdef.find("type") is not None
                            else ""
                        )
                        has_ret = (ret_type == "void") or (
                            mdef.find(".//simplesect[@kind='return']") is not None
                        )
                        if has_brief and has_ret:
                            covered["function"] += 1
                        else:
                            errors.append(
                                f"Incomplete function doc (@brief/@return): {mname}"
                            )

                        param_docs = set()
                        for pi in mdef.findall(".//parameteritem"):
                            for pn in pi.findall(".//parametername"):
                                if pn.text:
                                    param_docs.add(pn.text.strip())

                        for p in mdef.findall("param"):
                            ptype = (
                                "".join(p.find("type").itertext()).strip()
                                if p.find("type") is not None
                                else ""
                            )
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
        return 1

    print("[C-DOC] PASS: 100.00% C89 doc coverage across all 5 granularities.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
