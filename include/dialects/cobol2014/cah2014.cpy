      *> @file cah2014.cpy
      *> @brief ISO/IEC 1989:2014 (COBOL-2014) IEEE-754 floating-point
      *>        telemetry metrics and dynamic header table copybook.
      *> @module CAH2014
      *> @record CAH14-METRICS IEEE-754 binary & decimal HTTP metrics.
       01  CAH14-METRICS.
      *> @field CAH14-PROGRESS-PCT IEEE-754 binary32 progress 0..100.
           05  CAH14-PROGRESS-PCT        USAGE FLOAT-SHORT VALUE 0.0.
      *> @field CAH14-LATENCY-SEC IEEE-754 binary64 latency seconds.
           05  CAH14-LATENCY-SEC         USAGE FLOAT-LONG VALUE 0.0.
      *> @field CAH14-BACKOFF-MS IEEE-754 decimal64 retry backoff ms.
           05  CAH14-BACKOFF-MS          USAGE FLOAT-DECIMAL-16
                                         VALUE 0.0.
      *> @field CAH14-THROUGHPUT-BPS IEEE-754 decimal128 throughput.
           05  CAH14-THROUGHPUT-BPS      USAGE FLOAT-DECIMAL-34
                                         VALUE 0.0.
      *> @record CAH14-DYN-HEADERS Dynamic-capacity header collection.
       01  CAH14-DYN-HEADERS.
      *> @field CAH14-DYN-COUNT Active dynamic header count (0..128).
           05  CAH14-DYN-COUNT           PIC 9(4) COMP-5 VALUE 0.
      *> @field CAH14-DYN-CAP Current logical capacity (1..128).
           05  CAH14-DYN-CAP             PIC 9(4) COMP-5 VALUE 8.
      *> @field CAH14-DYN-ROW Dynamic header key/value slot.
           05  CAH14-DYN-ROW OCCURS 128 TIMES.
      *> @field CAH14-ROW-KEY 64-char header key.
               10  CAH14-ROW-KEY         PIC X(64).
      *> @field CAH14-ROW-VAL 256-char header value.
               10  CAH14-ROW-VAL         PIC X(256).
