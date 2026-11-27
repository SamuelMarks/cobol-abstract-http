      *> @file CAHACT.cbl
      *> @brief Actor Model and Message Passing Bus SDK subprograms.
      *> @module CAHACT
      *> @details Provides CAHBUSI, CAHBUSP, CAHACTS, CAHACTM, CAHACTN,
      *>          CAHACTF, and CAHBUSF wrapping AbstractHttpMessageBus.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHBUSI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-GRP Modality group 4 (Actor/Bus).
       01  WS-GRP                PIC S9(9) COMP-5 VALUE 4.
      *> @record WS-OP Op 1 (message_bus_init).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 1.
      *> @record WS-I64 Dummy i64.
       01  WS-I64                PIC S9(18) COMP-5 VALUE 0.
      *> @record WS-I32 Dummy i32.
       01  WS-I32                PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-RC Return status.
       01  WS-RC                 PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
       COPY "cah-err.cpy".
      *> @subprogram CAHBUSI Initialize CAH-BUS-HDL message bus.
      *> @param CAH-BUS-HDL Output message bus handle envelope.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Allocates and registers actor message bus.
      *> @errors Sets CAH-ERR-NOMEM on allocation failure.
       PROCEDURE DIVISION USING CAH-BUS-HDL CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_modality_op(4, 1).
       MAIN-ENTRY.
           CALL "cah_ffi_modality_op" USING
               BY VALUE WS-GRP
               BY VALUE WS-OP
               BY REFERENCE CAH-BUS-HDL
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
       END PROGRAM CAHBUSI.

      *> @module CAHBUSP
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHBUSP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-GRP Modality group 4 (Actor/Bus).
       01  WS-GRP                PIC S9(9) COMP-5 VALUE 4.
      *> @record WS-OP Op 2 (message_bus_process).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 2.
      *> @record WS-I64 Dummy i64.
       01  WS-I64                PIC S9(18) COMP-5 VALUE 0.
      *> @record WS-RC Return status.
       01  WS-RC                 PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-PROCESSED Receives count of processed messages.
       01  LS-PROCESSED                  PIC S9(9) COMP-5.
       COPY "cah-err.cpy".
      *> @subprogram CAHBUSP Drain and dispatch queued actor messages.
      *> @param CAH-BUS-HDL Target message bus handle.
      *> @param LS-PROCESSED Receives number of dispatched messages.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Invokes actor handlers and sets LS-PROCESSED.
      *> @errors Sets CAH-ERR-BAD-TAG or handler error on failure.
       PROCEDURE DIVISION USING CAH-BUS-HDL LS-PROCESSED CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_modality_op(4, 2).
       MAIN-ENTRY.
           CALL "cah_ffi_modality_op" USING
               BY VALUE WS-GRP
               BY VALUE WS-OP
               BY REFERENCE CAH-BUS-HDL
               BY VALUE 0
               BY VALUE 0
               BY REFERENCE WS-I64
               BY REFERENCE LS-PROCESSED
               BY VALUE 0
               BY VALUE 0
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHBUSP.

      *> @module CAHACTS
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHACTS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-GRP Modality group 4 (Actor/Bus).
       01  WS-GRP                PIC S9(9) COMP-5 VALUE 4.
      *> @record WS-OP Op 3 (actor_spawn).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 3.
      *> @record WS-I64 Dummy i64.
       01  WS-I64                PIC S9(18) COMP-5 VALUE 0.
      *> @record WS-I32 Dummy i32.
       01  WS-I32                PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-RC Return status.
       01  WS-RC                 PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-NAME-BUF Human-readable actor name buffer.
       01  LS-NAME-BUF                   PIC X(256).
       COPY "cah-err.cpy".
      *> @subprogram CAHACTS Spawn named CAH-ACT-HDL actor on bus.
      *> @param CAH-BUS-HDL Owning message bus handle.
      *> @param CAH-BUF-DESC Actor name CAH-BUF-DESC.
      *> @param LS-NAME-BUF Actor name text buffer.
      *> @param CAH-ACT-HDL Output actor handle envelope.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Spawns actor pushing CAH_EV_ACTOR_MSG on mail arrival.
      *> @errors Sets CAH-ERR-BAD-TAG, CAH-ERR-INVAL, or CAH-ERR-NOMEM.
       PROCEDURE DIVISION USING CAH-BUS-HDL CAH-BUF-DESC LS-NAME-BUF
           CAH-ACT-HDL CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_modality_op(4, 3).
       MAIN-ENTRY.
           CALL "cah_ffi_modality_op" USING
               BY VALUE WS-GRP
               BY VALUE WS-OP
               BY REFERENCE CAH-BUS-HDL
               BY REFERENCE CAH-ACT-HDL
               BY VALUE 0
               BY REFERENCE WS-I64
               BY REFERENCE WS-I32
               BY REFERENCE CAH-BUF-DESC
               BY REFERENCE LS-NAME-BUF
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHACTS.

      *> @module CAHACTM
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHACTM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-GRP Modality group 4 (Actor/Bus).
       01  WS-GRP                PIC S9(9) COMP-5 VALUE 4.
      *> @record WS-OP Op 4 (actor_send).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 4.
      *> @record WS-I64 Dummy i64.
       01  WS-I64                PIC S9(18) COMP-5 VALUE 0.
      *> @record WS-RC Return status.
       01  WS-RC                 PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-MSG-TYPE Message type integer (e.g. 1000=CUSTOM).
       01  LS-MSG-TYPE                   PIC S9(9) COMP-5.
      *> @record LS-MSG-BUF Message payload text buffer.
       01  LS-MSG-BUF                    PIC X(4096).
       COPY "cah-err.cpy".
      *> @subprogram CAHACTM Send message to CAH-ACT-HDL via bus.
      *> @param CAH-BUS-HDL Owning message bus handle.
      *> @param CAH-ACT-HDL Receiver actor handle.
      *> @param LS-MSG-TYPE Message discriminator type code.
      *> @param CAH-BUF-DESC Payload CAH-BUF-DESC.
      *> @param LS-MSG-BUF Payload character buffer.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Enqueues message onto CAH-BUS-HDL for CAH-ACT-HDL.
      *> @errors Sets CAH-ERR-BAD-TAG or CAH-ERR-NOMEM on failure.
       PROCEDURE DIVISION USING CAH-BUS-HDL CAH-ACT-HDL LS-MSG-TYPE
           CAH-BUF-DESC LS-MSG-BUF CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_modality_op(4, 4).
       MAIN-ENTRY.
           CALL "cah_ffi_modality_op" USING
               BY VALUE WS-GRP
               BY VALUE WS-OP
               BY REFERENCE CAH-BUS-HDL
               BY REFERENCE CAH-ACT-HDL
               BY VALUE 0
               BY REFERENCE WS-I64
               BY REFERENCE LS-MSG-TYPE
               BY REFERENCE CAH-BUF-DESC
               BY REFERENCE LS-MSG-BUF
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHACTM.

      *> @module CAHACTN
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHACTN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-GRP Modality group 4 (Actor/Bus).
       01  WS-GRP                PIC S9(9) COMP-5 VALUE 4.
      *> @record WS-OP Op 5 (actor_get_name).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 5.
      *> @record WS-I64 Dummy i64.
       01  WS-I64                PIC S9(18) COMP-5 VALUE 0.
      *> @record WS-I32 Dummy i32.
       01  WS-I32                PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-RC Return status.
       01  WS-RC                 PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-OUT-NAME Output actor name buffer.
       01  LS-OUT-NAME                   PIC X(256).
       COPY "cah-err.cpy".
      *> @subprogram CAHACTN Retrieve name of CAH-ACT-HDL actor.
      *> @param CAH-ACT-HDL Target actor handle.
      *> @param CAH-BUF-DESC Output name CAH-BUF-DESC.
      *> @param LS-OUT-NAME Output name text buffer.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Copies actor name into LS-OUT-NAME.
      *> @errors Sets CAH-ERR-BAD-TAG or CAH-ERR-BUF-TRUNCATED.
       PROCEDURE DIVISION USING CAH-ACT-HDL CAH-BUF-DESC LS-OUT-NAME
           CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_modality_op(4, 5).
       MAIN-ENTRY.
           CALL "cah_ffi_modality_op" USING
               BY VALUE WS-GRP
               BY VALUE WS-OP
               BY REFERENCE CAH-ACT-HDL
               BY VALUE 0
               BY VALUE 0
               BY REFERENCE WS-I64
               BY REFERENCE WS-I32
               BY REFERENCE CAH-BUF-DESC
               BY REFERENCE LS-OUT-NAME
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHACTN.

      *> @module CAHACTF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHACTF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-GRP Modality group 4 (Actor/Bus).
       01  WS-GRP                PIC S9(9) COMP-5 VALUE 4.
      *> @record WS-OP Op 6 (actor_detach_wrap).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 6.
      *> @record WS-I64 Dummy i64.
       01  WS-I64                PIC S9(18) COMP-5 VALUE 0.
      *> @record WS-I32 Dummy i32.
       01  WS-I32                PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-RC Return status.
       01  WS-RC                 PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
       COPY "cah-err.cpy".
      *> @subprogram CAHACTF Unregister CAH-ACT-HDL wrapper slot.
      *> @param CAH-ACT-HDL Actor handle to unregister.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Releases actor wrapper and bumps slot generation.
      *> @errors Sets CAH-ERR-STALE-GEN on double-free.
       PROCEDURE DIVISION USING CAH-ACT-HDL CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_modality_op(4, 6).
       MAIN-ENTRY.
           CALL "cah_ffi_modality_op" USING
               BY VALUE WS-GRP
               BY VALUE WS-OP
               BY REFERENCE CAH-ACT-HDL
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
       END PROGRAM CAHACTF.

      *> @module CAHBUSF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHBUSF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-GRP Modality group 4 (Actor/Bus).
       01  WS-GRP                PIC S9(9) COMP-5 VALUE 4.
      *> @record WS-OP Op 7 (message_bus_free).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 7.
      *> @record WS-I64 Dummy i64.
       01  WS-I64                PIC S9(18) COMP-5 VALUE 0.
      *> @record WS-I32 Dummy i32.
       01  WS-I32                PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-RC Return status.
       01  WS-RC                 PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
       COPY "cah-err.cpy".
      *> @subprogram CAHBUSF Destroy and unregister CAH-BUS-HDL.
      *> @param CAH-BUS-HDL Message bus handle to destroy.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Releases bus/actors and bumps slot generation.
      *> @errors Sets CAH-ERR-STALE-GEN on double-free.
       PROCEDURE DIVISION USING CAH-BUS-HDL CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_modality_op(4, 7).
       MAIN-ENTRY.
           CALL "cah_ffi_modality_op" USING
               BY VALUE WS-GRP
               BY VALUE WS-OP
               BY REFERENCE CAH-BUS-HDL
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
       END PROGRAM CAHBUSF.
