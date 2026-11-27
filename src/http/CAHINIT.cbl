      *> @file CAHINIT.cbl
      *> @brief Global transport, configuration, and HTTP client
      *>        lifecycle SDK subprograms for cobol-abstract-http.
      *> @module CAHINIT
      *> @details Provides CAHGINIT, CAHGCLNP, CAHCFGC, CAHCFGD,
      *>          CAHCFGTO, CAHCFGTL, CAHCFGPR, CAHCFGRT, CAHCLIC,
      *>          CAHCLIB, and CAHCLID returning unified CAH-ERROR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHGINIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-RC C bridge call status code.
       01  WS-RC                         PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-err.cpy".
      *> @subprogram CAHGINIT Initialize global HTTP transport layer.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Populates CAH-OK on success.
      *> @errors Sets CAH-ERR-NOMEM or CAH-ERR-IO on backend failure.
       PROCEDURE DIVISION USING CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_global_init.
       MAIN-ENTRY.
           CALL "cah_ffi_global_init" USING BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHGINIT.

      *> @module CAHGCLNP
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHGCLNP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-RC C bridge call status code.
       01  WS-RC                         PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-err.cpy".
      *> @subprogram CAHGCLNP Clean up global HTTP transport layer.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Populates CAH-OK on success.
      *> @errors Sets CAH-ERR-IO on backend teardown failure.
       PROCEDURE DIVISION USING CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_global_cleanup.
       MAIN-ENTRY.
           CALL "cah_ffi_global_cleanup" USING BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHGCLNP.

      *> @module CAHCFGC
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHCFGC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-RC C bridge call status code.
       01  WS-RC                         PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
       COPY "cah-err.cpy".
      *> @subprogram CAHCFGC Create and register a CAH-CONFIG-HDL.
      *> @param CAH-CONFIG-HDL Output configuration handle envelope.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Populates CAH-CONFIG-HDL slot, generation, and tag.
      *> @errors Sets CAH-ERR-NOMEM or CAH-ERR-REGISTRY-FULL on OOM.
       PROCEDURE DIVISION USING CAH-CONFIG-HDL CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_config_create.
       MAIN-ENTRY.
           CALL "cah_ffi_config_create" USING
               BY REFERENCE CAH-CONFIG-HDL
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHCFGC.

      *> @module CAHCFGD
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHCFGD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-RC C bridge call status code.
       01  WS-RC                         PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
       COPY "cah-err.cpy".
      *> @subprogram CAHCFGD Destroy and unregister CAH-CONFIG-HDL.
      *> @param CAH-CONFIG-HDL Configuration handle to release.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Zeroes CAH-CFG-SLOT and bumps slot generation.
      *> @errors Sets CAH-ERR-BAD-TAG or CAH-ERR-STALE-GEN on misuse.
       PROCEDURE DIVISION USING CAH-CONFIG-HDL CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_config_destroy.
       MAIN-ENTRY.
           CALL "cah_ffi_config_destroy" USING
               BY REFERENCE CAH-CONFIG-HDL
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHCFGD.

      *> @module CAHCFGTO
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHCFGTO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-RC C bridge call status code.
       01  WS-RC                         PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-IS-SET Non-zero to write value, 0 to query value.
       01  LS-IS-SET                     PIC S9(9) COMP-5.
      *> @record LS-FIELD-ID Numeric field selector (1..5
      *>  timeouts/redirs).
       01  LS-FIELD-ID                   PIC S9(9) COMP-5.
      *> @record LS-IO-VAL Signed 64-bit millisecond or boolean value.
       01  LS-IO-VAL                     PIC S9(18) COMP-5.
       COPY "cah-err.cpy".
      *> @subprogram CAHCFGTO Set or query timeout and redirect fields.
      *> @param CAH-CONFIG-HDL Target configuration handle.
      *> @param LS-IS-SET Non-zero to set, 0 to get.
      *> @param LS-FIELD-ID Selector
      *>  (1=timeout,2=conn,3=rd,4=wr,5=redir).
      *> @param LS-IO-VAL Input/output numeric property value.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Updates or reads timeout/redirect setting.
      *> @errors Sets CAH-ERR-INVAL or CAH-ERR-BAD-TAG on invalid args.
       PROCEDURE DIVISION USING CAH-CONFIG-HDL LS-IS-SET LS-FIELD-ID
           LS-IO-VAL CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_config_int_prop.
       MAIN-ENTRY.
           CALL "cah_ffi_config_int_prop" USING
               BY REFERENCE CAH-CONFIG-HDL
               BY VALUE LS-IS-SET
               BY VALUE LS-FIELD-ID
               BY REFERENCE LS-IO-VAL
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHCFGTO.

      *> @module CAHCFGTL
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHCFGTL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-RC C bridge call status code.
       01  WS-RC                         PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-IS-SET Non-zero to set, 0 to get TLS property.
       01  LS-IS-SET                     PIC S9(9) COMP-5.
      *> @record LS-FIELD-ID TLS field (6..8 int; 5..9 str/cert/pin).
       01  LS-FIELD-ID                   PIC S9(9) COMP-5.
      *> @record LS-IO-VAL Integer TLS flag/mask when LS-FIELD-ID 6..8.
       01  LS-IO-VAL                     PIC S9(18) COMP-5.
      *> @record LS-STR-BUF Certificate path, PEM buffer, or SPKI pin.
       01  LS-STR-BUF                    PIC X(4096).
       COPY "cah-err.cpy".
      *> @subprogram CAHCFGTL Configure or query TLS & SPKI pinning.
      *> @param CAH-CONFIG-HDL Target configuration handle.
      *> @param LS-IS-SET Non-zero to set, 0 to query.
      *> @param LS-FIELD-ID TLS field selector.
      *> @param LS-IO-VAL Integer verify/version value (IDs
      *>  60..62->6..8).
      *> @param CAH-BUF-DESC Buffer descriptor for cert/key/pin strings.
      *> @param LS-STR-BUF Caller buffer for cert/key/pin strings.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Configures TLS peer/host verify, certs, or SPKI pin.
      *> @errors Sets CAH-ERR-INVAL or CAH-ERR-NOMEM on failure.
       PROCEDURE DIVISION USING CAH-CONFIG-HDL LS-IS-SET LS-FIELD-ID
           LS-IO-VAL CAH-BUF-DESC LS-STR-BUF CAH-ERROR.
      *> @paragraph MAIN-ENTRY Dispatch int vs string TLS property.
       MAIN-ENTRY.
           IF LS-FIELD-ID >= 60 AND LS-FIELD-ID <= 62
               COMPUTE WS-RC = LS-FIELD-ID - 54
               END-COMPUTE
               CALL "cah_ffi_config_int_prop" USING
                   BY REFERENCE CAH-CONFIG-HDL
                   BY VALUE LS-IS-SET
                   BY VALUE WS-RC
                   BY REFERENCE LS-IO-VAL
                   BY REFERENCE CAH-ERROR
                   RETURNING WS-RC
               END-CALL
           ELSE
               CALL "cah_ffi_config_str_prop" USING
                   BY REFERENCE CAH-CONFIG-HDL
                   BY VALUE LS-IS-SET
                   BY VALUE LS-FIELD-ID
                   BY REFERENCE CAH-BUF-DESC
                   BY REFERENCE LS-STR-BUF
                   BY REFERENCE CAH-ERROR
                   RETURNING WS-RC
               END-CALL
           END-IF
           GOBACK.
       END PROGRAM CAHCFGTL.

      *> @module CAHCFGPR
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHCFGPR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-RC C bridge call status code.
       01  WS-RC                         PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-IS-SET Non-zero to set, 0 to query string property.
       01  LS-IS-SET                     PIC S9(9) COMP-5.
      *> @record LS-FIELD-ID String selector (1=UA,2=proxy,3=user,4=pw).
       01  LS-FIELD-ID                   PIC S9(9) COMP-5.
      *> @record LS-STR-BUF Proxy URL, credentials, or User-Agent text.
       01  LS-STR-BUF                    PIC X(4096).
       COPY "cah-err.cpy".
      *> @subprogram CAHCFGPR Set or query User-Agent and HTTP proxy.
      *> @param CAH-CONFIG-HDL Target configuration handle.
      *> @param LS-IS-SET Non-zero to set, 0 to query.
      *> @param LS-FIELD-ID Selector (1=user_agent,2=url,3=user,4=pwd).
      *> @param CAH-BUF-DESC Buffer descriptor for LS-STR-BUF.
      *> @param LS-STR-BUF Caller PIC X storage.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Sets or copies proxy/user-agent string.
      *> @errors Sets CAH-ERR-INVAL or CAH-ERR-BUF-TRUNCATED.
       PROCEDURE DIVISION USING CAH-CONFIG-HDL LS-IS-SET LS-FIELD-ID
           CAH-BUF-DESC LS-STR-BUF CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_config_str_prop.
       MAIN-ENTRY.
           CALL "cah_ffi_config_str_prop" USING
               BY REFERENCE CAH-CONFIG-HDL
               BY VALUE LS-IS-SET
               BY VALUE LS-FIELD-ID
               BY REFERENCE CAH-BUF-DESC
               BY REFERENCE LS-STR-BUF
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHCFGPR.

      *> @module CAHCFGRT
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHCFGRT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-RC C bridge call status code.
       01  WS-RC                         PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-IS-SET Non-zero to set, 0 to query runtime field.
       01  LS-IS-SET                     PIC S9(9) COMP-5.
      *> @record LS-FIELD-ID Selector (9..18 retries/version/pool/mod).
       01  LS-FIELD-ID                   PIC S9(9) COMP-5.
      *> @record LS-IO-VAL Signed 64-bit runtime configuration value.
       01  LS-IO-VAL                     PIC S9(18) COMP-5.
       COPY "cah-err.cpy".
      *> @subprogram CAHCFGRT Configure retries, HTTP version, modality.
      *> @param CAH-CONFIG-HDL Target configuration handle.
      *> @param LS-IS-SET Non-zero to set, 0 to query.
      *> @param LS-FIELD-ID Selector (9=retries..18=max_threads).
      *> @param LS-IO-VAL Input/output numeric property value.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Updates or reads retry/version/keep-alive/modality.
      *> @errors Sets CAH-ERR-INVAL on unknown field ID.
       PROCEDURE DIVISION USING CAH-CONFIG-HDL LS-IS-SET LS-FIELD-ID
           LS-IO-VAL CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_config_int_prop.
       MAIN-ENTRY.
           CALL "cah_ffi_config_int_prop" USING
               BY REFERENCE CAH-CONFIG-HDL
               BY VALUE LS-IS-SET
               BY VALUE LS-FIELD-ID
               BY REFERENCE LS-IO-VAL
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHCFGRT.

      *> @module CAHCLIC
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHCLIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-RC C bridge call status code.
       01  WS-RC                         PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-USE-RAW Non-zero for raw HTTP/1.1 socket transport.
       01  LS-USE-RAW                    PIC S9(9) COMP-5.
       COPY "cah-err.cpy".
      *> @subprogram CAHCLIC Create an HTTP client from CAH-CONFIG-HDL.
      *> @param CAH-CONFIG-HDL Optional config handle (slot 0=default).
      *> @param LS-USE-RAW Non-zero to bind deterministic raw sockets.
      *> @param CAH-CLIENT-HDL Output client handle envelope.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Populates CAH-CLIENT-HDL on success.
      *> @errors Sets CAH-ERR-NOMEM, CAH-ERR-IO, or CAH-ERR-BAD-TAG.
       PROCEDURE DIVISION USING CAH-CONFIG-HDL LS-USE-RAW
           CAH-CLIENT-HDL CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_client_create.
       MAIN-ENTRY.
           CALL "cah_ffi_client_create" USING
               BY REFERENCE CAH-CONFIG-HDL
               BY VALUE LS-USE-RAW
               BY REFERENCE CAH-CLIENT-HDL
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHCLIC.

      *> @module CAHCLIB
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHCLIB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-RC C bridge call status code.
       01  WS-RC                         PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-BASE-URL Caller buffer holding optional base URL.
       01  LS-BASE-URL                   PIC X(4096).
       COPY "cah-err.cpy".
      *> @subprogram CAHCLIB Set client base_url and attach cookie jar.
      *> @param CAH-CLIENT-HDL Live HTTP client handle.
      *> @param CAH-BUF-DESC Descriptor for LS-BASE-URL (cap 0 skips).
      *> @param LS-BASE-URL Base URL character buffer.
      *> @param CAH-JAR-HDL Optional cookie jar handle (slot 0 skips).
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Binds base_url and/or shared cookie jar to client.
      *> @errors Sets CAH-ERR-BAD-TAG or CAH-ERR-NOMEM on failure.
       PROCEDURE DIVISION USING CAH-CLIENT-HDL CAH-BUF-DESC
           LS-BASE-URL CAH-JAR-HDL CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_client_configure.
       MAIN-ENTRY.
           CALL "cah_ffi_client_configure" USING
               BY REFERENCE CAH-CLIENT-HDL
               BY REFERENCE CAH-BUF-DESC
               BY REFERENCE LS-BASE-URL
               BY REFERENCE CAH-JAR-HDL
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHCLIB.

      *> @module CAHCLID
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHCLID.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-RC C bridge call status code.
       01  WS-RC                         PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
       COPY "cah-err.cpy".
      *> @subprogram CAHCLID Destroy and unregister CAH-CLIENT-HDL.
      *> @param CAH-CLIENT-HDL Client handle to clean up and release.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Releases transport resources and invalidates slot.
      *> @errors Sets CAH-ERR-STALE-GEN on double-free.
       PROCEDURE DIVISION USING CAH-CLIENT-HDL CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_client_destroy.
       MAIN-ENTRY.
           CALL "cah_ffi_client_destroy" USING
               BY REFERENCE CAH-CLIENT-HDL
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHCLID.
