>>SOURCE FORMAT IS FREE
*> @file CAH14DYN.cbl
*> @brief ISO/IEC 1989:2014 IEEE-754 float telemetry calculator,
*>        FUNCTION TRIM URL/header builder, and dynamic header adapter.
*> @module CAH14DYN
*> @details Implements op 1 (compute IEEE-754 progress/latency/backoff/
*>    *> throughput), op 2 (insert trimmed header into dynamic table),
*>          and op 3 (flush dynamic headers onto CAH-REQ-HDL).
IDENTIFICATION DIVISION.
PROGRAM-ID. CAH14DYN.
DATA DIVISION.
WORKING-STORAGE SECTION.
*> @record WS-K-DESC CAH-BUF-DESC for header key export.
01 WS-K-DESC.
*> @field WS-KT Tag.
    05 WS-KT PIC X(8) VALUE "CAHBUF01".
*> @field WS-KL Length.
    05 WS-KL PIC 9(9) COMP-5 VALUE 0.
*> @field WS-KC Capacity.
    05 WS-KC PIC 9(9) COMP-5 VALUE 64.
*> @field WS-KM Trim mode.
    05 WS-KM PIC 9(4) COMP-5 VALUE 1.
*> @field WS-KP Pad.
    05 WS-KP PIC 9(4) COMP-5 VALUE 0.
*> @record WS-V-DESC CAH-BUF-DESC for header value export.
01 WS-V-DESC.
*> @field WS-VT Tag.
    05 WS-VT PIC X(8) VALUE "CAHBUF01".
*> @field WS-VL Length.
    05 WS-VL PIC 9(9) COMP-5 VALUE 0.
*> @field WS-VC Capacity.
    05 WS-VC PIC 9(9) COMP-5 VALUE 256.
*> @field WS-VM Trim mode.
    05 WS-VM PIC 9(4) COMP-5 VALUE 1.
*> @field WS-VP Pad.
    05 WS-VP PIC 9(4) COMP-5 VALUE 0.
*> @record WS-K-STAGE 4096-byte staging buffer for CAHREQH key.
01 WS-K-STAGE PIC X(4096) VALUE SPACES.
*> @record WS-V-STAGE 8192-byte staging buffer for CAHREQH value.
01 WS-V-STAGE PIC X(8192) VALUE SPACES.
*> @record WS-IDX Loop index over dynamic rows.
01 WS-IDX PIC 9(4) COMP-5 VALUE 1.
LINKAGE SECTION.
*> @record LS-OP Selector (1=metrics, 2=dyn-add, 3=dyn-apply-req).
01 LS-OP PIC S9(4) COMP-5.
*> @record CAH-REQ-HDL Target HTTP request handle.
01 CAH-REQ-HDL.
*> @field CAH-REQ-TAG Magic tag ('CAHREQ01').
    05 CAH-REQ-TAG PIC X(8).
*> @field CAH-REQ-SLOT Registry slot.
    05 CAH-REQ-SLOT PIC 9(9) COMP-5.
*> @field CAH-REQ-GEN Registry generation.
    05 CAH-REQ-GEN PIC 9(9) COMP-5.
*> @field CAH-REQ-RAW-PTR Raw pointer cache.
    05 CAH-REQ-RAW-PTR PIC X(8).
COPY "cah2014.cpy".
*> @record LS-CUR-BYTES Transferred bytes for metrics calculation.
01 LS-CUR-BYTES PIC 9(18) COMP-5.
*> @record LS-TOT-BYTES Expected total bytes for metrics calculation.
01 LS-TOT-BYTES PIC 9(18) COMP-5.
*> @record LS-ELAPSED-MS Elapsed transfer duration in milliseconds.
01 LS-ELAPSED-MS PIC 9(18) COMP-5.
*> @record LS-RETRY-ATTEMPT 0-based retry attempt for backoff calc.
01 LS-RETRY-ATTEMPT PIC 9(4) COMP-5.
*> @record LS-IN-KEY Untrimmed input header key (op 2).
01 LS-IN-KEY PIC X(64).
*> @record LS-IN-VAL Untrimmed input header value (op 2).
01 LS-IN-VAL PIC X(256).
COPY "cah-err.cpy".
*> @subprogram CAH14DYN COBOL-2014 IEEE-754 metrics & dynamic headers.
*> @param LS-OP Operation (1=compute-metrics, 2=push-hdr, 3=apply-req).
*> @param CAH-REQ-HDL Target HTTP request handle (used in op 3).
*> @param CAH14-METRICS IEEE-754 float/decimal output metrics (op 1).
*> @param CAH14-DYN-HEADERS Dynamic header table (ops 2 & 3).
*> @param LS-CUR-BYTES Current bytes transferred (op 1).
*> @param LS-TOT-BYTES Total expected bytes (op 1).
*> @param LS-ELAPSED-MS Elapsed milliseconds (op 1).
*> @param LS-RETRY-ATTEMPT Retry attempt index (op 1).
*> @param LS-IN-KEY Header key trimmed with FUNCTION TRIM (op 2).
*> @param LS-IN-VAL Header value trimmed with FUNCTION TRIM (op 2).
*> @param CAH-ERROR Unified error envelope populated on return.
*> @return Computes IEEE-754 metrics or manages dynamic headers.
*> @errors Sets CAH-ERR-INVAL or CAH-ERR-NOMEM on capacity overflow.
PROCEDURE DIVISION USING LS-OP CAH-REQ-HDL CAH14-METRICS
    CAH14-DYN-HEADERS LS-CUR-BYTES LS-TOT-BYTES LS-ELAPSED-MS
    LS-RETRY-ATTEMPT LS-IN-KEY LS-IN-VAL CAH-ERROR.
*> @paragraph MAIN-ENTRY Route COBOL-2014 operation selector.
MAIN-ENTRY.
    MOVE "CAHERR01" TO CAH-ERR-TAG
    MOVE 0 TO CAH-ERR-CODE
    MOVE 0 TO CAH-ERR-CATEGORY
    MOVE 0 TO CAH-ERR-RESERVED
    MOVE 0 TO CAH-ERR-HTTP-STATUS
    MOVE 0 TO CAH-ERR-DETAIL-LEN
    MOVE "CAH14DYN" TO CAH-ERR-OP
    MOVE "OK" TO CAH-ERR-MSG
    EVALUATE LS-OP
        WHEN 1
            PERFORM COMPUTE-IEEE-METRICS
        WHEN 2
            PERFORM PUSH-DYNAMIC-HDR
        WHEN 3
            PERFORM APPLY-DYNAMIC-HDRS
        WHEN OTHER
            MOVE -1 TO CAH-ERR-CODE
            MOVE 1 TO CAH-ERR-CATEGORY
            MOVE "Invalid CAH14DYN operation" TO CAH-ERR-MSG
    END-EVALUATE
    GOBACK.
*> @paragraph COMPUTE-IEEE-METRICS Compute binary/decimal float metrics.
COMPUTE-IEEE-METRICS.
    IF LS-TOT-BYTES > 0
        COMPUTE CAH14-PROGRESS-PCT =
            (LS-CUR-BYTES * 100.0) / LS-TOT-BYTES
        END-COMPUTE
    ELSE
        MOVE 0.0 TO CAH14-PROGRESS-PCT
    END-IF
    COMPUTE CAH14-LATENCY-SEC = LS-ELAPSED-MS / 1000.0
    END-COMPUTE
    COMPUTE CAH14-BACKOFF-MS = 100.0 * (2 ** LS-RETRY-ATTEMPT)
    END-COMPUTE
    IF LS-ELAPSED-MS > 0
        COMPUTE CAH14-THROUGHPUT-BPS =
            (LS-CUR-BYTES * 1000.0) / LS-ELAPSED-MS
        END-COMPUTE
    ELSE
        MOVE 0.0 TO CAH14-THROUGHPUT-BPS
    END-IF.
*> @paragraph PUSH-DYNAMIC-HDR Grow logical cap & store FUNCTION TRIM.
PUSH-DYNAMIC-HDR.
    IF CAH14-DYN-COUNT >= 128
        MOVE -2 TO CAH-ERR-CODE
        MOVE 2 TO CAH-ERR-CATEGORY
        MOVE "Dynamic header table capacity reached" TO CAH-ERR-MSG
    ELSE
        ADD 1 TO CAH14-DYN-COUNT
        END-ADD
        IF CAH14-DYN-COUNT > CAH14-DYN-CAP
            COMPUTE CAH14-DYN-CAP = CAH14-DYN-CAP * 2
            END-COMPUTE
            IF CAH14-DYN-CAP > 128
                MOVE 128 TO CAH14-DYN-CAP
            END-IF
        END-IF
        MOVE FUNCTION TRIM(LS-IN-KEY)
            TO CAH14-ROW-KEY(CAH14-DYN-COUNT)
        MOVE FUNCTION TRIM(LS-IN-VAL)
            TO CAH14-ROW-VAL(CAH14-DYN-COUNT)
    END-IF.
*> @paragraph APPLY-DYNAMIC-HDRS Export dynamic headers onto CAH-REQ-HDL.
APPLY-DYNAMIC-HDRS.
    PERFORM VARYING WS-IDX FROM 1 BY 1
        UNTIL WS-IDX > CAH14-DYN-COUNT OR NOT CAH-OK
        MOVE SPACES TO WS-K-STAGE
        MOVE SPACES TO WS-V-STAGE
        MOVE CAH14-ROW-KEY(WS-IDX) TO WS-K-STAGE(1:64)
        MOVE CAH14-ROW-VAL(WS-IDX) TO WS-V-STAGE(1:256)
        MOVE 0 TO WS-KL
        MOVE 64 TO WS-KC
        MOVE 0 TO WS-VL
        MOVE 256 TO WS-VC
        CALL "CAHREQH" USING CAH-REQ-HDL WS-K-DESC WS-K-STAGE
            WS-V-DESC WS-V-STAGE CAH-ERROR
        END-CALL
    END-PERFORM.
END PROGRAM CAH14DYN.
