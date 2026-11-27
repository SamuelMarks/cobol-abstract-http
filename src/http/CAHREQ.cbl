      *> @file CAHREQ.cbl
      *> @brief Outgoing HTTP request construction, streaming hook,
      *>        and cooperative cancellation SDK subprograms.
      *> @module CAHREQ
      *> @details Provides CAHREQC, CAHREQM, CAHREQU, CAHREQH, CAHREQB,
      *>          CAHREQS, CAHREQX, and CAHREQD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHREQC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Operation selector (1=create).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 1.
      *> @record WS-ZERO Zero integer argument.
       01  WS-ZERO               PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-RC C return status.
       01  WS-RC                 PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
       COPY "cah-err.cpy".
      *> @subprogram CAHREQC Create and register a CAH-REQ-HDL.
      *> @param CAH-REQ-HDL Output HTTP request handle envelope.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Populates CAH-REQ-HDL initialized to HTTP_GET.
      *> @errors Sets CAH-ERR-NOMEM on allocation failure.
       PROCEDURE DIVISION USING CAH-REQ-HDL CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_request_op(1).
       MAIN-ENTRY.
           CALL "cah_ffi_request_op" USING
               BY VALUE WS-OP
               BY REFERENCE CAH-REQ-HDL
               BY VALUE WS-ZERO
               BY VALUE 0
               BY VALUE 0
               BY VALUE 0
               BY VALUE 0
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHREQC.

      *> @module CAHREQM
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHREQM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Operation selector (2=set_method).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 2.
      *> @record WS-RC C return status.
       01  WS-RC                 PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-METHOD HttpMethod enum code (0=GET..9=CONNECT).
       01  LS-METHOD                     PIC S9(9) COMP-5.
       COPY "cah-err.cpy".
      *> @subprogram CAHREQM Set HTTP method verb on CAH-REQ-HDL.
      *> @param CAH-REQ-HDL Target HTTP request handle.
      *> @param LS-METHOD Method selector (0=GET,1=POST,2=PUT,3=DEL..).
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Updates request HTTP verb.
      *> @errors Sets CAH-ERR-INVAL if method enum is out of range.
       PROCEDURE DIVISION USING CAH-REQ-HDL LS-METHOD CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_request_op(2).
       MAIN-ENTRY.
           CALL "cah_ffi_request_op" USING
               BY VALUE WS-OP
               BY REFERENCE CAH-REQ-HDL
               BY VALUE LS-METHOD
               BY VALUE 0
               BY VALUE 0
               BY VALUE 0
               BY VALUE 0
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHREQM.

      *> @module CAHREQU
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHREQU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Operation selector (3=set_url).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 3.
      *> @record WS-ZERO Zero integer argument.
       01  WS-ZERO               PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-RC C return status.
       01  WS-RC                 PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-URL-BUF Destination URL character buffer.
       01  LS-URL-BUF                    PIC X(8192).
       COPY "cah-err.cpy".
      *> @subprogram CAHREQU Set full or relative URL on CAH-REQ-HDL.
      *> @param CAH-REQ-HDL Target HTTP request handle.
      *> @param CAH-BUF-DESC URL buffer descriptor.
      *> @param LS-URL-BUF URL character buffer.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Stores heap copy of URL on CAH-REQ-HDL.
      *> @errors Sets CAH-ERR-BAD-TAG, CAH-ERR-UTF8-INVAL, or NOMEM.
       PROCEDURE DIVISION USING CAH-REQ-HDL CAH-BUF-DESC LS-URL-BUF
           CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_request_op(3).
       MAIN-ENTRY.
           CALL "cah_ffi_request_op" USING
               BY VALUE WS-OP
               BY REFERENCE CAH-REQ-HDL
               BY VALUE WS-ZERO
               BY REFERENCE CAH-BUF-DESC
               BY REFERENCE LS-URL-BUF
               BY VALUE 0
               BY VALUE 0
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHREQU.

      *> @module CAHREQH
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHREQH.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Operation selector (4=add_hdr).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 4.
      *> @record WS-ZERO Zero integer argument.
       01  WS-ZERO               PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-RC C return status.
       01  WS-RC                 PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-KEY-DESC Header key descriptor.
       01  LS-KEY-DESC                   PIC X(20).
      *> @record LS-KEY-BUF Header key character buffer.
       01  LS-KEY-BUF                    PIC X(4096).
      *> @record LS-VAL-DESC Header value descriptor.
       01  LS-VAL-DESC                   PIC X(20).
      *> @record LS-VAL-BUF Header value character buffer.
       01  LS-VAL-BUF                    PIC X(8192).
       COPY "cah-err.cpy".
      *> @subprogram CAHREQH Add an HTTP header onto CAH-REQ-HDL.
      *> @param CAH-REQ-HDL Target HTTP request handle.
      *> @param LS-KEY-DESC Header key CAH-BUF-DESC.
      *> @param LS-KEY-BUF Header key text buffer.
      *> @param LS-VAL-DESC Header value CAH-BUF-DESC.
      *> @param LS-VAL-BUF Header value text buffer.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Appends header to request headers collection.
      *> @errors Sets CAH-ERR-BAD-TAG or CAH-ERR-NOMEM on failure.
       PROCEDURE DIVISION USING CAH-REQ-HDL LS-KEY-DESC LS-KEY-BUF
           LS-VAL-DESC LS-VAL-BUF CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_request_op(4).
       MAIN-ENTRY.
           CALL "cah_ffi_request_op" USING
               BY VALUE WS-OP
               BY REFERENCE CAH-REQ-HDL
               BY VALUE WS-ZERO
               BY REFERENCE LS-KEY-DESC
               BY REFERENCE LS-KEY-BUF
               BY REFERENCE LS-VAL-DESC
               BY REFERENCE LS-VAL-BUF
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHREQH.

      *> @module CAHREQB
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHREQB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Operation selector (5=set_body).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 5.
      *> @record WS-ZERO Zero integer argument.
       01  WS-ZERO               PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-RC C return status.
       01  WS-RC                 PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-BODY-BUF Arbitrary binary or text request body.
       01  LS-BODY-BUF                   PIC X(65536).
       COPY "cah-err.cpy".
      *> @subprogram CAHREQB Set binary or text body on CAH-REQ-HDL.
      *> @param CAH-REQ-HDL Target HTTP request handle.
      *> @param CAH-BUF-DESC Body CAH-BUF-DESC (supports exact binary).
      *> @param LS-BODY-BUF Request body byte buffer.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Copies exact payload (including NULs) onto request.
      *> @errors Sets CAH-ERR-INVALID-LEN, CAH-ERR-UTF8-INVAL, or NOMEM.
       PROCEDURE DIVISION USING CAH-REQ-HDL CAH-BUF-DESC LS-BODY-BUF
           CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_request_op(5).
       MAIN-ENTRY.
           CALL "cah_ffi_request_op" USING
               BY VALUE WS-OP
               BY REFERENCE CAH-REQ-HDL
               BY VALUE WS-ZERO
               BY REFERENCE CAH-BUF-DESC
               BY REFERENCE LS-BODY-BUF
               BY VALUE 0
               BY VALUE 0
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHREQB.

      *> @module CAHREQS
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHREQS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-RC C return status.
       01  WS-RC                         PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-HOOK-SEL Hook (1=on_chunk,2=read_chunk,3=progress).
       01  LS-HOOK-SEL                   PIC S9(9) COMP-5.
      *> @record LS-MODE Delivery mode (0=pull,1=progptr,2=subprog).
       01  LS-MODE                       PIC S9(9) COMP-5.
      *> @record LS-PROGPTR-RAW 8-byte native PROGRAM-POINTER value.
       01  LS-PROGPTR-RAW                USAGE PROGRAM-POINTER.
      *> @record LS-SUBPROG-NAME 32-char COBOL subprogram name (mode 2).
       01  LS-SUBPROG-NAME               PIC X(32).
      *> @record LS-UPLOAD-BUF Staged upload buffer (hook 2, mode 0).
       01  LS-UPLOAD-BUF                 PIC X(65536).
       COPY "cah-err.cpy".
      *> @subprogram CAHREQS Attach streaming callback or pull hook.
      *> @param CAH-REQ-HDL Target HTTP request handle.
      *> @param LS-HOOK-SEL Hook (1=on_chunk,2=read_chunk,3=progress).
      *> @param LS-MODE Mode (0=pull/staged,1=progptr,2=cob_resolve).
      *> @param LS-PROGPTR-RAW 64-bit address for mode 1 (0 otherwise).
      *> @param LS-SUBPROG-NAME Subprogram name for mode 2.
      *> @param CAH-BUF-DESC Upload payload descriptor for hook 2.
      *> @param LS-UPLOAD-BUF Upload payload buffer for hook 2.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Binds C trampoline onto request hook slot.
      *> @errors Sets CAH-ERR-INVAL or CAH-ERR-BAD-TAG on invalid args.
       PROCEDURE DIVISION USING CAH-REQ-HDL LS-HOOK-SEL LS-MODE
           LS-PROGPTR-RAW LS-SUBPROG-NAME CAH-BUF-DESC LS-UPLOAD-BUF
           CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_req_attach_stream.
       MAIN-ENTRY.
           CALL "cah_ffi_req_attach_stream" USING
               BY REFERENCE CAH-REQ-HDL
               BY VALUE LS-HOOK-SEL
               BY VALUE LS-MODE
               BY VALUE LS-PROGPTR-RAW
               BY REFERENCE LS-SUBPROG-NAME
               BY REFERENCE CAH-BUF-DESC
               BY REFERENCE LS-UPLOAD-BUF
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHREQS.

      *> @module CAHREQX
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHREQX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Operation selector (6=set_cancel_flag).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 6.
      *> @record WS-RC C return status.
       01  WS-RC                 PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-CANCEL-FLAG Non-zero to trigger cooperative abort.
       01  LS-CANCEL-FLAG                PIC S9(9) COMP-5.
       COPY "cah-err.cpy".
      *> @subprogram CAHREQX Set cooperative cancellation token flag.
      *> @param CAH-REQ-HDL Target HTTP request handle.
      *> @param LS-CANCEL-FLAG Non-zero aborts in-flight transfer.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Updates persistent cancel_token attached to request.
      *> @errors Sets CAH-ERR-BAD-TAG or CAH-ERR-STALE-GEN on misuse.
       PROCEDURE DIVISION USING CAH-REQ-HDL LS-CANCEL-FLAG CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_request_op(6).
       MAIN-ENTRY.
           CALL "cah_ffi_request_op" USING
               BY VALUE WS-OP
               BY REFERENCE CAH-REQ-HDL
               BY VALUE LS-CANCEL-FLAG
               BY VALUE 0
               BY VALUE 0
               BY VALUE 0
               BY VALUE 0
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHREQX.

      *> @module CAHREQD
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHREQD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Operation selector (7=destroy).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 7.
      *> @record WS-ZERO Zero integer argument.
       01  WS-ZERO               PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-RC C return status.
       01  WS-RC                 PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
       COPY "cah-err.cpy".
      *> @subprogram CAHREQD Destroy and unregister CAH-REQ-HDL.
      *> @param CAH-REQ-HDL HTTP request handle to release.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Frees URL, headers, parts, body, and slot.
      *> @errors Sets CAH-ERR-STALE-GEN on double-free.
       PROCEDURE DIVISION USING CAH-REQ-HDL CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_request_op(7).
       MAIN-ENTRY.
           CALL "cah_ffi_request_op" USING
               BY VALUE WS-OP
               BY REFERENCE CAH-REQ-HDL
               BY VALUE WS-ZERO
               BY VALUE 0
               BY VALUE 0
               BY VALUE 0
               BY VALUE 0
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHREQD.
