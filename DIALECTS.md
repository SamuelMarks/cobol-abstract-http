# 10-Standard COBOL Dialect Guide (`COBOL-60` through `COBOL-2023`)

`cobol-abstract-http` compiles cleanly and executes live loopback networking suites across all **10 historical and modern COBOL standards**. Each standard has a dedicated GnuCOBOL dialect configuration under `config/dialects/`, era-appropriate copybooks under `include/`, and a live integration test under `tests/dialects/`.

---

## Compiler Profiles & Copybook Matrix

| Standard | Config File | Copybook(s) | Test Suite | Format |
| :--- | :--- | :--- | :--- | :--- |
| `COBOL-60` | `config/dialects/cobol60.conf` | `cah60-com.cpy` | `tests/dialects/TD60.cbl` | Fixed (`72`-col) |
| `COBOL-61` | `config/dialects/cobol61.conf` | `cah61-com.cpy` | `tests/dialects/TD61.cbl` | Fixed (`72`-col) |
| `COBOL-61 Extended` | `config/dialects/cobol61ext.conf` | `cah61x-com.cpy` | `tests/dialects/TD61EXT.cbl` | Fixed (`72`-col) |
| `COBOL-65` | `config/dialects/cobol65.conf` | `cah65-com.cpy` | `tests/dialects/TD65.cbl` | Fixed (`72`-col) |
| `COBOL-68` | `config/dialects/cobol68.conf` | `cah68.cpy` | `tests/dialects/TD68.cbl` | Fixed (`72`-col) |
| `COBOL-74` | `config/dialects/cobol74.conf` | `cah74.cpy` | `tests/dialects/TD74.cbl` | Fixed (`72`-col) |
| `COBOL-85` | `config/dialects/cobol85.conf` | `cobol-abstract-http.cpy` | `tests/dialects/TD85.cbl` | Fixed / Free Dual |
| `COBOL-2002` | `config/dialects/cobol2002.conf` | `cobol-abstract-http.cpy`, `cah2002-typedefs.cpy` | `tests/dialects/TD2002.cbl` | Free |
| `COBOL-2014` | `config/dialects/cobol2014.conf` | `cobol-abstract-http.cpy`, `cah2014.cpy` | `tests/dialects/TD2014.cbl` | Free |
| `COBOL-2023` | `config/dialects/cobol2023.conf` | `cobol-abstract-http.cpy`, `cah2023.cpy` | `tests/dialects/TD2023.cbl` | Free |

---

## Era I: Pre-Structured `COMMON` Storage (`1960`–`1965`)

Era-I standards use period-terminated sentences (no `END-IF` scope terminators) and communicate with the SDK via the 5,632-byte `CAH-COMM60` block (`CAHCOM60`).

### 1. `COBOL-60` (CODASYL April 1960)
Compile flags: `cobc -x -fstatic-call -conf=config/dialects/cobol60.conf -Wcolumn-overflow -Wno-terminator -I include/dialects/cobol60`

```cobol
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DEMO60.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY "cah60.cpy".
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "CAHCOM60" TO CAH60-MAGIC.
           MOVE 1 TO CAH60-OPCODE.
           CALL "CAHCOM60" USING CAH-COMM60.
           MOVE 2 TO CAH60-OPCODE.
           CALL "CAHCOM60" USING CAH-COMM60.
           MOVE 4 TO CAH60-OPCODE.
           MOVE 0 TO CAH60-METHOD-CODE.
           MOVE "http://127.0.0.1:8080/ok" TO CAH60-URL.
           MOVE 0 TO CAH60-BODY-LEN.
           CALL "CAHCOM60" USING CAH-COMM60.
           MOVE 8 TO CAH60-OPCODE.
           CALL "CAHCOM60" USING CAH-COMM60.
           STOP RUN.
```

### 2. `COBOL-61` (CODASYL 1961)
Adds fixed-size `OCCURS` header tables (`CAH61-HDR-TABLE` in `cah61.cpy`) flushed into `CAH-COMM60` opcode `3` via `PERFORM VARYING`.

### 3. `COBOL-61 Extended` (CODASYL 1962)
Adds extended `COMPUTE` timeout arithmetic and `88`-level HTTP status class conditions (`CAH61E-IS-2XX`, `CAH61E-IS-4XX`, `CAH61E-IS-5XX`) in `cah61ext.cpy`.

### 4. `COBOL-65` (CODASYL 1965)
Introduces `OCCURS ... INDEXED BY` and `SEARCH` table-handling (`src/dialects/cobol65/CAH65UTL.cbl` + `cah65.cpy`) for indexed HTTP header lookup and insertion.

---

## Era II: ANSI Subprogram `CALL ... USING` (`1968`–`1974`)

Era-II standards introduce standardized `CALL "subprog" USING ...` parameter passing with strongly-tagged 16-byte handle groups, `CAH-BUF-DESC` descriptors, and `01 CAH-ERROR` while remaining strictly 72-column period-terminated.

### 5. `COBOL-68` (ANSI X3.23-1968)
Compile flags: `cobc -x -fstatic-call -conf=config/dialects/cobol68.conf -Wcolumn-overflow -Wno-terminator -I include -I include/dialects/cobol68`

```cobol
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DEMO68.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY "cah68.cpy".
       01  WS-STATUS                     PIC 9(9) COMP-5 VALUE 0.
       01  WS-URL                        PIC X(64)
           VALUE "http://127.0.0.1:8080/ok".
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "CAH68INI" USING CAH-ERROR.
           CALL "CAHCFGC" USING CAH-CONFIG-HDL CAH-ERROR.
           CALL "CAHCLIC" USING CAH-CONFIG-HDL CAH-CLIENT-HDL CAH-ERROR.
           CALL "CAHREQC" USING CAH-REQ-HDL CAH-ERROR.
           MOVE 24 TO CAH-BUF-LEN.
           MOVE 64 TO CAH-BUF-CAP.
           CALL "CAHREQU" USING CAH-REQ-HDL CAH-BUF-DESC WS-URL
               CAH-ERROR.
           CALL "CAHSEND" USING CAH-CLIENT-HDL CAH-REQ-HDL CAH-RES-HDL
               CAH-ERROR.
           CALL "CAHRESS" USING CAH-RES-HDL WS-STATUS CAH-ERROR.
           CALL "CAHRESD" USING CAH-RES-HDL CAH-ERROR.
           CALL "CAHREQD" USING CAH-REQ-HDL CAH-ERROR.
           CALL "CAHCLID" USING CAH-CLIENT-HDL CAH-ERROR.
           CALL "CAHCFGD" USING CAH-CONFIG-HDL CAH-ERROR.
           CALL "CAH68CLN" USING CAH-ERROR.
           STOP RUN.
```

### 6. `COBOL-74` (ANSI X3.23-1974)
Adds dynamic `CALL WS-IDENTIFIER USING ...` callback subprogram dispatch (Mode 2 in `cah_cobol_callbacks.c`), `INSPECT` string scanning, and pull-queue (`CAHWSPL` / `CAHSSEPL`) streaming (`src/dialects/cobol74/CAH74UTL.cbl`).

---

## Era III: Structured Scope Terminators (`COBOL-85`)

### 7. `COBOL-85` (ANSI X3.23-1985 / ISO 1989 Intrinsic Addendum)
Compile flags: `cobc -x -fstatic-call -conf=config/dialects/cobol85.conf -Wcolumn-overflow -I include -I generated`

Unlocks `END-IF`, `END-EVALUATE`, `END-PERFORM`, `END-CALL`, inline `PERFORM`, `BY REFERENCE` / `BY CONTENT`, reference modification `BUF(1:LEN)`, and `EXTERNAL` shared state. All core SDK subprograms in `src/core/`, `src/http/`, `src/auth/`, `src/ws/`, `src/sse/`, and `src/modality/` are authored in clean `<= 72`-column `COBOL-85` syntax so they link seamlessly into both older and newer dialect programs.

---

## Era IV: Modern Object-Oriented, Typed, IEEE-754 & UTF-8 COBOL (`2002`–`2023`)

### 8. `COBOL-2002` (ISO/IEC 1989:2002)
Compile flags: `cobc -x -fstatic-call --free -conf=config/dialects/cobol2002.conf -Wno-pending -Wno-prototypes -I include -I include/dialects/cobol2002`

Provides:
- 26 `IS TYPEDEF STRONG` handle definitions (`include/dialects/cobol2002/cah-typd.cpy`).
- Object-oriented `CLASS-ID` wrappers (`CAH-HTTP-CLIENT-CLS` in `CAHCLSOO.cbl`, `CAH-WS-CLIENT-CLS` in `CAHWSOO.cbl`, `CAH-OAUTH2-CLS` in `CAHOAUOO.cbl`).
- User-defined functions (`FUNCTION-ID. CAH-STATUS-CLASS`, `FUNCTION-ID. CAH-IS-SUCCESS` in `CAHUDF.cbl`).
- Direct 64-bit `USAGE PROGRAM-POINTER` streaming callbacks (`CAHREQS`).

### 9. `COBOL-2014` (ISO/IEC 1989:2014)
Compile flags: `cobc -x -fstatic-call --free -conf=config/dialects/cobol2014.conf -I include -I include/dialects/cobol2014`

Provides IEEE-754 `FLOAT-SHORT` / `FLOAT-LONG` timeout conversion (`CAH14TMS` in `src/dialects/cobol2014/CAH2014F.cbl`, converting fractional seconds such as `2.5` to `2500` ms) and dynamic-capacity header batching (`CAH14HDB`).

### 10. `COBOL-2023` (ISO/IEC 1989:2023)
Compile flags: `cobc -x -fstatic-call --free -conf=config/dialects/cobol2023.conf -I include -I include/dialects/cobol2023`

Provides native RFC 3629 UTF-8 buffer validation (`CAH23UTF` in `src/dialects/cobol2023/CAH2023U.cbl`), asynchronous single-request `HttpFuture` submission (`CAH23ASN`), and seamless `JSON GENERATE` / `JSON PARSE` integration with `CAHSEND` and `CAHRESB`.
