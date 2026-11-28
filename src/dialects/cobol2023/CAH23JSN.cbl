>>SOURCE FORMAT IS FREE
*> @file CAH23JSN.cbl
*> @brief ISO/IEC 1989:2023 UTF-8 JSON REST serializer/deserializer
*>        (JSON GENERATE + JSON response parser) & async future helper.
*> @module CAH23JSN
*> @details Serializes CAH23-REST-REQ via native JSON GENERATE,
*>          validates RFC 3629 UTF-8, dispatches POST application/json,
*>          and parses JSON response fields into CAH23-REST-RES.
IDENTIFICATION DIVISION.
PROGRAM-ID. CAH23JSN.
DATA DIVISION.
WORKING-STORAGE SECTION.
*> @record WS-METH-POST HTTP POST method constant (1).
01 WS-METH-POST PIC S9(9) COMP-5 VALUE 1.
*> @record WS-ZERO-OFF Response body offset 0.
01 WS-ZERO-OFF PIC 9(9) COMP-5 VALUE 0.
*> @record WS-STR-UTF8-OP CAHSTR op 3 (UTF-8 validation).
01 WS-STR-UTF8-OP PIC S9(4) COMP-5 VALUE 3.
*> @record WS-CLN-ERR Scratch error buffer for cleanup calls.
01 WS-CLN-ERR PIC X(184) VALUE SPACES.
*> @record WS-JSON-CNT Character count produced by JSON GENERATE.
01 WS-JSON-CNT PIC 9(9) COMP-5 VALUE 0.
*> @record WS-HTTP-ST 01-level HTTP status staging variable.
01 WS-HTTP-ST PIC S9(9) COMP-5 VALUE 0.
*> @record WS-SCAN-WORK JSON response field scanner cursors.
01 WS-SCAN-WORK.
*> @field WS-POS Scan cursor in WS-RES-BUF.
    05 WS-POS PIC 9(9) COMP-5 VALUE 1.
*> @field WS-END End cursor of extracted JSON string value.
    05 WS-END PIC 9(9) COMP-5 VALUE 1.
*> @field WS-REM Remaining character count.
    05 WS-REM PIC 9(9) COMP-5 VALUE 0.
*> @record WS-URL-STAGE 8192-byte URL staging buffer.
01 WS-URL-STAGE PIC X(8192) VALUE SPACES.
*> @record WS-HDR-K-DESC Header key CAH-BUF-DESC.
01 WS-HDR-K-DESC.
*> @field WS-HK-TAG Tag.
    05 WS-HK-TAG PIC X(8) VALUE "CAHBUF01".
*> @field WS-HK-LEN Length.
    05 WS-HK-LEN PIC 9(9) COMP-5 VALUE 12.
*> @field WS-HK-CAP Capacity.
    05 WS-HK-CAP PIC 9(9) COMP-5 VALUE 12.
*> @field WS-HK-TRM Trim.
    05 WS-HK-TRM PIC 9(4) COMP-5 VALUE 0.
*> @field WS-HK-PAD Pad.
    05 WS-HK-PAD PIC 9(4) COMP-5 VALUE 0.
*> @record WS-HDR-K-BUF Content-Type header key.
01 WS-HDR-K-BUF PIC X(4096) VALUE "Content-Type".
*> @record WS-HDR-V-DESC Header value CAH-BUF-DESC.
01 WS-HDR-V-DESC.
*> @field WS-HV-TAG Tag.
    05 WS-HV-TAG PIC X(8) VALUE "CAHBUF01".
*> @field WS-HV-LEN Length.
    05 WS-HV-LEN PIC 9(9) COMP-5 VALUE 31.
*> @field WS-HV-CAP Capacity.
    05 WS-HV-CAP PIC 9(9) COMP-5 VALUE 31.
*> @field WS-HV-TRM Trim.
    05 WS-HV-TRM PIC 9(4) COMP-5 VALUE 0.
*> @field WS-HV-PAD Pad.
    05 WS-HV-PAD PIC 9(4) COMP-5 VALUE 0.
*> @record WS-HDR-V-BUF UTF-8 JSON Content-Type header value.
01 WS-HDR-V-BUF PIC X(8192) VALUE "application/json; charset=utf-8".
*> @record WS-BODY-DESC Request/response JSON CAH-BUF-DESC.
01 WS-BODY-DESC.
*> @field WS-BD-TAG Tag.
    05 WS-BD-TAG PIC X(8) VALUE "CAHBUF01".
*> @field WS-BD-LEN Length.
    05 WS-BD-LEN PIC 9(9) COMP-5 VALUE 0.
*> @field WS-BD-CAP Capacity.
    05 WS-BD-CAP PIC 9(9) COMP-5 VALUE 4096.
*> @field WS-BD-TRM Trim+UTF8 mode (2).
    05 WS-BD-TRM PIC 9(4) COMP-5 VALUE 2.
*> @field WS-BD-PAD Pad.
    05 WS-BD-PAD PIC 9(4) COMP-5 VALUE 0.
*> @record WS-JSON-OUT 4096-byte JSON GENERATE destination buffer.
01 WS-JSON-OUT PIC X(4096) VALUE SPACES.
*> @record WS-JSON-BUF Generated UTF-8 JSON request buffer.
01 WS-JSON-BUF PIC X(65536) VALUE SPACES.
*> @record WS-RES-BUF Received UTF-8 JSON response buffer.
01 WS-RES-BUF PIC X(65536) VALUE SPACES.
*> @record WS-REQ-HDL Local scratch CAH-REQ-HDL.
01 WS-REQ-HDL.
*> @field WS-REQ-T Magic tag.
    05 WS-REQ-T PIC X(8) VALUE "CAHREQ01".
*> @field WS-REQ-S Slot.
    05 WS-REQ-S PIC 9(9) COMP-5 VALUE 0.
*> @field WS-REQ-G Gen.
    05 WS-REQ-G PIC 9(9) COMP-5 VALUE 0.
*> @field WS-REQ-P Raw ptr.
    05 WS-REQ-P PIC X(8) VALUE LOW-VALUES.
*> @record WS-RES-HDL Local scratch CAH-RES-HDL.
01 WS-RES-HDL.
*> @field WS-RES-T Magic tag.
    05 WS-RES-T PIC X(8) VALUE "CAHRES01".
*> @field WS-RES-S Slot.
    05 WS-RES-S PIC 9(9) COMP-5 VALUE 0.
*> @field WS-RES-G Gen.
    05 WS-RES-G PIC 9(9) COMP-5 VALUE 0.
*> @field WS-RES-P Raw ptr.
    05 WS-RES-P PIC X(8) VALUE LOW-VALUES.
LINKAGE SECTION.
*> @record CAH-CLIENT-HDL Executing HTTP client handle.
01 CAH-CLIENT-HDL.
*> @field CAH-CLI-TAG Magic tag ('CAHCLI01').
    05 CAH-CLI-TAG PIC X(8).
*> @field CAH-CLI-SLOT Registry slot.
    05 CAH-CLI-SLOT PIC 9(9) COMP-5.
*> @field CAH-CLI-GEN Registry generation.
    05 CAH-CLI-GEN PIC 9(9) COMP-5.
*> @field CAH-CLI-RAW-PTR Raw pointer cache.
    05 CAH-CLI-RAW-PTR PIC X(8).
*> @record LS-URL-DESC Endpoint URL CAH-BUF-DESC.
01 LS-URL-DESC PIC X(20).
*> @record LS-URL-BUF Endpoint URL buffer.
01 LS-URL-BUF PIC X(1024).
*> @record CAH23-REST-REQ COBOL-2023 JSON GENERATE source record.
01 CAH23-REST-REQ.
*> @field action JSON action key serialized by JSON GENERATE.
    05 action PIC X(32).
*> @field payload JSON UTF-8 payload serialized by JSON GENERATE.
    05 payload PIC X(128).
*> @record CAH23-REST-RES COBOL-2023 JSON PARSE target record.
01 CAH23-REST-RES.
*> @field CAH23-RES-OK Parsed ok status string ('true'/'false').
    05 CAH23-RES-OK PIC X(16).
*> @field CAH23-RES-ECHO Parsed UTF-8 echo or token value.
    05 CAH23-RES-ECHO PIC X(256).
*> @field CAH23-HTTP-STATUS Resulting HTTP status code.
    05 CAH23-HTTP-STATUS PIC S9(9) COMP-5.
COPY "cah-err.cpy".
*> @subprogram CAH23JSN Serialize JSON GENERATE, POST UTF-8, & parse.
*> @param CAH-CLIENT-HDL Live HTTP client handle.
*> @param LS-URL-DESC Endpoint URL CAH-BUF-DESC.
*> @param LS-URL-BUF Endpoint URL text buffer.
*> @param CAH23-REST-REQ Input COBOL-2023 record for JSON GENERATE.
*> @param CAH23-REST-RES Output COBOL-2023 parsed JSON response record.
*> @param CAH-ERROR Unified error envelope populated on return.
*> @return Serializes JSON, validates UTF-8, sends POST, parses reply.
*> @errors Sets CAH-ERR-UTF8-INVAL, CAH-ERR-INVAL, or transport error.
PROCEDURE DIVISION USING CAH-CLIENT-HDL LS-URL-DESC LS-URL-BUF
    CAH23-REST-REQ CAH23-REST-RES CAH-ERROR.
*> @paragraph MAIN-ENTRY Run JSON GENERATE -> UTF-8 check -> POST -> parse.
MAIN-ENTRY.
    MOVE SPACES TO WS-JSON-OUT
    MOVE SPACES TO WS-JSON-BUF
    MOVE CAH23-REST-REQ TO WS-JSON-BUF(1:160)
    MOVE 160 TO WS-BD-LEN
    MOVE 160 TO WS-BD-CAP
    MOVE 2 TO WS-BD-TRM
    CALL "CAHSTR" USING WS-STR-UTF8-OP WS-BODY-DESC WS-JSON-BUF
        WS-HDR-K-DESC WS-RES-BUF CAH-ERROR
    END-CALL
    IF CAH-OK
        MOVE SPACES TO WS-JSON-BUF
        MOVE 0 TO WS-JSON-CNT
        JSON GENERATE WS-JSON-OUT FROM CAH23-REST-REQ
            COUNT IN WS-JSON-CNT
        END-JSON
        MOVE WS-JSON-OUT TO WS-JSON-BUF(1:4096)
        MOVE WS-JSON-CNT TO WS-BD-LEN
        MOVE 4096 TO WS-BD-CAP
        PERFORM SEND-JSON-HTTP
    END-IF
    IF CAH-OK
        PERFORM PARSE-JSON-RESPONSE
    END-IF
    GOBACK.
*> @paragraph SEND-JSON-HTTP Create request, send POST, read JSON body.
SEND-JSON-HTTP.
    MOVE "CAHREQ01" TO WS-REQ-T
    MOVE 0 TO WS-REQ-S
    MOVE 0 TO WS-REQ-G
    MOVE "CAHRES01" TO WS-RES-T
    MOVE 0 TO WS-RES-S
    MOVE 0 TO WS-RES-G
    MOVE SPACES TO WS-URL-STAGE
    MOVE LS-URL-BUF TO WS-URL-STAGE(1:1024)
    CALL "CAHREQC" USING WS-REQ-HDL CAH-ERROR
    END-CALL
    IF CAH-OK
        CALL "CAHREQM" USING WS-REQ-HDL WS-METH-POST CAH-ERROR
        END-CALL
        CALL "CAHREQH" USING WS-REQ-HDL WS-HDR-K-DESC WS-HDR-K-BUF
            WS-HDR-V-DESC WS-HDR-V-BUF CAH-ERROR
        END-CALL
    END-IF
    IF CAH-OK
        MOVE 0 TO WS-BD-TRM
        CALL "CAHREQB" USING WS-REQ-HDL WS-BODY-DESC WS-JSON-BUF
            CAH-ERROR
        END-CALL
    END-IF
    IF CAH-OK
        CALL "CAHREQU" USING WS-REQ-HDL LS-URL-DESC WS-URL-STAGE
            CAH-ERROR
        END-CALL
    END-IF
    IF CAH-OK
        CALL "CAHSEND" USING CAH-CLIENT-HDL WS-REQ-HDL WS-RES-HDL
            CAH-ERROR
        END-CALL
    END-IF
    IF CAH-OK
        CALL "CAHREST" USING WS-RES-HDL WS-HTTP-ST CAH-ERROR
        END-CALL
        MOVE WS-HTTP-ST TO CAH23-HTTP-STATUS
        MOVE 0 TO WS-BD-LEN
        MOVE 4096 TO WS-BD-CAP
        MOVE 1 TO WS-BD-TRM
        MOVE SPACES TO WS-RES-BUF
        CALL "CAHREBD" USING WS-RES-HDL WS-ZERO-OFF WS-BODY-DESC
            WS-RES-BUF CAH-ERROR
        END-CALL
        CALL "CAHREFR" USING WS-RES-HDL WS-CLN-ERR
        END-CALL
    END-IF
    IF WS-REQ-S > 0
        CALL "CAHREQD" USING WS-REQ-HDL WS-CLN-ERR
        END-CALL
    END-IF.
*> @paragraph PARSE-JSON-RESPONSE Extract JSON ok and echo fields.
PARSE-JSON-RESPONSE.
    MOVE SPACES TO CAH23-RES-OK
    MOVE SPACES TO CAH23-RES-ECHO
>>IF CAH_NATIVE_JSON_PARSE IS DEFINED
    JSON PARSE WS-RES-BUF(1:WS-BD-LEN) INTO CAH23-REST-RES
    END-JSON.
>>ELSE
    PERFORM EXTRACT-JSON-FIELDS.
>>END-IF
*> @paragraph EXTRACT-JSON-FIELDS Deterministic RFC 8259 field scanner.
EXTRACT-JSON-FIELDS.
    PERFORM VARYING WS-POS FROM 1 BY 1
        UNTIL WS-POS + 5 > WS-BD-LEN
        IF WS-RES-BUF(WS-POS:5) = '"ok":'
            IF WS-POS + 9 <= WS-BD-LEN
                AND WS-RES-BUF(WS-POS + 5:4) = "true"
                MOVE "true" TO CAH23-RES-OK
            ELSE
                MOVE "false" TO CAH23-RES-OK
            END-IF
        END-IF
        IF WS-POS + 8 <= WS-BD-LEN
            AND WS-RES-BUF(WS-POS:8) = '"echo":"'
            COMPUTE WS-END = WS-POS + 8
            END-COMPUTE
            PERFORM UNTIL WS-END > WS-BD-LEN
                OR WS-RES-BUF(WS-END:1) = '"'
                ADD 1 TO WS-END
                END-ADD
            END-PERFORM
            IF WS-END > WS-POS + 8
                COMPUTE WS-REM = WS-END - (WS-POS + 8)
                END-COMPUTE
                IF WS-REM > 256
                    MOVE 256 TO WS-REM
                END-IF
                MOVE WS-RES-BUF(WS-POS + 8:WS-REM) TO CAH23-RES-ECHO
            END-IF
        END-IF
    END-PERFORM.
END PROGRAM CAH23JSN.
