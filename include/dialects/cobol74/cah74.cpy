      *> @file cah74.cpy
      *> @brief ANS X3.23-1974 (COBOL-74) SDK copybook featuring
      *>        OCCURS 1 TO 64 TIMES DEPENDING ON variable tables.
      *> @module CAH74
       COPY "cah-err.cpy".
       COPY "cah-types.cpy".
      *> @record CAH74-VAR-HEADERS Variable-occurrence header table.
       01  CAH74-VAR-HEADERS.
      *> @field CAH74-HDR-COUNT Active header count (1..64).
           05  CAH74-HDR-COUNT           PIC 9(4) COMP-5 VALUE 1.
      *> @field CAH74-HDR-ITEM Variable ODO header entry.
           05  CAH74-HDR-ITEM OCCURS 1 TO 64 TIMES
               DEPENDING ON CAH74-HDR-COUNT
               INDEXED BY CAH74-HDR-IDX.
      *> @field CAH74-HDR-KEY 64-byte header name.
               10  CAH74-HDR-KEY         PIC X(64).
      *> @field CAH74-HDR-VAL 256-byte header value.
               10  CAH74-HDR-VAL         PIC X(256).
      *> @record CAH74-URL-PARTS Parsed URL components for UNSTRING.
       01  CAH74-URL-PARTS.
      *> @field CAH74-SCHEME URL scheme ('http' or 'https').
           05  CAH74-SCHEME              PIC X(16) VALUE SPACES.
      *> @field CAH74-AUTHORITY Host and optional port ('127.0.0.1:80').
           05  CAH74-AUTHORITY           PIC X(128) VALUE SPACES.
      *> @field CAH74-PATH-PART Path segment without query.
           05  CAH74-PATH-PART           PIC X(256) VALUE SPACES.
      *> @field CAH74-QUERY-PART Query string after '?'.
           05  CAH74-QUERY-PART          PIC X(256) VALUE SPACES.
      *> @field CAH74-SLASH-CNT Count of '/' characters from INSPECT.
           05  CAH74-SLASH-CNT           PIC 9(4) COMP-5 VALUE 0.
