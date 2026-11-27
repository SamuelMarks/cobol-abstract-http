      *> @file CAHSEND.cbl
      *> @brief Synchronous middleware and raw HTTP/1.1 send SDK
      *>        subprograms for cobol-abstract-http.
      *> @module CAHSEND
      *> @details Provides CAHSEND (http_client_send middleware) and
      *>          CAHRAWS (direct http_raw_send BSD/Winsock transport).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHSEND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-FORCE-RAW 0 for configured client transport.
       01  WS-FORCE-RAW          PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-RC C return status.
       01  WS-RC                 PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
       COPY "cah-err.cpy".
      *> @subprogram CAHSEND Execute HTTP request via client pipeline.
      *> @param CAH-CLIENT-HDL Live HTTP client handle.
      *> @param CAH-REQ-HDL Configured HTTP request handle.
      *> @param CAH-RES-HDL Output HTTP response handle envelope.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Populates CAH-RES-HDL and CAH-ERR-HTTP-STATUS.
      *> @errors Sets CAH-ERR-IO, CAH-ERR-TIMEOUT, CAH-ERR-CANCELED,
      *>  etc.
       PROCEDURE DIVISION USING CAH-CLIENT-HDL CAH-REQ-HDL CAH-RES-HDL
           CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_send(force_raw=0).
       MAIN-ENTRY.
           CALL "cah_ffi_send" USING
               BY REFERENCE CAH-CLIENT-HDL
               BY REFERENCE CAH-REQ-HDL
               BY VALUE WS-FORCE-RAW
               BY REFERENCE CAH-RES-HDL
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHSEND.

      *> @module CAHRAWS
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHRAWS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-FORCE-RAW 1 to force raw socket HTTP/1.1 backend.
       01  WS-FORCE-RAW          PIC S9(9) COMP-5 VALUE 1.
      *> @record WS-RC C return status.
       01  WS-RC                 PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
       COPY "cah-err.cpy".
      *> @subprogram CAHRAWS Execute request via raw HTTP/1.1 sockets.
      *> @param CAH-CLIENT-HDL Live HTTP client handle (for config).
      *> @param CAH-REQ-HDL Configured HTTP request handle.
      *> @param CAH-RES-HDL Output HTTP response handle envelope.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Populates CAH-RES-HDL from raw socket exchange.
      *> @errors Sets CAH-ERR-CONNREFUSED, CAH-ERR-TIMEOUT, or IO.
       PROCEDURE DIVISION USING CAH-CLIENT-HDL CAH-REQ-HDL CAH-RES-HDL
           CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_send(force_raw=1).
       MAIN-ENTRY.
           CALL "cah_ffi_send" USING
               BY REFERENCE CAH-CLIENT-HDL
               BY REFERENCE CAH-REQ-HDL
               BY VALUE WS-FORCE-RAW
               BY REFERENCE CAH-RES-HDL
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHRAWS.
