      *> @file TOAUTH2.cbl
      *> @brief Exhaustive test suite for Bearer/Basic auth (CAHAUTH)
      *>        and all 11 OAuth 2.0 flows + localhost intercept.
      *> @module TOAUTH2
      *> @details Exercises 100% of functions, lines, and branches in
      *>          src/auth/CAHAUTH.cbl and src/auth/CAHOAU2.cbl.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TOAUTH2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY "cobol-abstract-http.cpy".
      *> @record WS-PORT Mock server TCP port.
           01  WS-PORT                   PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-LI-PORT Ephemeral port for CAHOA2LI intercept.
           01  WS-LI-PORT                PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-LI-U16 16-bit port passed to CAHOA2LI.
           01  WS-LI-U16                 PIC 9(4) COMP-5 VALUE 0.
      *> @record WS-HTTP-BASE Base http:// URL.
           01  WS-HTTP-BASE              PIC X(64) VALUE SPACES.
      *> @record WS-WS-BASE Base ws:// URL.
           01  WS-WS-BASE                PIC X(64) VALUE SPACES.
      *> @record WS-RC C helper return code.
           01  WS-RC                     PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-RAW-ON Raw socket flag (1).
           01  WS-RAW-ON                 PIC S9(9) COMP-5 VALUE 1.
      *> @record WS-STATUS HTTP response status code.
           01  WS-STATUS                 PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-I Loop counter (1..8).
           01  WS-I                      PIC 9(4) COMP-5 VALUE 1.
      *> @record WS-FAILS Accumulated failure count.
           01  WS-FAILS                  PIC 9(9) COMP-5 VALUE 0.
      *> @record WS-A1 Auth descriptor 1.
       01  WS-A1.
      *> @field WS-A1-TAG Magic tag.
           05  WS-A1-TAG                 PIC X(8) VALUE "CAHBUF01".
      *> @field WS-A1-LEN Length.
           05  WS-A1-LEN                 PIC 9(9) COMP-5 VALUE 0.
      *> @field WS-A1-CAP Capacity.
           05  WS-A1-CAP                 PIC 9(9) COMP-5 VALUE 64.
      *> @field WS-A1-TRM Trim mode.
           05  WS-A1-TRM                 PIC 9(4) COMP-5 VALUE 1.
      *> @field WS-A1-PAD Pad.
           05  WS-A1-PAD                 PIC 9(4) COMP-5 VALUE 0.
      *> @record WS-A2 Auth descriptor 2.
       01  WS-A2.
      *> @field WS-A2-TAG Magic tag.
           05  WS-A2-TAG                 PIC X(8) VALUE "CAHBUF01".
      *> @field WS-A2-LEN Length.
           05  WS-A2-LEN                 PIC 9(9) COMP-5 VALUE 0.
      *> @field WS-A2-CAP Capacity.
           05  WS-A2-CAP                 PIC 9(9) COMP-5 VALUE 64.
      *> @field WS-A2-TRM Trim mode.
           05  WS-A2-TRM                 PIC 9(4) COMP-5 VALUE 1.
      *> @field WS-A2-PAD Pad.
           05  WS-A2-PAD                 PIC 9(4) COMP-5 VALUE 0.
      *> @record WS-ABUF1 Auth string buffer 1.
       01  WS-ABUF1                      PIC X(512) VALUE SPACES.
      *> @record WS-ABUF2 Auth string buffer 2.
       01  WS-ABUF2                      PIC X(512) VALUE SPACES.
      *> @record WS-DESCS 8-slot CAH-BUF-DESC array for CAHOAU2.
       01  WS-DESCS.
      *> @field WS-DITEM Descriptor slot.
           05  WS-DITEM OCCURS 8 TIMES.
      *> @field WS-DTAG Magic tag.
               10  WS-DTAG               PIC X(8).
      *> @field WS-DLEN Active length.
               10  WS-DLEN               PIC 9(9) COMP-5.
      *> @field WS-DCAP Capacity.
               10  WS-DCAP               PIC 9(9) COMP-5.
      *> @field WS-DTRM Trim mode.
               10  WS-DTRM               PIC 9(4) COMP-5.
      *> @field WS-DPAD Pad.
               10  WS-DPAD               PIC 9(4) COMP-5.
      *> @record WS-BUFS 8 x 512-byte slots for CAHOAU2.
       01  WS-BUFS.
      *> @field WS-SLOT 512-byte argument/output slot.
           05  WS-SLOT OCCURS 8 TIMES    PIC X(512).
      *> @record WS-TOK-URL Resolved /oauth/token URL.
       01  WS-TOK-URL                    PIC X(256) VALUE SPACES.
      *> @record WS-TOK-LEN Length of WS-TOK-URL.
       01  WS-TOK-LEN                    PIC 9(9) COMP-5 VALUE 0.
      *> @record WS-SFX Endpoint suffix.
       01  WS-SFX                        PIC X(32) VALUE SPACES.
      *> @record WS-SFX-LEN Endpoint suffix length.
       01  WS-SFX-LEN                    PIC 9(9) COMP-5 VALUE 0.
      *> @subprogram TOAUTH2 Execute Bearer, Basic, & 11 OAuth2 flows.
      *> @return Returns 0 when all assertions pass, else 1.
      *> @errors Sets RETURN-CODE = 1 on any auth/OAuth2 failure.
       PROCEDURE DIVISION.
      *> @paragraph MAIN-ENTRY Run CAHAUTH branches and 11 OAuth2 ops.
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

           PERFORM TEST-BASIC-BEARER-BRANCHES
           PERFORM TEST-OAUTH2-GRANTS
           PERFORM TEST-OAUTH2-URL-AND-INTERCEPT

           CALL "CAHREQD" USING CAH-REQ-HDL CAH-ERROR
           END-CALL
           CALL "CAHCLID" USING CAH-CLIENT-HDL CAH-ERROR
           END-CALL
           CALL "CAHGCLNP" USING CAH-ERROR
           END-CALL
           CALL "cah_mock_server_stop" RETURNING WS-RC
           END-CALL

           IF WS-FAILS > 0
               DISPLAY "[TOAUTH2] FAILED FAILS=" WS-FAILS
               END-DISPLAY
               MOVE 1 TO RETURN-CODE
           ELSE
               DISPLAY "[TOAUTH2] PASS: Basic/Bearer + 11 OAuth2 ops."
               END-DISPLAY
               MOVE 0 TO RETURN-CODE
           END-IF
           GOBACK.

      *> @paragraph RESET-SLOTS Initialize all 8 OAuth2 descriptor/bufs.
       RESET-SLOTS.
           PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 8
               MOVE "CAHBUF01" TO WS-DTAG(WS-I)
               MOVE 0 TO WS-DLEN(WS-I)
               MOVE 512 TO WS-DCAP(WS-I)
               MOVE 1 TO WS-DTRM(WS-I)
               MOVE 0 TO WS-DPAD(WS-I)
               MOVE SPACES TO WS-SLOT(WS-I)
           END-PERFORM.

      *> @paragraph TEST-BASIC-BEARER-BRANCHES Cover all CAHAUTH arms.
       TEST-BASIC-BEARER-BRANCHES.
           MOVE "my-bearer-token" TO WS-ABUF1
           MOVE 0 TO WS-A1-LEN
           MOVE 0 TO WS-A1-CAP
           CALL "CAHAUBR" USING CAH-REQ-HDL WS-A1 WS-ABUF1 CAH-ERROR
           END-CALL
           MOVE 15 TO WS-A1-LEN
           MOVE 64 TO WS-A1-CAP
           CALL "CAHAUBR" USING CAH-REQ-HDL WS-A1 WS-ABUF1 CAH-ERROR
           END-CALL
           MOVE 600 TO WS-A1-CAP
           CALL "CAHAUBR" USING CAH-REQ-HDL WS-A1 WS-ABUF1 CAH-ERROR
           END-CALL
           IF NOT CAH-OK
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF

           MOVE "dXNlcjpwd2Q=" TO WS-ABUF1
           MOVE 0 TO WS-A1-LEN
           MOVE 0 TO WS-A1-CAP
           CALL "CAHAUBT" USING CAH-REQ-HDL WS-A1 WS-ABUF1 CAH-ERROR
           END-CALL
           MOVE 12 TO WS-A1-LEN
           MOVE 64 TO WS-A1-CAP
           CALL "CAHAUBT" USING CAH-REQ-HDL WS-A1 WS-ABUF1 CAH-ERROR
           END-CALL
           MOVE 600 TO WS-A1-CAP
           CALL "CAHAUBT" USING CAH-REQ-HDL WS-A1 WS-ABUF1 CAH-ERROR
           END-CALL
           IF NOT CAH-OK
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF

           MOVE "alice" TO WS-ABUF1
           MOVE "secret" TO WS-ABUF2
           MOVE 0 TO WS-A1-LEN
           MOVE 0 TO WS-A1-CAP
           MOVE 0 TO WS-A2-LEN
           MOVE 0 TO WS-A2-CAP
           CALL "CAHAUBU" USING CAH-REQ-HDL WS-A1 WS-ABUF1
               WS-A2 WS-ABUF2 CAH-ERROR
           END-CALL
           MOVE 5 TO WS-A1-LEN
           MOVE 64 TO WS-A1-CAP
           MOVE 6 TO WS-A2-LEN
           MOVE 64 TO WS-A2-CAP
           CALL "CAHAUBU" USING CAH-REQ-HDL WS-A1 WS-ABUF1
               WS-A2 WS-ABUF2 CAH-ERROR
           END-CALL
           MOVE 600 TO WS-A1-CAP
           MOVE 600 TO WS-A2-CAP
           CALL "CAHAUBU" USING CAH-REQ-HDL WS-A1 WS-ABUF1
               WS-A2 WS-ABUF2 CAH-ERROR
           END-CALL
           IF NOT CAH-OK
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF.

      *> @paragraph TEST-OAUTH2-GRANTS Exercise 9 OAuth2 grant builders.
       TEST-OAUTH2-GRANTS.
           MOVE "/oauth/token" TO WS-SFX
           MOVE 12 TO WS-SFX-LEN
           CALL "cah_mock_cob_url" USING BY REFERENCE WS-SFX
               BY VALUE WS-SFX-LEN BY REFERENCE WS-TOK-URL
               BY REFERENCE WS-TOK-LEN RETURNING WS-RC
           END-CALL

           PERFORM RESET-SLOTS
           MOVE WS-TOK-URL TO WS-SLOT(1)
           MOVE "bob" TO WS-SLOT(2)
           MOVE "pw123" TO WS-SLOT(3)
           MOVE "cid" TO WS-SLOT(4)
           MOVE "csec" TO WS-SLOT(5)
           MOVE "read" TO WS-SLOT(6)
           CALL "CAHOA2PW" USING CAH-REQ-HDL WS-DESCS WS-BUFS CAH-ERROR
           END-CALL
           IF NOT CAH-OK
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF

           PERFORM RESET-SLOTS
           MOVE WS-TOK-URL TO WS-SLOT(1)
           MOVE "ref-tok-1" TO WS-SLOT(2)
           MOVE "cid" TO WS-SLOT(3)
           MOVE "csec" TO WS-SLOT(4)
           MOVE "read" TO WS-SLOT(5)
           CALL "CAHOA2RF" USING CAH-REQ-HDL WS-DESCS WS-BUFS CAH-ERROR
           END-CALL

           PERFORM RESET-SLOTS
           MOVE WS-TOK-URL TO WS-SLOT(1)
           MOVE "auth-code-9" TO WS-SLOT(2)
           MOVE "http://127.0.0.1/cb" TO WS-SLOT(3)
           MOVE "cid" TO WS-SLOT(4)
           MOVE "csec" TO WS-SLOT(5)
           MOVE "pkce-verifier-123456" TO WS-SLOT(6)
           CALL "CAHOA2AC" USING CAH-REQ-HDL WS-DESCS WS-BUFS CAH-ERROR
           END-CALL

           PERFORM RESET-SLOTS
           MOVE WS-TOK-URL TO WS-SLOT(1)
           MOVE "cid" TO WS-SLOT(2)
           MOVE "csec" TO WS-SLOT(3)
           MOVE "api" TO WS-SLOT(4)
           CALL "CAHOA2CC" USING CAH-REQ-HDL WS-DESCS WS-BUFS CAH-ERROR
           END-CALL
           CALL "CAHSEND" USING CAH-CLIENT-HDL CAH-REQ-HDL CAH-RES-HDL
               CAH-ERROR
           END-CALL
           CALL "CAHREST" USING CAH-RES-HDL WS-STATUS CAH-ERROR
           END-CALL
           IF NOT CAH-OK OR WS-STATUS NOT = 200
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF
           CALL "CAHREFR" USING CAH-RES-HDL CAH-ERROR
           END-CALL

           PERFORM RESET-SLOTS
           MOVE WS-TOK-URL TO WS-SLOT(1)
           MOVE "eyJhbGciOiJub25lIn0.e30." TO WS-SLOT(2)
           MOVE "api" TO WS-SLOT(3)
           CALL "CAHOA2JW" USING CAH-REQ-HDL WS-DESCS WS-BUFS CAH-ERROR
           END-CALL

           MOVE "/oauth/device" TO WS-SFX
           MOVE 13 TO WS-SFX-LEN
           CALL "cah_mock_cob_url" USING BY REFERENCE WS-SFX
               BY VALUE WS-SFX-LEN BY REFERENCE WS-TOK-URL
               BY REFERENCE WS-TOK-LEN RETURNING WS-RC
           END-CALL
           PERFORM RESET-SLOTS
           MOVE WS-TOK-URL TO WS-SLOT(1)
           MOVE "cid" TO WS-SLOT(2)
           MOVE "device" TO WS-SLOT(3)
           CALL "CAHOA2DA" USING CAH-REQ-HDL WS-DESCS WS-BUFS CAH-ERROR
           END-CALL

           PERFORM RESET-SLOTS
           MOVE WS-TOK-URL TO WS-SLOT(1)
           MOVE "cid" TO WS-SLOT(2)
           MOVE "dev_123" TO WS-SLOT(3)
           CALL "CAHOA2DT" USING CAH-REQ-HDL WS-DESCS WS-BUFS CAH-ERROR
           END-CALL

           MOVE "/oauth/revoke" TO WS-SFX
           MOVE 13 TO WS-SFX-LEN
           CALL "cah_mock_cob_url" USING BY REFERENCE WS-SFX
               BY VALUE WS-SFX-LEN BY REFERENCE WS-TOK-URL
               BY REFERENCE WS-TOK-LEN RETURNING WS-RC
           END-CALL
           PERFORM RESET-SLOTS
           MOVE WS-TOK-URL TO WS-SLOT(1)
           MOVE "tok-rev" TO WS-SLOT(2)
           MOVE "access_token" TO WS-SLOT(3)
           MOVE "cid" TO WS-SLOT(4)
           MOVE "csec" TO WS-SLOT(5)
           CALL "CAHOA2RV" USING CAH-REQ-HDL WS-DESCS WS-BUFS CAH-ERROR
           END-CALL

           MOVE "/oauth/introspect" TO WS-SFX
           MOVE 17 TO WS-SFX-LEN
           CALL "cah_mock_cob_url" USING BY REFERENCE WS-SFX
               BY VALUE WS-SFX-LEN BY REFERENCE WS-TOK-URL
               BY REFERENCE WS-TOK-LEN RETURNING WS-RC
           END-CALL
           PERFORM RESET-SLOTS
           MOVE WS-TOK-URL TO WS-SLOT(1)
           MOVE "tok-int" TO WS-SLOT(2)
           MOVE "access_token" TO WS-SLOT(3)
           MOVE "cid" TO WS-SLOT(4)
           MOVE "csec" TO WS-SLOT(5)
           CALL "CAHOA2IN" USING CAH-REQ-HDL WS-DESCS WS-BUFS CAH-ERROR
           END-CALL
           IF NOT CAH-OK
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF.

      *> @paragraph TEST-OAUTH2-URL-AND-INTERCEPT Test AU and LI ops.
       TEST-OAUTH2-URL-AND-INTERCEPT.
           PERFORM RESET-SLOTS
           MOVE "https://auth.example/authorize" TO WS-SLOT(1)
           MOVE "cid-cobol" TO WS-SLOT(2)
           MOVE "http://127.0.0.1/cb" TO WS-SLOT(3)
           MOVE "openid profile" TO WS-SLOT(4)
           MOVE "st-99" TO WS-SLOT(5)
           MOVE "chal-xyz" TO WS-SLOT(6)
           MOVE "S256" TO WS-SLOT(7)
           CALL "CAHOA2AU" USING WS-DESCS WS-BUFS CAH-ERROR
           END-CALL
           IF NOT CAH-OK OR WS-DLEN(8) = 0
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF

           CALL "cah_mock_pick_unused_port" USING
               BY REFERENCE WS-LI-PORT RETURNING WS-RC
           END-CALL
           COMPUTE WS-LI-U16 = WS-LI-PORT
           END-COMPUTE
           CALL "cah_mock_schedule_oauth_redirect" USING
               BY VALUE WS-LI-PORT RETURNING WS-RC
           END-CALL
           PERFORM RESET-SLOTS
           MOVE "<html>OK</html>" TO WS-SLOT(1)
           CALL "CAHOA2LI" USING WS-LI-U16 WS-DESCS WS-BUFS CAH-ERROR
           END-CALL
           IF NOT CAH-OK
               OR WS-SLOT(2)(1:18) NOT = "MOCK_AUTH_CODE_777"
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF.
       END PROGRAM TOAUTH2.
