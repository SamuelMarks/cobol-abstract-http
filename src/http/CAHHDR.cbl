      *> @file CAHHDR.cbl
      *> @brief Standalone HTTP headers collection SDK subprograms.
      *> @module CAHHDR
      *> @details Provides CAHHDCR, CAHHDAD, CAHHDGT, CAHHDCN, CAHHDAT,
      *>          CAHHDRM, and CAHHDFR wrapping HttpHeaders safely.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHHDCR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Operation selector (1=create).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 1.
      *> @record WS-CNT Dummy count variable.
       01  WS-CNT                PIC 9(9) COMP-5 VALUE 0.
      *> @record WS-RC C return status.
       01  WS-RC                 PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
       COPY "cah-err.cpy".
      *> @subprogram CAHHDCR Create a standalone CAH-HDRS-HDL container.
      *> @param CAH-HDRS-HDL Output headers collection handle.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Populates CAH-HDRS-HDL on success.
      *> @errors Sets CAH-ERR-NOMEM on allocation failure.
       PROCEDURE DIVISION USING CAH-HDRS-HDL CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_headers_op(1).
       MAIN-ENTRY.
           CALL "cah_ffi_headers_op" USING
               BY VALUE WS-OP
               BY REFERENCE CAH-HDRS-HDL
               BY REFERENCE WS-CNT
               BY VALUE 0
               BY VALUE 0
               BY VALUE 0
               BY VALUE 0
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHHDCR.

      *> @module CAHHDAD
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHHDAD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Operation selector (2=add).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 2.
      *> @record WS-CNT Dummy count variable.
       01  WS-CNT                PIC 9(9) COMP-5 VALUE 0.
      *> @record WS-RC C return status.
       01  WS-RC                 PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-KEY-DESC Descriptor for header key buffer.
       01  LS-KEY-DESC                   PIC X(20).
      *> @record LS-KEY-BUF Header key character buffer.
       01  LS-KEY-BUF                    PIC X(4096).
      *> @record LS-VAL-DESC Descriptor for header value buffer.
       01  LS-VAL-DESC                   PIC X(20).
      *> @record LS-VAL-BUF Header value character buffer.
       01  LS-VAL-BUF                    PIC X(8192).
       COPY "cah-err.cpy".
      *> @subprogram CAHHDAD Append a key/value header to CAH-HDRS-HDL.
      *> @param CAH-HDRS-HDL Target headers handle.
      *> @param LS-KEY-DESC Key CAH-BUF-DESC descriptor.
      *> @param LS-KEY-BUF Header key text buffer.
      *> @param LS-VAL-DESC Value CAH-BUF-DESC descriptor.
      *> @param LS-VAL-BUF Header value text buffer.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Appends header entry to collection.
      *> @errors Sets CAH-ERR-BAD-TAG, CAH-ERR-INVAL, or CAH-ERR-NOMEM.
       PROCEDURE DIVISION USING CAH-HDRS-HDL LS-KEY-DESC LS-KEY-BUF
           LS-VAL-DESC LS-VAL-BUF CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_headers_op(2).
       MAIN-ENTRY.
           CALL "cah_ffi_headers_op" USING
               BY VALUE WS-OP
               BY REFERENCE CAH-HDRS-HDL
               BY REFERENCE WS-CNT
               BY REFERENCE LS-KEY-DESC
               BY REFERENCE LS-KEY-BUF
               BY REFERENCE LS-VAL-DESC
               BY REFERENCE LS-VAL-BUF
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHHDAD.

      *> @module CAHHDGT
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHHDGT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Operation selector (3=get).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 3.
      *> @record WS-CNT Dummy count variable.
       01  WS-CNT                PIC 9(9) COMP-5 VALUE 0.
      *> @record WS-RC C return status.
       01  WS-RC                 PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-KEY-DESC Descriptor for header key lookup.
       01  LS-KEY-DESC                   PIC X(20).
      *> @record LS-KEY-BUF Header key character buffer.
       01  LS-KEY-BUF                    PIC X(4096).
      *> @record LS-VAL-DESC Output descriptor receiving value length.
       01  LS-VAL-DESC                   PIC X(20).
      *> @record LS-VAL-BUF Output buffer receiving header value.
       01  LS-VAL-BUF                    PIC X(8192).
       COPY "cah-err.cpy".
      *> @subprogram CAHHDGT Look up header value case-insensitively.
      *> @param CAH-HDRS-HDL Target headers handle.
      *> @param LS-KEY-DESC Key CAH-BUF-DESC descriptor.
      *> @param LS-KEY-BUF Header key text buffer.
      *> @param LS-VAL-DESC Output value CAH-BUF-DESC descriptor.
      *> @param LS-VAL-BUF Output header value buffer.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Copies matching header value into LS-VAL-BUF.
      *> @errors Sets CAH-ERR-INVAL if missing or CAH-ERR-BUF-TRUNCATED.
       PROCEDURE DIVISION USING CAH-HDRS-HDL LS-KEY-DESC LS-KEY-BUF
           LS-VAL-DESC LS-VAL-BUF CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_headers_op(3).
       MAIN-ENTRY.
           CALL "cah_ffi_headers_op" USING
               BY VALUE WS-OP
               BY REFERENCE CAH-HDRS-HDL
               BY REFERENCE WS-CNT
               BY REFERENCE LS-KEY-DESC
               BY REFERENCE LS-KEY-BUF
               BY REFERENCE LS-VAL-DESC
               BY REFERENCE LS-VAL-BUF
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHHDGT.

      *> @module CAHHDCN
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHHDCN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Operation selector (4=count).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 4.
      *> @record WS-RC C return status.
       01  WS-RC                 PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-OUT-COUNT Output count of headers in collection.
       01  LS-OUT-COUNT                  PIC 9(9) COMP-5.
       COPY "cah-err.cpy".
      *> @subprogram CAHHDCN Query number of headers in CAH-HDRS-HDL.
      *> @param CAH-HDRS-HDL Target headers handle.
      *> @param LS-OUT-COUNT Receives active header count.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Stores header count in LS-OUT-COUNT.
      *> @errors Sets CAH-ERR-BAD-TAG or CAH-ERR-STALE-GEN on misuse.
       PROCEDURE DIVISION USING CAH-HDRS-HDL LS-OUT-COUNT CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_headers_op(4).
       MAIN-ENTRY.
           CALL "cah_ffi_headers_op" USING
               BY VALUE WS-OP
               BY REFERENCE CAH-HDRS-HDL
               BY REFERENCE LS-OUT-COUNT
               BY VALUE 0
               BY VALUE 0
               BY VALUE 0
               BY VALUE 0
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHHDCN.

      *> @module CAHHDAT
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHHDAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Operation selector (5=at).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 5.
      *> @record WS-RC C return status.
       01  WS-RC                 PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-INDEX 0-based header entry index.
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
      *> @subprogram CAHHDAT Retrieve 0-based indexed header key/value.
      *> @param CAH-HDRS-HDL Target headers handle.
      *> @param LS-INDEX 0-based index (0 .. count - 1).
      *> @param LS-KEY-DESC Output key CAH-BUF-DESC.
      *> @param LS-KEY-BUF Output key buffer.
      *> @param LS-VAL-DESC Output value CAH-BUF-DESC.
      *> @param LS-VAL-BUF Output value buffer.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Copies indexed key and value to caller buffers.
      *> @errors Sets CAH-ERR-INVAL if index is out of bounds.
       PROCEDURE DIVISION USING CAH-HDRS-HDL LS-INDEX LS-KEY-DESC
           LS-KEY-BUF LS-VAL-DESC LS-VAL-BUF CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_headers_op(5).
       MAIN-ENTRY.
           CALL "cah_ffi_headers_op" USING
               BY VALUE WS-OP
               BY REFERENCE CAH-HDRS-HDL
               BY REFERENCE LS-INDEX
               BY REFERENCE LS-KEY-DESC
               BY REFERENCE LS-KEY-BUF
               BY REFERENCE LS-VAL-DESC
               BY REFERENCE LS-VAL-BUF
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHHDAT.

      *> @module CAHHDRM
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHHDRM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Operation selector (6=remove).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 6.
      *> @record WS-CNT Dummy count variable.
       01  WS-CNT                PIC 9(9) COMP-5 VALUE 0.
      *> @record WS-RC C return status.
       01  WS-RC                 PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-KEY-DESC Key descriptor to remove.
       01  LS-KEY-DESC                   PIC X(20).
      *> @record LS-KEY-BUF Header key text buffer.
       01  LS-KEY-BUF                    PIC X(4096).
       COPY "cah-err.cpy".
      *> @subprogram CAHHDRM Remove header by key case-insensitively.
      *> @param CAH-HDRS-HDL Target headers handle.
      *> @param LS-KEY-DESC Key CAH-BUF-DESC descriptor.
      *> @param LS-KEY-BUF Header key text buffer.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Removes matching header entry from CAH-HDRS-HDL.
      *> @errors Sets CAH-ERR-INVAL if header key is not present.
       PROCEDURE DIVISION USING CAH-HDRS-HDL LS-KEY-DESC LS-KEY-BUF
           CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_headers_op(6).
       MAIN-ENTRY.
           CALL "cah_ffi_headers_op" USING
               BY VALUE WS-OP
               BY REFERENCE CAH-HDRS-HDL
               BY REFERENCE WS-CNT
               BY REFERENCE LS-KEY-DESC
               BY REFERENCE LS-KEY-BUF
               BY VALUE 0
               BY VALUE 0
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHHDRM.

      *> @module CAHHDFR
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHHDFR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Operation selector (7=destroy).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 7.
      *> @record WS-CNT Dummy count variable.
       01  WS-CNT                PIC 9(9) COMP-5 VALUE 0.
      *> @record WS-RC C return status.
       01  WS-RC                 PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
       COPY "cah-err.cpy".
      *> @subprogram CAHHDFR Destroy and unregister CAH-HDRS-HDL.
      *> @param CAH-HDRS-HDL Headers handle to free.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Releases heap headers and bumps slot generation.
      *> @errors Sets CAH-ERR-STALE-GEN on double-free.
       PROCEDURE DIVISION USING CAH-HDRS-HDL CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_headers_op(7).
       MAIN-ENTRY.
           CALL "cah_ffi_headers_op" USING
               BY VALUE WS-OP
               BY REFERENCE CAH-HDRS-HDL
               BY REFERENCE WS-CNT
               BY VALUE 0
               BY VALUE 0
               BY VALUE 0
               BY VALUE 0
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHHDFR.
