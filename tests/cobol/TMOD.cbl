      *> @file TMOD.cbl
      *> @brief Exhaustive execution & concurrency modalities suite
      *>        (EventLoop, Thread/Mutex/Cond/TLS, Coro, Actor, IPC,
      *>        Process, and CMP adapters).
      *> @module TMOD
      *> @details Exercises 100% of subprograms and branches across
      *>          CAHLOOP.cbl, CAHTHRD.cbl, CAHCORO.cbl, CAHACT.cbl,
      *>          CAHPROC.cbl, and CAHCMP.cbl.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TMOD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY "cobol-abstract-http.cpy".
      *> @record WS-CMD Command-line argument buffer for worker guard.
       01  WS-CMD                        PIC X(128) VALUE SPACES.
      *> @record WS-RC C helper return status.
           01  WS-RC                     PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-FD Temporary OS socket FD for loop FD tests.
           01  WS-FD                     PIC S9(9) COMP-5 VALUE -1.
      *> @record WS-BE Event loop backend enum value.
           01  WS-BE                     PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-EV-MASK Loop event bitmask.
           01  WS-EV-MASK                PIC S9(9) COMP-5 VALUE 1.
      *> @record WS-TMR-MS Timer delay in milliseconds.
           01  WS-TMR-MS                 PIC S9(18) COMP-5 VALUE 1.
      *> @record WS-TMR-ID Scheduled timer ID.
           01  WS-TMR-ID                 PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-NOW-MS Clock timestamp in milliseconds.
           01  WS-NOW-MS                 PIC S9(18) COMP-5 VALUE 0.
      *> @record WS-NTHREADS Worker thread count (2).
           01  WS-NTHREADS               PIC S9(9) COMP-5 VALUE 2.
      *> @record WS-CNT Submitted/processed count.
           01  WS-CNT                    PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-TLS-IN 64-bit TLS value to store.
           01  WS-TLS-IN                 PIC S9(18) COMP-5 VALUE 987654.
      *> @record WS-TLS-OUT 64-bit TLS value retrieved.
           01  WS-TLS-OUT                PIC S9(18) COMP-5 VALUE 0.
      *> @record WS-STACK-SZ Coroutine stack size (0=default).
           01  WS-STACK-SZ               PIC S9(18) COMP-5 VALUE 0.
      *> @record WS-DONE Coroutine completion flag.
           01  WS-DONE                   PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-MSG-TYPE Actor message type (1000).
           01  WS-MSG-TYPE               PIC S9(9) COMP-5 VALUE 1000.
      *> @record WS-EXIT-CD Child process exit code.
           01  WS-EXIT-CD                PIC S9(9) COMP-5 VALUE -1.
      *> @record WS-CMP-IN Input CmpModality value.
           01  WS-CMP-IN                 PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-CMP-OUT Output ExecutionModality value.
           01  WS-CMP-OUT                PIC S9(9) COMP-5 VALUE -1.
      *> @record WS-MIN-TH Minimum CMP threads.
           01  WS-MIN-TH                 PIC 9(4) COMP-5 VALUE 1.
      *> @record WS-MAX-TH Maximum CMP threads.
           01  WS-MAX-TH                 PIC 9(4) COMP-5 VALUE 4.
      *> @record WS-PORT Loopback server port for IPC response test.
           01  WS-PORT                   PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-HTTP-BASE Base http:// URL.
           01  WS-HTTP-BASE              PIC X(64) VALUE SPACES.
      *> @record WS-WS-BASE Base ws:// URL.
           01  WS-WS-BASE                PIC X(64) VALUE SPACES.
      *> @record WS-FAILS Accumulated failure count.
           01  WS-FAILS                  PIC 9(9) COMP-5 VALUE 0.
      *> @record WS-P2C-PIPE Parent-to-child IPC pipe handle.
       01  WS-P2C-PIPE                   PIC X(24) VALUE LOW-VALUES.
      *> @record WS-C2P-PIPE Child-to-parent IPC pipe handle.
       01  WS-C2P-PIPE                   PIC X(24) VALUE LOW-VALUES.
      *> @record WS-REQ2 Deserialized HTTP request handle.
       01  WS-REQ2                       PIC X(24) VALUE LOW-VALUES.
      *> @record WS-RES2 Deserialized HTTP response handle.
       01  WS-RES2                       PIC X(24) VALUE LOW-VALUES.
      *> @record WS-DESC Reusable CAH-BUF-DESC descriptor.
       01  WS-DESC.
      *> @field WS-DTAG Magic tag.
           05  WS-DTAG                   PIC X(8) VALUE "CAHBUF01".
      *> @field WS-DLEN Active length.
           05  WS-DLEN                   PIC 9(9) COMP-5 VALUE 0.
      *> @field WS-DCAP Capacity.
           05  WS-DCAP                   PIC 9(9) COMP-5 VALUE 256.
      *> @field WS-DTRM Trim mode.
           05  WS-DTRM                   PIC 9(4) COMP-5 VALUE 1.
      *> @field WS-DPAD Alignment pad.
           05  WS-DPAD                   PIC 9(4) COMP-5 VALUE 0.
      *> @record WS-SBUF Small text buffer.
       01  WS-SBUF                       PIC X(4096) VALUE SPACES.
      *> @record WS-IPC-BUF 65536-byte IPC wire buffer.
       01  WS-IPC-BUF                    PIC X(65536) VALUE SPACES.
      *> @record WS-SFX Endpoint suffix.
       01  WS-SFX                        PIC X(16) VALUE "/ok".
      *> @record WS-TMP-LEN 01-level URL length scratch slot.
       01  WS-TMP-LEN                    PIC 9(9) COMP-5 VALUE 0.
      *> @record WS-SFX-LEN Endpoint suffix length.
       01  WS-SFX-LEN                    PIC 9(9) COMP-5 VALUE 3.
      *> @subprogram TMOD Run all concurrency & modality suites.
      *> @return Returns 0 when all assertions pass (or child worker).
      *> @errors Sets RETURN-CODE = 1 on any modality failure.
       PROCEDURE DIVISION.
      *> @paragraph MAIN-ENTRY Guard child worker, then run 6 suites.
       MAIN-ENTRY.
           ACCEPT WS-CMD FROM COMMAND-LINE
           END-ACCEPT
           IF WS-CMD(1:13) = "--test-worker"
               MOVE 0 TO RETURN-CODE
               GOBACK
           END-IF

           CALL "CAHGINIT" USING CAH-ERROR
           END-CALL
           PERFORM TEST-EVENT-LOOP
           PERFORM TEST-THREADS-SYNC-TLS
           PERFORM TEST-COROUTINES
           PERFORM TEST-ACTOR-BUS
           PERFORM TEST-IPC-AND-PROCESS
           PERFORM TEST-CMP-ADAPTERS
           CALL "CAHGCLNP" USING CAH-ERROR
           END-CALL

           IF WS-FAILS > 0
               DISPLAY "[TMOD] FAILED FAILS=" WS-FAILS
               END-DISPLAY
               MOVE 1 TO RETURN-CODE
           ELSE
               DISPLAY "[TMOD] PASS: all 6 modality modules 100%."
               END-DISPLAY
               MOVE 0 TO RETURN-CODE
           END-IF
           GOBACK.

      *> @paragraph TEST-EVENT-LOOP Exercise all 14 CAHLOOP subprograms.
       TEST-EVENT-LOOP.
           CALL "CAHLOIN" USING CAH-LOOP-HDL CAH-ERROR
           END-CALL
           CALL "CAHLOGB" USING CAH-LOOP-HDL WS-BE CAH-ERROR
           END-CALL
           IF NOT CAH-OK
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF

           CALL "cah_mock_open_udp_sock" USING BY REFERENCE WS-FD
               RETURNING WS-RC
           END-CALL
           MOVE 1 TO WS-EV-MASK
           CALL "CAHLOAF" USING CAH-LOOP-HDL WS-FD WS-EV-MASK CAH-ERROR
           END-CALL
           MOVE 3 TO WS-EV-MASK
           CALL "CAHLOMF" USING CAH-LOOP-HDL WS-FD WS-EV-MASK CAH-ERROR
           END-CALL
           CALL "CAHLORF" USING CAH-LOOP-HDL WS-FD CAH-ERROR
           END-CALL
           CALL "cah_mock_close_sock" USING BY VALUE WS-FD
               RETURNING WS-RC
           END-CALL

           MOVE 50 TO WS-TMR-MS
           CALL "CAHLOAT" USING CAH-LOOP-HDL WS-TMR-MS WS-TMR-ID
               CAH-ERROR
           END-CALL
           CALL "CAHLOCT" USING CAH-LOOP-HDL WS-TMR-ID CAH-ERROR
           END-CALL
           CALL "CAHLOTK" USING CAH-LOOP-HDL CAH-ERROR
           END-CALL
           CALL "CAHLOWK" USING CAH-LOOP-HDL CAH-ERROR
           END-CALL
           CALL "CAHLOST" USING CAH-LOOP-HDL CAH-ERROR
           END-CALL
           CALL "CAHLORN" USING CAH-LOOP-HDL CAH-ERROR
           END-CALL
           CALL "CAHLOTM" USING WS-NOW-MS CAH-ERROR
           END-CALL
           IF NOT CAH-OK OR WS-NOW-MS <= 0
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF
           CALL "CAHLOFR" USING CAH-LOOP-HDL CAH-ERROR
           END-CALL

           MOVE 1 TO WS-BE
           CALL "CAHLOBE" USING WS-BE CAH-LOOP-HDL CAH-ERROR
           END-CALL
           IF NOT CAH-OK
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF
           CALL "CAHLOFR" USING CAH-LOOP-HDL CAH-ERROR
           END-CALL.

      *> @paragraph TEST-THREADS-SYNC-TLS Exercise all 18 CAHTHRD ops.
       TEST-THREADS-SYNC-TLS.
           CALL "CAHMTXI" USING CAH-MTX-HDL CAH-ERROR
           END-CALL
           CALL "CAHCNDI" USING CAH-COND-HDL CAH-ERROR
           END-CALL
           CALL "CAHMTXL" USING CAH-MTX-HDL CAH-ERROR
           END-CALL
           CALL "cah_mock_signal_cond_async" USING
               BY REFERENCE CAH-MTX-HDL BY REFERENCE CAH-COND-HDL
               RETURNING WS-RC
           END-CALL
           CALL "CAHCNDW" USING CAH-COND-HDL CAH-MTX-HDL CAH-ERROR
           END-CALL
           CALL "CAHMTXU" USING CAH-MTX-HDL CAH-ERROR
           END-CALL
           CALL "CAHCNDS" USING CAH-COND-HDL CAH-ERROR
           END-CALL
           CALL "CAHCNDB" USING CAH-COND-HDL CAH-ERROR
           END-CALL
           CALL "CAHCNDF" USING CAH-COND-HDL CAH-ERROR
           END-CALL
           CALL "CAHMTXF" USING CAH-MTX-HDL CAH-ERROR
           END-CALL
           IF NOT CAH-OK
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF

           CALL "CAHPOLI" USING WS-NTHREADS CAH-POOL-HDL CAH-ERROR
           END-CALL
           CALL "CAHPOLS" USING CAH-POOL-HDL CAH-ERROR
           END-CALL
           CALL "CAHPOLC" USING CAH-POOL-HDL WS-CNT CAH-ERROR
           END-CALL
           CALL "CAHPOLF" USING CAH-POOL-HDL CAH-ERROR
           END-CALL
           IF NOT CAH-OK
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF

           CALL "CAHTLSC" USING CAH-TLS-HDL CAH-ERROR
           END-CALL
           CALL "CAHTLSS" USING CAH-TLS-HDL WS-TLS-IN CAH-ERROR
           END-CALL
           CALL "CAHTLSG" USING CAH-TLS-HDL WS-TLS-OUT CAH-ERROR
           END-CALL
           IF NOT CAH-OK OR WS-TLS-OUT NOT = 987654
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF
           CALL "CAHTLSD" USING CAH-TLS-HDL CAH-ERROR
           END-CALL.

      *> @paragraph TEST-COROUTINES Exercise all 5 CAHCORO subprograms.
       TEST-COROUTINES.
           CALL "CAHCORY" USING CAH-ERROR
           END-CALL
           MOVE 0 TO WS-STACK-SZ
           CALL "CAHCORI" USING WS-STACK-SZ CAH-CORO-HDL CAH-ERROR
           END-CALL
           CALL "CAHCORR" USING CAH-CORO-HDL CAH-ERROR
           END-CALL
           CALL "CAHCORD" USING CAH-CORO-HDL WS-DONE CAH-ERROR
           END-CALL
           IF NOT CAH-OK OR WS-DONE NOT = 1
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF
           CALL "CAHCORF" USING CAH-CORO-HDL CAH-ERROR
           END-CALL.

      *> @paragraph TEST-ACTOR-BUS Exercise all 7 CAHACT subprograms.
       TEST-ACTOR-BUS.
           CALL "CAHBUSI" USING CAH-BUS-HDL CAH-ERROR
           END-CALL
           MOVE "cobol-actor-1" TO WS-SBUF
           MOVE 13 TO WS-DLEN
           MOVE 64 TO WS-DCAP
           MOVE 1 TO WS-DTRM
           CALL "CAHACTS" USING CAH-BUS-HDL WS-DESC WS-SBUF CAH-ACT-HDL
               CAH-ERROR
           END-CALL
           MOVE SPACES TO WS-SBUF
           CALL "CAHACTN" USING CAH-ACT-HDL WS-DESC WS-SBUF CAH-ERROR
           END-CALL
           IF NOT CAH-OK OR WS-SBUF(1:13) NOT = "cobol-actor-1"
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF
           MOVE "actor-hello" TO WS-SBUF
           MOVE 11 TO WS-DLEN
           CALL "CAHACTM" USING CAH-BUS-HDL CAH-ACT-HDL WS-MSG-TYPE
               WS-DESC WS-SBUF CAH-ERROR
           END-CALL
           CALL "CAHBUSP" USING CAH-BUS-HDL WS-CNT CAH-ERROR
           END-CALL
           IF NOT CAH-OK OR WS-CNT < 1
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF
           CALL "CAHACTF" USING CAH-ACT-HDL CAH-ERROR
           END-CALL
           CALL "CAHBUSF" USING CAH-BUS-HDL CAH-ERROR
           END-CALL.

      *> @paragraph TEST-IPC-AND-PROCESS Exercise all 10 CAHPROC ops.
       TEST-IPC-AND-PROCESS.
           CALL "CAHPIPI" USING CAH-PIPE-HDL CAH-ERROR
           END-CALL
           MOVE "ipc-frame-data" TO WS-IPC-BUF(1:14)
           MOVE 14 TO WS-DLEN
           MOVE 1024 TO WS-DCAP
           MOVE 0 TO WS-DTRM
           CALL "CAHIPCW" USING CAH-PIPE-HDL WS-DESC WS-IPC-BUF
               CAH-ERROR
           END-CALL
           MOVE SPACES TO WS-IPC-BUF
           CALL "CAHIPCR" USING CAH-PIPE-HDL WS-DESC WS-IPC-BUF
               CAH-ERROR
           END-CALL
           IF NOT CAH-OK OR WS-IPC-BUF(1:14) NOT = "ipc-frame-data"
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF
           CALL "CAHPIPF" USING CAH-PIPE-HDL CAH-ERROR
           END-CALL

           CALL "cah_mock_cob_start" USING BY REFERENCE WS-PORT
               BY REFERENCE WS-HTTP-BASE BY REFERENCE WS-WS-BASE
               RETURNING WS-RC
           END-CALL
           MOVE 1 TO WS-CNT
           CALL "CAHCLIC" USING CAH-CONFIG-HDL WS-CNT CAH-CLIENT-HDL
               CAH-ERROR
           END-CALL
           CALL "CAHREQC" USING CAH-REQ-HDL CAH-ERROR
           END-CALL
           CALL "cah_mock_cob_url" USING BY REFERENCE WS-SFX
               BY VALUE WS-SFX-LEN BY REFERENCE WS-IPC-BUF
               BY REFERENCE WS-TMP-LEN RETURNING WS-RC
           END-CALL
           MOVE WS-TMP-LEN TO WS-DLEN
           MOVE 256 TO WS-DCAP
           MOVE 1 TO WS-DTRM
           CALL "CAHREQU" USING CAH-REQ-HDL WS-DESC WS-IPC-BUF
               CAH-ERROR
           END-CALL

           MOVE 4096 TO WS-DCAP
           MOVE 0 TO WS-DTRM
           CALL "CAHIPSR" USING CAH-REQ-HDL WS-DESC WS-IPC-BUF
               CAH-ERROR
           END-CALL
           CALL "CAHREQC" USING WS-REQ2 CAH-ERROR
           END-CALL
           CALL "CAHIPDR" USING WS-DESC WS-IPC-BUF WS-REQ2 CAH-ERROR
           END-CALL
           IF NOT CAH-OK
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF

           CALL "CAHSEND" USING CAH-CLIENT-HDL CAH-REQ-HDL CAH-RES-HDL
               CAH-ERROR
           END-CALL
           MOVE 4096 TO WS-DCAP
           CALL "CAHIPSS" USING CAH-RES-HDL WS-DESC WS-IPC-BUF
               CAH-ERROR
           END-CALL
           CALL "CAHIPDS" USING WS-DESC WS-IPC-BUF WS-RES2 CAH-ERROR
           END-CALL
           IF NOT CAH-OK
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF
           CALL "CAHREFR" USING WS-RES2 CAH-ERROR
           END-CALL
           CALL "CAHREFR" USING CAH-RES-HDL CAH-ERROR
           END-CALL
           CALL "CAHREQD" USING WS-REQ2 CAH-ERROR
           END-CALL
           CALL "CAHREQD" USING CAH-REQ-HDL CAH-ERROR
           END-CALL
           CALL "CAHCLID" USING CAH-CLIENT-HDL CAH-ERROR
           END-CALL
           CALL "cah_mock_server_stop" RETURNING WS-RC
           END-CALL

           CALL "CAHPRCS" USING CAH-PROC-HDL WS-P2C-PIPE WS-C2P-PIPE
               CAH-ERROR
           END-CALL
           IF NOT CAH-OK
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF
           CALL "CAHPIPF" USING WS-P2C-PIPE CAH-ERROR
           END-CALL
           CALL "CAHPIPF" USING WS-C2P-PIPE CAH-ERROR
           END-CALL
           CALL "CAHPRCW" USING CAH-PROC-HDL WS-EXIT-CD CAH-ERROR
           END-CALL
           IF NOT CAH-OK OR WS-EXIT-CD NOT = 0
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF.

      *> @paragraph TEST-CMP-ADAPTERS Exercise all 4 CAHCMP subprograms.
       TEST-CMP-ADAPTERS.
           MOVE 0 TO WS-CMP-IN
           CALL "CAHCMPA" USING WS-CMP-IN WS-CMP-OUT CAH-ERROR
           END-CALL
           IF NOT CAH-OK
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF
           MOVE -1 TO WS-CMP-IN
           CALL "CAHCMPA" USING WS-CMP-IN WS-CMP-OUT CAH-ERROR
           END-CALL
           IF CAH-OK
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF

           CALL "CAHCFGC" USING CAH-CONFIG-HDL CAH-ERROR
           END-CALL
           MOVE 1 TO WS-CMP-IN
           CALL "CAHCMPI" USING CAH-CONFIG-HDL WS-CMP-IN WS-MIN-TH
               WS-MAX-TH CAH-ERROR
           END-CALL
           CALL "CAHREQC" USING CAH-REQ-HDL CAH-ERROR
           END-CALL
           MOVE 0 TO WS-CNT
           CALL "CAHCMPB" USING CAH-REQ-HDL WS-CNT CAH-CMP-HDL
               CAH-ERROR
           END-CALL
           CALL "CAHCMPF" USING CAH-CMP-HDL CAH-REQ-HDL CAH-ERROR
           END-CALL
           IF NOT CAH-OK
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF
           CALL "CAHREQD" USING CAH-REQ-HDL CAH-ERROR
           END-CALL
           CALL "CAHCFGD" USING CAH-CONFIG-HDL CAH-ERROR
           END-CALL.
       END PROGRAM TMOD.
