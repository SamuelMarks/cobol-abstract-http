#!/usr/bin/env bash
# @file run-lint.sh
# @brief Master static quality gate pipeline enforcing C89 formatting,
#        strict C89 + 10-dialect GnuCOBOL compilation, 100% C89 & COBOL
#        doc coverage, strong typing, and zero-panic lint.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

echo "[LINT 1/7] Synchronizing & verifying config/cobol-sources.lst..."
mkdir -p config
TMP_LST="$(mktemp)"
find include generated src tools tests \
  -type f \( -name '*.cbl' -o -name '*.cob' -o -name '*.cpy' \) \
  2>/dev/null | LC_ALL=C sort > "$TMP_LST"
if [ ! -f config/cobol-sources.lst ] || ! cmp -s "$TMP_LST" config/cobol-sources.lst; then
  cp "$TMP_LST" config/cobol-sources.lst
fi
rm -f "$TMP_LST"

echo "[LINT 2/7] Checking C89 clang-format compliance..."
if command -v clang-format >/dev/null 2>&1; then
  C_FILES=()
  while IFS= read -r cf; do
    C_FILES+=("$cf")
  done < <(find include src/ffi tools tests/c -type f \( -name '*.c' -o -name '*.h' \) 2>/dev/null | LC_ALL=C sort)
  if [ "${#C_FILES[@]}" -gt 0 ]; then
    clang-format --dry-run --Werror "${C_FILES[@]}"
  fi
fi

echo "[LINT 3/7] Checking generated/c_abstract_http.cpy under Fixed & Free cobc..."
TMP_OBJ_DIR="$(mktemp -d)"
cat > "$TMP_OBJ_DIR/fixed_chk.cbl" << 'EOF'
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FXCHK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY "c_abstract_http.cpy".
       COPY "cobol-abstract-http.cpy".
       PROCEDURE DIVISION.
       MAIN-P.
           GOBACK.
       END PROGRAM FXCHK.
EOF
cobc -fsyntax-only --fixed -Wall -Wextra -Werror -Wcolumn-overflow \
  -I include -I generated "$TMP_OBJ_DIR/fixed_chk.cbl"
cobc -fsyntax-only --free -Wall -Wextra -Werror \
  -I include -I generated "$TMP_OBJ_DIR/fixed_chk.cbl"
rm -rf "$TMP_OBJ_DIR"

echo "[LINT 4/7] Building CMake targets with strict C89 & 10-dialect flags..."
cmake -S . -B build -DCOBOL_ABSTRACT_HTTP_BUILD_TESTING=ON -DCOBOL_ABSTRACT_HTTP_STRICT_LINT=ON
cmake --build build -j4

echo "[LINT 5/7] Verifying C89 enum returns, Python docs/types & 100.00% C89 Doxygen coverage..."
if [ -n "${CDD_C_SOURCE_DIR:-}" ]; then
  CDD_C_DIR="$CDD_C_SOURCE_DIR"
elif [ -d "../cdd-c/scripts" ]; then
  CDD_C_DIR="../cdd-c"
else
  CDD_C_DIR="../cdd-c"
fi
if [ -f "$CDD_C_DIR/scripts/check_enum_returns_clang.py" ]; then
  python3 "$CDD_C_DIR/scripts/check_enum_returns_clang.py" -p build src/ffi include tools
fi
python3 scripts/check-c-docs.py
python3 scripts/check-py-quality.py
if command -v mypy >/dev/null 2>&1; then
  mypy --strict scripts tests/python
fi

echo "[LINT 6/7] Building & running COBOL doc, strong-type, and zero-panic verifiers..."
make build-tools
./bin/cah-doc-check
./bin/cah-type-check
./bin/cah-lint

echo "[LINT 7/7] Checking shell scripts..."
for shf in scripts/*.sh; do
  bash -n "$shf"
done
if command -v shellcheck >/dev/null 2>&1; then
  shellcheck scripts/*.sh
fi

echo "[LINT] ALL STATIC QUALITY GATES PASSED."
