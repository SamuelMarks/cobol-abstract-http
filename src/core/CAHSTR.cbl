      *> @file CAHSTR.cbl
      *> @brief Arbitrary-length COBOL buffer measurement, safe copy
      *>        with truncation reporting, and UTF-8 validation.
      *> @module CAHSTR
      *> @details Provides explicit-length string/binary helpers over
      *>          caller-owned PIC X storage paired with CAH-BUF-DESC
      *>          so payloads of any size pass without fixed limits.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHSTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-ERR-MODE CAHERRF mode (0=reset, 1=set+fmt).
       01  WS-ERR-MODE                   PIC S9(4) COMP-5 VALUE 0.
      *> @record WS-ERR-CODE CAH-ERR-* status code.
       01  WS-ERR-CODE                   PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-ZERO-HTTP Zero HTTP status constant.
       01  WS-ZERO-HTTP                  PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-DETAIL-LEN Required byte length on truncation.
       01  WS-DETAIL-LEN                 PIC 9(9) COMP-5 VALUE 0.
      *> @record WS-OP-NAME Operation label for CAHERRF.
       01  WS-OP-NAME                    PIC X(32) VALUE "CAHSTR".
      *> @record WS-CHK-KIND CAHTYPV check kind (3 = CAH-BUF-DESC).
       01  WS-CHK-KIND                   PIC S9(4) COMP-5 VALUE 3.
      *> @record WS-BUF-TAG Expected CAHBUF01 tag constant.
       01  WS-BUF-TAG                    PIC X(8) VALUE "CAHBUF01".
      *> @record WS-STR-WORK Scratch cursors and UTF-8 state variables.
       01  WS-STR-WORK.
      *> @field WS-IDX 1-based byte scan cursor.
           05  WS-IDX                    PIC 9(9) COMP-5 VALUE 0.
      *> @field WS-EFF-LEN Computed effective byte length.
           05  WS-EFF-LEN                PIC 9(9) COMP-5 VALUE 0.
      *> @field WS-COPY-LEN Clamped byte count to copy.
           05  WS-COPY-LEN               PIC 9(9) COMP-5 VALUE 0.
      *> @field WS-PAD-LEN Remaining tail bytes to space-fill.
           05  WS-PAD-LEN                PIC 9(9) COMP-5 VALUE 0.
      *> @field WS-UTF8-REM Expected UTF-8 continuation byte count.
           05  WS-UTF8-REM               PIC 9(4) COMP-5 VALUE 0.
      *> @field WS-B0 Unsigned first byte value (0..255).
           05  WS-B0                     PIC 9(4) COMP-5 VALUE 0.
      *> @field WS-B1 Unsigned continuation byte value (0..255).
           05  WS-B1                     PIC 9(4) COMP-5 VALUE 0.
      *> @field WS-UTF8-BAD Invalid UTF-8 sequence flag.
           05  WS-UTF8-BAD               PIC 9(2) COMP-5 VALUE 0.
      *> @field WS-NEED-LO Minimum legal first continuation byte.
           05  WS-NEED-LO                PIC 9(4) COMP-5 VALUE 128.
      *> @field WS-NEED-HI Maximum legal first continuation byte.
           05  WS-NEED-HI                PIC 9(4) COMP-5 VALUE 191.
      *> @record WS-BYTE-DECODE Single-byte to unsigned integer helper.
       01  WS-BYTE-DECODE.
      *> @field WS-RAW-BYTE Single byte slot.
           05  WS-RAW-BYTE               PIC X(1) VALUE LOW-VALUES.
      *> @field WS-RAW-U8 Native unsigned 8-bit integer overlay.
           05  WS-RAW-U8 REDEFINES WS-RAW-BYTE USAGE BINARY-CHAR
               UNSIGNED.
       LINKAGE SECTION.
      *> @record LS-STR-OP Operation selector (1=measure,2=copy,3=utf8).
       01  LS-STR-OP                     PIC S9(4) COMP-5.
      *> @record LS-SRC-DESC Source buffer descriptor ('CAHBUF01').
       01  LS-SRC-DESC.
      *> @field LS-SRC-TAG Source magic tag ('CAHBUF01').
           05  LS-SRC-TAG                PIC X(8).
      *> @field LS-SRC-LEN Source active byte length.
           05  LS-SRC-LEN                PIC 9(9) COMP-5.
      *> @field LS-SRC-CAP Source byte capacity.
           05  LS-SRC-CAP                PIC 9(9) COMP-5.
      *> @field LS-SRC-TRIM Source trim mode (0=exact,1=trim,2=utf8).
           05  LS-SRC-TRIM               PIC 9(4) COMP-5.
      *> @field LS-SRC-PAD Source descriptor alignment pad.
           05  LS-SRC-PAD                PIC 9(4) COMP-5.
      *> @record LS-SRC-DATA Caller-owned source byte buffer.
       01  LS-SRC-DATA                   PIC X(16777216).
      *> @record LS-DST-DESC Destination buffer descriptor ('CAHBUF01').
       01  LS-DST-DESC.
      *> @field LS-DST-TAG Destination magic tag ('CAHBUF01').
           05  LS-DST-TAG                PIC X(8).
      *> @field LS-DST-LEN Destination resulting byte length.
           05  LS-DST-LEN                PIC 9(9) COMP-5.
      *> @field LS-DST-CAP Destination byte capacity.
           05  LS-DST-CAP                PIC 9(9) COMP-5.
      *> @field LS-DST-TRIM Destination pad mode (0=raw, >=1=spaces).
           05  LS-DST-TRIM               PIC 9(4) COMP-5.
      *> @field LS-DST-PAD Destination descriptor alignment pad.
           05  LS-DST-PAD                PIC 9(4) COMP-5.
      *> @record LS-DST-DATA Caller-owned destination byte buffer.
       01  LS-DST-DATA                   PIC X(16777216).
       COPY "cah-err.cpy".
      *> @subprogram CAHSTR Measure, copy, and validate COBOL buffers.
      *> @param LS-STR-OP Operation (1=measure-src, 2=copy, 3=utf8-chk).
      *> @param LS-SRC-DESC Source CAH-BUF-DESC descriptor.
      *> @param LS-SRC-DATA Source caller storage.
      *> @param LS-DST-DESC Destination CAH-BUF-DESC (used when op=2).
      *> @param LS-DST-DATA Destination caller storage (used when op=2).
      *> @param CAH-ERROR Unified error output record.
      *> @return Updates LS-SRC-LEN/LS-DST-LEN and populates CAH-ERROR.
      *> @errors CAH-ERR-BAD-TAG, CAH-ERR-INVALID-LEN,
      *>         CAH-ERR-BUF-TRUNCATED, CAH-ERR-UTF8-INVAL,
      *>  CAH-ERR-INVAL.
       PROCEDURE DIVISION USING LS-STR-OP LS-SRC-DESC LS-SRC-DATA
           LS-DST-DESC LS-DST-DATA CAH-ERROR.
      *> @paragraph MAIN-ENTRY Validate descriptors and run string op.
       MAIN-ENTRY.
           MOVE 0 TO WS-DETAIL-LEN
           CALL "CAHTYPV" USING WS-CHK-KIND WS-BUF-TAG LS-SRC-DESC
               CAH-ERROR
           END-CALL
           IF CAH-OK
               EVALUATE LS-STR-OP
                   WHEN 1
                       PERFORM OP-MEASURE-SRC
                   WHEN 2
                       PERFORM OP-SAFE-COPY
                   WHEN 3
                       PERFORM OP-VALIDATE-UTF8
                   WHEN OTHER
                       MOVE 1 TO WS-ERR-MODE
                       MOVE -1 TO WS-ERR-CODE
                       CALL "CAHERRF" USING WS-ERR-MODE WS-ERR-CODE
                           WS-ZERO-HTTP WS-DETAIL-LEN WS-OP-NAME
                           CAH-ERROR
                       END-CALL
               END-EVALUATE
           END-IF
           GOBACK.
      *> @paragraph COMPUTE-SRC-EFF-LEN Measure trimmed or exact length.
       COMPUTE-SRC-EFF-LEN.
           IF LS-SRC-TRIM = 0
               MOVE LS-SRC-LEN TO WS-EFF-LEN
           ELSE
               IF LS-SRC-LEN > 0
                   MOVE LS-SRC-LEN TO WS-EFF-LEN
               ELSE
                   MOVE LS-SRC-CAP TO WS-EFF-LEN
               END-IF
               PERFORM UNTIL WS-EFF-LEN = 0
                   OR LS-SRC-DATA(WS-EFF-LEN:1) NOT = SPACE
                   SUBTRACT 1 FROM WS-EFF-LEN
                   END-SUBTRACT
               END-PERFORM
           END-IF.
      *> @paragraph OP-MEASURE-SRC Measure LS-SRC-DATA into LS-SRC-LEN.
       OP-MEASURE-SRC.
           PERFORM COMPUTE-SRC-EFF-LEN
           MOVE WS-EFF-LEN TO LS-SRC-LEN
           IF LS-SRC-TRIM = 2
               PERFORM CHECK-UTF8-BYTES
           END-IF.
      *> @paragraph OP-SAFE-COPY Copy source to destination safely.
       OP-SAFE-COPY.
           CALL "CAHTYPV" USING WS-CHK-KIND WS-BUF-TAG LS-DST-DESC
               CAH-ERROR
           END-CALL
           IF CAH-OK
               PERFORM COMPUTE-SRC-EFF-LEN
               IF LS-SRC-TRIM = 2
                   PERFORM CHECK-UTF8-BYTES
               END-IF
               IF CAH-OK
                   PERFORM EXECUTE-COPY-BYTES
               END-IF
           END-IF.
      *> @paragraph EXECUTE-COPY-BYTES Copy slice, pad, check truncate.
       EXECUTE-COPY-BYTES.
           IF WS-EFF-LEN <= LS-DST-CAP
               MOVE WS-EFF-LEN TO WS-COPY-LEN
               MOVE WS-EFF-LEN TO LS-DST-LEN
               IF WS-COPY-LEN > 0
                   MOVE LS-SRC-DATA(1:WS-COPY-LEN)
                       TO LS-DST-DATA(1:WS-COPY-LEN)
               END-IF
               IF LS-DST-TRIM > 0 AND LS-DST-CAP > WS-COPY-LEN
                   COMPUTE WS-PAD-LEN = LS-DST-CAP - WS-COPY-LEN
                   END-COMPUTE
                   MOVE SPACES
                       TO LS-DST-DATA(WS-COPY-LEN + 1:WS-PAD-LEN)
               END-IF
           ELSE
               MOVE LS-DST-CAP TO WS-COPY-LEN
               MOVE LS-DST-CAP TO LS-DST-LEN
               IF WS-COPY-LEN > 0
                   MOVE LS-SRC-DATA(1:WS-COPY-LEN)
                       TO LS-DST-DATA(1:WS-COPY-LEN)
               END-IF
               MOVE 1 TO WS-ERR-MODE
               MOVE -2004 TO WS-ERR-CODE
               MOVE WS-EFF-LEN TO WS-DETAIL-LEN
               CALL "CAHERRF" USING WS-ERR-MODE WS-ERR-CODE
                   WS-ZERO-HTTP WS-DETAIL-LEN WS-OP-NAME CAH-ERROR
               END-CALL
           END-IF.
      *> @paragraph OP-VALIDATE-UTF8 Validate RFC 3629 UTF-8 bytes.
       OP-VALIDATE-UTF8.
           PERFORM COMPUTE-SRC-EFF-LEN
           PERFORM CHECK-UTF8-BYTES.
      *> @paragraph CHECK-UTF8-BYTES Full RFC 3629 UTF-8 state machine.
       CHECK-UTF8-BYTES.
           MOVE 0 TO WS-UTF8-REM
           MOVE 0 TO WS-UTF8-BAD
           MOVE 128 TO WS-NEED-LO
           MOVE 191 TO WS-NEED-HI
           MOVE 1 TO WS-IDX
           PERFORM UNTIL WS-IDX > WS-EFF-LEN OR WS-UTF8-BAD = 1
               MOVE LS-SRC-DATA(WS-IDX:1) TO WS-RAW-BYTE
               MOVE WS-RAW-U8 TO WS-B0
               IF WS-UTF8-REM = 0
                   PERFORM STEP-UTF8-LEAD
               ELSE
                   PERFORM STEP-UTF8-CONT
               END-IF
               ADD 1 TO WS-IDX
               END-ADD
           END-PERFORM
           IF WS-UTF8-REM NOT = 0
               MOVE 1 TO WS-UTF8-BAD
           END-IF
           IF WS-UTF8-BAD = 1
               MOVE 1 TO WS-ERR-MODE
               MOVE -2008 TO WS-ERR-CODE
               CALL "CAHERRF" USING WS-ERR-MODE WS-ERR-CODE
                   WS-ZERO-HTTP WS-DETAIL-LEN WS-OP-NAME CAH-ERROR
               END-CALL
           END-IF.
      *> @paragraph STEP-UTF8-LEAD Classify RFC 3629 lead byte.
       STEP-UTF8-LEAD.
           EVALUATE TRUE
               WHEN WS-B0 <= 127
                   MOVE 0 TO WS-UTF8-REM
               WHEN WS-B0 >= 194 AND WS-B0 <= 223
                   MOVE 1 TO WS-UTF8-REM
                   MOVE 128 TO WS-NEED-LO
                   MOVE 191 TO WS-NEED-HI
               WHEN WS-B0 = 224
                   MOVE 2 TO WS-UTF8-REM
                   MOVE 160 TO WS-NEED-LO
                   MOVE 191 TO WS-NEED-HI
               WHEN (WS-B0 >= 225 AND WS-B0 <= 236)
                   OR (WS-B0 >= 238 AND WS-B0 <= 239)
                   MOVE 2 TO WS-UTF8-REM
                   MOVE 128 TO WS-NEED-LO
                   MOVE 191 TO WS-NEED-HI
               WHEN WS-B0 = 237
                   MOVE 2 TO WS-UTF8-REM
                   MOVE 128 TO WS-NEED-LO
                   MOVE 159 TO WS-NEED-HI
               WHEN WS-B0 = 240
                   MOVE 3 TO WS-UTF8-REM
                   MOVE 144 TO WS-NEED-LO
                   MOVE 191 TO WS-NEED-HI
               WHEN WS-B0 >= 241 AND WS-B0 <= 243
                   MOVE 3 TO WS-UTF8-REM
                   MOVE 128 TO WS-NEED-LO
                   MOVE 191 TO WS-NEED-HI
               WHEN WS-B0 = 244
                   MOVE 3 TO WS-UTF8-REM
                   MOVE 128 TO WS-NEED-LO
                   MOVE 143 TO WS-NEED-HI
               WHEN OTHER
                   MOVE 1 TO WS-UTF8-BAD
           END-EVALUATE.
      *> @paragraph STEP-UTF8-CONT Verify RFC 3629 continuation byte.
       STEP-UTF8-CONT.
           MOVE WS-B0 TO WS-B1
           IF WS-B1 < WS-NEED-LO OR WS-B1 > WS-NEED-HI
               MOVE 1 TO WS-UTF8-BAD
           ELSE
               SUBTRACT 1 FROM WS-UTF8-REM
               END-SUBTRACT
               MOVE 128 TO WS-NEED-LO
               MOVE 191 TO WS-NEED-HI
           END-IF.
       END PROGRAM CAHSTR.
