      *> @file TGENABI.cbl
      *> @brief Runtime cross-language C89 sizeof/offsetof vs COBOL
      *>        BYTE-LENGTH/ADDRESS-OF ABI parity test suite.
      *> @module TGENABI
      *> @details Verifies that every concrete struct in generated/
      *>          c_abstract_http.cpy and wire envelope in include/
      *>          matches C89 sizeof and offsetof byte-for-byte.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TGENABI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY "c_abstract_http.cpy".
       COPY "cobol-abstract-http.cpy".
      *> @record WS-ID Struct selector passed to C ABI oracle.
       01  WS-ID                         PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-FID Field selector passed to C ABI oracle.
       01  WS-FID                        PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-C-SZ Native C sizeof/offsetof returned by oracle.
       01  WS-C-SZ                       PIC 9(9) COMP-5 VALUE 0.
      *> @record WS-COB-SZ COBOL BYTE-LENGTH or pointer offset.
       01  WS-COB-SZ                     PIC 9(9) COMP-5 VALUE 0.
      *> @record WS-RC Return status from C ABI oracle call.
       01  WS-RC                         PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-FAILS Accumulated ABI mismatch count.
       01  WS-FAILS                      PIC 9(9) COMP-5 VALUE 0.
      *> @record WS-BASE-PTR Base record address pointer.
       01  WS-BASE-PTR                   USAGE POINTER.
      *> @record WS-FLD-PTR Member field address pointer.
       01  WS-FLD-PTR                    USAGE POINTER.
      *> @subprogram TGENABI Execute all ABI size and offset checks.
      *> @return Returns 0 when all 34 ABI assertions pass.
      *> @errors Exits with status 1 if any size or offset mismatches.
       PROCEDURE DIVISION.
      *> @paragraph MAIN-ENTRY Run struct sizeof and field offset suite.
       MAIN-ENTRY.
           MOVE FUNCTION BYTE-LENGTH(HTTP-HEADER) TO WS-COB-SZ
           MOVE 1 TO WS-ID
           PERFORM CHECK-SIZE
           MOVE FUNCTION BYTE-LENGTH(HTTP-HEADERS) TO WS-COB-SZ
           MOVE 2 TO WS-ID
           PERFORM CHECK-SIZE
           MOVE FUNCTION BYTE-LENGTH(HTTP-COOKIE) TO WS-COB-SZ
           MOVE 3 TO WS-ID
           PERFORM CHECK-SIZE
           MOVE FUNCTION BYTE-LENGTH(HTTP-COOKIE-JAR) TO WS-COB-SZ
           MOVE 4 TO WS-ID
           PERFORM CHECK-SIZE
           MOVE FUNCTION BYTE-LENGTH(HTTP-PART) TO WS-COB-SZ
           MOVE 5 TO WS-ID
           PERFORM CHECK-SIZE
           MOVE FUNCTION BYTE-LENGTH(HTTP-PARTS) TO WS-COB-SZ
           MOVE 6 TO WS-ID
           PERFORM CHECK-SIZE
           MOVE FUNCTION BYTE-LENGTH(HTTP-REQUEST) TO WS-COB-SZ
           MOVE 7 TO WS-ID
           PERFORM CHECK-SIZE
           MOVE FUNCTION BYTE-LENGTH(HTTP-RESPONSE) TO WS-COB-SZ
           MOVE 8 TO WS-ID
           PERFORM CHECK-SIZE
           MOVE FUNCTION BYTE-LENGTH(HTTP-CONFIG) TO WS-COB-SZ
           MOVE 9 TO WS-ID
           PERFORM CHECK-SIZE
           MOVE FUNCTION BYTE-LENGTH(HTTP-CLIENT) TO WS-COB-SZ
           MOVE 10 TO WS-ID
           PERFORM CHECK-SIZE
           MOVE FUNCTION BYTE-LENGTH(HTTP-MULTI-REQUEST) TO WS-COB-SZ
           MOVE 11 TO WS-ID
           PERFORM CHECK-SIZE
           MOVE FUNCTION BYTE-LENGTH(HTTP-FUTURE) TO WS-COB-SZ
           MOVE 12 TO WS-ID
           PERFORM CHECK-SIZE
           MOVE FUNCTION BYTE-LENGTH(C-ABSTRACT-HTTP-WS-CONFIG)
               TO WS-COB-SZ
           MOVE 13 TO WS-ID
           PERFORM CHECK-SIZE
           MOVE FUNCTION BYTE-LENGTH(C-ABSTRACT-HTTP-WS-EVENT)
               TO WS-COB-SZ
           MOVE 14 TO WS-ID
           PERFORM CHECK-SIZE
           MOVE FUNCTION BYTE-LENGTH(C-ABSTRACT-HTTP-SSE-CONFIG)
               TO WS-COB-SZ
           MOVE 15 TO WS-ID
           PERFORM CHECK-SIZE
           MOVE FUNCTION BYTE-LENGTH(C-ABSTRACT-HTTP-SSE-EVENT)
               TO WS-COB-SZ
           MOVE 16 TO WS-ID
           PERFORM CHECK-SIZE
           MOVE FUNCTION BYTE-LENGTH(CMP-APP-CONFIG) TO WS-COB-SZ
           MOVE 17 TO WS-ID
           PERFORM CHECK-SIZE
           MOVE FUNCTION BYTE-LENGTH(CMP-PROGRESS-BINDING) TO WS-COB-SZ
           MOVE 18 TO WS-ID
           PERFORM CHECK-SIZE
           MOVE FUNCTION BYTE-LENGTH(CAH-ERROR) TO WS-COB-SZ
           MOVE 19 TO WS-ID
           PERFORM CHECK-SIZE
           MOVE FUNCTION BYTE-LENGTH(CAH-CLIENT-HDL) TO WS-COB-SZ
           MOVE 20 TO WS-ID
           PERFORM CHECK-SIZE
           MOVE FUNCTION BYTE-LENGTH(CAH-BUF-DESC) TO WS-COB-SZ
           MOVE 21 TO WS-ID
           PERFORM CHECK-SIZE
           MOVE FUNCTION BYTE-LENGTH(CAH-EVENT-REC) TO WS-COB-SZ
           MOVE 23 TO WS-ID
           PERFORM CHECK-SIZE
           PERFORM CHECK-OFFSETS
           IF WS-FAILS > 0
               DISPLAY "[TGENABI] FAILED MISMATCHES=" WS-FAILS
               END-DISPLAY
               MOVE 1 TO RETURN-CODE
               GOBACK
           END-IF
           DISPLAY "[TGENABI] PASS: 22 sizes + 12 offsets exact."
           END-DISPLAY
           MOVE 0 TO RETURN-CODE
           GOBACK.
      *> @paragraph CHECK-SIZE Compare WS-COB-SZ with C sizeof(WS-ID).
       CHECK-SIZE.
           CALL "cah_test_abi_sizeof" USING BY VALUE WS-ID
               BY REFERENCE WS-C-SZ RETURNING WS-RC
           END-CALL
           IF WS-RC NOT = 0 OR WS-COB-SZ NOT = WS-C-SZ
               DISPLAY "SIZE MISMATCH ID=" WS-ID " COB=" WS-COB-SZ
                   " C=" WS-C-SZ
               END-DISPLAY
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF.
      *> @paragraph CHECK-OFFSETS Compare COBOL field offsets with C.
       CHECK-OFFSETS.
           SET WS-BASE-PTR TO ADDRESS OF HTTP-REQUEST
           SET WS-FLD-PTR TO ADDRESS OF URL OF HTTP-REQUEST
           MOVE 7 TO WS-ID
           MOVE 1 TO WS-FID
           PERFORM CHECK-ONE-OFFSET
           SET WS-FLD-PTR TO ADDRESS OF CDD-METHOD OF HTTP-REQUEST
           MOVE 7 TO WS-ID
           MOVE 2 TO WS-FID
           PERFORM CHECK-ONE-OFFSET
           SET WS-FLD-PTR TO ADDRESS OF BODY-LEN OF HTTP-REQUEST
           MOVE 7 TO WS-ID
           MOVE 3 TO WS-FID
           PERFORM CHECK-ONE-OFFSET
           SET WS-BASE-PTR TO ADDRESS OF HTTP-RESPONSE
           SET WS-FLD-PTR TO ADDRESS OF STATUS-CODE OF HTTP-RESPONSE
           MOVE 8 TO WS-ID
           MOVE 1 TO WS-FID
           PERFORM CHECK-ONE-OFFSET
           SET WS-FLD-PTR TO ADDRESS OF BODY-LEN OF HTTP-RESPONSE
           MOVE 8 TO WS-ID
           MOVE 2 TO WS-FID
           PERFORM CHECK-ONE-OFFSET
           SET WS-BASE-PTR TO ADDRESS OF C-ABSTRACT-HTTP-WS-EVENT
           SET WS-FLD-PTR
               TO ADDRESS OF OPCODE OF C-ABSTRACT-HTTP-WS-EVENT
           MOVE 14 TO WS-ID
           MOVE 1 TO WS-FID
           PERFORM CHECK-ONE-OFFSET
           SET WS-FLD-PTR
               TO ADDRESS OF PAYLOAD-LEN OF C-ABSTRACT-HTTP-WS-EVENT
           MOVE 14 TO WS-ID
           MOVE 2 TO WS-FID
           PERFORM CHECK-ONE-OFFSET
           SET WS-BASE-PTR TO ADDRESS OF C-ABSTRACT-HTTP-SSE-EVENT
           SET WS-FLD-PTR
               TO ADDRESS OF CDD-EVENT OF C-ABSTRACT-HTTP-SSE-EVENT
           MOVE 16 TO WS-ID
           MOVE 1 TO WS-FID
           PERFORM CHECK-ONE-OFFSET
           SET WS-FLD-PTR
               TO ADDRESS OF DATA-LEN OF C-ABSTRACT-HTTP-SSE-EVENT
           MOVE 16 TO WS-ID
           MOVE 2 TO WS-FID
           PERFORM CHECK-ONE-OFFSET
           SET WS-BASE-PTR TO ADDRESS OF CAH-ERROR
           SET WS-FLD-PTR TO ADDRESS OF CAH-ERR-CODE OF CAH-ERROR
           MOVE 19 TO WS-ID
           MOVE 1 TO WS-FID
           PERFORM CHECK-ONE-OFFSET
           SET WS-FLD-PTR TO ADDRESS OF CAH-ERR-OP OF CAH-ERROR
           MOVE 19 TO WS-ID
           MOVE 4 TO WS-FID
           PERFORM CHECK-ONE-OFFSET
           SET WS-FLD-PTR TO ADDRESS OF CAH-ERR-MSG OF CAH-ERROR
           MOVE 19 TO WS-ID
           MOVE 5 TO WS-FID
           PERFORM CHECK-ONE-OFFSET.
      *> @paragraph CHECK-ONE-OFFSET Compare WS-COB-SZ with offsetof.
       CHECK-ONE-OFFSET.
           CALL "cah_test_abi_ptr_diff" USING
               BY VALUE WS-BASE-PTR
               BY VALUE WS-FLD-PTR
               BY REFERENCE WS-COB-SZ RETURNING WS-RC
           END-CALL
           IF WS-RC NOT = 0
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF
           CALL "cah_test_abi_offsetof" USING BY VALUE WS-ID
               BY VALUE WS-FID BY REFERENCE WS-C-SZ RETURNING WS-RC
           END-CALL
           IF WS-RC NOT = 0 OR WS-COB-SZ NOT = WS-C-SZ
               DISPLAY "OFFSET MISMATCH ID=" WS-ID "/" WS-FID
                   " COB=" WS-COB-SZ " C=" WS-C-SZ
               END-DISPLAY
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF.
       END PROGRAM TGENABI.
