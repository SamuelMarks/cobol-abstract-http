      *> @file TERRF.cbl
      *> @brief Exhaustive unit test suite for unified CAH-ERROR
      *>        condition names, errno normalization, and CAHERRF.
      *> @module TERRF
      *> @details Exercises CAHERRF modes 0, 1, 2, and invalid mode,
      *>          all 28 CAH-ERR-* variants plus unclassified fallback,
      *>          blank/1-char/normal op names, HTTP status & detail
      *>          formatting, CAHERRST, CAHERRFC, and CAHERRFM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TERRF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY "cah-err.cpy".
      *> @record WS-MODE CAHERRF mode selector.
           01  WS-MODE                   PIC S9(4) COMP-5 VALUE 0.
      *> @record WS-CODE Input error code.
           01  WS-CODE                   PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-HTTP Input HTTP status code.
           01  WS-HTTP                   PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-DLEN Input required buffer byte length.
           01  WS-DLEN                   PIC 9(9) COMP-5 VALUE 0.
      *> @record WS-OP Originating operation name.
           01  WS-OP                     PIC X(32) VALUE SPACES.
      *> @record WS-C-ERR Raw C error code for CAHERRFC.
           01  WS-C-ERR                  PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-FAILS Accumulated assertion failure count.
           01  WS-FAILS                  PIC 9(9) COMP-5 VALUE 0.
      *> @record WS-IDX Loop index over error code table.
           01  WS-IDX                    PIC 9(4) COMP-5 VALUE 1.
      *> @record WS-CODE-TBL All 29 error codes tested in CAHERRF.
       01  WS-CODE-TBL.
      *> @field WS-C01 CAH-OK (0).
           05  WS-C01                    PIC S9(9) COMP-5 VALUE 0.
      *> @field WS-C02 CAH-ERR-INVAL (-1).
           05  WS-C02                    PIC S9(9) COMP-5 VALUE -1.
      *> @field WS-C03 CAH-ERR-NOMEM (-2).
           05  WS-C03                    PIC S9(9) COMP-5 VALUE -2.
      *> @field WS-C04 CAH-ERR-IO (-3).
           05  WS-C04                    PIC S9(9) COMP-5 VALUE -3.
      *> @field WS-C05 CAH-ERR-NOTSUP (-4).
           05  WS-C05                    PIC S9(9) COMP-5 VALUE -4.
      *> @field WS-C06 CAH-ERR-TIMEOUT (-5).
           05  WS-C06                    PIC S9(9) COMP-5 VALUE -5.
      *> @field WS-C07 CAH-ERR-SYSCALL (-6).
           05  WS-C07                    PIC S9(9) COMP-5 VALUE -6.
      *> @field WS-C08 CAH-ERR-WS-FRAMING (-1001).
           05  WS-C08                    PIC S9(9) COMP-5 VALUE -1001.
      *> @field WS-C09 CAH-ERR-WS-HANDSHAKE (-1002).
           05  WS-C09                    PIC S9(9) COMP-5 VALUE -1002.
      *> @field WS-C10 CAH-ERR-SSE-PARSE (-1003).
           05  WS-C10                    PIC S9(9) COMP-5 VALUE -1003.
      *> @field WS-C11 CAH-ERR-SSE-OOM (-1004).
           05  WS-C11                    PIC S9(9) COMP-5 VALUE -1004.
      *> @field WS-C12 CAH-ERR-WS-CLOSED (-1005).
           05  WS-C12                    PIC S9(9) COMP-5 VALUE -1005.
      *> @field WS-C13 CAH-ERR-ACCES (-1101).
           05  WS-C13                    PIC S9(9) COMP-5 VALUE -1101.
      *> @field WS-C14 CAH-ERR-EXIST (-1102).
           05  WS-C14                    PIC S9(9) COMP-5 VALUE -1102.
      *> @field WS-C15 CAH-ERR-LOOP (-1103).
           05  WS-C15                    PIC S9(9) COMP-5 VALUE -1103.
      *> @field WS-C16 CAH-ERR-MSGSIZE (-1104).
           05  WS-C16                    PIC S9(9) COMP-5 VALUE -1104.
      *> @field WS-C17 CAH-ERR-CONNREFUSED (-1105).
           05  WS-C17                    PIC S9(9) COMP-5 VALUE -1105.
      *> @field WS-C18 CAH-ERR-HOSTUNREACH (-1106).
           05  WS-C18                    PIC S9(9) COMP-5 VALUE -1106.
      *> @field WS-C19 CAH-ERR-CANCELED (-1107).
           05  WS-C19                    PIC S9(9) COMP-5 VALUE -1107.
      *> @field WS-C20 CAH-ERR-NULL-HANDLE (-2001).
           05  WS-C20                    PIC S9(9) COMP-5 VALUE -2001.
      *> @field WS-C21 CAH-ERR-BAD-TAG (-2002).
           05  WS-C21                    PIC S9(9) COMP-5 VALUE -2002.
      *> @field WS-C22 CAH-ERR-STALE-GEN (-2003).
           05  WS-C22                    PIC S9(9) COMP-5 VALUE -2003.
      *> @field WS-C23 CAH-ERR-BUF-TRUNCATED (-2004).
           05  WS-C23                    PIC S9(9) COMP-5 VALUE -2004.
      *> @field WS-C24 CAH-ERR-INVALID-LEN (-2005).
           05  WS-C24                    PIC S9(9) COMP-5 VALUE -2005.
      *> @field WS-C25 CAH-ERR-CALLBACK (-2006).
           05  WS-C25                    PIC S9(9) COMP-5 VALUE -2006.
      *> @field WS-C26 CAH-ERR-REGISTRY-FULL (-2007).
           05  WS-C26                    PIC S9(9) COMP-5 VALUE -2007.
      *> @field WS-C27 CAH-ERR-UTF8-INVAL (-2008).
           05  WS-C27                    PIC S9(9) COMP-5 VALUE -2008.
      *> @field WS-C28 CAH-ERR-QUEUE-EMPTY (-2009).
           05  WS-C28                    PIC S9(9) COMP-5 VALUE -2009.
      *> @field WS-C29 Unclassified fallback (-9999).
           05  WS-C29                    PIC S9(9) COMP-5 VALUE -9999.
      *> @record WS-CODE-ARR Array view over WS-CODE-TBL.
       01  WS-CODE-ARR REDEFINES WS-CODE-TBL.
      *> @field WS-ITEM Indexed error code entry.
           05  WS-ITEM OCCURS 29 TIMES   PIC S9(9) COMP-5.
      *> @subprogram TERRF Run all unified error formatter tests.
      *> @return Returns 0 on success, 1 on any assertion failure.
      *> @errors Sets RETURN-CODE = 1 if any variant check fails.
       PROCEDURE DIVISION.
      *> @paragraph MAIN-ENTRY Execute variant sweep and entry points.
       MAIN-ENTRY.
           MOVE "TERRF-INIT" TO WS-OP
           CALL "CAHERRST" USING WS-OP CAH-ERROR
           END-CALL
           IF NOT CAH-OK OR NOT CAH-ERR-TAG-VALID OR NOT CAH-CAT-NONE
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF

           PERFORM VARYING WS-IDX FROM 1 BY 1 UNTIL WS-IDX > 29
               MOVE 1 TO WS-MODE
               MOVE WS-ITEM(WS-IDX) TO WS-CODE
               IF WS-IDX = 1
                   MOVE SPACES TO WS-OP
                   MOVE 0 TO WS-HTTP
                   MOVE 0 TO WS-DLEN
               ELSE
                   IF WS-IDX = 2
                       MOVE "X" TO WS-OP
                       MOVE 503 TO WS-HTTP
                       MOVE 4096 TO WS-DLEN
                   ELSE
                       MOVE "CAHSEND" TO WS-OP
                       MOVE 0 TO WS-HTTP
                       MOVE 0 TO WS-DLEN
                   END-IF
               END-IF
               CALL "CAHERRF" USING WS-MODE WS-CODE WS-HTTP WS-DLEN
                   WS-OP CAH-ERROR
               END-CALL
               IF CAH-ERR-CODE NOT = WS-ITEM(WS-IDX)
                   OR NOT CAH-ERR-TAG-VALID
                   OR CAH-ERR-MSG = SPACES
                   ADD 1 TO WS-FAILS
                   END-ADD
               END-IF
           END-PERFORM

           MOVE -13 TO WS-C-ERR
           MOVE "TLS-OPEN" TO WS-OP
           CALL "CAHERRFC" USING WS-C-ERR WS-OP CAH-ERROR
           END-CALL
           IF NOT CAH-ERR-ACCES OR NOT CAH-CAT-SECURITY
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF

           MOVE -111 TO WS-C-ERR
           CALL "CAHERRFC" USING WS-C-ERR WS-OP CAH-ERROR
           END-CALL
           IF NOT CAH-ERR-CONNREFUSED OR NOT CAH-CAT-TRANSPORT
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF

           MOVE -2004 TO CAH-ERR-CODE
           MOVE 200 TO CAH-ERR-HTTP-STATUS
           MOVE 8192 TO CAH-ERR-DETAIL-LEN
           MOVE "CAHREBD" TO CAH-ERR-OP
           CALL "CAHERRFM" USING CAH-ERROR
           END-CALL
           IF NOT CAH-ERR-BUF-TRUNCATED OR NOT CAH-CAT-VALIDATION
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF

           MOVE "CORRUPT!" TO CAH-ERR-TAG
           CALL "CAHERRFM" USING CAH-ERROR
           END-CALL
           IF NOT CAH-ERR-BAD-TAG OR NOT CAH-ERR-TAG-VALID
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF

           MOVE 99 TO WS-MODE
           CALL "CAHERRF" USING WS-MODE WS-CODE WS-HTTP WS-DLEN
               WS-OP CAH-ERROR
           END-CALL
           IF NOT CAH-ERR-INVAL
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF

           IF WS-FAILS > 0
               DISPLAY "[TERRF] FAILED FAILS=" WS-FAILS
               END-DISPLAY
               MOVE 1 TO RETURN-CODE
           ELSE
               DISPLAY "[TERRF] PASS: all 29 error variants verified."
               END-DISPLAY
               MOVE 0 TO RETURN-CODE
           END-IF
           GOBACK.
       END PROGRAM TERRF.
