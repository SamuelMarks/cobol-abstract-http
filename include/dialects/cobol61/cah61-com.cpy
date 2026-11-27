000100* @file cah61-com.cpy
000200* @brief CODASYL COBOL-61 (1961 Revised) communication copybook
000300*        with REDEFINES payload views for HTTP, WS, and SSE.
000400* @module CAH61-COM
000500* @record CAH61-COMM-AREA COBOL-61 shared communication record.
000600 01  CAH61-COMM-AREA.
000700* @field CAH61-MAGIC 8-byte communication tag ('CAHCOM60').
000800     02  CAH61-MAGIC            PICTURE IS X(8)
000900                                VALUE IS "CAHCOM60".
001000* @field CAH61-MAGIC-VALID Condition confirming CAHCOM60 tag.
001100         88  CAH61-MAGIC-VALID  VALUE IS "CAHCOM60".
001200* @field CAH61-OPCODE Dispatcher operation code.
001300     02  CAH61-OPCODE           PICTURE IS S9(9) COMPUTATIONAL
001400                                VALUE IS 0.
001500* @field CAH61-CLIENT-SLOT Client registry slot index.
001600     02  CAH61-CLIENT-SLOT      PICTURE IS 9(9) COMPUTATIONAL
001700                                VALUE IS 0.
001800* @field CAH61-CLIENT-GEN Client registry generation.
001900     02  CAH61-CLIENT-GEN       PICTURE IS 9(9) COMPUTATIONAL
002000                                VALUE IS 0.
002100* @field CAH61-REQ-SLOT Request registry slot index.
002200     02  CAH61-REQ-SLOT         PICTURE IS 9(9) COMPUTATIONAL
002300                                VALUE IS 0.
002400* @field CAH61-REQ-GEN Request registry generation.
002500     02  CAH61-REQ-GEN          PICTURE IS 9(9) COMPUTATIONAL
002600                                VALUE IS 0.
002700* @field CAH61-RES-SLOT Response registry slot index.
002800     02  CAH61-RES-SLOT         PICTURE IS 9(9) COMPUTATIONAL
002900                                VALUE IS 0.
003000* @field CAH61-RES-GEN Response registry generation.
003100     02  CAH61-RES-GEN          PICTURE IS 9(9) COMPUTATIONAL
003200                                VALUE IS 0.
003300* @field CAH61-METHOD-CODE HTTP method code (0=GET, 1=POST).
003400     02  CAH61-METHOD-CODE      PICTURE IS S9(9) COMPUTATIONAL
003500                                VALUE IS 0.
003600* @field CAH61-STATUS-CODE Resulting HTTP/WS status code.
003700     02  CAH61-STATUS-CODE      PICTURE IS S9(9) COMPUTATIONAL
003800                                VALUE IS 0.
003900* @field CAH61-ERR-CODE Normalized CAH-ERR-* status code.
004000     02  CAH61-ERR-CODE         PICTURE IS S9(9) COMPUTATIONAL
004100                                VALUE IS 0.
004200* @field CAH61-IS-OK Condition confirming zero error code.
004300         88  CAH61-IS-OK        VALUE IS 0.
004400* @field CAH61-ERR-CATEGORY Error category code.
004500     02  CAH61-ERR-CATEGORY     PICTURE IS S9(9) COMPUTATIONAL
004600                                VALUE IS 0.
004700* @field CAH61-URL-LEN Active URL byte length.
004800     02  CAH61-URL-LEN          PICTURE IS 9(9) COMPUTATIONAL
004900                                VALUE IS 0.
005000* @field CAH61-HDR-KEY-LEN Active header key length.
005100     02  CAH61-HDR-KEY-LEN      PICTURE IS 9(9) COMPUTATIONAL
005200                                VALUE IS 0.
005300* @field CAH61-HDR-VAL-LEN Active header value length.
005400     02  CAH61-HDR-VAL-LEN      PICTURE IS 9(9) COMPUTATIONAL
005500                                VALUE IS 0.
005600* @field CAH61-BODY-LEN Active body payload length.
005700     02  CAH61-BODY-LEN         PICTURE IS 9(9) COMPUTATIONAL
005800                                VALUE IS 0.
005900* @field CAH61-URL Target URL buffer.
006000     02  CAH61-URL              PICTURE IS X(256) VALUE IS SPACES.
006100* @field CAH61-HDR-KEY Header key or OAuth2 client_id.
006200     02  CAH61-HDR-KEY          PICTURE IS X(64) VALUE IS SPACES.
006300* @field CAH61-HDR-VAL Header value or OAuth2 client_secret.
006400     02  CAH61-HDR-VAL          PICTURE IS X(256) VALUE IS SPACES.
006500* @field CAH61-BODY Raw 4096-byte HTTP payload view.
006600     02  CAH61-BODY             PICTURE IS X(4096)
006700                                VALUE IS SPACES.
006800* @field CAH61-WS-VIEW COBOL-61 REDEFINES WebSocket frame view.
006900     02  CAH61-WS-VIEW REDEFINES CAH61-BODY.
007000* @field CAH61-WS-PREFIX First 64 bytes of WS message.
007100         03  CAH61-WS-PREFIX    PICTURE IS X(64).
007200* @field CAH61-WS-REST Remaining 4032 bytes of WS message.
007300         03  CAH61-WS-REST      PICTURE IS X(4032).
007400* @field CAH61-SSE-VIEW COBOL-61 REDEFINES SSE data view.
007500     02  CAH61-SSE-VIEW REDEFINES CAH61-BODY.
007600* @field CAH61-SSE-DATA-HEAD First 128 bytes of SSE data.
007700         03  CAH61-SSE-DATA-HEAD PICTURE IS X(128).
007800* @field CAH61-SSE-DATA-TAIL Remaining 3968 bytes of SSE data.
007900         03  CAH61-SSE-DATA-TAIL PICTURE IS X(3968).
008000* @field CAH61-ERR-MSG Human-readable diagnostic text.
008100     02  CAH61-ERR-MSG          PICTURE IS X(128) VALUE IS SPACES.
