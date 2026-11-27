      *> @file CAHERRF.cbl
      *> @brief Unified CAH-ERROR status initializer, category mapper,
      *>        and human-readable diagnostic formatter.
      *> @module CAHERRF
      *> @details Populates the canonical 01 CAH-ERROR sum record from
      *>          normalized C/FFI error codes, HTTP status codes, and
      *>          originating operation names with zero STOP RUN calls.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHERRF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-FMT-WORK Scratch buffers for error formatting.
       01  WS-FMT-WORK.
      *> @field WS-CODE-DISP Signed 10-char display error code.
           05  WS-CODE-DISP              PIC -9(9) VALUE 0.
      *> @field WS-HTTP-DISP Signed 10-char display HTTP status code.
           05  WS-HTTP-DISP              PIC -9(9) VALUE 0.
      *> @field WS-LEN-DISP 9-digit display required byte length.
           05  WS-LEN-DISP               PIC 9(9) VALUE 0.
      *> @field WS-DESC-TEXT Canonical short variant description.
           05  WS-DESC-TEXT              PIC X(48) VALUE SPACES.
      *> @field WS-OP-CLEAN Trimmed operation name buffer.
           05  WS-OP-CLEAN               PIC X(32) VALUE SPACES.
      *> @field WS-OP-LEN Active length of WS-OP-CLEAN.
           05  WS-OP-LEN                 PIC 9(4) COMP-5 VALUE 0.
      *> @field WS-DESC-LEN Active length of WS-DESC-TEXT.
           05  WS-DESC-LEN               PIC 9(4) COMP-5 VALUE 0.
      *> @field WS-PTR Write cursor in CAH-ERR-MSG.
           05  WS-PTR                    PIC 9(4) COMP-5 VALUE 1.
       LINKAGE SECTION.
      *> @record LS-MODE Dispatch mode (0=reset, 1=set+fmt, 2=fmt-only).
       01  LS-MODE                       PIC S9(4) COMP-5.
      *> @record LS-ERR-CODE Normalized CAH-ERR-* variant code.
       01  LS-ERR-CODE                   PIC S9(9) COMP-5.
      *> @record LS-HTTP-STATUS Associated HTTP status code or 0.
       01  LS-HTTP-STATUS                PIC S9(9) COMP-5.
      *> @record LS-DETAIL-LEN Required byte length on truncation or 0.
       01  LS-DETAIL-LEN                 PIC 9(9) COMP-5.
      *> @record LS-OP-NAME Originating 32-char operation identifier.
       01  LS-OP-NAME                    PIC X(32).
       COPY "cah-err.cpy".
      *> @subprogram CAHERRF Populate and format unified CAH-ERROR.
      *> @param LS-MODE Operation mode (0=reset, 1=set+fmt, 2=fmt-only).
      *> @param LS-ERR-CODE Normalized CAH-ERR-* code.
      *> @param LS-HTTP-STATUS HTTP status code (0 when N/A).
      *> @param LS-DETAIL-LEN Required buffer byte length (0 when N/A).
      *> @param LS-OP-NAME Originating subprogram/C operation name.
      *> @param CAH-ERROR Target canonical unified error envelope.
      *> @return Populates CAH-ERROR tag, code, category, and message.
      *> @errors Never panics; invalid LS-MODE sets CAH-ERR-INVAL.
       PROCEDURE DIVISION USING LS-MODE LS-ERR-CODE LS-HTTP-STATUS
           LS-DETAIL-LEN LS-OP-NAME CAH-ERROR.
      *> @paragraph MAIN-ENTRY Dispatch reset, set+format, or reformat.
       MAIN-ENTRY.
           EVALUATE LS-MODE
               WHEN 0
                   PERFORM RESET-ERROR
               WHEN 1
                   PERFORM SET-AND-FORMAT-ERROR
               WHEN 2
                   PERFORM FORMAT-EXISTING-ERROR
               WHEN OTHER
                   MOVE "CAHERR01" TO CAH-ERR-TAG
                   MOVE -1 TO CAH-ERR-CODE
                   MOVE 1 TO CAH-ERR-CATEGORY
                   MOVE 0 TO CAH-ERR-RESERVED
                   MOVE 0 TO CAH-ERR-HTTP-STATUS
                   MOVE 0 TO CAH-ERR-DETAIL-LEN
                   MOVE "CAHERRF" TO CAH-ERR-OP
                   PERFORM RESOLVE-VARIANT-INFO
                   PERFORM BUILD-MESSAGE-TEXT
           END-EVALUATE
           GOBACK.
      *> @paragraph RESET-ERROR Initialize CAH-ERROR to clean CAH-OK.
       RESET-ERROR.
           MOVE "CAHERR01" TO CAH-ERR-TAG
           MOVE 0 TO CAH-ERR-CODE
           MOVE 0 TO CAH-ERR-CATEGORY
           MOVE 0 TO CAH-ERR-RESERVED
           MOVE 0 TO CAH-ERR-HTTP-STATUS
           MOVE 0 TO CAH-ERR-DETAIL-LEN
           MOVE LS-OP-NAME TO CAH-ERR-OP
           MOVE "OK" TO CAH-ERR-MSG.
      *> @paragraph SET-AND-FORMAT-ERROR Populate fields and build msg.
       SET-AND-FORMAT-ERROR.
           MOVE "CAHERR01" TO CAH-ERR-TAG
           MOVE LS-ERR-CODE TO CAH-ERR-CODE
           MOVE 0 TO CAH-ERR-RESERVED
           MOVE LS-HTTP-STATUS TO CAH-ERR-HTTP-STATUS
           MOVE LS-DETAIL-LEN TO CAH-ERR-DETAIL-LEN
           MOVE LS-OP-NAME TO CAH-ERR-OP
           PERFORM RESOLVE-VARIANT-INFO
           PERFORM BUILD-MESSAGE-TEXT.
      *> @paragraph FORMAT-EXISTING-ERROR Recompute category and msg.
       FORMAT-EXISTING-ERROR.
           IF NOT CAH-ERR-TAG-VALID
               MOVE "CAHERR01" TO CAH-ERR-TAG
               MOVE -2002 TO CAH-ERR-CODE
               MOVE "CAHERRF" TO CAH-ERR-OP
           END-IF
           PERFORM RESOLVE-VARIANT-INFO
           PERFORM BUILD-MESSAGE-TEXT.
      *> @paragraph RESOLVE-VARIANT-INFO Map CAH-ERR-CODE to cat & text.
       RESOLVE-VARIANT-INFO.
           EVALUATE TRUE
               WHEN CAH-OK
                   MOVE 0 TO CAH-ERR-CATEGORY
                   MOVE "OK" TO WS-DESC-TEXT
               WHEN CAH-ERR-INVAL
                   MOVE 1 TO CAH-ERR-CATEGORY
                   MOVE "Invalid argument" TO WS-DESC-TEXT
               WHEN CAH-ERR-NOMEM
                   MOVE 2 TO CAH-ERR-CATEGORY
                   MOVE "Out of memory" TO WS-DESC-TEXT
               WHEN CAH-ERR-IO
                   MOVE 3 TO CAH-ERR-CATEGORY
                   MOVE "Network or I/O failure" TO WS-DESC-TEXT
               WHEN CAH-ERR-NOTSUP
                   MOVE 1 TO CAH-ERR-CATEGORY
                   MOVE "Operation not supported" TO WS-DESC-TEXT
               WHEN CAH-ERR-TIMEOUT
                   MOVE 6 TO CAH-ERR-CATEGORY
                   MOVE "Operation timed out" TO WS-DESC-TEXT
               WHEN CAH-ERR-SYSCALL
                   MOVE 8 TO CAH-ERR-CATEGORY
                   MOVE "Underlying OS syscall failed" TO WS-DESC-TEXT
               WHEN CAH-ERR-WS-FRAMING
                   MOVE 4 TO CAH-ERR-CATEGORY
                   MOVE "WebSocket framing violation" TO WS-DESC-TEXT
               WHEN CAH-ERR-WS-HANDSHAKE
                   MOVE 4 TO CAH-ERR-CATEGORY
                   MOVE "WebSocket handshake failed" TO WS-DESC-TEXT
               WHEN CAH-ERR-SSE-PARSE
                   MOVE 4 TO CAH-ERR-CATEGORY
                   MOVE "SSE stream parse error" TO WS-DESC-TEXT
               WHEN CAH-ERR-SSE-OOM
                   MOVE 2 TO CAH-ERR-CATEGORY
                   MOVE "SSE stream buffer limit hit" TO WS-DESC-TEXT
               WHEN CAH-ERR-WS-CLOSED
                   MOVE 4 TO CAH-ERR-CATEGORY
                   MOVE "WebSocket session closed" TO WS-DESC-TEXT
               WHEN CAH-ERR-ACCES
                   MOVE 5 TO CAH-ERR-CATEGORY
                   MOVE "Permission or TLS verification denied"
                       TO WS-DESC-TEXT
               WHEN CAH-ERR-EXIST
                   MOVE 1 TO CAH-ERR-CATEGORY
                   MOVE "Target resource already exists"
                       TO WS-DESC-TEXT
               WHEN CAH-ERR-LOOP
                   MOVE 4 TO CAH-ERR-CATEGORY
                   MOVE "Redirect loop limit exceeded" TO WS-DESC-TEXT
               WHEN CAH-ERR-MSGSIZE
                   MOVE 4 TO CAH-ERR-CATEGORY
                   MOVE "Message or frame exceeds limit"
                       TO WS-DESC-TEXT
               WHEN CAH-ERR-CONNREFUSED
                   MOVE 3 TO CAH-ERR-CATEGORY
                   MOVE "Remote connection refused" TO WS-DESC-TEXT
               WHEN CAH-ERR-HOSTUNREACH
                   MOVE 3 TO CAH-ERR-CATEGORY
                   MOVE "Destination host unreachable" TO WS-DESC-TEXT
               WHEN CAH-ERR-CANCELED
                   MOVE 7 TO CAH-ERR-CATEGORY
                   MOVE "Operation canceled by caller" TO WS-DESC-TEXT
               WHEN CAH-ERR-NULL-HANDLE
                   MOVE 1 TO CAH-ERR-CATEGORY
                   MOVE "Uninitialized or NULL handle" TO WS-DESC-TEXT
               WHEN CAH-ERR-BAD-TAG
                   MOVE 1 TO CAH-ERR-CATEGORY
                   MOVE "Magic handle or buffer tag mismatch"
                       TO WS-DESC-TEXT
               WHEN CAH-ERR-STALE-GEN
                   MOVE 1 TO CAH-ERR-CATEGORY
                   MOVE "Stale handle generation (use-after-free)"
                       TO WS-DESC-TEXT
               WHEN CAH-ERR-BUF-TRUNCATED
                   MOVE 1 TO CAH-ERR-CATEGORY
                   MOVE "Caller buffer truncated" TO WS-DESC-TEXT
               WHEN CAH-ERR-INVALID-LEN
                   MOVE 1 TO CAH-ERR-CATEGORY
                   MOVE "Buffer length exceeds capacity"
                       TO WS-DESC-TEXT
               WHEN CAH-ERR-CALLBACK
                   MOVE 1 TO CAH-ERR-CATEGORY
                   MOVE "COBOL callback invocation failed"
                       TO WS-DESC-TEXT
               WHEN CAH-ERR-REGISTRY-FULL
                   MOVE 2 TO CAH-ERR-CATEGORY
                   MOVE "Handle registry capacity exhausted"
                       TO WS-DESC-TEXT
               WHEN CAH-ERR-UTF8-INVAL
                   MOVE 1 TO CAH-ERR-CATEGORY
                   MOVE "Invalid UTF-8 byte sequence" TO WS-DESC-TEXT
               WHEN CAH-ERR-QUEUE-EMPTY
                   MOVE 1 TO CAH-ERR-CATEGORY
                   MOVE "Pull event ring queue empty" TO WS-DESC-TEXT
               WHEN OTHER
                   MOVE 3 TO CAH-ERR-CATEGORY
                   MOVE "Unclassified transport/OS error"
                       TO WS-DESC-TEXT
           END-EVALUATE.
      *> @paragraph BUILD-MESSAGE-TEXT Assemble CAH-ERR-MSG diagnostic.
       BUILD-MESSAGE-TEXT.
           MOVE SPACES TO CAH-ERR-MSG
           MOVE CAH-ERR-OP TO WS-OP-CLEAN
           IF WS-OP-CLEAN = SPACES
               MOVE "CAH" TO WS-OP-CLEAN
           END-IF
           MOVE 32 TO WS-OP-LEN
           PERFORM UNTIL WS-OP-LEN = 1
               OR WS-OP-CLEAN(WS-OP-LEN:1) NOT = SPACE
               SUBTRACT 1 FROM WS-OP-LEN
               END-SUBTRACT
           END-PERFORM
           MOVE 48 TO WS-DESC-LEN
           PERFORM UNTIL WS-DESC-LEN = 1
               OR WS-DESC-TEXT(WS-DESC-LEN:1) NOT = SPACE
               SUBTRACT 1 FROM WS-DESC-LEN
               END-SUBTRACT
           END-PERFORM
           MOVE CAH-ERR-CODE TO WS-CODE-DISP
           MOVE 1 TO WS-PTR
           STRING "[" DELIMITED BY SIZE
                  WS-OP-CLEAN(1:WS-OP-LEN) DELIMITED BY SIZE
                  "] (" DELIMITED BY SIZE
                  WS-CODE-DISP DELIMITED BY SIZE
                  ") " DELIMITED BY SIZE
                  WS-DESC-TEXT(1:WS-DESC-LEN) DELIMITED BY SIZE
                  INTO CAH-ERR-MSG WITH POINTER WS-PTR
           END-STRING
           IF CAH-ERR-HTTP-STATUS > 0
               MOVE CAH-ERR-HTTP-STATUS TO WS-HTTP-DISP
               STRING " [HTTP " DELIMITED BY SIZE
                      WS-HTTP-DISP(8:3) DELIMITED BY SIZE
                      "]" DELIMITED BY SIZE
                      INTO CAH-ERR-MSG WITH POINTER WS-PTR
               END-STRING
           END-IF
           IF CAH-ERR-DETAIL-LEN > 0
               MOVE CAH-ERR-DETAIL-LEN TO WS-LEN-DISP
               STRING " [need=" DELIMITED BY SIZE
                      WS-LEN-DISP DELIMITED BY SIZE
                      "]" DELIMITED BY SIZE
                      INTO CAH-ERR-MSG WITH POINTER WS-PTR
               END-STRING
           END-IF.
       END PROGRAM CAHERRF.

      *> @module CAHERRST
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHERRST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-MODE Reset mode constant (0).
       01  WS-MODE                       PIC S9(4) COMP-5 VALUE 0.
      *> @record WS-ZERO-ERR Zero error code constant.
       01  WS-ZERO-ERR                   PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-ZERO-HTTP Zero HTTP status constant.
       01  WS-ZERO-HTTP                  PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-ZERO-U32 Zero u32 constant.
       01  WS-ZERO-U32                   PIC 9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
      *> @record LS-OP-NAME Originating 32-char operation name.
       01  LS-OP-NAME                    PIC X(32).
       COPY "cah-err.cpy".
      *> @subprogram CAHERRST Reset CAH-ERROR to clean CAH-OK state.
      *> @param LS-OP-NAME Originating operation identifier.
      *> @param CAH-ERROR Target unified error envelope.
      *> @return Initializes CAH-ERROR to CAH-OK.
      *> @errors Never fails.
       PROCEDURE DIVISION USING LS-OP-NAME CAH-ERROR.
      *> @paragraph MAIN-ENTRY Delegate to CAHERRF mode 0.
       MAIN-ENTRY.
           CALL "CAHERRF" USING WS-MODE WS-ZERO-ERR WS-ZERO-HTTP
               WS-ZERO-U32 LS-OP-NAME CAH-ERROR
           END-CALL
           GOBACK.
       END PROGRAM CAHERRST.

      *> @module CAHERRFC
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHERRFC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-MODE Set+format mode constant (1).
       01  WS-MODE                       PIC S9(4) COMP-5 VALUE 1.
      *> @record WS-NORM-CODE Normalized COBOL code from C helper.
       01  WS-NORM-CODE                  PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-NORM-CAT Normalized category from C helper.
       01  WS-NORM-CAT                   PIC S9(4) COMP-5 VALUE 0.
      *> @record WS-ZERO-HTTP Zero HTTP status constant.
       01  WS-ZERO-HTTP                  PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-ZERO-U32 Zero detail length constant.
       01  WS-ZERO-U32                   PIC 9(9) COMP-5 VALUE 0.
      *> @record WS-RC Subprogram return status.
       01  WS-RC                         PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
      *> @record LS-C-ERR Raw C c_abstract_http_error_t integer.
       01  LS-C-ERR                      PIC S9(9) COMP-5.
      *> @record LS-OP-NAME Originating 32-char operation name.
       01  LS-OP-NAME                    PIC X(32).
       COPY "cah-err.cpy".
      *> @subprogram CAHERRFC Normalize C error into CAH-ERROR.
      *> @param LS-C-ERR Upstream c_abstract_http_error_t code.
      *> @param LS-OP-NAME Originating operation identifier.
      *> @param CAH-ERROR Target unified error envelope.
      *> @return Normalizes OS errno and formats CAH-ERROR.
      *> @errors Never panics.
       PROCEDURE DIVISION USING LS-C-ERR LS-OP-NAME CAH-ERROR.
      *> @paragraph MAIN-ENTRY Normalize via cah_normalize_error.
       MAIN-ENTRY.
           CALL "cah_normalize_error" USING BY VALUE LS-C-ERR
               BY REFERENCE WS-NORM-CODE BY REFERENCE WS-NORM-CAT
               RETURNING WS-RC
           END-CALL
           CALL "CAHERRF" USING WS-MODE WS-NORM-CODE WS-ZERO-HTTP
               WS-ZERO-U32 LS-OP-NAME CAH-ERROR
           END-CALL
           GOBACK.
       END PROGRAM CAHERRFC.

      *> @module CAHERRFM
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHERRFM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-MODE Reformat-existing mode constant (2).
       01  WS-MODE                       PIC S9(4) COMP-5 VALUE 2.
      *> @record WS-ZERO-ERR Zero error code constant.
       01  WS-ZERO-ERR                   PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-ZERO-HTTP Zero HTTP status constant.
       01  WS-ZERO-HTTP                  PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-ZERO-U32 Zero u32 constant.
       01  WS-ZERO-U32                   PIC 9(9) COMP-5 VALUE 0.
      *> @record WS-DUMMY-OP Placeholder op name.
       01  WS-DUMMY-OP                   PIC X(32) VALUE SPACES.
       LINKAGE SECTION.
       COPY "cah-err.cpy".
      *> @subprogram CAHERRFM Reformat existing CAH-ERROR message.
      *> @param CAH-ERROR Target unified error envelope.
      *> @return Recomputes category and human-readable CAH-ERR-MSG.
      *> @errors Sets CAH-ERR-BAD-TAG if CAH-ERR-TAG is invalid.
       PROCEDURE DIVISION USING CAH-ERROR.
      *> @paragraph MAIN-ENTRY Delegate to CAHERRF mode 2.
       MAIN-ENTRY.
           CALL "CAHERRF" USING WS-MODE WS-ZERO-ERR WS-ZERO-HTTP
               WS-ZERO-U32 WS-DUMMY-OP CAH-ERROR
           END-CALL
           GOBACK.
       END PROGRAM CAHERRFM.
