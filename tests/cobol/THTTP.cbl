      *> @file THTTP.cbl
      *> @brief Full HTTP lifecycle, config, headers, cookies,
      *>        multipart, streaming callbacks, and response suite.
      *> @module THTTP
      *> @details Exercises 100% of subprograms and branches across
      *>          CAHINIT.cbl, CAHHDR.cbl, CAHCKIE.cbl, CAHPART.cbl,
      *>          CAHREQ.cbl, CAHSEND.cbl, and CAHRES.cbl.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. THTTP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY "cobol-abstract-http.cpy".
      *> @record WS-PORT Bound loopback TCP port.
           01  WS-PORT                   PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-HTTP-BASE Base http:// URL.
           01  WS-HTTP-BASE              PIC X(64) VALUE SPACES.
      *> @record WS-WS-BASE Base ws:// URL.
           01  WS-WS-BASE                PIC X(64) VALUE SPACES.
      *> @record WS-RC C helper return code.
           01  WS-RC                     PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-SET-FLG Property set/get selector (1=set, 0=get).
           01  WS-SET-FLG                PIC S9(9) COMP-5 VALUE 1.
      *> @record WS-FLD-ID Property field ID.
           01  WS-FLD-ID                 PIC S9(9) COMP-5 VALUE 1.
      *> @record WS-I64-VAL 64-bit property value.
           01  WS-I64-VAL                PIC S9(18) COMP-5 VALUE 0.
      *> @record WS-RAW-ON Raw socket transport flag (1).
           01  WS-RAW-ON                 PIC S9(9) COMP-5 VALUE 1.
      *> @record WS-CNT Header count output.
           01  WS-CNT                    PIC 9(9) COMP-5 VALUE 0.
      *> @record WS-IDX 0-based header index.
           01  WS-IDX                    PIC 9(9) COMP-5 VALUE 0.
      *> @record WS-OFF Body read offset (0).
           01  WS-OFF                    PIC 9(9) COMP-5 VALUE 0.
      *> @record WS-BLEN Response body byte length.
           01  WS-BLEN                   PIC 9(9) COMP-5 VALUE 0.
      *> @record WS-STATUS HTTP status code output.
           01  WS-STATUS                 PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-HOOK Hook selector (1=chunk, 2=upload, 3=progress).
           01  WS-HOOK                   PIC S9(9) COMP-5 VALUE 1.
      *> @record WS-CB-MODE Callback mode (0=pull, 1=ptr, 2=name).
           01  WS-CB-MODE                PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-CANCEL Cancel flag value.
           01  WS-CANCEL                 PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-FAILS Accumulated failure count.
           01  WS-FAILS                  PIC 9(9) COMP-5 VALUE 0.
      *> @record WS-METH-P 01-level HTTP POST method constant (1).
       01  WS-METH-P                     PIC S9(9) COMP-5 VALUE 1.
      *> @record WS-TMP-LEN 01-level URL length scratch slot.
       01  WS-TMP-LEN                    PIC 9(9) COMP-5 VALUE 0.
      *> @record WS-PROGPTR Native COBOL PROGRAM-POINTER.
       01  WS-PROGPTR                    USAGE PROGRAM-POINTER.
      *> @record WS-SUBNAME 32-char COBOL callback subprogram name.
       01  WS-SUBNAME                    PIC X(32) VALUE SPACES.
      *> @record WS-D1 Primary CAH-BUF-DESC descriptor.
       01  WS-D1.
      *> @field WS-D1-TAG Magic tag.
           05  WS-D1-TAG                 PIC X(8) VALUE "CAHBUF01".
      *> @field WS-D1-LEN Active length.
           05  WS-D1-LEN                 PIC 9(9) COMP-5 VALUE 0.
      *> @field WS-D1-CAP Buffer capacity.
           05  WS-D1-CAP                 PIC 9(9) COMP-5 VALUE 256.
      *> @field WS-D1-TRM Trim mode.
           05  WS-D1-TRM                 PIC 9(4) COMP-5 VALUE 1.
      *> @field WS-D1-PAD Alignment pad.
           05  WS-D1-PAD                 PIC 9(4) COMP-5 VALUE 0.
      *> @record WS-D2 Secondary CAH-BUF-DESC descriptor.
       01  WS-D2.
      *> @field WS-D2-TAG Magic tag.
           05  WS-D2-TAG                 PIC X(8) VALUE "CAHBUF01".
      *> @field WS-D2-LEN Active length.
           05  WS-D2-LEN                 PIC 9(9) COMP-5 VALUE 0.
      *> @field WS-D2-CAP Buffer capacity.
           05  WS-D2-CAP                 PIC 9(9) COMP-5 VALUE 256.
      *> @field WS-D2-TRM Trim mode.
           05  WS-D2-TRM                 PIC 9(4) COMP-5 VALUE 1.
      *> @field WS-D2-PAD Alignment pad.
           05  WS-D2-PAD                 PIC 9(4) COMP-5 VALUE 0.
      *> @record WS-D3 Tertiary CAH-BUF-DESC descriptor.
       01  WS-D3.
      *> @field WS-D3-TAG Magic tag.
           05  WS-D3-TAG                 PIC X(8) VALUE "CAHBUF01".
      *> @field WS-D3-LEN Active length.
           05  WS-D3-LEN                 PIC 9(9) COMP-5 VALUE 0.
      *> @field WS-D3-CAP Buffer capacity.
           05  WS-D3-CAP                 PIC 9(9) COMP-5 VALUE 256.
      *> @field WS-D3-TRM Trim mode.
           05  WS-D3-TRM                 PIC 9(4) COMP-5 VALUE 1.
      *> @field WS-D3-PAD Alignment pad.
           05  WS-D3-PAD                 PIC 9(4) COMP-5 VALUE 0.
      *> @record WS-D4 Quaternary CAH-BUF-DESC descriptor.
       01  WS-D4.
      *> @field WS-D4-TAG Magic tag.
           05  WS-D4-TAG                 PIC X(8) VALUE "CAHBUF01".
      *> @field WS-D4-LEN Active length.
           05  WS-D4-LEN                 PIC 9(9) COMP-5 VALUE 0.
      *> @field WS-D4-CAP Buffer capacity.
           05  WS-D4-CAP                 PIC 9(9) COMP-5 VALUE 256.
      *> @field WS-D4-TRM Trim mode.
           05  WS-D4-TRM                 PIC 9(4) COMP-5 VALUE 0.
      *> @field WS-D4-PAD Alignment pad.
           05  WS-D4-PAD                 PIC 9(4) COMP-5 VALUE 0.
      *> @record WS-B1 Primary 8192-byte character buffer.
       01  WS-B1                         PIC X(8192) VALUE SPACES.
      *> @record WS-B2 Secondary 8192-byte character buffer.
       01  WS-B2                         PIC X(8192) VALUE SPACES.
      *> @record WS-B3 Tertiary 4096-byte character buffer.
       01  WS-B3                         PIC X(4096) VALUE SPACES.
      *> @record WS-BODY-BUF 65536-byte payload buffer.
       01  WS-BODY-BUF                   PIC X(65536) VALUE SPACES.
      *> @record WS-SFX Endpoint suffix string.
       01  WS-SFX                        PIC X(16) VALUE SPACES.
      *> @record WS-SFX-LEN Endpoint suffix length.
       01  WS-SFX-LEN                    PIC 9(9) COMP-5 VALUE 0.
      *> @subprogram THTTP Execute full HTTP SDK integration suite.
      *> @return Returns 0 when all assertions pass, else 1.
      *> @errors Sets RETURN-CODE = 1 on any HTTP subsystem failure.
       PROCEDURE DIVISION.
      *> @paragraph MAIN-ENTRY Run config, hdr, jar, part, & send tests.
       MAIN-ENTRY.
           CALL "cah_mock_cob_start" USING BY REFERENCE WS-PORT
               BY REFERENCE WS-HTTP-BASE BY REFERENCE WS-WS-BASE
               RETURNING WS-RC
           END-CALL
           CALL "CAHGINIT" USING CAH-ERROR
           END-CALL
           PERFORM TEST-CONFIG-AND-CLIENT
           PERFORM TEST-HEADERS-AND-COOKIES
           PERFORM TEST-MULTIPART-UPLOAD
           PERFORM TEST-SEND-CALLBACKS-AND-RES
           CALL "CAHJARD" USING CAH-JAR-HDL CAH-ERROR
           END-CALL
           IF NOT CAH-OK
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF
           CALL "CAHCLID" USING CAH-CLIENT-HDL CAH-ERROR
           END-CALL
           CALL "CAHCFGD" USING CAH-CONFIG-HDL CAH-ERROR
           END-CALL
           CALL "CAHGCLNP" USING CAH-ERROR
           END-CALL
           CALL "cah_mock_server_stop" RETURNING WS-RC
           END-CALL
           IF WS-FAILS > 0
               DISPLAY "[THTTP] FAILED FAILS=" WS-FAILS
               END-DISPLAY
               MOVE 1 TO RETURN-CODE
           ELSE
               DISPLAY "[THTTP] PASS: full HTTP subsystem 100%."
               END-DISPLAY
               MOVE 0 TO RETURN-CODE
           END-IF
           GOBACK.

      *> @paragraph TEST-CONFIG-AND-CLIENT Exercise CAHINIT subprograms.
       TEST-CONFIG-AND-CLIENT.
           CALL "CAHCFGC" USING CAH-CONFIG-HDL CAH-ERROR
           END-CALL
           MOVE 1 TO WS-SET-FLG
           MOVE 1 TO WS-FLD-ID
           MOVE 5000 TO WS-I64-VAL
           CALL "CAHCFGTO" USING CAH-CONFIG-HDL WS-SET-FLG WS-FLD-ID
               WS-I64-VAL CAH-ERROR
           END-CALL

           MOVE 60 TO WS-FLD-ID
           MOVE 0 TO WS-I64-VAL
           CALL "CAHCFGTL" USING CAH-CONFIG-HDL WS-SET-FLG WS-FLD-ID
               WS-I64-VAL WS-D1 WS-B1 CAH-ERROR
           END-CALL

           MOVE 5 TO WS-FLD-ID
           MOVE "/etc/ssl/cert.pem" TO WS-B1
           MOVE 17 TO WS-D1-LEN
           MOVE 64 TO WS-D1-CAP
           CALL "CAHCFGTL" USING CAH-CONFIG-HDL WS-SET-FLG WS-FLD-ID
               WS-I64-VAL WS-D1 WS-B1 CAH-ERROR
           END-CALL

           MOVE 1 TO WS-FLD-ID
           MOVE "cobol-abstract-http/1.0" TO WS-B1
           MOVE 23 TO WS-D1-LEN
           CALL "CAHCFGPR" USING CAH-CONFIG-HDL WS-SET-FLG WS-FLD-ID
               WS-D1 WS-B1 CAH-ERROR
           END-CALL

           MOVE 9 TO WS-FLD-ID
           MOVE 2 TO WS-I64-VAL
           CALL "CAHCFGRT" USING CAH-CONFIG-HDL WS-SET-FLG WS-FLD-ID
               WS-I64-VAL CAH-ERROR
           END-CALL
           IF NOT CAH-OK
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF

           CALL "CAHCLIC" USING CAH-CONFIG-HDL WS-RAW-ON CAH-CLIENT-HDL
               CAH-ERROR
           END-CALL
           CALL "CAHJARC" USING CAH-JAR-HDL CAH-ERROR
           END-CALL
           MOVE WS-HTTP-BASE TO WS-B1(1:64)
           MOVE 0 TO WS-D1-LEN
           MOVE 64 TO WS-D1-CAP
           MOVE 1 TO WS-D1-TRM
           CALL "CAHCLIB" USING CAH-CLIENT-HDL WS-D1 WS-B1 CAH-JAR-HDL
               CAH-ERROR
           END-CALL
           IF NOT CAH-OK
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF.

      *> @paragraph TEST-HEADERS-AND-COOKIES Exercise CAHHDR & CAHCKIE.
       TEST-HEADERS-AND-COOKIES.
           CALL "CAHHDCR" USING CAH-HDRS-HDL CAH-ERROR
           END-CALL
           MOVE "X-Custom" TO WS-B1
           MOVE 8 TO WS-D1-LEN
           MOVE 64 TO WS-D1-CAP
           MOVE "Val-42" TO WS-B2
           MOVE 6 TO WS-D2-LEN
           MOVE 64 TO WS-D2-CAP
           CALL "CAHHDAD" USING CAH-HDRS-HDL WS-D1 WS-B1 WS-D2 WS-B2
               CAH-ERROR
           END-CALL
           CALL "CAHHDCN" USING CAH-HDRS-HDL WS-CNT CAH-ERROR
           END-CALL
           IF NOT CAH-OK OR WS-CNT NOT = 1
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF
           MOVE SPACES TO WS-B2
           MOVE 0 TO WS-D2-LEN
           CALL "CAHHDGT" USING CAH-HDRS-HDL WS-D1 WS-B1 WS-D2 WS-B2
               CAH-ERROR
           END-CALL
           IF NOT CAH-OK OR WS-B2(1:6) NOT = "Val-42"
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF
           MOVE 0 TO WS-IDX
           CALL "CAHHDAT" USING CAH-HDRS-HDL WS-IDX WS-D1 WS-B1
               WS-D2 WS-B2 CAH-ERROR
           END-CALL
           CALL "CAHHDRM" USING CAH-HDRS-HDL WS-D1 WS-B1 CAH-ERROR
           END-CALL
           CALL "CAHHDFR" USING CAH-HDRS-HDL CAH-ERROR
           END-CALL
           IF NOT CAH-OK
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF

           MOVE "tok" TO WS-B1
           MOVE 3 TO WS-D1-LEN
           MOVE "abc" TO WS-B2
           MOVE 3 TO WS-D2-LEN
           CALL "CAHJARS" USING CAH-JAR-HDL WS-D1 WS-B1 WS-D2 WS-B2
               CAH-ERROR
           END-CALL
           MOVE SPACES TO WS-B2
           CALL "CAHJARG" USING CAH-JAR-HDL WS-D1 WS-B1 WS-D2 WS-B2
               CAH-ERROR
           END-CALL
           MOVE "sid=xyz; Path=/" TO WS-B1
           MOVE 15 TO WS-D1-LEN
           CALL "CAHJARP" USING CAH-JAR-HDL WS-D1 WS-B1 CAH-ERROR
           END-CALL
           MOVE "http://127.0.0.1/ok" TO WS-B1
           MOVE 19 TO WS-D1-LEN
           MOVE 256 TO WS-D2-CAP
           CALL "CAHJARB" USING CAH-JAR-HDL WS-D1 WS-B1 WS-D2 WS-B2
               CAH-ERROR
           END-CALL
           IF NOT CAH-OK
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF.

      *> @paragraph TEST-MULTIPART-UPLOAD Exercise all CAHPART ops.
       TEST-MULTIPART-UPLOAD.
           CALL "CAHPRTC" USING CAH-PARTS-HDL CAH-ERROR
           END-CALL
           CALL "CAHPRTD" USING CAH-PARTS-HDL CAH-ERROR
           END-CALL
           CALL "CAHREQC" USING CAH-REQ-HDL CAH-ERROR
           END-CALL
           CALL "CAHREQM" USING CAH-REQ-HDL WS-METH-P CAH-ERROR
           END-CALL
           MOVE "/multipart" TO WS-SFX
           MOVE 10 TO WS-SFX-LEN
           CALL "cah_mock_cob_url" USING BY REFERENCE WS-SFX
               BY VALUE WS-SFX-LEN BY REFERENCE WS-B1
               BY REFERENCE WS-TMP-LEN RETURNING WS-RC
           END-CALL
           MOVE WS-TMP-LEN TO WS-D1-LEN
           MOVE 256 TO WS-D1-CAP
           CALL "CAHREQU" USING CAH-REQ-HDL WS-D1 WS-B1 CAH-ERROR
           END-CALL

           MOVE "doc" TO WS-B1
           MOVE 3 TO WS-D1-LEN
           MOVE 32 TO WS-D1-CAP
           MOVE "a.txt" TO WS-B2
           MOVE 5 TO WS-D2-LEN
           MOVE 32 TO WS-D2-CAP
           MOVE "text/plain" TO WS-B3
           MOVE 10 TO WS-D3-LEN
           MOVE 32 TO WS-D3-CAP
           MOVE "hello-multipart-payload" TO WS-BODY-BUF(1:23)
           MOVE 23 TO WS-D4-LEN
           MOVE 64 TO WS-D4-CAP
           MOVE 0 TO WS-D4-TRM
           CALL "CAHPRTA" USING CAH-REQ-HDL WS-D1 WS-B1 WS-D2 WS-B2
               WS-D3 WS-B3 WS-D4 WS-BODY-BUF CAH-ERROR
           END-CALL

           MOVE "X-Part-Meta" TO WS-B1
           MOVE 11 TO WS-D1-LEN
           MOVE "v1" TO WS-B2
           MOVE 2 TO WS-D2-LEN
           CALL "CAHPRTH" USING CAH-REQ-HDL WS-D1 WS-B1 WS-D2 WS-B2
               CAH-ERROR
           END-CALL
           CALL "CAHPRTF" USING CAH-REQ-HDL CAH-ERROR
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
           CALL "CAHREQD" USING CAH-REQ-HDL CAH-ERROR
           END-CALL.

      *> @paragraph TEST-SEND-CALLBACKS-AND-RES Exercise CAHREQ/CAHRES.
       TEST-SEND-CALLBACKS-AND-RES.
           CALL "CAHREST" USING CAH-RES-HDL WS-STATUS CAH-ERROR
           END-CALL
           IF CAH-OK
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF

           CALL "CAHREQC" USING CAH-REQ-HDL CAH-ERROR
           END-CALL
           CALL "CAHREQM" USING CAH-REQ-HDL WS-METH-P CAH-ERROR
           END-CALL
           MOVE "/echo" TO WS-SFX
           MOVE 5 TO WS-SFX-LEN
           CALL "cah_mock_cob_url" USING BY REFERENCE WS-SFX
               BY VALUE WS-SFX-LEN BY REFERENCE WS-B1
               BY REFERENCE WS-TMP-LEN RETURNING WS-RC
           END-CALL
           MOVE WS-TMP-LEN TO WS-D1-LEN
           MOVE 256 TO WS-D1-CAP
           CALL "CAHREQU" USING CAH-REQ-HDL WS-D1 WS-B1 CAH-ERROR
           END-CALL

           MOVE "X-Echo" TO WS-B1
           MOVE 6 TO WS-D1-LEN
           MOVE 32 TO WS-D1-CAP
           MOVE "ping-hdr" TO WS-B2
           MOVE 8 TO WS-D2-LEN
           MOVE 32 TO WS-D2-CAP
           CALL "CAHREQH" USING CAH-REQ-HDL WS-D1 WS-B1 WS-D2 WS-B2
               CAH-ERROR
           END-CALL

           MOVE X"434F42004F4B" TO WS-BODY-BUF(1:6)
           MOVE 6 TO WS-D4-LEN
           MOVE 64 TO WS-D4-CAP
           MOVE 0 TO WS-D4-TRM
           CALL "CAHREQB" USING CAH-REQ-HDL WS-D4 WS-BODY-BUF CAH-ERROR
           END-CALL

           MOVE 3 TO WS-HOOK
           MOVE 2 TO WS-CB-MODE
           MOVE "THTTPCBK" TO WS-SUBNAME
           CALL "CAHREQS" USING CAH-REQ-HDL WS-HOOK WS-CB-MODE
               WS-PROGPTR WS-SUBNAME WS-D4 WS-BODY-BUF CAH-ERROR
           END-CALL

           MOVE 0 TO WS-CANCEL
           CALL "CAHREQX" USING CAH-REQ-HDL WS-CANCEL CAH-ERROR
           END-CALL

           CALL "CAHRAWS" USING CAH-CLIENT-HDL CAH-REQ-HDL CAH-RES-HDL
               CAH-ERROR
           END-CALL
           CALL "CAHREST" USING CAH-RES-HDL WS-STATUS CAH-ERROR
           END-CALL
           CALL "CAHRELN" USING CAH-RES-HDL WS-BLEN CAH-ERROR
           END-CALL
           IF NOT CAH-OK OR WS-STATUS NOT = 200 OR WS-BLEN NOT = 6
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF

           MOVE SPACES TO WS-BODY-BUF(1:16)
           MOVE 0 TO WS-OFF
           MOVE 64 TO WS-D4-CAP
           CALL "CAHREBD" USING CAH-RES-HDL WS-OFF WS-D4 WS-BODY-BUF
               CAH-ERROR
           END-CALL
           IF NOT CAH-OK OR WS-BODY-BUF(1:6) NOT = X"434F42004F4B"
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF

           MOVE "X-Echo-Reply" TO WS-B1
           MOVE 12 TO WS-D1-LEN
           MOVE 32 TO WS-D1-CAP
           MOVE 64 TO WS-D2-CAP
           CALL "CAHREHD" USING CAH-RES-HDL WS-D1 WS-B1 WS-D2 WS-B2
               CAH-ERROR
           END-CALL
           IF NOT CAH-OK OR WS-B2(1:8) NOT = "ping-hdr"
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF

           CALL "CAHREHC" USING CAH-RES-HDL WS-CNT CAH-ERROR
           END-CALL
           MOVE 0 TO WS-IDX
           CALL "CAHREHA" USING CAH-RES-HDL WS-IDX WS-D1 WS-B1
               WS-D2 WS-B2 CAH-ERROR
           END-CALL

           MOVE "cah_thttp_out.bin" TO WS-B3
           MOVE 17 TO WS-D3-LEN
           MOVE 64 TO WS-D3-CAP
           MOVE 1 TO WS-D3-TRM
           CALL "CAHRESV" USING CAH-RES-HDL WS-D3 WS-B3 CAH-ERROR
           END-CALL
           IF NOT CAH-OK
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF
           MOVE "cah_thttp_out.bin" & X"00" TO WS-B3
           CALL "remove" USING BY REFERENCE WS-B3 RETURNING WS-RC
           END-CALL
           CALL "CAHREFR" USING CAH-RES-HDL CAH-ERROR
           END-CALL

           SET WS-PROGPTR TO ENTRY "THTTPCBK"
           MOVE 1 TO WS-HOOK
           MOVE 1 TO WS-CB-MODE
           CALL "CAHREQS" USING CAH-REQ-HDL WS-HOOK WS-CB-MODE
               WS-PROGPTR WS-SUBNAME WS-D4 WS-BODY-BUF CAH-ERROR
           END-CALL
           CALL "CAHRAWS" USING CAH-CLIENT-HDL CAH-REQ-HDL CAH-RES-HDL
               CAH-ERROR
           END-CALL
           IF NOT CAH-OK
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF
           CALL "CAHREFR" USING CAH-RES-HDL CAH-ERROR
           END-CALL
           CALL "CAHREQD" USING CAH-REQ-HDL CAH-ERROR
           END-CALL.
       END PROGRAM THTTP.

      *> @module THTTPCBK
       IDENTIFICATION DIVISION.
       PROGRAM-ID. THTTPCBK.
       DATA DIVISION.
       LINKAGE SECTION.
      *> @record LS-EV Callback event record.
       01  LS-EV                         PIC X(168).
      *> @record LS-PAYLOAD Callback chunk payload buffer.
       01  LS-PAYLOAD                    PIC X(4096).
       COPY "cah-err.cpy".
      *> @subprogram THTTPCBK Streaming chunk/progress test callback.
      *> @param LS-EV Incoming CAH-EVENT-REC header.
      *> @param LS-PAYLOAD Incoming chunk byte buffer.
      *> @param CAH-ERROR Callback error status record.
      *> @return Leaves CAH-OK (0) to continue transfer.
      *> @errors Never errors in positive test.
       PROCEDURE DIVISION USING LS-EV LS-PAYLOAD CAH-ERROR.
      *> @paragraph MAIN-CB Accept chunk/progress notification.
       MAIN-CB.
           MOVE 0 TO CAH-ERR-CODE
           GOBACK.
       END PROGRAM THTTPCBK.
