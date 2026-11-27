      *> @file cah68.cpy
      *> @brief ANS X3.23-1968 (COBOL-68) SDK copybook featuring
      *>        level-77 items, pointer-free slot+gen handles, 88
      *>        error conditions, and ASCENDING KEY SEARCH ALL table.
      *> @module CAH68
      *> @record CAH68-STD-YEAR ANS COBOL-68 standard year constant.
       77  CAH68-STD-YEAR                PIC S9(9) COMP-5 VALUE 1968.
      *> @record CAH68-ZERO-OFF Zero byte offset constant.
       77  CAH68-ZERO-OFF                PIC 9(9) COMP-5 VALUE 0.
       COPY "cah-err.cpy".
       COPY "cah-types.cpy".
      *> @record CAH68-STATUS-TABLE Sorted HTTP status table for
      *>         COBOL-68 binary SEARCH ALL.
       01  CAH68-STATUS-DATA.
      *> @field CAH68-ST-R1 HTTP 200 OK entry.
           05  CAH68-ST-R1               PIC X(19)
               VALUE "0200OK             ".
      *> @field CAH68-ST-R2 HTTP 201 Created entry.
           05  CAH68-ST-R2               PIC X(19)
               VALUE "0201CREATED        ".
      *> @field CAH68-ST-R3 HTTP 204 No Content entry.
           05  CAH68-ST-R3               PIC X(19)
               VALUE "0204NO CONTENT     ".
      *> @field CAH68-ST-R4 HTTP 302 Found entry.
           05  CAH68-ST-R4               PIC X(19)
               VALUE "0302FOUND          ".
      *> @field CAH68-ST-R5 HTTP 400 Bad Request entry.
           05  CAH68-ST-R5               PIC X(19)
               VALUE "0400BAD REQUEST    ".
      *> @field CAH68-ST-R6 HTTP 401 Unauthorized entry.
           05  CAH68-ST-R6               PIC X(19)
               VALUE "0401UNAUTHORIZED   ".
      *> @field CAH68-ST-R7 HTTP 404 Not Found entry.
           05  CAH68-ST-R7               PIC X(19)
               VALUE "0404NOT FOUND      ".
      *> @field CAH68-ST-R8 HTTP 503 Unavailable entry.
           05  CAH68-ST-R8               PIC X(19)
               VALUE "0503UNAVAILABLE    ".
      *> @record CAH68-STATUS-VIEW Keyed SEARCH ALL overlay.
       01  CAH68-STATUS-VIEW REDEFINES CAH68-STATUS-DATA.
      *> @field CAH68-ST-ROW Sorted status row with ASCENDING KEY.
           05  CAH68-ST-ROW OCCURS 8 TIMES
               ASCENDING KEY IS CAH68-ST-KEY
               INDEXED BY CAH68-ST-IDX.
      *> @field CAH68-ST-KEY 4-digit zero-padded HTTP status key.
               10  CAH68-ST-KEY          PIC 9(4).
      *> @field CAH68-ST-NAME 15-char HTTP reason phrase.
               10  CAH68-ST-NAME         PIC X(15).
