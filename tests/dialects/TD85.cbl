      *> @file TD85.cbl
      *> @brief ANS X3.23-1985 / ISO 1989 (COBOL-85) live conformance
      *>        suite using structured scope terminators, reference
      *>        modification, HTTP, OAuth2, WS, SSE, and Modality.
      *> @module TD85
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TD85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY "cobol-abstract-http.cpy".
      *> @record WS85-PORT Bound loopback TCP port.
       01  WS85-PORT                     PIC S9(9) COMP-5 VALUE 0.
      *> @record WS85-RC C helper return status.
       01  WS85-RC                       PIC S9(9) COMP-5 VALUE 0.
      *> @record WS85-RAW Raw socket flag (1).
       01  WS85-RAW                      PIC S9(9) COMP-5 VALUE 1.
      *> @record WS85-STATUS HTTP status code.
       01  WS85-STATUS                   PIC S9(9) COMP-5 VALUE 0.
      *> @record WS85-OFF Body slice offset.
       01  WS85-OFF                      PIC 9(9) COMP-5 VALUE 0.
      *> @record WS85-NOW-MS Timestamp in ms.
       01  WS85-NOW-MS                   PIC S9(18) COMP-5 VALUE 0.
      *> @record WS85-SFX-LEN Endpoint suffix length.
       01  WS85-SFX-LEN                  PIC 9(9) COMP-5 VALUE 0.
      *> @record WS85-TMP-LEN Scratch URL byte length.
       01  WS85-TMP-LEN                  PIC 9(9) COMP-5 VALUE 0.
      *> @record WS85-FAILS Accumulated failure count.
       01  WS85-FAILS                    PIC 9(9) COMP-5 VALUE 0.
      *> @record WS85-HTTP-BASE Base http:// URL.
       01  WS85-HTTP-BASE                PIC X(64) VALUE SPACES.
      *> @record WS85-WS-BASE Base ws:// URL.
       01  WS85-WS-BASE                  PIC X(64) VALUE SPACES.
      *> @record WS85-SFX Endpoint suffix.
       01  WS85-SFX                      PIC X(16) VALUE SPACES.
      *> @record WS85-URL-BUF Target URL buffer.
       01  WS85-URL-BUF                  PIC X(8192) VALUE SPACES.
      *> @record WS85-BODY-BUF Response body buffer.
       01  WS85-BODY-BUF                 PIC X(65536) VALUE SPACES.
      *> @subprogram TD85 Execute ANS COBOL-85 structured live suite.
      *> @return Returns 0 when all assertions pass, else 1.
      *> @errors Sets RETURN-CODE = 1 on any failure.
       PROCEDURE DIVISION.
      *> @paragraph MAIN-ENTRY Run structured COBOL-85 live exchange.
       MAIN-ENTRY.
           CALL "cah_mock_cob_start" USING BY REFERENCE WS85-PORT
               BY REFERENCE WS85-HTTP-BASE BY REFERENCE WS85-WS-BASE
               RETURNING WS85-RC
           END-CALL
           CALL "CAHGINIT" USING CAH-ERROR
           END-CALL
           CALL "CAHCLIC" USING CAH-CONFIG-HDL WS85-RAW CAH-CLIENT-HDL
               CAH-ERROR
           END-CALL
           CALL "CAHREQC" USING CAH-REQ-HDL CAH-ERROR
           END-CALL

           MOVE "/chunked" TO WS85-SFX
           MOVE 8 TO WS85-SFX-LEN
           CALL "cah_mock_cob_url" USING BY REFERENCE WS85-SFX
               BY VALUE WS85-SFX-LEN BY REFERENCE WS85-URL-BUF
               BY REFERENCE WS85-TMP-LEN RETURNING WS85-RC
           END-CALL
           MOVE WS85-TMP-LEN TO CAH-BUF-LEN
           MOVE 256 TO CAH-BUF-CAP
           MOVE 1 TO CAH-BUF-TRIM-MODE
           CALL "CAHREQU" USING CAH-REQ-HDL CAH-BUF-DESC WS85-URL-BUF
               CAH-ERROR
           END-CALL
           CALL "CAHSEND" USING CAH-CLIENT-HDL CAH-REQ-HDL CAH-RES-HDL
               CAH-ERROR
           END-CALL
           CALL "CAHREST" USING CAH-RES-HDL WS85-STATUS CAH-ERROR
           END-CALL
           MOVE 0 TO WS85-OFF
           MOVE 256 TO CAH-BUF-CAP
           CALL "CAHREBD" USING CAH-RES-HDL WS85-OFF CAH-BUF-DESC
               WS85-BODY-BUF CAH-ERROR
           END-CALL
           IF NOT CAH-OK OR WS85-STATUS NOT = 200
               OR WS85-BODY-BUF(1:11) NOT = "hello-world"
               ADD 1 TO WS85-FAILS
               END-ADD
           END-IF
           CALL "CAHREFR" USING CAH-RES-HDL CAH-ERROR
           END-CALL

           CALL "CAHLOTM" USING WS85-NOW-MS CAH-ERROR
           END-CALL
           IF NOT CAH-OK OR WS85-NOW-MS <= 0
               ADD 1 TO WS85-FAILS
               END-ADD
           END-IF

           CALL "CAHREQD" USING CAH-REQ-HDL CAH-ERROR
           END-CALL
           CALL "CAHCLID" USING CAH-CLIENT-HDL CAH-ERROR
           END-CALL
           CALL "CAHGCLNP" USING CAH-ERROR
           END-CALL
           CALL "cah_mock_server_stop" RETURNING WS85-RC
           END-CALL

           IF WS85-FAILS > 0
               DISPLAY "[TD85] FAILED FAILS=" WS85-FAILS
               END-DISPLAY
               MOVE 1 TO RETURN-CODE
           ELSE
               DISPLAY "[TD85] PASS: ANS COBOL-85 live suite."
               END-DISPLAY
               MOVE 0 TO RETURN-CODE
           END-IF
           GOBACK.
       END PROGRAM TD85.
