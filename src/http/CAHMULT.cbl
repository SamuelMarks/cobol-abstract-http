      *> @file CAHMULT.cbl
      *> @brief Concurrent multi-request batching and HttpFuture SDK
      *>        subprograms for cobol-abstract-http.
      *> @module CAHMULT
      *> @details Provides CAHMULC, CAHMULA, CAHMULS, CAHMULF, CAHFUTA,
      *>          CAHFUTC, CAHFUTP, CAHFUTR, CAHFUTD, and CAHMULD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHMULC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Operation selector (1=multi_create).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 1.
      *> @record WS-DUMMY Unused i32 slot.
       01  WS-DUMMY              PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-RC C return status.
       01  WS-RC                 PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
       COPY "cah-err.cpy".
      *> @subprogram CAHMULC Create a CAH-MULTI-HDL request batch.
      *> @param CAH-MULTI-HDL Output multi-request handle envelope.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Populates CAH-MULTI-HDL on success.
      *> @errors Sets CAH-ERR-NOMEM on allocation failure.
       PROCEDURE DIVISION USING CAH-MULTI-HDL CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_multi_op(1).
       MAIN-ENTRY.
           CALL "cah_ffi_multi_op" USING
               BY VALUE WS-OP
               BY REFERENCE CAH-MULTI-HDL
               BY VALUE 0
               BY REFERENCE WS-DUMMY
               BY VALUE 0
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHMULC.

      *> @module CAHMULA
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHMULA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Operation selector (2=multi_add).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 2.
      *> @record WS-DUMMY Unused i32 slot.
       01  WS-DUMMY              PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-RC C return status.
       01  WS-RC                 PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
       COPY "cah-err.cpy".
      *> @subprogram CAHMULA Add CAH-REQ-HDL to CAH-MULTI-HDL batch.
      *> @param CAH-MULTI-HDL Target multi-request handle.
      *> @param CAH-REQ-HDL Request handle to append to batch.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Appends request pointer to multi-request batch.
      *> @errors Sets CAH-ERR-BAD-TAG or CAH-ERR-NOMEM on failure.
       PROCEDURE DIVISION USING CAH-MULTI-HDL CAH-REQ-HDL CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_multi_op(2).
       MAIN-ENTRY.
           CALL "cah_ffi_multi_op" USING
               BY VALUE WS-OP
               BY REFERENCE CAH-MULTI-HDL
               BY REFERENCE CAH-REQ-HDL
               BY REFERENCE WS-DUMMY
               BY VALUE 0
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHMULA.

      *> @module CAHMULS
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHMULS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Operation selector (3=multi_send).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 3.
      *> @record WS-RC C return status.
       01  WS-RC                 PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-FAIL-FAST Non-zero to abort batch on first failure.
       01  LS-FAIL-FAST                  PIC S9(9) COMP-5.
       COPY "cah-err.cpy".
      *> @subprogram CAHMULS Dispatch all requests in CAH-MULTI-HDL.
      *> @param CAH-CLIENT-HDL Executing HTTP client handle.
      *> @param CAH-MULTI-HDL Populated multi-request batch handle.
      *> @param LS-FAIL-FAST Non-zero to abort remaining on failure.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Dispatches batch and allocates per-request futures.
      *> @errors Sets CAH-ERR-INVAL, CAH-ERR-IO, or CAH-ERR-NOMEM.
       PROCEDURE DIVISION USING CAH-CLIENT-HDL CAH-MULTI-HDL
           LS-FAIL-FAST CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_multi_op(3).
       MAIN-ENTRY.
           CALL "cah_ffi_multi_op" USING
               BY VALUE WS-OP
               BY REFERENCE CAH-MULTI-HDL
               BY REFERENCE CAH-CLIENT-HDL
               BY REFERENCE LS-FAIL-FAST
               BY VALUE 0
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHMULS.

      *> @module CAHMULF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHMULF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Operation selector (4=multi_get_future).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 4.
      *> @record WS-RC C return status.
       01  WS-RC                 PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-INDEX 0-based index of future in batch.
       01  LS-INDEX                      PIC S9(9) COMP-5.
       COPY "cah-err.cpy".
      *> @subprogram CAHMULF Obtain CAH-FUT-HDL for batch index.
      *> @param CAH-MULTI-HDL Dispatched multi-request handle.
      *> @param LS-INDEX 0-based request index in batch.
      *> @param CAH-FUT-HDL Output future handle envelope.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Registers CAH-FUT-HDL referencing batch future.
      *> @errors Sets CAH-ERR-INVAL if index is out of range.
       PROCEDURE DIVISION USING CAH-MULTI-HDL LS-INDEX CAH-FUT-HDL
           CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_multi_op(4).
       MAIN-ENTRY.
           CALL "cah_ffi_multi_op" USING
               BY VALUE WS-OP
               BY REFERENCE CAH-MULTI-HDL
               BY VALUE 0
               BY REFERENCE LS-INDEX
               BY REFERENCE CAH-FUT-HDL
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHMULF.

      *> @module CAHFUTA
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHFUTA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Operation selector (5=fut_await).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 5.
      *> @record WS-DUMMY Unused i32 slot.
       01  WS-DUMMY              PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-RC C return status.
       01  WS-RC                 PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
       COPY "cah-err.cpy".
      *> @subprogram CAHFUTA Block until CAH-FUT-HDL completes.
      *> @param CAH-FUT-HDL Target HTTP future handle.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Returns CAH-OK when future completes without error.
      *> @errors Propagates future completion error into CAH-ERROR.
       PROCEDURE DIVISION USING CAH-FUT-HDL CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_multi_op(5).
       MAIN-ENTRY.
           CALL "cah_ffi_multi_op" USING
               BY VALUE WS-OP
               BY REFERENCE CAH-FUT-HDL
               BY VALUE 0
               BY REFERENCE WS-DUMMY
               BY VALUE 0
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHFUTA.

      *> @module CAHFUTC
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHFUTC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Operation selector (6=fut_cancel).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 6.
      *> @record WS-DUMMY Unused i32 slot.
       01  WS-DUMMY              PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-RC C return status.
       01  WS-RC                 PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
       COPY "cah-err.cpy".
      *> @subprogram CAHFUTC Cancel an in-flight CAH-FUT-HDL.
      *> @param CAH-FUT-HDL Target HTTP future handle.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Marks future canceled and wakes waiting threads.
      *> @errors Sets CAH-ERR-BAD-TAG or CAH-ERR-NOMEM on failure.
       PROCEDURE DIVISION USING CAH-FUT-HDL CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_multi_op(6).
       MAIN-ENTRY.
           CALL "cah_ffi_multi_op" USING
               BY VALUE WS-OP
               BY REFERENCE CAH-FUT-HDL
               BY VALUE 0
               BY REFERENCE WS-DUMMY
               BY VALUE 0
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHFUTC.

      *> @module CAHFUTP
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHFUTP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Operation selector (7=fut_poll).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 7.
      *> @record WS-RC C return status.
       01  WS-RC                 PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-IS-READY Receives 1 if completed, 0 if pending.
       01  LS-IS-READY                   PIC S9(9) COMP-5.
       COPY "cah-err.cpy".
      *> @subprogram CAHFUTP Non-blocking readiness poll on CAH-FUT-HDL.
      *> @param CAH-FUT-HDL Target HTTP future handle.
      *> @param LS-IS-READY Receives 1 when ready, else 0.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Stores readiness flag in LS-IS-READY.
      *> @errors Sets CAH-ERR-BAD-TAG or CAH-ERR-STALE-GEN on misuse.
       PROCEDURE DIVISION USING CAH-FUT-HDL LS-IS-READY CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_multi_op(7).
       MAIN-ENTRY.
           CALL "cah_ffi_multi_op" USING
               BY VALUE WS-OP
               BY REFERENCE CAH-FUT-HDL
               BY VALUE 0
               BY REFERENCE LS-IS-READY
               BY VALUE 0
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHFUTP.

      *> @module CAHFUTR
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHFUTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Operation selector (8=fut_take_res).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 8.
      *> @record WS-RC C return status.
       01  WS-RC                 PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-STATUS Receives HTTP status code of response.
       01  LS-STATUS                     PIC S9(9) COMP-5.
       COPY "cah-err.cpy".
      *> @subprogram CAHFUTR Extract CAH-RES-HDL from completed future.
      *> @param CAH-FUT-HDL Completed HTTP future handle.
      *> @param CAH-RES-HDL Output HTTP response handle envelope.
      *> @param LS-STATUS Receives HTTP status code.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Detaches response into CAH-RES-HDL and LS-STATUS.
      *> @errors Sets CAH-ERR-INVAL or future error if unavailable.
       PROCEDURE DIVISION USING CAH-FUT-HDL CAH-RES-HDL LS-STATUS
           CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_multi_op(8).
       MAIN-ENTRY.
           CALL "cah_ffi_multi_op" USING
               BY VALUE WS-OP
               BY REFERENCE CAH-FUT-HDL
               BY VALUE 0
               BY REFERENCE LS-STATUS
               BY REFERENCE CAH-RES-HDL
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHFUTR.

      *> @module CAHFUTD
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHFUTD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Operation selector (9=fut_destroy).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 9.
      *> @record WS-DUMMY Unused i32 slot.
       01  WS-DUMMY              PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-RC C return status.
       01  WS-RC                 PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
       COPY "cah-err.cpy".
      *> @subprogram CAHFUTD Destroy and unregister CAH-FUT-HDL.
      *> @param CAH-FUT-HDL Future handle to release.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Releases future wrapper and bumps slot generation.
      *> @errors Sets CAH-ERR-STALE-GEN on double-free.
       PROCEDURE DIVISION USING CAH-FUT-HDL CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_multi_op(9).
       MAIN-ENTRY.
           CALL "cah_ffi_multi_op" USING
               BY VALUE WS-OP
               BY REFERENCE CAH-FUT-HDL
               BY VALUE 0
               BY REFERENCE WS-DUMMY
               BY VALUE 0
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHFUTD.

      *> @module CAHMULD
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHMULD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Operation selector (10=multi_destroy).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 10.
      *> @record WS-DUMMY Unused i32 slot.
       01  WS-DUMMY              PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-RC C return status.
       01  WS-RC                 PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
       COPY "cah-err.cpy".
      *> @subprogram CAHMULD Destroy and unregister CAH-MULTI-HDL.
      *> @param CAH-MULTI-HDL Multi-request batch handle to release.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Frees batch futures/arrays and bumps generation.
      *> @errors Sets CAH-ERR-STALE-GEN on double-free.
       PROCEDURE DIVISION USING CAH-MULTI-HDL CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_multi_op(10).
       MAIN-ENTRY.
           CALL "cah_ffi_multi_op" USING
               BY VALUE WS-OP
               BY REFERENCE CAH-MULTI-HDL
               BY VALUE 0
               BY REFERENCE WS-DUMMY
               BY VALUE 0
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHMULD.
