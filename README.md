# cobol-abstract-http

<!-- CAH-SHIELDS-START -->
[![CI & Pre-Commit Suite](https://github.com/SamuelMarks/cobol-abstract-http/actions/workflows/ci.yml/badge.svg)](https://github.com/SamuelMarks/cobol-abstract-http/actions/workflows/ci.yml)
[![Doc Coverage](https://img.shields.io/badge/doc%20coverage%20%28arg%2C%20fn%2C%20class%2C%20file%2C%20module%29-100.00%25-brightgreen.svg)](#build-lint-test--verify-10000-coverage)
[![Test Coverage](https://img.shields.io/badge/test%20coverage%20%28fn%2C%20line%2C%20branch%29-100.00%25-brightgreen.svg)](#build-lint-test--verify-10000-coverage)
[![COBOL Dialects](https://img.shields.io/badge/COBOL%20standards-1960--2023%20%2810%20of%2010%29-blue.svg)](#10-standard-cobol-support-matrix-19602023)
[![C Bridge](https://img.shields.io/badge/FFI%20bridge-ISO%20C89%20%7C%20C90-informational.svg)](ARCHITECTURE.md)
[![License](https://img.shields.io/badge/license-Apache--2.0%20OR%20MIT-brightgreen.svg)](#license)
<!-- CAH-SHIELDS-END -->

Complete, zero-panic, strongly-typed COBOL bindings and native SDK for [`c-abstract-http`](https://github.com/SamuelMarks/c-abstract-http) spanning **63 years of COBOL standardization (`COBOL-60` through `COBOL-2023`)** over deterministic [`cdd-c`](https://github.com/SamuelMarks/cdd-c) code generation and an ISO C89/C90 slot+generation FFI bridge.

Every subsystem of `c-abstract-http` is exposed natively in COBOL:
- **HTTP/1.1, HTTP/2 & HTTP/3 REST Client**: `GET`, `POST`, `PUT`, `DELETE`, `PATCH`, `HEAD`, `OPTIONS`, `TRACE`, custom headers, RFC 6265 cookie jars, streaming upload/download/progress callbacks, cooperative cancellation tokens, and direct save-to-file.
- **Multipart (`multipart/form-data`)**: binary-safe part construction, per-part headers, and MIME boundary flattening.
- **Authentication & OAuth 2.0**: Basic, Bearer, Authorization Code + PKCE (RFC 7636), Client Credentials, Refresh Token, Password, Device Authorization (RFC 8628), Token Exchange (RFC 8693), Token Introspection (RFC 7662), Token Revocation (RFC 7009), JWT Bearer (RFC 7523), and live localhost redirect listener.
- **RFC 6455 WebSockets & W3C Server-Sent Events (SSE)**: synchronous read loops, non-blocking event-loop registration, pull-queue polling for pre-pointer dialects, and `Last-Event-ID` reconnection.
- **Execution Modalities & Concurrency**: multi-request batching (`CAHMULT`), `HttpFuture` poll/await, `ModalityEventLoop` (`kqueue`/`epoll`/`select`), `ThreadPool` + `Mutex`/`Cond`/`TLS`, stackful `Coroutine`, `MessageBus` + `Actor` system, child `Process` + `IPC` request/response serialization & pipes, and `c-multiplatform` (`CMP`) adapters.

---

## Architecture Overview

```text
+-----------------------------------------------------------------------------+
|                    Application Programs (1960 - 2023)                       |
|  Era I (60/61/61E/65) | Era II (68/74) | Era III (85) | Era IV (02/14/23)   |
+-----------------------+----------------+--------------+---------------------+
|           10-Standard COBOL SDK & Dialect Facades (src/*, include/*)        |
|  CAHCOM60 COMMON Area | Strong 16-Byte Handles | OO Classes, UDFs & UTF-8   |
|                    Unified Error Record: 01 CAH-ERROR                       |
+-----------------------------------------------------------------------------+
|              Hand-Crafted ISO C89 FFI Bridge (src/ffi/*.c)                  |
|  Slot + Generation Handle Registry | Space-Trim / Binary / UTF-8 Marshaling |
|  3-Mode Callback Trampolines (PROGRAM-POINTER | Subprog Name | Pull-Queue)  |
+-----------------------------------------------------------------------------+
|        cdd-c Generated Raw Bindings (generated/c_abstract_http.cpy)         |
|  Exact COMP-5 Struct Layouts, Enum 88-Conditions & C89 Pass-By-Ref Shims    |
+-----------------------------------------------------------------------------+
|                 Upstream c-abstract-http ISO C89 Engine                     |
|  libcurl | Apple URLSession | WinHTTP/WinINet | libuv/libevent | Raw Socket |
|  picoquic/msh3/lsquic/nghttp3/xquic | OpenSSL/mbedTLS/CommonCrypto/Schannel |
+-----------------------------------------------------------------------------+
```

See [ARCHITECTURE.md](ARCHITECTURE.md), [DIALECTS.md](DIALECTS.md), and [USAGE.md](USAGE.md) for deep technical documentation and complete recipes.

---

## 10-Standard COBOL Support Matrix (`1960`–`2023`)

| Standard | Era | Source Format | Copybook Entry Point | GnuCOBOL Dialect Profile | Key Idioms & Capabilities |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **COBOL-60** | Era I | Fixed (72-col) | `include/dialects/cobol60/cah60-com.cpy` | `config/dialects/cobol60.conf` | `COMMON` storage `CAH60-COMM-AREA` (`CAH60AD`), `COMPUTATIONAL`, `PERFORM` |
| **COBOL-61** | Era I | Fixed (72-col) | `include/dialects/cobol61/cah61-com.cpy` | `config/dialects/cobol61.conf` | Standardized report/table `OCCURS` header arrays (`CAH61AD`) |
| **COBOL-61 Ext** | Era I | Fixed (72-col) | `include/dialects/cobol61ext/cah61x-com.cpy` | `config/dialects/cobol61ext.conf` | Arithmetic extensions & condition-name (`88`) status helpers (`CAH61XAD`) |
| **COBOL-65** | Era I | Fixed (72-col) | `include/dialects/cobol65/cah65-com.cpy` | `config/dialects/cobol65.conf` | `OCCURS INDEXED BY` + `SEARCH` header lookup tables (`CAH65AD`) |
| **COBOL-68** | Era II | Fixed (72-col) | `include/dialects/cobol68/cah68.cpy` | `config/dialects/cobol68.conf` | ANSI X3.23-1968 inter-program `CALL "CAH..." USING` + `COPY` |
| **COBOL-74** | Era II | Fixed (72-col) | `include/dialects/cobol74/cah74.cpy` | `config/dialects/cobol74.conf` | ANSI X3.23-1974 dynamic `CALL WS-SUBPROG`, `INSPECT`, URL helpers (`CAH74URL`) |
| **COBOL-85** | Era III | Fixed/Free Dual | `include/cobol-abstract-http.cpy` | `config/dialects/cobol85.conf` | `END-IF`/`END-EVALUATE`, `BY REFERENCE`/`BY CONTENT`, `EXTERNAL` state |
| **COBOL-2002** | Era IV | Free | `include/dialects/cobol2002/cah2002-typedefs.cpy` | `config/dialects/cobol2002.conf` | `IS TYPEDEF STRONG`, `CLASS-ID` OO facades & UDFs (`CAHOO`), `PROGRAM-POINTER` |
| **COBOL-2014** | Era IV | Free | `include/dialects/cobol2014/cah2014.cpy` | `config/dialects/cobol2014.conf` | IEEE-754 `FLOAT-SHORT`/`FLOAT-LONG`, dynamic-capacity tables (`CAH14DYN`) |
| **COBOL-2023** | Era IV | Free | `include/dialects/cobol2023/cah2023.cpy` | `config/dialects/cobol2023.conf` | Native UTF-8 validation, `JSON GENERATE`/`JSON PARSE` (`CAH23JSN`), async futures |

---

## Transport & Crypto Backend Selection

All upstream `c-abstract-http` CMake options forward transparently from the top-level build:

| CMake Option | Default | Backend Description |
| :--- | :--- | :--- |
| `(default)` | Auto | Platform-optimal transport (`NSURLSession`/CFNetwork on macOS, `libcurl` on Linux/POSIX, `WinHTTP` on Windows) |
| `-DC_ABSTRACT_HTTP_USE_RAW_SOCKETS=ON` | `OFF` | Zero-dependency BSD/Winsock HTTP/1.1 transport (`CAHRAWS` also invokes raw sockets directly at runtime) |
| `-DC_ABSTRACT_HTTP_USE_APPLE=ON` | `OFF` | Apple `NSURLSession` / `CFNetwork` + `Security.framework` TLS |
| `-DC_ABSTRACT_HTTP_USE_WINHTTP=ON` | `OFF` | Windows `WinHTTP` enterprise transport |
| `-DC_ABSTRACT_HTTP_USE_WININET=ON` | `OFF` | Windows `WinINet` transport |
| `-DC_ABSTRACT_HTTP_USE_LIBUV=ON` | `OFF` | Asynchronous `libuv` event-driven HTTP transport |
| `-DC_ABSTRACT_HTTP_USE_LIBEVENT=ON` | `OFF` | Asynchronous `libevent` bufferevent HTTP transport |
| `-DC_ABSTRACT_HTTP_USE_LIBSOUP3=ON` | `OFF` | GNOME `libsoup-3.0` HTTP/2 transport |
| `-DC_ABSTRACT_HTTP_USE_LIBFETCH=ON` | `OFF` | BSD `libfetch` transport |
| `-DC_ABSTRACT_HTTP_USE_PICOQUIC=ON` | `OFF` | QUIC / HTTP/3 transport via `picoquic` (also `MSH3`, `XQUIC`, `LSQUIC`, `NGHTTP3`) |
| `-DC_ABSTRACT_HTTP_USE_OPENSSL=ON` | `OFF` | OpenSSL TLS/crypto provider (also `MBEDTLS`, `COMMONCRYPTO`) |

---

## Quickstart

### Prerequisites
- C89-capable compiler (`clang` or `gcc`) and `cmake >= 3.15`
- `GnuCOBOL` (`cobc >= 3.1` and `libcob`)
- Optional local sibling checkouts [`c-abstract-http`](https://github.com/SamuelMarks/c-abstract-http) (auto-fetched via CMake `FetchContent` if absent) and [`cdd-c`](https://github.com/SamuelMarks/cdd-c) (for live FFI regeneration)
- `doxygen`, `python3`, `gcovr`, and `shellcheck` (for documentation, lint, and coverage gates)

### Build, Lint, Test & Verify 100.00% Coverage

```sh
# Build static & shared libraries (libcobol_abstract_http.a / .dylib / .so), CLI tools, and tests
make build

# Run all 7 static analysis & 100.00% documentation/strong-type/zero-panic gates
make lint

# Run all 23 C89, ABI, COBOL subsystem, Python, and 10-dialect loopback test suites
make test

# Run unified 100.00% C89 + COBOL function, line, and branch coverage gate
make coverage

# Execute the full end-to-end verification pipeline (FFI drift, fmt, lint, test, coverage, shields)
make check-all
```

### Native COBOL Verifier CLI Tools

Built into `bin/` via `make build-tools` or CMake:
- `bin/cah-doc-check` (`tools/CAHDOCC.cbl`): Enforces 100.00% COBOL `file`, `module`, `class`, `field`, `function`, and `arg` doc coverage.
- `bin/cah-type-check` (`tools/CAHTYPC.cbl`): Audits magic-tagged handles, `IS TYPEDEF STRONG` parity, and `01 CAH-ERROR` signatures.
- `bin/cah-lint` (`tools/CAHLINT.cbl`): Forbids `STOP RUN`/`GOBACK RETURNING` panics in library code, unchecked `CALL`s, and `>72`-col fixed lines.
- `bin/cah-inst` & `bin/cah-cov-check` (`tools/CAHINST.cbl`, `tools/CAHCOVR.cbl`, `tools/CAHCOVC.cbl`): Instruments and verifies 100.00% COBOL function, line, and branch test coverage.

---

## License

Dual-licensed under **Apache-2.0 OR MIT** at your option.
