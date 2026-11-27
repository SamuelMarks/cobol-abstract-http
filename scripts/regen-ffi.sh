#!/usr/bin/env bash
# @file regen-ffi.sh
# @brief Deterministically regenerates Layer-1 COBOL FFI copybooks, C89 shims,
#        and raw CALL subprogram wrappers from c-abstract-http via cdd-c.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

CDD_C_BIN="${CDD_C_BIN:-$REPO_ROOT/../cdd-c/bin/cdd-c}"
CAH_INC_DIR="${C_ABSTRACT_HTTP_SOURCE_DIR:-$REPO_ROOT/../c-abstract-http}/include"

if [ ! -x "$CDD_C_BIN" ]; then
  echo "ERROR: cdd-c binary not found or not executable at $CDD_C_BIN" >&2
  exit 1
fi

if [ ! -d "$CAH_INC_DIR/c_abstract_http" ]; then
  echo "ERROR: c-abstract-http headers not found at $CAH_INC_DIR/c_abstract_http" >&2
  exit 1
fi

STAGE_DIR="$(mktemp -d "${TMPDIR:-/tmp}/cah_umb.XXXXXX")"
cleanup() {
  rm -rf "$STAGE_DIR"
}
trap cleanup EXIT

cp -R "$CAH_INC_DIR/c_abstract_http" "$STAGE_DIR/c_abstract_http"
cp "$REPO_ROOT/include/cah_ffi_umbrella.h" "$STAGE_DIR/cah_ffi_umbrella.h"

mkdir -p "$REPO_ROOT/generated"
"$CDD_C_BIN" bind \
  -i "$STAGE_DIR/cah_ffi_umbrella.h" \
  --recursive \
  -o "$REPO_ROOT/generated" \
  -l cobol \
  -n c_abstract_http \
  -m cobol_abstract_http_raw \
  --generate-tests

if command -v clang-format >/dev/null 2>&1; then
  clang-format -i \
    "$REPO_ROOT/generated/c_abstract_http_cobol_shim.h" \
    "$REPO_ROOT/generated/c_abstract_http_cobol_shim.c"
fi

echo "[REGEN-FFI] Generated c_abstract_http.cpy, shims, and raw bindings in generated/."
