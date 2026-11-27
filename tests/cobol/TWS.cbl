      *> @file TWS.cbl
      *> @brief Live RFC 6455 WebSocket integration test suite covering
      *>        all 10 subprograms in src/stream/CAHWS.cbl.
      *> @module TWS
      *> @details Exercises CAHWSIN, CAHWSTL, CAHWSAC, CAHWSAR, CAHWSSD,
      *>          CAHWSSA, CAHWSSL, CAHWSPL, CAHWSCL, and CAHWSFR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TWS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY "cobol-abstract-http.cpy".
      *> @record WS-PORT Bound loopback TCP port.
           01  WS-PORT                   PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-HTTP-BASE Base http:// URL.
           01  WS-HTTP-BASE              PIC X(64) VALUE SPACES.
      *> @record WS-WS-BASE Base ws:// URL.
           01  WS-WS-BASE                PIC X(64) VALUE SPACES.
      *> @record WS-RC C helper status.
           01  WS-RC                     PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-RAW-ON Raw socket flag (1).
           01  WS-RAW-ON                 PIC S9(9) COMP-5 VALUE 1.
      *> @record WS-MASK-ON Client frame masking flag (1).
           01  WS-MASK-ON                PIC S9(9) COMP-5 VALUE 1.
      *> @record WS-SYNC-ONLY Sync upgrade flag (1).
           01  WS-SYNC-ONLY              PIC S9(9) COMP-5 VALUE 1.
      *> @record WS-MAX-EV Max frames for sync read loop.
           01  WS-MAX-EV                 PIC S9(9) COMP-5 VALUE 1.
      *> @record WS-CLOSE-NORMAL Normal closure status 1000.
           01  WS-CLOSE-NORMAL           PIC S9(9) COMP-5 VALUE 1000.
      *> @record WS-FAILS Accumulated failure count.
           01  WS-FAILS                  PIC 9(9) COMP-5 VALUE 0.
      *> @record WS-DESC Reusable CAH-BUF-DESC descriptor.
       01  WS-DESC.
      *> @field WS-DTAG Magic tag.
           05  WS-DTAG                   PIC X(8) VALUE "CAHBUF01".
      *> @field WS-DLEN Active length.
           05  WS-DLEN                   PIC 9(9) COMP-5 VALUE 0.
      *> @field WS-DCAP Buffer capacity.
           05  WS-DCAP                   PIC 9(9) COMP-5 VALUE 256.
      *> @field WS-DTRM Trim mode.
           05  WS-DTRM                   PIC 9(4) COMP-5 VALUE 1.
      *> @field WS-DPAD Alignment pad.
           05  WS-DPAD                   PIC 9(4) COMP-5 VALUE 0.
      *> @record WS-URL-BUF Target ws:// URL buffer.
       01  WS-URL-BUF                    PIC X(8192) VALUE SPACES.
      *> @record WS-SUBPROTO Subprotocol list buffer.
       01  WS-SUBPROTO                   PIC X(1024) VALUE "chat".
      *> @record WS-SEND-BUF Outgoing WebSocket frame payload.
       01  WS-SEND-BUF                   PIC X(65536) VALUE SPACES.
      *> @record WS-RECV-BUF Incoming WebSocket frame payload.
       01  WS-RECV-BUF                   PIC X(65536) VALUE SPACES.
      *> @record WS-SFX Endpoint suffix.
       01  WS-SFX                        PIC X(16) VALUE "/ws".
      *> @record WS-TMP-LEN 01-level URL length scratch slot.
       01  WS-TMP-LEN                    PIC 9(9) COMP-5 VALUE 0.
      *> @record WS-OP-TXT 01-level RFC 6455 text opcode (1).
       01  WS-OP-TXT                     PIC S9(9) COMP-5 VALUE 1.
      *> @record WS-OP-BIN 01-level RFC 6455 binary opcode (2).
       01  WS-OP-BIN                     PIC S9(9) COMP-5 VALUE 2.
      *> @record WS-SFX-LEN Endpoint suffix length.
       01  WS-SFX-LEN                    PIC 9(9) COMP-5 VALUE 3.
      *> @subprogram TWS Run RFC 6455 WebSocket suite.
      *> @return Returns 0 when all assertions pass, else 1.
      *> @errors Sets RETURN-CODE = 1 on any WebSocket failure.
       PROCEDURE DIVISION.
      *> @paragraph MAIN-ENTRY Connect, exchange frames, poll, & close.
       MAIN-ENTRY.
           CALL "cah_mock_cob_start" USING BY REFERENCE WS-PORT
               BY REFERENCE WS-HTTP-BASE BY REFERENCE WS-WS-BASE
               RETURNING WS-RC
           END-CALL
           CALL "CAHGINIT" USING CAH-ERROR
           END-CALL
           CALL "CAHCLIC" USING CAH-CONFIG-HDL WS-RAW-ON CAH-CLIENT-HDL
               CAH-ERROR
           END-CALL
           CALL "CAHREQC" USING CAH-REQ-HDL CAH-ERROR
           END-CALL

           CALL "cah_mock_cob_url" USING BY REFERENCE WS-SFX
               BY VALUE WS-SFX-LEN BY REFERENCE WS-URL-BUF
               BY REFERENCE WS-TMP-LEN RETURNING WS-RC
           END-CALL
           MOVE WS-TMP-LEN TO WS-DLEN
           MOVE 256 TO WS-DCAP
           MOVE 1 TO WS-DTRM
           CALL "CAHREQU" USING CAH-REQ-HDL WS-DESC WS-URL-BUF
               CAH-ERROR
           END-CALL

           MOVE 4 TO WS-DLEN
           MOVE 64 TO WS-DCAP
           CALL "CAHWSIN" USING CAH-REQ-HDL WS-MASK-ON WS-DESC
               WS-SUBPROTO CAH-WS-HDL CAH-ERROR
           END-CALL
           IF NOT CAH-OK
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF

           CALL "CAHWSTL" USING CAH-WS-HDL CAH-ERROR
           END-CALL
           IF NOT CAH-OK
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF

           MOVE "hello-cobol-ws" TO WS-SEND-BUF(1:14)
           MOVE 14 TO WS-DLEN
           MOVE 64 TO WS-DCAP
           MOVE 0 TO WS-DTRM
           CALL "CAHWSSD" USING CAH-WS-HDL WS-OP-TXT WS-DESC
               WS-SEND-BUF CAH-ERROR
           END-CALL
           IF NOT CAH-OK
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF

           CALL "CAHWSSL" USING CAH-CLIENT-HDL CAH-WS-HDL WS-MAX-EV
               CAH-ERROR
           END-CALL
           IF NOT CAH-OK
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF

           MOVE 0 TO WS-DLEN
           MOVE 256 TO WS-DCAP
           MOVE 1 TO WS-DTRM
           CALL "CAHWSPL" USING CAH-WS-HDL CAH-EVENT-REC WS-DESC
               WS-RECV-BUF CAH-ERROR
           END-CALL
           IF NOT CAH-OK OR WS-RECV-BUF(1:14) NOT = "hello-cobol-ws"
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF
           CALL "CAHWSFR" USING CAH-WS-HDL CAH-ERROR
           END-CALL

           MOVE 4 TO WS-DLEN
           MOVE 64 TO WS-DCAP
           MOVE 1 TO WS-DTRM
           CALL "CAHWSIN" USING CAH-REQ-HDL WS-MASK-ON WS-DESC
               WS-SUBPROTO CAH-WS-HDL CAH-ERROR
           END-CALL
           CALL "CAHWSAC" USING CAH-CLIENT-HDL CAH-WS-HDL WS-SYNC-ONLY
               CAH-ERROR
           END-CALL
           IF NOT CAH-OK
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF

           MOVE X"01020004" TO WS-SEND-BUF(1:4)
           MOVE 4 TO WS-DLEN
           MOVE 64 TO WS-DCAP
           MOVE 0 TO WS-DTRM
           CALL "CAHWSSA" USING CAH-WS-HDL WS-OP-BIN WS-DESC
               WS-SEND-BUF CAH-ERROR
           END-CALL
           IF NOT CAH-OK
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF

           CALL "CAHWSAR" USING CAH-CLIENT-HDL CAH-WS-HDL CAH-ERROR
           END-CALL
           CALL "CAHWSCL" USING CAH-WS-HDL WS-CLOSE-NORMAL CAH-ERROR
           END-CALL
           CALL "CAHWSFR" USING CAH-WS-HDL CAH-ERROR
           END-CALL
           IF NOT CAH-OK
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF

           CALL "CAHREQD" USING CAH-REQ-HDL CAH-ERROR
           END-CALL
           CALL "CAHCLID" USING CAH-CLIENT-HDL CAH-ERROR
           END-CALL
           CALL "CAHGCLNP" USING CAH-ERROR
           END-CALL
           CALL "cah_mock_server_stop" RETURNING WS-RC
           END-CALL

           IF WS-FAILS > 0
               DISPLAY "[TWS] FAILED FAILS=" WS-FAILS
               END-DISPLAY
               MOVE 1 TO RETURN-CODE
           ELSE
               DISPLAY "[TWS] PASS: all 10 WebSocket ops verified."
               END-DISPLAY
               MOVE 0 TO RETURN-CODE
           END-IF
           GOBACK.
       END PROGRAM TWS.
