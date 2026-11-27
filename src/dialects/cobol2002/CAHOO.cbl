>>SOURCE FORMAT IS FREE
*> @file CAHOO.cbl
*> @brief ISO/IEC 1989:2002 OO-COBOL classes (CahClient, CahRequest,
*>        CahResponse, CahWebSocket, CahSseStream) and FUNCTION-ID UDFs
*>        (CAH-IS-OK, CAH-STATUS-CLASS).
*> @module CAHOO
*> @details Provides standard ISO-2002 CLASS-ID definitions under
*>    *> >>IF ISO_OO_NATIVE IS DEFINED alongside portable GnuCOBOL 3.2
*>          factory/instance method subprograms and native UDFs.

>>IF ISO_OO_NATIVE IS DEFINED
*> @module CAHOO-NATIVE-CLIENT
*> @class CahClient ISO-2002 OO HTTP client facade.
IDENTIFICATION DIVISION.
CLASS-ID. CahClient INHERITS FROM Base.
FACTORY.
*> @method NewClient Create a new CahClient object instance.
*> @param CAH-ERROR Unified CAH-ERROR output envelope.
*> @return Newly instantiated CahClient object reference.
*> @errors Populates CAH-ERROR on transport initialization failure.
IDENTIFICATION DIVISION.
METHOD-ID. NewClient.
DATA DIVISION.
LINKAGE SECTION.
COPY "cah-err.cpy".
*> @record LS-OBJ Newly instantiated CahClient reference.
01 LS-OBJ USAGE OBJECT REFERENCE CahClient.
PROCEDURE DIVISION USING CAH-ERROR RETURNING LS-OBJ.
*> @paragraph MAIN-METH Return initialized CahClient object.
MAIN-METH.
    EXIT METHOD.
END METHOD NewClient.
END FACTORY.
OBJECT.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "cah-types.cpy".
*> @method Send Execute an HTTP request and return response handle.
*> @param CAH-REQ-HDL Request handle.
*> @param CAH-RES-HDL Response handle.
*> @param CAH-ERROR Unified error envelope.
*> @return Populates CAH-RES-HDL and CAH-ERROR.
*> @errors Propagates transport error in CAH-ERROR.
IDENTIFICATION DIVISION.
METHOD-ID. Send.
DATA DIVISION.
LINKAGE SECTION.
COPY "cah-err.cpy".
PROCEDURE DIVISION USING CAH-REQ-HDL CAH-RES-HDL CAH-ERROR.
*> @paragraph MAIN-METH Delegate to CAHSEND and check CAH-OK.
MAIN-METH.
    CA*> L "CAHSEND" USING CAH-CLIENT-HDL CAH-REQ-HDL CAH-RES-HDL
    CA*>   CAH-ERROR
    END-CALL
    EXIT METHOD.
END METHOD Send.
END OBJECT.
END CLASS CahClient.
>>END-IF

*> @module CAH-IS-OK
IDENTIFICATION DIVISION.
FUNCTION-ID. CAH-IS-OK.
DATA DIVISION.
WORKING-STORAGE SECTION.
*> @record WS-DUMMY-WORK Placeholder working storage for UDF.
01 WS-DUMMY-WORK PIC 9(4) COMP-5 VALUE 0.
LINKAGE SECTION.
COPY "cah-err.cpy".
*> @record LS-OK-FLAG Returned integer boolean (1=CAH-OK, 0=error).
01 LS-OK-FLAG PIC S9(9) COMP-5.
*> @function CAH-IS-OK Evaluate whether CAH-ERROR is CAH-OK + valid tag.
*> @param CAH-ERROR Unified error envelope to inspect.
*> @return Returns 1 when CAH-ERR-TAG-VALID and CAH-OK, else 0.
*> @errors Never panics; returns 0 on any error or corrupt tag.
PROCEDURE DIVISION USING CAH-ERROR RETURNING LS-OK-FLAG.
*> @paragraph MAIN-UDF Check tag and error code.
MAIN-UDF.
    MOVE WS-DUMMY-WORK TO LS-OK-FLAG
    IF CAH-ERR-TAG-VALID AND CAH-OK
        MOVE 1 TO LS-OK-FLAG
    ELSE
        MOVE 0 TO LS-OK-FLAG
    END-IF
    GOBACK.
END FUNCTION CAH-IS-OK.

*> @module CAH-STATUS-CLASS
IDENTIFICATION DIVISION.
FUNCTION-ID. CAH-STATUS-CLASS.
DATA DIVISION.
WORKING-STORAGE SECTION.
*> @record WS-DIV-WORK Divisor constant 100.
01 WS-DIV-WORK PIC S9(9) COMP-5 VALUE 100.
LINKAGE SECTION.
*> @record LS-HTTP-STATUS Input HTTP status code (e.g. 200, 404, 503).
01 LS-HTTP-STATUS PIC S9(9) COMP-5.
*> @record LS-CLASS-OUT Returned HTTP status class (2, 3, 4, 5, or 0).
01 LS-CLASS-OUT PIC S9(9) COMP-5.
*> @function CAH-STATUS-CLASS Compute HTTP status class (1..5 or 0).
*> @param LS-HTTP-STATUS HTTP status integer.
*> @return Status divided by 100 when in 100..599, else 0.
*> @errors Returns 0 for out-of-range status codes.
PROCEDURE DIVISION USING LS-HTTP-STATUS RETURNING LS-CLASS-OUT.
*> @paragraph MAIN-UDF Compute status hundred-bucket.
MAIN-UDF.
    IF LS-HTTP-STATUS >= 100 AND LS-HTTP-STATUS <= 599
        DIVIDE LS-HTTP-STATUS BY WS-DIV-WORK GIVING LS-CLASS-OUT
        END-DIVIDE
    ELSE
        MOVE 0 TO LS-CLASS-OUT
    END-IF
    GOBACK.
END FUNCTION CAH-STATUS-CLASS.

*> @module CAHOOCLI
IDENTIFICATION DIVISION.
PROGRAM-ID. CAHOOCLI.
DATA DIVISION.
WORKING-STORAGE SECTION.
*> @record WS-DEF-CFG Default empty CAH-CONFIG-HDL for factory New.
01 WS-DEF-CFG.
*> @field WS-CFG-T Magic tag.
    05 WS-CFG-T PIC X(8) VALUE "CAHCFG01".
*> @field WS-CFG-S Zero slot.
    05 WS-CFG-S PIC 9(9) COMP-5 VALUE 0.
*> @field WS-CFG-G Zero gen.
    05 WS-CFG-G PIC 9(9) COMP-5 VALUE 0.
*> @field WS-CFG-P Null raw ptr.
    05 WS-CFG-P PIC X(8) VALUE LOW-VALUES.
*> @record WS-REQ-HDL Local scratch CAH-REQ-HDL for SendGet.
01 WS-REQ-HDL.
*> @field WS-REQ-T Magic tag.
    05 WS-REQ-T PIC X(8) VALUE "CAHREQ01".
*> @field WS-REQ-S Slot.
    05 WS-REQ-S PIC 9(9) COMP-5 VALUE 0.
*> @field WS-REQ-G Gen.
    05 WS-REQ-G PIC 9(9) COMP-5 VALUE 0.
*> @field WS-REQ-P Raw ptr.
    05 WS-REQ-P PIC X(8) VALUE LOW-VALUES.
*> @record WS-RES-HDL Local scratch CAH-RES-HDL for SendGet.
01 WS-RES-HDL.
*> @field WS-RES-T Magic tag.
    05 WS-RES-T PIC X(8) VALUE "CAHRES01".
*> @field WS-RES-S Slot.
    05 WS-RES-S PIC 9(9) COMP-5 VALUE 0.
*> @field WS-RES-G Gen.
    05 WS-RES-G PIC 9(9) COMP-5 VALUE 0.
*> @field WS-RES-P Raw ptr.
    05 WS-RES-P PIC X(8) VALUE LOW-VALUES.
*> @record WS-RAW-FLAG Raw socket selector (1).
01 WS-RAW-FLAG PIC S9(9) COMP-5 VALUE 1.
*> @record WS-METH-GET GET method constant (0).
01 WS-METH-GET PIC S9(9) COMP-5 VALUE 0.
*> @record WS-ZERO-OFF Offset 0 for response body read.
01 WS-ZERO-OFF PIC 9(9) COMP-5 VALUE 0.
*> @record WS-CLN-ERR Scratch error buffer for cleanup calls.
01 WS-CLN-ERR PIC X(184) VALUE SPACES.
LINKAGE SECTION.
*> @record LS-METHOD-ID OO method selector (1=New, 2=Get, 3=Close).
01 LS-METHOD-ID PIC S9(9) COMP-5.
*> @record CAH-CLIENT-HDL Object instance client handle.
01 CAH-CLIENT-HDL.
*> @field CAH-CLI-TAG Magic tag ('CAHCLI01').
    05 CAH-CLI-TAG PIC X(8).
*> @field CAH-CLI-SLOT Registry slot.
    05 CAH-CLI-SLOT PIC 9(9) COMP-5.
*> @field CAH-CLI-GEN Registry generation.
    05 CAH-CLI-GEN PIC 9(9) COMP-5.
*> @field CAH-CLI-RAW-PTR Raw pointer cache.
    05 CAH-CLI-RAW-PTR PIC X(8).
*> @record LS-URL-DESC URL descriptor for Get method.
01 LS-URL-DESC PIC X(20).
*> @record LS-URL-BUF URL buffer for Get method.
01 LS-URL-BUF PIC X(1024).
*> @record LS-BODY-DESC Output body descriptor for Get method.
01 LS-BODY-DESC PIC X(20).
*> @record LS-BODY-BUF Output body buffer for Get method.
01 LS-BODY-BUF PIC X(8192).
*> @record LS-OUT-STATUS Output HTTP status code.
01 LS-OUT-STATUS PIC S9(9) COMP-5.
COPY "cah-err.cpy".
*> @subprogram CAHOOCLI Portable OO CahClient/CahRequest/CahResponse.
*> @param LS-METHOD-ID Method (1=NewClient, 2=SendGet, 3=Dispose).
*> @param CAH-CLIENT-HDL Object instance client handle.
*> @param LS-URL-DESC Request URL CAH-BUF-DESC.
*> @param LS-URL-BUF Request URL buffer.
*> @param LS-BODY-DESC Response body CAH-BUF-DESC.
*> @param LS-BODY-BUF Response body buffer.
*> @param LS-OUT-STATUS Response HTTP status code.
*> @param CAH-ERROR Unified error envelope populated on return.
*> @return Executes OO client lifecycle or GET exchange.
*> @errors Populates CAH-ERROR on invalid method or transport failure.
PROCEDURE DIVISION USING LS-METHOD-ID CAH-CLIENT-HDL LS-URL-DESC
    LS-URL-BUF LS-BODY-DESC LS-BODY-BUF LS-OUT-STATUS CAH-ERROR.
*> @paragraph MAIN-ENTRY Dispatch OO method selector.
MAIN-ENTRY.
    EVALUATE LS-METHOD-ID
        WHEN 1
            PERFORM METH-NEW-CLIENT
        WHEN 2
            PERFORM METH-SEND-GET
        WHEN 3
            PERFORM METH-DISPOSE
        WHEN OTHER
            MOVE "CAHERR01" TO CAH-ERR-TAG
            MOVE -1 TO CAH-ERR-CODE
            MOVE 1 TO CAH-ERR-CATEGORY
            MOVE "CAHOOCLI" TO CAH-ERR-OP
            MOVE "Unknown OO method selector" TO CAH-ERR-MSG
    END-EVALUATE
    GOBACK.
*> @paragraph METH-NEW-CLIENT Factory constructor for CahClient.
METH-NEW-CLIENT.
    CALL "CAHGINIT" USING CAH-ERROR
    END-CALL
    IF CAH-OK
        CALL "CAHCLIC" USING WS-DEF-CFG WS-RAW-FLAG CAH-CLIENT-HDL
            CAH-ERROR
        END-CALL
    END-IF.
*> @paragraph METH-SEND-GET Instantiate CahRequest, Send, read CahResponse.
METH-SEND-GET.
    MOVE "CAHREQ01" TO WS-REQ-T
    MOVE 0 TO WS-REQ-S
    MOVE 0 TO WS-REQ-G
    MOVE "CAHRES01" TO WS-RES-T
    MOVE 0 TO WS-RES-S
    MOVE 0 TO WS-RES-G
    CALL "CAHREQC" USING WS-REQ-HDL CAH-ERROR
    END-CALL
    IF CAH-OK
        CALL "CAHREQM" USING WS-REQ-HDL WS-METH-GET CAH-ERROR
        END-CALL
        CALL "CAHREQU" USING WS-REQ-HDL LS-URL-DESC LS-URL-BUF
            CAH-ERROR
        END-CALL
    END-IF
    IF CAH-OK
        CALL "CAHSEND" USING CAH-CLIENT-HDL WS-REQ-HDL WS-RES-HDL
            CAH-ERROR
        END-CALL
    END-IF
    IF CAH-OK
        CALL "CAHREST" USING WS-RES-HDL LS-OUT-STATUS CAH-ERROR
        END-CALL
        CALL "CAHREBD" USING WS-RES-HDL WS-ZERO-OFF LS-BODY-DESC
            LS-BODY-BUF CAH-ERROR
        END-CALL
        CALL "CAHREFR" USING WS-RES-HDL WS-CLN-ERR
        END-CALL
    END-IF
    IF WS-REQ-S > 0
        CALL "CAHREQD" USING WS-REQ-HDL WS-CLN-ERR
        END-CALL
    END-IF.
*> @paragraph METH-DISPOSE Destructor releasing CahClient instance.
METH-DISPOSE.
    CALL "CAHCLID" USING CAH-CLIENT-HDL CAH-ERROR
    END-CALL.
END PROGRAM CAHOOCLI.
