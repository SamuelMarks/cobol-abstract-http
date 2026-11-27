      *> @file CAHCMP.cbl
      *> @brief c-multiplatform (CMP) Execution Modality & UI Progress
      *>        Adapter SDK subprograms for cobol-abstract-http.
      *> @module CAHCMP
      *> @details Provides CAHCMPA (cmp_http_modality_adapter),
      *>          CAHCMPI (cmp_http_inject_config), CAHCMPB
      *>          (cmp_http_bind_request), and CAHCMPF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHCMPA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-GRP Modality group 6 (CMP).
       01  WS-GRP                PIC S9(9) COMP-5 VALUE 6.
      *> @record WS-OP Op 1 (cmp_http_modality_adapter).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 1.
      *> @record WS-OUT64 64-bit output ExecutionModality.
       01  WS-OUT64              PIC S9(18) COMP-5 VALUE 0.
      *> @record WS-RC Return status.
       01  WS-RC                 PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
      *> @record LS-CMP-MOD CmpModality enum (0=SYNC_SINGLE..5=ACTOR).
       01  LS-CMP-MOD                    PIC S9(9) COMP-5.
      *> @record LS-OUT-MOD Receives mapped ExecutionModality value.
       01  LS-OUT-MOD                    PIC S9(9) COMP-5.
       COPY "cah-err.cpy".
      *> @subprogram CAHCMPA Convert CmpModality to ExecutionModality.
      *> @param LS-CMP-MOD Input CmpModality enum value (0..5).
      *> @param LS-OUT-MOD Output ExecutionModality enum value.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Maps CMP paradigm onto c-abstract-http modality.
      *> @errors Sets CAH-ERR-INVAL if LS-CMP-MOD is out of range.
       PROCEDURE DIVISION USING LS-CMP-MOD LS-OUT-MOD CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_modality_op(6, 1).
       MAIN-ENTRY.
           CALL "cah_ffi_modality_op" USING
               BY VALUE WS-GRP
               BY VALUE WS-OP
               BY VALUE 0
               BY VALUE 0
               BY VALUE 0
               BY REFERENCE WS-OUT64
               BY REFERENCE LS-CMP-MOD
               BY VALUE 0
               BY VALUE 0
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           IF WS-RC = 0
               COMPUTE LS-OUT-MOD = WS-OUT64
               END-COMPUTE
           END-IF
           GOBACK.
       END PROGRAM CAHCMPA.

      *> @module CAHCMPI
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHCMPI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-GRP Modality group 6 (CMP).
       01  WS-GRP                PIC S9(9) COMP-5 VALUE 6.
      *> @record WS-OP Op 2 (cmp_http_inject_config).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 2.
      *> @record WS-PACKED Packed (max_threads << 16) | min_threads.
       01  WS-PACKED             PIC S9(18) COMP-5 VALUE 0.
      *> @record WS-RC Return status.
       01  WS-RC                 PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-CMP-MOD CmpModality enum value (0..5).
       01  LS-CMP-MOD                    PIC S9(9) COMP-5.
      *> @record LS-MIN-THREADS Minimum pool threads.
       01  LS-MIN-THREADS                PIC 9(4) COMP-5.
      *> @record LS-MAX-THREADS Maximum pool threads.
       01  LS-MAX-THREADS                PIC 9(4) COMP-5.
       COPY "cah-err.cpy".
      *> @subprogram CAHCMPI Inject CMP app settings into
      *>  CAH-CONFIG-HDL.
      *> @param CAH-CONFIG-HDL Target HTTP configuration handle.
      *> @param LS-CMP-MOD CmpModality enum value (0..5).
      *> @param LS-MIN-THREADS Minimum worker threads.
      *> @param LS-MAX-THREADS Maximum worker threads.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Applies CMP modality and thread bounds onto config.
      *> @errors Sets CAH-ERR-INVAL or CAH-ERR-BAD-TAG on failure.
       PROCEDURE DIVISION USING CAH-CONFIG-HDL LS-CMP-MOD
           LS-MIN-THREADS LS-MAX-THREADS CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_modality_op(6, 2).
       MAIN-ENTRY.
           COMPUTE WS-PACKED =
               (LS-MAX-THREADS * 65536) + LS-MIN-THREADS
           END-COMPUTE
           CALL "cah_ffi_modality_op" USING
               BY VALUE WS-GRP
               BY VALUE WS-OP
               BY REFERENCE CAH-CONFIG-HDL
               BY VALUE 0
               BY VALUE 0
               BY REFERENCE WS-PACKED
               BY REFERENCE LS-CMP-MOD
               BY VALUE 0
               BY VALUE 0
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHCMPI.

      *> @module CAHCMPB
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHCMPB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-GRP Modality group 6 (CMP).
       01  WS-GRP                PIC S9(9) COMP-5 VALUE 6.
      *> @record WS-OP Op 3 (cmp_http_bind_request).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 3.
      *> @record WS-I64 Dummy i64.
       01  WS-I64                PIC S9(18) COMP-5 VALUE 0.
      *> @record WS-RC Return status.
       01  WS-RC                 PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-CANCEL-REQ Initial cancel_requested flag (0 or 1).
       01  LS-CANCEL-REQ                 PIC S9(9) COMP-5.
       COPY "cah-err.cpy".
      *> @subprogram CAHCMPB Bind CmpProgressBinding onto CAH-REQ-HDL.
      *> @param CAH-REQ-HDL Target HTTP request handle.
      *> @param LS-CANCEL-REQ Non-zero to request immediate UI cancel.
      *> @param CAH-CMP-HDL Output CMP progress binding handle.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Attaches CMP progress/cancel hook onto CAH-REQ-HDL.
      *> @errors Sets CAH-ERR-BAD-TAG or CAH-ERR-NOMEM on failure.
       PROCEDURE DIVISION USING CAH-REQ-HDL LS-CANCEL-REQ CAH-CMP-HDL
           CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_modality_op(6, 3).
       MAIN-ENTRY.
           CALL "cah_ffi_modality_op" USING
               BY VALUE WS-GRP
               BY VALUE WS-OP
               BY REFERENCE CAH-CMP-HDL
               BY REFERENCE CAH-REQ-HDL
               BY VALUE 0
               BY REFERENCE WS-I64
               BY REFERENCE LS-CANCEL-REQ
               BY VALUE 0
               BY VALUE 0
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHCMPB.

      *> @module CAHCMPF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHCMPF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-GRP Modality group 6 (CMP).
       01  WS-GRP                PIC S9(9) COMP-5 VALUE 6.
      *> @record WS-OP Op 4 (cmp_free).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 4.
      *> @record WS-I64 Dummy i64.
       01  WS-I64                PIC S9(18) COMP-5 VALUE 0.
      *> @record WS-I32 Dummy i32.
       01  WS-I32                PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-RC Return status.
       01  WS-RC                 PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
       COPY "cah-err.cpy".
      *> @subprogram CAHCMPF Detach and destroy CAH-CMP-HDL binding.
      *> @param CAH-CMP-HDL CMP binding handle to release.
      *> @param CAH-REQ-HDL Optional request handle to unbind (or 0).
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Detaches CMP hook, frees binding, and bumps gen.
      *> @errors Sets CAH-ERR-STALE-GEN on double-free.
       PROCEDURE DIVISION USING CAH-CMP-HDL CAH-REQ-HDL CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_modality_op(6, 4).
       MAIN-ENTRY.
           CALL "cah_ffi_modality_op" USING
               BY VALUE WS-GRP
               BY VALUE WS-OP
               BY REFERENCE CAH-CMP-HDL
               BY REFERENCE CAH-REQ-HDL
               BY VALUE 0
               BY REFERENCE WS-I64
               BY REFERENCE WS-I32
               BY VALUE 0
               BY VALUE 0
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHCMPF.
