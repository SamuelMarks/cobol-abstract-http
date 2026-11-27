      *> @file TMULTI.cbl
      *> @brief Integration test suite for concurrent multi-request
      *>        batching and HttpFuture (src/http/CAHMULT.cbl).
      *> @module TMULTI
      *> @details Exercises CAHMULC, CAHMULA, CAHMULS, CAHMULF, CAHFUTA,
      *>          CAHFUTC, CAHFUTP, CAHFUTR, CAHFUTD, and CAHMULD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TMULTI.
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
      *> @record WS-RAW-ON Raw socket transport selector (1).
           01  WS-RAW-ON                 PIC S9(9) COMP-5 VALUE 1.
      *> @record WS-FAIL-FAST Batch fail_fast flag (0).
           01  WS-FAIL-FAST              PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-IDX Future index (0 or 1).
           01  WS-IDX                    PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-READY Future readiness output flag.
           01  WS-READY                  PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-STATUS HTTP response status code.
           01  WS-STATUS                 PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-FAILS Accumulated test failure count.
           01  WS-FAILS                  PIC 9(9) COMP-5 VALUE 0.
      *> @record WS-REQ2 Second HTTP request handle for batching.
       01  WS-REQ2                       PIC X(24) VALUE LOW-VALUES.
      *> @record WS-FUT2 Second future handle for cancellation test.
       01  WS-FUT2                       PIC X(24) VALUE LOW-VALUES.
      *> @record WS-URL-DESC URL buffer descriptor.
       01  WS-URL-DESC.
      *> @field WS-UTAG Magic tag.
           05  WS-UTAG                   PIC X(8) VALUE "CAHBUF01".
      *> @field WS-ULEN Active URL length.
           05  WS-ULEN                   PIC 9(9) COMP-5 VALUE 0.
      *> @field WS-UCAP URL buffer capacity.
           05  WS-UCAP                   PIC 9(9) COMP-5 VALUE 256.
      *> @field WS-UTRM Trim mode.
           05  WS-UTRM                   PIC 9(4) COMP-5 VALUE 1.
      *> @field WS-UPAD Alignment pad.
           05  WS-UPAD                   PIC 9(4) COMP-5 VALUE 0.
      *> @record WS-URL-BUF Target URL buffer.
       01  WS-URL-BUF                    PIC X(8192) VALUE SPACES.
      *> @record WS-SFX Endpoint suffix buffer.
       01  WS-SFX                        PIC X(16) VALUE SPACES.
      *> @record WS-TMP-LEN 01-level URL length output slot.
       01  WS-TMP-LEN                    PIC 9(9) COMP-5 VALUE 0.
      *> @record WS-SFX-LEN Endpoint suffix length.
       01  WS-SFX-LEN                    PIC 9(9) COMP-5 VALUE 0.
      *> @subprogram TMULTI Execute multi-send and future test suite.
      *> @return Returns 0 when all assertions pass, else 1.
      *> @errors Sets RETURN-CODE = 1 on any multi/future failure.
       PROCEDURE DIVISION.
      *> @paragraph MAIN-ENTRY Run multi-request & future lifecycle.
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
           IF NOT CAH-OK
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF

           CALL "CAHREQC" USING CAH-REQ-HDL CAH-ERROR
           END-CALL
           MOVE "/ok" TO WS-SFX
           MOVE 3 TO WS-SFX-LEN
           CALL "cah_mock_cob_url" USING BY REFERENCE WS-SFX
               BY VALUE WS-SFX-LEN BY REFERENCE WS-URL-BUF
               BY REFERENCE WS-TMP-LEN RETURNING WS-RC
           END-CALL
           MOVE WS-TMP-LEN TO WS-ULEN
           CALL "CAHREQU" USING CAH-REQ-HDL WS-URL-DESC WS-URL-BUF
               CAH-ERROR
           END-CALL

           CALL "CAHREQC" USING WS-REQ2 CAH-ERROR
           END-CALL
           MOVE "/echo" TO WS-SFX
           MOVE 5 TO WS-SFX-LEN
           CALL "cah_mock_cob_url" USING BY REFERENCE WS-SFX
               BY VALUE WS-SFX-LEN BY REFERENCE WS-URL-BUF
               BY REFERENCE WS-TMP-LEN RETURNING WS-RC
           END-CALL
           MOVE WS-TMP-LEN TO WS-ULEN
           CALL "CAHREQU" USING WS-REQ2 WS-URL-DESC WS-URL-BUF
               CAH-ERROR
           END-CALL

           CALL "CAHMULC" USING CAH-MULTI-HDL CAH-ERROR
           END-CALL
           CALL "CAHMULA" USING CAH-MULTI-HDL CAH-REQ-HDL CAH-ERROR
           END-CALL
           CALL "CAHMULA" USING CAH-MULTI-HDL WS-REQ2 CAH-ERROR
           END-CALL
           CALL "CAHMULS" USING CAH-CLIENT-HDL CAH-MULTI-HDL
               WS-FAIL-FAST CAH-ERROR
           END-CALL
           IF NOT CAH-OK
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF

           MOVE 0 TO WS-IDX
           CALL "CAHMULF" USING CAH-MULTI-HDL WS-IDX CAH-FUT-HDL
               CAH-ERROR
           END-CALL
           CALL "CAHFUTP" USING CAH-FUT-HDL WS-READY CAH-ERROR
           END-CALL
           CALL "CAHFUTA" USING CAH-FUT-HDL CAH-ERROR
           END-CALL
           CALL "CAHFUTR" USING CAH-FUT-HDL CAH-RES-HDL WS-STATUS
               CAH-ERROR
           END-CALL
           IF NOT CAH-OK OR WS-STATUS NOT = 200
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF
           CALL "CAHREFR" USING CAH-RES-HDL CAH-ERROR
           END-CALL
           CALL "CAHFUTD" USING CAH-FUT-HDL CAH-ERROR
           END-CALL

           MOVE 1 TO WS-IDX
           CALL "CAHMULF" USING CAH-MULTI-HDL WS-IDX WS-FUT2
               CAH-ERROR
           END-CALL
           CALL "CAHFUTC" USING WS-FUT2 CAH-ERROR
           END-CALL
           IF NOT CAH-OK
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF
           CALL "CAHFUTD" USING WS-FUT2 CAH-ERROR
           END-CALL

           CALL "CAHMULD" USING CAH-MULTI-HDL CAH-ERROR
           END-CALL
           CALL "CAHREQD" USING CAH-REQ-HDL CAH-ERROR
           END-CALL
           CALL "CAHREQD" USING WS-REQ2 CAH-ERROR
           END-CALL
           CALL "CAHCLID" USING CAH-CLIENT-HDL CAH-ERROR
           END-CALL
           CALL "CAHGCLNP" USING CAH-ERROR
           END-CALL
           CALL "cah_mock_server_stop" RETURNING WS-RC
           END-CALL

           IF WS-FAILS > 0
               DISPLAY "[TMULTI] FAILED FAILS=" WS-FAILS
               END-DISPLAY
               MOVE 1 TO RETURN-CODE
           ELSE
               DISPLAY "[TMULTI] PASS: multi & futures 100% verified."
               END-DISPLAY
               MOVE 0 TO RETURN-CODE
           END-IF
           GOBACK.
       END PROGRAM TMULTI.
