      *> @file CAHPART.cbl
      *> @brief RFC 7578 Multipart/Form-Data SDK subprograms.
      *> @module CAHPART
      *> @details Provides CAHPRTC, CAHPRTA, CAHPRTH, CAHPRTF, and
      *>          CAHPRTD supporting binary and text form-data parts.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHPRTC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Operation selector (1=parts_create).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 1.
      *> @record WS-RC C return status.
       01  WS-RC                 PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
       COPY "cah-err.cpy".
      *> @subprogram CAHPRTC Create standalone CAH-PARTS-HDL container.
      *> @param CAH-PARTS-HDL Output multipart parts handle.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Populates CAH-PARTS-HDL on success.
      *> @errors Sets CAH-ERR-NOMEM on allocation failure.
       PROCEDURE DIVISION USING CAH-PARTS-HDL CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_multipart_op(1).
       MAIN-ENTRY.
           CALL "cah_ffi_multipart_op" USING
               BY VALUE WS-OP
               BY REFERENCE CAH-PARTS-HDL
               BY VALUE 0
               BY VALUE 0
               BY VALUE 0
               BY VALUE 0
               BY VALUE 0
               BY VALUE 0
               BY VALUE 0
               BY VALUE 0
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHPRTC.

      *> @module CAHPRTA
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHPRTA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Operation selector (2=req_add_part).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 2.
      *> @record WS-RC C return status.
       01  WS-RC                 PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-NAME-DESC Field name descriptor.
       01  LS-NAME-DESC                  PIC X(20).
      *> @record LS-NAME-BUF Field name buffer.
       01  LS-NAME-BUF                   PIC X(1024).
      *> @record LS-FILE-DESC Optional filename descriptor (cap 0=none).
       01  LS-FILE-DESC                  PIC X(20).
      *> @record LS-FILE-BUF Optional filename buffer.
       01  LS-FILE-BUF                   PIC X(1024).
      *> @record LS-CT-DESC Optional MIME content-type descriptor.
       01  LS-CT-DESC                    PIC X(20).
      *> @record LS-CT-BUF Optional MIME content-type buffer.
       01  LS-CT-BUF                     PIC X(1024).
      *> @record LS-BODY-DESC Part binary/text payload descriptor.
       01  LS-BODY-DESC                  PIC X(20).
      *> @record LS-BODY-BUF Part binary/text payload buffer.
       01  LS-BODY-BUF                   PIC X(65536).
       COPY "cah-err.cpy".
      *> @subprogram CAHPRTA Add an RFC 7578 part onto CAH-REQ-HDL.
      *> @param CAH-REQ-HDL Target HTTP request handle.
      *> @param LS-NAME-DESC Form field name CAH-BUF-DESC.
      *> @param LS-NAME-BUF Form field name buffer.
      *> @param LS-FILE-DESC Optional filename CAH-BUF-DESC.
      *> @param LS-FILE-BUF Optional filename buffer.
      *> @param LS-CT-DESC Optional Content-Type CAH-BUF-DESC.
      *> @param LS-CT-BUF Optional Content-Type buffer.
      *> @param LS-BODY-DESC Part payload CAH-BUF-DESC.
      *> @param LS-BODY-BUF Part payload byte buffer.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Appends multipart segment onto CAH-REQ-HDL.
      *> @errors Sets CAH-ERR-BAD-TAG, CAH-ERR-INVAL, or CAH-ERR-NOMEM.
       PROCEDURE DIVISION USING CAH-REQ-HDL LS-NAME-DESC LS-NAME-BUF
           LS-FILE-DESC LS-FILE-BUF LS-CT-DESC LS-CT-BUF
           LS-BODY-DESC LS-BODY-BUF CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_multipart_op(2).
       MAIN-ENTRY.
           CALL "cah_ffi_multipart_op" USING
               BY VALUE WS-OP
               BY REFERENCE CAH-REQ-HDL
               BY REFERENCE LS-NAME-DESC
               BY REFERENCE LS-NAME-BUF
               BY REFERENCE LS-FILE-DESC
               BY REFERENCE LS-FILE-BUF
               BY REFERENCE LS-CT-DESC
               BY REFERENCE LS-CT-BUF
               BY REFERENCE LS-BODY-DESC
               BY REFERENCE LS-BODY-BUF
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHPRTA.

      *> @module CAHPRTH
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHPRTH.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Operation selector (3=req_add_part_hdr).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 3.
      *> @record WS-RC C return status.
       01  WS-RC                 PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-KEY-DESC Custom part header name descriptor.
       01  LS-KEY-DESC                   PIC X(20).
      *> @record LS-KEY-BUF Custom part header name buffer.
       01  LS-KEY-BUF                    PIC X(1024).
      *> @record LS-VAL-DESC Custom part header value descriptor.
       01  LS-VAL-DESC                   PIC X(20).
      *> @record LS-VAL-BUF Custom part header value buffer.
       01  LS-VAL-BUF                    PIC X(4096).
       COPY "cah-err.cpy".
      *> @subprogram CAHPRTH Add custom header to most recent part.
      *> @param CAH-REQ-HDL Target HTTP request handle.
      *> @param LS-KEY-DESC Part header name CAH-BUF-DESC.
      *> @param LS-KEY-BUF Part header name buffer.
      *> @param LS-VAL-DESC Part header value CAH-BUF-DESC.
      *> @param LS-VAL-BUF Part header value buffer.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Appends custom header to last multipart segment.
      *> @errors Sets CAH-ERR-INVAL if no part exists yet.
       PROCEDURE DIVISION USING CAH-REQ-HDL LS-KEY-DESC LS-KEY-BUF
           LS-VAL-DESC LS-VAL-BUF CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_multipart_op(3).
       MAIN-ENTRY.
           CALL "cah_ffi_multipart_op" USING
               BY VALUE WS-OP
               BY REFERENCE CAH-REQ-HDL
               BY REFERENCE LS-KEY-DESC
               BY REFERENCE LS-KEY-BUF
               BY REFERENCE LS-VAL-DESC
               BY REFERENCE LS-VAL-BUF
               BY VALUE 0
               BY VALUE 0
               BY VALUE 0
               BY VALUE 0
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHPRTH.

      *> @module CAHPRTF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHPRTF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Operation selector (4=req_flatten_parts).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 4.
      *> @record WS-RC C return status.
       01  WS-RC                 PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
       COPY "cah-err.cpy".
      *> @subprogram CAHPRTF Flatten parts into multipart/form-data.
      *> @param CAH-REQ-HDL Target HTTP request handle.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Generates boundary, Content-Type, and flattened body.
      *> @errors Sets CAH-ERR-NOMEM or CAH-ERR-INVAL on failure.
       PROCEDURE DIVISION USING CAH-REQ-HDL CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_multipart_op(4).
       MAIN-ENTRY.
           CALL "cah_ffi_multipart_op" USING
               BY VALUE WS-OP
               BY REFERENCE CAH-REQ-HDL
               BY VALUE 0
               BY VALUE 0
               BY VALUE 0
               BY VALUE 0
               BY VALUE 0
               BY VALUE 0
               BY VALUE 0
               BY VALUE 0
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHPRTF.

      *> @module CAHPRTD
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHPRTD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Operation selector (5=parts_destroy).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 5.
      *> @record WS-RC C return status.
       01  WS-RC                 PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
       COPY "cah-err.cpy".
      *> @subprogram CAHPRTD Destroy and unregister CAH-PARTS-HDL.
      *> @param CAH-PARTS-HDL Parts container handle to free.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Releases parts container and bumps slot generation.
      *> @errors Sets CAH-ERR-STALE-GEN on double-free.
       PROCEDURE DIVISION USING CAH-PARTS-HDL CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_multipart_op(5).
       MAIN-ENTRY.
           CALL "cah_ffi_multipart_op" USING
               BY VALUE WS-OP
               BY REFERENCE CAH-PARTS-HDL
               BY VALUE 0
               BY VALUE 0
               BY VALUE 0
               BY VALUE 0
               BY VALUE 0
               BY VALUE 0
               BY VALUE 0
               BY VALUE 0
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHPRTD.
