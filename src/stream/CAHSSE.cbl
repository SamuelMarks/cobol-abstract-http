      *> @file CAHSSE.cbl
      *> @brief W3C Server-Sent Events (SSE) stream sync, async, and
      *>        pull-queue SDK subprograms for cobol-abstract-http.
      *> @module CAHSSE
      *> @details Provides CAHSSEI, CAHSSES, CAHSSEA, CAHSSEP, and
      *>          CAHSSEF supporting Last-Event-ID reconnection.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHSSEI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Selector 1 (sse_init).
       01  WS-OP                         PIC S9(9) COMP-5 VALUE 1.
      *> @record WS-RC C return status.
       01  WS-RC                         PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-RETRY-MS Initial reconnect timeout in ms.
       01  LS-RETRY-MS                   PIC S9(9) COMP-5.
      *> @record LS-LAST-ID-BUF Optional Last-Event-ID resume string.
       01  LS-LAST-ID-BUF                PIC X(1024).
       COPY "cah-err.cpy".
      *> @subprogram CAHSSEI Initialize W3C SSE stream on CAH-REQ-HDL.
      *> @param CAH-REQ-HDL Target HTTP request handle.
      *> @param LS-RETRY-MS Reconnection interval in milliseconds.
      *> @param CAH-BUF-DESC Optional Last-Event-ID CAH-BUF-DESC.
      *> @param LS-LAST-ID-BUF Last-Event-ID text buffer.
      *> @param CAH-SSE-HDL Output SSE handle envelope.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Populates CAH-SSE-HDL attached to CAH-REQ-HDL.
      *> @errors Sets CAH-ERR-BAD-TAG, CAH-ERR-INVAL, or CAH-ERR-NOMEM.
       PROCEDURE DIVISION USING CAH-REQ-HDL LS-RETRY-MS CAH-BUF-DESC
           LS-LAST-ID-BUF CAH-SSE-HDL CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_sse_op(1).
       MAIN-ENTRY.
           CALL "cah_ffi_sse_op" USING
               BY VALUE WS-OP
               BY REFERENCE CAH-SSE-HDL
               BY VALUE 0
               BY REFERENCE CAH-REQ-HDL
               BY VALUE LS-RETRY-MS
               BY REFERENCE CAH-BUF-DESC
               BY REFERENCE LS-LAST-ID-BUF
               BY VALUE 0
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHSSEI.

      *> @module CAHSSES
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHSSES.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Selector 2 (sse_sync_read_loop).
       01  WS-OP                         PIC S9(9) COMP-5 VALUE 2.
      *> @record WS-RC C return status.
       01  WS-RC                         PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-MAX-EVENTS Stop after N SSE events (0=until close).
       01  LS-MAX-EVENTS                 PIC S9(9) COMP-5.
       COPY "cah-err.cpy".
      *> @subprogram CAHSSES Run blocking W3C SSE stream read loop.
      *> @param CAH-CLIENT-HDL Executing HTTP client handle.
      *> @param CAH-SSE-HDL Initialized SSE stream handle.
      *> @param LS-MAX-EVENTS Auto-exit count (0 reads until stream
      *>  end).
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Connects, parses W3C SSE records, and queues events.
      *> @errors Sets CAH-ERR-SSE-PARSE, CAH-ERR-SSE-OOM, or IO.
       PROCEDURE DIVISION USING CAH-CLIENT-HDL CAH-SSE-HDL
           LS-MAX-EVENTS CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_sse_op(2).
       MAIN-ENTRY.
           CALL "cah_ffi_sse_op" USING
               BY VALUE WS-OP
               BY REFERENCE CAH-SSE-HDL
               BY REFERENCE CAH-CLIENT-HDL
               BY VALUE 0
               BY VALUE LS-MAX-EVENTS
               BY VALUE 0
               BY VALUE 0
               BY VALUE 0
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHSSES.

      *> @module CAHSSEA
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHSSEA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Selector 3 (sse_async_register).
       01  WS-OP                         PIC S9(9) COMP-5 VALUE 3.
      *> @record WS-ZERO Zero integer arg.
       01  WS-ZERO                       PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-RC C return status.
       01  WS-RC                         PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
       COPY "cah-err.cpy".
      *> @subprogram CAHSSEA Register SSE stream on async event loop.
      *> @param CAH-CLIENT-HDL Executing HTTP client handle.
      *> @param CAH-SSE-HDL Initialized SSE stream handle.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Attaches SSE stream parser onto client async loop.
      *> @errors Sets CAH-ERR-INVAL or CAH-ERR-IO on failure.
       PROCEDURE DIVISION USING CAH-CLIENT-HDL CAH-SSE-HDL CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_sse_op(3).
       MAIN-ENTRY.
           CALL "cah_ffi_sse_op" USING
               BY VALUE WS-OP
               BY REFERENCE CAH-SSE-HDL
               BY REFERENCE CAH-CLIENT-HDL
               BY VALUE 0
               BY VALUE WS-ZERO
               BY VALUE 0
               BY VALUE 0
               BY VALUE 0
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHSSEA.

      *> @module CAHSSEP
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHSSEP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Selector 4 (sse_poll).
       01  WS-OP                         PIC S9(9) COMP-5 VALUE 4.
      *> @record WS-ZERO Zero integer arg.
       01  WS-ZERO                       PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-RC C return status.
       01  WS-RC                         PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-EVENT-REC 168-byte CAH-EVENT-REC (id, event, len).
       01  LS-EVENT-REC                  PIC X(168).
      *> @record LS-DATA-BUF Destination SSE event data buffer.
       01  LS-DATA-BUF                   PIC X(65536).
       COPY "cah-err.cpy".
      *> @subprogram CAHSSEP Pop next queued W3C SSE event record.
      *> @param CAH-SSE-HDL Active SSE stream handle.
      *> @param LS-EVENT-REC Output CAH-EVENT-REC metadata record.
      *> @param CAH-BUF-DESC Output event data CAH-BUF-DESC.
      *> @param LS-DATA-BUF Output SSE event data buffer.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Dequeues next SSE event without blocking.
      *> @errors Sets CAH-ERR-QUEUE-EMPTY when no event is queued.
       PROCEDURE DIVISION USING CAH-SSE-HDL LS-EVENT-REC CAH-BUF-DESC
           LS-DATA-BUF CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_sse_op(4).
       MAIN-ENTRY.
           CALL "cah_ffi_sse_op" USING
               BY VALUE WS-OP
               BY REFERENCE CAH-SSE-HDL
               BY VALUE 0
               BY VALUE 0
               BY VALUE WS-ZERO
               BY REFERENCE CAH-BUF-DESC
               BY REFERENCE LS-DATA-BUF
               BY REFERENCE LS-EVENT-REC
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHSSEP.

      *> @module CAHSSEF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHSSEF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Selector 5 (sse_free).
       01  WS-OP                         PIC S9(9) COMP-5 VALUE 5.
      *> @record WS-ZERO Zero integer arg.
       01  WS-ZERO                       PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-RC C return status.
       01  WS-RC                         PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
       COPY "cah-err.cpy".
      *> @subprogram CAHSSEF Destroy and unregister CAH-SSE-HDL.
      *> @param CAH-SSE-HDL SSE stream handle to release.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Releases SSE parser state and bumps slot generation.
      *> @errors Sets CAH-ERR-STALE-GEN on double-free.
       PROCEDURE DIVISION USING CAH-SSE-HDL CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_sse_op(5).
       MAIN-ENTRY.
           CALL "cah_ffi_sse_op" USING
               BY VALUE WS-OP
               BY REFERENCE CAH-SSE-HDL
               BY VALUE 0
               BY VALUE 0
               BY VALUE WS-ZERO
               BY VALUE 0
               BY VALUE 0
               BY VALUE 0
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHSSEF.
