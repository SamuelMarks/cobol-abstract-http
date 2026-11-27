000100* @file cah61x-com.cpy
000200* @brief CODASYL COBOL-61 Extended (1962) communication copybook
000300*        featuring level-66 RENAMES THRU slices.
000400* @module CAH61X-COM
000500* @record CAH61X-COMM-AREA COBOL-61 Extended comm record.
000600 01  CAH61X-COMM-AREA.
000700* @field CAH61X-MAGIC 8-byte communication tag ('CAHCOM60').
000800     02  CAH61X-MAGIC           PICTURE IS X(8)
000900                                VALUE IS "CAHCOM60".
001000* @field CAH61X-MAGIC-VALID Condition confirming CAHCOM60 tag.
001100         88  CAH61X-MAGIC-VALID VALUE IS "CAHCOM60".
001200* @field CAH61X-OPCODE Dispatcher operation code.
001300     02  CAH61X-OPCODE          PICTURE IS S9(9) COMPUTATIONAL
001400                                VALUE IS 0.
001500* @field CAH61X-CLIENT-SLOT Client registry slot index.
001600     02  CAH61X-CLIENT-SLOT     PICTURE IS 9(9) COMPUTATIONAL
001700                                VALUE IS 0.
001800* @field CAH61X-CLIENT-GEN Client registry generation.
001900     02  CAH61X-CLIENT-GEN      PICTURE IS 9(9) COMPUTATIONAL
002000                                VALUE IS 0.
002100* @field CAH61X-REQ-SLOT Request registry slot index.
002200     02  CAH61X-REQ-SLOT        PICTURE IS 9(9) COMPUTATIONAL
002300                                VALUE IS 0.
002400* @field CAH61X-REQ-GEN Request registry generation.
002500     02  CAH61X-REQ-GEN         PICTURE IS 9(9) COMPUTATIONAL
002600                                VALUE IS 0.
002700* @field CAH61X-RES-SLOT Response registry slot index.
002800     02  CAH61X-RES-SLOT        PICTURE IS 9(9) COMPUTATIONAL
002900                                VALUE IS 0.
003000* @field CAH61X-RES-GEN Response registry generation.
003100     02  CAH61X-RES-GEN         PICTURE IS 9(9) COMPUTATIONAL
003200                                VALUE IS 0.
003300* @field CAH61X-METHOD-CODE HTTP method code.
003400     02  CAH61X-METHOD-CODE     PICTURE IS S9(9) COMPUTATIONAL
003500                                VALUE IS 0.
003600* @field CAH61X-STATUS-CODE HTTP response status code.
003700     02  CAH61X-STATUS-CODE     PICTURE IS S9(9) COMPUTATIONAL
003800                                VALUE IS 0.
003900* @field CAH61X-ERR-CODE Normalized CAH-ERR-* status code.
004000     02  CAH61X-ERR-CODE        PICTURE IS S9(9) COMPUTATIONAL
004100                                VALUE IS 0.
004200* @field CAH61X-IS-OK Condition confirming zero error code.
004300         88  CAH61X-IS-OK       VALUE IS 0.
004400* @field CAH61X-ERR-CATEGORY Error category code.
004500     02  CAH61X-ERR-CATEGORY    PICTURE IS S9(9) COMPUTATIONAL
004600                                VALUE IS 0.
004700* @field CAH61X-URL-LEN Active URL byte length.
004800     02  CAH61X-URL-LEN         PICTURE IS 9(9) COMPUTATIONAL
004900                                VALUE IS 0.
005000* @field CAH61X-HDR-KEY-LEN Active header key length.
005100     02  CAH61X-HDR-KEY-LEN     PICTURE IS 9(9) COMPUTATIONAL
005200                                VALUE IS 0.
005300* @field CAH61X-HDR-VAL-LEN Active header value length.
005400     02  CAH61X-HDR-VAL-LEN     PICTURE IS 9(9) COMPUTATIONAL
005500                                VALUE IS 0.
005600* @field CAH61X-BODY-LEN Active payload byte length.
005700     02  CAH61X-BODY-LEN        PICTURE IS 9(9) COMPUTATIONAL
005800                                VALUE IS 0.
005900* @field CAH61X-URL Target URL buffer.
006000     02  CAH61X-URL             PICTURE IS X(256) VALUE IS SPACES.
006100* @field CAH61X-HDR-KEY Header key buffer.
006200     02  CAH61X-HDR-KEY         PICTURE IS X(64) VALUE IS SPACES.
006300* @field CAH61X-HDR-VAL Header value buffer.
006400     02  CAH61X-HDR-VAL         PICTURE IS X(256) VALUE IS SPACES.
006500* @field CAH61X-BODY Payload buffer.
006600     02  CAH61X-BODY            PICTURE IS X(4096)
006700                                VALUE IS SPACES.
006800* @field CAH61X-ERR-MSG Diagnostic text buffer.
006900     02  CAH61X-ERR-MSG         PICTURE IS X(128) VALUE IS SPACES.
007000* @field CAH61X-HDR-PAIR-SLICE 66 RENAMES header key..val slice.
007100 66  CAH61X-HDR-PAIR-SLICE RENAMES CAH61X-HDR-KEY
007200         THRU CAH61X-HDR-VAL.
007300* @field CAH61X-DIAG-SLICE 66 RENAMES status..err-category slice.
007400 66  CAH61X-DIAG-SLICE RENAMES CAH61X-STATUS-CODE
007500         THRU CAH61X-ERR-CATEGORY.
