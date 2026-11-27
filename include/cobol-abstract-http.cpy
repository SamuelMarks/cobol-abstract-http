      *> @file cobol-abstract-http.cpy
      *> @brief Master Dual Fixed/Free COBOL SDK copybook for
      *>        cobol-abstract-http (COBOL-85, 2002, 2014, 2023).
      *> @module COBOL-ABSTRACT-HTTP
      *> @details Aggregates the unified CAH-ERROR sum record, all 22
      *>          generation-counted handle envelopes, CAH-BUF-DESC,
      *>          and the 168-byte CAH-EVENT-REC callback/poll record.
       COPY "cah-err.cpy".
       COPY "cah-types.cpy".
      *> @record CAH-EVENT-REC Polled/callback event wire envelope.
       01  CAH-EVENT-REC.
      *> @field CAH-EV-KIND Discriminated event kind (0..13).
           05  CAH-EV-KIND               PIC S9(9) COMP-5 VALUE 0.
      *> @field CAH-EV-IS-NONE Empty event slot (0).
               88  CAH-EV-IS-NONE                 VALUE 0.
      *> @field CAH-EV-IS-CHUNK HTTP download body chunk (1).
               88  CAH-EV-IS-CHUNK                VALUE 1.
      *> @field CAH-EV-IS-PROGRESS Transfer progress update (2).
               88  CAH-EV-IS-PROGRESS             VALUE 2.
      *> @field CAH-EV-IS-WS-MSG RFC 6455 WebSocket frame (3).
               88  CAH-EV-IS-WS-MSG               VALUE 3.
      *> @field CAH-EV-IS-WS-ERR WebSocket error event (4).
               88  CAH-EV-IS-WS-ERR               VALUE 4.
      *> @field CAH-EV-IS-WS-CLOSE WebSocket close frame (5).
               88  CAH-EV-IS-WS-CLOSE             VALUE 5.
      *> @field CAH-EV-IS-SSE-EVT W3C SSE data event (6).
               88  CAH-EV-IS-SSE-EVT              VALUE 6.
      *> @field CAH-EV-IS-SSE-ERR SSE stream error event (7).
               88  CAH-EV-IS-SSE-ERR              VALUE 7.
      *> @field CAH-EV-IS-SSE-CLOSE SSE stream close event (8).
               88  CAH-EV-IS-SSE-CLOSE            VALUE 8.
      *> @field CAH-EV-IS-LOOP-FD Event loop FD readiness (9).
               88  CAH-EV-IS-LOOP-FD              VALUE 9.
      *> @field CAH-EV-IS-LOOP-TMR Event loop timer fired (10).
               88  CAH-EV-IS-LOOP-TMR             VALUE 10.
      *> @field CAH-EV-IS-TASK-RUN Worker thread task run (11).
               88  CAH-EV-IS-TASK-RUN             VALUE 11.
      *> @field CAH-EV-IS-CORO-RUN Coroutine entry run (12).
               88  CAH-EV-IS-CORO-RUN             VALUE 12.
      *> @field CAH-EV-IS-ACTOR-MSG Actor mailbox message (13).
               88  CAH-EV-IS-ACTOR-MSG            VALUE 13.
      *> @field CAH-EV-OPCODE-OR-FD WS opcode, FD, timer ID, msg type.
           05  CAH-EV-OPCODE-OR-FD       PIC S9(9) COMP-5 VALUE 0.
      *> @field CAH-EV-STATUS-CODE Close/error code or event mask.
           05  CAH-EV-STATUS-CODE        PIC S9(9) COMP-5 VALUE 0.
      *> @field CAH-EV-IS-FIN Non-zero when WS FIN bit is set.
           05  CAH-EV-IS-FIN             PIC S9(9) COMP-5 VALUE 0.
      *> @field CAH-EV-CURRENT-B Progress current transferred bytes.
           05  CAH-EV-CURRENT-B          PIC 9(18) COMP-5 VALUE 0.
      *> @field CAH-EV-TOTAL-B Progress expected total bytes.
           05  CAH-EV-TOTAL-B            PIC 9(18) COMP-5 VALUE 0.
      *> @field CAH-EV-PAYLOAD-LEN Actual byte length of payload.
           05  CAH-EV-PAYLOAD-LEN        PIC 9(9) COMP-5 VALUE 0.
      *> @field CAH-EV-RESERVED Explicit 4-byte 64-bit alignment pad.
           05  CAH-EV-RESERVED           PIC 9(9) COMP-5 VALUE 0.
      *> @field CAH-EV-ID-BUF Space-padded SSE id or actor name.
           05  CAH-EV-ID-BUF             PIC X(64) VALUE SPACES.
      *> @field CAH-EV-EVENT-BUF Space-padded SSE event type name.
           05  CAH-EV-EVENT-BUF          PIC X(64) VALUE SPACES.
      *> @record CAH-CONSTANTS Portable HTTP method and opcode values.
       01  CAH-CONSTANTS.
      *> @field CAH-METH-GET HTTP GET method (0).
           05  CAH-METH-GET              PIC S9(9) COMP-5 VALUE 0.
      *> @field CAH-METH-POST HTTP POST method (1).
           05  CAH-METH-POST             PIC S9(9) COMP-5 VALUE 1.
      *> @field CAH-METH-PUT HTTP PUT method (2).
           05  CAH-METH-PUT              PIC S9(9) COMP-5 VALUE 2.
      *> @field CAH-METH-DELETE HTTP DELETE method (3).
           05  CAH-METH-DELETE           PIC S9(9) COMP-5 VALUE 3.
      *> @field CAH-METH-PATCH HTTP PATCH method (4).
           05  CAH-METH-PATCH            PIC S9(9) COMP-5 VALUE 4.
      *> @field CAH-METH-HEAD HTTP HEAD method (5).
           05  CAH-METH-HEAD             PIC S9(9) COMP-5 VALUE 5.
      *> @field CAH-METH-OPTIONS HTTP OPTIONS method (6).
           05  CAH-METH-OPTIONS          PIC S9(9) COMP-5 VALUE 6.
      *> @field CAH-METH-TRACE HTTP TRACE method (7).
           05  CAH-METH-TRACE            PIC S9(9) COMP-5 VALUE 7.
      *> @field CAH-METH-QUERY HTTP QUERY method (8).
           05  CAH-METH-QUERY            PIC S9(9) COMP-5 VALUE 8.
      *> @field CAH-METH-CONNECT HTTP CONNECT method (9).
           05  CAH-METH-CONNECT          PIC S9(9) COMP-5 VALUE 9.
      *> @field CAH-WS-OP-TEXT RFC 6455 UTF-8 text frame (1).
           05  CAH-WS-OP-TEXT            PIC S9(9) COMP-5 VALUE 1.
      *> @field CAH-WS-OP-BINARY RFC 6455 binary frame (2).
           05  CAH-WS-OP-BINARY          PIC S9(9) COMP-5 VALUE 2.
      *> @field CAH-WS-OP-CLOSE RFC 6455 close frame (8).
           05  CAH-WS-OP-CLOSE           PIC S9(9) COMP-5 VALUE 8.
      *> @field CAH-WS-OP-PING RFC 6455 ping frame (9).
           05  CAH-WS-OP-PING            PIC S9(9) COMP-5 VALUE 9.
      *> @field CAH-WS-OP-PONG RFC 6455 pong frame (10).
           05  CAH-WS-OP-PONG            PIC S9(9) COMP-5 VALUE 10.
