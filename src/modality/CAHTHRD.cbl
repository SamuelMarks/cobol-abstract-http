      *> @file CAHTHRD.cbl
      *> @brief Mutex, Condition Variable, ThreadPool, and Thread-Local
      *>        Storage (TLS) SDK subprograms for cobol-abstract-http.
      *> @module CAHTHRD
      *> @details Provides CAHMTXI/L/U/F, CAHCNDI/W/S/B/F,
      *>          CAHPOLI/S/C/F, and CAHTLSC/S/G/D.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHTHEX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-GRP Modality group 2 (Thread/Sync/TLS).
       01  WS-GRP                        PIC S9(9) COMP-5 VALUE 2.
      *> @record WS-RC C return status.
       01  WS-RC                         PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
      *> @record LS-OP Thread/sync operation code (1..17).
       01  LS-OP                         PIC S9(9) COMP-5.
      *> @record LS-HDL-A Primary 24-byte handle envelope.
       01  LS-HDL-A                      PIC X(24).
      *> @record LS-HDL-B Secondary 24-byte handle envelope.
       01  LS-HDL-B                      PIC X(24).
      *> @record LS-I64 64-bit integer value slot.
       01  LS-I64                        PIC S9(18) COMP-5.
      *> @record LS-I32 32-bit integer value slot.
       01  LS-I32                        PIC S9(9) COMP-5.
       COPY "cah-err.cpy".
      *> @subprogram CAHTHEX Shared Thread/Mutex/Cond/TLS dispatcher.
      *> @param LS-OP Operation selector (1..17).
      *> @param LS-HDL-A Primary handle record.
      *> @param LS-HDL-B Secondary handle record.
      *> @param LS-I64 64-bit value slot.
      *> @param LS-I32 32-bit value slot.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Executes requested synchronization/pool/TLS operation.
      *> @errors Sets CAH-ERR-BAD-TAG, CAH-ERR-NOMEM, or CAH-ERR-INVAL.
       PROCEDURE DIVISION USING LS-OP LS-HDL-A LS-HDL-B LS-I64 LS-I32
           CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_modality_op(2, LS-OP).
       MAIN-ENTRY.
           CALL "cah_ffi_modality_op" USING
               BY VALUE WS-GRP
               BY VALUE LS-OP
               BY REFERENCE LS-HDL-A
               BY REFERENCE LS-HDL-B
               BY VALUE 0
               BY REFERENCE LS-I64
               BY REFERENCE LS-I32
               BY VALUE 0
               BY VALUE 0
               BY REFERENCE CAH-ERROR
                RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHTHEX.

      *> @module CAHMTXI
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHMTXI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Op 1 (mutex_init).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 1.
      *> @record WS-DUM Dummy 24-byte handle.
       01  WS-DUM                PIC X(24) VALUE LOW-VALUES.
      *> @record WS-I64 Dummy i64.
       01  WS-I64                PIC S9(18) COMP-5 VALUE 0.
      *> @record WS-I32 Dummy i32.
       01  WS-I32                PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
       COPY "cah-err.cpy".
      *> @subprogram CAHMTXI Initialize CAH-MTX-HDL mutex.
      *> @param CAH-MTX-HDL Output mutex handle envelope.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Allocates and registers OS mutex.
      *> @errors Sets CAH-ERR-NOMEM on allocation failure.
       PROCEDURE DIVISION USING CAH-MTX-HDL CAH-ERROR.
      *> @paragraph MAIN-ENTRY Delegate to CAHTHEX(1).
       MAIN-ENTRY.
           CALL "CAHTHEX" USING WS-OP CAH-MTX-HDL WS-DUM WS-I64 WS-I32
               CAH-ERROR
           END-CALL
           GOBACK.
       END PROGRAM CAHMTXI.

      *> @module CAHMTXL
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHMTXL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Op 2 (mutex_lock).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 2.
      *> @record WS-DUM Dummy 24-byte handle.
       01  WS-DUM                PIC X(24) VALUE LOW-VALUES.
      *> @record WS-I64 Dummy i64.
       01  WS-I64                PIC S9(18) COMP-5 VALUE 0.
      *> @record WS-I32 Dummy i32.
       01  WS-I32                PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
       COPY "cah-err.cpy".
      *> @subprogram CAHMTXL Acquire lock on CAH-MTX-HDL.
      *> @param CAH-MTX-HDL Target mutex handle.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Locks mutex.
      *> @errors Sets CAH-ERR-BAD-TAG or CAH-ERR-SYSCALL on failure.
       PROCEDURE DIVISION USING CAH-MTX-HDL CAH-ERROR.
      *> @paragraph MAIN-ENTRY Delegate to CAHTHEX(2).
       MAIN-ENTRY.
           CALL "CAHTHEX" USING WS-OP CAH-MTX-HDL WS-DUM WS-I64 WS-I32
               CAH-ERROR
           END-CALL
           GOBACK.
       END PROGRAM CAHMTXL.

      *> @module CAHMTXU
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHMTXU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Op 3 (mutex_unlock).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 3.
      *> @record WS-DUM Dummy 24-byte handle.
       01  WS-DUM                PIC X(24) VALUE LOW-VALUES.
      *> @record WS-I64 Dummy i64.
       01  WS-I64                PIC S9(18) COMP-5 VALUE 0.
      *> @record WS-I32 Dummy i32.
       01  WS-I32                PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
       COPY "cah-err.cpy".
      *> @subprogram CAHMTXU Release lock on CAH-MTX-HDL.
      *> @param CAH-MTX-HDL Target mutex handle.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Unlocks mutex.
      *> @errors Sets CAH-ERR-BAD-TAG or CAH-ERR-SYSCALL on failure.
       PROCEDURE DIVISION USING CAH-MTX-HDL CAH-ERROR.
      *> @paragraph MAIN-ENTRY Delegate to CAHTHEX(3).
       MAIN-ENTRY.
           CALL "CAHTHEX" USING WS-OP CAH-MTX-HDL WS-DUM WS-I64 WS-I32
               CAH-ERROR
           END-CALL
           GOBACK.
       END PROGRAM CAHMTXU.

      *> @module CAHMTXF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHMTXF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Op 4 (mutex_free).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 4.
      *> @record WS-DUM Dummy 24-byte handle.
       01  WS-DUM                PIC X(24) VALUE LOW-VALUES.
      *> @record WS-I64 Dummy i64.
       01  WS-I64                PIC S9(18) COMP-5 VALUE 0.
      *> @record WS-I32 Dummy i32.
       01  WS-I32                PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
       COPY "cah-err.cpy".
      *> @subprogram CAHMTXF Destroy and unregister CAH-MTX-HDL.
      *> @param CAH-MTX-HDL Mutex handle to free.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Releases mutex and bumps slot generation.
      *> @errors Sets CAH-ERR-STALE-GEN on double-free.
       PROCEDURE DIVISION USING CAH-MTX-HDL CAH-ERROR.
      *> @paragraph MAIN-ENTRY Delegate to CAHTHEX(4).
       MAIN-ENTRY.
           CALL "CAHTHEX" USING WS-OP CAH-MTX-HDL WS-DUM WS-I64 WS-I32
               CAH-ERROR
           END-CALL
           GOBACK.
       END PROGRAM CAHMTXF.

      *> @module CAHCNDI
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHCNDI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Op 5 (cond_init).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 5.
      *> @record WS-DUM Dummy 24-byte handle.
       01  WS-DUM                PIC X(24) VALUE LOW-VALUES.
      *> @record WS-I64 Dummy i64.
       01  WS-I64                PIC S9(18) COMP-5 VALUE 0.
      *> @record WS-I32 Dummy i32.
       01  WS-I32                PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
       COPY "cah-err.cpy".
      *> @subprogram CAHCNDI Initialize CAH-COND-HDL condition variable.
      *> @param CAH-COND-HDL Output condition variable handle.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Allocates and registers OS condition variable.
      *> @errors Sets CAH-ERR-NOMEM on allocation failure.
       PROCEDURE DIVISION USING CAH-COND-HDL CAH-ERROR.
      *> @paragraph MAIN-ENTRY Delegate to CAHTHEX(5).
       MAIN-ENTRY.
           CALL "CAHTHEX" USING WS-OP CAH-COND-HDL WS-DUM WS-I64
               WS-I32 CAH-ERROR
           END-CALL
           GOBACK.
       END PROGRAM CAHCNDI.

      *> @module CAHCNDW
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHCNDW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Op 6 (cond_wait).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 6.
      *> @record WS-I64 Dummy i64.
       01  WS-I64                PIC S9(18) COMP-5 VALUE 0.
      *> @record WS-I32 Dummy i32.
       01  WS-I32                PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
       COPY "cah-err.cpy".
      *> @subprogram CAHCNDW Wait on CAH-COND-HDL with CAH-MTX-HDL.
      *> @param CAH-COND-HDL Target condition variable handle.
      *> @param CAH-MTX-HDL Locked mutex handle.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Atomically unlocks mutex and waits for signal.
      *> @errors Sets CAH-ERR-BAD-TAG or CAH-ERR-SYSCALL on failure.
       PROCEDURE DIVISION USING CAH-COND-HDL CAH-MTX-HDL CAH-ERROR.
      *> @paragraph MAIN-ENTRY Delegate to CAHTHEX(6).
       MAIN-ENTRY.
           CALL "CAHTHEX" USING WS-OP CAH-COND-HDL CAH-MTX-HDL WS-I64
               WS-I32 CAH-ERROR
           END-CALL
           GOBACK.
       END PROGRAM CAHCNDW.

      *> @module CAHCNDS
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHCNDS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Op 7 (cond_signal).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 7.
      *> @record WS-DUM Dummy 24-byte handle.
       01  WS-DUM                PIC X(24) VALUE LOW-VALUES.
      *> @record WS-I64 Dummy i64.
       01  WS-I64                PIC S9(18) COMP-5 VALUE 0.
      *> @record WS-I32 Dummy i32.
       01  WS-I32                PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
       COPY "cah-err.cpy".
      *> @subprogram CAHCNDS Signal one waiter on CAH-COND-HDL.
      *> @param CAH-COND-HDL Target condition variable handle.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Wakes one waiting thread if present.
      *> @errors Sets CAH-ERR-BAD-TAG on invalid handle.
       PROCEDURE DIVISION USING CAH-COND-HDL CAH-ERROR.
      *> @paragraph MAIN-ENTRY Delegate to CAHTHEX(7).
       MAIN-ENTRY.
           CALL "CAHTHEX" USING WS-OP CAH-COND-HDL WS-DUM WS-I64
               WS-I32 CAH-ERROR
           END-CALL
           GOBACK.
       END PROGRAM CAHCNDS.

      *> @module CAHCNDB
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHCNDB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Op 8 (cond_broadcast).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 8.
      *> @record WS-DUM Dummy 24-byte handle.
       01  WS-DUM                PIC X(24) VALUE LOW-VALUES.
      *> @record WS-I64 Dummy i64.
       01  WS-I64                PIC S9(18) COMP-5 VALUE 0.
      *> @record WS-I32 Dummy i32.
       01  WS-I32                PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
       COPY "cah-err.cpy".
      *> @subprogram CAHCNDB Broadcast wakeup on CAH-COND-HDL.
      *> @param CAH-COND-HDL Target condition variable handle.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Wakes all threads waiting on CAH-COND-HDL.
      *> @errors Sets CAH-ERR-BAD-TAG on invalid handle.
       PROCEDURE DIVISION USING CAH-COND-HDL CAH-ERROR.
      *> @paragraph MAIN-ENTRY Delegate to CAHTHEX(8).
       MAIN-ENTRY.
           CALL "CAHTHEX" USING WS-OP CAH-COND-HDL WS-DUM WS-I64
               WS-I32 CAH-ERROR
           END-CALL
           GOBACK.
       END PROGRAM CAHCNDB.

      *> @module CAHCNDF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHCNDF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Op 9 (cond_free).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 9.
      *> @record WS-DUM Dummy 24-byte handle.
       01  WS-DUM                PIC X(24) VALUE LOW-VALUES.
      *> @record WS-I64 Dummy i64.
       01  WS-I64                PIC S9(18) COMP-5 VALUE 0.
      *> @record WS-I32 Dummy i32.
       01  WS-I32                PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
       COPY "cah-err.cpy".
      *> @subprogram CAHCNDF Destroy and unregister CAH-COND-HDL.
      *> @param CAH-COND-HDL Condition variable handle to free.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Releases condition variable and bumps generation.
      *> @errors Sets CAH-ERR-STALE-GEN on double-free.
       PROCEDURE DIVISION USING CAH-COND-HDL CAH-ERROR.
      *> @paragraph MAIN-ENTRY Delegate to CAHTHEX(9).
       MAIN-ENTRY.
           CALL "CAHTHEX" USING WS-OP CAH-COND-HDL WS-DUM WS-I64
               WS-I32 CAH-ERROR
           END-CALL
           GOBACK.
       END PROGRAM CAHCNDF.

      *> @module CAHPOLI
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHPOLI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Op 10 (pool_init).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 10.
      *> @record WS-DUM Dummy 24-byte handle.
       01  WS-DUM                PIC X(24) VALUE LOW-VALUES.
      *> @record WS-I64 Dummy i64.
       01  WS-I64                PIC S9(18) COMP-5 VALUE 0.
       LINKAGE SECTION.
      *> @record LS-NUM-THREADS Worker thread count to spawn.
       01  LS-NUM-THREADS                PIC S9(9) COMP-5.
       COPY "cah-types.cpy".
       COPY "cah-err.cpy".
      *> @subprogram CAHPOLI Initialize CAH-POOL-HDL worker pool.
      *> @param LS-NUM-THREADS Number of worker threads (>= 1).
      *> @param CAH-POOL-HDL Output thread pool handle envelope.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Spawns worker threads and registers CAH-POOL-HDL.
      *> @errors Sets CAH-ERR-NOMEM or CAH-ERR-SYSCALL on failure.
       PROCEDURE DIVISION USING LS-NUM-THREADS CAH-POOL-HDL CAH-ERROR.
      *> @paragraph MAIN-ENTRY Delegate to CAHTHEX(10).
       MAIN-ENTRY.
           CALL "CAHTHEX" USING WS-OP CAH-POOL-HDL WS-DUM WS-I64
               LS-NUM-THREADS CAH-ERROR
           END-CALL
           GOBACK.
       END PROGRAM CAHPOLI.

      *> @module CAHPOLS
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHPOLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Op 11 (pool_submit).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 11.
      *> @record WS-DUM Dummy 24-byte handle.
       01  WS-DUM                PIC X(24) VALUE LOW-VALUES.
      *> @record WS-I64 Dummy i64.
       01  WS-I64                PIC S9(18) COMP-5 VALUE 0.
      *> @record WS-I32 Dummy i32.
       01  WS-I32                PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
       COPY "cah-err.cpy".
      *> @subprogram CAHPOLS Submit worker task onto CAH-POOL-HDL.
      *> @param CAH-POOL-HDL Target thread pool handle.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Enqueues worker task pushing CAH_EV_TASK_RUN event.
      *> @errors Sets CAH-ERR-BAD-TAG or CAH-ERR-NOMEM on failure.
       PROCEDURE DIVISION USING CAH-POOL-HDL CAH-ERROR.
      *> @paragraph MAIN-ENTRY Delegate to CAHTHEX(11).
       MAIN-ENTRY.
           CALL "CAHTHEX" USING WS-OP CAH-POOL-HDL WS-DUM WS-I64
               WS-I32 CAH-ERROR
           END-CALL
           GOBACK.
       END PROGRAM CAHPOLS.

      *> @module CAHPOLC
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHPOLC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Op 12 (pool_get_count).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 12.
      *> @record WS-DUM Dummy 24-byte handle.
       01  WS-DUM                PIC X(24) VALUE LOW-VALUES.
      *> @record WS-I64 Dummy i64.
       01  WS-I64                PIC S9(18) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-COUNT Receives submitted task count.
       01  LS-COUNT                      PIC S9(9) COMP-5.
       COPY "cah-err.cpy".
      *> @subprogram CAHPOLC Query submitted count on CAH-POOL-HDL.
      *> @param CAH-POOL-HDL Target thread pool handle.
      *> @param LS-COUNT Receives submitted task count.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Populates LS-COUNT.
      *> @errors Sets CAH-ERR-BAD-TAG on invalid handle.
       PROCEDURE DIVISION USING CAH-POOL-HDL LS-COUNT CAH-ERROR.
      *> @paragraph MAIN-ENTRY Delegate to CAHTHEX(12).
       MAIN-ENTRY.
           CALL "CAHTHEX" USING WS-OP CAH-POOL-HDL WS-DUM WS-I64
               LS-COUNT CAH-ERROR
           END-CALL
           GOBACK.
       END PROGRAM CAHPOLC.

      *> @module CAHPOLF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHPOLF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Op 13 (pool_free).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 13.
      *> @record WS-DUM Dummy 24-byte handle.
       01  WS-DUM                PIC X(24) VALUE LOW-VALUES.
      *> @record WS-I64 Dummy i64.
       01  WS-I64                PIC S9(18) COMP-5 VALUE 0.
      *> @record WS-I32 Dummy i32.
       01  WS-I32                PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
       COPY "cah-err.cpy".
      *> @subprogram CAHPOLF Join workers and destroy CAH-POOL-HDL.
      *> @param CAH-POOL-HDL Thread pool handle to destroy.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Drains worker threads and bumps slot generation.
      *> @errors Sets CAH-ERR-STALE-GEN on double-free.
       PROCEDURE DIVISION USING CAH-POOL-HDL CAH-ERROR.
      *> @paragraph MAIN-ENTRY Delegate to CAHTHEX(13).
       MAIN-ENTRY.
           CALL "CAHTHEX" USING WS-OP CAH-POOL-HDL WS-DUM WS-I64
               WS-I32 CAH-ERROR
           END-CALL
           GOBACK.
       END PROGRAM CAHPOLF.

      *> @module CAHTLSC
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHTLSC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Op 14 (tls_key_create).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 14.
      *> @record WS-DUM Dummy 24-byte handle.
       01  WS-DUM                PIC X(24) VALUE LOW-VALUES.
      *> @record WS-I64 Dummy i64.
       01  WS-I64                PIC S9(18) COMP-5 VALUE 0.
      *> @record WS-I32 Dummy i32.
       01  WS-I32                PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
       COPY "cah-err.cpy".
      *> @subprogram CAHTLSC Create CAH-TLS-HDL thread-local key.
      *> @param CAH-TLS-HDL Output thread-local storage handle.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Allocates OS TLS key and registers CAH-TLS-HDL.
      *> @errors Sets CAH-ERR-NOMEM on allocation failure.
       PROCEDURE DIVISION USING CAH-TLS-HDL CAH-ERROR.
      *> @paragraph MAIN-ENTRY Delegate to CAHTHEX(14).
       MAIN-ENTRY.
           CALL "CAHTHEX" USING WS-OP CAH-TLS-HDL WS-DUM WS-I64
               WS-I32 CAH-ERROR
           END-CALL
           GOBACK.
       END PROGRAM CAHTLSC.

      *> @module CAHTLSS
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHTLSS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Op 15 (tls_set).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 15.
      *> @record WS-DUM Dummy 24-byte handle.
       01  WS-DUM                PIC X(24) VALUE LOW-VALUES.
      *> @record WS-I32 Dummy i32.
       01  WS-I32                PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-VAL 64-bit value to bind to current thread.
       01  LS-VAL                        PIC S9(18) COMP-5.
       COPY "cah-err.cpy".
      *> @subprogram CAHTLSS Store 64-bit value in CAH-TLS-HDL.
      *> @param CAH-TLS-HDL Target TLS key handle.
      *> @param LS-VAL 64-bit integer value to store.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Binds LS-VAL to calling thread TLS slot.
      *> @errors Sets CAH-ERR-BAD-TAG or CAH-ERR-INVAL on failure.
       PROCEDURE DIVISION USING CAH-TLS-HDL LS-VAL CAH-ERROR.
      *> @paragraph MAIN-ENTRY Delegate to CAHTHEX(15).
       MAIN-ENTRY.
           CALL "CAHTHEX" USING WS-OP CAH-TLS-HDL WS-DUM LS-VAL
               WS-I32 CAH-ERROR
           END-CALL
           GOBACK.
       END PROGRAM CAHTLSS.

      *> @module CAHTLSG
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHTLSG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Op 16 (tls_get).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 16.
      *> @record WS-DUM Dummy 24-byte handle.
       01  WS-DUM                PIC X(24) VALUE LOW-VALUES.
      *> @record WS-I32 Dummy i32.
       01  WS-I32                PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-OUT-VAL Receives 64-bit thread-local value.
       01  LS-OUT-VAL                    PIC S9(18) COMP-5.
       COPY "cah-err.cpy".
      *> @subprogram CAHTLSG Retrieve 64-bit value from CAH-TLS-HDL.
      *> @param CAH-TLS-HDL Target TLS key handle.
      *> @param LS-OUT-VAL Receives stored 64-bit integer value.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Reads thread-local value into LS-OUT-VAL.
      *> @errors Sets CAH-ERR-BAD-TAG on invalid handle.
       PROCEDURE DIVISION USING CAH-TLS-HDL LS-OUT-VAL CAH-ERROR.
      *> @paragraph MAIN-ENTRY Delegate to CAHTHEX(16).
       MAIN-ENTRY.
           CALL "CAHTHEX" USING WS-OP CAH-TLS-HDL WS-DUM LS-OUT-VAL
               WS-I32 CAH-ERROR
           END-CALL
           GOBACK.
       END PROGRAM CAHTLSG.

      *> @module CAHTLSD
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHTLSD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Op 17 (tls_delete).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 17.
      *> @record WS-DUM Dummy 24-byte handle.
       01  WS-DUM                PIC X(24) VALUE LOW-VALUES.
      *> @record WS-I64 Dummy i64.
       01  WS-I64                PIC S9(18) COMP-5 VALUE 0.
      *> @record WS-I32 Dummy i32.
       01  WS-I32                PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
       COPY "cah-err.cpy".
      *> @subprogram CAHTLSD Destroy and unregister CAH-TLS-HDL.
      *> @param CAH-TLS-HDL TLS key handle to delete.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Deletes OS TLS key and bumps slot generation.
      *> @errors Sets CAH-ERR-STALE-GEN on double-free.
       PROCEDURE DIVISION USING CAH-TLS-HDL CAH-ERROR.
      *> @paragraph MAIN-ENTRY Delegate to CAHTHEX(17).
       MAIN-ENTRY.
           CALL "CAHTHEX" USING WS-OP CAH-TLS-HDL WS-DUM WS-I64
               WS-I32 CAH-ERROR
           END-CALL
           GOBACK.
       END PROGRAM CAHTLSD.
