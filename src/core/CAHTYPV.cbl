      *> @file CAHTYPV.cbl
      *> @brief Runtime strong-typing validator for handles and buffers.
      *> @module CAHTYPV
      *> @details Validates 8-byte magic tags, non-zero slot/generation
      *>          invariants on 24-byte domain handles, and LEN <= CAP
      *>          bounds on 20-byte CAH-BUF-DESC records before FFI use.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHTYPV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-ERR-MODE Error formatter mode (0=reset, 1=set+fmt).
       01  WS-ERR-MODE                   PIC S9(4) COMP-5 VALUE 0.
      *> @record WS-ERR-CODE Error code to report.
       01  WS-ERR-CODE                   PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-ZERO-HTTP Zero HTTP status constant.
       01  WS-ZERO-HTTP                  PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-DETAIL-LEN Detail length for error reporting.
       01  WS-DETAIL-LEN                 PIC 9(9) COMP-5 VALUE 0.
      *> @record WS-OP-NAME Operation identifier for CAHERRF.
       01  WS-OP-NAME                    PIC X(32) VALUE "CAHTYPV".
       LINKAGE SECTION.
      *> @record LS-CHECK-KIND Check selector (1=init-tag,2=live,3=buf).
       01  LS-CHECK-KIND                 PIC S9(4) COMP-5.
      *> @record LS-EXPECTED-TAG Expected 8-byte magic tag string.
       01  LS-EXPECTED-TAG               PIC X(8).
      *> @record LS-TARGET-RAW Generic overlay on handle or buf header.
       01  LS-TARGET-RAW.
      *> @field LS-TGT-TAG Actual 8-byte magic tag at offset 0.
           05  LS-TGT-TAG                PIC X(8).
      *> @field LS-TGT-U32-A Slot or LEN at offset 8.
           05  LS-TGT-U32-A              PIC 9(9) COMP-5.
      *> @field LS-TGT-U32-B Generation or CAP at offset 12.
           05  LS-TGT-U32-B              PIC 9(9) COMP-5.
      *> @field LS-TGT-U16-C Trim mode or pointer bytes at offset 16.
           05  LS-TGT-U16-C              PIC 9(4) COMP-5.
      *> @field LS-TGT-U16-D Padding or pointer bytes at offset 18.
           05  LS-TGT-U16-D              PIC 9(4) COMP-5.
       COPY "cah-err.cpy".
      *> @subprogram CAHTYPV Validate handle or buffer envelope safety.
      *> @param LS-CHECK-KIND Mode (1=tag-only, 2=live-hdl, 3=buf-desc).
      *> @param LS-EXPECTED-TAG Expected 8-byte domain magic tag.
      *> @param LS-TARGET-RAW Handle or CAH-BUF-DESC record to verify.
      *> @param CAH-ERROR Unified error output record.
      *> @return Sets CAH-OK when valid; specific CAH-ERR-* on failure.
      *> @errors CAH-ERR-BAD-TAG, CAH-ERR-NULL-HANDLE,
      *>         CAH-ERR-INVALID-LEN, or CAH-ERR-INVAL.
       PROCEDURE DIVISION USING LS-CHECK-KIND LS-EXPECTED-TAG
           LS-TARGET-RAW CAH-ERROR.
      *> @paragraph MAIN-ENTRY Dispatch tag, live-handle, or buf check.
       MAIN-ENTRY.
           MOVE 0 TO WS-DETAIL-LEN
           EVALUATE LS-CHECK-KIND
               WHEN 1
                   PERFORM CHECK-TAG-ONLY
               WHEN 2
                   PERFORM CHECK-LIVE-HANDLE
               WHEN 3
                   PERFORM CHECK-BUF-DESC
               WHEN OTHER
                   MOVE 1 TO WS-ERR-MODE
                   MOVE -1 TO WS-ERR-CODE
                   CALL "CAHERRF" USING WS-ERR-MODE WS-ERR-CODE
                       WS-ZERO-HTTP WS-DETAIL-LEN WS-OP-NAME CAH-ERROR
                   END-CALL
           END-EVALUATE
           GOBACK.
      *> @paragraph CHECK-TAG-ONLY Verify 8-byte magic tag equality.
       CHECK-TAG-ONLY.
           IF LS-TGT-TAG NOT = LS-EXPECTED-TAG
               MOVE 1 TO WS-ERR-MODE
               MOVE -2002 TO WS-ERR-CODE
           ELSE
               MOVE 0 TO WS-ERR-MODE
               MOVE 0 TO WS-ERR-CODE
           END-IF
           CALL "CAHERRF" USING WS-ERR-MODE WS-ERR-CODE WS-ZERO-HTTP
               WS-DETAIL-LEN WS-OP-NAME CAH-ERROR
           END-CALL.
      *> @paragraph CHECK-LIVE-HANDLE Verify tag and non-zero slot+gen.
       CHECK-LIVE-HANDLE.
           IF LS-TGT-TAG NOT = LS-EXPECTED-TAG
               MOVE 1 TO WS-ERR-MODE
               MOVE -2002 TO WS-ERR-CODE
           ELSE
               IF LS-TGT-U32-A = 0 OR LS-TGT-U32-B = 0
                   MOVE 1 TO WS-ERR-MODE
                   MOVE -2001 TO WS-ERR-CODE
               ELSE
                   MOVE 0 TO WS-ERR-MODE
                   MOVE 0 TO WS-ERR-CODE
               END-IF
           END-IF
           CALL "CAHERRF" USING WS-ERR-MODE WS-ERR-CODE WS-ZERO-HTTP
               WS-DETAIL-LEN WS-OP-NAME CAH-ERROR
           END-CALL.
      *> @paragraph CHECK-BUF-DESC Verify CAHBUF01, LEN<=CAP, trim<=2.
       CHECK-BUF-DESC.
           IF LS-TGT-TAG NOT = "CAHBUF01"
               MOVE 1 TO WS-ERR-MODE
               MOVE -2002 TO WS-ERR-CODE
           ELSE
               IF LS-TGT-U32-A > LS-TGT-U32-B
                   MOVE 1 TO WS-ERR-MODE
                   MOVE -2005 TO WS-ERR-CODE
                   MOVE LS-TGT-U32-A TO WS-DETAIL-LEN
               ELSE
                   IF LS-TGT-U16-C > 2
                       MOVE 1 TO WS-ERR-MODE
                       MOVE -1 TO WS-ERR-CODE
                   ELSE
                       MOVE 0 TO WS-ERR-MODE
                       MOVE 0 TO WS-ERR-CODE
                   END-IF
               END-IF
           END-IF
           CALL "CAHERRF" USING WS-ERR-MODE WS-ERR-CODE WS-ZERO-HTTP
               WS-DETAIL-LEN WS-OP-NAME CAH-ERROR
           END-CALL.
       END PROGRAM CAHTYPV.
