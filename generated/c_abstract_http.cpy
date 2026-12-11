      *> @file c_abstract_http.cpy
      *> @brief Auto-generated Dual Fixed/Free COBOL ABI Copybook.
      *> @module COBOL-ABSTRACT-HTTP-RAW
      *> @details Byte-exact C ABI constants, enums, and records.
      *> @record CDD-FFI-ABI-READY Sentinel ABI readiness constant.
       01 CDD-FFI-ABI-READY CONSTANT AS 1.

      *> @record C-ABSTRACT-HTTP-ENABLE-WEB-57E C ABI item.
       01 C-ABSTRACT-HTTP-ENABLE-WEB-57E CONSTANT AS 1.

      *> @record C-ABSTRACT-HTTP-ENABLE-SSE C ABI item.
       01 C-ABSTRACT-HTTP-ENABLE-SSE CONSTANT AS 1.

      *> @record C-ABSTRACT-HTTP-MULTIPLATF-38F C ABI item.
       01 C-ABSTRACT-HTTP-MULTIPLATF-38F CONSTANT AS 1.

      *> @record C-ABSTRACT-HTTP-SUCCESS C ABI item.
       01 C-ABSTRACT-HTTP-SUCCESS CONSTANT AS 0.
      *> @record C-ABSTRACT-HTTP-ERR-INVAL C ABI item.
       01 C-ABSTRACT-HTTP-ERR-INVAL CONSTANT AS -1.
      *> @record C-ABSTRACT-HTTP-ERR-NOMEM C ABI item.
       01 C-ABSTRACT-HTTP-ERR-NOMEM CONSTANT AS -2.
      *> @record C-ABSTRACT-HTTP-ERR-IO C ABI item.
       01 C-ABSTRACT-HTTP-ERR-IO CONSTANT AS -3.
      *> @record C-ABSTRACT-HTTP-ERR-NOTSUP C ABI item.
       01 C-ABSTRACT-HTTP-ERR-NOTSUP CONSTANT AS -4.
      *> @record C-ABSTRACT-HTTP-ERR-TIMEOUT C ABI item.
       01 C-ABSTRACT-HTTP-ERR-TIMEOUT CONSTANT AS -5.
      *> @record C-ABSTRACT-HTTP-ERR-SYSCALL C ABI item.
       01 C-ABSTRACT-HTTP-ERR-SYSCALL CONSTANT AS -6.
      *> @record C-ABSTRACT-HTTP-ERR-WS-FRAMING C ABI item.
       01 C-ABSTRACT-HTTP-ERR-WS-FRAMING CONSTANT AS -1001.
      *> @record C-ABSTRACT-HTTP-ERR-WS-HAN-6EE C ABI item.
       01 C-ABSTRACT-HTTP-ERR-WS-HAN-6EE CONSTANT AS -1002.
      *> @record C-ABSTRACT-HTTP-ERR-SSE-PARSE C ABI item.
       01 C-ABSTRACT-HTTP-ERR-SSE-PARSE CONSTANT AS -1003.
      *> @record C-ABSTRACT-HTTP-ERR-SSE-OOM C ABI item.
       01 C-ABSTRACT-HTTP-ERR-SSE-OOM CONSTANT AS -1004.
      *> @record C-ABSTRACT-HTTP-ERR-WS-CLOSED C ABI item.
       01 C-ABSTRACT-HTTP-ERR-WS-CLOSED CONSTANT AS -1005.
      *> @record C-ABSTRACT-HTTP-ERR-ACCES C ABI item.
       01 C-ABSTRACT-HTTP-ERR-ACCES CONSTANT AS 13.
      *> @record C-ABSTRACT-HTTP-ERR-EXIST C ABI item.
       01 C-ABSTRACT-HTTP-ERR-EXIST CONSTANT AS 17.
      *> @record C-ABSTRACT-HTTP-ERR-LOOP C ABI item.
       01 C-ABSTRACT-HTTP-ERR-LOOP CONSTANT AS 40.
      *> @record C-ABSTRACT-HTTP-ERR-MSGSIZE C ABI item.
       01 C-ABSTRACT-HTTP-ERR-MSGSIZE CONSTANT AS 90.
      *> @record C-ABSTRACT-HTTP-ERR-CONNRE-BC7 C ABI item.
       01 C-ABSTRACT-HTTP-ERR-CONNRE-BC7 CONSTANT AS 111.
      *> @record C-ABSTRACT-HTTP-ERR-HOSTUN-D45 C ABI item.
       01 C-ABSTRACT-HTTP-ERR-HOSTUN-D45 CONSTANT AS 113.
      *> @record C-ABSTRACT-HTTP-ERR-CANCELED C ABI item.
       01 C-ABSTRACT-HTTP-ERR-CANCELED CONSTANT AS 22.
      *> @record C-ABSTRACT-HTTP-ERROR-ITEM C ABI item.
       01 C-ABSTRACT-HTTP-ERROR-ITEM USAGE BINARY-LONG SIGNED.
      *> @field IS-C-ABSTRACT-HTTP-SUCCESS C ABI item.
          88 IS-C-ABSTRACT-HTTP-SUCCESS VALUE 0.
      *> @field IS-C-ABSTRACT-HTTP-ERR-INVAL C ABI item.
          88 IS-C-ABSTRACT-HTTP-ERR-INVAL VALUE -1.
      *> @field IS-C-ABSTRACT-HTTP-ERR-NOMEM C ABI item.
          88 IS-C-ABSTRACT-HTTP-ERR-NOMEM VALUE -2.
      *> @field IS-C-ABSTRACT-HTTP-ERR-IO C ABI item.
          88 IS-C-ABSTRACT-HTTP-ERR-IO VALUE -3.
      *> @field IS-C-ABSTRACT-HTTP-ERR-NOTSUP C ABI item.
          88 IS-C-ABSTRACT-HTTP-ERR-NOTSUP VALUE -4.
      *> @field IS-C-ABSTRACT-HTTP-ERR-TIMEOUT C ABI item.
          88 IS-C-ABSTRACT-HTTP-ERR-TIMEOUT VALUE -5.
      *> @field IS-C-ABSTRACT-HTTP-ERR-SYSCALL C ABI item.
          88 IS-C-ABSTRACT-HTTP-ERR-SYSCALL VALUE -6.
      *> @field IS-C-ABSTRACT-HTTP-ERR-WS-3CF C ABI item.
          88 IS-C-ABSTRACT-HTTP-ERR-WS-3CF VALUE -1001.
      *> @field IS-C-ABSTRACT-HTTP-ERR-WS-6EE C ABI item.
          88 IS-C-ABSTRACT-HTTP-ERR-WS-6EE VALUE -1002.
      *> @field IS-C-ABSTRACT-HTTP-ERR-SSE-97C C ABI item.
          88 IS-C-ABSTRACT-HTTP-ERR-SSE-97C VALUE -1003.
      *> @field IS-C-ABSTRACT-HTTP-ERR-SSE-OOM C ABI item.
          88 IS-C-ABSTRACT-HTTP-ERR-SSE-OOM VALUE -1004.
      *> @field IS-C-ABSTRACT-HTTP-ERR-WS-BBE C ABI item.
          88 IS-C-ABSTRACT-HTTP-ERR-WS-BBE VALUE -1005.
      *> @field IS-C-ABSTRACT-HTTP-ERR-ACCES C ABI item.
          88 IS-C-ABSTRACT-HTTP-ERR-ACCES VALUE 13.
      *> @field IS-C-ABSTRACT-HTTP-ERR-EXIST C ABI item.
          88 IS-C-ABSTRACT-HTTP-ERR-EXIST VALUE 17.
      *> @field IS-C-ABSTRACT-HTTP-ERR-LOOP C ABI item.
          88 IS-C-ABSTRACT-HTTP-ERR-LOOP VALUE 40.
      *> @field IS-C-ABSTRACT-HTTP-ERR-MSGSIZE C ABI item.
          88 IS-C-ABSTRACT-HTTP-ERR-MSGSIZE VALUE 90.
      *> @field IS-C-ABSTRACT-HTTP-ERR-CON-BC7 C ABI item.
          88 IS-C-ABSTRACT-HTTP-ERR-CON-BC7 VALUE 111.
      *> @field IS-C-ABSTRACT-HTTP-ERR-HOS-D45 C ABI item.
          88 IS-C-ABSTRACT-HTTP-ERR-HOS-D45 VALUE 113.
      *> @field IS-C-ABSTRACT-HTTP-ERR-CAN-142 C ABI item.
          88 IS-C-ABSTRACT-HTTP-ERR-CAN-142 VALUE 22.

      *> @record HTTP-GET C ABI item.
       01 HTTP-GET CONSTANT AS 0.
      *> @record HTTP-POST C ABI item.
       01 HTTP-POST CONSTANT AS 1.
      *> @record HTTP-PUT C ABI item.
       01 HTTP-PUT CONSTANT AS 2.
      *> @record HTTP-DELETE C ABI item.
       01 HTTP-DELETE CONSTANT AS 3.
      *> @record HTTP-PATCH C ABI item.
       01 HTTP-PATCH CONSTANT AS 4.
      *> @record HTTP-HEAD C ABI item.
       01 HTTP-HEAD CONSTANT AS 5.
      *> @record HTTP-OPTIONS C ABI item.
       01 HTTP-OPTIONS CONSTANT AS 6.
      *> @record HTTP-TRACE C ABI item.
       01 HTTP-TRACE CONSTANT AS 7.
      *> @record HTTP-QUERY C ABI item.
       01 HTTP-QUERY CONSTANT AS 8.
      *> @record HTTP-CONNECT C ABI item.
       01 HTTP-CONNECT CONSTANT AS 9.
      *> @record HTTP-METHOD-ITEM C ABI item.
       01 HTTP-METHOD-ITEM USAGE BINARY-LONG SIGNED.
      *> @field IS-HTTP-GET C ABI item.
          88 IS-HTTP-GET VALUE 0.
      *> @field IS-HTTP-POST C ABI item.
          88 IS-HTTP-POST VALUE 1.
      *> @field IS-HTTP-PUT C ABI item.
          88 IS-HTTP-PUT VALUE 2.
      *> @field IS-HTTP-DELETE C ABI item.
          88 IS-HTTP-DELETE VALUE 3.
      *> @field IS-HTTP-PATCH C ABI item.
          88 IS-HTTP-PATCH VALUE 4.
      *> @field IS-HTTP-HEAD C ABI item.
          88 IS-HTTP-HEAD VALUE 5.
      *> @field IS-HTTP-OPTIONS C ABI item.
          88 IS-HTTP-OPTIONS VALUE 6.
      *> @field IS-HTTP-TRACE C ABI item.
          88 IS-HTTP-TRACE VALUE 7.
      *> @field IS-HTTP-QUERY C ABI item.
          88 IS-HTTP-QUERY VALUE 8.
      *> @field IS-HTTP-CONNECT C ABI item.
          88 IS-HTTP-CONNECT VALUE 9.

      *> @record HTTP-RETRY-NONE C ABI item.
       01 HTTP-RETRY-NONE CONSTANT AS 0.
      *> @record HTTP-RETRY-LINEAR C ABI item.
       01 HTTP-RETRY-LINEAR CONSTANT AS 1.
      *> @record HTTP-RETRY-EXPONENTIAL C ABI item.
       01 HTTP-RETRY-EXPONENTIAL CONSTANT AS 2.
      *> @record HTTP-RETRY-POLICY-ITEM C ABI item.
       01 HTTP-RETRY-POLICY-ITEM USAGE BINARY-LONG SIGNED.
      *> @field IS-HTTP-RETRY-NONE C ABI item.
          88 IS-HTTP-RETRY-NONE VALUE 0.
      *> @field IS-HTTP-RETRY-LINEAR C ABI item.
          88 IS-HTTP-RETRY-LINEAR VALUE 1.
      *> @field IS-HTTP-RETRY-EXPONENTIAL C ABI item.
          88 IS-HTTP-RETRY-EXPONENTIAL VALUE 2.

      *> @record HTTP-HEADER C ABI struct.
       01 HTTP-HEADER.
      *> @field CDD-KEY C ABI item.
          05 CDD-KEY USAGE POINTER.
      *> | < Header name (allocated)
      *> @field CDD-VALUE C ABI item.
          05 CDD-VALUE USAGE POINTER.

      *> | < Content-Type of the part (e.g. "application/json"),
      *> | optional
      *> @record HTTP-HEADERS C ABI struct.
       01 HTTP-HEADERS.
      *> @field HEADERS C ABI item.
          05 HEADERS USAGE POINTER.
      *> | < Dynamic array of headers
      *> @field CDD-COUNT C ABI item.
          05 CDD-COUNT USAGE BINARY-DOUBLE UNSIGNED.
      *> | < Number of headers used
      *> @field CAPACITY C ABI item.
          05 CAPACITY USAGE BINARY-DOUBLE UNSIGNED.

      *> @record HTTP-PART C ABI struct.
       01 HTTP-PART.
      *> @field NAME C ABI item.
          05 NAME USAGE POINTER.
      *> | < Form field name
      *> @field FILENAME C ABI item.
          05 FILENAME USAGE POINTER.
      *> | < Filename (optional, implies file upload)
      *> @field CONTENT-TYPE C ABI item.
          05 CONTENT-TYPE USAGE POINTER.
      *> | < Content-Type of the part (e.g. "application/json"),
      *> | optional
      *> @field HEADERS C ABI item.
          05 HEADERS PIC X(24).
      *> | < Optional per-part headers
      *> @field CDD-DATA C ABI item.
          05 CDD-DATA USAGE POINTER.
      *> | < Pointer to data buffer
      *> @field DATA-LEN C ABI item.
          05 DATA-LEN USAGE BINARY-DOUBLE UNSIGNED.

      *> | < Length of raw body
      *> @record HTTP-PARTS C ABI struct.
       01 HTTP-PARTS.
      *> @field PARTS C ABI item.
          05 PARTS USAGE POINTER.
      *> | < Dynamic array of parts
      *> @field CDD-COUNT C ABI item.
          05 CDD-COUNT USAGE BINARY-DOUBLE UNSIGNED.
      *> | < Number of parts used
      *> @field CAPACITY C ABI item.
          05 CAPACITY USAGE BINARY-DOUBLE UNSIGNED.

      *> @record HTTP-ON-CHUNK-FN C ABI item.
       01 HTTP-ON-CHUNK-FN USAGE PROGRAM-POINTER.

      *> @record C-ABSTRACT-HTTP-ERROR-T C ABI item.
       01 C-ABSTRACT-HTTP-ERROR-T USAGE BINARY-LONG SIGNED.

      *> @record HTTP-READ-CHUNK-FN C ABI item.
       01 HTTP-READ-CHUNK-FN USAGE PROGRAM-POINTER.

      *> @record HTTP-ON-PROGRESS-FN C ABI item.
       01 HTTP-ON-PROGRESS-FN USAGE PROGRAM-POINTER.

      *> @record HTTP-REQUEST C ABI struct.
       01 HTTP-REQUEST.
      *> @field URL C ABI item.
          05 URL USAGE POINTER.
      *> | < Full destination URL
      *> @field CDD-METHOD C ABI item.
          05 CDD-METHOD USAGE BINARY-LONG SIGNED.
      *> | < HTTP Verb
      *> @field FILLER Explicit C ABI alignment padding.
          05 FILLER PIC X(4).
      *> @field HEADERS C ABI item.
          05 HEADERS PIC X(24).
      *> | < Request headers
      *> @field BODY C ABI item.
          05 BODY USAGE POINTER.
      *> | < Raw body payload (mutually exclusive with parts generally,
      *> | but flattened parts end up here)
      *> @field BODY-LEN C ABI item.
          05 BODY-LEN USAGE BINARY-DOUBLE UNSIGNED.
      *> | < Length of raw body
      *> @field PARTS C ABI item.
          05 PARTS PIC X(24).
      *> | < Multipart segments (if any)
      *> @field ON-CHUNK C ABI item.
          05 ON-CHUNK USAGE PROGRAM-POINTER.
      *> | < Optional callback for streaming response bodies
      *> @field ON-CHUNK-USER-DATA C ABI item.
          05 ON-CHUNK-USER-DATA USAGE POINTER.
      *> | < User data passed to the on_chunk callback
      *> @field READ-CHUNK C ABI item.
          05 READ-CHUNK USAGE PROGRAM-POINTER.
      *> | < Optional callback for streaming request bodies
      *> @field READ-CHUNK-USER-DATA C ABI item.
          05 READ-CHUNK-USER-DATA USAGE POINTER.
      *> | < User data for the read_chunk callback
      *> @field EXPECTED-BODY-LEN C ABI item.
          05 EXPECTED-BODY-LEN USAGE BINARY-DOUBLE UNSIGNED.
      *> | < Expected total upload size (set to 0 for
      *> | unknown/chunked)
      *> @field ON-PROGRESS C ABI item.
          05 ON-PROGRESS USAGE PROGRAM-POINTER.
      *> | < Optional upload/download progress callback
      *> @field ON-PROGRESS-USER-DATA C ABI item.
          05 ON-PROGRESS-USER-DATA USAGE POINTER.
      *> | < User data passed to on_progress
      *> @field CANCEL-TOKEN C ABI item.
          05 CANCEL-TOKEN USAGE POINTER.
      *> | < Optional cooperative cancellation flag
      *> | (non-zero aborts)
      *> @field WS-CTX C ABI item.
          05 WS-CTX USAGE POINTER.
      *> | < Opaque WebSocket stream context
      *> @field SSE-CTX C ABI item.
          05 SSE-CTX USAGE POINTER.

      *> | < Error code if request failed
      *> @record HTTP-RESPONSE C ABI struct.
       01 HTTP-RESPONSE.
      *> @field STATUS-CODE C ABI item.
          05 STATUS-CODE USAGE BINARY-LONG SIGNED.
      *> | < HTTP Status Code (e.g. 200, 404)
      *> @field FILLER Explicit C ABI alignment padding.
          05 FILLER PIC X(4).
      *> @field HEADERS C ABI item.
          05 HEADERS PIC X(24).
      *> | < Response Headers
      *> @field BODY C ABI item.
          05 BODY USAGE POINTER.
      *> | < Response Body Payload
      *> @field BODY-LEN C ABI item.
          05 BODY-LEN USAGE BINARY-DOUBLE UNSIGNED.

      *> @record HTTP-COOKIE C ABI struct.
       01 HTTP-COOKIE.
      *> @field NAME C ABI item.
          05 NAME USAGE POINTER.
      *> | < Cookie name (allocated)
      *> @field CDD-VALUE C ABI item.
          05 CDD-VALUE USAGE POINTER.
      *> | < Cookie value (allocated)
      *> @field DOMAIN C ABI item.
          05 DOMAIN USAGE POINTER.
      *> | < Domain attribute (allocated, optional)
      *> @field PATH C ABI item.
          05 PATH USAGE POINTER.
      *> | < Path attribute (allocated, optional)
      *> @field SAME-SITE C ABI item.
          05 SAME-SITE USAGE POINTER.
      *> | < SameSite attribute (allocated, optional)
      *> @field EXPIRES C ABI item.
          05 EXPIRES USAGE BINARY-DOUBLE SIGNED.
      *> | < Expiration timestamp (unix epoch), 0 if session cookie
      *> @field SECURE C ABI item.
          05 SECURE USAGE BINARY-LONG SIGNED.
      *> | < Secure flag (1 = true, 0 = false)
      *> @field HTTP-ONLY C ABI item.
          05 HTTP-ONLY USAGE BINARY-LONG SIGNED.

      *> | < Backoff strategy
      *> @record HTTP-COOKIE-JAR C ABI struct.
       01 HTTP-COOKIE-JAR.
      *> @field COOKIES C ABI item.
          05 COOKIES USAGE POINTER.
      *> | < Dynamic array of cookies
      *> @field CDD-COUNT C ABI item.
          05 CDD-COUNT USAGE BINARY-DOUBLE UNSIGNED.
      *> | < Number of cookies stored
      *> @field CAPACITY C ABI item.
          05 CAPACITY USAGE BINARY-DOUBLE UNSIGNED.

      *> @record MODALITY-SYNC C ABI item.
       01 MODALITY-SYNC CONSTANT AS 0.
      *> @record MODALITY-ASYNC C ABI item.
       01 MODALITY-ASYNC CONSTANT AS 1.
      *> @record MODALITY-THREAD-POOL C ABI item.
       01 MODALITY-THREAD-POOL CONSTANT AS 2.
      *> @record MODALITY-MULTIPROCESS C ABI item.
       01 MODALITY-MULTIPROCESS CONSTANT AS 3.
      *> @record MODALITY-GREENTHREAD C ABI item.
       01 MODALITY-GREENTHREAD CONSTANT AS 4.
      *> @record MODALITY-MESSAGE-PASSING C ABI item.
       01 MODALITY-MESSAGE-PASSING CONSTANT AS 5.
      *> @record EXECUTION-MODALITY-ITEM C ABI item.
       01 EXECUTION-MODALITY-ITEM USAGE BINARY-LONG SIGNED.
      *> @field IS-MODALITY-SYNC C ABI item.
          88 IS-MODALITY-SYNC VALUE 0.
      *> @field IS-MODALITY-ASYNC C ABI item.
          88 IS-MODALITY-ASYNC VALUE 1.
      *> @field IS-MODALITY-THREAD-POOL C ABI item.
          88 IS-MODALITY-THREAD-POOL VALUE 2.
      *> @field IS-MODALITY-MULTIPROCESS C ABI item.
          88 IS-MODALITY-MULTIPROCESS VALUE 3.
      *> @field IS-MODALITY-GREENTHREAD C ABI item.
          88 IS-MODALITY-GREENTHREAD VALUE 4.
      *> @field IS-MODALITY-MESSAGE-PASSING C ABI item.
          88 IS-MODALITY-MESSAGE-PASSING VALUE 5.

      *> @record MODALITY-CONTEXT C ABI struct.
       01 MODALITY-CONTEXT.
      *> @field MODALITY C ABI item.
          05 MODALITY USAGE BINARY-LONG SIGNED.
      *> | < The specific modality selected
      *> @field FILLER Explicit C ABI alignment padding.
          05 FILLER PIC X(4).
      *> @field INTERNAL-CTX C ABI item.
          05 INTERNAL-CTX USAGE POINTER.

      *> @record HTTP-FUTURE C ABI struct.
       01 HTTP-FUTURE.
      *> @field IS-READY C ABI item.
          05 IS-READY USAGE BINARY-LONG SIGNED.
      *> | < 1 if completed, 0 otherwise
      *> @field ERROR-CODE C ABI item.
          05 ERROR-CODE USAGE BINARY-LONG SIGNED.
      *> | < Error code if request failed
      *> @field RESPONSE C ABI item.
          05 RESPONSE USAGE POINTER.
      *> | < The resulting response, if successful
      *> @field INTERNAL-STATE C ABI item.
          05 INTERNAL-STATE USAGE POINTER.

      *> @record HTTP-MULTI-REQUEST C ABI struct.
       01 HTTP-MULTI-REQUEST.
      *> @field REQUESTS C ABI item.
          05 REQUESTS USAGE POINTER.
      *> | < Array of pointers to requests
      *> @field CDD-COUNT C ABI item.
          05 CDD-COUNT USAGE BINARY-DOUBLE UNSIGNED.
      *> | < Number of requests
      *> @field CAPACITY C ABI item.
          05 CAPACITY USAGE BINARY-DOUBLE UNSIGNED.

      *> @record HTTP-VERSION-DEFAULT C ABI item.
       01 HTTP-VERSION-DEFAULT CONSTANT AS 0.
      *> @record HTTP-VERSION-1-0 C ABI item.
       01 HTTP-VERSION-1-0 CONSTANT AS 1.
      *> @record HTTP-VERSION-1-1 C ABI item.
       01 HTTP-VERSION-1-1 CONSTANT AS 2.
      *> @record HTTP-VERSION-2 C ABI item.
       01 HTTP-VERSION-2 CONSTANT AS 4.
      *> @record HTTP-VERSION-3 C ABI item.
       01 HTTP-VERSION-3 CONSTANT AS 8.
      *> @record HTTP-VERSION-ANY C ABI item.
       01 HTTP-VERSION-ANY CONSTANT AS 15.
      *> @record HTTP-VERSION-ITEM C ABI item.
       01 HTTP-VERSION-ITEM USAGE BINARY-LONG SIGNED.
      *> @field IS-HTTP-VERSION-DEFAULT C ABI item.
          88 IS-HTTP-VERSION-DEFAULT VALUE 0.
      *> @field IS-HTTP-VERSION-1-0 C ABI item.
          88 IS-HTTP-VERSION-1-0 VALUE 1.
      *> @field IS-HTTP-VERSION-1-1 C ABI item.
          88 IS-HTTP-VERSION-1-1 VALUE 2.
      *> @field IS-HTTP-VERSION-2 C ABI item.
          88 IS-HTTP-VERSION-2 VALUE 4.
      *> @field IS-HTTP-VERSION-3 C ABI item.
          88 IS-HTTP-VERSION-3 VALUE 8.
      *> @field IS-HTTP-VERSION-ANY C ABI item.
          88 IS-HTTP-VERSION-ANY VALUE 15.

      *> @record HTTP-TLS-VERSION-DEFAULT C ABI item.
       01 HTTP-TLS-VERSION-DEFAULT CONSTANT AS 0.
      *> @record HTTP-TLS-VERSION-1-0 C ABI item.
       01 HTTP-TLS-VERSION-1-0 CONSTANT AS 1.
      *> @record HTTP-TLS-VERSION-1-1 C ABI item.
       01 HTTP-TLS-VERSION-1-1 CONSTANT AS 2.
      *> @record HTTP-TLS-VERSION-1-2 C ABI item.
       01 HTTP-TLS-VERSION-1-2 CONSTANT AS 4.
      *> @record HTTP-TLS-VERSION-1-3 C ABI item.
       01 HTTP-TLS-VERSION-1-3 CONSTANT AS 8.
      *> @record HTTP-TLS-VERSION-ANY C ABI item.
       01 HTTP-TLS-VERSION-ANY CONSTANT AS 15.
      *> @record HTTP-TLS-VERSION-ITEM C ABI item.
       01 HTTP-TLS-VERSION-ITEM USAGE BINARY-LONG SIGNED.
      *> @field IS-HTTP-TLS-VERSION-DEFAULT C ABI item.
          88 IS-HTTP-TLS-VERSION-DEFAULT VALUE 0.
      *> @field IS-HTTP-TLS-VERSION-1-0 C ABI item.
          88 IS-HTTP-TLS-VERSION-1-0 VALUE 1.
      *> @field IS-HTTP-TLS-VERSION-1-1 C ABI item.
          88 IS-HTTP-TLS-VERSION-1-1 VALUE 2.
      *> @field IS-HTTP-TLS-VERSION-1-2 C ABI item.
          88 IS-HTTP-TLS-VERSION-1-2 VALUE 4.
      *> @field IS-HTTP-TLS-VERSION-1-3 C ABI item.
          88 IS-HTTP-TLS-VERSION-1-3 VALUE 8.
      *> @field IS-HTTP-TLS-VERSION-ANY C ABI item.
          88 IS-HTTP-TLS-VERSION-ANY VALUE 15.

      *> | < Base URL for API calls
      *> @record HTTP-CONFIG C ABI struct.
       01 HTTP-CONFIG.
      *> @field TIMEOUT-MS C ABI item.
          05 TIMEOUT-MS USAGE BINARY-DOUBLE SIGNED.
      *> | < General timeout in milliseconds
      *> @field CONNECT-TIMEOUT-MS C ABI item.
          05 CONNECT-TIMEOUT-MS USAGE BINARY-DOUBLE SIGNED.
      *> | < Connect timeout in milliseconds (0 to use
      *> | timeout_ms)
      *> @field READ-TIMEOUT-MS C ABI item.
          05 READ-TIMEOUT-MS USAGE BINARY-DOUBLE SIGNED.
      *> | < Receive/Read timeout in milliseconds (0 to use
      *> | timeout_ms)
      *> @field WRITE-TIMEOUT-MS C ABI item.
          05 WRITE-TIMEOUT-MS USAGE BINARY-DOUBLE SIGNED.
      *> | < Send/Write timeout in milliseconds (0 to use
      *> | timeout_ms)
      *> @field VERIFY-PEER C ABI item.
          05 VERIFY-PEER USAGE BINARY-LONG SIGNED.
      *> | < 1 to verify SSL peer, 0 to ignore
      *> @field VERIFY-HOST C ABI item.
          05 VERIFY-HOST USAGE BINARY-LONG SIGNED.
      *> | < 1 to verify SSL host, 0 to ignore
      *> @field FOLLOW-REDIRECTS C ABI item.
          05 FOLLOW-REDIRECTS USAGE BINARY-LONG SIGNED.
      *> | < 1 to automatically follow 3xx redirects, 0 to
      *> | disable
      *> @field FILLER Explicit C ABI alignment padding.
          05 FILLER PIC X(4).
      *> @field USER-AGENT C ABI item.
          05 USER-AGENT USAGE POINTER.
      *> | < Custom User-Agent string
      *> @field PROXY-URL C ABI item.
          05 PROXY-URL USAGE POINTER.
      *> | < Proxy URL (e.g. "http://10.0.0.1:8080")
      *> @field PROXY-USERNAME C ABI item.
          05 PROXY-USERNAME USAGE POINTER.
      *> | < Proxy basic auth username (optional)
      *> @field PROXY-PASSWORD C ABI item.
          05 PROXY-PASSWORD USAGE POINTER.
      *> | < Proxy basic auth password (optional)
      *> @field RETRY-COUNT C ABI item.
          05 RETRY-COUNT USAGE BINARY-LONG SIGNED.
      *> | < Max retries on failure (default 0)
      *> @field RETRY-POLICY C ABI item.
          05 RETRY-POLICY USAGE BINARY-LONG SIGNED.
      *> | < Backoff strategy
      *> @field COOKIE-JAR C ABI item.
          05 COOKIE-JAR USAGE POINTER.
      *> | < Optional shared cookie jar for
      *> | persistence across requests
      *> @field MODALITY C ABI item.
          05 MODALITY USAGE BINARY-LONG SIGNED.
      *> | < Execution paradigm
      *> @field FILLER Explicit C ABI alignment padding.
          05 FILLER PIC X(4).
      *> @field MIN-THREADS C ABI item.
          05 MIN-THREADS USAGE BINARY-DOUBLE UNSIGNED.
      *> | < Min threads for thread pool modality
      *> @field MAX-THREADS C ABI item.
          05 MAX-THREADS USAGE BINARY-DOUBLE UNSIGNED.
      *> | < Max threads for thread pool modality
      *> @field VERSION-MASK C ABI item.
          05 VERSION-MASK USAGE BINARY-LONG UNSIGNED.
      *> | < Preferred HTTP version(s) (bitmask of enum
      *> | HttpVersion)
      *> @field TLS-VERSION-MASK C ABI item.
          05 TLS-VERSION-MASK USAGE BINARY-LONG UNSIGNED.
      *> | < Allowed TLS version(s) (bitmask of enum
      *> | HttpTlsVersion)
      *> @field HTTP3-FALLBACK C ABI item.
          05 HTTP3-FALLBACK USAGE BINARY-LONG SIGNED.
      *> | < 1 to fallback to HTTP/1.1/2 if HTTP/3 fails, 0
      *> | otherwise
      *> @field FILLER Explicit C ABI alignment padding.
          05 FILLER PIC X(4).
      *> @field CA-PATH C ABI item.
          05 CA-PATH USAGE POINTER.
      *> | < Optional PEM/DER CA bundle file path
      *> @field CA-BUFFER C ABI item.
          05 CA-BUFFER USAGE POINTER.
      *> | < Optional in-memory PEM/DER CA certificate
      *> @field CA-BUFFER-LEN C ABI item.
          05 CA-BUFFER-LEN USAGE BINARY-DOUBLE UNSIGNED.
      *> | < Byte length of ca_buffer
      *> @field CLIENT-CERT-PATH C ABI item.
          05 CLIENT-CERT-PATH USAGE POINTER.
      *> | < Optional mTLS client certificate path
      *> @field CLIENT-KEY-PATH C ABI item.
          05 CLIENT-KEY-PATH USAGE POINTER.
      *> | < Optional mTLS client private key path
      *> @field CERT-PIN-SHA256 C ABI item.
          05 CERT-PIN-SHA256 USAGE POINTER.
      *> | < Optional SHA-256 SPKI pin (sha256//b64 or hex)
      *> @field KEEP-ALIVE-ENABLED C ABI item.
          05 KEEP-ALIVE-ENABLED USAGE BINARY-LONG SIGNED.
      *> | < 1 to enable HTTP/1.1 keep-alive connection
      *> | pooling, 0 to close per request
      *> @field FILLER Explicit C ABI alignment padding.
          05 FILLER PIC X(4).
      *> @field KEEP-ALIVE-IDLE-MS C ABI item.
          05 KEEP-ALIVE-IDLE-MS USAGE BINARY-DOUBLE SIGNED.
      *> | < Max idle lifetime in ms for pooled connections
      *> | (0 for backend default)
      *> @field MAX-IDLE-CONNS C ABI item.
          05 MAX-IDLE-CONNS USAGE BINARY-DOUBLE UNSIGNED.

      *> | @brief Opaque structure representing the transport backend
      *> | context.
      *> |
      *> @record HTTP-TRANSPORT-CONTEXT-HANDLE C ABI item.
       01 HTTP-TRANSPORT-CONTEXT-HANDLE USAGE POINTER.

      *> @record HTTP-SEND-FN C ABI item.
       01 HTTP-SEND-FN USAGE PROGRAM-POINTER.

      *> | @brief Opaque structure representing the asynchronous event
      *> | loop.
      *> |
      *> @record MODALITY-EVENT-LOOP-HANDLE C ABI item.
       01 MODALITY-EVENT-LOOP-HANDLE USAGE POINTER.

      *> @record HTTP-SEND-MULTI-FN C ABI item.
       01 HTTP-SEND-MULTI-FN USAGE PROGRAM-POINTER.

      *> | @brief Opaque structure representing the thread pool.
      *> |
      *> @record ABSTRACT-HTTP-THREAD-POOL-514 C ABI item.
       01 ABSTRACT-HTTP-THREAD-POOL-514 USAGE POINTER.

      *> | @brief Opaque structure representing the actor message bus.
      *> |
      *> @record ABSTRACT-HTTP-MESSAGE-BUS-A8D C ABI item.
       01 ABSTRACT-HTTP-MESSAGE-BUS-A8D USAGE POINTER.

      *> @record HTTP-CLIENT C ABI struct.
       01 HTTP-CLIENT.
      *> @field TRANSPORT C ABI item.
          05 TRANSPORT USAGE POINTER.
      *> | < Backend-specific context (CURL*, HINTERNET, etc.)
      *> @field CDD-SEND C ABI item.
          05 CDD-SEND USAGE PROGRAM-POINTER.
      *> | < Function pointer to execute requests
      *> @field SEND-MULTI C ABI item.
          05 SEND-MULTI USAGE PROGRAM-POINTER.
      *> | < Function pointer for multi/async requests
      *> @field BASE-URL C ABI item.
          05 BASE-URL USAGE POINTER.
      *> | < Base URL for API calls
      *> @field CONFIG C ABI item.
          05 CONFIG PIC X(208).
      *> | Runtime State
      *> @field LOOP C ABI item.
          05 LOOP USAGE POINTER.
      *> | < Event loop for async mode
      *> @field THREAD-POOL C ABI item.
          05 THREAD-POOL USAGE POINTER.
      *> | < Thread pool for multi-threaded mode
      *> @field MESSAGE-BUS C ABI item.
          05 MESSAGE-BUS USAGE POINTER.
      *> | < Message bus for actor message-passing mode
      *> @field USE-MULTIPROCESS-IPC C ABI item.
          05 USE-MULTIPROCESS-IPC USAGE BINARY-LONG SIGNED.
      *> @field FILLER Explicit C ABI trailing padding.
          05 FILLER PIC X(4).

      *> @record HTTP-MULTI-PROGRESS-CB C ABI item.
       01 HTTP-MULTI-PROGRESS-CB USAGE PROGRAM-POINTER.

      *> @record INLINE C ABI item.
       01 INLINE CONSTANT AS 0.

      *> @record BOOL C ABI item.
       01 BOOL CONSTANT AS 0.

      *> @record FORCEINLINE C ABI item.
       01 FORCEINLINE CONSTANT AS 0.

      *> @record ENOTSUP C ABI item.
       01 ENOTSUP CONSTANT AS 0.

      *> @record ENOSYS C ABI item.
       01 ENOSYS CONSTANT AS 0.

      *> @record ECANCELED C ABI item.
       01 ECANCELED CONSTANT AS 0.

      *> @record ELOOP C ABI item.
       01 ELOOP CONSTANT AS 40.

      *> @record ECONNREFUSED C ABI item.
       01 ECONNREFUSED CONSTANT AS 111.

      *> @record EHOSTUNREACH C ABI item.
       01 EHOSTUNREACH CONSTANT AS 113.

      *> @record C-ABSTRACT-HTTP-NUM-FORMAT C ABI item.
       01 C-ABSTRACT-HTTP-NUM-FORMAT CONSTANT AS "%I64d".

      *> @record ABSTRACT-HTTP-INT64-FMT C ABI item.
       01 ABSTRACT-HTTP-INT64-FMT CONSTANT AS "%I64d".

      *> @record NUM-LONG-FMT C ABI item.
       01 NUM-LONG-FMT CONSTANT AS "l".

      *> | @brief 64-bit signed integer for legacy MSVC
      *> @record ABSTRACT-HTTP-INT64-T C ABI item.
       01 ABSTRACT-HTTP-INT64-T USAGE BINARY-DOUBLE SIGNED.

      *> | @brief 64-bit unsigned integer for legacy MSVC
      *> @record ABSTRACT-HTTP-UINT64-T C ABI item.
       01 ABSTRACT-HTTP-UINT64-T USAGE BINARY-DOUBLE UNSIGNED.

      *> @record CMP-MODALITY-SYNC-SINGLE C ABI item.
       01 CMP-MODALITY-SYNC-SINGLE CONSTANT AS 0.
      *> @record CMP-MODALITY-SYNC-MULTI C ABI item.
       01 CMP-MODALITY-SYNC-MULTI CONSTANT AS 1.
      *> @record CMP-MODALITY-ASYNC-SINGLE C ABI item.
       01 CMP-MODALITY-ASYNC-SINGLE CONSTANT AS 2.
      *> @record CMP-MODALITY-ASYNC-MULTI C ABI item.
       01 CMP-MODALITY-ASYNC-MULTI CONSTANT AS 3.
      *> @record CMP-MODALITY-GREENTHREADS C ABI item.
       01 CMP-MODALITY-GREENTHREADS CONSTANT AS 4.
      *> @record CMP-MODALITY-MULTIPROCESS-CA7 C ABI item.
       01 CMP-MODALITY-MULTIPROCESS-CA7 CONSTANT AS 5.
      *> @record CMP-MODALITY-ITEM C ABI item.
       01 CMP-MODALITY-ITEM USAGE BINARY-LONG SIGNED.
      *> @field IS-CMP-MODALITY-SYNC-SINGLE C ABI item.
          88 IS-CMP-MODALITY-SYNC-SINGLE VALUE 0.
      *> @field IS-CMP-MODALITY-SYNC-MULTI C ABI item.
          88 IS-CMP-MODALITY-SYNC-MULTI VALUE 1.
      *> @field IS-CMP-MODALITY-ASYNC-SINGLE C ABI item.
          88 IS-CMP-MODALITY-ASYNC-SINGLE VALUE 2.
      *> @field IS-CMP-MODALITY-ASYNC-MULTI C ABI item.
          88 IS-CMP-MODALITY-ASYNC-MULTI VALUE 3.
      *> @field IS-CMP-MODALITY-GREENTHREADS C ABI item.
          88 IS-CMP-MODALITY-GREENTHREADS VALUE 4.
      *> @field IS-CMP-MODALITY-MULTIPROCE-CA7 C ABI item.
          88 IS-CMP-MODALITY-MULTIPROCE-CA7 VALUE 5.

      *> @record CMP-APP-CONFIG C ABI struct.
       01 CMP-APP-CONFIG.
      *> @field MODALITY C ABI item.
          05 MODALITY USAGE BINARY-LONG SIGNED.
      *> | < cast from cmp_modality_t
      *> @field FILLER Explicit C ABI alignment padding.
          05 FILLER PIC X(4).
      *> @field MIN-THREADS C ABI item.
          05 MIN-THREADS USAGE BINARY-DOUBLE UNSIGNED.
      *> | < minimum threads for pools
      *> @field MAX-THREADS C ABI item.
          05 MAX-THREADS USAGE BINARY-DOUBLE UNSIGNED.

      *> @record CMP-PROGRESS-BINDING C ABI struct.
       01 CMP-PROGRESS-BINDING.
      *> @field UI-COMPONENT C ABI item.
          05 UI-COMPONENT USAGE POINTER.
      *> | < Pointer to UI component state
      *> @field UPDATE-PROGRESS C ABI item.
          05 UPDATE-PROGRESS USAGE PROGRAM-POINTER.
      *> | < Callback for updating progress
      *> @field CANCEL-REQUESTED C ABI item.
          05 CANCEL-REQUESTED USAGE BINARY-LONG SIGNED.
      *> | < 1 if the user closed the UI view and wants to abort
      *> |
      *> @field FILLER Explicit C ABI alignment padding.
          05 FILLER PIC X(4).
      *> @field FRAMEWORK-CB C ABI item.
          05 FRAMEWORK-CB USAGE POINTER.
      *> | < Generic pointer referencing framework hook
      *> @field CONTEXT C ABI item.
          05 CONTEXT USAGE POINTER.

      *> @record CMP-FRAMEWORK-UI-HOOK-FN C ABI item.
       01 CMP-FRAMEWORK-UI-HOOK-FN USAGE PROGRAM-POINTER.

      *> @record HTTP-LOOP-READ C ABI item.
       01 HTTP-LOOP-READ CONSTANT AS 1.
      *> @record HTTP-LOOP-WRITE C ABI item.
       01 HTTP-LOOP-WRITE CONSTANT AS 2.
      *> @record HTTP-LOOP-ERROR C ABI item.
       01 HTTP-LOOP-ERROR CONSTANT AS 4.
      *> @record HTTP-LOOP-EVENT-ITEM C ABI item.
       01 HTTP-LOOP-EVENT-ITEM USAGE BINARY-LONG SIGNED.
      *> @field IS-HTTP-LOOP-READ C ABI item.
          88 IS-HTTP-LOOP-READ VALUE 1.
      *> @field IS-HTTP-LOOP-WRITE C ABI item.
          88 IS-HTTP-LOOP-WRITE VALUE 2.
      *> @field IS-HTTP-LOOP-ERROR C ABI item.
          88 IS-HTTP-LOOP-ERROR VALUE 4.

      *> @record HTTP-LOOP-BACKEND-AUTO C ABI item.
       01 HTTP-LOOP-BACKEND-AUTO CONSTANT AS 0.
      *> @record HTTP-LOOP-BACKEND-SELECT C ABI item.
       01 HTTP-LOOP-BACKEND-SELECT CONSTANT AS 1.
      *> @record HTTP-LOOP-BACKEND-EPOLL C ABI item.
       01 HTTP-LOOP-BACKEND-EPOLL CONSTANT AS 2.
      *> @record HTTP-LOOP-BACKEND-KQUEUE C ABI item.
       01 HTTP-LOOP-BACKEND-KQUEUE CONSTANT AS 3.
      *> @record HTTP-LOOP-BACKEND-IOCP C ABI item.
       01 HTTP-LOOP-BACKEND-IOCP CONSTANT AS 4.
      *> @record HTTP-LOOP-BACKEND-ITEM C ABI item.
       01 HTTP-LOOP-BACKEND-ITEM USAGE BINARY-LONG SIGNED.
      *> @field IS-HTTP-LOOP-BACKEND-AUTO C ABI item.
          88 IS-HTTP-LOOP-BACKEND-AUTO VALUE 0.
      *> @field IS-HTTP-LOOP-BACKEND-SELECT C ABI item.
          88 IS-HTTP-LOOP-BACKEND-SELECT VALUE 1.
      *> @field IS-HTTP-LOOP-BACKEND-EPOLL C ABI item.
          88 IS-HTTP-LOOP-BACKEND-EPOLL VALUE 2.
      *> @field IS-HTTP-LOOP-BACKEND-KQUEUE C ABI item.
          88 IS-HTTP-LOOP-BACKEND-KQUEUE VALUE 3.
      *> @field IS-HTTP-LOOP-BACKEND-IOCP C ABI item.
          88 IS-HTTP-LOOP-BACKEND-IOCP VALUE 4.

      *> @record HTTP-LOOP-CB C ABI item.
       01 HTTP-LOOP-CB USAGE PROGRAM-POINTER.

      *> @record HTTP-TIMER-CB C ABI item.
       01 HTTP-TIMER-CB USAGE PROGRAM-POINTER.

      *> @record HTTP-LOOP-HOOKS C ABI struct.
       01 HTTP-LOOP-HOOKS.
      *> @field EXTERNAL-CONTEXT C ABI item.
          05 EXTERNAL-CONTEXT USAGE POINTER.
      *> | Polling Hooks
      *> @field ADD-FD C ABI item.
          05 ADD-FD USAGE PROGRAM-POINTER.
      *> | < Register file descriptor
      *> @field MOD-FD C ABI item.
          05 MOD-FD USAGE PROGRAM-POINTER.
      *> | < Modify file descriptor events
      *> @field REMOVE-FD C ABI item.
          05 REMOVE-FD USAGE PROGRAM-POINTER.
      *> | Timer Hooks
      *> @field ADD-TIMER C ABI item.
          05 ADD-TIMER USAGE PROGRAM-POINTER.
      *> | < Register a timer
      *> @field CANCEL-TIMER C ABI item.
          05 CANCEL-TIMER USAGE PROGRAM-POINTER.
      *> | Wakeup Hook
      *> @field WAKEUP C ABI item.
          05 WAKEUP USAGE PROGRAM-POINTER.

      *> @record ABSTRACT-HTTP-THREAD-TASK-CB C ABI item.
       01 ABSTRACT-HTTP-THREAD-TASK-CB USAGE PROGRAM-POINTER.

      *> @record ABSTRACT-HTTP-THREAD-POOL-645 C ABI struct.
       01 ABSTRACT-HTTP-THREAD-POOL-645.
      *> @field EXTERNAL-CONTEXT C ABI item.
          05 EXTERNAL-CONTEXT USAGE POINTER.
      *> | < Context passed to hooks
      *> @field PUSH C ABI item.
          05 PUSH USAGE PROGRAM-POINTER.

      *> | @brief Opaque mutex type.
      *> |
      *> @record ABSTRACT-HTTP-MUTEX-HANDLE C ABI item.
       01 ABSTRACT-HTTP-MUTEX-HANDLE USAGE POINTER.

      *> | @brief Opaque condition variable type.
      *> |
      *> @record ABSTRACT-HTTP-COND-HANDLE C ABI item.
       01 ABSTRACT-HTTP-COND-HANDLE USAGE POINTER.

      *> | @brief Opaque structure representing a Thread Local Storage
      *> | key.
      *> |
      *> @record ABSTRACT-HTTP-TLS-KEY-HANDLE C ABI item.
       01 ABSTRACT-HTTP-TLS-KEY-HANDLE USAGE POINTER.

      *> | @brief Opaque Coroutine state.
      *> |
      *> @record ABSTRACT-HTTP-COROUTINE-HANDLE C ABI item.
       01 ABSTRACT-HTTP-COROUTINE-HANDLE USAGE POINTER.

      *> @record ABSTRACT-HTTP-COROUTINE-CB C ABI item.
       01 ABSTRACT-HTTP-COROUTINE-CB USAGE PROGRAM-POINTER.

      *> @record ABSTRACT-HTTP-COROUTINE-HOOKS C ABI struct.
       01 ABSTRACT-HTTP-COROUTINE-HOOKS.
      *> @field INIT C ABI item.
          05 INIT USAGE PROGRAM-POINTER.
      *> | < Hook for coroutine initialization
      *> @field CDD-FREE C ABI item.
          05 CDD-FREE USAGE PROGRAM-POINTER.
      *> | < Hook for coroutine destruction
      *> @field CDD-RESUME C ABI item.
          05 CDD-RESUME USAGE PROGRAM-POINTER.
      *> | < Hook for resuming execution
      *> @field YIELD C ABI item.
          05 YIELD USAGE PROGRAM-POINTER.
      *> | < Hook for yielding execution
      *> @field IS-DONE C ABI item.
          05 IS-DONE USAGE PROGRAM-POINTER.

      *> @record ABSTRACT-HTTP-MSG-HTTP-SEND C ABI item.
       01 ABSTRACT-HTTP-MSG-HTTP-SEND CONSTANT AS 1.
      *> @record ABSTRACT-HTTP-MSG-HTTP-RES-1E0 C ABI item.
       01 ABSTRACT-HTTP-MSG-HTTP-RES-1E0 CONSTANT AS 2.
      *> @record ABSTRACT-HTTP-MSG-SHUTDOWN C ABI item.
       01 ABSTRACT-HTTP-MSG-SHUTDOWN CONSTANT AS 3.
      *> @record ABSTRACT-HTTP-MSG-CUSTOM C ABI item.
       01 ABSTRACT-HTTP-MSG-CUSTOM CONSTANT AS 1000.
      *> @record ABSTRACT-HTTP-MESSAGE-TYPE-897 C ABI item.
       01 ABSTRACT-HTTP-MESSAGE-TYPE-897 USAGE BINARY-LONG SIGNED.
      *> @field IS-ABSTRACT-HTTP-MSG-HTTP-SEND C ABI item.
          88 IS-ABSTRACT-HTTP-MSG-HTTP-SEND VALUE 1.
      *> @field IS-ABSTRACT-HTTP-MSG-HTTP-1E0 C ABI item.
          88 IS-ABSTRACT-HTTP-MSG-HTTP-1E0 VALUE 2.
      *> @field IS-ABSTRACT-HTTP-MSG-SHUTDOWN C ABI item.
          88 IS-ABSTRACT-HTTP-MSG-SHUTDOWN VALUE 3.
      *> @field IS-ABSTRACT-HTTP-MSG-CUSTOM C ABI item.
          88 IS-ABSTRACT-HTTP-MSG-CUSTOM VALUE 1000.

      *> | @brief Opaque Actor type.
      *> |
      *> @record ABSTRACT-HTTP-ACTOR-HANDLE C ABI item.
       01 ABSTRACT-HTTP-ACTOR-HANDLE USAGE POINTER.

      *> @record ABSTRACT-HTTP-MESSAGE C ABI struct.
       01 ABSTRACT-HTTP-MESSAGE.
      *> @field CDD-TYPE C ABI item.
          05 CDD-TYPE USAGE BINARY-LONG SIGNED.
      *> | < The message type from AbstractHttpMessageType or custom
      *> @field FILLER Explicit C ABI alignment padding.
          05 FILLER PIC X(4).
      *> @field PAYLOAD C ABI item.
          05 PAYLOAD USAGE POINTER.
      *> | < Owned by the sender until freed by the receiver
      *> @field SENDER C ABI item.
          05 SENDER USAGE POINTER.
      *> | < The actor that sent this message
      *> @field RECEIVER C ABI item.
          05 RECEIVER USAGE POINTER.

      *> @record ABSTRACT-HTTP-ACTOR-HANDLER-CB C ABI item.
       01 ABSTRACT-HTTP-ACTOR-HANDLER-CB USAGE PROGRAM-POINTER.

      *> @record ABSTRACT-HTTP-ACTOR-HOOKS C ABI struct.
       01 ABSTRACT-HTTP-ACTOR-HOOKS.
      *> @field BUS-INIT C ABI item.
          05 BUS-INIT USAGE PROGRAM-POINTER.
      *> | < Hook for bus initialization
      *> @field BUS-FREE C ABI item.
          05 BUS-FREE USAGE PROGRAM-POINTER.
      *> | < Hook for bus destruction
      *> @field BUS-PROCESS C ABI item.
          05 BUS-PROCESS USAGE PROGRAM-POINTER.
      *> | < Hook to process messages
      *> @field ACTOR-SPAWN C ABI item.
          05 ACTOR-SPAWN USAGE PROGRAM-POINTER.
      *> | < Hook for spawning actors
      *> @field ACTOR-SEND C ABI item.
          05 ACTOR-SEND USAGE PROGRAM-POINTER.
      *> | < Hook for sending messages
      *> @field ACTOR-GET-STATE C ABI item.
          05 ACTOR-GET-STATE USAGE PROGRAM-POINTER.
      *> | < Hook for retrieving state
      *> @field ACTOR-GET-NAME C ABI item.
          05 ACTOR-GET-NAME USAGE PROGRAM-POINTER.

      *> @record ABSTRACT-HTTP-IPC-PIPE C ABI struct.
       01 ABSTRACT-HTTP-IPC-PIPE.
      *> @field READ-HANDLE C ABI item.
          05 READ-HANDLE USAGE POINTER.
      *> | < Platform-specific read handle (e.g. fd or HANDLE)
      *> @field WRITE-HANDLE C ABI item.
          05 WRITE-HANDLE USAGE POINTER.

      *> | @brief Opaque process handle.
      *> |
      *> @record ABSTRACT-HTTP-PROCESS-HANDLE C ABI item.
       01 ABSTRACT-HTTP-PROCESS-HANDLE USAGE POINTER.

      *> @record ABSTRACT-HTTP-PROCESS-HOOKS C ABI struct.
       01 ABSTRACT-HTTP-PROCESS-HOOKS.
      *> | @brief Hook for spawning a process
      *> @field SPAWN C ABI item.
          05 SPAWN USAGE PROGRAM-POINTER.
      *> | @brief Hook for waiting and freeing a process
      *> @field WAIT-AND-FREE C ABI item.
          05 WAIT-AND-FREE USAGE PROGRAM-POINTER.
      *> | @brief Hook for IPC write
      *> @field IPC-WRITE C ABI item.
          05 IPC-WRITE USAGE PROGRAM-POINTER.
      *> | @brief Hook for IPC read
      *> @field IPC-READ C ABI item.
          05 IPC-READ USAGE PROGRAM-POINTER.

      *> @record HTTP-RAW-TLS-HOOKS C ABI struct.
       01 HTTP-RAW-TLS-HOOKS.
      *> | @brief Opaque provider context passed to `open`
      *> @field PROVIDER-DATA C ABI item.
          05 PROVIDER-DATA USAGE POINTER.
      *> | @brief Allocate and attach a TLS session to connected
      *> | `sock_fd`
      *> @field CDD-OPEN C ABI item.
          05 CDD-OPEN USAGE PROGRAM-POINTER.
      *> | @brief Drive TLS client handshake (`*out_want`: 0=done,
      *> | 1=read, 2=write)
      *> |
      *> @field HANDSHAKE C ABI item.
          05 HANDSHAKE USAGE PROGRAM-POINTER.
      *> | @brief Read decrypted bytes (`*out_want`: 0=ok/eof, 1=read,
      *> | 2=write)
      *> @field CDD-READ C ABI item.
          05 CDD-READ USAGE PROGRAM-POINTER.
      *> | @brief Write plaintext bytes (`*out_want`: 0=ok, 1=read,
      *> | 2=write)
      *> @field CDD-WRITE C ABI item.
          05 CDD-WRITE USAGE PROGRAM-POINTER.
      *> | @brief Shut down and free a TLS session
      *> @field CDD-CLOSE C ABI item.
          05 CDD-CLOSE USAGE PROGRAM-POINTER.

      *> @record C-ABSTRACT-HTTP-WS-OPCODE-275 C ABI item.
       01 C-ABSTRACT-HTTP-WS-OPCODE-275 CONSTANT AS 0.
      *> @record C-ABSTRACT-HTTP-WS-OPCODE-TEXT C ABI item.
       01 C-ABSTRACT-HTTP-WS-OPCODE-TEXT CONSTANT AS 1.
      *> @record C-ABSTRACT-HTTP-WS-OPCODE-B87 C ABI item.
       01 C-ABSTRACT-HTTP-WS-OPCODE-B87 CONSTANT AS 2.
      *> @record C-ABSTRACT-HTTP-WS-OPCODE-B5F C ABI item.
       01 C-ABSTRACT-HTTP-WS-OPCODE-B5F CONSTANT AS 8.
      *> @record C-ABSTRACT-HTTP-WS-OPCODE-PING C ABI item.
       01 C-ABSTRACT-HTTP-WS-OPCODE-PING CONSTANT AS 9.
      *> @record C-ABSTRACT-HTTP-WS-OPCODE-PONG C ABI item.
       01 C-ABSTRACT-HTTP-WS-OPCODE-PONG CONSTANT AS 10.
      *> @record C-ABSTRACT-HTTP-WS-OPCODE-ITEM C ABI item.
       01 C-ABSTRACT-HTTP-WS-OPCODE-ITEM USAGE BINARY-LONG SIGNED.
      *> @field IS-C-ABSTRACT-HTTP-WS-OPCO-275 C ABI item.
          88 IS-C-ABSTRACT-HTTP-WS-OPCO-275 VALUE 0.
      *> @field IS-C-ABSTRACT-HTTP-WS-OPCO-D4B C ABI item.
          88 IS-C-ABSTRACT-HTTP-WS-OPCO-D4B VALUE 1.
      *> @field IS-C-ABSTRACT-HTTP-WS-OPCO-B87 C ABI item.
          88 IS-C-ABSTRACT-HTTP-WS-OPCO-B87 VALUE 2.
      *> @field IS-C-ABSTRACT-HTTP-WS-OPCO-B5F C ABI item.
          88 IS-C-ABSTRACT-HTTP-WS-OPCO-B5F VALUE 8.
      *> @field IS-C-ABSTRACT-HTTP-WS-OPCO-960 C ABI item.
          88 IS-C-ABSTRACT-HTTP-WS-OPCO-960 VALUE 9.
      *> @field IS-C-ABSTRACT-HTTP-WS-OPCO-E8F C ABI item.
          88 IS-C-ABSTRACT-HTTP-WS-OPCO-E8F VALUE 10.

      *> @record C-ABSTRACT-HTTP-WS-STATE-C-940 C ABI item.
       01 C-ABSTRACT-HTTP-WS-STATE-C-940 CONSTANT AS 0.
      *> @record C-ABSTRACT-HTTP-WS-STATE-OPEN C ABI item.
       01 C-ABSTRACT-HTTP-WS-STATE-OPEN CONSTANT AS 1.
      *> @record C-ABSTRACT-HTTP-WS-STATE-C-AB4 C ABI item.
       01 C-ABSTRACT-HTTP-WS-STATE-C-AB4 CONSTANT AS 2.
      *> @record C-ABSTRACT-HTTP-WS-STATE-C-E19 C ABI item.
       01 C-ABSTRACT-HTTP-WS-STATE-C-E19 CONSTANT AS 3.
      *> @record C-ABSTRACT-HTTP-WS-STATE-ITEM C ABI item.
       01 C-ABSTRACT-HTTP-WS-STATE-ITEM USAGE BINARY-LONG SIGNED.
      *> @field IS-C-ABSTRACT-HTTP-WS-STAT-940 C ABI item.
          88 IS-C-ABSTRACT-HTTP-WS-STAT-940 VALUE 0.
      *> @field IS-C-ABSTRACT-HTTP-WS-STAT-FBC C ABI item.
          88 IS-C-ABSTRACT-HTTP-WS-STAT-FBC VALUE 1.
      *> @field IS-C-ABSTRACT-HTTP-WS-STAT-AB4 C ABI item.
          88 IS-C-ABSTRACT-HTTP-WS-STAT-AB4 VALUE 2.
      *> @field IS-C-ABSTRACT-HTTP-WS-STAT-E19 C ABI item.
          88 IS-C-ABSTRACT-HTTP-WS-STAT-E19 VALUE 3.

      *> @record C-ABSTRACT-HTTP-WS-EVENT C ABI struct.
       01 C-ABSTRACT-HTTP-WS-EVENT.
      *> @field OPCODE C ABI item.
          05 OPCODE USAGE BINARY-LONG SIGNED.
      *> | < Frame opcode
      *> @field FILLER Explicit C ABI alignment padding.
          05 FILLER PIC X(4).
      *> @field PAYLOAD C ABI item.
          05 PAYLOAD USAGE POINTER.
      *> | < Pointer to payload data
      *> @field PAYLOAD-LEN C ABI item.
          05 PAYLOAD-LEN USAGE BINARY-DOUBLE UNSIGNED.
      *> | < Length of payload data
      *> @field IS-FIN C ABI item.
          05 IS-FIN USAGE BINARY-LONG SIGNED.
      *> @field FILLER Explicit C ABI trailing padding.
          05 FILLER PIC X(4).

      *> @record C-ABSTRACT-HTTP-WS-CONFIG C ABI struct.
       01 C-ABSTRACT-HTTP-WS-CONFIG.
      *> @field CUSTOM-HEADERS C ABI item.
          05 CUSTOM-HEADERS USAGE POINTER.
      *> | < Null-terminated array of custom headers
      *> @field SUBPROTOCOLS C ABI item.
          05 SUBPROTOCOLS USAGE POINTER.
      *> | < Comma-separated list of subprotocols
      *> @field MASKING-PREFERENCE C ABI item.
          05 MASKING-PREFERENCE USAGE BINARY-LONG SIGNED.
      *> @field FILLER Explicit C ABI trailing padding.
          05 FILLER PIC X(4).

      *> @record C-ABSTRACT-HTTP-WS-ON-MESSAGE C ABI item.
       01 C-ABSTRACT-HTTP-WS-ON-MESSAGE USAGE PROGRAM-POINTER.

      *> @record C-ABSTRACT-HTTP-WS-ON-ERROR C ABI item.
       01 C-ABSTRACT-HTTP-WS-ON-ERROR USAGE PROGRAM-POINTER.

      *> @record C-ABSTRACT-HTTP-WS-ON-CLOSE C ABI item.
       01 C-ABSTRACT-HTTP-WS-ON-CLOSE USAGE PROGRAM-POINTER.

      *> @record SNPRINTF C ABI item.
       01 SNPRINTF CONSTANT AS 0.

      *> @record SIZE-T-FMT C ABI item.
       01 SIZE-T-FMT CONSTANT AS "Iu".

      *> @record C-ABSTRACT-HTTP-SSE-STATE-4EB C ABI item.
       01 C-ABSTRACT-HTTP-SSE-STATE-4EB CONSTANT AS 0.
      *> @record C-ABSTRACT-HTTP-SSE-STATE-67D C ABI item.
       01 C-ABSTRACT-HTTP-SSE-STATE-67D CONSTANT AS 1.
      *> @record C-ABSTRACT-HTTP-SSE-STATE-6E7 C ABI item.
       01 C-ABSTRACT-HTTP-SSE-STATE-6E7 CONSTANT AS 2.
      *> @record C-ABSTRACT-HTTP-SSE-STATE-EC9 C ABI item.
       01 C-ABSTRACT-HTTP-SSE-STATE-EC9 CONSTANT AS 3.
      *> @record C-ABSTRACT-HTTP-SSE-STATE-ITEM C ABI item.
       01 C-ABSTRACT-HTTP-SSE-STATE-ITEM USAGE BINARY-LONG SIGNED.
      *> @field IS-C-ABSTRACT-HTTP-SSE-STA-4EB C ABI item.
          88 IS-C-ABSTRACT-HTTP-SSE-STA-4EB VALUE 0.
      *> @field IS-C-ABSTRACT-HTTP-SSE-STA-67D C ABI item.
          88 IS-C-ABSTRACT-HTTP-SSE-STA-67D VALUE 1.
      *> @field IS-C-ABSTRACT-HTTP-SSE-STA-6E7 C ABI item.
          88 IS-C-ABSTRACT-HTTP-SSE-STA-6E7 VALUE 2.
      *> @field IS-C-ABSTRACT-HTTP-SSE-STA-EC9 C ABI item.
          88 IS-C-ABSTRACT-HTTP-SSE-STA-EC9 VALUE 3.

      *> @record C-ABSTRACT-HTTP-SSE-EVENT C ABI struct.
       01 C-ABSTRACT-HTTP-SSE-EVENT.
      *> @field CDD-ID C ABI item.
          05 CDD-ID USAGE POINTER.
      *> | < Event ID, or NULL if none
      *> @field CDD-EVENT C ABI item.
          05 CDD-EVENT USAGE POINTER.
      *> | < Event type (e.g., "message")
      *> @field CDD-DATA C ABI item.
          05 CDD-DATA USAGE POINTER.
      *> | < Event data payload
      *> @field DATA-LEN C ABI item.
          05 DATA-LEN USAGE BINARY-DOUBLE UNSIGNED.

      *> @record C-ABSTRACT-HTTP-SSE-CONFIG C ABI struct.
       01 C-ABSTRACT-HTTP-SSE-CONFIG.
      *> @field LAST-EVENT-ID C ABI item.
          05 LAST-EVENT-ID USAGE POINTER.
      *> | < Optional Last-Event-ID for resuming streams
      *> @field RETRY-TIMEOUT-MS C ABI item.
          05 RETRY-TIMEOUT-MS USAGE BINARY-LONG SIGNED.
      *> @field FILLER Explicit C ABI trailing padding.
          05 FILLER PIC X(4).

      *> @record C-ABSTRACT-HTTP-SSE-ON-EVENT C ABI item.
       01 C-ABSTRACT-HTTP-SSE-ON-EVENT USAGE PROGRAM-POINTER.

      *> @record C-ABSTRACT-HTTP-SSE-ON-ERROR C ABI item.
       01 C-ABSTRACT-HTTP-SSE-ON-ERROR USAGE PROGRAM-POINTER.

      *> @record C-ABSTRACT-HTTP-SSE-ON-CLOSE C ABI item.
       01 C-ABSTRACT-HTTP-SSE-ON-CLOSE USAGE PROGRAM-POINTER.
