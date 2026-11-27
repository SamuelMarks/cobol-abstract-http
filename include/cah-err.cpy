      *> @file cah-err.cpy
      *> @brief Single unified error enum for cobol-abstract-http.
      *> @module CAH-ERROR
      *> @details Defines the canonical 184-byte 01 CAH-ERROR record
      *>          with 8-byte magic tag validation, exhaustive 88-level
      *>          condition names for all 19 c_abstract_http_error_t
      *>          variants (with portable cross-OS errno normalization)
      *>          plus 9 FFI/strong-typing error codes, category codes,
      *>          HTTP status, truncation detail length, op, and msg.
      *> @record CAH-ERROR Canonical strongly-typed error sum record.
       01  CAH-ERROR.
      *> @field CAH-ERR-TAG Magic type-safety tag ('CAHERR01').
           05  CAH-ERR-TAG               PIC X(8) VALUE "CAHERR01".
      *> @field CAH-ERR-TAG-VALID Condition confirming valid error tag.
               88  CAH-ERR-TAG-VALID              VALUE "CAHERR01".
      *> @field CAH-ERR-CODE Discriminated error enum variant code.
           05  CAH-ERR-CODE              PIC S9(9) COMP-5 VALUE 0.
      *> @field CAH-OK Operation succeeded (C_ABSTRACT_HTTP_SUCCESS).
               88  CAH-OK                         VALUE 0.
      *> @field CAH-ERR-INVAL Invalid argument (-1).
               88  CAH-ERR-INVAL                  VALUE -1.
      *> @field CAH-ERR-NOMEM Out of memory (-2).
               88  CAH-ERR-NOMEM                  VALUE -2.
      *> @field CAH-ERR-IO Network or I/O failure (-3).
               88  CAH-ERR-IO                     VALUE -3.
      *> @field CAH-ERR-NOTSUP Operation not supported (-4).
               88  CAH-ERR-NOTSUP                 VALUE -4.
      *> @field CAH-ERR-TIMEOUT Operation timed out (-5).
               88  CAH-ERR-TIMEOUT                VALUE -5.
      *> @field CAH-ERR-SYSCALL Underlying OS syscall failed (-6).
               88  CAH-ERR-SYSCALL                VALUE -6.
      *> @field CAH-ERR-WS-FRAMING WebSocket framing violation (-1001).
               88  CAH-ERR-WS-FRAMING             VALUE -1001.
      *> @field CAH-ERR-WS-HANDSHAKE WebSocket handshake fail (-1002).
               88  CAH-ERR-WS-HANDSHAKE           VALUE -1002.
      *> @field CAH-ERR-SSE-PARSE SSE stream parse error (-1003).
               88  CAH-ERR-SSE-PARSE              VALUE -1003.
      *> @field CAH-ERR-SSE-OOM SSE stream buffer limit hit (-1004).
               88  CAH-ERR-SSE-OOM                VALUE -1004.
      *> @field CAH-ERR-WS-CLOSED WebSocket session closed (-1005).
               88  CAH-ERR-WS-CLOSED              VALUE -1005.
      *> @field CAH-ERR-ACCES Permission or TLS verify denied (-1101).
               88  CAH-ERR-ACCES                  VALUE -1101.
      *> @field CAH-ERR-EXIST Target resource already exists (-1102).
               88  CAH-ERR-EXIST                  VALUE -1102.
      *> @field CAH-ERR-LOOP Redirect loop limit exceeded (-1103).
               88  CAH-ERR-LOOP                   VALUE -1103.
      *> @field CAH-ERR-MSGSIZE Message or frame too large (-1104).
               88  CAH-ERR-MSGSIZE                VALUE -1104.
      *> @field CAH-ERR-CONNREFUSED Remote connection refused (-1105).
               88  CAH-ERR-CONNREFUSED            VALUE -1105.
      *> @field CAH-ERR-HOSTUNREACH Destination unreachable (-1106).
               88  CAH-ERR-HOSTUNREACH            VALUE -1106.
      *> @field CAH-ERR-CANCELED Operation canceled by caller (-1107).
               88  CAH-ERR-CANCELED               VALUE -1107.
      *> @field CAH-ERR-NULL-HANDLE Zero slot or NULL handle (-2001).
               88  CAH-ERR-NULL-HANDLE            VALUE -2001.
      *> @field CAH-ERR-BAD-TAG Handle/buffer tag mismatch (-2002).
               88  CAH-ERR-BAD-TAG                VALUE -2002.
      *> @field CAH-ERR-STALE-GEN Stale handle generation (-2003).
               88  CAH-ERR-STALE-GEN              VALUE -2003.
      *> @field CAH-ERR-BUF-TRUNCATED Caller buffer too small (-2004).
               88  CAH-ERR-BUF-TRUNCATED          VALUE -2004.
      *> @field CAH-ERR-INVALID-LEN Length exceeds capacity (-2005).
               88  CAH-ERR-INVALID-LEN            VALUE -2005.
      *> @field CAH-ERR-CALLBACK COBOL callback failure (-2006).
               88  CAH-ERR-CALLBACK               VALUE -2006.
      *> @field CAH-ERR-REGISTRY-FULL Handle table exhausted (-2007).
               88  CAH-ERR-REGISTRY-FULL          VALUE -2007.
      *> @field CAH-ERR-UTF8-INVAL Invalid UTF-8 byte sequence (-2008).
               88  CAH-ERR-UTF8-INVAL             VALUE -2008.
      *> @field CAH-ERR-QUEUE-EMPTY Pull event queue is empty (-2009).
               88  CAH-ERR-QUEUE-EMPTY            VALUE -2009.
      *> @field CAH-ERR-CATEGORY High-level error domain category.
           05  CAH-ERR-CATEGORY          PIC S9(4) COMP-5 VALUE 0.
      *> @field CAH-CAT-NONE No error category (0).
               88  CAH-CAT-NONE                   VALUE 0.
      *> @field CAH-CAT-VALIDATION Input/type/tag validation (1).
               88  CAH-CAT-VALIDATION             VALUE 1.
      *> @field CAH-CAT-MEMORY Heap or registry memory exhaustion (2).
               88  CAH-CAT-MEMORY                 VALUE 2.
      *> @field CAH-CAT-TRANSPORT Socket, DNS, or I/O transport (3).
               88  CAH-CAT-TRANSPORT              VALUE 3.
      *> @field CAH-CAT-PROTOCOL HTTP/WS/SSE protocol framing (4).
               88  CAH-CAT-PROTOCOL               VALUE 4.
      *> @field CAH-CAT-SECURITY TLS, auth, or permission error (5).
               88  CAH-CAT-SECURITY               VALUE 5.
      *> @field CAH-CAT-TIMEOUT Connect/read/write timeout (6).
               88  CAH-CAT-TIMEOUT                VALUE 6.
      *> @field CAH-CAT-CANCELED Cooperative cancellation (7).
               88  CAH-CAT-CANCELED               VALUE 7.
      *> @field CAH-CAT-MODALITY Loop/thread/coro/actor/IPC error (8).
               88  CAH-CAT-MODALITY               VALUE 8.
      *> @field CAH-ERR-RESERVED Explicit 2-byte ABI alignment pad.
           05  CAH-ERR-RESERVED          PIC S9(4) COMP-5 VALUE 0.
      *> @field CAH-ERR-HTTP-STATUS Associated HTTP status code or 0.
           05  CAH-ERR-HTTP-STATUS       PIC S9(9) COMP-5 VALUE 0.
      *> @field CAH-ERR-DETAIL-LEN Required byte length on truncation.
           05  CAH-ERR-DETAIL-LEN        PIC 9(9) COMP-5 VALUE 0.
      *> @field CAH-ERR-OP Originating COBOL or C operation name.
           05  CAH-ERR-OP                PIC X(32) VALUE SPACES.
      *> @field CAH-ERR-MSG Human-readable diagnostic message text.
           05  CAH-ERR-MSG               PIC X(128) VALUE SPACES.
