000100* @file cah65-com.cpy
000200* @brief CODASYL COBOL-65 (1965 Edition) copybook featuring
000300*        OCCURS ... TIMES INDEXED BY header/cookie tables.
000400* @module CAH65-COM
000500* @record CAH65-COMM-AREA COBOL-65 shared communication record.
000600 01  CAH65-COMM-AREA.
000700* @field CAH65-MAGIC 8-byte communication tag ('CAHCOM60').
000800     02  CAH65-MAGIC            PICTURE IS X(8)
000900                                VALUE IS "CAHCOM60".
001000* @field CAH65-MAGIC-VALID Condition confirming CAHCOM60 tag.
001100         88  CAH65-MAGIC-VALID  VALUE IS "CAHCOM60".
001200* @field CAH65-OPCODE Dispatcher operation code.
001300     02  CAH65-OPCODE           PICTURE IS S9(9) COMPUTATIONAL
001400                                VALUE IS 0.
001500* @field CAH65-CLIENT-SLOT Client registry slot index.
001600     02  CAH65-CLIENT-SLOT      PICTURE IS 9(9) COMPUTATIONAL
001700                                VALUE IS 0.
001800* @field CAH65-CLIENT-GEN Client registry generation.
001900     02  CAH65-CLIENT-GEN       PICTURE IS 9(9) COMPUTATIONAL
002000                                VALUE IS 0.
002100* @field CAH65-REQ-SLOT Request registry slot index.
002200     02  CAH65-REQ-SLOT         PICTURE IS 9(9) COMPUTATIONAL
002300                                VALUE IS 0.
002400* @field CAH65-REQ-GEN Request registry generation.
002500     02  CAH65-REQ-GEN          PICTURE IS 9(9) COMPUTATIONAL
002600                                VALUE IS 0.
002700* @field CAH65-RES-SLOT Response registry slot index.
002800     02  CAH65-RES-SLOT         PICTURE IS 9(9) COMPUTATIONAL
002900                                VALUE IS 0.
003000* @field CAH65-RES-GEN Response registry generation.
003100     02  CAH65-RES-GEN          PICTURE IS 9(9) COMPUTATIONAL
003200                                VALUE IS 0.
003300* @field CAH65-METHOD-CODE HTTP method code.
003400     02  CAH65-METHOD-CODE      PICTURE IS S9(9) COMPUTATIONAL
003500                                VALUE IS 0.
003600* @field CAH65-STATUS-CODE HTTP response status code.
003700     02  CAH65-STATUS-CODE      PICTURE IS S9(9) COMPUTATIONAL
003800                                VALUE IS 0.
003900* @field CAH65-ERR-CODE Normalized CAH-ERR-* status code.
004000     02  CAH65-ERR-CODE         PICTURE IS S9(9) COMPUTATIONAL
004100                                VALUE IS 0.
004200* @field CAH65-IS-OK Condition confirming zero error code.
004300         88  CAH65-IS-OK        VALUE IS 0.
004400* @field CAH65-ERR-CATEGORY Error category code.
004500     02  CAH65-ERR-CATEGORY     PICTURE IS S9(9) COMPUTATIONAL
004600                                VALUE IS 0.
004700* @field CAH65-URL-LEN Active URL byte length.
004800     02  CAH65-URL-LEN          PICTURE IS 9(9) COMPUTATIONAL
004900                                VALUE IS 0.
005000* @field CAH65-HDR-KEY-LEN Active header key length.
005100     02  CAH65-HDR-KEY-LEN      PICTURE IS 9(9) COMPUTATIONAL
005200                                VALUE IS 0.
005300* @field CAH65-HDR-VAL-LEN Active header value length.
005400     02  CAH65-HDR-VAL-LEN      PICTURE IS 9(9) COMPUTATIONAL
005500                                VALUE IS 0.
005600* @field CAH65-BODY-LEN Active payload byte length.
005700     02  CAH65-BODY-LEN         PICTURE IS 9(9) COMPUTATIONAL
005800                                VALUE IS 0.
005900* @field CAH65-URL Target URL buffer.
006000     02  CAH65-URL              PICTURE IS X(256) VALUE IS SPACES.
006100* @field CAH65-HDR-KEY Header key buffer.
006200     02  CAH65-HDR-KEY          PICTURE IS X(64) VALUE IS SPACES.
006300* @field CAH65-HDR-VAL Header value buffer.
006400     02  CAH65-HDR-VAL          PICTURE IS X(256) VALUE IS SPACES.
006500* @field CAH65-BODY Payload buffer.
006600     02  CAH65-BODY             PICTURE IS X(4096)
006700                                VALUE IS SPACES.
006800* @field CAH65-ERR-MSG Diagnostic text buffer.
006900     02  CAH65-ERR-MSG          PICTURE IS X(128) VALUE IS SPACES.
007000* @record CAH65-HDR-TABLE Indexed COBOL-65 header lookup table.
007100 01  CAH65-HDR-TABLE.
007200* @field CAH65-HDR-COUNT Number of populated table rows (0..16).
007300     02  CAH65-HDR-COUNT        PICTURE IS 9(4) COMPUTATIONAL
007400                                VALUE IS 0.
007500* @field CAH65-HDR-ENTRY Indexed header entry row.
007600     02  CAH65-HDR-ENTRY OCCURS 16 TIMES
007700                                INDEXED BY CAH65-HDR-IDX.
007800* @field CAH65-ENTRY-KEY 64-byte header name.
007900         03  CAH65-ENTRY-KEY    PICTURE IS X(64).
008000* @field CAH65-ENTRY-VAL 256-byte header value.
008100         03  CAH65-ENTRY-VAL    PICTURE IS X(256).
