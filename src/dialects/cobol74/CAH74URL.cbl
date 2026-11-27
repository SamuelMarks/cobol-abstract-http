      *> @file CAH74URL.cbl
      *> @brief ANS X3.23-1974 (COBOL-74) URL & query-string builder
      *>        and parser using INSPECT, STRING, and UNSTRING.
      *> @module CAH74URL
      *> @details Implements op 1 (STRING base + path + query) and op 2
      *>          (INSPECT + UNSTRING URL into CAH74-URL-PARTS).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAH74URL.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-MODE CAHERRF mode (0=ok, 1=error).
       01  WS-MODE                       PIC S9(4) COMP-5 VALUE 0.
      *> @record WS-CODE Error code for CAHERRF.
       01  WS-CODE                       PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-Z-I32 Zero i32 constant.
       01  WS-Z-I32                      PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-Z-U32 Zero u32 constant.
       01  WS-Z-U32                      PIC 9(9) COMP-5 VALUE 0.
      *> @record WS-OP-LBL Operation label for CAHERRF.
       01  WS-OP-LBL                     PIC X(32) VALUE "CAH74URL".
      *> @record WS-WORK Scratch pointers and buffers.
       01  WS-WORK.
      *> @field WS-PTR STRING write pointer.
           05  WS-PTR                    PIC 9(4) COMP-5 VALUE 1.
      *> @field WS-REST Remainder after scheme '://'.
           05  WS-REST                   PIC X(512) VALUE SPACES.
      *> @field WS-TAIL Remainder after authority '/'.
           05  WS-TAIL                   PIC X(512) VALUE SPACES.
       LINKAGE SECTION.
      *> @record LS-OP Selector (1=build URL, 2=parse URL).
       01  LS-OP                         PIC S9(4) COMP-5.
      *> @record LS-BASE-URL Base URL or full input URL.
       01  LS-BASE-URL                   PIC X(256).
      *> @record LS-PATH-SEG Path segment to append (op=1).
       01  LS-PATH-SEG                   PIC X(128).
      *> @record LS-QUERY-SEG Query string to append (op=1).
       01  LS-QUERY-SEG                  PIC X(128).
      *> @record LS-OUT-URL Assembled output URL (op=1).
       01  LS-OUT-URL                    PIC X(512).
      *> @record CAH74-URL-PARTS Parsed URL components for UNSTRING.
       01  CAH74-URL-PARTS.
      *> @field CAH74-SCHEME URL scheme ('http' or 'https').
           05  CAH74-SCHEME              PIC X(16).
      *> @field CAH74-AUTHORITY Host and optional port ('127.0.0.1:80').
           05  CAH74-AUTHORITY           PIC X(128).
      *> @field CAH74-PATH-PART Path segment without query.
           05  CAH74-PATH-PART           PIC X(256).
      *> @field CAH74-QUERY-PART Query string after '?'.
           05  CAH74-QUERY-PART          PIC X(256).
      *> @field CAH74-SLASH-CNT Count of '/' characters from INSPECT.
           05  CAH74-SLASH-CNT           PIC 9(4) COMP-5.
       COPY "cah-err.cpy".
      *> @subprogram CAH74URL Build or parse HTTP URLs via ANS-74 verbs.
      *> @param LS-OP Mode (1=STRING URL, 2=INSPECT+UNSTRING URL).
      *> @param LS-BASE-URL Base URL (op 1) or full URL (op 2).
      *> @param LS-PATH-SEG Path segment (op 1).
      *> @param LS-QUERY-SEG Optional query string (op 1).
      *> @param LS-OUT-URL Built output URL (op 1).
      *> @param CAH74-URL-PARTS Parsed URL parts output (op 2).
      *> @param CAH-ERROR Unified error envelope populated on return.
      *> @return Populates LS-OUT-URL or CAH74-URL-PARTS and CAH-ERROR.
      *> @errors Sets CAH-ERR-INVAL on unknown LS-OP or empty input.
       PROCEDURE DIVISION USING LS-OP LS-BASE-URL LS-PATH-SEG
           LS-QUERY-SEG LS-OUT-URL CAH74-URL-PARTS CAH-ERROR.
      *> @paragraph MAIN-ENTRY Route build vs parse operation.
       MAIN-ENTRY.
           MOVE 0 TO WS-MODE.
           MOVE 0 TO WS-CODE.
           IF LS-OP = 1
               PERFORM BUILD-URL-74
           ELSE
               IF LS-OP = 2
                   PERFORM PARSE-URL-74
               ELSE
                   MOVE 1 TO WS-MODE
                   MOVE -1 TO WS-CODE.
           CALL "CAHERRF" USING WS-MODE WS-CODE WS-Z-I32 WS-Z-U32
               WS-OP-LBL CAH-ERROR.
           GOBACK.
      *> @paragraph BUILD-URL-74 Assemble URL with COBOL-74 STRING.
       BUILD-URL-74.
           IF LS-BASE-URL = SPACES
               MOVE 1 TO WS-MODE
               MOVE -1 TO WS-CODE
           ELSE
               MOVE SPACES TO LS-OUT-URL
               MOVE 1 TO WS-PTR
               STRING LS-BASE-URL DELIMITED BY SPACE
                      LS-PATH-SEG DELIMITED BY SPACE
                      INTO LS-OUT-URL WITH POINTER WS-PTR
               IF LS-QUERY-SEG NOT = SPACES
                   STRING "?" DELIMITED BY SIZE
                          LS-QUERY-SEG DELIMITED BY SPACE
                          INTO LS-OUT-URL WITH POINTER WS-PTR.
      *> @paragraph PARSE-URL-74 Scan with INSPECT and split UNSTRING.
       PARSE-URL-74.
           IF LS-BASE-URL = SPACES
               MOVE 1 TO WS-MODE
               MOVE -1 TO WS-CODE
           ELSE
               MOVE SPACES TO CAH74-SCHEME
               MOVE SPACES TO CAH74-AUTHORITY
               MOVE SPACES TO CAH74-PATH-PART
               MOVE SPACES TO CAH74-QUERY-PART
               MOVE 0 TO CAH74-SLASH-CNT
               INSPECT LS-BASE-URL
                   TALLYING CAH74-SLASH-CNT FOR ALL "/"
               MOVE SPACES TO WS-REST
               UNSTRING LS-BASE-URL DELIMITED BY "://"
                   INTO CAH74-SCHEME WS-REST
               MOVE SPACES TO WS-TAIL
               UNSTRING WS-REST DELIMITED BY "/"
                   INTO CAH74-AUTHORITY WS-TAIL
               UNSTRING WS-TAIL DELIMITED BY "?"
                   INTO CAH74-PATH-PART CAH74-QUERY-PART.
       END PROGRAM CAH74URL.
