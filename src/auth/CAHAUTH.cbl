      *> @file CAHAUTH.cbl
      *> @brief HTTP Bearer and RFC 7617 Basic Authentication SDK
      *>        subprograms for cobol-abstract-http.
      *> @module CAHAUTH
      *> @details Provides CAHAUBR (Bearer token), CAHAUBT (pre-encoded
      *>          Basic token), and CAHAUBU (username + password).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHAUBR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-WORK Staging buffers for cah_ffi_oauth2_flat.
       01  WS-WORK.
      *> @field WS-OP Operation selector (1=set_auth_bearer).
           05  WS-OP                     PIC S9(9) COMP-5 VALUE 1.
      *> @field WS-PORT Unused port (0).
           05  WS-PORT                   PIC 9(4) COMP-5 VALUE 0.
      *> @field WS-STRIDE Slot stride in bytes (512).
           05  WS-STRIDE                 PIC 9(9) COMP-5 VALUE 512.
      *> @field WS-RC C return status.
           05  WS-RC                     PIC S9(9) COMP-5 VALUE 0.
      *> @field WS-I Loop counter (1..8).
           05  WS-I                      PIC 9(4) COMP-5 VALUE 1.
      *> @record WS-DESCS Contiguous 8-slot CAH-BUF-DESC array.
       01  WS-DESCS.
      *> @field WS-DESC-ITEM Descriptor entry.
           05  WS-DESC-ITEM OCCURS 8 TIMES.
      *> @field WS-D-TAG Magic tag ('CAHBUF01').
               10  WS-D-TAG              PIC X(8).
      *> @field WS-D-LEN Active byte length.
               10  WS-D-LEN              PIC 9(9) COMP-5.
      *> @field WS-D-CAP Slot byte capacity.
               10  WS-D-CAP              PIC 9(9) COMP-5.
      *> @field WS-D-TRIM Trim mode.
               10  WS-D-TRIM             PIC 9(4) COMP-5.
      *> @field WS-D-PAD Alignment pad.
               10  WS-D-PAD              PIC 9(4) COMP-5.
      *> @record WS-FLAT-BUFS Contiguous 8 x 512-byte string slots.
       01  WS-FLAT-BUFS.
      *> @field WS-SLOT-BUF 512-byte character slot.
           05  WS-SLOT-BUF OCCURS 8 TIMES PIC X(512).
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-TOK-BUF Bearer token string buffer.
       01  LS-TOK-BUF                    PIC X(512).
       COPY "cah-err.cpy".
      *> @subprogram CAHAUBR Set HTTP Bearer token Authorization header.
      *> @param CAH-REQ-HDL Target HTTP request handle.
      *> @param CAH-BUF-DESC Token CAH-BUF-DESC descriptor.
      *> @param LS-TOK-BUF Bearer token character buffer.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Applies Authorization: Bearer <token> header.
      *> @errors Sets CAH-ERR-INVAL, CAH-ERR-BAD-TAG, or CAH-ERR-NOMEM.
       PROCEDURE DIVISION USING CAH-REQ-HDL CAH-BUF-DESC LS-TOK-BUF
           CAH-ERROR.
      *> @paragraph MAIN-ENTRY Stage slot 1 and call
      *>  cah_ffi_oauth2_flat.
       MAIN-ENTRY.
           PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 8
               MOVE "CAHBUF01" TO WS-D-TAG(WS-I)
               MOVE 0 TO WS-D-LEN(WS-I)
               MOVE 0 TO WS-D-CAP(WS-I)
               MOVE 1 TO WS-D-TRIM(WS-I)
               MOVE 0 TO WS-D-PAD(WS-I)
               MOVE SPACES TO WS-SLOT-BUF(WS-I)
           END-PERFORM
           MOVE CAH-BUF-TAG TO WS-D-TAG(1)
           MOVE CAH-BUF-LEN TO WS-D-LEN(1)
           IF CAH-BUF-CAP > 512
               MOVE 512 TO WS-D-CAP(1)
           ELSE
               MOVE CAH-BUF-CAP TO WS-D-CAP(1)
           END-IF
           MOVE CAH-BUF-TRIM-MODE TO WS-D-TRIM(1)
           IF WS-D-CAP(1) > 0
               MOVE LS-TOK-BUF(1:WS-D-CAP(1)) TO WS-SLOT-BUF(1)
           END-IF
           CALL "cah_ffi_oauth2_flat" USING
               BY VALUE WS-OP
               BY REFERENCE CAH-REQ-HDL
               BY VALUE WS-PORT
               BY VALUE WS-STRIDE
               BY REFERENCE WS-DESCS
               BY REFERENCE WS-FLAT-BUFS
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHAUBR.

      *> @module CAHAUBT
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHAUBT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-WORK Staging buffers for CAHAUBT.
       01  WS-WORK.
      *> @field WS-OP Operation selector (2=set_auth_basic).
           05  WS-OP                     PIC S9(9) COMP-5 VALUE 2.
      *> @field WS-PORT Unused port (0).
           05  WS-PORT                   PIC 9(4) COMP-5 VALUE 0.
      *> @field WS-STRIDE Slot stride in bytes (512).
           05  WS-STRIDE                 PIC 9(9) COMP-5 VALUE 512.
      *> @field WS-RC C return status.
           05  WS-RC                     PIC S9(9) COMP-5 VALUE 0.
      *> @field WS-I Loop counter (1..8).
           05  WS-I                      PIC 9(4) COMP-5 VALUE 1.
      *> @record WS-DESCS Contiguous 8-slot CAH-BUF-DESC array.
       01  WS-DESCS.
      *> @field WS-DESC-ITEM Descriptor entry.
           05  WS-DESC-ITEM OCCURS 8 TIMES.
      *> @field WS-D-TAG Magic tag.
               10  WS-D-TAG              PIC X(8).
      *> @field WS-D-LEN Active length.
               10  WS-D-LEN              PIC 9(9) COMP-5.
      *> @field WS-D-CAP Slot capacity.
               10  WS-D-CAP              PIC 9(9) COMP-5.
      *> @field WS-D-TRIM Trim mode.
               10  WS-D-TRIM             PIC 9(4) COMP-5.
      *> @field WS-D-PAD Alignment pad.
               10  WS-D-PAD              PIC 9(4) COMP-5.
      *> @record WS-FLAT-BUFS Contiguous 8 x 512-byte string slots.
       01  WS-FLAT-BUFS.
      *> @field WS-SLOT-BUF 512-byte character slot.
           05  WS-SLOT-BUF OCCURS 8 TIMES PIC X(512).
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-B64-BUF Pre-encoded Base64 Basic token buffer.
       01  LS-B64-BUF                    PIC X(512).
       COPY "cah-err.cpy".
      *> @subprogram CAHAUBT Set pre-encoded HTTP Basic auth header.
      *> @param CAH-REQ-HDL Target HTTP request handle.
      *> @param CAH-BUF-DESC Token CAH-BUF-DESC descriptor.
      *> @param LS-B64-BUF Base64-encoded credentials buffer.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Applies Authorization: Basic <b64> header.
      *> @errors Sets CAH-ERR-INVAL, CAH-ERR-BAD-TAG, or CAH-ERR-NOMEM.
       PROCEDURE DIVISION USING CAH-REQ-HDL CAH-BUF-DESC LS-B64-BUF
           CAH-ERROR.
      *> @paragraph MAIN-ENTRY Stage slot 1 and call
      *>  cah_ffi_oauth2_flat.
       MAIN-ENTRY.
           PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 8
               MOVE "CAHBUF01" TO WS-D-TAG(WS-I)
               MOVE 0 TO WS-D-LEN(WS-I)
               MOVE 0 TO WS-D-CAP(WS-I)
               MOVE 1 TO WS-D-TRIM(WS-I)
               MOVE 0 TO WS-D-PAD(WS-I)
               MOVE SPACES TO WS-SLOT-BUF(WS-I)
           END-PERFORM
           MOVE CAH-BUF-TAG TO WS-D-TAG(1)
           MOVE CAH-BUF-LEN TO WS-D-LEN(1)
           IF CAH-BUF-CAP > 512
               MOVE 512 TO WS-D-CAP(1)
           ELSE
               MOVE CAH-BUF-CAP TO WS-D-CAP(1)
           END-IF
           MOVE CAH-BUF-TRIM-MODE TO WS-D-TRIM(1)
           IF WS-D-CAP(1) > 0
               MOVE LS-B64-BUF(1:WS-D-CAP(1)) TO WS-SLOT-BUF(1)
           END-IF
           CALL "cah_ffi_oauth2_flat" USING
               BY VALUE WS-OP
               BY REFERENCE CAH-REQ-HDL
               BY VALUE WS-PORT
               BY VALUE WS-STRIDE
               BY REFERENCE WS-DESCS
               BY REFERENCE WS-FLAT-BUFS
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHAUBT.

      *> @module CAHAUBU
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHAUBU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-WORK Staging buffers for CAHAUBU.
       01  WS-WORK.
      *> @field WS-OP Operation selector (3=set_auth_basic_userpwd).
           05  WS-OP                     PIC S9(9) COMP-5 VALUE 3.
      *> @field WS-PORT Unused port (0).
           05  WS-PORT                   PIC 9(4) COMP-5 VALUE 0.
      *> @field WS-STRIDE Slot stride in bytes (512).
           05  WS-STRIDE                 PIC 9(9) COMP-5 VALUE 512.
      *> @field WS-RC C return status.
           05  WS-RC                     PIC S9(9) COMP-5 VALUE 0.
      *> @field WS-I Loop counter (1..8).
           05  WS-I                      PIC 9(4) COMP-5 VALUE 1.
      *> @record WS-DESCS Contiguous 8-slot CAH-BUF-DESC array.
       01  WS-DESCS.
      *> @field WS-DESC-ITEM Descriptor entry.
           05  WS-DESC-ITEM OCCURS 8 TIMES.
      *> @field WS-D-TAG Magic tag.
               10  WS-D-TAG              PIC X(8).
      *> @field WS-D-LEN Active length.
               10  WS-D-LEN              PIC 9(9) COMP-5.
      *> @field WS-D-CAP Slot capacity.
               10  WS-D-CAP              PIC 9(9) COMP-5.
      *> @field WS-D-TRIM Trim mode.
               10  WS-D-TRIM             PIC 9(4) COMP-5.
      *> @field WS-D-PAD Alignment pad.
               10  WS-D-PAD              PIC 9(4) COMP-5.
      *> @record WS-FLAT-BUFS Contiguous 8 x 512-byte string slots.
       01  WS-FLAT-BUFS.
      *> @field WS-SLOT-BUF 512-byte character slot.
           05  WS-SLOT-BUF OCCURS 8 TIMES PIC X(512).
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-USR-DESC Username descriptor.
       01  LS-USR-DESC.
      *> @field LS-U-TAG Magic tag.
           05  LS-U-TAG                  PIC X(8).
      *> @field LS-U-LEN Active length.
           05  LS-U-LEN                  PIC 9(9) COMP-5.
      *> @field LS-U-CAP Capacity.
           05  LS-U-CAP                  PIC 9(9) COMP-5.
      *> @field LS-U-TRIM Trim mode.
           05  LS-U-TRIM                 PIC 9(4) COMP-5.
      *> @field LS-U-PAD Pad.
           05  LS-U-PAD                  PIC 9(4) COMP-5.
      *> @record LS-USR-BUF Username character buffer.
       01  LS-USR-BUF                    PIC X(512).
      *> @record LS-PWD-DESC Password descriptor.
       01  LS-PWD-DESC.
      *> @field LS-P-TAG Magic tag.
           05  LS-P-TAG                  PIC X(8).
      *> @field LS-P-LEN Active length.
           05  LS-P-LEN                  PIC 9(9) COMP-5.
      *> @field LS-P-CAP Capacity.
           05  LS-P-CAP                  PIC 9(9) COMP-5.
      *> @field LS-P-TRIM Trim mode.
           05  LS-P-TRIM                 PIC 9(4) COMP-5.
      *> @field LS-P-PAD Pad.
           05  LS-P-PAD                  PIC 9(4) COMP-5.
      *> @record LS-PWD-BUF Password character buffer.
       01  LS-PWD-BUF                    PIC X(512).
       COPY "cah-err.cpy".
      *> @subprogram CAHAUBU Encode username:password RFC 7617 Basic.
      *> @param CAH-REQ-HDL Target HTTP request handle.
      *> @param LS-USR-DESC Username CAH-BUF-DESC descriptor.
      *> @param LS-USR-BUF Username string buffer.
      *> @param LS-PWD-DESC Password CAH-BUF-DESC descriptor.
      *> @param LS-PWD-BUF Password string buffer.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Base64-encodes credentials onto Authorization header.
      *> @errors Sets CAH-ERR-INVAL, CAH-ERR-BAD-TAG, or CAH-ERR-NOMEM.
       PROCEDURE DIVISION USING CAH-REQ-HDL LS-USR-DESC LS-USR-BUF
           LS-PWD-DESC LS-PWD-BUF CAH-ERROR.
      *> @paragraph MAIN-ENTRY Stage user/pwd and call oauth2_flat(3).
       MAIN-ENTRY.
           PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 8
               MOVE "CAHBUF01" TO WS-D-TAG(WS-I)
               MOVE 0 TO WS-D-LEN(WS-I)
               MOVE 0 TO WS-D-CAP(WS-I)
               MOVE 1 TO WS-D-TRIM(WS-I)
               MOVE 0 TO WS-D-PAD(WS-I)
               MOVE SPACES TO WS-SLOT-BUF(WS-I)
           END-PERFORM
           MOVE LS-U-TAG TO WS-D-TAG(1)
           MOVE LS-U-LEN TO WS-D-LEN(1)
           IF LS-U-CAP > 512
               MOVE 512 TO WS-D-CAP(1)
           ELSE
               MOVE LS-U-CAP TO WS-D-CAP(1)
           END-IF
           MOVE LS-U-TRIM TO WS-D-TRIM(1)
           IF WS-D-CAP(1) > 0
               MOVE LS-USR-BUF(1:WS-D-CAP(1)) TO WS-SLOT-BUF(1)
           END-IF
           MOVE LS-P-TAG TO WS-D-TAG(2)
           MOVE LS-P-LEN TO WS-D-LEN(2)
           IF LS-P-CAP > 512
               MOVE 512 TO WS-D-CAP(2)
           ELSE
               MOVE LS-P-CAP TO WS-D-CAP(2)
           END-IF
           MOVE LS-P-TRIM TO WS-D-TRIM(2)
           IF WS-D-CAP(2) > 0
               MOVE LS-PWD-BUF(1:WS-D-CAP(2)) TO WS-SLOT-BUF(2)
           END-IF
           CALL "cah_ffi_oauth2_flat" USING
               BY VALUE WS-OP
               BY REFERENCE CAH-REQ-HDL
               BY VALUE WS-PORT
               BY VALUE WS-STRIDE
               BY REFERENCE WS-DESCS
               BY REFERENCE WS-FLAT-BUFS
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHAUBU.
