      *> @file CAHLOOP.cbl
      *> @brief Platform-agnostic ModalityEventLoop SDK subprograms
      *>        (SELECT, EPOLL, KQUEUE, IOCP, timers, FDs, wakeup).
      *> @module CAHLOOP
      *> @details Provides CAHLOIN, CAHLOBE, CAHLOGB, CAHLORN, CAHLOTK,
      *>          CAHLOST, CAHLOAF, CAHLOMF, CAHLORF, CAHLOAT, CAHLOCT,
      *>          CAHLOTM, CAHLOWK, and CAHLOFR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHLOEX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-GRP Modality group 1 (ModalityEventLoop).
       01  WS-GRP                        PIC S9(9) COMP-5 VALUE 1.
      *> @record WS-RC C return status.
       01  WS-RC                         PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
      *> @record LS-OP EventLoop operation code (1..14).
       01  LS-OP                         PIC S9(9) COMP-5.
       COPY "cah-types.cpy".
      *> @record LS-I64 Signed 64-bit timeout/events/timestamp slot.
       01  LS-I64                        PIC S9(18) COMP-5.
      *> @record LS-I32 Signed 32-bit backend/fd/timer_id slot.
       01  LS-I32                        PIC S9(9) COMP-5.
       COPY "cah-err.cpy".
      *> @subprogram CAHLOEX Shared ModalityEventLoop C89 dispatcher.
      *> @param LS-OP Loop operation selector (1..14).
      *> @param CAH-LOOP-HDL Event loop handle envelope.
      *> @param LS-I64 Signed 64-bit parameter/output slot.
      *> @param LS-I32 Signed 32-bit parameter/output slot.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Executes requested ModalityEventLoop operation.
      *> @errors Sets CAH-ERR-NOTSUP, CAH-ERR-INVAL, or CAH-ERR-NOMEM.
       PROCEDURE DIVISION USING LS-OP CAH-LOOP-HDL LS-I64 LS-I32
           CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_modality_op(1, LS-OP).
       MAIN-ENTRY.
           CALL "cah_ffi_modality_op" USING
               BY VALUE WS-GRP
               BY VALUE LS-OP
               BY REFERENCE CAH-LOOP-HDL
               BY VALUE 0
               BY VALUE 0
               BY REFERENCE LS-I64
               BY REFERENCE LS-I32
               BY VALUE 0
               BY VALUE 0
               BY REFERENCE CAH-ERROR
                RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHLOEX.

      *> @module CAHLOIN
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHLOIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Op 1 (http_loop_init).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 1.
      *> @record WS-I64 Unused i64.
       01  WS-I64                PIC S9(18) COMP-5 VALUE 0.
      *> @record WS-I32 Unused i32.
       01  WS-I32                PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
       COPY "cah-err.cpy".
      *> @subprogram CAHLOIN Initialize default ModalityEventLoop.
      *> @param CAH-LOOP-HDL Output event loop handle envelope.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Creates event loop using host optimal I/O backend.
      *> @errors Sets CAH-ERR-NOMEM on allocation failure.
       PROCEDURE DIVISION USING CAH-LOOP-HDL CAH-ERROR.
      *> @paragraph MAIN-ENTRY Delegate to CAHLOEX(1).
       MAIN-ENTRY.
           CALL "CAHLOEX" USING WS-OP CAH-LOOP-HDL WS-I64 WS-I32
               CAH-ERROR
           END-CALL
           GOBACK.
       END PROGRAM CAHLOIN.

      *> @module CAHLOBE
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHLOBE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Op 2 (http_loop_init_with_backend).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 2.
      *> @record WS-I64 Unused i64.
       01  WS-I64                PIC S9(18) COMP-5 VALUE 0.
       LINKAGE SECTION.
      *> @record LS-BACKEND Desired HttpLoopBackend (0=AUTO..4=IOCP).
       01  LS-BACKEND                    PIC S9(9) COMP-5.
       COPY "cah-types.cpy".
       COPY "cah-err.cpy".
      *> @subprogram CAHLOBE Initialize event loop with explicit
      *>  backend.
      *> @param LS-BACKEND Backend (0=AUTO,1=SELECT,2=EPOLL,3=KQUEUE).
      *> @param CAH-LOOP-HDL Output event loop handle envelope.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Creates event loop bound to LS-BACKEND.
      *> @errors Sets CAH-ERR-NOTSUP if unavailable on host OS.
       PROCEDURE DIVISION USING LS-BACKEND CAH-LOOP-HDL CAH-ERROR.
      *> @paragraph MAIN-ENTRY Delegate to CAHLOEX(2).
       MAIN-ENTRY.
           CALL "CAHLOEX" USING WS-OP CAH-LOOP-HDL WS-I64 LS-BACKEND
               CAH-ERROR
           END-CALL
           GOBACK.
       END PROGRAM CAHLOBE.

      *> @module CAHLOGB
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHLOGB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Op 3 (http_loop_get_backend).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 3.
      *> @record WS-I64 Unused i64.
       01  WS-I64                PIC S9(18) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-OUT-BACKEND Receives active HttpLoopBackend code.
       01  LS-OUT-BACKEND                PIC S9(9) COMP-5.
       COPY "cah-err.cpy".
      *> @subprogram CAHLOGB Query active I/O backend of CAH-LOOP-HDL.
      *> @param CAH-LOOP-HDL Target event loop handle.
      *> @param LS-OUT-BACKEND Receives backend enum value.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Stores active backend code in LS-OUT-BACKEND.
      *> @errors Sets CAH-ERR-BAD-TAG or CAH-ERR-STALE-GEN on misuse.
       PROCEDURE DIVISION USING CAH-LOOP-HDL LS-OUT-BACKEND CAH-ERROR.
      *> @paragraph MAIN-ENTRY Delegate to CAHLOEX(3).
       MAIN-ENTRY.
           CALL "CAHLOEX" USING WS-OP CAH-LOOP-HDL WS-I64
               LS-OUT-BACKEND CAH-ERROR
           END-CALL
           GOBACK.
       END PROGRAM CAHLOGB.

      *> @module CAHLORN
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHLORN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Op 4 (http_loop_run).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 4.
      *> @record WS-I64 Unused i64.
       01  WS-I64                PIC S9(18) COMP-5 VALUE 0.
      *> @record WS-I32 Unused i32.
       01  WS-I32                PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
       COPY "cah-err.cpy".
      *> @subprogram CAHLORN Run event loop until stopped or idle.
      *> @param CAH-LOOP-HDL Target event loop handle.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Runs event loop iterations until completion.
      *> @errors Sets CAH-ERR-IO on multiplexing syscall error.
       PROCEDURE DIVISION USING CAH-LOOP-HDL CAH-ERROR.
      *> @paragraph MAIN-ENTRY Delegate to CAHLOEX(4).
       MAIN-ENTRY.
           CALL "CAHLOEX" USING WS-OP CAH-LOOP-HDL WS-I64 WS-I32
               CAH-ERROR
           END-CALL
           GOBACK.
       END PROGRAM CAHLORN.

      *> @module CAHLOTK
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHLOTK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Op 5 (http_loop_tick).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 5.
      *> @record WS-I64 Unused i64.
       01  WS-I64                PIC S9(18) COMP-5 VALUE 0.
      *> @record WS-I32 Unused i32.
       01  WS-I32                PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
       COPY "cah-err.cpy".
      *> @subprogram CAHLOTK Run single non-blocking event loop tick.
      *> @param CAH-LOOP-HDL Target event loop handle.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Executes one iteration of timers and ready FDs.
      *> @errors Sets CAH-ERR-IO on polling error.
       PROCEDURE DIVISION USING CAH-LOOP-HDL CAH-ERROR.
      *> @paragraph MAIN-ENTRY Delegate to CAHLOEX(5).
       MAIN-ENTRY.
           CALL "CAHLOEX" USING WS-OP CAH-LOOP-HDL WS-I64 WS-I32
               CAH-ERROR
           END-CALL
           GOBACK.
       END PROGRAM CAHLOTK.

      *> @module CAHLOST
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHLOST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Op 6 (http_loop_stop).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 6.
      *> @record WS-I64 Unused i64.
       01  WS-I64                PIC S9(18) COMP-5 VALUE 0.
      *> @record WS-I32 Unused i32.
       01  WS-I32                PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
       COPY "cah-err.cpy".
      *> @subprogram CAHLOST Request event loop stop.
      *> @param CAH-LOOP-HDL Target event loop handle.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Marks event loop stopped so CAHLORN returns cleanly.
      *> @errors Sets CAH-ERR-BAD-TAG or CAH-ERR-STALE-GEN on misuse.
       PROCEDURE DIVISION USING CAH-LOOP-HDL CAH-ERROR.
      *> @paragraph MAIN-ENTRY Delegate to CAHLOEX(6).
       MAIN-ENTRY.
           CALL "CAHLOEX" USING WS-OP CAH-LOOP-HDL WS-I64 WS-I32
               CAH-ERROR
           END-CALL
           GOBACK.
       END PROGRAM CAHLOST.

      *> @module CAHLOAF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHLOAF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Op 7 (http_loop_add_fd).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 7.
      *> @record WS-EV64 64-bit event bitmask copy.
       01  WS-EV64               PIC S9(18) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-FD Socket or pipe file descriptor.
       01  LS-FD                         PIC S9(9) COMP-5.
      *> @record LS-EVENTS HttpLoopEvent mask (1=READ,2=WRITE,4=ERROR).
       01  LS-EVENTS                     PIC S9(9) COMP-5.
       COPY "cah-err.cpy".
      *> @subprogram CAHLOAF Register FD for readiness polling.
      *> @param CAH-LOOP-HDL Target event loop handle.
      *> @param LS-FD File descriptor to monitor.
      *> @param LS-EVENTS Event bitmask (1=READ, 2=WRITE, 4=ERROR).
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Registers FD with pull-queue callback trampoline.
      *> @errors Sets CAH-ERR-INVAL or CAH-ERR-NOMEM on failure.
       PROCEDURE DIVISION USING CAH-LOOP-HDL LS-FD LS-EVENTS CAH-ERROR.
      *> @paragraph MAIN-ENTRY Delegate to CAHLOEX(7).
       MAIN-ENTRY.
           MOVE LS-EVENTS TO WS-EV64
           CALL "CAHLOEX" USING WS-OP CAH-LOOP-HDL WS-EV64 LS-FD
               CAH-ERROR
           END-CALL
           GOBACK.
       END PROGRAM CAHLOAF.

      *> @module CAHLOMF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHLOMF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Op 8 (http_loop_mod_fd).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 8.
      *> @record WS-EV64 64-bit event bitmask copy.
       01  WS-EV64               PIC S9(18) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-FD Registered file descriptor.
       01  LS-FD                         PIC S9(9) COMP-5.
      *> @record LS-EVENTS Updated HttpLoopEvent bitmask.
       01  LS-EVENTS                     PIC S9(9) COMP-5.
       COPY "cah-err.cpy".
      *> @subprogram CAHLOMF Modify monitored events on registered FD.
      *> @param CAH-LOOP-HDL Target event loop handle.
      *> @param LS-FD Registered file descriptor.
      *> @param LS-EVENTS Updated HttpLoopEvent bitmask.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Updates event bitmask for LS-FD.
      *> @errors Sets CAH-ERR-INVAL if FD is not registered.
       PROCEDURE DIVISION USING CAH-LOOP-HDL LS-FD LS-EVENTS CAH-ERROR.
      *> @paragraph MAIN-ENTRY Delegate to CAHLOEX(8).
       MAIN-ENTRY.
           MOVE LS-EVENTS TO WS-EV64
           CALL "CAHLOEX" USING WS-OP CAH-LOOP-HDL WS-EV64 LS-FD
               CAH-ERROR
           END-CALL
           GOBACK.
       END PROGRAM CAHLOMF.

      *> @module CAHLORF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHLORF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Op 9 (http_loop_remove_fd).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 9.
      *> @record WS-I64 Unused i64.
       01  WS-I64                PIC S9(18) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-FD Registered file descriptor to remove.
       01  LS-FD                         PIC S9(9) COMP-5.
       COPY "cah-err.cpy".
      *> @subprogram CAHLORF Remove file descriptor from event loop.
      *> @param CAH-LOOP-HDL Target event loop handle.
      *> @param LS-FD File descriptor to unregister.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Removes LS-FD from readiness polling.
      *> @errors Sets CAH-ERR-INVAL if FD is not registered.
       PROCEDURE DIVISION USING CAH-LOOP-HDL LS-FD CAH-ERROR.
      *> @paragraph MAIN-ENTRY Delegate to CAHLOEX(9).
       MAIN-ENTRY.
           CALL "CAHLOEX" USING WS-OP CAH-LOOP-HDL WS-I64 LS-FD
               CAH-ERROR
           END-CALL
           GOBACK.
       END PROGRAM CAHLORF.

      *> @module CAHLOAT
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHLOAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Op 10 (http_loop_add_timer).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 10.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-TIMEOUT-MS Timeout delay in milliseconds.
       01  LS-TIMEOUT-MS                 PIC S9(18) COMP-5.
      *> @record LS-OUT-TIMER-ID Receives allocated timer ID.
       01  LS-OUT-TIMER-ID               PIC S9(9) COMP-5.
       COPY "cah-err.cpy".
      *> @subprogram CAHLOAT Schedule timer on ModalityEventLoop.
      *> @param CAH-LOOP-HDL Target event loop handle.
      *> @param LS-TIMEOUT-MS Delay in milliseconds.
      *> @param LS-OUT-TIMER-ID Receives timer identifier.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Schedules timer pushing CAH_EV_LOOP_TIMER on fire.
      *> @errors Sets CAH-ERR-NOMEM or CAH-ERR-INVAL on failure.
       PROCEDURE DIVISION USING CAH-LOOP-HDL LS-TIMEOUT-MS
           LS-OUT-TIMER-ID CAH-ERROR.
      *> @paragraph MAIN-ENTRY Delegate to CAHLOEX(10).
       MAIN-ENTRY.
           CALL "CAHLOEX" USING WS-OP CAH-LOOP-HDL LS-TIMEOUT-MS
               LS-OUT-TIMER-ID CAH-ERROR
           END-CALL
           GOBACK.
       END PROGRAM CAHLOAT.

      *> @module CAHLOCT
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHLOCT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Op 11 (http_loop_cancel_timer).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 11.
      *> @record WS-I64 Unused i64.
       01  WS-I64                PIC S9(18) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-TIMER-ID Timer identifier to cancel.
       01  LS-TIMER-ID                   PIC S9(9) COMP-5.
       COPY "cah-err.cpy".
      *> @subprogram CAHLOCT Cancel scheduled timer on CAH-LOOP-HDL.
      *> @param CAH-LOOP-HDL Target event loop handle.
      *> @param LS-TIMER-ID Timer identifier from CAHLOAT.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Cancels pending timer.
      *> @errors Sets CAH-ERR-INVAL if timer ID is unknown.
       PROCEDURE DIVISION USING CAH-LOOP-HDL LS-TIMER-ID CAH-ERROR.
      *> @paragraph MAIN-ENTRY Delegate to CAHLOEX(11).
       MAIN-ENTRY.
           CALL "CAHLOEX" USING WS-OP CAH-LOOP-HDL WS-I64 LS-TIMER-ID
               CAH-ERROR
           END-CALL
           GOBACK.
       END PROGRAM CAHLOCT.

      *> @module CAHLOTM
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHLOTM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Op 12 (real_math_get_current_time_ms).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 12.
      *> @record WS-DUMMY-HDL Dummy 24-byte loop handle.
       01  WS-DUMMY-HDL          PIC X(24) VALUE LOW-VALUES.
      *> @record WS-I32 Unused i32.
       01  WS-I32                PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
      *> @record LS-NOW-MS Receives current timestamp in milliseconds.
       01  LS-NOW-MS                     PIC S9(18) COMP-5.
       COPY "cah-err.cpy".
      *> @subprogram CAHLOTM Query current clock timestamp in ms.
      *> @param LS-NOW-MS Receives current timestamp in milliseconds.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Populates LS-NOW-MS and sets CAH-OK.
      *> @errors Never panics; sets CAH-ERR-INVAL if NULL.
       PROCEDURE DIVISION USING LS-NOW-MS CAH-ERROR.
      *> @paragraph MAIN-ENTRY Delegate to CAHLOEX(12).
       MAIN-ENTRY.
           CALL "CAHLOEX" USING WS-OP WS-DUMMY-HDL LS-NOW-MS WS-I32
               CAH-ERROR
           END-CALL
           GOBACK.
       END PROGRAM CAHLOTM.

      *> @module CAHLOWK
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHLOWK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Op 14 (http_loop_wakeup).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 14.
      *> @record WS-I64 Unused i64.
       01  WS-I64                PIC S9(18) COMP-5 VALUE 0.
      *> @record WS-I32 Unused i32.
       01  WS-I32                PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
       COPY "cah-err.cpy".
      *> @subprogram CAHLOWK Wake up blocked ModalityEventLoop thread.
      *> @param CAH-LOOP-HDL Target event loop handle.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Signals wakeup pipe/event on CAH-LOOP-HDL.
      *> @errors Sets CAH-ERR-IO or CAH-ERR-BAD-TAG on failure.
       PROCEDURE DIVISION USING CAH-LOOP-HDL CAH-ERROR.
      *> @paragraph MAIN-ENTRY Delegate to CAHLOEX(14).
       MAIN-ENTRY.
           CALL "CAHLOEX" USING WS-OP CAH-LOOP-HDL WS-I64 WS-I32
               CAH-ERROR
           END-CALL
           GOBACK.
       END PROGRAM CAHLOWK.

      *> @module CAHLOFR
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHLOFR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Op 13 (http_loop_free).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 13.
      *> @record WS-I64 Unused i64.
       01  WS-I64                PIC S9(18) COMP-5 VALUE 0.
      *> @record WS-I32 Unused i32.
       01  WS-I32                PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
       COPY "cah-err.cpy".
      *> @subprogram CAHLOFR Destroy and unregister CAH-LOOP-HDL.
      *> @param CAH-LOOP-HDL Event loop handle to release.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Frees event loop resources and bumps generation.
      *> @errors Sets CAH-ERR-STALE-GEN on double-free.
       PROCEDURE DIVISION USING CAH-LOOP-HDL CAH-ERROR.
      *> @paragraph MAIN-ENTRY Delegate to CAHLOEX(13).
       MAIN-ENTRY.
           CALL "CAHLOEX" USING WS-OP CAH-LOOP-HDL WS-I64 WS-I32
               CAH-ERROR
           END-CALL
           GOBACK.
       END PROGRAM CAHLOFR.
