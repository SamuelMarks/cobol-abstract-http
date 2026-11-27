      *> @file CAHOAU2.cbl
      *> @brief Complete 11-operation OAuth 2.0 SDK subprogram suite
      *>        (RFC 6749, RFC 7009, RFC 7523, RFC 7636, RFC 7662,
      *>        RFC 8628, and loopback redirect interception).
      *> @module CAHOAU2
      *> @details Provides CAHOA2PW, CAHOA2RF, CAHOA2AC, CAHOA2CC,
      *>          CAHOA2JW, CAHOA2DA, CAHOA2DT, CAHOA2RV, CAHOA2IN,
      *>          CAHOA2AU, and CAHOA2LI backed by cah_ffi_oauth2_flat.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHOA2EX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-STRIDE Fixed 512-byte stride for 8-slot bundle.
       01  WS-STRIDE                     PIC 9(9) COMP-5 VALUE 512.
      *> @record WS-RC C return status.
       01  WS-RC                         PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
      *> @record LS-OP OAuth 2.0 operation selector (10..20).
       01  LS-OP                         PIC S9(9) COMP-5.
       COPY "cah-types.cpy".
      *> @record LS-PORT Loopback TCP port (used when LS-OP = 20).
       01  LS-PORT                       PIC 9(4) COMP-5.
      *> @record LS-DESCS 8 contiguous 20-byte CAH-BUF-DESC slots.
       01  LS-DESCS                      PIC X(160).
      *> @record LS-BUFS 8 contiguous 512-byte PIC X argument slots.
       01  LS-BUFS                       PIC X(4096).
       COPY "cah-err.cpy".
      *> @subprogram CAHOA2EX Shared dispatcher for 8-slot OAuth2
      *>  bundle.
      *> @param LS-OP OAuth 2.0 operation code (10..20).
      *> @param CAH-REQ-HDL Target HTTP request handle (10..18).
      *> @param LS-PORT Loopback port for localhost intercept (20).
      *> @param LS-DESCS Contiguous 8 x CAH-BUF-DESC descriptors.
      *> @param LS-BUFS Contiguous 8 x PIC X(512) string slots.
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Configures request or populates output slot buffers.
      *> @errors Sets CAH-ERR-INVAL, CAH-ERR-IO, or CAH-ERR-NOMEM.
       PROCEDURE DIVISION USING LS-OP CAH-REQ-HDL LS-PORT LS-DESCS
           LS-BUFS CAH-ERROR.
      *> @paragraph MAIN-ENTRY Invoke cah_ffi_oauth2_flat.
       MAIN-ENTRY.
           CALL "cah_ffi_oauth2_flat" USING
               BY VALUE LS-OP
               BY REFERENCE CAH-REQ-HDL
               BY VALUE LS-PORT
               BY VALUE WS-STRIDE
               BY REFERENCE LS-DESCS
               BY REFERENCE LS-BUFS
               BY REFERENCE CAH-ERROR
                RETURNING WS-RC
           END-CALL
           GOBACK.
       END PROGRAM CAHOA2EX.

      *> @module CAHOA2PW
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHOA2PW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Selector 10 (password_grant).
       01  WS-OP                         PIC S9(9) COMP-5 VALUE 10.
      *> @record WS-PORT Zero port.
       01  WS-PORT                       PIC 9(4) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-DESCS 8 descriptors (url,user,pwd,id,sec,scope).
       01  LS-DESCS                      PIC X(160).
      *> @record LS-BUFS 8 x 512-byte parameter buffers.
       01  LS-BUFS                       PIC X(4096).
       COPY "cah-err.cpy".
      *> @subprogram CAHOA2PW Build OAuth 2.0 Password Grant request.
      *> @param CAH-REQ-HDL Target HTTP request handle.
      *> @param LS-DESCS 8 CAH-BUF-DESC slots (1..6 used).
      *> @param LS-BUFS 8 PIC X(512) slots (url,user,pwd,id,sec,scope).
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Configures POST x-www-form-urlencoded password grant.
      *> @errors Sets CAH-ERR-INVAL or CAH-ERR-NOMEM on invalid args.
       PROCEDURE DIVISION USING CAH-REQ-HDL LS-DESCS LS-BUFS CAH-ERROR.
      *> @paragraph MAIN-ENTRY Delegate to CAHOA2EX(10).
       MAIN-ENTRY.
           CALL "CAHOA2EX" USING WS-OP CAH-REQ-HDL WS-PORT LS-DESCS
               LS-BUFS CAH-ERROR
           END-CALL
           GOBACK.
       END PROGRAM CAHOA2PW.

      *> @module CAHOA2RF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHOA2RF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Selector 11 (refresh_token_grant).
       01  WS-OP                         PIC S9(9) COMP-5 VALUE 11.
      *> @record WS-PORT Zero port.
       01  WS-PORT                       PIC 9(4) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-DESCS 8 descriptors (url,refresh,id,sec,scope).
       01  LS-DESCS                      PIC X(160).
      *> @record LS-BUFS 8 x 512-byte parameter buffers.
       01  LS-BUFS                       PIC X(4096).
       COPY "cah-err.cpy".
      *> @subprogram CAHOA2RF Build OAuth 2.0 Refresh Token request.
      *> @param CAH-REQ-HDL Target HTTP request handle.
      *> @param LS-DESCS 8 CAH-BUF-DESC slots (1..5 used).
      *> @param LS-BUFS 8 PIC X(512) slots (url,refresh,id,sec,scope).
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Configures POST refresh_token grant on CAH-REQ-HDL.
      *> @errors Sets CAH-ERR-INVAL or CAH-ERR-NOMEM on failure.
       PROCEDURE DIVISION USING CAH-REQ-HDL LS-DESCS LS-BUFS CAH-ERROR.
      *> @paragraph MAIN-ENTRY Delegate to CAHOA2EX(11).
       MAIN-ENTRY.
           CALL "CAHOA2EX" USING WS-OP CAH-REQ-HDL WS-PORT LS-DESCS
               LS-BUFS CAH-ERROR
           END-CALL
           GOBACK.
       END PROGRAM CAHOA2RF.

      *> @module CAHOA2AC
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHOA2AC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Selector 12 (authorization_code_grant + PKCE).
       01  WS-OP                         PIC S9(9) COMP-5 VALUE 12.
      *> @record WS-PORT Zero port.
       01  WS-PORT                       PIC 9(4) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-DESCS 8 descriptors (url,code,redir,id,sec,verif).
       01  LS-DESCS                      PIC X(160).
      *> @record LS-BUFS 8 x 512-byte parameter buffers.
       01  LS-BUFS                       PIC X(4096).
       COPY "cah-err.cpy".
      *> @subprogram CAHOA2AC Build Authorization Code + PKCE request.
      *> @param CAH-REQ-HDL Target HTTP request handle.
      *> @param LS-DESCS 8 CAH-BUF-DESC slots (1..6 used).
      *> @param LS-BUFS 8 PIC X(512) slots (url,code,redir,id,sec,pkce).
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Configures authorization_code grant with RFC 7636 PKCE.
      *> @errors Sets CAH-ERR-INVAL or CAH-ERR-NOMEM on failure.
       PROCEDURE DIVISION USING CAH-REQ-HDL LS-DESCS LS-BUFS CAH-ERROR.
      *> @paragraph MAIN-ENTRY Delegate to CAHOA2EX(12).
       MAIN-ENTRY.
           CALL "CAHOA2EX" USING WS-OP CAH-REQ-HDL WS-PORT LS-DESCS
               LS-BUFS CAH-ERROR
           END-CALL
           GOBACK.
       END PROGRAM CAHOA2AC.

      *> @module CAHOA2CC
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHOA2CC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Selector 13 (client_credentials_grant).
       01  WS-OP                         PIC S9(9) COMP-5 VALUE 13.
      *> @record WS-PORT Zero port.
       01  WS-PORT                       PIC 9(4) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-DESCS 8 descriptors (url,id,secret,scope).
       01  LS-DESCS                      PIC X(160).
      *> @record LS-BUFS 8 x 512-byte parameter buffers.
       01  LS-BUFS                       PIC X(4096).
       COPY "cah-err.cpy".
      *> @subprogram CAHOA2CC Build OAuth 2.0 Client Credentials grant.
      *> @param CAH-REQ-HDL Target HTTP request handle.
      *> @param LS-DESCS 8 CAH-BUF-DESC slots (1..4 used).
      *> @param LS-BUFS 8 PIC X(512) slots (url,id,secret,scope).
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Configures client_credentials grant on CAH-REQ-HDL.
      *> @errors Sets CAH-ERR-INVAL or CAH-ERR-NOMEM on failure.
       PROCEDURE DIVISION USING CAH-REQ-HDL LS-DESCS LS-BUFS CAH-ERROR.
      *> @paragraph MAIN-ENTRY Delegate to CAHOA2EX(13).
       MAIN-ENTRY.
           CALL "CAHOA2EX" USING WS-OP CAH-REQ-HDL WS-PORT LS-DESCS
               LS-BUFS CAH-ERROR
           END-CALL
           GOBACK.
       END PROGRAM CAHOA2CC.

      *> @module CAHOA2JW
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHOA2JW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Selector 14 (jwt_bearer_grant RFC 7523).
       01  WS-OP                         PIC S9(9) COMP-5 VALUE 14.
      *> @record WS-PORT Zero port.
       01  WS-PORT                       PIC 9(4) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-DESCS 8 descriptors (url,assertion,scope).
       01  LS-DESCS                      PIC X(160).
      *> @record LS-BUFS 8 x 512-byte parameter buffers.
       01  LS-BUFS                       PIC X(4096).
       COPY "cah-err.cpy".
      *> @subprogram CAHOA2JW Build RFC 7523 JWT Bearer Grant request.
      *> @param CAH-REQ-HDL Target HTTP request handle.
      *> @param LS-DESCS 8 CAH-BUF-DESC slots (1..3 used).
      *> @param LS-BUFS 8 PIC X(512) slots (url,jwt_assertion,scope).
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Configures jwt-bearer assertion grant on CAH-REQ-HDL.
      *> @errors Sets CAH-ERR-INVAL or CAH-ERR-NOMEM on failure.
       PROCEDURE DIVISION USING CAH-REQ-HDL LS-DESCS LS-BUFS CAH-ERROR.
      *> @paragraph MAIN-ENTRY Delegate to CAHOA2EX(14).
       MAIN-ENTRY.
           CALL "CAHOA2EX" USING WS-OP CAH-REQ-HDL WS-PORT LS-DESCS
               LS-BUFS CAH-ERROR
           END-CALL
           GOBACK.
       END PROGRAM CAHOA2JW.

      *> @module CAHOA2DA
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHOA2DA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Selector 15 (device_authorization RFC 8628).
       01  WS-OP                         PIC S9(9) COMP-5 VALUE 15.
      *> @record WS-PORT Zero port.
       01  WS-PORT                       PIC 9(4) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-DESCS 8 descriptors (device_url,client_id,scope).
       01  LS-DESCS                      PIC X(160).
      *> @record LS-BUFS 8 x 512-byte parameter buffers.
       01  LS-BUFS                       PIC X(4096).
       COPY "cah-err.cpy".
      *> @subprogram CAHOA2DA Build RFC 8628 Device Authorization req.
      *> @param CAH-REQ-HDL Target HTTP request handle.
      *> @param LS-DESCS 8 CAH-BUF-DESC slots (1..3 used).
      *> @param LS-BUFS 8 PIC X(512) slots (device_url,client_id,scope).
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Configures RFC 8628 device authorization POST request.
      *> @errors Sets CAH-ERR-INVAL or CAH-ERR-NOMEM on failure.
       PROCEDURE DIVISION USING CAH-REQ-HDL LS-DESCS LS-BUFS CAH-ERROR.
      *> @paragraph MAIN-ENTRY Delegate to CAHOA2EX(15).
       MAIN-ENTRY.
           CALL "CAHOA2EX" USING WS-OP CAH-REQ-HDL WS-PORT LS-DESCS
               LS-BUFS CAH-ERROR
           END-CALL
           GOBACK.
       END PROGRAM CAHOA2DA.

      *> @module CAHOA2DT
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHOA2DT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Selector 16 (device_access_token RFC 8628).
       01  WS-OP                         PIC S9(9) COMP-5 VALUE 16.
      *> @record WS-PORT Zero port.
       01  WS-PORT                       PIC 9(4) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-DESCS 8 descriptors (token_url,client_id,dev_code).
       01  LS-DESCS                      PIC X(160).
      *> @record LS-BUFS 8 x 512-byte parameter buffers.
       01  LS-BUFS                       PIC X(4096).
       COPY "cah-err.cpy".
      *> @subprogram CAHOA2DT Build RFC 8628 Device Token Poll request.
      *> @param CAH-REQ-HDL Target HTTP request handle.
      *> @param LS-DESCS 8 CAH-BUF-DESC slots (1..3 used).
      *> @param LS-BUFS 8 PIC X(512) slots (token_url,id,device_code).
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Configures device_code token poll request.
      *> @errors Sets CAH-ERR-INVAL or CAH-ERR-NOMEM on failure.
       PROCEDURE DIVISION USING CAH-REQ-HDL LS-DESCS LS-BUFS CAH-ERROR.
      *> @paragraph MAIN-ENTRY Delegate to CAHOA2EX(16).
       MAIN-ENTRY.
           CALL "CAHOA2EX" USING WS-OP CAH-REQ-HDL WS-PORT LS-DESCS
               LS-BUFS CAH-ERROR
           END-CALL
           GOBACK.
       END PROGRAM CAHOA2DT.

      *> @module CAHOA2RV
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHOA2RV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Selector 17 (token_revocation RFC 7009).
       01  WS-OP                         PIC S9(9) COMP-5 VALUE 17.
      *> @record WS-PORT Zero port.
       01  WS-PORT                       PIC 9(4) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-DESCS 8 descriptors (url,token,hint,id,secret).
       01  LS-DESCS                      PIC X(160).
      *> @record LS-BUFS 8 x 512-byte parameter buffers.
       01  LS-BUFS                       PIC X(4096).
       COPY "cah-err.cpy".
      *> @subprogram CAHOA2RV Build RFC 7009 Token Revocation request.
      *> @param CAH-REQ-HDL Target HTTP request handle.
      *> @param LS-DESCS 8 CAH-BUF-DESC slots (1..5 used).
      *> @param LS-BUFS 8 PIC X(512) slots (url,token,hint,id,secret).
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Configures RFC 7009 revocation POST on CAH-REQ-HDL.
      *> @errors Sets CAH-ERR-INVAL or CAH-ERR-NOMEM on failure.
       PROCEDURE DIVISION USING CAH-REQ-HDL LS-DESCS LS-BUFS CAH-ERROR.
      *> @paragraph MAIN-ENTRY Delegate to CAHOA2EX(17).
       MAIN-ENTRY.
           CALL "CAHOA2EX" USING WS-OP CAH-REQ-HDL WS-PORT LS-DESCS
               LS-BUFS CAH-ERROR
           END-CALL
           GOBACK.
       END PROGRAM CAHOA2RV.

      *> @module CAHOA2IN
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHOA2IN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Selector 18 (token_introspection RFC 7662).
       01  WS-OP                         PIC S9(9) COMP-5 VALUE 18.
      *> @record WS-PORT Zero port.
       01  WS-PORT                       PIC 9(4) COMP-5 VALUE 0.
       LINKAGE SECTION.
       COPY "cah-types.cpy".
      *> @record LS-DESCS 8 descriptors (url,token,hint,id,secret).
       01  LS-DESCS                      PIC X(160).
      *> @record LS-BUFS 8 x 512-byte parameter buffers.
       01  LS-BUFS                       PIC X(4096).
       COPY "cah-err.cpy".
      *> @subprogram CAHOA2IN Build RFC 7662 Introspection request.
      *> @param CAH-REQ-HDL Target HTTP request handle.
      *> @param LS-DESCS 8 CAH-BUF-DESC slots (1..5 used).
      *> @param LS-BUFS 8 PIC X(512) slots (url,token,hint,id,secret).
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Configures RFC 7662 introspection POST on CAH-REQ-HDL.
      *> @errors Sets CAH-ERR-INVAL or CAH-ERR-NOMEM on failure.
       PROCEDURE DIVISION USING CAH-REQ-HDL LS-DESCS LS-BUFS CAH-ERROR.
      *> @paragraph MAIN-ENTRY Delegate to CAHOA2EX(18).
       MAIN-ENTRY.
           CALL "CAHOA2EX" USING WS-OP CAH-REQ-HDL WS-PORT LS-DESCS
               LS-BUFS CAH-ERROR
           END-CALL
           GOBACK.
       END PROGRAM CAHOA2IN.

      *> @module CAHOA2AU
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHOA2AU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Selector 19 (build_authorization_url).
       01  WS-OP                         PIC S9(9) COMP-5 VALUE 19.
      *> @record WS-PORT Zero port.
       01  WS-PORT                       PIC 9(4) COMP-5 VALUE 0.
      *> @record WS-DUMMY-REQ Unused 24-byte request handle placeholder.
       01  WS-DUMMY-REQ                  PIC X(24) VALUE LOW-VALUES.
       LINKAGE SECTION.
      *> @record LS-DESCS 8 descriptors (1..7 inputs, 8 output URL).
       01  LS-DESCS                      PIC X(160).
      *> @record LS-BUFS 8 x 512-byte slots (slot 8 receives URL).
       01  LS-BUFS                       PIC X(4096).
       COPY "cah-err.cpy".
      *> @subprogram CAHOA2AU Build OAuth 2.0 Authorization URL + PKCE.
      *> @param LS-DESCS 8 CAH-BUF-DESC slots (slot 8 receives URL len).
      *> @param LS-BUFS 8 PIC X(512) slots (slot 8 receives built URL).
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Writes URL into slot 8 and frees C heap buffer.
      *> @errors Sets CAH-ERR-INVAL or CAH-ERR-BUF-TRUNCATED.
       PROCEDURE DIVISION USING LS-DESCS LS-BUFS CAH-ERROR.
      *> @paragraph MAIN-ENTRY Delegate to CAHOA2EX(19).
       MAIN-ENTRY.
           CALL "CAHOA2EX" USING WS-OP WS-DUMMY-REQ WS-PORT LS-DESCS
               LS-BUFS CAH-ERROR
           END-CALL
           GOBACK.
       END PROGRAM CAHOA2AU.

      *> @module CAHOA2LI
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHOA2LI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OP Selector 20 (localhost_intercept).
       01  WS-OP                         PIC S9(9) COMP-5 VALUE 20.
      *> @record WS-DUMMY-REQ Unused 24-byte request handle placeholder.
       01  WS-DUMMY-REQ                  PIC X(24) VALUE LOW-VALUES.
       LINKAGE SECTION.
      *> @record LS-PORT Loopback TCP port to listen on.
       01  LS-PORT                       PIC 9(4) COMP-5.
      *> @record LS-DESCS 8 descriptors (1=html, 2=code..5=err_desc).
       01  LS-DESCS                      PIC X(160).
      *> @record LS-BUFS 8 x 512-byte slots (slots 2..5 receive params).
       01  LS-BUFS                       PIC X(4096).
       COPY "cah-err.cpy".
      *> @subprogram CAHOA2LI Run OAuth 2.0 localhost redirect listener.
      *> @param LS-PORT Loopback port on 127.0.0.1.
      *> @param LS-DESCS 8 CAH-BUF-DESC slots (1=html,2..5=outputs).
      *> @param LS-BUFS 8 PIC X(512) slots (code,state,error,desc).
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Captures authorization code/state and frees C strings.
      *> @errors Sets CAH-ERR-IO or CAH-ERR-INVAL on socket error.
       PROCEDURE DIVISION USING LS-PORT LS-DESCS LS-BUFS CAH-ERROR.
      *> @paragraph MAIN-ENTRY Delegate to CAHOA2EX(20).
       MAIN-ENTRY.
           CALL "CAHOA2EX" USING WS-OP WS-DUMMY-REQ LS-PORT LS-DESCS
               LS-BUFS CAH-ERROR
           END-CALL
           GOBACK.
       END PROGRAM CAHOA2LI.
