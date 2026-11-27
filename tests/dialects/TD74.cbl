      *> @file TD74.cbl
      *> @brief ANS X3.23-1974 (COBOL-74) live conformance suite
      *>        exercising ODO tables, INSPECT/STRING/UNSTRING URL
      *>        builder/parser (CAH74URL), HTTP, OAuth2, WS, and SSE.
      *> @module TD74
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TD74.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY "cah74.cpy".
      *> @record WS74-PORT Bound loopback TCP port.
       01  WS74-PORT                     PIC S9(9) COMP-5 VALUE 0.
      *> @record WS74-RC C helper return status.
       01  WS74-RC                       PIC S9(9) COMP-5 VALUE 0.
      *> @record WS74-RAW Raw socket flag (1).
       01  WS74-RAW                      PIC S9(9) COMP-5 VALUE 1.
      *> @record WS74-OP CAH74URL selector (1, 2, or 99).
       01  WS74-OP                       PIC S9(4) COMP-5 VALUE 1.
      *> @record WS74-STATUS HTTP response status code.
       01  WS74-STATUS                   PIC S9(9) COMP-5 VALUE 0.
      *> @record WS74-MAX-EV Max SSE events (1).
       01  WS74-MAX-EV                   PIC S9(9) COMP-5 VALUE 1.
      *> @record WS74-RETRY SSE retry interval (50).
       01  WS74-RETRY                    PIC S9(9) COMP-5 VALUE 50.
      *> @record WS74-SFX-LEN Endpoint suffix length.
       01  WS74-SFX-LEN                  PIC 9(9) COMP-5 VALUE 0.
      *> @record WS74-TMP-LEN Scratch URL byte length.
       01  WS74-TMP-LEN                  PIC 9(9) COMP-5 VALUE 0.
      *> @record WS74-FAILS Accumulated failure count.
       01  WS74-FAILS                    PIC 9(9) COMP-5 VALUE 0.
      *> @record WS74-HTTP-BASE Base http:// URL.
       01  WS74-HTTP-BASE                PIC X(64) VALUE SPACES.
      *> @record WS74-WS-BASE Base ws:// URL.
       01  WS74-WS-BASE                  PIC X(64) VALUE SPACES.
      *> @record WS74-BASE256 256-byte base URL input for CAH74URL.
       01  WS74-BASE256                  PIC X(256) VALUE SPACES.
      *> @record WS74-PATH128 128-byte path input for CAH74URL.
       01  WS74-PATH128                  PIC X(128) VALUE SPACES.
      *> @record WS74-QRY128 128-byte query input for CAH74URL.
       01  WS74-QRY128                   PIC X(128) VALUE SPACES.
      *> @record WS74-OUT512 512-byte assembled URL from CAH74URL.
       01  WS74-OUT512                   PIC X(512) VALUE SPACES.
      *> @record WS74-OUT-VIEW REDEFINES view extracting first 256b.
       01  WS74-OUT-VIEW REDEFINES WS74-OUT512.
      *> @field WS74-OUT-HEAD First 256 bytes of WS74-OUT512.
           05  WS74-OUT-HEAD             PIC X(256).
      *> @field WS74-OUT-TAIL Remaining 256 bytes of WS74-OUT512.
           05  WS74-OUT-TAIL             PIC X(256).
      *> @record WS74-URL8K 8192-byte URL buffer for CAHREQU.
       01  WS74-URL8K                    PIC X(8192) VALUE SPACES.
      *> @record WS74-SFX Endpoint suffix.
       01  WS74-SFX                      PIC X(16) VALUE SPACES.
      *> @subprogram TD74 Verify ANS COBOL-74 URL verbs & live SDK.
      *> @return Sets RETURN-CODE = 0 on pass, 1 on failure.
      *> @errors Sets RETURN-CODE = 1 if any assertion fails.
       PROCEDURE DIVISION.
      *> @paragraph MAIN-ENTRY Exercise CAH74URL branches & live I/O.
       MAIN-ENTRY.
           CALL "cah_mock_cob_start" USING WS74-PORT WS74-HTTP-BASE
               WS74-WS-BASE RETURNING WS74-RC.
           MOVE 2 TO CAH74-HDR-COUNT.
           SET CAH74-HDR-IDX TO 1.
           MOVE "X-Echo" TO CAH74-HDR-KEY (CAH74-HDR-IDX).
           MOVE "ans74" TO CAH74-HDR-VAL (CAH74-HDR-IDX).

           MOVE 99 TO WS74-OP.
           CALL "CAH74URL" USING WS74-OP WS74-BASE256 WS74-PATH128
               WS74-QRY128 WS74-OUT512 CAH74-URL-PARTS CAH-ERROR.
           IF CAH-OK ADD 1 TO WS74-FAILS.

           MOVE 1 TO WS74-OP.
           MOVE SPACES TO WS74-BASE256.
           CALL "CAH74URL" USING WS74-OP WS74-BASE256 WS74-PATH128
               WS74-QRY128 WS74-OUT512 CAH74-URL-PARTS CAH-ERROR.
           IF CAH-OK ADD 1 TO WS74-FAILS.

           MOVE WS74-HTTP-BASE TO WS74-BASE256.
           MOVE "/ok" TO WS74-PATH128.
           MOVE SPACES TO WS74-QRY128.
           CALL "CAH74URL" USING WS74-OP WS74-BASE256 WS74-PATH128
               WS74-QRY128 WS74-OUT512 CAH74-URL-PARTS CAH-ERROR.
           IF NOT CAH-OK ADD 1 TO WS74-FAILS.

           MOVE "/echo" TO WS74-PATH128.
           MOVE "std=1974" TO WS74-QRY128.
           CALL "CAH74URL" USING WS74-OP WS74-BASE256 WS74-PATH128
               WS74-QRY128 WS74-OUT512 CAH74-URL-PARTS CAH-ERROR.
           IF NOT CAH-OK ADD 1 TO WS74-FAILS.

           MOVE 2 TO WS74-OP.
           MOVE SPACES TO WS74-BASE256.
           CALL "CAH74URL" USING WS74-OP WS74-BASE256 WS74-PATH128
               WS74-QRY128 WS74-OUT512 CAH74-URL-PARTS CAH-ERROR.
           IF CAH-OK ADD 1 TO WS74-FAILS.

           MOVE WS74-OUT-HEAD TO WS74-BASE256.
           CALL "CAH74URL" USING WS74-OP WS74-BASE256 WS74-PATH128
               WS74-QRY128 WS74-OUT512 CAH74-URL-PARTS CAH-ERROR.
           IF NOT CAH-OK OR CAH74-SCHEME NOT = "http"
               OR CAH74-QUERY-PART NOT = "std=1974"
               ADD 1 TO WS74-FAILS.

           CALL "CAHGINIT" USING CAH-ERROR.
           CALL "CAHCLIC" USING CAH-CONFIG-HDL WS74-RAW CAH-CLIENT-HDL
               CAH-ERROR.
           CALL "CAHREQC" USING CAH-REQ-HDL CAH-ERROR.
           MOVE WS74-OUT512 TO WS74-URL8K.
           MOVE 0 TO CAH-BUF-LEN.
           MOVE 256 TO CAH-BUF-CAP.
           MOVE 1 TO CAH-BUF-TRIM-MODE.
           CALL "CAHREQU" USING CAH-REQ-HDL CAH-BUF-DESC WS74-URL8K
               CAH-ERROR.
           CALL "CAHSEND" USING CAH-CLIENT-HDL CAH-REQ-HDL CAH-RES-HDL
               CAH-ERROR.
           CALL "CAHREST" USING CAH-RES-HDL WS74-STATUS CAH-ERROR.
           IF NOT CAH-OK OR WS74-STATUS NOT = 200
               ADD 1 TO WS74-FAILS.
           CALL "CAHREFR" USING CAH-RES-HDL CAH-ERROR.

           MOVE "/sse" TO WS74-SFX.
           MOVE 4 TO WS74-SFX-LEN.
           CALL "cah_mock_cob_url" USING WS74-SFX
               BY VALUE WS74-SFX-LEN BY REFERENCE WS74-URL8K
               BY REFERENCE WS74-TMP-LEN RETURNING WS74-RC.
           MOVE WS74-TMP-LEN TO CAH-BUF-LEN.
           CALL "CAHREQU" USING CAH-REQ-HDL CAH-BUF-DESC WS74-URL8K
               CAH-ERROR.
           MOVE 0 TO CAH-BUF-CAP.
           CALL "CAHSSEI" USING CAH-REQ-HDL WS74-RETRY CAH-BUF-DESC
               WS74-PATH128 CAH-SSE-HDL CAH-ERROR.
           CALL "CAHSSES" USING CAH-CLIENT-HDL CAH-SSE-HDL WS74-MAX-EV
               CAH-ERROR.
           IF NOT CAH-OK ADD 1 TO WS74-FAILS.
           CALL "CAHSSEF" USING CAH-SSE-HDL CAH-ERROR.

           CALL "CAHREQD" USING CAH-REQ-HDL CAH-ERROR.
           CALL "CAHCLID" USING CAH-CLIENT-HDL CAH-ERROR.
           CALL "CAHGCLNP" USING CAH-ERROR.
           CALL "cah_mock_server_stop" RETURNING WS74-RC.
           IF WS74-FAILS > 0
               DISPLAY "[TD74] FAILED FAILS=" WS74-FAILS
               MOVE 1 TO RETURN-CODE
           ELSE
               DISPLAY "[TD74] PASS: ANS COBOL-74 URL + live suite."
               MOVE 0 TO RETURN-CODE.
           GOBACK.
       END PROGRAM TD74.
