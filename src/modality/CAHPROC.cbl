      *> @file CAHPROC.cbl
      *> @brief Child Process Spawning, IPC Pipes, and HTTP Request/
      *>        Response IPC Serialization SDK subprograms.
      *> @module CAHPROC
      *> @details Provides CAHPIPI, CAHPIPF, CAHIPCW, CAHIPCR, CAHIPSR,
      *>          CAHIPDR, CAHIPSS, CAHIPDS, CAHPRCS, and CAHPRCW.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHPIPI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-GRP Modality group 5 (Process/IPC).
       01  WS-GRP                PIC S9(9) COMP-5 VALUE 5.
      *> @record WS-OP Op 1 (ipc_pipe_init).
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
      *> @subprogram CAHPIPI Initialize CAH-PIPE-HDL IPC pipe pair.
      *> @param CAH-PIPE-HDL Output IPC pipe handle envelope.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Creates OS anonymous pipe pair.
      *> @errors Sets CAH-ERR-SYSCALL or CAH-ERR-NOMEM on failure.
       PROCEDURE DIVISION USING CAH-PIPE-HDL CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_modality_op(5, 1).
       MAIN-ENTRY.
           CALL "cah_ffi_modality_op" USING
               BY VALUE WS-GRP
               BY VALUE WS-OP
               BY REFERENCE CAH-PIPE-HDL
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
       END PROGRAM CAHPIPI.

      *> @module CAHPIPF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHPIPF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-GRP Modality group 5 (Process/IPC).
       01  WS-GRP                PIC S9(9) COMP-5 VALUE 5.
      *> @record WS-OP Op 2 (ipc_pipe_free).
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
      *> @subprogram CAHPIPF Close and unregister CAH-PIPE-HDL.
      *> @param CAH-PIPE-HDL IPC pipe handle to close.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Closes pipe endpoints and bumps slot generation.
      *> @errors Sets CAH-ERR-STALE-GEN on double-free.
       PROCEDURE DIVISION USING CAH-PIPE-HDL CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_modality_op(5, 2).
       MAIN-ENTRY.
           CALL "cah_ffi_modality_op" USING
               BY VALUE WS-GRP
               BY VALUE WS-OP
               BY REFERENCE CAH-PIPE-HDL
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
       END PROGRAM CAHPIPF.

      *> @module CAHIPCW
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHIPCW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-GRP Modality group 5 (Process/IPC).
       01  WS-GRP                PIC S9(9) COMP-5 VALUE 5.
      *> @record WS-OP Op 3 (ipc_write_msg).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 3.
      *> @record WS-I64 Dummy i64.
       01  WS-I64                PIC S9(18) COMP-5 VALUE 0.
      *> @record WS-I32 Dummy i32.
       01  WS-I32                PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-RC Return status.
       01  WS-RC                 PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-BUF Framed IPC message bytes to write.
       01  LS-BUF                        PIC X(65536).
       COPY "cah-err.cpy".
      *> @subprogram CAHIPCW Write length-framed message to IPC pipe.
      *> @param CAH-PIPE-HDL Target IPC pipe handle.
      *> @param CAH-BUF-DESC Message CAH-BUF-DESC.
      *> @param LS-BUF Message byte buffer.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Writes 32-bit length header + exact payload bytes.
      *> @errors Sets CAH-ERR-IO or CAH-ERR-BAD-TAG on failure.
       PROCEDURE DIVISION USING CAH-PIPE-HDL CAH-BUF-DESC LS-BUF
           CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_modality_op(5, 3).
       MAIN-ENTRY.
           CALL "cah_ffi_modality_op" USING
               BY VALUE WS-GRP
               BY VALUE WS-OP
               BY REFERENCE CAH-PIPE-HDL
               BY VALUE 0
               BY VALUE 0
               BY REFERENCE WS-I64
               BY REFERENCE WS-I32
               BY REFERENCE CAH-BUF-DESC
               BY REFERENCE LS-BUF
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHIPCW.

      *> @module CAHIPCR
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHIPCR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-GRP Modality group 5 (Process/IPC).
       01  WS-GRP                PIC S9(9) COMP-5 VALUE 5.
      *> @record WS-OP Op 4 (ipc_read_msg).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 4.
      *> @record WS-I64 Dummy i64.
       01  WS-I64                PIC S9(18) COMP-5 VALUE 0.
      *> @record WS-I32 Dummy i32.
       01  WS-I32                PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-RC Return status.
       01  WS-RC                 PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-OUT-BUF Destination buffer for IPC message bytes.
       01  LS-OUT-BUF                    PIC X(65536).
       COPY "cah-err.cpy".
      *> @subprogram CAHIPCR Read length-framed message from IPC pipe.
      *> @param CAH-PIPE-HDL Source IPC pipe handle.
      *> @param CAH-BUF-DESC Output message CAH-BUF-DESC.
      *> @param LS-OUT-BUF Output message byte buffer.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Reads framed payload into LS-OUT-BUF.
      *> @errors Sets CAH-ERR-IO or CAH-ERR-BUF-TRUNCATED on overflow.
       PROCEDURE DIVISION USING CAH-PIPE-HDL CAH-BUF-DESC LS-OUT-BUF
           CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_modality_op(5, 4).
       MAIN-ENTRY.
           CALL "cah_ffi_modality_op" USING
               BY VALUE WS-GRP
               BY VALUE WS-OP
               BY REFERENCE CAH-PIPE-HDL
               BY VALUE 0
               BY VALUE 0
               BY REFERENCE WS-I64
               BY REFERENCE WS-I32
               BY REFERENCE CAH-BUF-DESC
               BY REFERENCE LS-OUT-BUF
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHIPCR.

      *> @module CAHIPSR
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHIPSR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-GRP Modality group 5 (Process/IPC).
       01  WS-GRP                PIC S9(9) COMP-5 VALUE 5.
      *> @record WS-OP Op 5 (ipc_serialize_request).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 5.
      *> @record WS-I64 Dummy i64.
       01  WS-I64                PIC S9(18) COMP-5 VALUE 0.
      *> @record WS-I32 Dummy i32.
       01  WS-I32                PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-RC Return status.
       01  WS-RC                 PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-OUT-BUF Serialized request byte buffer.
       01  LS-OUT-BUF                    PIC X(65536).
       COPY "cah-err.cpy".
      *> @subprogram CAHIPSR Serialize CAH-REQ-HDL into IPC wire bytes.
      *> @param CAH-REQ-HDL Source HTTP request handle.
      *> @param CAH-BUF-DESC Output serialized CAH-BUF-DESC.
      *> @param LS-OUT-BUF Output serialized byte buffer.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Copies serialized request and frees C heap buffer.
      *> @errors Sets CAH-ERR-BUF-TRUNCATED or CAH-ERR-NOMEM.
       PROCEDURE DIVISION USING CAH-REQ-HDL CAH-BUF-DESC LS-OUT-BUF
           CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_modality_op(5, 5).
       MAIN-ENTRY.
           CALL "cah_ffi_modality_op" USING
               BY VALUE WS-GRP
               BY VALUE WS-OP
               BY REFERENCE CAH-REQ-HDL
               BY VALUE 0
               BY VALUE 0
               BY REFERENCE WS-I64
               BY REFERENCE WS-I32
               BY REFERENCE CAH-BUF-DESC
               BY REFERENCE LS-OUT-BUF
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHIPSR.

      *> @module CAHIPDR
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHIPDR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-GRP Modality group 5 (Process/IPC).
       01  WS-GRP                PIC S9(9) COMP-5 VALUE 5.
      *> @record WS-OP Op 6 (ipc_deserialize_request).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 6.
      *> @record WS-I64 Dummy i64.
       01  WS-I64                PIC S9(18) COMP-5 VALUE 0.
      *> @record WS-I32 Dummy i32.
       01  WS-I32                PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-RC Return status.
       01  WS-RC                 PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-IN-BUF Serialized request byte buffer.
       01  LS-IN-BUF                     PIC X(65536).
       COPY "cah-err.cpy".
      *> @subprogram CAHIPDR Deserialize IPC wire bytes into
      *>  CAH-REQ-HDL.
      *> @param CAH-BUF-DESC Input serialized CAH-BUF-DESC.
      *> @param LS-IN-BUF Serialized request byte buffer.
      *> @param CAH-REQ-HDL Target HTTP request handle to populate.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Populates CAH-REQ-HDL from IPC wire payload.
      *> @errors Sets CAH-ERR-INVAL or CAH-ERR-NOMEM on malformed data.
       PROCEDURE DIVISION USING CAH-BUF-DESC LS-IN-BUF CAH-REQ-HDL
           CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_modality_op(5, 6).
       MAIN-ENTRY.
           CALL "cah_ffi_modality_op" USING
               BY VALUE WS-GRP
               BY VALUE WS-OP
               BY REFERENCE CAH-REQ-HDL
               BY VALUE 0
               BY VALUE 0
               BY REFERENCE WS-I64
               BY REFERENCE WS-I32
               BY REFERENCE CAH-BUF-DESC
               BY REFERENCE LS-IN-BUF
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHIPDR.

      *> @module CAHIPSS
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHIPSS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-GRP Modality group 5 (Process/IPC).
       01  WS-GRP                PIC S9(9) COMP-5 VALUE 5.
      *> @record WS-OP Op 7 (ipc_serialize_response).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 7.
      *> @record WS-I64 Dummy i64.
       01  WS-I64                PIC S9(18) COMP-5 VALUE 0.
      *> @record WS-I32 Dummy i32.
       01  WS-I32                PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-RC Return status.
       01  WS-RC                 PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-OUT-BUF Serialized response byte buffer.
       01  LS-OUT-BUF                    PIC X(65536).
       COPY "cah-err.cpy".
      *> @subprogram CAHIPSS Serialize CAH-RES-HDL into IPC wire bytes.
      *> @param CAH-RES-HDL Source HTTP response handle.
      *> @param CAH-BUF-DESC Output serialized CAH-BUF-DESC.
      *> @param LS-OUT-BUF Output serialized byte buffer.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Copies serialized response and frees C heap buffer.
      *> @errors Sets CAH-ERR-BUF-TRUNCATED or CAH-ERR-NOMEM.
       PROCEDURE DIVISION USING CAH-RES-HDL CAH-BUF-DESC LS-OUT-BUF
           CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_modality_op(5, 7).
       MAIN-ENTRY.
           CALL "cah_ffi_modality_op" USING
               BY VALUE WS-GRP
               BY VALUE WS-OP
               BY REFERENCE CAH-RES-HDL
               BY VALUE 0
               BY VALUE 0
               BY REFERENCE WS-I64
               BY REFERENCE WS-I32
               BY REFERENCE CAH-BUF-DESC
               BY REFERENCE LS-OUT-BUF
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHIPSS.

      *> @module CAHIPDS
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHIPDS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-GRP Modality group 5 (Process/IPC).
       01  WS-GRP                PIC S9(9) COMP-5 VALUE 5.
      *> @record WS-OP Op 8 (ipc_deserialize_response).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 8.
      *> @record WS-I64 Dummy i64.
       01  WS-I64                PIC S9(18) COMP-5 VALUE 0.
      *> @record WS-I32 Dummy i32.
       01  WS-I32                PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-RC Return status.
       01  WS-RC                 PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-IN-BUF Serialized response byte buffer.
       01  LS-IN-BUF                     PIC X(65536).
       COPY "cah-err.cpy".
      *> @subprogram CAHIPDS Deserialize IPC wire bytes to CAH-RES-HDL.
      *> @param CAH-BUF-DESC Input serialized CAH-BUF-DESC.
      *> @param LS-IN-BUF Serialized response byte buffer.
      *> @param CAH-RES-HDL Output HTTP response handle envelope.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Allocates and registers deserialized CAH-RES-HDL.
      *> @errors Sets CAH-ERR-INVAL or CAH-ERR-NOMEM on malformed data.
       PROCEDURE DIVISION USING CAH-BUF-DESC LS-IN-BUF CAH-RES-HDL
           CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_modality_op(5, 8).
       MAIN-ENTRY.
           CALL "cah_ffi_modality_op" USING
               BY VALUE WS-GRP
               BY VALUE WS-OP
               BY REFERENCE CAH-RES-HDL
               BY VALUE 0
               BY VALUE 0
               BY REFERENCE WS-I64
               BY REFERENCE WS-I32
               BY REFERENCE CAH-BUF-DESC
               BY REFERENCE LS-IN-BUF
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHIPDS.

      *> @module CAHPRCS
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHPRCS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-GRP Modality group 5 (Process/IPC).
       01  WS-GRP                PIC S9(9) COMP-5 VALUE 5.
      *> @record WS-OP Op 9 (process_spawn).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 9.
      *> @record WS-I64 Dummy i64.
       01  WS-I64                PIC S9(18) COMP-5 VALUE 0.
      *> @record WS-I32 Dummy i32.
       01  WS-I32                PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-RC Return status.
       01  WS-RC                 PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-P2C-PIPE Output parent-to-child CAH-PIPE-HDL.
       01  LS-P2C-PIPE                   PIC X(24).
      *> @record LS-C2P-PIPE Output child-to-parent CAH-PIPE-HDL.
       01  LS-C2P-PIPE                   PIC X(24).
       COPY "cah-err.cpy".
      *> @subprogram CAHPRCS Spawn child worker process + IPC pipes.
      *> @param CAH-PROC-HDL Output process handle envelope.
      *> @param LS-P2C-PIPE Output parent-to-child pipe handle.
      *> @param LS-C2P-PIPE Output child-to-parent pipe handle.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Spawns worker process and registers duplex pipes.
      *> @errors Sets CAH-ERR-SYSCALL or CAH-ERR-NOMEM on failure.
       PROCEDURE DIVISION USING CAH-PROC-HDL LS-P2C-PIPE LS-C2P-PIPE
           CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_modality_op(5, 9).
       MAIN-ENTRY.
           CALL "cah_ffi_modality_op" USING
               BY VALUE WS-GRP
               BY VALUE WS-OP
               BY REFERENCE CAH-PROC-HDL
               BY REFERENCE LS-P2C-PIPE
               BY REFERENCE LS-C2P-PIPE
               BY REFERENCE WS-I64
               BY REFERENCE WS-I32
               BY VALUE 0
               BY VALUE 0
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHPRCS.

      *> @module CAHPRCW
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHPRCW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-GRP Modality group 5 (Process/IPC).
       01  WS-GRP                PIC S9(9) COMP-5 VALUE 5.
      *> @record WS-OP Op 10 (process_wait_and_free).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 10.
      *> @record WS-I64 Dummy i64.
       01  WS-I64                PIC S9(18) COMP-5 VALUE 0.
      *> @record WS-RC Return status.
       01  WS-RC                 PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-EXIT-CODE Receives child process exit status.
       01  LS-EXIT-CODE                  PIC S9(9) COMP-5.
       COPY "cah-err.cpy".
      *> @subprogram CAHPRCW Wait for child process and free handle.
      *> @param CAH-PROC-HDL Process handle to wait on.
      *> @param LS-EXIT-CODE Receives child exit status code.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Reaps child process and bumps slot generation.
      *> @errors Sets CAH-ERR-STALE-GEN or CAH-ERR-SYSCALL.
       PROCEDURE DIVISION USING CAH-PROC-HDL LS-EXIT-CODE CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_modality_op(5, 10).
       MAIN-ENTRY.
           CALL "cah_ffi_modality_op" USING
               BY VALUE WS-GRP
               BY VALUE WS-OP
               BY REFERENCE CAH-PROC-HDL
               BY VALUE 0
               BY VALUE 0
               BY REFERENCE WS-I64
               BY REFERENCE LS-EXIT-CODE
               BY VALUE 0
               BY VALUE 0
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHPRCW.
