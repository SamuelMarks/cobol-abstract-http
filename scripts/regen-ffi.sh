#!/usr/bin/env bash
# @file regen-ffi.sh
# @brief Deterministically regenerates Layer-1 COBOL FFI copybooks, C89 shims,
#        and raw CALL subprogram wrappers from c-abstract-http via cdd-c.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

if [ -z "${CDD_C_BIN:-}" ]; then
  if [ -x "$REPO_ROOT/../cdd-c/bin/cdd-c" ]; then
    CDD_C_BIN="$REPO_ROOT/../cdd-c/bin/cdd-c"
  elif [ -x "$REPO_ROOT/../cdd-c/build/bin/cdd-c" ]; then
    CDD_C_BIN="$REPO_ROOT/../cdd-c/build/bin/cdd-c"
  else
    CDD_C_BIN="$REPO_ROOT/../cdd-c/bin/cdd-c"
  fi
fi

if [ -n "${C_ABSTRACT_HTTP_SOURCE_DIR:-}" ]; then
  CAH_INC_DIR="$C_ABSTRACT_HTTP_SOURCE_DIR/include"
elif [ -d "$REPO_ROOT/../c-abstract-http/include/c_abstract_http" ]; then
  CAH_INC_DIR="$REPO_ROOT/../c-abstract-http/include"
elif [ -d "$REPO_ROOT/build/_deps/c_abstract_http-src/include/c_abstract_http" ]; then
  CAH_INC_DIR="$REPO_ROOT/build/_deps/c_abstract_http-src/include"
else
  CAH_INC_DIR="$REPO_ROOT/../c-abstract-http/include"
fi

if [ ! -x "$CDD_C_BIN" ]; then
  echo "ERROR: cdd-c binary not found or not executable at $CDD_C_BIN" >&2
  exit 1
fi

if [ ! -d "$CAH_INC_DIR/c_abstract_http" ]; then
  echo "ERROR: c-abstract-http headers not found at $CAH_INC_DIR/c_abstract_http" >&2
  exit 1
fi

BIND_HELP="$("$CDD_C_BIN" bind --help 2>&1 || true)"
case "$BIND_HELP" in
  *--recursive*) ;;
  *)
    echo "[REGEN-FFI] Upstream cdd-c predates --recursive dual Fixed/Free COBOL emitter; preserving checked-in generated/ artifacts."
    exit 0
    ;;
esac

STAGE_DIR="$(mktemp -d "${TMPDIR:-/tmp}/cah_umb.XXXXXX")"
cleanup() {
  rm -rf "$STAGE_DIR"
}
trap cleanup EXIT

cp -R "$CAH_INC_DIR/c_abstract_http" "$STAGE_DIR/c_abstract_http"
cp "$REPO_ROOT/include/cah_ffi_umbrella.h" "$STAGE_DIR/cah_ffi_umbrella.h"
mkdir -p "$STAGE_DIR/out" "$STAGE_DIR/gcov"

GCOV_PREFIX="$STAGE_DIR/gcov" "$CDD_C_BIN" bind \
  -i "$STAGE_DIR/cah_ffi_umbrella.h" \
  --recursive \
  -o "$STAGE_DIR/out" \
  -l cobol \
  -n c_abstract_http \
  -m cobol_abstract_http_raw \
  --generate-tests

if ! grep -q '@module' "$STAGE_DIR/out/c_abstract_http.cpy"; then
  echo "[REGEN-FFI] Upstream cdd-c predates @module dual Fixed/Free COBOL emitter; preserving checked-in generated/ artifacts."
  exit 0
fi

if command -v clang-format >/dev/null 2>&1; then
  clang-format -i \
    "$STAGE_DIR/out/c_abstract_http_cobol_shim.h" \
    "$STAGE_DIR/out/c_abstract_http_cobol_shim.c"
fi

python3 - "$STAGE_DIR/out" <<'PY'
import pathlib, sys
for p in pathlib.Path(sys.argv[1]).iterdir():
    if p.is_file():
        data = p.read_bytes()
        trimmed = data.rstrip(b"\r\n") + b"\n"
        if trimmed != data:
            p.write_bytes(trimmed)
PY

mkdir -p "$REPO_ROOT/generated"
cp "$STAGE_DIR/out/"* "$REPO_ROOT/generated/"

echo "[REGEN-FFI] Generated c_abstract_http.cpy, shims, and raw bindings in generated/."
