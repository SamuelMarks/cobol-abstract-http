      *> @file CAHCORO.cbl
      *> @brief Cooperative Greenthread / Coroutine SDK subprograms.
      *> @module CAHCORO
      *> @details Provides CAHCORI, CAHCORR, CAHCORY, CAHCORD, and
      *>          CAHCORF wrapping AbstractHttpCoroutine.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHCORI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-GRP Modality group 3 (Coroutine).
       01  WS-GRP                PIC S9(9) COMP-5 VALUE 3.
      *> @record WS-OP Op 1 (coroutine_init).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 1.
      *> @record WS-I32 Dummy i32.
       01  WS-I32                PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-RC Return status.
       01  WS-RC                 PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
      *> @record LS-STACK-SZ Stack size in bytes (0=default 64 KiB).
       01  LS-STACK-SZ                   PIC S9(18) COMP-5.
       COPY "cah-types.cpy".
       COPY "cah-err.cpy".
      *> @subprogram CAHCORI Create CAH-CORO-HDL greenthread coroutine.
      *> @param LS-STACK-SZ Stack bytes (0 selects 65536 default).
      *> @param CAH-CORO-HDL Output coroutine handle envelope.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Allocates coroutine context pushing CAH_EV_CORO_RUN.
      *> @errors Sets CAH-ERR-NOMEM or CAH-ERR-NOTSUP on failure.
       PROCEDURE DIVISION USING LS-STACK-SZ CAH-CORO-HDL CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_modality_op(3, 1).
       MAIN-ENTRY.
           CALL "cah_ffi_modality_op" USING
               BY VALUE WS-GRP
               BY VALUE WS-OP
               BY REFERENCE CAH-CORO-HDL
               BY VALUE 0
               BY VALUE 0
               BY REFERENCE LS-STACK-SZ
               BY REFERENCE WS-I32
               BY VALUE 0
               BY VALUE 0
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHCORI.

      *> @module CAHCORR
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHCORR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-GRP Modality group 3 (Coroutine).
       01  WS-GRP                PIC S9(9) COMP-5 VALUE 3.
      *> @record WS-OP Op 2 (coroutine_resume).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 2.
      *> @record WS-I64 Dummy i64.
       01  WS-I64                PIC S9(18) COMP-5 VALUE 0.
      *> @record WS-I32 Dummy i32.
       01  WS-I32                PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-RC Return status.
       01  WS-RC                 PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
       COPY "cah-err.cpy".
      *> @subprogram CAHCORR Resume execution of CAH-CORO-HDL.
      *> @param CAH-CORO-HDL Target coroutine handle.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Transfers control until coroutine yields or finishes.
      *> @errors Sets CAH-ERR-BAD-TAG or CAH-ERR-INVAL on misuse.
       PROCEDURE DIVISION USING CAH-CORO-HDL CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_modality_op(3, 2).
       MAIN-ENTRY.
           CALL "cah_ffi_modality_op" USING
               BY VALUE WS-GRP
               BY VALUE WS-OP
               BY REFERENCE CAH-CORO-HDL
               BY VALUE 0
               BY VALUE 0
               BY REFERENCE WS-I64
               BY REFERENCE WS-I32
               BY VALUE 0
               BY VALUE 0
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHCORR.

      *> @module CAHCORY
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHCORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-GRP Modality group 3 (Coroutine).
       01  WS-GRP                PIC S9(9) COMP-5 VALUE 3.
      *> @record WS-OP Op 3 (coroutine_yield).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 3.
      *> @record WS-I64 Dummy i64.
       01  WS-I64                PIC S9(18) COMP-5 VALUE 0.
      *> @record WS-I32 Dummy i32.
       01  WS-I32                PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-RC Return status.
       01  WS-RC                 PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-err.cpy".
      *> @subprogram CAHCORY Yield active coroutine back to resumer.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Yields active greenthread context.
      *> @errors Sets CAH-ERR-INVAL if called outside coroutine.
       PROCEDURE DIVISION USING CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_modality_op(3, 3).
       MAIN-ENTRY.
           CALL "cah_ffi_modality_op" USING
               BY VALUE WS-GRP
               BY VALUE WS-OP
               BY VALUE 0
               BY VALUE 0
               BY VALUE 0
               BY REFERENCE WS-I64
               BY REFERENCE WS-I32
               BY VALUE 0
               BY VALUE 0
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHCORY.

      *> @module CAHCORD
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHCORD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-GRP Modality group 3 (Coroutine).
       01  WS-GRP                PIC S9(9) COMP-5 VALUE 3.
      *> @record WS-OP Op 4 (coroutine_is_done).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 4.
      *> @record WS-I64 Dummy i64.
       01  WS-I64                PIC S9(18) COMP-5 VALUE 0.
      *> @record WS-RC Return status.
       01  WS-RC                 PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-IS-DONE Receives 1 if finished, 0 if active.
       01  LS-IS-DONE                    PIC S9(9) COMP-5.
       COPY "cah-err.cpy".
      *> @subprogram CAHCORD Query whether CAH-CORO-HDL has finished.
      *> @param CAH-CORO-HDL Target coroutine handle.
      *> @param LS-IS-DONE Receives 1 when completed, 0 otherwise.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Stores completion flag in LS-IS-DONE.
      *> @errors Sets CAH-ERR-BAD-TAG on invalid handle.
       PROCEDURE DIVISION USING CAH-CORO-HDL LS-IS-DONE CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_modality_op(3, 4).
       MAIN-ENTRY.
           CALL "cah_ffi_modality_op" USING
               BY VALUE WS-GRP
               BY VALUE WS-OP
               BY REFERENCE CAH-CORO-HDL
               BY VALUE 0
               BY VALUE 0
               BY REFERENCE WS-I64
               BY REFERENCE LS-IS-DONE
               BY VALUE 0
               BY VALUE 0
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHCORD.

      *> @module CAHCORF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHCORF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-GRP Modality group 3 (Coroutine).
       01  WS-GRP                PIC S9(9) COMP-5 VALUE 3.
      *> @record WS-OP Op 5 (coroutine_free).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 5.
      *> @record WS-I64 Dummy i64.
       01  WS-I64                PIC S9(18) COMP-5 VALUE 0.
      *> @record WS-I32 Dummy i32.
       01  WS-I32                PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-RC Return status.
       01  WS-RC                 PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
       COPY "cah-err.cpy".
      *> @subprogram CAHCORF Destroy and unregister CAH-CORO-HDL.
      *> @param CAH-CORO-HDL Coroutine handle to free.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Releases coroutine stack and bumps slot generation.
      *> @errors Sets CAH-ERR-STALE-GEN on double-free.
       PROCEDURE DIVISION USING CAH-CORO-HDL CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_modality_op(3, 5).
       MAIN-ENTRY.
           CALL "cah_ffi_modality_op" USING
               BY VALUE WS-GRP
               BY VALUE WS-OP
               BY REFERENCE CAH-CORO-HDL
               BY VALUE 0
               BY VALUE 0
               BY REFERENCE WS-I64
               BY REFERENCE WS-I32
               BY VALUE 0
               BY VALUE 0
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHCORF.
