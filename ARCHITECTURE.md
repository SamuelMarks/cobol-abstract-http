# Architecture of `cobol-abstract-http`

`cobol-abstract-http` bridges modern cross-platform C89 networking (`c-abstract-http`) with every standardized generation of COBOL (`COBOL-60` through `COBOL-2023`) without sacrificing memory safety, strong typing, deterministic error handling, or 100.00% documentation and test coverage.

---

## 1. Three-Layer FFI Architecture

The SDK is organized into three strictly separated layers:

1. **Layer 1 — Deterministic `cdd-c` Raw Bindings (`generated/`)**:
   - Generated from `include/cah_ffi_umbrella.h` via `cdd-c to_cobol --emit-c-shim`.
   - `generated/c_abstract_http.cpy` maps every C struct and enum in `c-abstract-http` to exact `COMP-5` / `POINTER` / `FUNCTION-POINTER` COBOL group records and `88`-level enum constants.
   - `generated/c_abstract_http_cobol_shim.h` and `generated/c_abstract_http_cobol_shim.c` wrap by-value struct APIs (`c_abstract_http_cmp_make_version`) into COBOL-callable pass-by-reference C89 entry points returning `NO_DISCARD c_abstract_http_error_t`.
   - `generated/cobol_abstract_http_raw_test.cbl` and `tests/cobol/TGENABI.cbl` verify `FUNCTION BYTE-LENGTH(...) == sizeof(...)` and `offsetof(...)` parity across all 22 wire structs and 12 critical field offsets against `tests/c/test_abi_layout.c`.

2. **Layer 2 — Hand-Crafted ISO C89 FFI Bridge (`src/ffi/` & `include/cah_cobol_bridge.h`)**:
   - **`cah_cobol_registry.c`**: Thread-safe handle table mapping 16-byte COBOL handle records (`cah_handle_wire_t`) to heap-owned C objects with magic-tag verification, type-kind discrimination (`cah_handle_kind_t`), and monotonic 32-bit generation counters.
   - **`cah_cobol_bridge.c`**: Safe fixed-buffer (`CAH-BUF-DESC`) marshaling, RFC 3629 UTF-8 validation, OS `errno` normalization, OOM fault-injection hooks, and 19 C89 FFI entry-point families covering HTTP, Multipart, Cookies, OAuth 2.0, WebSockets, SSE, Multi/Futures, Event Loop, Thread Pool, Coroutines, Actors, Process/IPC, and `CMP` adapters.
   - **`cah_cobol_callbacks.c`**: Three-mode callback trampolines bridging C streaming/async/actor callbacks to COBOL `PROGRAM-POINTER`s, dynamic subprogram names, or a mutex-guarded 64-slot ring pull-queue (`cah_event_wire_t`).
   - **`cah_cobol_comm60.c`**: Single-pointer 4,868-byte Era-I communication-block dispatcher (`cah_comm60_exec`) enabling `COBOL-60` (`CAH60AD`), `COBOL-61` (`CAH61AD`), `COBOL-61 Extended` (`CAH61XAD`), and `COBOL-65` (`CAH65AD`) programs without `CALL ... USING` handle lists or pointer types to drive HTTP, OAuth 2.0, WebSockets, and SSE.

3. **Layer 3 — 10-Standard COBOL SDK & Dialect Facades (`src/` & `include/`)**:
   - Dual fixed/free (`<= 72` column) core subprograms (`CAHINIT`, `CAHHDR`, `CAHCKIE`, `CAHPART`, `CAHREQ`, `CAHSEND`, `CAHRES`, `CAHMULT`, `CAHAUTH`, `CAHOAU2`, `CAHWS`, `CAHSSE`, `CAHLOOP`, `CAHTHRD`, `CAHCORO`, `CAHACT`, `CAHPROC`, `CAHCMP`, `CAHERRF`, `CAHSTR`, `CAHTYPV`).
   - Era-specific copybooks and facades under `include/dialects/` and `src/dialects/` tailored to `COBOL-60`, `COBOL-61`, `COBOL-61 Extended`, `COBOL-65`, `COBOL-68`, `COBOL-74`, `COBOL-85`, `COBOL-2002` (`CLASS-ID` + `FUNCTION-ID` + `IS TYPEDEF STRONG` in `CAHOO` / `cah2002-typedefs.cpy`), `COBOL-2014` (IEEE-754 floats + dynamic tables in `CAH14DYN`), and `COBOL-2023` (UTF-8 + `JSON GENERATE`/`PARSE` + async in `CAH23JSN`).

---

## 2. Slot + Generation Handle Safety (`include/cah-types.cpy`)

Raw C pointers are never dereferenced directly by COBOL SDK callers. Every opaque resource (`CAH-CONFIG-HDL`, `CAH-CLIENT-HDL`, `CAH-REQ-HDL`, `CAH-RES-HDL`, `CAH-WS-HDL`, `CAH-SSE-HDL`, `CAH-LOOP-HDL`, `CAH-ACTOR-HDL`, etc. — 26 distinct handle types in total) shares a uniform 16-byte wire layout:

| Byte Offset | Field | COBOL Picture | C89 Field | Purpose |
| :--- | :--- | :--- | :--- | :--- |
| `0..7` | `*-TAG` | `PIC X(8)` | `char tag[8]` | 8-byte ASCII type magic (`"CAHCFG01"`, `"CAHCLI01"`, `"CAHREQ01"`, ...) |
| `8..11` | `*-SLOT` | `PIC 9(9) COMP-5` | `uint32_t slot` | 1-based index into dynamically growing `cah_registry_slot_t[]` |
| `12..15` | `*-GEN` | `PIC 9(9) COMP-5` | `uint32_t gen` | Monotonic generation counter incremented on every destroy |

Every bridge call validates:
1. Non-`NULL` pointer (`CAH-ERR-NULL-HANDLE` / `-2001`).
2. Exact 8-byte tag match against the expected `cah_handle_kind_t` (`CAH-ERR-BAD-TAG` / `-2004`, preventing passing a `CAH-REQ-HDL` where a `CAH-CLIENT-HDL` is expected).
3. Non-zero in-bounds slot (`CAH-ERR-INVALID-HDL` / `-2002`).
4. Exact generation match (`CAH-ERR-STALE-GEN` / `-2003`, deterministically catching both use-after-free and double-free without undefined behavior).

In `COBOL-2002`+, `include/dialects/cobol2002/cah-typd.cpy` additionally declares all 26 handle types with `IS TYPEDEF STRONG` for compile-time type checking.

---

## 3. Unified Single Error Enum (`include/cah-err.cpy` & `NO_DISCARD`)

Following strict zero-panic engineering standards:
- Every C89 function across `src/ffi/*.c`, `tools/cah_tool_io.c`, and `generated/*_shim.c` returns `NO_DISCARD c_abstract_http_error_t` (or `NO_DISCARD cah_tool_err_t` in standalone COBOL verifier I/O), enforced at compile time via `../cdd-c/scripts/check_enum_returns_clang.py`.
- Zero `STOP RUN`, `EXIT PROGRAM` panic aborts, or `GOBACK RETURNING` error escapes exist anywhere in library COBOL code (`tools/CAHLINT.cbl` verifies every `src/` and `include/` unit).
- Every COBOL SDK entry point populates the 152-byte `01 CAH-ERROR` structure (`include/cah-err.cpy`):
  - `CAH-ERR-CODE` (`PIC S9(9) COMP-5`) with exhaustive `88`-level condition names (`CAH-OK`, `CAH-ERR-INVAL`..`CAH-ERR-NOT-IMPL`, `CAH-ERR-WS-HANDSHAKE`..`CAH-ERR-WS-CLOSED`, normalized OS `errno`s `CAH-ERR-ACCES`..`CAH-ERR-CANCELED`, and COBOL FFI codes `CAH-ERR-NULL-HANDLE`..`CAH-ERR-BAD-UTF8`).
  - `CAH-ERR-CATEGORY` (`PIC S9(4) COMP-5`), `CAH-ERR-HTTP-STATUS` (`PIC S9(4) COMP-5`), `CAH-ERR-DETAIL-LEN` (`PIC 9(9) COMP-5` — exact required byte capacity on `CAH-ERR-BUF-TRUNCATED`), `CAH-ERR-OP` (`PIC X(32)`), and `CAH-ERR-MSG` (`PIC X(104)`).

---

## 4. Buffer Marshaling & Dual Callback / Pull-Queue Dispatch

### Safe Fixed-Capacity Buffers (`include/cah-buf.cpy`)
COBOL strings are fixed-length and space-padded rather than NUL-terminated. Every variable-length buffer crosses FFI accompanied by a 24-byte `CAH-BUF-DESC` (`tag = "CAHBUF01"`, `len`, `cap`, `encoding`, `flags`):
- When `len == 0` and `CAH-BUF-BINARY` (`flags bit 0`) is clear, `cah_desc_to_cstr` automatically trims trailing spaces; when `len > 0` or `CAH-BUF-BINARY` is set, exact byte slices (including embedded `X"00"` bytes) are preserved.
- Output writes never overflow `cap`; if `src_len > cap`, `cap` bytes are copied, `CAH-ERR-BUF-TRUNCATED` (`-2005`) is returned, and `CAH-ERR-DETAIL-LEN` reports the exact byte length needed to retry.

### Three-Mode Callback Dispatch (`cah_cobol_callbacks.c`)
Streaming HTTP hooks (`on_chunk`, `read_chunk`, `on_progress`), WebSockets, SSE, timers, thread-pool tasks, coroutines, and actors support three dispatch modes:
1. **Mode 0 — Pull-Queue (`CAH_CB_MODE_PULL`)**: C callbacks enqueue `cah_event_wire_t` frames into a mutex-protected 64-slot ring buffer polled synchronously by `CAHWSPL` / `CAHSSEPL` — works in **all 10 COBOL dialects**, including `COBOL-68`/`74`/`85`.
2. **Mode 1 — `PROGRAM-POINTER` (`CAH_CB_MODE_PROGPTR`)**: Invokes a 64-bit COBOL `USAGE PROGRAM-POINTER` directly (`COBOL-2002`+).
3. **Mode 2 — Dynamic Subprogram Name (`CAH_CB_MODE_SUBPROG`)**: Resolves a `PIC X(31)` subprogram identifier via `cob_resolve` (`COBOL-74`+).

---

## 5. Era-I `CAHCOM60` Communication Area (`cah_cobol_comm60.c`)

`COBOL-60` through `COBOL-65` predated `CALL ... USING` parameter lists and pointer types, sharing data across modules via `COMMON` storage. `include/dialects/cobol60/cah60.cpy` defines a deterministic 5,632-byte `01 CAH-COMM60` block (`magic = "CAHCOM60"`, `opcode`, `method_code`, `timeout_ms`, `url[512]`, `hdr_key[64]`, `hdr_val[256]`, `body[4096]`, `status_code`, `err_code`, `err_msg[104]`) dispatched by `CAHCOM60` -> `cah_comm60_exec`.
