#!/usr/bin/env python3
"""Unit test suite achieving 100% line, branch, and function coverage for scripts.

Exercises every code path and unified error enum variant across:
  - ``scripts/check-c-docs.py``
  - ``scripts/format-code.py``
  - ``scripts/check-py-quality.py``
  - ``scripts/run-hooks.py``
  - ``scripts/update-readme-shields.py``
"""

from __future__ import annotations

import importlib.util
import io
import os
import pathlib
import subprocess
import sys
import tempfile
import unittest
import xml.etree.ElementTree as ET
from contextlib import redirect_stderr, redirect_stdout
from typing import Any
from unittest import mock


def _load_script_module(module_name: str, rel_script: str) -> Any:
    """Dynamically load a hyphenated script from ``scripts/`` as a Python module.

    Args:
        module_name: Target module identifier for ``sys.modules``.
        rel_script: Repository-relative script path (e.g. ``scripts/format-code.py``).

    Returns:
        Loaded Python module instance.

    """
    repo_root = pathlib.Path(__file__).resolve().parent.parent.parent
    script_path = repo_root / rel_script
    spec = importlib.util.spec_from_file_location(module_name, script_path)
    assert spec is not None and spec.loader is not None
    module = importlib.util.module_from_spec(spec)
    sys.modules[module_name] = module
    spec.loader.exec_module(module)
    return module


cdoc_mod = _load_script_module("cah_check_c_docs", "scripts/check-c-docs.py")
fmt_mod = _load_script_module("cah_format_code", "scripts/format-code.py")
pyq_mod = _load_script_module("cah_check_py_quality", "scripts/check-py-quality.py")
hooks_mod = _load_script_module("cah_run_hooks", "scripts/run-hooks.py")
shields_mod = _load_script_module(
    "cah_update_shields", "scripts/update-readme-shields.py"
)


class TestFormatCodeScript(unittest.TestCase):
    """Exhaustive unit tests for ``scripts/format-code.py``."""

    def test_diagnostic_render_and_helpers(self) -> None:
        """Verify diagnostic rendering, root resolution, and path predicates."""
        d_line = fmt_mod.FormatDiagnostic(
            fmt_mod.FormatErrorCode.COBOL_COLUMN_OVERFLOW, "src/A.cbl", 12, "too wide"
        )
        self.assertEqual(
            d_line.render(), "[COBOL_COLUMN_OVERFLOW] src/A.cbl:12: too wide"
        )
        d_file = fmt_mod.FormatDiagnostic(
            fmt_mod.FormatErrorCode.INVALID_UTF8, "bad.txt", 0, "bad bytes"
        )
        self.assertEqual(d_file.render(), "[INVALID_UTF8] bad.txt: bad bytes")

        self.assertTrue(fmt_mod.default_repo_root().is_dir())
        self.assertTrue(fmt_mod.is_ignored_rel_path(pathlib.Path("")))
        self.assertTrue(fmt_mod.is_ignored_rel_path(pathlib.Path("build-cov/a.c")))
        self.assertTrue(fmt_mod.is_ignored_rel_path(pathlib.Path("docs/xml/a.xml")))
        self.assertFalse(fmt_mod.is_ignored_rel_path(pathlib.Path("src/a.cbl")))
        self.assertTrue(fmt_mod.is_makefile_path(pathlib.Path("Makefile")))
        self.assertTrue(fmt_mod.is_makefile_path(pathlib.Path("rules.mk")))
        self.assertFalse(fmt_mod.is_makefile_path(pathlib.Path("CMakeLists.txt")))
        self.assertEqual(fmt_mod.finalize_eof(["", ""]), "")

    def test_cobol_fixed_free_and_generated_limits(self) -> None:
        """Verify Fixed (72), Free (100), and generated Free (255) COBOL rules."""
        fixed_ok = "      *> comment\r\n       IDENTIFICATION DIVISION.   \r\n\r\n"
        out, diags = fmt_mod.format_cobol_text(pathlib.Path("src/A.cbl"), fixed_ok)
        self.assertEqual(diags, [])
        self.assertEqual(out, "      *> comment\n       IDENTIFICATION DIVISION.\n")

        fixed_long = "       " + ("A" * 70) + "\n"
        _, diags_long = fmt_mod.format_cobol_text(pathlib.Path("src/A.cbl"), fixed_long)
        self.assertEqual(len(diags_long), 1)
        self.assertEqual(
            diags_long[0].code, fmt_mod.FormatErrorCode.COBOL_COLUMN_OVERFLOW
        )

        free_hdr = "\n  >>SOURCE FORMAT IS FREE\n" + ("X" * 95) + "\t \n"
        out_free, diags_free = fmt_mod.format_cobol_text(
            pathlib.Path("src/F.cbl"), free_hdr
        )
        self.assertEqual(diags_free, [])
        self.assertTrue(out_free.startswith("\n  >>SOURCE FORMAT IS FREE\n"))

        free_over = ">>SOURCE FORMAT IS FREE\n" + ("Y" * 101) + "\n"
        _, diags_fover = fmt_mod.format_cobol_text(
            pathlib.Path("src/dialects/cobol2023/X.cbl"), free_over
        )
        self.assertEqual(len(diags_fover), 1)

        path_based_free = "*> comment\n" + ("Z" * 90) + "\n"
        self.assertTrue(
            fmt_mod.is_free_format_cobol(
                pathlib.Path("src/dialects/cobol2014/D.cbl"), path_based_free
            )
        )
        self.assertFalse(fmt_mod.is_free_format_cobol(pathlib.Path("src/E.cbl"), ""))

        gen_free = ">>SOURCE FORMAT IS FREE\n" + ("G" * 120) + "\n"
        _, diags_gen = fmt_mod.format_cobol_text(
            pathlib.Path("generated/raw.cbl"), gen_free
        )
        self.assertEqual(diags_gen, [])

    def test_c_makefile_markdown_json_and_generic_formatting(self) -> None:
        """Verify C89, Makefile, Markdown, JSON, UTF-8, and generic text formatters."""
        with tempfile.TemporaryDirectory() as tmp:
            root = pathlib.Path(tmp)
            (root / ".clang-format").write_text(
                "BasedOnStyle: LLVM\nIndentWidth: 2\n", encoding="utf-8"
            )
            c_rel = pathlib.Path("sample.c")
            (root / c_rel).write_text("int main(void){return 0;}\n", encoding="utf-8")

            c_none, d_none = fmt_mod.format_c_text(root, c_rel, "int x;  \r\n", None)
            self.assertEqual(c_none, "int x;\n")
            self.assertEqual(d_none, [])

            c_empty, d_empty = fmt_mod.format_c_text(root, c_rel, "   \n", "fake-bin")
            self.assertEqual(c_empty, "")
            self.assertEqual(d_empty, [])

            ok_proc = subprocess.CompletedProcess(
                args=["clang-format"],
                returncode=0,
                stdout="int main(void) {\n  return 0;\n}\r\n",
                stderr="",
            )
            with mock.patch("subprocess.run", return_value=ok_proc):
                b_out, b_diags = fmt_mod.compute_formatted_bytes(
                    root, c_rel, b"int main(void){return 0;}\n", "clang-format"
                )
            self.assertEqual(b_diags, [])
            self.assertEqual(b_out, b"int main(void) {\n  return 0;\n}\n")

            fail_proc = subprocess.CompletedProcess(
                args=["clang-format"], returncode=1, stdout="", stderr=""
            )
            with mock.patch("subprocess.run", return_value=fail_proc):
                f_out, f_diags = fmt_mod.compute_formatted_bytes(
                    root, c_rel, b"int x;\n", "clang-format"
                )
            self.assertIsNone(f_out)
            self.assertEqual(
                f_diags[0].code, fmt_mod.FormatErrorCode.CLANG_FORMAT_FAILED
            )

            u_out, u_diags = fmt_mod.compute_formatted_bytes(
                root, pathlib.Path("bad.py"), b"\xff\xfe", None
            )
            self.assertIsNone(u_out)
            self.assertEqual(u_diags[0].code, fmt_mod.FormatErrorCode.INVALID_UTF8)

            j_out, j_diags = fmt_mod.compute_formatted_bytes(
                root, pathlib.Path("ok.json"), b'{"a":1}', None
            )
            self.assertEqual(j_diags, [])
            self.assertEqual(j_out, b'{\n  "a": 1\n}\n')

            jb_out, jb_diags = fmt_mod.compute_formatted_bytes(
                root, pathlib.Path("bad.json"), b"{bad", None
            )
            self.assertIsNone(jb_out)
            self.assertEqual(jb_diags[0].code, fmt_mod.FormatErrorCode.INVALID_JSON)

            mk_out, _ = fmt_mod.compute_formatted_bytes(
                root, pathlib.Path("Makefile"), b"all:\r\n\techo hi   \r\n", None
            )
            self.assertEqual(mk_out, b"all:\n\techo hi\n")

            md_out, _ = fmt_mod.compute_formatted_bytes(
                root,
                pathlib.Path("README.md"),
                b"Line break  \nStrip three   \n\tTab\n\n",
                None,
            )
            self.assertEqual(md_out, b"Line break  \nStrip three\n  Tab\n")

            py_out, _ = fmt_mod.compute_formatted_bytes(
                root, pathlib.Path("s.py"), b"\tx = 1  \n", None
            )
            self.assertEqual(py_out, b"    x = 1\n")

            yml_out, _ = fmt_mod.compute_formatted_bytes(
                root, pathlib.Path("c.yml"), b"\ta: 1  \n", None
            )
            self.assertEqual(yml_out, b"  a: 1\n")

            cob_out, cob_diags = fmt_mod.compute_formatted_bytes(
                root,
                pathlib.Path("a.cbl"),
                b"       IDENTIFICATION DIVISION.   \r\n",
                None,
            )
            self.assertEqual(cob_diags, [])
            self.assertEqual(cob_out, b"       IDENTIFICATION DIVISION.\n")

            gen_raw = b">>SOURCE FORMAT IS FREE\n*> generated  \n"
            gen_out, gen_diags = fmt_mod.compute_formatted_bytes(
                root,
                pathlib.Path("generated/raw.cbl"),
                gen_raw,
                None,
            )
            self.assertEqual(gen_diags, [])
            self.assertEqual(gen_out, gen_raw)

            cob_bytes, cob_bdiags = fmt_mod.compute_formatted_bytes(
                root,
                pathlib.Path("src/M.cbl"),
                b"       IDENTIFICATION DIVISION.  \r\n",
                None,
            )
            self.assertEqual(cob_bdiags, [])
            self.assertEqual(cob_bytes, b"       IDENTIFICATION DIVISION.\n")

    def test_discover_files_and_run_formatter_modes(self) -> None:
        """Verify git discovery, fallback discovery, explicit paths, fix/check, and I/O errors."""
        with (
            tempfile.TemporaryDirectory() as tmp,
            tempfile.TemporaryDirectory() as outside,
        ):
            root = pathlib.Path(tmp).resolve()
            (root / "src" / "nested").mkdir(parents=True)
            (root / "build").mkdir()
            (root / "build-asan").mkdir()
            (root / "build" / "skip.txt").write_text("x\n", encoding="utf-8")
            (root / "build-asan" / "skip2.txt").write_text("x\n", encoding="utf-8")
            (root / "src" / "obj.o").write_bytes(b"\x00\x01")
            f_txt = root / "src" / "note.yaml"
            f_txt.write_text("key: val   \r\n", encoding="utf-8")
            out_file = pathlib.Path(outside) / "ext.txt"
            out_file.write_text("ext\n", encoding="utf-8")

            rels = fmt_mod.discover_files(root, [], use_git=False)
            self.assertEqual(rels, [pathlib.Path("src/note.yaml")])

            rels_exp = fmt_mod.discover_files(
                root,
                [
                    "src/note.yaml",
                    str(root / "src"),
                    str(root / "build" / "skip.txt"),
                    str(root / "build"),
                    str(root / "src" / "obj.o"),
                    str(out_file),
                    str(root / "nonexistent.txt"),
                ],
                use_git=False,
            )
            self.assertEqual(rels_exp, [pathlib.Path("src/note.yaml")])

            git_payload = (
                b"src/note.yaml\x00build/skip.txt\x00src/obj.o\x00missing.txt\x00\x00"
            )
            git_ok = subprocess.CompletedProcess(
                args=["git"], returncode=0, stdout=git_payload, stderr=b""
            )
            with mock.patch("subprocess.run", return_value=git_ok):
                self.assertEqual(
                    fmt_mod.discover_files(root, [], use_git=True),
                    [pathlib.Path("src/note.yaml")],
                )

            git_empty = subprocess.CompletedProcess(
                args=["git"], returncode=0, stdout=b"\x00", stderr=b""
            )
            with mock.patch("subprocess.run", return_value=git_empty):
                self.assertEqual(
                    fmt_mod.discover_files(root, [], use_git=True),
                    [pathlib.Path("src/note.yaml")],
                )

            git_fail = subprocess.CompletedProcess(
                args=["git"], returncode=128, stdout=b"", stderr=b"err"
            )
            with mock.patch("subprocess.run", return_value=git_fail):
                self.assertEqual(
                    fmt_mod.discover_files(root, [], use_git=True),
                    [pathlib.Path("src/note.yaml")],
                )

            with mock.patch("subprocess.run", side_effect=OSError("no git")):
                self.assertEqual(
                    fmt_mod.discover_files(root, [], use_git=True),
                    [pathlib.Path("src/note.yaml")],
                )

            buf_out = io.StringIO()
            buf_err = io.StringIO()
            with redirect_stdout(buf_out), redirect_stderr(buf_err):
                code_chk, _ = fmt_mod.run_formatter(
                    mode_fix=False,
                    explicit_files=[],
                    root=root,
                    clang_format_bin=None,
                    use_git=False,
                )
            self.assertEqual(code_chk, fmt_mod.FormatErrorCode.UNFORMATTED_FILE)

            with redirect_stdout(buf_out), redirect_stderr(buf_err):
                code_fix, _ = fmt_mod.run_formatter(
                    mode_fix=True,
                    explicit_files=[],
                    root=root,
                    clang_format_bin=None,
                    use_git=False,
                )
                code_rechk, _ = fmt_mod.run_formatter(
                    mode_fix=False,
                    explicit_files=[],
                    root=root,
                    clang_format_bin=None,
                    use_git=False,
                )
            self.assertEqual(code_fix, fmt_mod.FormatErrorCode.OK)
            self.assertEqual(code_rechk, fmt_mod.FormatErrorCode.OK)

            bad_utf = root / "src" / "bad.txt"
            bad_utf.write_bytes(b"\xff")
            with redirect_stdout(buf_out), redirect_stderr(buf_err):
                code_utf, _ = fmt_mod.run_formatter(
                    mode_fix=True,
                    explicit_files=[str(bad_utf)],
                    root=root,
                    clang_format_bin=None,
                    use_git=False,
                )
            self.assertEqual(code_utf, fmt_mod.FormatErrorCode.INVALID_UTF8)
            bad_utf.unlink()

            f_txt.write_text("dirty: 1   \n", encoding="utf-8")
            with (
                mock.patch.object(
                    pathlib.Path, "read_bytes", side_effect=OSError("rd")
                ),
                redirect_stdout(buf_out),
                redirect_stderr(buf_err),
            ):
                code_rd, _ = fmt_mod.run_formatter(
                    mode_fix=False,
                    explicit_files=[str(f_txt)],
                    root=root,
                    clang_format_bin=None,
                    use_git=False,
                )
            self.assertEqual(code_rd, fmt_mod.FormatErrorCode.IO_FAILURE)

            with (
                mock.patch.object(
                    pathlib.Path, "write_bytes", side_effect=OSError("wr")
                ),
                redirect_stdout(buf_out),
                redirect_stderr(buf_err),
            ):
                code_wr, _ = fmt_mod.run_formatter(
                    mode_fix=True,
                    explicit_files=[str(f_txt)],
                    root=root,
                    clang_format_bin=None,
                    use_git=False,
                )
            self.assertEqual(code_wr, fmt_mod.FormatErrorCode.IO_FAILURE)

            f_txt.write_text("clean: 1\n", encoding="utf-8")
            with redirect_stdout(buf_out), redirect_stderr(buf_err):
                self.assertEqual(fmt_mod.main(["--check", str(f_txt)]), 0)
            with (
                mock.patch.object(
                    fmt_mod,
                    "run_formatter",
                    return_value=(fmt_mod.FormatErrorCode.OK, []),
                ),
                redirect_stdout(buf_out),
            ):
                self.assertEqual(fmt_mod.main(["--fix"]), 0)
            with (
                mock.patch.object(
                    fmt_mod,
                    "run_formatter",
                    return_value=(fmt_mod.FormatErrorCode.UNFORMATTED_FILE, []),
                ),
                redirect_stdout(buf_out),
            ):
                self.assertEqual(fmt_mod.main(["--check"]), 1)


class TestCheckPyQualityScript(unittest.TestCase):
    """Exhaustive unit tests for ``scripts/check-py-quality.py``."""

    def test_audit_passes_on_repository_scripts(self) -> None:
        """Verify 100% Python doc coverage passes on actual repository scripts."""
        out = io.StringIO()
        with redirect_stdout(out):
            rc = pyq_mod.main([])
        self.assertEqual(rc, 0)
        self.assertIn("PASS: 100.00% Python doc coverage", out.getvalue())

    def test_all_violation_branches_and_edge_cases(self) -> None:
        """Verify syntax, I/O, module, class, async/sync function, vararg/kwarg, and CLI branches."""
        with tempfile.TemporaryDirectory() as tmp:
            root = pathlib.Path(tmp).resolve()
            sub = root / "pkg"
            (sub / "subpkg").mkdir(parents=True)
            (sub / "note.txt").write_text("ignore\n", encoding="utf-8")
            (sub / "__pycache__").mkdir()
            (sub / "__pycache__" / "ign.py").write_text("", encoding="utf-8")

            good = sub / "good.py"
            good.write_text(
                '"""Module doc."""\n\n'
                "class Box:\n"
                '    """Class doc."""\n'
                "    async def run(\n"
                "        self, a: int, /, b: int, *args: int, c: int = 0, **kwargs: int\n"
                "    ) -> int:\n"
                '        """Method doc.\n\n'
                "        Args:\n"
                "            a: First.\n"
                "            b: Second.\n"
                "            args: Varargs.\n"
                "            c: Third.\n"
                "            kwargs: Kwargs.\n"
                '        """\n'
                "        return a + b + c + len(args) + len(kwargs)\n",
                encoding="utf-8",
            )

            bad_doc = sub / "bad_doc.py"
            bad_doc.write_text(
                "class NoDoc:\n"
                "    pass\n\n"
                "def fn_no_doc(x: int) -> int:\n"
                "    return x\n\n"
                "def fn_missing_arg(x: int, y: int) -> int:\n"
                '    """Has x: documented, omits second param.\n\n'
                "    Args:\n"
                "        x: Documented.\n"
                '    """\n'
                "    return x + y\n",
                encoding="utf-8",
            )

            bad_syn = sub / "bad_syn.py"
            bad_syn.write_text("def broken(:\n", encoding="utf-8")

            out = io.StringIO()
            err = io.StringIO()
            with redirect_stdout(out), redirect_stderr(err):
                code_good, v_good = pyq_mod.run_audit(["pkg/good.py"], root=root)
            self.assertEqual(code_good, pyq_mod.PyQualityErrorCode.OK)
            self.assertEqual(v_good, [])

            with redirect_stdout(out), redirect_stderr(err):
                code_bad, v_bad = pyq_mod.run_audit([str(sub)], root=root)
            self.assertNotEqual(code_bad, pyq_mod.PyQualityErrorCode.OK)
            codes = {v.code for v in v_bad}
            self.assertIn(pyq_mod.PyQualityErrorCode.MISSING_MODULE_DOC, codes)
            self.assertIn(pyq_mod.PyQualityErrorCode.MISSING_CLASS_DOC, codes)
            self.assertIn(pyq_mod.PyQualityErrorCode.MISSING_FUNCTION_DOC, codes)
            self.assertIn(pyq_mod.PyQualityErrorCode.MISSING_ARG_DOC, codes)
            self.assertIn(pyq_mod.PyQualityErrorCode.SYNTAX_ERROR, codes)

            with redirect_stdout(out), redirect_stderr(err):
                code_empty, _ = pyq_mod.run_audit([str(root / "missing.py")], root=root)
            self.assertEqual(code_empty, pyq_mod.PyQualityErrorCode.OK)

            with (
                mock.patch.object(
                    pathlib.Path, "read_text", side_effect=OSError("denied")
                ),
                redirect_stdout(out),
                redirect_stderr(err),
            ):
                code_io, _ = pyq_mod.run_audit([str(good)], root=root)
            self.assertEqual(code_io, pyq_mod.PyQualityErrorCode.IO_ERROR)

            with (
                mock.patch.object(pyq_mod, "default_repo_root", return_value=root),
                redirect_stdout(out),
                redirect_stderr(err),
            ):
                self.assertEqual(pyq_mod.main([str(bad_doc)]), 1)


class TestRunHooksScript(unittest.TestCase):
    """Exhaustive unit tests for ``scripts/run-hooks.py``."""

    def test_env_exec_manifest_and_binary_resolution(self) -> None:
        """Verify environment sanitization, command runner, manifest sync, and tool lookup."""
        self.assertTrue(hooks_mod.default_repo_root().is_dir())
        with mock.patch.dict(
            os.environ, {"GIT_INDEX_FILE": "/tmp/idx", "KEEP_ME": "1"}
        ):
            env = hooks_mod.sanitized_env()
            self.assertNotIn("GIT_INDEX_FILE", env)
            self.assertEqual(env["KEEP_ME"], "1")

        with tempfile.TemporaryDirectory() as tmp_win:
            wroot = pathlib.Path(tmp_win).resolve()
            fake_cobc = wroot / "bin" / "cobc.exe"
            fake_cfg = wroot / "share" / "gnucobol" / "config"
            fake_cobc.parent.mkdir(parents=True)
            fake_cobc.write_text("", encoding="utf-8")
            clean_nt_env = {
                k: v for k, v in os.environ.items() if k != "COB_CONFIG_DIR"
            }
            with mock.patch.dict(os.environ, clean_nt_env, clear=True):
                with mock.patch("shutil.which", return_value=None):
                    self.assertNotIn(
                        "COB_CONFIG_DIR", hooks_mod.sanitized_env(is_windows=True)
                    )
                with mock.patch("shutil.which", return_value=str(fake_cobc)):
                    self.assertNotIn(
                        "COB_CONFIG_DIR", hooks_mod.sanitized_env(is_windows=True)
                    )
                    fake_cfg.mkdir(parents=True)
                    (fake_cfg / "default.conf").write_text("", encoding="utf-8")
                    self.assertEqual(
                        hooks_mod.sanitized_env(is_windows=True)["COB_CONFIG_DIR"],
                        str(fake_cfg),
                    )
            with mock.patch.dict(
                os.environ, {"COB_CONFIG_DIR": "C:/custom"}, clear=True
            ):
                self.assertEqual(
                    hooks_mod.sanitized_env(is_windows=True)["COB_CONFIG_DIR"],
                    "C:/custom",
                )

        with tempfile.TemporaryDirectory() as tmp:
            root = pathlib.Path(tmp).resolve()
            with mock.patch(
                "subprocess.run",
                return_value=subprocess.CompletedProcess(["echo"], 0),
            ):
                self.assertEqual(hooks_mod.exec_step(["echo"], root), 0)
                self.assertEqual(hooks_mod.exec_step(["echo"], root, env={"A": "1"}), 0)

            # Empty repo manifest sync + populated repo manifest sync + idempotent second call
            hooks_mod.sync_cobol_manifest(root)
            self.assertEqual(
                (root / "config" / "cobol-sources.lst").read_text(encoding="utf-8"), ""
            )

            (root / "src" / "sub").mkdir(parents=True)
            (root / "src" / "A.cbl").write_text("", encoding="utf-8")
            (root / "src" / "ignore.c").write_text("", encoding="utf-8")
            hooks_mod.sync_cobol_manifest(root)
            self.assertEqual(
                (root / "config" / "cobol-sources.lst").read_text(encoding="utf-8"),
                "src/A.cbl\n",
            )
            hooks_mod.sync_cobol_manifest(root)

            # Tool binary resolution: fallback -> root/bin -> build/bin
            bdir = root / "build"
            suffix = ".exe" if os.name == "nt" else ""
            self.assertEqual(
                hooks_mod.resolve_tool_binary(root, bdir, "cah-lint"),
                str(bdir / "bin" / f"cah-lint{suffix}"),
            )
            (root / "bin").mkdir()
            (root / "bin" / f"cah-lint{suffix}").write_text("", encoding="utf-8")
            self.assertEqual(
                hooks_mod.resolve_tool_binary(root, bdir, "cah-lint"),
                str(root / "bin" / f"cah-lint{suffix}"),
            )
            (bdir / "bin").mkdir(parents=True)
            (bdir / "bin" / f"cah-lint{suffix}").write_text("", encoding="utf-8")
            self.assertEqual(
                hooks_mod.resolve_tool_binary(root, bdir, "cah-lint"),
                str(bdir / "bin" / f"cah-lint{suffix}"),
            )

    def test_cobc_syntax_and_regen_stages(self) -> None:
        """Verify cobc-syntax and regen-ffi-check stages."""
        out = io.StringIO()
        err = io.StringIO()
        with tempfile.TemporaryDirectory() as tmp:
            root = pathlib.Path(tmp).resolve()
            (root / ".git").mkdir()

            # cobc-syntax: missing cobc, failing cobc, passing cobc
            with (
                mock.patch("shutil.which", return_value=None),
                redirect_stdout(out),
                redirect_stderr(err),
            ):
                self.assertEqual(
                    hooks_mod.stage_cobc_syntax(root),
                    hooks_mod.HookStageError.COBC_SYNTAX_ERROR,
                )

            with (
                mock.patch("shutil.which", return_value="/usr/bin/cobc"),
                mock.patch.object(hooks_mod, "exec_step", side_effect=[0, 1]),
                redirect_stdout(out),
                redirect_stderr(err),
            ):
                self.assertEqual(
                    hooks_mod.stage_cobc_syntax(root),
                    hooks_mod.HookStageError.COBC_SYNTAX_ERROR,
                )

            with (
                mock.patch("shutil.which", return_value="/usr/bin/cobc"),
                mock.patch.object(hooks_mod, "exec_step", return_value=0),
                redirect_stdout(out),
                redirect_stderr(err),
            ):
                self.assertEqual(
                    hooks_mod.stage_cobc_syntax(root), hooks_mod.HookStageError.OK
                )

            # regen-ffi-check: default skip, explicit Windows skip, regen fail,
            # git diff fail, git diff ok, no-.git ok
            with (
                mock.patch.dict(os.environ, {"CDD_C_BIN": str(root / "missing-cdd-c")}),
                redirect_stdout(out),
            ):
                self.assertEqual(
                    hooks_mod.stage_regen_ffi_check(root), hooks_mod.HookStageError.OK
                )

            fake_cdd = root / "fake-cdd-c"
            fake_cdd.write_text("", encoding="utf-8")
            fake_cah = root / "cah-up"
            (fake_cah / "include" / "c_abstract_http").mkdir(parents=True)
            env_vars = {
                "CDD_C_BIN": str(fake_cdd),
                "C_ABSTRACT_HTTP_SOURCE_DIR": str(fake_cah),
            }
            with (
                mock.patch.dict(os.environ, env_vars),
                mock.patch("shutil.which", return_value="/bin/bash"),
                redirect_stdout(out),
            ):
                self.assertEqual(
                    hooks_mod.stage_regen_ffi_check(root, is_windows=True),
                    hooks_mod.HookStageError.OK,
                )
            with (
                mock.patch.dict(os.environ, env_vars),
                mock.patch("shutil.which", return_value="/bin/bash"),
            ):
                with mock.patch.object(hooks_mod, "exec_step", return_value=1):
                    self.assertEqual(
                        hooks_mod.stage_regen_ffi_check(root, is_windows=False),
                        hooks_mod.HookStageError.FFI_DRIFT,
                    )
                with mock.patch.object(hooks_mod, "exec_step", side_effect=[0, 1]):
                    self.assertEqual(
                        hooks_mod.stage_regen_ffi_check(root, is_windows=False),
                        hooks_mod.HookStageError.FFI_DRIFT,
                    )
                with mock.patch.object(hooks_mod, "exec_step", side_effect=[0, 0]):
                    self.assertEqual(
                        hooks_mod.stage_regen_ffi_check(root, is_windows=False),
                        hooks_mod.HookStageError.OK,
                    )
                # Without .git directory
                no_git = root / "sub_nogit"
                no_git.mkdir()
                with mock.patch.object(hooks_mod, "exec_step", return_value=0):
                    self.assertEqual(
                        hooks_mod.stage_regen_ffi_check(no_git, is_windows=False),
                        hooks_mod.HookStageError.OK,
                    )

    def test_build_lint_test_dispatch_and_main(self) -> None:
        """Verify build, lint, test, dispatch_stage, and CLI main()."""
        out = io.StringIO()
        err = io.StringIO()
        with tempfile.TemporaryDirectory() as tmp:
            root = pathlib.Path(tmp).resolve()
            bdir = root / "build"

            # stage_build: missing cmake, configure fail, build fail, ok
            with (
                mock.patch("shutil.which", return_value=None),
                redirect_stderr(err),
            ):
                self.assertEqual(
                    hooks_mod.stage_build(root, bdir),
                    hooks_mod.HookStageError.BUILD_FAILED,
                )
            with mock.patch("shutil.which", return_value="/usr/bin/cmake"):
                with mock.patch.object(hooks_mod, "exec_step", return_value=1):
                    self.assertEqual(
                        hooks_mod.stage_build(root, bdir),
                        hooks_mod.HookStageError.BUILD_FAILED,
                    )
                with mock.patch.object(hooks_mod, "exec_step", side_effect=[0, 1]):
                    self.assertEqual(
                        hooks_mod.stage_build(root, bdir),
                        hooks_mod.HookStageError.BUILD_FAILED,
                    )
                with mock.patch.object(hooks_mod, "exec_step", side_effect=[0, 0]):
                    self.assertEqual(
                        hooks_mod.stage_build(root, bdir), hooks_mod.HookStageError.OK
                    )

            # stage_lint: missing compile_commands + build fail / ok, enum, doxygen, pyq, tools
            with mock.patch.object(
                hooks_mod,
                "stage_build",
                return_value=hooks_mod.HookStageError.BUILD_FAILED,
            ):
                self.assertEqual(
                    hooks_mod.stage_lint(root, bdir),
                    hooks_mod.HookStageError.LINT_FAILED,
                )

            fake_cdd_dir = root / "cdd-c"
            (fake_cdd_dir / "scripts").mkdir(parents=True)
            (fake_cdd_dir / "scripts" / "check_enum_returns_clang.py").write_text(
                "", encoding="utf-8"
            )

            # Auto-build succeeds, enum check fails
            with (
                mock.patch.dict(os.environ, {"CDD_C_SOURCE_DIR": str(fake_cdd_dir)}),
                mock.patch.object(
                    hooks_mod, "stage_build", return_value=hooks_mod.HookStageError.OK
                ),
                mock.patch("importlib.util.find_spec", return_value=object()),
                mock.patch.object(hooks_mod, "exec_step", return_value=1),
            ):
                self.assertEqual(
                    hooks_mod.stage_lint(root, bdir),
                    hooks_mod.HookStageError.LINT_FAILED,
                )

            bdir.mkdir(parents=True, exist_ok=True)
            (bdir / "compile_commands.json").write_text("[]", encoding="utf-8")

            # Doxygen fail
            with (
                mock.patch.dict(os.environ, {"CDD_C_SOURCE_DIR": str(root / "no-cdd")}),
                mock.patch("shutil.which", return_value="/usr/bin/doxygen"),
                mock.patch.object(hooks_mod, "exec_step", return_value=1),
            ):
                self.assertEqual(
                    hooks_mod.stage_lint(root, bdir),
                    hooks_mod.HookStageError.LINT_FAILED,
                )

            # No doxygen, check-py-quality fails
            with (
                mock.patch.dict(os.environ, {"CDD_C_SOURCE_DIR": str(root / "no-cdd")}),
                mock.patch("shutil.which", return_value=None),
                mock.patch.object(hooks_mod, "exec_step", return_value=1),
            ):
                self.assertEqual(
                    hooks_mod.stage_lint(root, bdir),
                    hooks_mod.HookStageError.LINT_FAILED,
                )

            # Tool failure & full lint pass (with enum + doxygen + py-quality + 3 tools)
            with (
                mock.patch.dict(os.environ, {"CDD_C_SOURCE_DIR": str(fake_cdd_dir)}),
                mock.patch("importlib.util.find_spec", return_value=object()),
                mock.patch("shutil.which", return_value="/usr/bin/doxygen"),
            ):
                with mock.patch.object(
                    hooks_mod, "exec_step", side_effect=[0, 0, 0, 0, 1]
                ):
                    self.assertEqual(
                        hooks_mod.stage_lint(root, bdir),
                        hooks_mod.HookStageError.LINT_FAILED,
                    )
                with mock.patch.object(
                    hooks_mod, "exec_step", side_effect=[0, 0, 0, 0, 0, 0]
                ):
                    self.assertEqual(
                        hooks_mod.stage_lint(root, bdir), hooks_mod.HookStageError.OK
                    )

            # stage_test: missing CTestTestfile + build fail / ok, missing ctest, ctest fail, pycov
            with mock.patch.object(
                hooks_mod,
                "stage_build",
                return_value=hooks_mod.HookStageError.BUILD_FAILED,
            ):
                self.assertEqual(
                    hooks_mod.stage_test(root, bdir),
                    hooks_mod.HookStageError.TEST_FAILED,
                )

            with (
                mock.patch.object(
                    hooks_mod, "stage_build", return_value=hooks_mod.HookStageError.OK
                ),
                mock.patch("shutil.which", return_value=None),
                redirect_stderr(err),
            ):
                self.assertEqual(
                    hooks_mod.stage_test(root, bdir),
                    hooks_mod.HookStageError.TEST_FAILED,
                )

            (bdir / "CTestTestfile.cmake").write_text("", encoding="utf-8")
            with (
                mock.patch("shutil.which", return_value="/usr/bin/ctest"),
                mock.patch.object(hooks_mod, "exec_step", return_value=1),
            ):
                self.assertEqual(
                    hooks_mod.stage_test(root, bdir),
                    hooks_mod.HookStageError.TEST_FAILED,
                )

            # Nested pycov skipped branch
            with (
                mock.patch.dict(os.environ, {"CAH_SKIP_NESTED_PYCOV": "1"}),
                mock.patch("shutil.which", return_value="/usr/bin/ctest"),
                mock.patch.object(hooks_mod, "exec_step", return_value=0),
            ):
                self.assertEqual(
                    hooks_mod.stage_test(root, bdir), hooks_mod.HookStageError.OK
                )

            # Nested pycov run: fail on coverage run, fail on coverage report, pass both
            clean_env = {
                k: v for k, v in os.environ.items() if k != "CAH_SKIP_NESTED_PYCOV"
            }
            with (
                mock.patch.dict(os.environ, clean_env, clear=True),
                mock.patch("shutil.which", return_value="/usr/bin/ctest"),
                mock.patch("importlib.util.find_spec", return_value=object()),
            ):
                with mock.patch.object(hooks_mod, "exec_step", side_effect=[0, 1]):
                    self.assertEqual(
                        hooks_mod.stage_test(root, bdir),
                        hooks_mod.HookStageError.TEST_FAILED,
                    )
                with mock.patch.object(hooks_mod, "exec_step", side_effect=[0, 0, 1]):
                    self.assertEqual(
                        hooks_mod.stage_test(root, bdir),
                        hooks_mod.HookStageError.TEST_FAILED,
                    )
                with mock.patch.object(hooks_mod, "exec_step", side_effect=[0, 0, 0]):
                    self.assertEqual(
                        hooks_mod.stage_test(root, bdir), hooks_mod.HookStageError.OK
                    )

            # New stages: doc-check, type-check, coverage, shields
            bdir_new = root / "bdir_new"
            bdir_new.mkdir(parents=True, exist_ok=True)
            with mock.patch.object(
                hooks_mod,
                "stage_build",
                return_value=hooks_mod.HookStageError.BUILD_FAILED,
            ):
                self.assertEqual(
                    hooks_mod.stage_doc_check(root, bdir_new),
                    hooks_mod.HookStageError.LINT_FAILED,
                )
                self.assertEqual(
                    hooks_mod.stage_type_check(root, bdir_new),
                    hooks_mod.HookStageError.LINT_FAILED,
                )
            with (
                mock.patch.object(
                    hooks_mod, "stage_build", return_value=hooks_mod.HookStageError.OK
                ),
                mock.patch("shutil.which", return_value=None),
                mock.patch.object(hooks_mod, "exec_step", return_value=0),
            ):
                self.assertEqual(
                    hooks_mod.stage_doc_check(root, bdir_new),
                    hooks_mod.HookStageError.OK,
                )
                self.assertEqual(
                    hooks_mod.stage_type_check(root, bdir_new),
                    hooks_mod.HookStageError.OK,
                )

            (bdir_new / "compile_commands.json").write_text("[]", encoding="utf-8")
            with (
                mock.patch("shutil.which", return_value="/usr/bin/doxygen"),
                mock.patch.object(hooks_mod, "exec_step", side_effect=[1]),
            ):
                self.assertEqual(
                    hooks_mod.stage_doc_check(root, bdir_new),
                    hooks_mod.HookStageError.LINT_FAILED,
                )
            with (
                mock.patch("shutil.which", return_value="/usr/bin/doxygen"),
                mock.patch.object(hooks_mod, "exec_step", side_effect=[0, 1]),
            ):
                self.assertEqual(
                    hooks_mod.stage_doc_check(root, bdir_new),
                    hooks_mod.HookStageError.LINT_FAILED,
                )
            with (
                mock.patch("shutil.which", return_value="/usr/bin/doxygen"),
                mock.patch.object(hooks_mod, "exec_step", side_effect=[0, 0, 1]),
            ):
                self.assertEqual(
                    hooks_mod.stage_doc_check(root, bdir_new),
                    hooks_mod.HookStageError.LINT_FAILED,
                )
            with (
                mock.patch("shutil.which", return_value="/usr/bin/doxygen"),
                mock.patch.object(hooks_mod, "exec_step", side_effect=[0, 0, 0]),
            ):
                self.assertEqual(
                    hooks_mod.stage_doc_check(root, bdir_new),
                    hooks_mod.HookStageError.OK,
                )
            with mock.patch.object(hooks_mod, "exec_step", return_value=1):
                self.assertEqual(
                    hooks_mod.stage_type_check(root, bdir_new),
                    hooks_mod.HookStageError.LINT_FAILED,
                )
                self.assertEqual(
                    hooks_mod.stage_coverage(root),
                    hooks_mod.HookStageError.COVERAGE_FAILED,
                )
                self.assertEqual(
                    hooks_mod.stage_shields(root),
                    hooks_mod.HookStageError.SHIELDS_FAILED,
                )
            with mock.patch.object(hooks_mod, "exec_step", return_value=0):
                self.assertEqual(
                    hooks_mod.stage_coverage(root), hooks_mod.HookStageError.OK
                )
                self.assertEqual(
                    hooks_mod.stage_shields(root), hooks_mod.HookStageError.OK
                )

            # stage_sync_abi: LP64 no-op, missing generated/, LLP64 transform + idempotency
            with redirect_stdout(out), redirect_stderr(err):
                self.assertEqual(
                    hooks_mod.stage_sync_abi(root, c_long_bytes=8),
                    hooks_mod.HookStageError.OK,
                )
                self.assertEqual(
                    hooks_mod.stage_sync_abi(root, c_long_bytes=4),
                    hooks_mod.HookStageError.FFI_DRIFT,
                )
                real_root = hooks_mod.default_repo_root()
                (root / "generated").mkdir(parents=True, exist_ok=True)
                (root / "generated" / "c_abstract_http.cpy").write_text(
                    (real_root / "generated" / "c_abstract_http.cpy").read_text(
                        encoding="utf-8"
                    ),
                    encoding="utf-8",
                )
                (root / "generated" / "cobol_abstract_http_raw_test.cbl").write_text(
                    (
                        real_root / "generated" / "cobol_abstract_http_raw_test.cbl"
                    ).read_text(encoding="utf-8"),
                    encoding="utf-8",
                )
                self.assertEqual(
                    hooks_mod.stage_sync_abi(root, c_long_bytes=4),
                    hooks_mod.HookStageError.OK,
                )
                self.assertIn(
                    "05 CONFIG PIC X(184).",
                    (root / "generated" / "c_abstract_http.cpy").read_text(
                        encoding="utf-8"
                    ),
                )
                self.assertIn(
                    "IF WS-ACTUAL-LEN NOT = 184",
                    (root / "generated" / "cobol_abstract_http_raw_test.cbl").read_text(
                        encoding="utf-8"
                    ),
                )
                self.assertEqual(
                    hooks_mod.stage_sync_abi(root, c_long_bytes=4),
                    hooks_mod.HookStageError.OK,
                )

            # dispatch_stage & main() across all valid stage names and build-dir variants
            with (
                mock.patch.object(
                    hooks_mod,
                    "stage_cobc_syntax",
                    return_value=hooks_mod.HookStageError.OK,
                ),
                mock.patch.object(
                    hooks_mod,
                    "stage_regen_ffi_check",
                    return_value=hooks_mod.HookStageError.OK,
                ),
                mock.patch.object(
                    hooks_mod, "stage_build", return_value=hooks_mod.HookStageError.OK
                ),
                mock.patch.object(
                    hooks_mod, "stage_lint", return_value=hooks_mod.HookStageError.OK
                ),
                mock.patch.object(
                    hooks_mod,
                    "stage_doc_check",
                    return_value=hooks_mod.HookStageError.OK,
                ),
                mock.patch.object(
                    hooks_mod,
                    "stage_type_check",
                    return_value=hooks_mod.HookStageError.OK,
                ),
                mock.patch.object(
                    hooks_mod, "stage_test", return_value=hooks_mod.HookStageError.OK
                ),
                mock.patch.object(
                    hooks_mod,
                    "stage_coverage",
                    return_value=hooks_mod.HookStageError.OK,
                ),
                mock.patch.object(
                    hooks_mod,
                    "stage_shields",
                    return_value=hooks_mod.HookStageError.OK,
                ),
                mock.patch.object(
                    hooks_mod,
                    "stage_sync_abi",
                    return_value=hooks_mod.HookStageError.OK,
                ),
                redirect_stdout(out),
                redirect_stderr(err),
            ):
                for st in (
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
                ):
                    self.assertEqual(
                        hooks_mod.dispatch_stage(st, root, bdir),
                        hooks_mod.HookStageError.OK,
                    )
                self.assertEqual(
                    hooks_mod.main(["cobc-syntax", "--build-dir", "build"]), 0
                )
                self.assertEqual(
                    hooks_mod.main(["shields", "--build-dir", str(bdir)]), 0
                )


class TestUpdateReadmeShieldsScript(unittest.TestCase):
    """Exhaustive unit tests for ``scripts/update-readme-shields.py``."""

    def test_summary_math_and_helpers(self) -> None:
        """Verify CoverageSummary percentages, root helper, and subprocess capture."""
        zero = shields_mod.CoverageSummary(0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0)
        self.assertEqual(zero.doc_pct(), 0.0)
        self.assertEqual(zero.cob_pct(), 0.0)
        self.assertEqual(zero.test_pct(), 0.0)
        self.assertFalse(zero.is_hundred_percent())

        full = shields_mod.CoverageSummary(
            100, 100, 100.0, 100.0, 100.0, 10, 10, 20, 20, 5, 5
        )
        self.assertEqual(full.doc_pct(), 100.0)
        self.assertEqual(full.cob_pct(), 100.0)
        self.assertEqual(full.test_pct(), 100.0)
        self.assertTrue(full.is_hundred_percent())

        low = shields_mod.CoverageSummary(
            99, 100, 95.0, 100.0, 100.0, 10, 10, 20, 20, 5, 5
        )
        self.assertFalse(low.is_hundred_percent())
        blk_low = shields_mod.render_shields_block(low)
        self.assertIn("-red.svg)", blk_low)

        blk_full = shields_mod.render_shields_block(full)
        badge_lines = blk_full.splitlines()[1:-1]
        self.assertEqual(len(badge_lines), 6)
        for line in badge_lines:
            self.assertTrue(line.startswith("[!["))
            img_end = line.index("](") + 2
            link_sep = line.index(")](", img_end)
            badge_url = line[img_end:link_sep]
            self.assertTrue(badge_url.endswith(".svg"))
            self.assertNotIn("(", badge_url)
            self.assertNotIn(")", badge_url)
            self.assertNotIn("%2F", badge_url.upper())

        self.assertTrue(shields_mod.default_repo_root().is_dir())
        with tempfile.TemporaryDirectory() as tmp:
            rc, txt = shields_mod.run_capture(
                [sys.executable, "-c", "print('ok_cap')"], pathlib.Path(tmp)
            )
            self.assertEqual(rc, 0)
            self.assertIn("ok_cap", txt)

        self.assertEqual(shields_mod.parse_ratio_lines("none", "[C-DOC]"), (0, 0))
        self.assertEqual(
            shields_mod.parse_ratio_lines(
                "[C-DOC] file : 10/10\n[C-DOC] arg : 5/5\n", "[C-DOC]"
            ),
            (15, 15),
        )

    def test_collect_docs_and_load_coverage_branches(self) -> None:
        """Exercise every branch in collect_doc_counts and load_coverage_metrics."""
        out = io.StringIO()
        err = io.StringIO()
        with tempfile.TemporaryDirectory() as tmp:
            root = pathlib.Path(tmp)
            cdir = root / "build-cov"
            cdir.mkdir(parents=True)

            # Missing cah-doc-check: build-tools fails, then succeeds
            with (
                mock.patch.object(shields_mod, "run_capture", return_value=(1, "err")),
                redirect_stderr(err),
            ):
                st, _, _ = shields_mod.collect_doc_counts(root)
                self.assertEqual(st, shields_mod.ShieldsErrorCode.DOC_CHECK_FAILED)

            with (
                mock.patch.object(
                    shields_mod,
                    "run_capture",
                    side_effect=[
                        (0, "built"),
                        (1, "cdoc fail"),
                    ],
                ),
                redirect_stderr(err),
            ):
                st, _, _ = shields_mod.collect_doc_counts(root)
                self.assertEqual(st, shields_mod.ShieldsErrorCode.DOC_CHECK_FAILED)

            # Present cah-doc-check: tot == 0 fail, then full success
            (root / "bin").mkdir()
            (root / "bin" / "cah-doc-check").write_text("", encoding="utf-8")
            with mock.patch.object(
                shields_mod, "run_capture", return_value=(0, "no ratios")
            ):
                st, _, _ = shields_mod.collect_doc_counts(root)
                self.assertEqual(st, shields_mod.ShieldsErrorCode.DOC_CHECK_FAILED)

            with mock.patch.object(
                shields_mod,
                "run_capture",
                side_effect=[
                    (0, "[C-DOC] file: 10/10\n"),
                    (0, "[COB-DOC] file: 20/20\n"),
                    (0, "[PY-DOC] file: 5/5\n"),
                ],
            ):
                st, cov, tot = shields_mod.collect_doc_counts(root)
                self.assertEqual(st, shields_mod.ShieldsErrorCode.OK)
                self.assertEqual((cov, tot), (35, 35))

            # load_coverage_metrics: missing files -> run-coverage fails
            with (
                mock.patch.object(shields_mod, "run_capture", return_value=(1, "covf")),
                redirect_stderr(err),
            ):
                st, _ = shields_mod.load_coverage_metrics(root, cdir)
                self.assertEqual(st, shields_mod.ShieldsErrorCode.COV_RUN_FAILED)

            # Missing files -> run-coverage writes malformed JSON -> COV_PARSE_FAILED
            def _write_bad_json(cmd: object, cwd: object) -> tuple[int, str]:
                """Write malformed coverage artifacts for ``cmd`` in ``cwd``."""
                (cdir / "c89-coverage.json").write_text("{bad", encoding="utf-8")
                (cdir / "cobol-coverage.txt").write_text("bad", encoding="utf-8")
                return 0, "ok"

            with (
                mock.patch.object(
                    shields_mod, "run_capture", side_effect=_write_bad_json
                ),
                redirect_stderr(err),
            ):
                st, _ = shields_mod.load_coverage_metrics(root, cdir)
                self.assertEqual(st, shields_mod.ShieldsErrorCode.COV_PARSE_FAILED)

            # Valid JSON, incomplete cobol-coverage.txt -> COV_PARSE_FAILED
            (cdir / "c89-coverage.json").write_text(
                '{"function_percent":100,"line_percent":100,"branch_percent":100}',
                encoding="utf-8",
            )
            (cdir / "cobol-coverage.txt").write_text("incomplete", encoding="utf-8")
            with redirect_stderr(err):
                st, _ = shields_mod.load_coverage_metrics(root, cdir)
                self.assertEqual(st, shields_mod.ShieldsErrorCode.COV_PARSE_FAILED)

            # Valid JSON + valid cobol-coverage.txt -> OK
            (cdir / "cobol-coverage.txt").write_text(
                "[COB-COV] function: 10/10\n"
                "[COB-COV] line    : 20/20\n"
                "[COB-COV] branch  : 5/5\n",
                encoding="utf-8",
            )
            st, metrics = shields_mod.load_coverage_metrics(root, cdir)
            self.assertEqual(st, shields_mod.ShieldsErrorCode.OK)
            self.assertEqual(metrics[3], 10)

            # main() end-to-end branches: missing readme, doc fail, cov fail,
            # below 100, invalid markers, check drift, write, idempotent, check pass
            with redirect_stderr(err):
                self.assertEqual(
                    shields_mod.main(["--root", str(root), "--readme", "NOPE.md"]),
                    int(shields_mod.ShieldsErrorCode.README_INVALID),
                )

            rdm = root / "README.md"
            rdm.write_text("no markers here\n", encoding="utf-8")
            with (
                mock.patch.object(
                    shields_mod,
                    "collect_doc_counts",
                    return_value=(shields_mod.ShieldsErrorCode.DOC_CHECK_FAILED, 0, 0),
                ),
                redirect_stderr(err),
            ):
                self.assertEqual(
                    shields_mod.main(
                        [
                            "--root",
                            str(root),
                            "--cov-dir",
                            str(cdir),
                            "--readme",
                            str(rdm),
                        ]
                    ),
                    int(shields_mod.ShieldsErrorCode.DOC_CHECK_FAILED),
                )

            with (
                mock.patch.object(
                    shields_mod,
                    "collect_doc_counts",
                    return_value=(shields_mod.ShieldsErrorCode.OK, 10, 10),
                ),
                mock.patch.object(
                    shields_mod,
                    "load_coverage_metrics",
                    return_value=(
                        shields_mod.ShieldsErrorCode.COV_PARSE_FAILED,
                        (0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0),
                    ),
                ),
            ):
                self.assertEqual(
                    shields_mod.main(["--root", str(root)]),
                    int(shields_mod.ShieldsErrorCode.COV_PARSE_FAILED),
                )

            with (
                mock.patch.object(
                    shields_mod,
                    "collect_doc_counts",
                    return_value=(shields_mod.ShieldsErrorCode.OK, 9, 10),
                ),
                redirect_stderr(err),
            ):
                self.assertEqual(
                    shields_mod.main(["--root", str(root)]),
                    int(shields_mod.ShieldsErrorCode.BELOW_HUNDRED),
                )

            # Invalid markers in README.md
            with (
                mock.patch.object(
                    shields_mod,
                    "collect_doc_counts",
                    return_value=(shields_mod.ShieldsErrorCode.OK, 10, 10),
                ),
                redirect_stderr(err),
            ):
                self.assertEqual(
                    shields_mod.main(["--root", str(root)]),
                    int(shields_mod.ShieldsErrorCode.README_INVALID),
                )

            # Valid markers with stale content: --check fails with BADGE_DRIFT,
            # update writes, second update is idempotent, --check passes, argv=None
            rdm.write_text(
                f"# Title\n{shields_mod.START_MARKER}\nstale\n{shields_mod.END_MARKER}\n",
                encoding="utf-8",
            )
            with (
                mock.patch.object(
                    shields_mod,
                    "collect_doc_counts",
                    return_value=(shields_mod.ShieldsErrorCode.OK, 10, 10),
                ),
                redirect_stdout(out),
                redirect_stderr(err),
            ):
                self.assertEqual(
                    shields_mod.main(["--root", str(root), "--check"]),
                    int(shields_mod.ShieldsErrorCode.BADGE_DRIFT),
                )
                self.assertEqual(
                    shields_mod.main(["--root", str(root)]),
                    int(shields_mod.ShieldsErrorCode.OK),
                )
                self.assertEqual(
                    shields_mod.main(["--root", str(root)]),
                    int(shields_mod.ShieldsErrorCode.OK),
                )
                with mock.patch.object(
                    sys,
                    "argv",
                    ["update-readme-shields.py", "--root", str(root), "--check"],
                ):
                    self.assertEqual(
                        shields_mod.main(None),
                        int(shields_mod.ShieldsErrorCode.OK),
                    )


class TestCheckCDocsScript(unittest.TestCase):
    """Exhaustive unit tests for ``scripts/check-c-docs.py``."""

    def test_xml_helpers_and_doxygen_failure(self) -> None:
        """Verify XML text helpers, default root, and Doxygen non-zero exit handling."""
        self.assertTrue(cdoc_mod.default_repo_root().is_dir())
        self.assertFalse(cdoc_mod.has_text(None))
        self.assertEqual(cdoc_mod.elem_text(None), "")

        empty_el = ET.fromstring("<briefdescription>   </briefdescription>")
        text_el = ET.fromstring("<type>const char *</type>")
        self.assertFalse(cdoc_mod.has_text(empty_el))
        self.assertTrue(cdoc_mod.has_text(text_el))
        self.assertEqual(cdoc_mod.elem_text(text_el), "const char *")

        out = io.StringIO()
        err = io.StringIO()
        fail_proc = subprocess.CompletedProcess(
            args=["doxygen"], returncode=1, stdout="warn", stderr="err"
        )
        sig_proc = subprocess.CompletedProcess(
            args=["doxygen"], returncode=-11, stdout="", stderr=""
        )
        with (
            mock.patch("subprocess.run", side_effect=[sig_proc, fail_proc]),
            redirect_stdout(out),
            redirect_stderr(err),
        ):
            self.assertEqual(cdoc_mod.main(), 1)
        self.assertIn("Doxygen failed", err.getvalue())

    def test_full_xml_audit_pass_and_violation_branches(self) -> None:
        """Exercise every documented and undocumented C89 XML/source audit branch."""
        out = io.StringIO()
        err = io.StringIO()
        ok_proc = subprocess.CompletedProcess(
            args=["doxygen"], returncode=0, stdout="", stderr=""
        )

        with tempfile.TemporaryDirectory() as tmp:
            root = pathlib.Path(tmp).resolve()
            # 1. Missing xml_dir + missing file + missing @file/@module tags
            bad_c = root / "bad.c"
            bad_c.write_text("int x;\n", encoding="utf-8")
            with (
                mock.patch("subprocess.run", return_value=ok_proc),
                redirect_stdout(out),
                redirect_stderr(err),
            ):
                rc_bad = cdoc_mod.run_c_doc_check(
                    root=root, target_files=("missing.h", "bad.c")
                )
            self.assertEqual(rc_bad, cdoc_mod.CDocErrorCode.UNDOCUMENTED_ENTITY)

            # 2. Populate XML directory with all compound/member kinds (documented & undocumented)
            good_h = root / "good.h"
            good_h.write_text(
                "/** @file good.h\n * @brief Header.\n * @defgroup g Group\n */\n",
                encoding="utf-8",
            )
            xml_dir = root / "docs" / "xml"
            xml_dir.mkdir(parents=True)
            (xml_dir / "index.xml").write_text("<doxygenindex/>", encoding="utf-8")

            # Clean 100% documented XML
            (xml_dir / "good.xml").write_text(
                "<doxygen>"
                '  <compounddef id="s1" kind="struct">'
                "    <compoundname>my_struct</compoundname>"
                "    <briefdescription><para>Struct brief.</para></briefdescription>"
                '    <sectiondef><memberdef id="f1" kind="variable">'
                "      <name>field_a</name>"
                "      <detaileddescription><para>Field doc.</para></detaileddescription>"
                "    </memberdef></sectiondef>"
                "  </compounddef>"
                '  <compounddef id="s1" kind="struct">'
                "    <compoundname>my_struct</compoundname>"
                "  </compounddef>"
                '  <compounddef id="d1" kind="dir">'
                "    <compoundname>include</compoundname>"
                "  </compounddef>"
                '  <compounddef id="file1" kind="file">'
                "    <compoundname>good.h</compoundname>"
                "    <sectiondef>"
                '      <memberdef id="e1" kind="enum">'
                "        <name>my_enum</name>"
                "        <briefdescription><para>Enum doc.</para></briefdescription>"
                "      </memberdef>"
                '      <memberdef id="e1" kind="enum">'
                "        <name>my_enum</name>"
                "      </memberdef>"
                '      <memberdef id="" kind="define">'
                "        <name>MY_MACRO</name>"
                "      </memberdef>"
                '      <memberdef id="fn_void" kind="function">'
                "        <type>void</type>"
                "        <name>do_nop</name>"
                "        <briefdescription><para>No-op.</para></briefdescription>"
                "        <param><type>void</type></param>"
                "      </memberdef>"
                '      <memberdef id="fn_ret" kind="function">'
                "        <type>int</type>"
                "        <name>do_add</name>"
                "        <detaileddescription>"
                "          <para>Adds.</para>"
                '          <simplesect kind="return"><para>Sum.</para></simplesect>'
                "          <parameterlist>"
                "            <parameteritem><parameternamelist>"
                "              <parametername>lhs</parametername>"
                "              <parametername></parametername>"
                "            </parameternamelist></parameteritem>"
                "          </parameterlist>"
                "        </detaileddescription>"
                "        <param><type>int</type><declname>lhs</declname></param>"
                "      </memberdef>"
                "    </sectiondef>"
                "  </compounddef>"
                "</doxygen>",
                encoding="utf-8",
            )
            with (
                mock.patch("subprocess.run", return_value=ok_proc),
                redirect_stdout(out),
                redirect_stderr(err),
            ):
                self.assertEqual(
                    cdoc_mod.run_c_doc_check(root=root, target_files=("good.h",)),
                    cdoc_mod.CDocErrorCode.OK,
                )
                with mock.patch.object(cdoc_mod, "TARGET_FILES", ("good.h",)):
                    self.assertEqual(cdoc_mod.main(root=root), 0)

            # 3. Undocumented struct, field, typedef, function, and parameter XML branches
            (xml_dir / "bad_entities.xml").write_text(
                "<doxygen>"
                '  <compounddef id="u_bad" kind="union">'
                "    <compoundname>bad_union</compoundname>"
                "    <briefdescription></briefdescription>"
                '    <sectiondef><memberdef id="uf1" kind="variable">'
                "      <name>bad_field</name>"
                "    </memberdef></sectiondef>"
                "  </compounddef>"
                '  <compounddef id="g_bad" kind="group">'
                "    <compoundname>grp</compoundname>"
                "    <sectiondef>"
                '      <memberdef id="td_bad" kind="typedef">'
                "        <name>bad_td</name>"
                "      </memberdef>"
                '      <memberdef id="fn_bad" kind="function">'
                "        <type>int</type>"
                "        <name>bad_fn</name>"
                "        <briefdescription><para>Missing return.</para></briefdescription>"
                "        <param><type>int</type><declname>undoc_arg</declname></param>"
                "      </memberdef>"
                "    </sectiondef>"
                "  </compounddef>"
                "</doxygen>",
                encoding="utf-8",
            )
            err_bad = io.StringIO()
            with (
                mock.patch("subprocess.run", return_value=ok_proc),
                redirect_stdout(out),
                redirect_stderr(err_bad),
            ):
                rc_xml_bad = cdoc_mod.run_c_doc_check(
                    root=root, target_files=("good.h",)
                )
            self.assertEqual(rc_xml_bad, cdoc_mod.CDocErrorCode.UNDOCUMENTED_ENTITY)
            err_txt = err_bad.getvalue()
            self.assertIn("Undocumented union: bad_union", err_txt)
            self.assertIn("Undocumented field bad_union::bad_field", err_txt)
            self.assertIn("Undocumented typedef: bad_td", err_txt)
            self.assertIn("Incomplete function doc (@brief/@return): bad_fn", err_txt)
            self.assertIn("Undocumented parameter 'undoc_arg' in bad_fn", err_txt)

    def test_ffi_umbrella_is_host_platform_independent(self) -> None:
        """Verify cah_ffi_umbrella.h and generated FFI avoid OS-specific backend drift."""
        real_root = hooks_mod.default_repo_root()
        umbrella = (real_root / "include" / "cah_ffi_umbrella.h").read_text(
            encoding="utf-8"
        )
        self.assertNotIn('#include "c_abstract_http/c_abstract_http.h"', umbrella)
        for header in (
            "http_types.h",
            "cmp_integration.h",
            "event_loop.h",
            "thread_pool.h",
            "c_abstract_http_tls.h",
            "coroutine.h",
            "actor.h",
            "process.h",
            "transport.h",
            "http_raw.h",
            "http_ws.h",
            "http_sse.h",
        ):
            self.assertIn(f'#include "c_abstract_http/{header}"', umbrella)

        raw_cbl = (real_root / "generated" / "cobol_abstract_http_raw.cbl").read_text(
            encoding="utf-8"
        )
        for host_specific_prog in (
            "PROGRAM-ID. HTTP-APPLE-",
            "PROGRAM-ID. HTTP-CURL-",
            "PROGRAM-ID. HTTP-WINHTTP-",
            "PROGRAM-ID. HTTP-WININET-",
        ):
            self.assertNotIn(host_specific_prog, raw_cbl)


if __name__ == "__main__":  # pragma: no cover
    unittest.main()
