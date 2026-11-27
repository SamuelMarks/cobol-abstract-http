      *> @file cah-types.cpy
      *> @brief Strongly-typed 8-byte magic-tagged handle and buffer
      *>        envelopes for cobol-abstract-http (COBOL-68..2023).
      *> @module CAH-TYPES
      *> @details Defines all 22 generation-counted 24-byte domain
      *>          handle envelopes plus the 20-byte CAH-BUF-DESC
      *>          arbitrary-length buffer descriptor without exposing
      *>          raw USAGE POINTER tokens to Era-I/Era-II compilers.
      *> @record CAH-CONFIG-HDL Client configuration handle
      *>  ('CAHCFG01').
       01  CAH-CONFIG-HDL.
      *> @field CAH-CFG-TAG Magic type tag ('CAHCFG01').
           05  CAH-CFG-TAG               PIC X(8) VALUE "CAHCFG01".
      *> @field CAH-CFG-TAG-VALID Condition confirming config tag.
               88  CAH-CFG-TAG-VALID              VALUE "CAHCFG01".
      *> @field CAH-CFG-SLOT 1-based handle registry slot index.
           05  CAH-CFG-SLOT              PIC 9(9) COMP-5 VALUE 0.
      *> @field CAH-CFG-GEN Monotonic slot generation counter.
           05  CAH-CFG-GEN               PIC 9(9) COMP-5 VALUE 0.
      *> @field CAH-CFG-RAW-PTR Opaque 8-byte native pointer cache.
           05  CAH-CFG-RAW-PTR           PIC X(8) VALUE LOW-VALUES.
      *> @record CAH-CLIENT-HDL HTTP client handle ('CAHCLI01').
       01  CAH-CLIENT-HDL.
      *> @field CAH-CLI-TAG Magic type tag ('CAHCLI01').
           05  CAH-CLI-TAG               PIC X(8) VALUE "CAHCLI01".
      *> @field CAH-CLI-TAG-VALID Condition confirming client tag.
               88  CAH-CLI-TAG-VALID              VALUE "CAHCLI01".
      *> @field CAH-CLI-SLOT 1-based handle registry slot index.
           05  CAH-CLI-SLOT              PIC 9(9) COMP-5 VALUE 0.
      *> @field CAH-CLI-GEN Monotonic slot generation counter.
           05  CAH-CLI-GEN               PIC 9(9) COMP-5 VALUE 0.
      *> @field CAH-CLI-RAW-PTR Opaque 8-byte native pointer cache.
           05  CAH-CLI-RAW-PTR           PIC X(8) VALUE LOW-VALUES.
      *> @record CAH-REQ-HDL HTTP request handle ('CAHREQ01').
       01  CAH-REQ-HDL.
      *> @field CAH-REQ-TAG Magic type tag ('CAHREQ01').
           05  CAH-REQ-TAG               PIC X(8) VALUE "CAHREQ01".
      *> @field CAH-REQ-TAG-VALID Condition confirming request tag.
               88  CAH-REQ-TAG-VALID              VALUE "CAHREQ01".
      *> @field CAH-REQ-SLOT 1-based handle registry slot index.
           05  CAH-REQ-SLOT              PIC 9(9) COMP-5 VALUE 0.
      *> @field CAH-REQ-GEN Monotonic slot generation counter.
           05  CAH-REQ-GEN               PIC 9(9) COMP-5 VALUE 0.
      *> @field CAH-REQ-RAW-PTR Opaque 8-byte native pointer cache.
           05  CAH-REQ-RAW-PTR           PIC X(8) VALUE LOW-VALUES.
      *> @record CAH-RES-HDL HTTP response handle ('CAHRES01').
       01  CAH-RES-HDL.
      *> @field CAH-RES-TAG Magic type tag ('CAHRES01').
           05  CAH-RES-TAG               PIC X(8) VALUE "CAHRES01".
      *> @field CAH-RES-TAG-VALID Condition confirming response tag.
               88  CAH-RES-TAG-VALID              VALUE "CAHRES01".
      *> @field CAH-RES-SLOT 1-based handle registry slot index.
           05  CAH-RES-SLOT              PIC 9(9) COMP-5 VALUE 0.
      *> @field CAH-RES-GEN Monotonic slot generation counter.
           05  CAH-RES-GEN               PIC 9(9) COMP-5 VALUE 0.
      *> @field CAH-RES-RAW-PTR Opaque 8-byte native pointer cache.
           05  CAH-RES-RAW-PTR           PIC X(8) VALUE LOW-VALUES.
      *> @record CAH-HDRS-HDL Standalone headers handle ('CAHHDR01').
       01  CAH-HDRS-HDL.
      *> @field CAH-HDR-TAG Magic type tag ('CAHHDR01').
           05  CAH-HDR-TAG               PIC X(8) VALUE "CAHHDR01".
      *> @field CAH-HDR-TAG-VALID Condition confirming headers tag.
               88  CAH-HDR-TAG-VALID              VALUE "CAHHDR01".
      *> @field CAH-HDR-SLOT 1-based handle registry slot index.
           05  CAH-HDR-SLOT              PIC 9(9) COMP-5 VALUE 0.
      *> @field CAH-HDR-GEN Monotonic slot generation counter.
           05  CAH-HDR-GEN               PIC 9(9) COMP-5 VALUE 0.
      *> @field CAH-HDR-RAW-PTR Opaque 8-byte native pointer cache.
           05  CAH-HDR-RAW-PTR           PIC X(8) VALUE LOW-VALUES.
      *> @record CAH-JAR-HDL Cookie jar handle ('CAHJAR01').
       01  CAH-JAR-HDL.
      *> @field CAH-JAR-TAG Magic type tag ('CAHJAR01').
           05  CAH-JAR-TAG               PIC X(8) VALUE "CAHJAR01".
      *> @field CAH-JAR-TAG-VALID Condition confirming cookie jar tag.
               88  CAH-JAR-TAG-VALID              VALUE "CAHJAR01".
      *> @field CAH-JAR-SLOT 1-based handle registry slot index.
           05  CAH-JAR-SLOT              PIC 9(9) COMP-5 VALUE 0.
      *> @field CAH-JAR-GEN Monotonic slot generation counter.
           05  CAH-JAR-GEN               PIC 9(9) COMP-5 VALUE 0.
      *> @field CAH-JAR-RAW-PTR Opaque 8-byte native pointer cache.
           05  CAH-JAR-RAW-PTR           PIC X(8) VALUE LOW-VALUES.
      *> @record CAH-PARTS-HDL Multipart container handle ('CAHPRT01').
       01  CAH-PARTS-HDL.
      *> @field CAH-PRT-TAG Magic type tag ('CAHPRT01').
           05  CAH-PRT-TAG               PIC X(8) VALUE "CAHPRT01".
      *> @field CAH-PRT-TAG-VALID Condition confirming parts tag.
               88  CAH-PRT-TAG-VALID              VALUE "CAHPRT01".
      *> @field CAH-PRT-SLOT 1-based handle registry slot index.
           05  CAH-PRT-SLOT              PIC 9(9) COMP-5 VALUE 0.
      *> @field CAH-PRT-GEN Monotonic slot generation counter.
           05  CAH-PRT-GEN               PIC 9(9) COMP-5 VALUE 0.
      *> @field CAH-PRT-RAW-PTR Opaque 8-byte native pointer cache.
           05  CAH-PRT-RAW-PTR           PIC X(8) VALUE LOW-VALUES.
      *> @record CAH-MULTI-HDL Multi-request batch handle ('CAHMUL01').
       01  CAH-MULTI-HDL.
      *> @field CAH-MUL-TAG Magic type tag ('CAHMUL01').
           05  CAH-MUL-TAG               PIC X(8) VALUE "CAHMUL01".
      *> @field CAH-MUL-TAG-VALID Condition confirming multi tag.
               88  CAH-MUL-TAG-VALID              VALUE "CAHMUL01".
      *> @field CAH-MUL-SLOT 1-based handle registry slot index.
           05  CAH-MUL-SLOT              PIC 9(9) COMP-5 VALUE 0.
      *> @field CAH-MUL-GEN Monotonic slot generation counter.
           05  CAH-MUL-GEN               PIC 9(9) COMP-5 VALUE 0.
      *> @field CAH-MUL-RAW-PTR Opaque 8-byte native pointer cache.
           05  CAH-MUL-RAW-PTR           PIC X(8) VALUE LOW-VALUES.
      *> @record CAH-FUT-HDL Deferred HTTP future handle ('CAHFUT01').
       01  CAH-FUT-HDL.
      *> @field CAH-FUT-TAG Magic type tag ('CAHFUT01').
           05  CAH-FUT-TAG               PIC X(8) VALUE "CAHFUT01".
      *> @field CAH-FUT-TAG-VALID Condition confirming future tag.
               88  CAH-FUT-TAG-VALID              VALUE "CAHFUT01".
      *> @field CAH-FUT-SLOT 1-based handle registry slot index.
           05  CAH-FUT-SLOT              PIC 9(9) COMP-5 VALUE 0.
      *> @field CAH-FUT-GEN Monotonic slot generation counter.
           05  CAH-FUT-GEN               PIC 9(9) COMP-5 VALUE 0.
      *> @field CAH-FUT-RAW-PTR Opaque 8-byte native pointer cache.
           05  CAH-FUT-RAW-PTR           PIC X(8) VALUE LOW-VALUES.
      *> @record CAH-WS-HDL RFC 6455 WebSocket handle ('CAHWS001').
       01  CAH-WS-HDL.
      *> @field CAH-WS-TAG Magic type tag ('CAHWS001').
           05  CAH-WS-TAG                PIC X(8) VALUE "CAHWS001".
      *> @field CAH-WS-TAG-VALID Condition confirming WebSocket tag.
               88  CAH-WS-TAG-VALID               VALUE "CAHWS001".
      *> @field CAH-WS-SLOT 1-based handle registry slot index.
           05  CAH-WS-SLOT               PIC 9(9) COMP-5 VALUE 0.
      *> @field CAH-WS-GEN Monotonic slot generation counter.
           05  CAH-WS-GEN                PIC 9(9) COMP-5 VALUE 0.
      *> @field CAH-WS-RAW-PTR Opaque 8-byte native pointer cache.
           05  CAH-WS-RAW-PTR            PIC X(8) VALUE LOW-VALUES.
      *> @record CAH-SSE-HDL W3C SSE stream handle ('CAHSSE01').
       01  CAH-SSE-HDL.
      *> @field CAH-SSE-TAG Magic type tag ('CAHSSE01').
           05  CAH-SSE-TAG               PIC X(8) VALUE "CAHSSE01".
      *> @field CAH-SSE-TAG-VALID Condition confirming SSE tag.
               88  CAH-SSE-TAG-VALID              VALUE "CAHSSE01".
      *> @field CAH-SSE-SLOT 1-based handle registry slot index.
           05  CAH-SSE-SLOT              PIC 9(9) COMP-5 VALUE 0.
      *> @field CAH-SSE-GEN Monotonic slot generation counter.
           05  CAH-SSE-GEN               PIC 9(9) COMP-5 VALUE 0.
      *> @field CAH-SSE-RAW-PTR Opaque 8-byte native pointer cache.
           05  CAH-SSE-RAW-PTR           PIC X(8) VALUE LOW-VALUES.
      *> @record CAH-LOOP-HDL Modality event loop handle ('CAHLOP01').
       01  CAH-LOOP-HDL.
      *> @field CAH-LOP-TAG Magic type tag ('CAHLOP01').
           05  CAH-LOP-TAG               PIC X(8) VALUE "CAHLOP01".
      *> @field CAH-LOP-TAG-VALID Condition confirming event loop tag.
               88  CAH-LOP-TAG-VALID              VALUE "CAHLOP01".
      *> @field CAH-LOP-SLOT 1-based handle registry slot index.
           05  CAH-LOP-SLOT              PIC 9(9) COMP-5 VALUE 0.
      *> @field CAH-LOP-GEN Monotonic slot generation counter.
           05  CAH-LOP-GEN               PIC 9(9) COMP-5 VALUE 0.
      *> @field CAH-LOP-RAW-PTR Opaque 8-byte native pointer cache.
           05  CAH-LOP-RAW-PTR           PIC X(8) VALUE LOW-VALUES.
      *> @record CAH-POOL-HDL Thread pool handle ('CAHPOL01').
       01  CAH-POOL-HDL.
      *> @field CAH-POL-TAG Magic type tag ('CAHPOL01').
           05  CAH-POL-TAG               PIC X(8) VALUE "CAHPOL01".
      *> @field CAH-POL-TAG-VALID Condition confirming thread pool tag.
               88  CAH-POL-TAG-VALID              VALUE "CAHPOL01".
      *> @field CAH-POL-SLOT 1-based handle registry slot index.
           05  CAH-POL-SLOT              PIC 9(9) COMP-5 VALUE 0.
      *> @field CAH-POL-GEN Monotonic slot generation counter.
           05  CAH-POL-GEN               PIC 9(9) COMP-5 VALUE 0.
      *> @field CAH-POL-RAW-PTR Opaque 8-byte native pointer cache.
           05  CAH-POL-RAW-PTR           PIC X(8) VALUE LOW-VALUES.
      *> @record CAH-MTX-HDL Mutex handle ('CAHMTX01').
       01  CAH-MTX-HDL.
      *> @field CAH-MTX-TAG Magic type tag ('CAHMTX01').
           05  CAH-MTX-TAG               PIC X(8) VALUE "CAHMTX01".
      *> @field CAH-MTX-TAG-VALID Condition confirming mutex tag.
               88  CAH-MTX-TAG-VALID              VALUE "CAHMTX01".
      *> @field CAH-MTX-SLOT 1-based handle registry slot index.
           05  CAH-MTX-SLOT              PIC 9(9) COMP-5 VALUE 0.
      *> @field CAH-MTX-GEN Monotonic slot generation counter.
           05  CAH-MTX-GEN               PIC 9(9) COMP-5 VALUE 0.
      *> @field CAH-MTX-RAW-PTR Opaque 8-byte native pointer cache.
           05  CAH-MTX-RAW-PTR           PIC X(8) VALUE LOW-VALUES.
      *> @record CAH-COND-HDL Condition variable handle ('CAHCND01').
       01  CAH-COND-HDL.
      *> @field CAH-CND-TAG Magic type tag ('CAHCND01').
           05  CAH-CND-TAG               PIC X(8) VALUE "CAHCND01".
      *> @field CAH-CND-TAG-VALID Condition confirming condvar tag.
               88  CAH-CND-TAG-VALID              VALUE "CAHCND01".
      *> @field CAH-CND-SLOT 1-based handle registry slot index.
           05  CAH-CND-SLOT              PIC 9(9) COMP-5 VALUE 0.
      *> @field CAH-CND-GEN Monotonic slot generation counter.
           05  CAH-CND-GEN               PIC 9(9) COMP-5 VALUE 0.
      *> @field CAH-CND-RAW-PTR Opaque 8-byte native pointer cache.
           05  CAH-CND-RAW-PTR           PIC X(8) VALUE LOW-VALUES.
      *> @record CAH-TLS-HDL Thread-local storage handle ('CAHTLS01').
       01  CAH-TLS-HDL.
      *> @field CAH-TLS-TAG Magic type tag ('CAHTLS01').
           05  CAH-TLS-TAG               PIC X(8) VALUE "CAHTLS01".
      *> @field CAH-TLS-TAG-VALID Condition confirming TLS key tag.
               88  CAH-TLS-TAG-VALID              VALUE "CAHTLS01".
      *> @field CAH-TLS-SLOT 1-based handle registry slot index.
           05  CAH-TLS-SLOT              PIC 9(9) COMP-5 VALUE 0.
      *> @field CAH-TLS-GEN Monotonic slot generation counter.
           05  CAH-TLS-GEN               PIC 9(9) COMP-5 VALUE 0.
      *> @field CAH-TLS-RAW-PTR Opaque 8-byte native pointer cache.
           05  CAH-TLS-RAW-PTR           PIC X(8) VALUE LOW-VALUES.
      *> @record CAH-CORO-HDL Coroutine handle ('CAHCOR01').
       01  CAH-CORO-HDL.
      *> @field CAH-COR-TAG Magic type tag ('CAHCOR01').
           05  CAH-COR-TAG               PIC X(8) VALUE "CAHCOR01".
      *> @field CAH-COR-TAG-VALID Condition confirming coroutine tag.
               88  CAH-COR-TAG-VALID              VALUE "CAHCOR01".
      *> @field CAH-COR-SLOT 1-based handle registry slot index.
           05  CAH-COR-SLOT              PIC 9(9) COMP-5 VALUE 0.
      *> @field CAH-COR-GEN Monotonic slot generation counter.
           05  CAH-COR-GEN               PIC 9(9) COMP-5 VALUE 0.
      *> @field CAH-COR-RAW-PTR Opaque 8-byte native pointer cache.
           05  CAH-COR-RAW-PTR           PIC X(8) VALUE LOW-VALUES.
      *> @record CAH-BUS-HDL Actor message bus handle ('CAHBUS01').
       01  CAH-BUS-HDL.
      *> @field CAH-BUS-TAG Magic type tag ('CAHBUS01').
           05  CAH-BUS-TAG               PIC X(8) VALUE "CAHBUS01".
      *> @field CAH-BUS-TAG-VALID Condition confirming message bus tag.
               88  CAH-BUS-TAG-VALID              VALUE "CAHBUS01".
      *> @field CAH-BUS-SLOT 1-based handle registry slot index.
           05  CAH-BUS-SLOT              PIC 9(9) COMP-5 VALUE 0.
      *> @field CAH-BUS-GEN Monotonic slot generation counter.
           05  CAH-BUS-GEN               PIC 9(9) COMP-5 VALUE 0.
      *> @field CAH-BUS-RAW-PTR Opaque 8-byte native pointer cache.
           05  CAH-BUS-RAW-PTR           PIC X(8) VALUE LOW-VALUES.
      *> @record CAH-ACT-HDL Actor instance handle ('CAHACT01').
       01  CAH-ACT-HDL.
      *> @field CAH-ACT-TAG Magic type tag ('CAHACT01').
           05  CAH-ACT-TAG               PIC X(8) VALUE "CAHACT01".
      *> @field CAH-ACT-TAG-VALID Condition confirming actor tag.
               88  CAH-ACT-TAG-VALID              VALUE "CAHACT01".
      *> @field CAH-ACT-SLOT 1-based handle registry slot index.
           05  CAH-ACT-SLOT              PIC 9(9) COMP-5 VALUE 0.
      *> @field CAH-ACT-GEN Monotonic slot generation counter.
           05  CAH-ACT-GEN               PIC 9(9) COMP-5 VALUE 0.
      *> @field CAH-ACT-RAW-PTR Opaque 8-byte native pointer cache.
           05  CAH-ACT-RAW-PTR           PIC X(8) VALUE LOW-VALUES.
      *> @record CAH-PROC-HDL Child process handle ('CAHPRC01').
       01  CAH-PROC-HDL.
      *> @field CAH-PRC-TAG Magic type tag ('CAHPRC01').
           05  CAH-PRC-TAG               PIC X(8) VALUE "CAHPRC01".
      *> @field CAH-PRC-TAG-VALID Condition confirming process tag.
               88  CAH-PRC-TAG-VALID              VALUE "CAHPRC01".
      *> @field CAH-PRC-SLOT 1-based handle registry slot index.
           05  CAH-PRC-SLOT              PIC 9(9) COMP-5 VALUE 0.
      *> @field CAH-PRC-GEN Monotonic slot generation counter.
           05  CAH-PRC-GEN               PIC 9(9) COMP-5 VALUE 0.
      *> @field CAH-PRC-RAW-PTR Opaque 8-byte native pointer cache.
           05  CAH-PRC-RAW-PTR           PIC X(8) VALUE LOW-VALUES.
      *> @record CAH-PIPE-HDL IPC pipe pair handle ('CAHPIP01').
       01  CAH-PIPE-HDL.
      *> @field CAH-PIP-TAG Magic type tag ('CAHPIP01').
           05  CAH-PIP-TAG               PIC X(8) VALUE "CAHPIP01".
      *> @field CAH-PIP-TAG-VALID Condition confirming pipe tag.
               88  CAH-PIP-TAG-VALID              VALUE "CAHPIP01".
      *> @field CAH-PIP-SLOT 1-based handle registry slot index.
           05  CAH-PIP-SLOT              PIC 9(9) COMP-5 VALUE 0.
      *> @field CAH-PIP-GEN Monotonic slot generation counter.
           05  CAH-PIP-GEN               PIC 9(9) COMP-5 VALUE 0.
      *> @field CAH-PIP-RAW-PTR Opaque 8-byte native pointer cache.
           05  CAH-PIP-RAW-PTR           PIC X(8) VALUE LOW-VALUES.
      *> @record CAH-CMP-HDL Multiplatform progress binding
      *>  ('CAHCMP01').
       01  CAH-CMP-HDL.
      *> @field CAH-CMP-TAG Magic type tag ('CAHCMP01').
           05  CAH-CMP-TAG               PIC X(8) VALUE "CAHCMP01".
      *> @field CAH-CMP-TAG-VALID Condition confirming CMP handle tag.
               88  CAH-CMP-TAG-VALID              VALUE "CAHCMP01".
      *> @field CAH-CMP-SLOT 1-based handle registry slot index.
           05  CAH-CMP-SLOT              PIC 9(9) COMP-5 VALUE 0.
      *> @field CAH-CMP-GEN Monotonic slot generation counter.
           05  CAH-CMP-GEN               PIC 9(9) COMP-5 VALUE 0.
      *> @field CAH-CMP-RAW-PTR Opaque 8-byte native pointer cache.
           05  CAH-CMP-RAW-PTR           PIC X(8) VALUE LOW-VALUES.
      *> @record CAH-BUF-DESC Arbitrary-length buffer descriptor.
       01  CAH-BUF-DESC.
      *> @field CAH-BUF-TAG Magic type tag ('CAHBUF01').
           05  CAH-BUF-TAG               PIC X(8) VALUE "CAHBUF01".
      *> @field CAH-BUF-TAG-VALID Condition confirming buffer tag.
               88  CAH-BUF-TAG-VALID              VALUE "CAHBUF01".
      *> @field CAH-BUF-LEN Active payload byte length (0..CAP).
           05  CAH-BUF-LEN               PIC 9(9) COMP-5 VALUE 0.
      *> @field CAH-BUF-CAP Caller storage byte capacity.
           05  CAH-BUF-CAP               PIC 9(9) COMP-5 VALUE 0.
      *> @field CAH-BUF-TRIM-MODE Trim/validation mode selector.
           05  CAH-BUF-TRIM-MODE         PIC 9(4) COMP-5 VALUE 0.
      *> @field CAH-TRIM-NONE Preserve exact LEN bytes including NULs.
               88  CAH-TRIM-NONE                  VALUE 0.
      *> @field CAH-TRIM-TRAILING Trim trailing ASCII spaces (0x20).
               88  CAH-TRIM-TRAILING              VALUE 1.
      *> @field CAH-TRIM-UTF8 Trim trailing spaces & validate UTF-8.
               88  CAH-TRIM-UTF8                  VALUE 2.
      *> @field CAH-BUF-PAD Explicit 2-byte ABI alignment padding.
           05  CAH-BUF-PAD               PIC 9(4) COMP-5 VALUE 0.
