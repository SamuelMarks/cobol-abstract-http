      *> @file CAHCKIE.cbl
      *> @brief RFC 6265 Cookie Jar SDK subprograms.
      *> @module CAHCKIE
      *> @details Provides CAHJARC, CAHJARS, CAHJARG, CAHJARP, CAHJARB,
      *>          and CAHJARD with automatic C heap string cleanup.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHJARC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Operation selector (1=create).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 1.
      *> @record WS-RC C return status.
       01  WS-RC                 PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
       COPY "cah-err.cpy".
      *> @subprogram CAHJARC Create and register a CAH-JAR-HDL.
      *> @param CAH-JAR-HDL Output cookie jar handle envelope.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Populates CAH-JAR-HDL on success.
      *> @errors Sets CAH-ERR-NOMEM on allocation failure.
       PROCEDURE DIVISION USING CAH-JAR-HDL CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_cookie_jar_op(1).
       MAIN-ENTRY.
           CALL "cah_ffi_cookie_jar_op" USING
               BY VALUE WS-OP
               BY REFERENCE CAH-JAR-HDL
               BY VALUE 0
               BY VALUE 0
               BY VALUE 0
               BY VALUE 0
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHJARC.

      *> @module CAHJARS
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHJARS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Operation selector (2=set).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 2.
      *> @record WS-RC C return status.
       01  WS-RC                 PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-NAME-DESC Cookie name descriptor.
       01  LS-NAME-DESC                  PIC X(20).
      *> @record LS-NAME-BUF Cookie name buffer.
       01  LS-NAME-BUF                   PIC X(4096).
      *> @record LS-VAL-DESC Cookie value descriptor.
       01  LS-VAL-DESC                   PIC X(20).
      *> @record LS-VAL-BUF Cookie value buffer.
       01  LS-VAL-BUF                    PIC X(4096).
       COPY "cah-err.cpy".
      *> @subprogram CAHJARS Insert or update cookie in CAH-JAR-HDL.
      *> @param CAH-JAR-HDL Target cookie jar handle.
      *> @param LS-NAME-DESC Cookie name CAH-BUF-DESC.
      *> @param LS-NAME-BUF Cookie name text buffer.
      *> @param LS-VAL-DESC Cookie value CAH-BUF-DESC.
      *> @param LS-VAL-BUF Cookie value text buffer.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Stores cookie name/value in CAH-JAR-HDL.
      *> @errors Sets CAH-ERR-INVAL or CAH-ERR-NOMEM on failure.
       PROCEDURE DIVISION USING CAH-JAR-HDL LS-NAME-DESC LS-NAME-BUF
           LS-VAL-DESC LS-VAL-BUF CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_cookie_jar_op(2).
       MAIN-ENTRY.
           CALL "cah_ffi_cookie_jar_op" USING
               BY VALUE WS-OP
               BY REFERENCE CAH-JAR-HDL
               BY REFERENCE LS-NAME-DESC
               BY REFERENCE LS-NAME-BUF
               BY REFERENCE LS-VAL-DESC
               BY REFERENCE LS-VAL-BUF
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHJARS.

      *> @module CAHJARG
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHJARG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Operation selector (3=get).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 3.
      *> @record WS-RC C return status.
       01  WS-RC                 PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-NAME-DESC Cookie name descriptor.
       01  LS-NAME-DESC                  PIC X(20).
      *> @record LS-NAME-BUF Cookie name buffer.
       01  LS-NAME-BUF                   PIC X(4096).
      *> @record LS-VAL-DESC Output cookie value descriptor.
       01  LS-VAL-DESC                   PIC X(20).
      *> @record LS-VAL-BUF Output cookie value buffer.
       01  LS-VAL-BUF                    PIC X(4096).
       COPY "cah-err.cpy".
      *> @subprogram CAHJARG Look up cookie value by name.
      *> @param CAH-JAR-HDL Target cookie jar handle.
      *> @param LS-NAME-DESC Cookie name CAH-BUF-DESC.
      *> @param LS-NAME-BUF Cookie name text buffer.
      *> @param LS-VAL-DESC Output value CAH-BUF-DESC.
      *> @param LS-VAL-BUF Output value text buffer.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Copies cookie value into LS-VAL-BUF.
      *> @errors Sets CAH-ERR-INVAL if missing or CAH-ERR-BUF-TRUNCATED.
       PROCEDURE DIVISION USING CAH-JAR-HDL LS-NAME-DESC LS-NAME-BUF
           LS-VAL-DESC LS-VAL-BUF CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_cookie_jar_op(3).
       MAIN-ENTRY.
           CALL "cah_ffi_cookie_jar_op" USING
               BY VALUE WS-OP
               BY REFERENCE CAH-JAR-HDL
               BY REFERENCE LS-NAME-DESC
               BY REFERENCE LS-NAME-BUF
               BY REFERENCE LS-VAL-DESC
               BY REFERENCE LS-VAL-BUF
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHJARG.

      *> @module CAHJARP
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHJARP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Operation selector (4=parse_set_cookie).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 4.
      *> @record WS-RC C return status.
       01  WS-RC                 PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-HDR-DESC Set-Cookie header descriptor.
       01  LS-HDR-DESC                   PIC X(20).
      *> @record LS-HDR-BUF Raw Set-Cookie header string buffer.
       01  LS-HDR-BUF                    PIC X(4096).
       COPY "cah-err.cpy".
      *> @subprogram CAHJARP Parse RFC 6265 Set-Cookie into CAH-JAR-HDL.
      *> @param CAH-JAR-HDL Target cookie jar handle.
      *> @param LS-HDR-DESC Set-Cookie header CAH-BUF-DESC.
      *> @param LS-HDR-BUF Raw Set-Cookie header buffer.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Parses attributes and stores cookie in CAH-JAR-HDL.
      *> @errors Sets CAH-ERR-INVAL or CAH-ERR-NOMEM on malformed input.
       PROCEDURE DIVISION USING CAH-JAR-HDL LS-HDR-DESC LS-HDR-BUF
           CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_cookie_jar_op(4).
       MAIN-ENTRY.
           CALL "cah_ffi_cookie_jar_op" USING
               BY VALUE WS-OP
               BY REFERENCE CAH-JAR-HDL
               BY REFERENCE LS-HDR-DESC
               BY REFERENCE LS-HDR-BUF
               BY VALUE 0
               BY VALUE 0
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHJARP.

      *> @module CAHJARB
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHJARB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Operation selector (5=build_header).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 5.
      *> @record WS-RC C return status.
       01  WS-RC                 PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-URL-DESC Request URL descriptor for domain/path
      *>  match.
       01  LS-URL-DESC                   PIC X(20).
      *> @record LS-URL-BUF Request URL character buffer.
       01  LS-URL-BUF                    PIC X(4096).
      *> @record LS-OUT-DESC Output Cookie header value descriptor.
       01  LS-OUT-DESC                   PIC X(20).
      *> @record LS-OUT-BUF Output Cookie header value buffer.
       01  LS-OUT-BUF                    PIC X(8192).
       COPY "cah-err.cpy".
      *> @subprogram CAHJARB Build outgoing RFC 6265 Cookie header.
      *> @param CAH-JAR-HDL Source cookie jar handle.
      *> @param LS-URL-DESC Target request URL CAH-BUF-DESC.
      *> @param LS-URL-BUF Target request URL buffer.
      *> @param LS-OUT-DESC Output Cookie header CAH-BUF-DESC.
      *> @param LS-OUT-BUF Output Cookie header buffer.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Copies matching Cookie header and frees C heap buffer.
      *> @errors Sets CAH-ERR-BUF-TRUNCATED if LS-OUT-BUF is too small.
       PROCEDURE DIVISION USING CAH-JAR-HDL LS-URL-DESC LS-URL-BUF
           LS-OUT-DESC LS-OUT-BUF CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_cookie_jar_op(5).
       MAIN-ENTRY.
           CALL "cah_ffi_cookie_jar_op" USING
               BY VALUE WS-OP
               BY REFERENCE CAH-JAR-HDL
               BY REFERENCE LS-URL-DESC
               BY REFERENCE LS-URL-BUF
               BY REFERENCE LS-OUT-DESC
               BY REFERENCE LS-OUT-BUF
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHJARB.

      *> @module CAHJARD
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHJARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Operation selector (6=destroy).
       01  WS-OP                 PIC S9(9) COMP-5 VALUE 6.
      *> @record WS-RC C return status.
       01  WS-RC                 PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
       COPY "cah-err.cpy".
      *> @subprogram CAHJARD Destroy and unregister CAH-JAR-HDL.
      *> @param CAH-JAR-HDL Cookie jar handle to free.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Releases stored cookies and bumps slot generation.
      *> @errors Sets CAH-ERR-STALE-GEN on double-free.
       PROCEDURE DIVISION USING CAH-JAR-HDL CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_cookie_jar_op(6).
       MAIN-ENTRY.
           CALL "cah_ffi_cookie_jar_op" USING
               BY VALUE WS-OP
               BY REFERENCE CAH-JAR-HDL
               BY VALUE 0
               BY VALUE 0
               BY VALUE 0
               BY VALUE 0
               BY REFERENCE CAH-ERROR
               RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHJARD.
