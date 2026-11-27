      *> @file THDLBUF.cbl
      *> @brief Unit test suite for strong handle envelopes (CAHTYPV),
      *>        stale-gen/double-free safety, binary NULs, truncation,
      *>        and RFC 3629 UTF-8 state machine (CAHSTR).
      *> @module THDLBUF
      *> @details Exercises 100% of functions, lines, and branches in
      *>          CAHTYPV.cbl and CAHSTR.cbl plus registry generation
      *>          protection on live C89 handles.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. THDLBUF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY "cobol-abstract-http.cpy".
      *> @record WS-KIND CAHTYPV check kind.
           01  WS-KIND                   PIC S9(4) COMP-5 VALUE 0.
      *> @record WS-EXP-TAG Expected 8-byte handle tag.
           01  WS-EXP-TAG                PIC X(8) VALUE SPACES.
      *> @record WS-STR-OP CAHSTR operation selector.
           01  WS-STR-OP                 PIC S9(4) COMP-5 VALUE 0.
      *> @record WS-SAVED-SLOT Saved slot index for stale-gen test.
           01  WS-SAVED-SLOT             PIC 9(9) COMP-5 VALUE 0.
      *> @record WS-SAVED-GEN Saved generation for stale-gen test.
           01  WS-SAVED-GEN              PIC 9(9) COMP-5 VALUE 0.
      *> @record WS-FAILS Accumulated failure count.
           01  WS-FAILS                  PIC 9(9) COMP-5 VALUE 0.
      *> @record WS-SRC-DESC Source CAH-BUF-DESC for CAHSTR tests.
       01  WS-SRC-DESC.
      *> @field WS-STAG Magic tag.
           05  WS-STAG                   PIC X(8) VALUE "CAHBUF01".
      *> @field WS-SLEN Active length.
           05  WS-SLEN                   PIC 9(9) COMP-5 VALUE 0.
      *> @field WS-SCAP Capacity.
           05  WS-SCAP                   PIC 9(9) COMP-5 VALUE 64.
      *> @field WS-STRM Trim mode.
           05  WS-STRM                   PIC 9(4) COMP-5 VALUE 0.
      *> @field WS-SPAD Alignment pad.
           05  WS-SPAD                   PIC 9(4) COMP-5 VALUE 0.
      *> @record WS-DST-DESC Destination CAH-BUF-DESC for CAHSTR tests.
       01  WS-DST-DESC.
      *> @field WS-DTAG Magic tag.
           05  WS-DTAG                   PIC X(8) VALUE "CAHBUF01".
      *> @field WS-DLEN Resulting length.
           05  WS-DLEN                   PIC 9(9) COMP-5 VALUE 0.
      *> @field WS-DCAP Capacity.
           05  WS-DCAP                   PIC 9(9) COMP-5 VALUE 64.
      *> @field WS-DTRM Pad mode.
           05  WS-DTRM                   PIC 9(4) COMP-5 VALUE 0.
      *> @field WS-DPAD Alignment pad.
           05  WS-DPAD                   PIC 9(4) COMP-5 VALUE 0.
      *> @record WS-SRC-BUF Source byte storage.
       01  WS-SRC-BUF                    PIC X(64) VALUE SPACES.
      *> @record WS-DST-BUF Destination byte storage.
       01  WS-DST-BUF                    PIC X(64) VALUE SPACES.
      *> @subprogram THDLBUF Execute handle and buffer safety suite.
      *> @return Returns 0 when all assertions pass, else 1.
      *> @errors Sets RETURN-CODE = 1 on any safety check failure.
       PROCEDURE DIVISION.
      *> @paragraph MAIN-ENTRY Run CAHTYPV, CAHSTR, and stale-gen tests.
       MAIN-ENTRY.
           PERFORM TEST-CAHTYPV
           PERFORM TEST-CAHSTR-OPS
           PERFORM TEST-UTF8-MATRIX
           PERFORM TEST-HANDLE-GENERATIONS
           IF WS-FAILS > 0
               DISPLAY "[THDLBUF] FAILED FAILS=" WS-FAILS
               END-DISPLAY
               MOVE 1 TO RETURN-CODE
           ELSE
               DISPLAY "[THDLBUF] PASS: handle & buffer safety 100%."
               END-DISPLAY
               MOVE 0 TO RETURN-CODE
           END-IF
           GOBACK.

      *> @paragraph TEST-CAHTYPV Exercise all CAHTYPV check modes.
       TEST-CAHTYPV.
           MOVE 1 TO WS-KIND
           MOVE "CAHCLI01" TO WS-EXP-TAG
           CALL "CAHTYPV" USING WS-KIND WS-EXP-TAG CAH-CLIENT-HDL
               CAH-ERROR
           END-CALL
           IF NOT CAH-OK
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF

           CALL "CAHTYPV" USING WS-KIND WS-EXP-TAG CAH-REQ-HDL
               CAH-ERROR
           END-CALL
           IF NOT CAH-ERR-BAD-TAG
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF

           MOVE 2 TO WS-KIND
           CALL "CAHTYPV" USING WS-KIND WS-EXP-TAG CAH-REQ-HDL
               CAH-ERROR
           END-CALL
           IF NOT CAH-ERR-BAD-TAG
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF

           MOVE 0 TO CAH-CLI-SLOT
           MOVE 1 TO CAH-CLI-GEN
           CALL "CAHTYPV" USING WS-KIND WS-EXP-TAG CAH-CLIENT-HDL
               CAH-ERROR
           END-CALL
           IF NOT CAH-ERR-NULL-HANDLE
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF

           MOVE 1 TO CAH-CLI-SLOT
           MOVE 0 TO CAH-CLI-GEN
           CALL "CAHTYPV" USING WS-KIND WS-EXP-TAG CAH-CLIENT-HDL
               CAH-ERROR
           END-CALL
           IF NOT CAH-ERR-NULL-HANDLE
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF

           MOVE 1 TO CAH-CLI-SLOT
           MOVE 1 TO CAH-CLI-GEN
           CALL "CAHTYPV" USING WS-KIND WS-EXP-TAG CAH-CLIENT-HDL
               CAH-ERROR
           END-CALL
           IF NOT CAH-OK
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF
           MOVE 0 TO CAH-CLI-SLOT
           MOVE 0 TO CAH-CLI-GEN

           MOVE 3 TO WS-KIND
           MOVE "BADBUF01" TO WS-STAG
           CALL "CAHTYPV" USING WS-KIND WS-EXP-TAG WS-SRC-DESC
               CAH-ERROR
           END-CALL
           IF NOT CAH-ERR-BAD-TAG
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF

           MOVE "CAHBUF01" TO WS-STAG
           MOVE 20 TO WS-SLEN
           MOVE 10 TO WS-SCAP
           CALL "CAHTYPV" USING WS-KIND WS-EXP-TAG WS-SRC-DESC
               CAH-ERROR
           END-CALL
           IF NOT CAH-ERR-INVALID-LEN OR CAH-ERR-DETAIL-LEN NOT = 20
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF

           MOVE 5 TO WS-SLEN
           MOVE 10 TO WS-SCAP
           MOVE 9 TO WS-STRM
           CALL "CAHTYPV" USING WS-KIND WS-EXP-TAG WS-SRC-DESC
               CAH-ERROR
           END-CALL
           IF NOT CAH-ERR-INVAL
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF

           MOVE 1 TO WS-STRM
           CALL "CAHTYPV" USING WS-KIND WS-EXP-TAG WS-SRC-DESC
               CAH-ERROR
           END-CALL
           IF NOT CAH-OK
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF

           MOVE 99 TO WS-KIND
           CALL "CAHTYPV" USING WS-KIND WS-EXP-TAG WS-SRC-DESC
               CAH-ERROR
           END-CALL
           IF NOT CAH-ERR-INVAL
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF.

      *> @paragraph TEST-CAHSTR-OPS Exercise CAHSTR measure & copy ops.
       TEST-CAHSTR-OPS.
           MOVE "BADSRC01" TO WS-STAG
           MOVE 1 TO WS-STR-OP
           CALL "CAHSTR" USING WS-STR-OP WS-SRC-DESC WS-SRC-BUF
               WS-DST-DESC WS-DST-BUF CAH-ERROR
           END-CALL
           IF NOT CAH-ERR-BAD-TAG
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF
           MOVE "CAHBUF01" TO WS-STAG

           MOVE 99 TO WS-STR-OP
           CALL "CAHSTR" USING WS-STR-OP WS-SRC-DESC WS-SRC-BUF
               WS-DST-DESC WS-DST-BUF CAH-ERROR
           END-CALL
           IF NOT CAH-ERR-INVAL
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF

           MOVE 1 TO WS-STR-OP
           MOVE X"4100422020" TO WS-SRC-BUF(1:5)
           MOVE 5 TO WS-SLEN
           MOVE 64 TO WS-SCAP
           MOVE 0 TO WS-STRM
           CALL "CAHSTR" USING WS-STR-OP WS-SRC-DESC WS-SRC-BUF
               WS-DST-DESC WS-DST-BUF CAH-ERROR
           END-CALL
           IF NOT CAH-OK OR WS-SLEN NOT = 5
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF

           MOVE "abc     " TO WS-SRC-BUF(1:8)
           MOVE 8 TO WS-SLEN
           MOVE 1 TO WS-STRM
           CALL "CAHSTR" USING WS-STR-OP WS-SRC-DESC WS-SRC-BUF
               WS-DST-DESC WS-DST-BUF CAH-ERROR
           END-CALL
           IF NOT CAH-OK OR WS-SLEN NOT = 3
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF

           MOVE SPACES TO WS-SRC-BUF
           MOVE 0 TO WS-SLEN
           MOVE 8 TO WS-SCAP
           MOVE 1 TO WS-STRM
           CALL "CAHSTR" USING WS-STR-OP WS-SRC-DESC WS-SRC-BUF
               WS-DST-DESC WS-DST-BUF CAH-ERROR
           END-CALL
           IF NOT CAH-OK OR WS-SLEN NOT = 0
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF

           MOVE "ok  " TO WS-SRC-BUF(1:4)
           MOVE 4 TO WS-SLEN
           MOVE 2 TO WS-STRM
           CALL "CAHSTR" USING WS-STR-OP WS-SRC-DESC WS-SRC-BUF
               WS-DST-DESC WS-DST-BUF CAH-ERROR
           END-CALL
           IF NOT CAH-OK OR WS-SLEN NOT = 2
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF

           MOVE 2 TO WS-STR-OP
           MOVE "BADDST01" TO WS-DTAG
           CALL "CAHSTR" USING WS-STR-OP WS-SRC-DESC WS-SRC-BUF
               WS-DST-DESC WS-DST-BUF CAH-ERROR
           END-CALL
           IF NOT CAH-ERR-BAD-TAG
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF
           MOVE "CAHBUF01" TO WS-DTAG

           MOVE X"FF" TO WS-SRC-BUF(1:1)
           MOVE 1 TO WS-SLEN
           MOVE 2 TO WS-STRM
           CALL "CAHSTR" USING WS-STR-OP WS-SRC-DESC WS-SRC-BUF
               WS-DST-DESC WS-DST-BUF CAH-ERROR
           END-CALL
           IF NOT CAH-ERR-UTF8-INVAL
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF

           MOVE SPACES TO WS-SRC-BUF
           MOVE 0 TO WS-SLEN
           MOVE 4 TO WS-SCAP
           MOVE 0 TO WS-STRM
           MOVE 8 TO WS-DCAP
           MOVE 1 TO WS-DTRM
           MOVE ALL "Z" TO WS-DST-BUF(1:8)
           CALL "CAHSTR" USING WS-STR-OP WS-SRC-DESC WS-SRC-BUF
               WS-DST-DESC WS-DST-BUF CAH-ERROR
           END-CALL
           IF NOT CAH-OK OR WS-DLEN NOT = 0
               OR WS-DST-BUF(1:8) NOT = SPACES
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF

           MOVE "ABCD" TO WS-SRC-BUF(1:4)
           MOVE 4 TO WS-SLEN
           MOVE 4 TO WS-DCAP
           MOVE 1 TO WS-DTRM
           CALL "CAHSTR" USING WS-STR-OP WS-SRC-DESC WS-SRC-BUF
               WS-DST-DESC WS-DST-BUF CAH-ERROR
           END-CALL
           IF NOT CAH-OK OR WS-DLEN NOT = 4
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF

           MOVE 8 TO WS-DCAP
           MOVE 0 TO WS-DTRM
           CALL "CAHSTR" USING WS-STR-OP WS-SRC-DESC WS-SRC-BUF
               WS-DST-DESC WS-DST-BUF CAH-ERROR
           END-CALL
           IF NOT CAH-OK OR WS-DLEN NOT = 4
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF

           MOVE "0123456789" TO WS-SRC-BUF(1:10)
           MOVE 10 TO WS-SLEN
           MOVE 64 TO WS-SCAP
           MOVE 4 TO WS-DCAP
           CALL "CAHSTR" USING WS-STR-OP WS-SRC-DESC WS-SRC-BUF
               WS-DST-DESC WS-DST-BUF CAH-ERROR
           END-CALL
           IF NOT CAH-ERR-BUF-TRUNCATED OR CAH-ERR-DETAIL-LEN NOT = 10
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF

           MOVE 0 TO WS-DLEN
           MOVE 0 TO WS-DCAP
           CALL "CAHSTR" USING WS-STR-OP WS-SRC-DESC WS-SRC-BUF
               WS-DST-DESC WS-DST-BUF CAH-ERROR
           END-CALL
           IF NOT CAH-ERR-BUF-TRUNCATED OR WS-DLEN NOT = 0
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF.

      *> @paragraph TEST-UTF8-MATRIX Exercise all RFC 3629 UTF-8 arms.
       TEST-UTF8-MATRIX.
           MOVE 3 TO WS-STR-OP
           MOVE 0 TO WS-STRM
           MOVE 64 TO WS-SCAP
           MOVE X"41C3A9E0A080E282ACEE8080ED9FBF"
               TO WS-SRC-BUF(1:15)
           MOVE X"F0908080F1808080F48FBFBF"
               TO WS-SRC-BUF(16:12)
           MOVE 27 TO WS-SLEN
           CALL "CAHSTR" USING WS-STR-OP WS-SRC-DESC WS-SRC-BUF
               WS-DST-DESC WS-DST-BUF CAH-ERROR
           END-CALL
           IF NOT CAH-OK
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF

           MOVE X"C080" TO WS-SRC-BUF(1:2)
           MOVE 2 TO WS-SLEN
           CALL "CAHSTR" USING WS-STR-OP WS-SRC-DESC WS-SRC-BUF
               WS-DST-DESC WS-DST-BUF CAH-ERROR
           END-CALL
           IF NOT CAH-ERR-UTF8-INVAL
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF

           MOVE X"E08080" TO WS-SRC-BUF(1:3)
           MOVE 3 TO WS-SLEN
           CALL "CAHSTR" USING WS-STR-OP WS-SRC-DESC WS-SRC-BUF
               WS-DST-DESC WS-DST-BUF CAH-ERROR
           END-CALL
           IF NOT CAH-ERR-UTF8-INVAL
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF

           MOVE X"EDA080" TO WS-SRC-BUF(1:3)
           MOVE 3 TO WS-SLEN
           CALL "CAHSTR" USING WS-STR-OP WS-SRC-DESC WS-SRC-BUF
               WS-DST-DESC WS-DST-BUF CAH-ERROR
           END-CALL
           IF NOT CAH-ERR-UTF8-INVAL
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF

           MOVE X"C3" TO WS-SRC-BUF(1:1)
           MOVE 1 TO WS-SLEN
           CALL "CAHSTR" USING WS-STR-OP WS-SRC-DESC WS-SRC-BUF
               WS-DST-DESC WS-DST-BUF CAH-ERROR
           END-CALL
           IF NOT CAH-ERR-UTF8-INVAL
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF.

      *> @paragraph TEST-HANDLE-GENERATIONS Verify stale-gen checks.
       TEST-HANDLE-GENERATIONS.
           CALL "CAHGINIT" USING CAH-ERROR
           END-CALL
           CALL "CAHCFGC" USING CAH-CONFIG-HDL CAH-ERROR
           END-CALL
           IF NOT CAH-OK OR CAH-CFG-SLOT = 0
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF
           MOVE CAH-CFG-SLOT TO WS-SAVED-SLOT
           MOVE CAH-CFG-GEN TO WS-SAVED-GEN
           CALL "CAHCFGD" USING CAH-CONFIG-HDL CAH-ERROR
           END-CALL
           IF NOT CAH-OK OR CAH-CFG-SLOT NOT = 0
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF
           CALL "CAHCFGD" USING CAH-CONFIG-HDL CAH-ERROR
           END-CALL
           IF NOT CAH-ERR-STALE-GEN
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF
           MOVE WS-SAVED-SLOT TO CAH-CFG-SLOT
           MOVE WS-SAVED-GEN TO CAH-CFG-GEN
           CALL "CAHCFGD" USING CAH-CONFIG-HDL CAH-ERROR
           END-CALL
           IF NOT CAH-ERR-STALE-GEN
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF
           CALL "CAHGCLNP" USING CAH-ERROR
           END-CALL.
       END PROGRAM THDLBUF.
