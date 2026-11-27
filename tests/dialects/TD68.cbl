      *> @file TD68.cbl
      *> @brief ANS X3.23-1968 (COBOL-68) live HTTP conformance suite
      *>        using level-77 items, period-terminated CALL USING,
      *>        pointer-free handles, and ASCENDING KEY SEARCH ALL.
      *> @module TD68
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TD68.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY "cah68.cpy".
      *> @record WS68-PORT Bound loopback TCP port.
       77  WS68-PORT                     PIC S9(9) COMP-5 VALUE 0.
      *> @record WS68-RC C helper return status.
       77  WS68-RC                       PIC S9(9) COMP-5 VALUE 0.
      *> @record WS68-RAW Raw socket transport flag (1).
       77  WS68-RAW                      PIC S9(9) COMP-5 VALUE 1.
      *> @record WS68-STATUS Response HTTP status code.
       77  WS68-STATUS                   PIC S9(9) COMP-5 VALUE 0.
      *> @record WS68-KEY4 4-digit key for SEARCH ALL.
       77  WS68-KEY4                     PIC 9(4) VALUE 0.
      *> @record WS68-SFX-LEN Endpoint suffix length.
       77  WS68-SFX-LEN                  PIC 9(9) COMP-5 VALUE 0.
      *> @record WS68-FAILS Accumulated failure count.
       77  WS68-FAILS                    PIC 9(9) COMP-5 VALUE 0.
      *> @record WS68-HTTP-BASE Base http:// URL.
       77  WS68-HTTP-BASE                PIC X(64) VALUE SPACES.
      *> @record WS68-WS-BASE Base ws:// URL.
       77  WS68-WS-BASE                  PIC X(64) VALUE SPACES.
      *> @record WS68-SFX Endpoint suffix.
       77  WS68-SFX                      PIC X(16) VALUE SPACES.
      *> @record WS68-URL-BUF Target URL buffer.
       77  WS68-URL-BUF                  PIC X(8192) VALUE SPACES.
      *> @record WS68-BODY-BUF Response body buffer.
       77  WS68-BODY-BUF                 PIC X(65536) VALUE SPACES.
      *> @record WS68-TMP-LEN Scratch URL length slot.
       77  WS68-TMP-LEN                  PIC 9(9) COMP-5 VALUE 0.
      *> @subprogram TD68 Verify ANS COBOL-68 live HTTP & SEARCH ALL.
      *> @return Sets RETURN-CODE = 0 on pass, 1 on failure.
      *> @errors Sets RETURN-CODE = 1 if any assertion fails.
       PROCEDURE DIVISION.
      *> @paragraph MAIN-ENTRY Run period-terminated SDK CALLs & SEARCH.
       MAIN-ENTRY.
           IF CAH68-STD-YEAR NOT = 1968
               ADD 1 TO WS68-FAILS.
           CALL "cah_mock_cob_start" USING WS68-PORT WS68-HTTP-BASE
               WS68-WS-BASE RETURNING WS68-RC.
           CALL "CAHGINIT" USING CAH-ERROR.
           CALL "CAHCLIC" USING CAH-CONFIG-HDL WS68-RAW CAH-CLIENT-HDL
               CAH-ERROR.
           CALL "CAHREQC" USING CAH-REQ-HDL CAH-ERROR.
           MOVE "/ok" TO WS68-SFX.
           MOVE 3 TO WS68-SFX-LEN.
           CALL "cah_mock_cob_url" USING WS68-SFX
               BY VALUE WS68-SFX-LEN BY REFERENCE WS68-URL-BUF
               BY REFERENCE WS68-TMP-LEN RETURNING WS68-RC.
           MOVE WS68-TMP-LEN TO CAH-BUF-LEN.
           MOVE 256 TO CAH-BUF-CAP.
           MOVE 1 TO CAH-BUF-TRIM-MODE.
           CALL "CAHREQU" USING CAH-REQ-HDL CAH-BUF-DESC WS68-URL-BUF
               CAH-ERROR.
           CALL "CAHSEND" USING CAH-CLIENT-HDL CAH-REQ-HDL CAH-RES-HDL
               CAH-ERROR.
           CALL "CAHREST" USING CAH-RES-HDL WS68-STATUS CAH-ERROR.
           IF NOT CAH-OK OR WS68-STATUS NOT = 200
               ADD 1 TO WS68-FAILS.
           COMPUTE WS68-KEY4 = WS68-STATUS.
           SEARCH ALL CAH68-ST-ROW
               AT END
                   ADD 1 TO WS68-FAILS
               WHEN CAH68-ST-KEY (CAH68-ST-IDX) = WS68-KEY4
                   IF CAH68-ST-NAME (CAH68-ST-IDX) = SPACES
                       ADD 1 TO WS68-FAILS.
           MOVE 256 TO CAH-BUF-CAP.
           CALL "CAHREBD" USING CAH-RES-HDL CAH68-ZERO-OFF CAH-BUF-DESC
               WS68-BODY-BUF CAH-ERROR.
           IF NOT CAH-OK
               ADD 1 TO WS68-FAILS.
           CALL "CAHREFR" USING CAH-RES-HDL CAH-ERROR.
           CALL "CAHREQD" USING CAH-REQ-HDL CAH-ERROR.
           CALL "CAHCLID" USING CAH-CLIENT-HDL CAH-ERROR.
           CALL "CAHGCLNP" USING CAH-ERROR.
           CALL "cah_mock_server_stop" RETURNING WS68-RC.
           IF WS68-FAILS > 0
               DISPLAY "[TD68] FAILED FAILS=" WS68-FAILS
               MOVE 1 TO RETURN-CODE
           ELSE
               DISPLAY "[TD68] PASS: ANS COBOL-68 SEARCH ALL + HTTP."
               MOVE 0 TO RETURN-CODE.
           GOBACK.
       END PROGRAM TD68.
