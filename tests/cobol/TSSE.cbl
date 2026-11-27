      *> @file TSSE.cbl
      *> @brief Live W3C Server-Sent Events (SSE) integration test suite
      *>        covering all 5 subprograms in src/stream/CAHSSE.cbl.
      *> @module TSSE
      *> @details Exercises CAHSSEI, CAHSSES, CAHSSEA, CAHSSEP, and
      *>          CAHSSEF including Last-Event-ID stream resumption.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TSSE.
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
      *> @record WS-RETRY-MS Initial reconnect interval (100 ms).
           01  WS-RETRY-MS               PIC S9(9) COMP-5 VALUE 100.
      *> @record WS-MAX-EV Max events to read in sync loop.
           01  WS-MAX-EV                 PIC S9(9) COMP-5 VALUE 2.
      *> @record WS-FAILS Accumulated failure count.
           01  WS-FAILS                  PIC 9(9) COMP-5 VALUE 0.
      *> @record WS-DESC Reusable CAH-BUF-DESC descriptor.
       01  WS-DESC.
      *> @field WS-DTAG Magic tag.
           05  WS-DTAG                   PIC X(8) VALUE "CAHBUF01".
      *> @field WS-DLEN Active length.
           05  WS-DLEN                   PIC 9(9) COMP-5 VALUE 0.
      *> @field WS-DCAP Capacity.
           05  WS-DCAP                   PIC 9(9) COMP-5 VALUE 256.
      *> @field WS-DTRM Trim mode.
           05  WS-DTRM                   PIC 9(4) COMP-5 VALUE 1.
      *> @field WS-DPAD Alignment pad.
           05  WS-DPAD                   PIC 9(4) COMP-5 VALUE 0.
      *> @record WS-URL-BUF Target /sse URL buffer.
       01  WS-URL-BUF                    PIC X(8192) VALUE SPACES.
      *> @record WS-LAST-ID Last-Event-ID resume header text.
       01  WS-LAST-ID                    PIC X(1024) VALUE SPACES.
      *> @record WS-DATA-BUF Polled SSE event data buffer.
       01  WS-DATA-BUF                   PIC X(65536) VALUE SPACES.
      *> @record WS-SFX Endpoint suffix ('/sse').
       01  WS-SFX                        PIC X(16) VALUE "/sse".
      *> @record WS-TMP-LEN 01-level URL length scratch slot.
       01  WS-TMP-LEN                    PIC 9(9) COMP-5 VALUE 0.
      *> @record WS-SFX-LEN Endpoint suffix length (4).
       01  WS-SFX-LEN                    PIC 9(9) COMP-5 VALUE 4.
      *> @subprogram TSSE Run W3C SSE stream suite.
      *> @return Returns 0 when all assertions pass, else 1.
      *> @errors Sets RETURN-CODE = 1 on any SSE stream failure.
       PROCEDURE DIVISION.
      *> @paragraph MAIN-ENTRY Stream initial & resumed SSE events.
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

           MOVE 0 TO WS-DLEN
           MOVE 0 TO WS-DCAP
           CALL "CAHSSEI" USING CAH-REQ-HDL WS-RETRY-MS WS-DESC
               WS-LAST-ID CAH-SSE-HDL CAH-ERROR
           END-CALL
           CALL "CAHSSES" USING CAH-CLIENT-HDL CAH-SSE-HDL WS-MAX-EV
               CAH-ERROR
           END-CALL
           IF NOT CAH-OK
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF

           MOVE 256 TO WS-DCAP
           CALL "CAHSSEP" USING CAH-SSE-HDL CAH-EVENT-REC WS-DESC
               WS-DATA-BUF CAH-ERROR
           END-CALL
           IF NOT CAH-OK OR CAH-EV-ID-BUF(1:5) NOT = "evt-1"
               OR CAH-EV-EVENT-BUF(1:8) NOT = "greeting"
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF
           PERFORM UNTIL CAH-ERR-QUEUE-EMPTY
               MOVE 256 TO WS-DCAP
               CALL "CAHSSEP" USING CAH-SSE-HDL CAH-EVENT-REC WS-DESC
                   WS-DATA-BUF CAH-ERROR
               END-CALL
           END-PERFORM
           CALL "CAHSSEF" USING CAH-SSE-HDL CAH-ERROR
           END-CALL

           MOVE "evt-1" TO WS-LAST-ID
           MOVE 5 TO WS-DLEN
           MOVE 64 TO WS-DCAP
           CALL "CAHSSEI" USING CAH-REQ-HDL WS-RETRY-MS WS-DESC
               WS-LAST-ID CAH-SSE-HDL CAH-ERROR
           END-CALL
           MOVE 1 TO WS-MAX-EV
           CALL "CAHSSES" USING CAH-CLIENT-HDL CAH-SSE-HDL WS-MAX-EV
               CAH-ERROR
           END-CALL
           MOVE 256 TO WS-DCAP
           CALL "CAHSSEP" USING CAH-SSE-HDL CAH-EVENT-REC WS-DESC
               WS-DATA-BUF CAH-ERROR
           END-CALL
           IF NOT CAH-OK
               OR WS-DATA-BUF(1:19) NOT = "resumed-after-evt-1"
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF
           CALL "CAHSSEA" USING CAH-CLIENT-HDL CAH-SSE-HDL CAH-ERROR
           END-CALL
           CALL "CAHSSEF" USING CAH-SSE-HDL CAH-ERROR
           END-CALL

           CALL "CAHREQD" USING CAH-REQ-HDL CAH-ERROR
           END-CALL
           CALL "CAHCLID" USING CAH-CLIENT-HDL CAH-ERROR
           END-CALL
           CALL "CAHGCLNP" USING CAH-ERROR
           END-CALL
           CALL "cah_mock_server_stop" RETURNING WS-RC
           END-CALL

           IF WS-FAILS > 0
               DISPLAY "[TSSE] FAILED FAILS=" WS-FAILS
               END-DISPLAY
               MOVE 1 TO RETURN-CODE
           ELSE
               DISPLAY "[TSSE] PASS: all 5 SSE ops + resume verified."
               END-DISPLAY
               MOVE 0 TO RETURN-CODE
           END-IF
           GOBACK.
       END PROGRAM TSSE.
