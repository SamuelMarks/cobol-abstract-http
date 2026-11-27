      *> @file CAHWS.cbl
      *> @brief RFC 6455 WebSocket full-duplex sync, async, and pull
      *>        SDK subprograms for cobol-abstract-http.
      *> @module CAHWS
      *> @details Provides CAHWSIN, CAHWSTL, CAHWSSL, CAHWSAC, CAHWSAR,
      *>          CAHWSSD, CAHWSSA, CAHWSPL, CAHWSCL, and CAHWSFR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHWSIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Selector 1 (ws_init).
       01  WS-OP                         PIC S9(9) COMP-5 VALUE 1.
      *> @record WS-RC C return status.
       01  WS-RC                         PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-MASK-PREF 1 to mask client frames, 0 otherwise.
       01  LS-MASK-PREF                  PIC S9(9) COMP-5.
      *> @record LS-SUBPROTO-BUF Optional comma-separated subprotocols.
       01  LS-SUBPROTO-BUF               PIC X(1024).
       COPY "cah-err.cpy".
      *> @subprogram CAHWSIN Initialize RFC 6455 WebSocket session.
      *> @param CAH-REQ-HDL Target HTTP request handle.
      *> @param LS-MASK-PREF Client frame masking flag (1=mask).
      *> @param CAH-BUF-DESC Optional subprotocols CAH-BUF-DESC.
      *> @param LS-SUBPROTO-BUF Subprotocols text buffer.
      *> @param CAH-WS-HDL Output WebSocket session handle envelope.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Populates CAH-WS-HDL attached to CAH-REQ-HDL.
      *> @errors Sets CAH-ERR-BAD-TAG, CAH-ERR-INVAL, or CAH-ERR-NOMEM.
       PROCEDURE DIVISION USING CAH-REQ-HDL LS-MASK-PREF CAH-BUF-DESC
           LS-SUBPROTO-BUF CAH-WS-HDL CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_ws_op(1).
       MAIN-ENTRY.
           CALL "cah_ffi_ws_op" USING
               BY VALUE WS-OP
               BY REFERENCE CAH-WS-HDL
               BY VALUE 0
               BY REFERENCE CAH-REQ-HDL
               BY VALUE LS-MASK-PREF
               BY REFERENCE CAH-BUF-DESC
               BY REFERENCE LS-SUBPROTO-BUF
               BY VALUE 0
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHWSIN.

      *> @module CAHWSTL
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHWSTL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Selector 2 (ws_set_tls_hooks default).
       01  WS-OP                         PIC S9(9) COMP-5 VALUE 2.
      *> @record WS-ZERO Zero integer arg.
       01  WS-ZERO                       PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-RC C return status.
       01  WS-RC                         PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
       COPY "cah-err.cpy".
      *> @subprogram CAHWSTL Reset WebSocket TLS provider hooks.
      *> @param CAH-WS-HDL Target WebSocket session handle.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Restores default TLS hooks for wss:// connections.
      *> @errors Sets CAH-ERR-BAD-TAG or CAH-ERR-STALE-GEN on misuse.
       PROCEDURE DIVISION USING CAH-WS-HDL CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_ws_op(2).
       MAIN-ENTRY.
           CALL "cah_ffi_ws_op" USING
               BY VALUE WS-OP
               BY REFERENCE CAH-WS-HDL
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
       END PROGRAM CAHWSTL.

      *> @module CAHWSSL
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHWSSL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Selector 3 (ws_sync_read_loop).
       01  WS-OP                         PIC S9(9) COMP-5 VALUE 3.
      *> @record WS-RC C return status.
       01  WS-RC                         PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-MAX-EVENTS Auto-exit after N events (0=until close).
       01  LS-MAX-EVENTS                 PIC S9(9) COMP-5.
       COPY "cah-err.cpy".
      *> @subprogram CAHWSSL Run synchronous WebSocket frame read loop.
      *> @param CAH-CLIENT-HDL Executing HTTP client handle.
      *> @param CAH-WS-HDL Connected WebSocket handle.
      *> @param LS-MAX-EVENTS Stop after N frames (0=until EOF/close).
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Reads frames and enqueues/dispatches WS events.
      *> @errors Sets CAH-ERR-WS-FRAMING, CAH-ERR-WS-CLOSED, or IO.
       PROCEDURE DIVISION USING CAH-CLIENT-HDL CAH-WS-HDL
           LS-MAX-EVENTS CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_ws_op(3).
       MAIN-ENTRY.
           CALL "cah_ffi_ws_op" USING
               BY VALUE WS-OP
               BY REFERENCE CAH-WS-HDL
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
       END PROGRAM CAHWSSL.

      *> @module CAHWSAC
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHWSAC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Selector 4 (ws_async_connect).
       01  WS-OP                         PIC S9(9) COMP-5 VALUE 4.
      *> @record WS-RC C return status.
       01  WS-RC                         PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-SYNC-ONLY 1 to upgrade without loop registration.
       01  LS-SYNC-ONLY                  PIC S9(9) COMP-5.
       COPY "cah-err.cpy".
      *> @subprogram CAHWSAC Perform RFC 6455 101 Switching Protocols.
      *> @param CAH-CLIENT-HDL Executing HTTP client handle.
      *> @param CAH-WS-HDL Initialized WebSocket handle.
      *> @param LS-SYNC-ONLY 0=attach event loop, 1=sync upgrade only.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Performs HTTP/1.1 101 upgrade handshake.
      *> @errors Sets CAH-ERR-WS-HANDSHAKE or CAH-ERR-IO on failure.
       PROCEDURE DIVISION USING CAH-CLIENT-HDL CAH-WS-HDL LS-SYNC-ONLY
           CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_ws_op(4).
       MAIN-ENTRY.
           CALL "cah_ffi_ws_op" USING
               BY VALUE WS-OP
               BY REFERENCE CAH-WS-HDL
               BY REFERENCE CAH-CLIENT-HDL
               BY VALUE 0
               BY VALUE LS-SYNC-ONLY
               BY VALUE 0
               BY VALUE 0
               BY VALUE 0
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHWSAC.

      *> @module CAHWSAR
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHWSAR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Selector 5 (ws_async_register).
       01  WS-OP                         PIC S9(9) COMP-5 VALUE 5.
      *> @record WS-ZERO Zero integer arg.
       01  WS-ZERO                       PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-RC C return status.
       01  WS-RC                         PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
       COPY "cah-err.cpy".
      *> @subprogram CAHWSAR Register WebSocket on async event loop.
      *> @param CAH-CLIENT-HDL Executing HTTP client handle.
      *> @param CAH-WS-HDL Connected WebSocket handle.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Registers non-blocking WS handlers on client loop.
      *> @errors Sets CAH-ERR-INVAL or CAH-ERR-IO on failure.
       PROCEDURE DIVISION USING CAH-CLIENT-HDL CAH-WS-HDL CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_ws_op(5).
       MAIN-ENTRY.
           CALL "cah_ffi_ws_op" USING
               BY VALUE WS-OP
               BY REFERENCE CAH-WS-HDL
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
       END PROGRAM CAHWSAR.

      *> @module CAHWSSD
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHWSSD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Selector 6 (ws_send).
       01  WS-OP                         PIC S9(9) COMP-5 VALUE 6.
      *> @record WS-RC C return status.
       01  WS-RC                         PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-OPCODE RFC 6455 opcode
      *>  (1=text,2=bin,9=ping,10=pong).
       01  LS-OPCODE                     PIC S9(9) COMP-5.
      *> @record LS-PAYLOAD-BUF Outgoing frame payload buffer.
       01  LS-PAYLOAD-BUF                PIC X(65536).
       COPY "cah-err.cpy".
      *> @subprogram CAHWSSD Send an RFC 6455 WebSocket frame.
      *> @param CAH-WS-HDL Connected WebSocket handle.
      *> @param LS-OPCODE Frame opcode (1=text, 2=binary, 9=ping, ...).
      *> @param CAH-BUF-DESC Frame payload CAH-BUF-DESC.
      *> @param LS-PAYLOAD-BUF Frame payload bytes.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Transmits framed WebSocket message over socket.
      *> @errors Sets CAH-ERR-UTF8-INVAL (text), CAH-ERR-WS-CLOSED, IO.
       PROCEDURE DIVISION USING CAH-WS-HDL LS-OPCODE CAH-BUF-DESC
           LS-PAYLOAD-BUF CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_ws_op(6).
       MAIN-ENTRY.
           CALL "cah_ffi_ws_op" USING
               BY VALUE WS-OP
               BY REFERENCE CAH-WS-HDL
               BY VALUE 0
               BY VALUE 0
               BY VALUE LS-OPCODE
               BY REFERENCE CAH-BUF-DESC
               BY REFERENCE LS-PAYLOAD-BUF
               BY VALUE 0
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHWSSD.

      *> @module CAHWSSA
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHWSSA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Selector 7 (ws_send_async).
       01  WS-OP                         PIC S9(9) COMP-5 VALUE 7.
      *> @record WS-RC C return status.
       01  WS-RC                         PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-OPCODE RFC 6455 opcode.
       01  LS-OPCODE                     PIC S9(9) COMP-5.
      *> @record LS-PAYLOAD-BUF Outgoing frame payload buffer.
       01  LS-PAYLOAD-BUF                PIC X(65536).
       COPY "cah-err.cpy".
      *> @subprogram CAHWSSA Enqueue asynchronous WebSocket frame send.
      *> @param CAH-WS-HDL Connected WebSocket handle.
      *> @param LS-OPCODE Frame opcode.
      *> @param CAH-BUF-DESC Frame payload CAH-BUF-DESC.
      *> @param LS-PAYLOAD-BUF Frame payload bytes.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Queues outgoing frame for asynchronous delivery.
      *> @errors Sets CAH-ERR-UTF8-INVAL or CAH-ERR-IO on failure.
       PROCEDURE DIVISION USING CAH-WS-HDL LS-OPCODE CAH-BUF-DESC
           LS-PAYLOAD-BUF CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_ws_op(7).
       MAIN-ENTRY.
           CALL "cah_ffi_ws_op" USING
               BY VALUE WS-OP
               BY REFERENCE CAH-WS-HDL
               BY VALUE 0
               BY VALUE 0
               BY VALUE LS-OPCODE
               BY REFERENCE CAH-BUF-DESC
               BY REFERENCE LS-PAYLOAD-BUF
               BY VALUE 0
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHWSSA.

      *> @module CAHWSPL
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHWSPL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Selector 8 (ws_poll).
       01  WS-OP                         PIC S9(9) COMP-5 VALUE 8.
      *> @record WS-ZERO Zero integer arg.
       01  WS-ZERO                       PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-RC C return status.
       01  WS-RC                         PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-EVENT-REC 168-byte CAH-EVENT-REC output header.
       01  LS-EVENT-REC                  PIC X(168).
      *> @record LS-PAYLOAD-BUF Destination frame payload buffer.
       01  LS-PAYLOAD-BUF                PIC X(65536).
       COPY "cah-err.cpy".
      *> @subprogram CAHWSPL Pop next queued WebSocket frame event.
      *> @param CAH-WS-HDL Active WebSocket session handle.
      *> @param LS-EVENT-REC Output CAH-EVENT-REC metadata record.
      *> @param CAH-BUF-DESC Output payload CAH-BUF-DESC.
      *> @param LS-PAYLOAD-BUF Output frame payload buffer.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Dequeues next frame without blocking.
      *> @errors Sets CAH-ERR-QUEUE-EMPTY when no event is pending.
       PROCEDURE DIVISION USING CAH-WS-HDL LS-EVENT-REC CAH-BUF-DESC
           LS-PAYLOAD-BUF CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_ws_op(8).
       MAIN-ENTRY.
           CALL "cah_ffi_ws_op" USING
               BY VALUE WS-OP
               BY REFERENCE CAH-WS-HDL
               BY VALUE 0
               BY VALUE 0
               BY VALUE WS-ZERO
               BY REFERENCE CAH-BUF-DESC
               BY REFERENCE LS-PAYLOAD-BUF
               BY REFERENCE LS-EVENT-REC
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHWSPL.

      *> @module CAHWSCL
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHWSCL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Selector 9 (ws_close).
       01  WS-OP                         PIC S9(9) COMP-5 VALUE 9.
      *> @record WS-RC C return status.
       01  WS-RC                         PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-CLOSE-CODE RFC 6455 close status (e.g. 1000).
       01  LS-CLOSE-CODE                 PIC S9(9) COMP-5.
       COPY "cah-err.cpy".
      *> @subprogram CAHWSCL Send RFC 6455 close frame on CAH-WS-HDL.
      *> @param CAH-WS-HDL Connected WebSocket handle.
      *> @param LS-CLOSE-CODE Closure status code (e.g. 1000).
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Sends close control frame and closes WebSocket.
      *> @errors Sets CAH-ERR-IO or CAH-ERR-BAD-TAG on failure.
       PROCEDURE DIVISION USING CAH-WS-HDL LS-CLOSE-CODE CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_ws_op(9).
       MAIN-ENTRY.
           CALL "cah_ffi_ws_op" USING
               BY VALUE WS-OP
               BY REFERENCE CAH-WS-HDL
               BY VALUE 0
               BY VALUE 0
               BY VALUE LS-CLOSE-CODE
               BY VALUE 0
               BY VALUE 0
               BY VALUE 0
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHWSCL.

      *> @module CAHWSFR
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHWSFR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Selector 10 (ws_free).
       01  WS-OP                         PIC S9(9) COMP-5 VALUE 10.
      *> @record WS-ZERO Zero integer arg.
       01  WS-ZERO                       PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-RC C return status.
       01  WS-RC                         PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
       COPY "cah-err.cpy".
      *> @subprogram CAHWSFR Destroy and unregister CAH-WS-HDL.
      *> @param CAH-WS-HDL WebSocket handle to release.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Releases WebSocket state and bumps slot generation.
      *> @errors Sets CAH-ERR-STALE-GEN on double-free.
       PROCEDURE DIVISION USING CAH-WS-HDL CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_ws_op(10).
       MAIN-ENTRY.
           CALL "cah_ffi_ws_op" USING
               BY VALUE WS-OP
               BY REFERENCE CAH-WS-HDL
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
       END PROGRAM CAHWSFR.
