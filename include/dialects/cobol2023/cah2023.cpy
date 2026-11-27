      *> @file cah2023.cpy
      *> @brief ISO/IEC 1989:2023 (COBOL-2023) UTF-8 payload, JSON
      *>        REST document, conditional >>DEFINE, and async record.
      *> @module CAH2023
       >>DEFINE CAH_COBOL_2023_ACTIVE AS 1
      *> @record CAH23-REST-REQ COBOL-2023 JSON GENERATE source record.
       01  CAH23-REST-REQ.
      *> @field action JSON action key serialized by JSON GENERATE.
           05  action                    PIC X(32) VALUE SPACES.
      *> @field payload JSON UTF-8 payload serialized by JSON GENERATE.
           05  payload                   PIC X(128) VALUE SPACES.
      *> @record CAH23-REST-RES COBOL-2023 JSON PARSE target record.
       01  CAH23-REST-RES.
      *> @field CAH23-RES-OK Parsed ok status string ('true'/'false').
           05  CAH23-RES-OK              PIC X(16) VALUE SPACES.
      *> @field CAH23-RES-ECHO Parsed UTF-8 echo or token value.
           05  CAH23-RES-ECHO            PIC X(256) VALUE SPACES.
      *> @field CAH23-HTTP-STATUS Resulting HTTP status code.
           05  CAH23-HTTP-STATUS         PIC S9(9) COMP-5 VALUE 0.
      *> @record CAH23-UTF8-BUF UTF-8 validated payload envelope.
       01  CAH23-UTF8-BUF.
      *> @field CAH23-UTF8-LEN Active UTF-8 byte count.
           05  CAH23-UTF8-LEN            PIC 9(9) COMP-5 VALUE 0.
       >>IF CAH_NATIVE_PIC_U IS DEFINED
      *> @field CAH23-UTF8-DATA Native COBOL-2023 PIC U UTF-8 item.
           05  CAH23-UTF8-DATA           PIC U(4096).
       >>ELSE
      *> @field CAH23-UTF8-DATA RFC 3629 validated UTF-8 byte buffer.
           05  CAH23-UTF8-DATA           PIC X(4096) VALUE SPACES.
       >>END-IF
