      *> @file CAHRES.cbl
      *> @brief Incoming HTTP response inspection, header enumeration,
      *>        body slice extraction, and file persistence subprograms.
      *> @module CAHRES
      *> @details Provides CAHREST, CAHRELN, CAHREBD, CAHREHD, CAHREHC,
      *>          CAHREHA, CAHRESV, and CAHREFR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHREST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Operation selector (1=status_code).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 1.
      *> @record WS-ST Unsigned 32-bit status slot.
       01  WS-ST                 PIC 9(9) COMP-5 VALUE 0.
      *> @record WS-RC C return status.
       01  WS-RC                 PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-STATUS Output HTTP status code (e.g. 200, 404).
       01  LS-STATUS                     PIC S9(9) COMP-5.
       COPY "cah-err.cpy".
      *> @subprogram CAHREST Query HTTP status code of CAH-RES-HDL.
      *> @param CAH-RES-HDL Target HTTP response handle.
      *> @param LS-STATUS Receives HTTP status code.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Stores HTTP status code in LS-STATUS.
      *> @errors Sets CAH-ERR-BAD-TAG or CAH-ERR-STALE-GEN on misuse.
       PROCEDURE DIVISION USING CAH-RES-HDL LS-STATUS CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_response_op(1).
       MAIN-ENTRY.
           CALL "cah_ffi_response_op" USING
               BY VALUE WS-OP
               BY REFERENCE CAH-RES-HDL
               BY REFERENCE WS-ST
               BY VALUE 0
               BY VALUE 0
               BY VALUE 0
               BY VALUE 0
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           IF WS-RC = 0
               MOVE WS-ST TO LS-STATUS
           END-IF
           GOBACK.
       END PROGRAM CAHREST.

      *> @module CAHRELN
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHRELN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Operation selector (2=body_len).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 2.
      *> @record WS-RC C return status.
       01  WS-RC                 PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-BODY-LEN Receives exact response body byte length.
       01  LS-BODY-LEN                   PIC 9(9) COMP-5.
       COPY "cah-err.cpy".
      *> @subprogram CAHRELN Query exact response body byte length.
      *> @param CAH-RES-HDL Target HTTP response handle.
      *> @param LS-BODY-LEN Receives exact payload byte count.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Stores exact body_len in LS-BODY-LEN.
      *> @errors Sets CAH-ERR-BAD-TAG or CAH-ERR-STALE-GEN on misuse.
       PROCEDURE DIVISION USING CAH-RES-HDL LS-BODY-LEN CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_response_op(2).
       MAIN-ENTRY.
           CALL "cah_ffi_response_op" USING
               BY VALUE WS-OP
               BY REFERENCE CAH-RES-HDL
               BY REFERENCE LS-BODY-LEN
               BY VALUE 0
               BY VALUE 0
               BY VALUE 0
               BY VALUE 0
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHRELN.

      *> @module CAHREBD
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHREBD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Operation selector (3=read_body_slice).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 3.
      *> @record WS-RC C return status.
       01  WS-RC                 PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-OFFSET 0-based byte offset into response body.
       01  LS-OFFSET                     PIC 9(9) COMP-5.
      *> @record LS-OUT-BUF Destination caller buffer for body bytes.
       01  LS-OUT-BUF                    PIC X(65536).
       COPY "cah-err.cpy".
      *> @subprogram CAHREBD Copy response body slice into COBOL buffer.
      *> @param CAH-RES-HDL Target HTTP response handle.
      *> @param LS-OFFSET 0-based byte offset (0 for full body).
      *> @param CAH-BUF-DESC Output buffer descriptor (updates LEN).
      *> @param LS-OUT-BUF Caller destination byte buffer.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Copies body bytes and sets CAH-BUF-LEN.
      *> @errors Sets CAH-ERR-BUF-TRUNCATED + DETAIL-LEN on overflow.
       PROCEDURE DIVISION USING CAH-RES-HDL LS-OFFSET CAH-BUF-DESC
           LS-OUT-BUF CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_response_op(3).
       MAIN-ENTRY.
           CALL "cah_ffi_response_op" USING
               BY VALUE WS-OP
               BY REFERENCE CAH-RES-HDL
               BY REFERENCE LS-OFFSET
               BY REFERENCE CAH-BUF-DESC
               BY REFERENCE LS-OUT-BUF
               BY VALUE 0
               BY VALUE 0
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHREBD.

      *> @module CAHREHD
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHREHD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Operation selector (4=get_hdr).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 4.
      *> @record WS-DUMMY Unused u32 slot.
       01  WS-DUMMY              PIC 9(9) COMP-5 VALUE 0.
      *> @record WS-RC C return status.
       01  WS-RC                 PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-KEY-DESC Header name descriptor.
       01  LS-KEY-DESC                   PIC X(20).
      *> @record LS-KEY-BUF Header name buffer.
       01  LS-KEY-BUF                    PIC X(4096).
      *> @record LS-VAL-DESC Output header value descriptor.
       01  LS-VAL-DESC                   PIC X(20).
      *> @record LS-VAL-BUF Output header value buffer.
       01  LS-VAL-BUF                    PIC X(8192).
       COPY "cah-err.cpy".
      *> @subprogram CAHREHD Look up response header by name.
      *> @param CAH-RES-HDL Target HTTP response handle.
      *> @param LS-KEY-DESC Header key CAH-BUF-DESC.
      *> @param LS-KEY-BUF Header key text buffer.
      *> @param LS-VAL-DESC Output value CAH-BUF-DESC.
      *> @param LS-VAL-BUF Output value text buffer.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Copies response header value into LS-VAL-BUF.
      *> @errors Sets CAH-ERR-INVAL if missing or CAH-ERR-BUF-TRUNCATED.
       PROCEDURE DIVISION USING CAH-RES-HDL LS-KEY-DESC LS-KEY-BUF
           LS-VAL-DESC LS-VAL-BUF CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_response_op(4).
       MAIN-ENTRY.
           CALL "cah_ffi_response_op" USING
               BY VALUE WS-OP
               BY REFERENCE CAH-RES-HDL
               BY REFERENCE WS-DUMMY
               BY REFERENCE LS-KEY-DESC
               BY REFERENCE LS-KEY-BUF
               BY REFERENCE LS-VAL-DESC
               BY REFERENCE LS-VAL-BUF
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHREHD.

      *> @module CAHREHC
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHREHC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Operation selector (5=hdr_count).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 5.
      *> @record WS-RC C return status.
       01  WS-RC                 PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-COUNT Receives response header count.
       01  LS-COUNT                      PIC 9(9) COMP-5.
       COPY "cah-err.cpy".
      *> @subprogram CAHREHC Query number of response headers.
      *> @param CAH-RES-HDL Target HTTP response handle.
      *> @param LS-COUNT Receives response header count.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Stores header count in LS-COUNT.
      *> @errors Sets CAH-ERR-BAD-TAG or CAH-ERR-STALE-GEN on misuse.
       PROCEDURE DIVISION USING CAH-RES-HDL LS-COUNT CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_response_op(5).
       MAIN-ENTRY.
           CALL "cah_ffi_response_op" USING
               BY VALUE WS-OP
               BY REFERENCE CAH-RES-HDL
               BY REFERENCE LS-COUNT
               BY VALUE 0
               BY VALUE 0
               BY VALUE 0
               BY VALUE 0
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHREHC.

      *> @module CAHREHA
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHREHA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Operation selector (6=hdr_at).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 6.
      *> @record WS-RC C return status.
       01  WS-RC                 PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-INDEX 0-based response header index.
       01  LS-INDEX                      PIC 9(9) COMP-5.
      *> @record LS-KEY-DESC Output key descriptor.
       01  LS-KEY-DESC                   PIC X(20).
      *> @record LS-KEY-BUF Output key buffer.
       01  LS-KEY-BUF                    PIC X(4096).
      *> @record LS-VAL-DESC Output value descriptor.
       01  LS-VAL-DESC                   PIC X(20).
      *> @record LS-VAL-BUF Output value buffer.
       01  LS-VAL-BUF                    PIC X(8192).
       COPY "cah-err.cpy".
      *> @subprogram CAHREHA Retrieve 0-based indexed response header.
      *> @param CAH-RES-HDL Target HTTP response handle.
      *> @param LS-INDEX 0-based header index.
      *> @param LS-KEY-DESC Output key CAH-BUF-DESC.
      *> @param LS-KEY-BUF Output key buffer.
      *> @param LS-VAL-DESC Output value CAH-BUF-DESC.
      *> @param LS-VAL-BUF Output value buffer.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Copies indexed response header key and value.
      *> @errors Sets CAH-ERR-INVAL if index is out of range.
       PROCEDURE DIVISION USING CAH-RES-HDL LS-INDEX LS-KEY-DESC
           LS-KEY-BUF LS-VAL-DESC LS-VAL-BUF CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_response_op(6).
       MAIN-ENTRY.
           CALL "cah_ffi_response_op" USING
               BY VALUE WS-OP
               BY REFERENCE CAH-RES-HDL
               BY REFERENCE LS-INDEX
               BY REFERENCE LS-KEY-DESC
               BY REFERENCE LS-KEY-BUF
               BY REFERENCE LS-VAL-DESC
               BY REFERENCE LS-VAL-BUF
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHREHA.

      *> @module CAHRESV
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHRESV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Operation selector (7=save_file).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 7.
      *> @record WS-DUMMY Unused u32 slot.
       01  WS-DUMMY              PIC 9(9) COMP-5 VALUE 0.
      *> @record WS-RC C return status.
       01  WS-RC                 PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-PATH-BUF Destination filesystem path buffer.
       01  LS-PATH-BUF                   PIC X(4096).
       COPY "cah-err.cpy".
      *> @subprogram CAHRESV Save response body directly to disk file.
      *> @param CAH-RES-HDL Target HTTP response handle.
      *> @param CAH-BUF-DESC Path CAH-BUF-DESC descriptor.
      *> @param LS-PATH-BUF Destination file path buffer.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Writes exact response body bytes to LS-PATH-BUF.
      *> @errors Sets CAH-ERR-IO or CAH-ERR-ACCES on file error.
       PROCEDURE DIVISION USING CAH-RES-HDL CAH-BUF-DESC LS-PATH-BUF
           CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_response_op(7).
       MAIN-ENTRY.
           CALL "cah_ffi_response_op" USING
               BY VALUE WS-OP
               BY REFERENCE CAH-RES-HDL
               BY REFERENCE WS-DUMMY
               BY REFERENCE CAH-BUF-DESC
               BY REFERENCE LS-PATH-BUF
               BY VALUE 0
               BY VALUE 0
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHRESV.

      *> @module CAHREFR
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHREFR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Operation selector (8=destroy).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 8.
      *> @record WS-DUMMY Unused u32 slot.
       01  WS-DUMMY              PIC 9(9) COMP-5 VALUE 0.
      *> @record WS-RC C return status.
       01  WS-RC                 PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
       COPY "cah-err.cpy".
      *> @subprogram CAHREFR Destroy and unregister CAH-RES-HDL.
      *> @param CAH-RES-HDL HTTP response handle to release.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Releases response body/headers and bumps generation.
      *> @errors Sets CAH-ERR-STALE-GEN on double-free.
       PROCEDURE DIVISION USING CAH-RES-HDL CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_response_op(8).
       MAIN-ENTRY.
           CALL "cah_ffi_response_op" USING
               BY VALUE WS-OP
               BY REFERENCE CAH-RES-HDL
               BY REFERENCE WS-DUMMY
               BY VALUE 0
               BY VALUE 0
               BY VALUE 0
               BY VALUE 0
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHREFR.
