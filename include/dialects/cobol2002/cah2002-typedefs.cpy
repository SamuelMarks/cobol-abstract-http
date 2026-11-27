      *> @file cah2002-typedefs.cpy
      *> @brief ISO/IEC 1989:2002 (COBOL-2002) IS TYPEDEF STRONG handle
      *>        and error types plus USAGE POINTER / PROGRAM-POINTER.
      *> @module CAH2002-TYPEDEFS
      *> @typedef CAH-CONFIG-T Strongly-typed 24-byte config handle.
       01  CAH-CONFIG-T                  PIC X(24) IS TYPEDEF STRONG.
      *> @typedef CAH-CLIENT-T Strongly-typed 24-byte client handle.
       01  CAH-CLIENT-T                  PIC X(24) IS TYPEDEF STRONG.
      *> @typedef CAH-REQUEST-T Strongly-typed 24-byte request handle.
       01  CAH-REQUEST-T                 PIC X(24) IS TYPEDEF STRONG.
      *> @typedef CAH-RESPONSE-T Strongly-typed 24-byte response handle.
       01  CAH-RESPONSE-T                PIC X(24) IS TYPEDEF STRONG.
      *> @typedef CAH-WS-T Strongly-typed 24-byte WebSocket handle.
       01  CAH-WS-T                      PIC X(24) IS TYPEDEF STRONG.
      *> @typedef CAH-SSE-T Strongly-typed 24-byte SSE stream handle.
       01  CAH-SSE-T                     PIC X(24) IS TYPEDEF STRONG.
      *> @typedef CAH-ERROR-T Strongly-typed 184-byte unified error.
       01  CAH-ERROR-T                   PIC X(184) IS TYPEDEF STRONG.
      *> @record CAH2002-CALLBACK-DESC ISO-2002 native pointer hook.
       01  CAH2002-CALLBACK-DESC.
      *> @field CAH2002-CB-TAG Magic tag ('CAHCB002').
           05  CAH2002-CB-TAG            PIC X(8) VALUE "CAHCB002".
      *> @field CAH2002-CB-TAG-VALID Condition confirming tag.
               88  CAH2002-CB-TAG-VALID           VALUE "CAHCB002".
      *> @field CAH2002-CB-PROGPTR COBOL-2002 USAGE PROGRAM-POINTER.
           05  CAH2002-CB-PROGPTR        USAGE PROGRAM-POINTER
                                         VALUE NULL.
      *> @field CAH2002-CB-USERPTR COBOL-2002 USAGE POINTER context.
           05  CAH2002-CB-USERPTR        USAGE POINTER VALUE NULL.
