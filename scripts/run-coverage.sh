#!/usr/bin/env bash
# @file run-coverage.sh
# @brief Unified C89 + 10-standard COBOL 100.00% function, line, and branch
#        test coverage instrumentation and verification gate.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

COV_BUILD_DIR="${COV_BUILD_DIR:-build-cov}"
COBC="${COBC:-cobc}"

echo "[COV 1/4] Building CMake coverage targets in $COV_BUILD_DIR..."
cmake -G "Unix Makefiles" -S . -B "$COV_BUILD_DIR" \
  -DCOBOL_ABSTRACT_HTTP_BUILD_TESTING=ON \
  -DCOBOL_ABSTRACT_HTTP_ENABLE_COVERAGE=ON \
  -DCOBOL_ABSTRACT_HTTP_STRICT_LINT=ON
cmake --build "$COV_BUILD_DIR" -j4

echo "[COV 2/4] Executing CTest suite for C89 gcov/llvm-cov coverage..."
find "$COV_BUILD_DIR" -name '*.gcda' -delete
ctest --test-dir "$COV_BUILD_DIR" --output-on-failure -j1

echo "[COV 3/4] Verifying 100.00% C89 function, line, and branch coverage..."
if command -v gcovr >/dev/null 2>&1; then
  GCOV_EXEC="gcov"
  if command -v xcrun >/dev/null 2>&1 && xcrun -f llvm-cov >/dev/null 2>&1; then
    WRAP_GCOV="$COV_BUILD_DIR/llvm-gcov.sh"
    printf '#!/usr/bin/env bash\nexec xcrun llvm-cov gcov "$@"\n' > "$WRAP_GCOV"
    chmod +x "$WRAP_GCOV"
    GCOV_EXEC="$WRAP_GCOV"
  fi
  gcovr -r . "$COV_BUILD_DIR/src/CMakeFiles/cobol_abstract_http_static.dir" \
    --gcov-executable "$GCOV_EXEC" \
    --txt-metric branch \
    --print-summary \
    --fail-under-function 100 \
    --fail-under-line 100 \
    --fail-under-branch 100 \
    --json-summary "$COV_BUILD_DIR/c89-coverage.json"
else
  echo "[COV] ERROR: gcovr is required to verify 100.00% C89 coverage." >&2
  exit 1
fi

echo "[COV 4/4] Instrumenting & verifying 100.00% COBOL function/line/branch coverage..."
make build-tools

INST_SRC_DIR="$COV_BUILD_DIR/cobol-inst"
INST_OBJ_DIR="$COV_BUILD_DIR/inst-objs"
INST_BIN_DIR="$COV_BUILD_DIR/inst-bin"
rm -rf "$INST_SRC_DIR" "$INST_OBJ_DIR" "$INST_BIN_DIR" \
  "$COV_BUILD_DIR/cov-probes.tsv" "$COV_BUILD_DIR/cov-hits.bin"
mkdir -p "$INST_SRC_DIR" "$INST_OBJ_DIR" "$INST_BIN_DIR"

export CAH_COV_PROBES_FILE="$REPO_ROOT/$COV_BUILD_DIR/cov-probes.tsv"
export CAH_COV_DATA_FILE="$REPO_ROOT/$COV_BUILD_DIR/cov-hits.bin"

./bin/cah-inst "$INST_SRC_DIR"

INC_FLAGS=(
  -I include
  -I generated
  -I include/dialects/cobol60
  -I include/dialects/cobol61
  -I include/dialects/cobol61ext
  -I include/dialects/cobol65
  -I include/dialects/cobol68
  -I include/dialects/cobol74
  -I include/dialects/cobol2002
  -I include/dialects/cobol2014
  -I include/dialects/cobol2023
)

# Compile raw generated bindings + instrumented SDK & tool COBOL objects
"$COBC" -c --free "${INC_FLAGS[@]}" \
  -o "$INST_OBJ_DIR/cobol_abstract_http_raw.o" \
  generated/cobol_abstract_http_raw.cbl

SDK_INST_OBJS=("$INST_OBJ_DIR/cobol_abstract_http_raw.o")
TOOL_INST_OBJS=()

for isrc in "$INST_SRC_DIR"/*.cbl; do
  base="$(basename "$isrc" .cbl)"
  iobj="$INST_OBJ_DIR/${base}.o"
  case "$base" in
    src_dialects_cobol60_*)
      "$COBC" -c -fstatic-call --fixed -conf=config/dialects/cobol60.conf \
        -frelax-syntax-checks "${INC_FLAGS[@]}" -o "$iobj" "$isrc"
      ;;
    src_dialects_cobol61_*)
      "$COBC" -c -fstatic-call --fixed -conf=config/dialects/cobol61.conf \
        -frelax-syntax-checks "${INC_FLAGS[@]}" -o "$iobj" "$isrc"
      ;;
    src_dialects_cobol61ext_*)
      "$COBC" -c -fstatic-call --fixed -conf=config/dialects/cobol61ext.conf \
        -frelax-syntax-checks "${INC_FLAGS[@]}" -o "$iobj" "$isrc"
      ;;
    src_dialects_cobol65_*)
      "$COBC" -c -fstatic-call --fixed -conf=config/dialects/cobol65.conf \
        -frelax-syntax-checks "${INC_FLAGS[@]}" -o "$iobj" "$isrc"
      ;;
    src_dialects_cobol74_*)
      "$COBC" -c -fstatic-call --fixed -conf=config/dialects/cobol74.conf \
        -frelax-syntax-checks "${INC_FLAGS[@]}" -o "$iobj" "$isrc"
      ;;
    src_dialects_cobol2002_*)
      "$COBC" -c -fstatic-call --free -conf=config/dialects/cobol2002.conf \
        -Wno-pending "${INC_FLAGS[@]}" -o "$iobj" "$isrc"
      ;;
    src_dialects_cobol2014_*)
      "$COBC" -c -fstatic-call --free -conf=config/dialects/cobol2014.conf \
        "${INC_FLAGS[@]}" -o "$iobj" "$isrc"
      ;;
    src_dialects_cobol2023_*)
      "$COBC" -c -fstatic-call --free -conf=config/dialects/cobol2023.conf \
        "${INC_FLAGS[@]}" -o "$iobj" "$isrc"
      ;;
    *)
      if grep -qi "SOURCE FORMAT IS FREE" < <(head -n 2 "$isrc"); then
        "$COBC" -c -fstatic-call --free \
          -conf=config/dialects/cobol2023.conf -Wno-pending \
          "${INC_FLAGS[@]}" -o "$iobj" "$isrc"
      else
        "$COBC" -c -fstatic-call --fixed -frelax-syntax-checks \
          "${INC_FLAGS[@]}" -o "$iobj" "$isrc"
      fi
      ;;
  esac
  case "$base" in
    src_*)
      SDK_INST_OBJS+=("$iobj")
      ;;
    tools_CAHCOVR)
      SDK_INST_OBJS+=("$iobj")
      ;;
    tools_*)
      TOOL_INST_OBJS+=("$iobj")
      ;;
  esac
done

CAH_UPSTREAM_LIB="$COV_BUILD_DIR/c-abstract-http/libc-abstract-http.a"
if [ ! -f "$CAH_UPSTREAM_LIB" ] && [ -f "$COV_BUILD_DIR/_deps/c_abstract_http-build/libc-abstract-http.a" ]; then
  CAH_UPSTREAM_LIB="$COV_BUILD_DIR/_deps/c_abstract_http-build/libc-abstract-http.a"
fi

C_LINK_ARCHIVES=(
  "$COV_BUILD_DIR/lib/libcah_test_abi_oracle.a"
  "$COV_BUILD_DIR/lib/libcah_mock_server.a"
  "$COV_BUILD_DIR/src/CMakeFiles/cobol_abstract_http_static.dir/__/generated/c_abstract_http_cobol_shim.c.o"
  "$COV_BUILD_DIR/src/CMakeFiles/cobol_abstract_http_static.dir/ffi/cah_cobol_registry.c.o"
  "$COV_BUILD_DIR/src/CMakeFiles/cobol_abstract_http_static.dir/ffi/cah_cobol_bridge.c.o"
  "$COV_BUILD_DIR/src/CMakeFiles/cobol_abstract_http_static.dir/ffi/cah_cobol_callbacks.c.o"
  "$COV_BUILD_DIR/src/CMakeFiles/cobol_abstract_http_static.dir/ffi/cah_cobol_comm60.c.o"
  "$CAH_UPSTREAM_LIB"
  "$COV_BUILD_DIR/_deps/c89stringutils-build/c89stringutils/libc89stringutils.a"
  "$COV_BUILD_DIR/_deps/cfs-build/libcfs.a"
)

EXTRA_LD_FLAGS=()
if [ "$(uname -s)" = "Darwin" ]; then
  EXTRA_LD_FLAGS=(
    -Q "-Wl,-framework,Foundation"
    -Q "-Wl,-framework,CFNetwork"
    -Q "-lobjc"
    -Q "-Wl,-framework,Security"
    -Q "-Wl,-framework,CoreFoundation"
  )
elif [ "$(uname -s)" = "Linux" ]; then
  EXTRA_LD_FLAGS=(
    -Q "-Wl,--export-dynamic"
    -Q "-lcurl"
    -Q "-lpthread"
    -Q "-ldl"
    -Q "-lm"
  )
fi

run_inst_test() {
  local name="$1"
  local tsrc="$2"
  shift 2
  local bin_out="$INST_BIN_DIR/$name"
  "$COBC" -x -fstatic-call "$@" -Q --coverage "${EXTRA_LD_FLAGS[@]}" "${INC_FLAGS[@]}" \
    -o "$bin_out" "$tsrc" "${SDK_INST_OBJS[@]}" "${C_LINK_ARCHIVES[@]}"
  "$bin_out"
  rm -f "$bin_out"
}

run_inst_test inst_raw_abi generated/cobol_abstract_http_raw_test.cbl --free
run_inst_test inst_TGENABI tests/cobol/TGENABI.cbl --fixed
for s in TERRF THDLBUF THTTP TMULTI TOAUTH2 TWS TSSE TMOD; do
  run_inst_test "inst_$s" "tests/cobol/${s}.cbl" --fixed -A -Wno-invalid-source-encoding
done

"$COBC" -x -fstatic-call --fixed -Q --coverage "${EXTRA_LD_FLAGS[@]}" "${INC_FLAGS[@]}" \
  -o "$INST_BIN_DIR/inst_TTOOLS" tests/cobol/TTOOLS.cbl \
  "${TOOL_INST_OBJS[@]}" "${SDK_INST_OBJS[@]}" "${C_LINK_ARCHIVES[@]}"
"$INST_BIN_DIR/inst_TTOOLS"
mkdir -p "$COV_BUILD_DIR/tmp-inst-arg"
"$INST_BIN_DIR/inst_TTOOLS" "$COV_BUILD_DIR/tmp-inst-arg"
rm -rf "$INST_BIN_DIR/inst_TTOOLS" "$COV_BUILD_DIR/tmp-inst-arg"

run_inst_test inst_TD60 tests/dialects/TD60.cbl --fixed -conf=config/dialects/cobol60.conf -Wno-terminator
run_inst_test inst_TD61 tests/dialects/TD61.cbl --fixed -conf=config/dialects/cobol61.conf -Wno-terminator
run_inst_test inst_TD61EXT tests/dialects/TD61EXT.cbl --fixed -conf=config/dialects/cobol61ext.conf -Wno-terminator
run_inst_test inst_TD65 tests/dialects/TD65.cbl --fixed -conf=config/dialects/cobol65.conf -Wno-terminator
run_inst_test inst_TD68 tests/dialects/TD68.cbl --fixed -conf=config/dialects/cobol68.conf -Wno-terminator
run_inst_test inst_TD74 tests/dialects/TD74.cbl --fixed -conf=config/dialects/cobol74.conf -Wno-terminator
run_inst_test inst_TD85 tests/dialects/TD85.cbl --fixed -conf=config/dialects/cobol85.conf
run_inst_test inst_TD2002 tests/dialects/TD2002.cbl --free -conf=config/dialects/cobol2002.conf -Wno-pending -Wno-prototypes
run_inst_test inst_TD2014 tests/dialects/TD2014.cbl --free -conf=config/dialects/cobol2014.conf
run_inst_test inst_TD2023 tests/dialects/TD2023.cbl --free -conf=config/dialects/cobol2023.conf

./bin/cah-cov-check | tee "$COV_BUILD_DIR/cobol-coverage.txt"
rm -rf "$INST_SRC_DIR" "$INST_OBJ_DIR" "$INST_BIN_DIR"
echo "[COV] PASS: 100.00% C89 and COBOL function, line, and branch coverage verified."
