>>SOURCE FORMAT IS FREE
*> @file cobol_abstract_http_raw.cbl
*> @brief Auto-generated COBOL FFI wrapper subprograms.

*> | @brief Duplicate a NUL-terminated string onto the heap.
*> | @param[in] s Input NUL-terminated string.
*> | @param[out] out_s Output pointer receiving newly allocated string.
*> | @return C_ABSTRACT_HTTP_SUCCESS on success, error code on failure.
*> |
*> @module C-ABSTRACT-HTTP-STRDUP
*> @details Auto-generated COBOL FFI wrapper for C symbol c_abstract_http_strdup.
IDENTIFICATION DIVISION.
PROGRAM-ID. C-ABSTRACT-HTTP-STRDUP.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
*> @record WS-C-STR-0 Null-terminated C string buffer.
01 WS-C-STR-0 PIC X(257).
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 PIC X(256).
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram C-ABSTRACT-HTTP-STRDUP Invoke C symbol c_abstract_http_strdup.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    MOVE LOW-VALUES TO WS-C-STR-0
    STRING FUNCTION TRIM(LS-ARG-0 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-0
    END-STRING
    CALL "c_abstract_http_strdup"
        USING
            BY REFERENCE WS-C-STR-0
            BY REFERENCE LS-ARG-1
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM C-ABSTRACT-HTTP-STRDUP.

*> | @brief Send a single HTTP request through the unified client middleware
*> | pipeline.
*> |
*> | Resolves relative URLs against `client->base_url`, flattens multipart parts,
*> | injects matching cookies from `client->config.cookie_jar`, executes automatic
*> | retries according to `client->config.retry_count` and
*> | `client->config.retry_policy` (including `Retry-After` headers), and parses
*> | response `Set-Cookie` headers back into `client->config.cookie_jar`.
*> |
*> | @param[in] client The HTTP client instance.
*> | @param[in,out] req The HTTP request to execute.
*> | @param[out] res Pointer receiving the allocated response on success.
*> | @return C_ABSTRACT_HTTP_SUCCESS on success, or an error enum on failure.
*> |
*> @module HTTP-CLIENT-SEND
*> @details Auto-generated COBOL FFI wrapper for C symbol http_client_send.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-CLIENT-SEND.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 PIC X(272).
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 PIC X(160).
*> @record LS-ARG-2 FFI linkage parameter 2.
01 LS-ARG-2 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-CLIENT-SEND Invoke C symbol http_client_send.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-ARG-2 Linkage argument 2.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-ARG-2 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "http_client_send"
        USING
            BY REFERENCE LS-ARG-0
            BY REFERENCE LS-ARG-1
            BY REFERENCE LS-ARG-2
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-CLIENT-SEND.

*> | @brief Dispatch multiple requests concurrently based on the client's
*> | modality.
*> | @param[in] client The HTTP client.
*> | @param[in] requests The array of requests to execute.
*> | @param[in] num_requests Number of requests.
*> | @param[out] futures Array of futures (must be pre-allocated to size
*> | `num_requests`).
*> | @param[in] progress_cb Optional progress callback.
*> | @param[in] user_data User data for the progress callback.
*> | @param[in] fail_fast 1 to abort all remaining requests if one fails, 0 to
*> | continue.
*> | @return 0 on successful dispatch (futures may still report individual
*> | errors), error code otherwise.
*> |
*> @module HTTP-CLIENT-SEND-MULTI
*> @details Auto-generated COBOL FFI wrapper for C symbol http_client_send_multi.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-CLIENT-SEND-MULTI.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 PIC X(272).
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 USAGE POINTER.
*> @record LS-ARG-2 FFI linkage parameter 2.
01 LS-ARG-2 USAGE BINARY-DOUBLE UNSIGNED.
*> @record LS-ARG-3 FFI linkage parameter 3.
01 LS-ARG-3 USAGE POINTER.
*> @record LS-ARG-4 FFI linkage parameter 4.
01 LS-ARG-4 USAGE PROGRAM-POINTER.
*> @record LS-ARG-5 FFI linkage parameter 5.
01 LS-ARG-5 USAGE POINTER.
*> @record LS-ARG-6 FFI linkage parameter 6.
01 LS-ARG-6 USAGE BINARY-LONG SIGNED.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-CLIENT-SEND-MULTI Invoke C symbol http_client_send_multi.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-ARG-2 Linkage argument 2.
*> @param LS-ARG-3 Linkage argument 3.
*> @param LS-ARG-4 Linkage argument 4.
*> @param LS-ARG-5 Linkage argument 5.
*> @param LS-ARG-6 Linkage argument 6.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-ARG-2 LS-ARG-3 LS-ARG-4 LS-ARG-5 LS-ARG-6 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "http_client_send_multi"
        USING
            BY REFERENCE LS-ARG-0
            BY REFERENCE LS-ARG-1
            BY VALUE LS-ARG-2
            BY REFERENCE LS-ARG-3
            BY VALUE LS-ARG-4
            BY VALUE LS-ARG-5
            BY VALUE LS-ARG-6
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-CLIENT-SEND-MULTI.

*> | @brief Executes the http_headers_init operation.
*> | @param headers The headers parameter.
*> | @return 0 on success, or an error code.
*> |
*> @module HTTP-HEADERS-INIT
*> @details Auto-generated COBOL FFI wrapper for C symbol http_headers_init.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-HEADERS-INIT.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-HEADERS-INIT Invoke C symbol http_headers_init.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "http_headers_init"
        USING
            BY VALUE LS-ARG-0
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-HEADERS-INIT.

*> | @brief Executes the http_headers_free operation.
*> | @param headers The headers parameter.
*> | @return 0 on success, or an error code.
*> |
*> @module HTTP-HEADERS-FREE
*> @details Auto-generated COBOL FFI wrapper for C symbol http_headers_free.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-HEADERS-FREE.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-HEADERS-FREE Invoke C symbol http_headers_free.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "http_headers_free"
        USING
            BY VALUE LS-ARG-0
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-HEADERS-FREE.

*> | @brief Executes the http_headers_add operation.
*> | @param headers The headers parameter.
*> | @param key The key parameter.
*> | @param value The value parameter.
*> | @return 0 on success, or an error code.
*> |
*> @module HTTP-HEADERS-ADD
*> @details Auto-generated COBOL FFI wrapper for C symbol http_headers_add.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-HEADERS-ADD.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
*> @record WS-C-STR-1 Null-terminated C string buffer.
01 WS-C-STR-1 PIC X(257).
*> @record WS-C-STR-2 Null-terminated C string buffer.
01 WS-C-STR-2 PIC X(257).
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 PIC X(256).
*> @record LS-ARG-2 FFI linkage parameter 2.
01 LS-ARG-2 PIC X(256).
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-HEADERS-ADD Invoke C symbol http_headers_add.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-ARG-2 Linkage argument 2.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-ARG-2 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    MOVE LOW-VALUES TO WS-C-STR-1
    STRING FUNCTION TRIM(LS-ARG-1 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-1
    END-STRING
    MOVE LOW-VALUES TO WS-C-STR-2
    STRING FUNCTION TRIM(LS-ARG-2 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-2
    END-STRING
    CALL "http_headers_add"
        USING
            BY VALUE LS-ARG-0
            BY REFERENCE WS-C-STR-1
            BY REFERENCE WS-C-STR-2
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-HEADERS-ADD.

*> | @brief Retrieves the value for a specific header key.
*> | @param headers The headers container.
*> | @param key The header key to search for (case-insensitive).
*> | @param out Pointer to store the found header value.
*> | @return C_ABSTRACT_HTTP_SUCCESS on success, C_ABSTRACT_HTTP_ERR_INVAL if not
*> | found or on invalid input.
*> |
*> @module HTTP-HEADERS-GET
*> @details Auto-generated COBOL FFI wrapper for C symbol http_headers_get.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-HEADERS-GET.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
*> @record WS-C-STR-1 Null-terminated C string buffer.
01 WS-C-STR-1 PIC X(257).
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 PIC X(24).
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 PIC X(256).
*> @record LS-ARG-2 FFI linkage parameter 2.
01 LS-ARG-2 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-HEADERS-GET Invoke C symbol http_headers_get.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-ARG-2 Linkage argument 2.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-ARG-2 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    MOVE LOW-VALUES TO WS-C-STR-1
    STRING FUNCTION TRIM(LS-ARG-1 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-1
    END-STRING
    CALL "http_headers_get"
        USING
            BY REFERENCE LS-ARG-0
            BY REFERENCE WS-C-STR-1
            BY REFERENCE LS-ARG-2
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-HEADERS-GET.

*> | @brief Removes a header by key.
*> | @param headers The headers container.
*> | @param key The header key to remove (case-insensitive).
*> | @return C_ABSTRACT_HTTP_SUCCESS on success, C_ABSTRACT_HTTP_ERR_INVAL if not
*> | found or on invalid input.
*> |
*> @module HTTP-HEADERS-REMOVE
*> @details Auto-generated COBOL FFI wrapper for C symbol http_headers_remove.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-HEADERS-REMOVE.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
*> @record WS-C-STR-1 Null-terminated C string buffer.
01 WS-C-STR-1 PIC X(257).
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 PIC X(256).
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-HEADERS-REMOVE Invoke C symbol http_headers_remove.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    MOVE LOW-VALUES TO WS-C-STR-1
    STRING FUNCTION TRIM(LS-ARG-1 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-1
    END-STRING
    CALL "http_headers_remove"
        USING
            BY VALUE LS-ARG-0
            BY REFERENCE WS-C-STR-1
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-HEADERS-REMOVE.

*> | @brief Initialize a cookie jar.
*> | @param jar The cookie jar to initialize.
*> | @return 0 on success, EINVAL if jar is NULL.
*> |
*> @module HTTP-COOKIE-JAR-INIT
*> @details Auto-generated COBOL FFI wrapper for C symbol http_cookie_jar_init.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-COOKIE-JAR-INIT.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-COOKIE-JAR-INIT Invoke C symbol http_cookie_jar_init.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "http_cookie_jar_init"
        USING
            BY VALUE LS-ARG-0
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-COOKIE-JAR-INIT.

*> | @brief Free resources held by a cookie jar.
*> | @param jar The cookie jar to free.
*> | @return 0 on success, or an error code.
*> |
*> @module HTTP-COOKIE-JAR-FREE
*> @details Auto-generated COBOL FFI wrapper for C symbol http_cookie_jar_free.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-COOKIE-JAR-FREE.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-COOKIE-JAR-FREE Invoke C symbol http_cookie_jar_free.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "http_cookie_jar_free"
        USING
            BY VALUE LS-ARG-0
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-COOKIE-JAR-FREE.

*> | @brief Add or update a cookie in the jar.
*> | @param jar The cookie jar.
*> | @param name Cookie name.
*> | @param value Cookie value.
*> | @return 0 on success, ENOMEM on failure.
*> |
*> @module HTTP-COOKIE-JAR-SET
*> @details Auto-generated COBOL FFI wrapper for C symbol http_cookie_jar_set.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-COOKIE-JAR-SET.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
*> @record WS-C-STR-1 Null-terminated C string buffer.
01 WS-C-STR-1 PIC X(257).
*> @record WS-C-STR-2 Null-terminated C string buffer.
01 WS-C-STR-2 PIC X(257).
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 PIC X(256).
*> @record LS-ARG-2 FFI linkage parameter 2.
01 LS-ARG-2 PIC X(256).
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-COOKIE-JAR-SET Invoke C symbol http_cookie_jar_set.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-ARG-2 Linkage argument 2.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-ARG-2 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    MOVE LOW-VALUES TO WS-C-STR-1
    STRING FUNCTION TRIM(LS-ARG-1 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-1
    END-STRING
    MOVE LOW-VALUES TO WS-C-STR-2
    STRING FUNCTION TRIM(LS-ARG-2 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-2
    END-STRING
    CALL "http_cookie_jar_set"
        USING
            BY VALUE LS-ARG-0
            BY REFERENCE WS-C-STR-1
            BY REFERENCE WS-C-STR-2
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-COOKIE-JAR-SET.

*> | @brief Get a cookie value from the jar.
*> | @param jar The cookie jar.
*> | @param name Cookie name.
*> | @param out Pointer to store the found cookie value string.
*> | @return C_ABSTRACT_HTTP_SUCCESS on success, C_ABSTRACT_HTTP_ERR_INVAL if not
*> | found or on invalid input.
*> |
*> @module HTTP-COOKIE-JAR-GET
*> @details Auto-generated COBOL FFI wrapper for C symbol http_cookie_jar_get.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-COOKIE-JAR-GET.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
*> @record WS-C-STR-1 Null-terminated C string buffer.
01 WS-C-STR-1 PIC X(257).
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 PIC X(24).
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 PIC X(256).
*> @record LS-ARG-2 FFI linkage parameter 2.
01 LS-ARG-2 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-COOKIE-JAR-GET Invoke C symbol http_cookie_jar_get.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-ARG-2 Linkage argument 2.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-ARG-2 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    MOVE LOW-VALUES TO WS-C-STR-1
    STRING FUNCTION TRIM(LS-ARG-1 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-1
    END-STRING
    CALL "http_cookie_jar_get"
        USING
            BY REFERENCE LS-ARG-0
            BY REFERENCE WS-C-STR-1
            BY REFERENCE LS-ARG-2
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-COOKIE-JAR-GET.

*> | @brief Parse an RFC 6265 Set-Cookie header string into the cookie jar.
*> |
*> | Extracts cookie name, value, Domain, Path, Expires, Max-Age, Secure,
*> | HttpOnly, and SameSite attributes and inserts or updates the matching entry.
*> |
*> | @param[in,out] jar Target cookie jar.
*> | @param[in] set_cookie_header Raw Set-Cookie header value.
*> | @return C_ABSTRACT_HTTP_SUCCESS on success, or an error enum on failure.
*> |
*> @module HTTP-COOKIE-JAR-PARSE-SET-095
*> @details Auto-generated COBOL FFI wrapper for C symbol http_cookie_jar_parse_set_cookie.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-COOKIE-JAR-PARSE-SET-095.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
*> @record WS-C-STR-1 Null-terminated C string buffer.
01 WS-C-STR-1 PIC X(257).
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 PIC X(24).
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 PIC X(256).
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-COOKIE-JAR-PARSE-SET-095 Invoke C symbol http_cookie_jar_parse_set_cookie.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    MOVE LOW-VALUES TO WS-C-STR-1
    STRING FUNCTION TRIM(LS-ARG-1 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-1
    END-STRING
    CALL "http_cookie_jar_parse_set_cookie"
        USING
            BY REFERENCE LS-ARG-0
            BY REFERENCE WS-C-STR-1
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-COOKIE-JAR-PARSE-SET-095.

*> | @brief Build an outgoing RFC 6265 Cookie header value for a request URL.
*> |
*> | Filters stored cookies by Domain, Path, Secure scheme, and expiration time.
*> | Sets `*out_cookie_header` to NULL with C_ABSTRACT_HTTP_SUCCESS when no
*> | cookies match.
*> |
*> | @param[in] jar Source cookie jar.
*> | @param[in] request_url Target request URL (optional).
*> | @param[out] out_cookie_header Output pointer receiving allocated header
*> | string or NULL.
*> | @return C_ABSTRACT_HTTP_SUCCESS on success, or an error enum on failure.
*> |
*> @module HTTP-COOKIE-JAR-BUILD-HEADER
*> @details Auto-generated COBOL FFI wrapper for C symbol http_cookie_jar_build_header.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-COOKIE-JAR-BUILD-HEADER.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
*> @record WS-C-STR-1 Null-terminated C string buffer.
01 WS-C-STR-1 PIC X(257).
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 PIC X(24).
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 PIC X(256).
*> @record LS-ARG-2 FFI linkage parameter 2.
01 LS-ARG-2 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-COOKIE-JAR-BUILD-HEADER Invoke C symbol http_cookie_jar_build_header.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-ARG-2 Linkage argument 2.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-ARG-2 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    MOVE LOW-VALUES TO WS-C-STR-1
    STRING FUNCTION TRIM(LS-ARG-1 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-1
    END-STRING
    CALL "http_cookie_jar_build_header"
        USING
            BY REFERENCE LS-ARG-0
            BY REFERENCE WS-C-STR-1
            BY REFERENCE LS-ARG-2
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-COOKIE-JAR-BUILD-HEADER.

*> | @brief Executes the http_config_init operation.
*> | @param config The config parameter.
*> | @return 0 on success, or an error code.
*> |
*> @module HTTP-CONFIG-INIT
*> @details Auto-generated COBOL FFI wrapper for C symbol http_config_init.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-CONFIG-INIT.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-CONFIG-INIT Invoke C symbol http_config_init.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "http_config_init"
        USING
            BY VALUE LS-ARG-0
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-CONFIG-INIT.

*> | @brief Executes the http_config_free operation.
*> | @param config The config parameter.
*> | @return 0 on success, or an error code.
*> |
*> @module HTTP-CONFIG-FREE
*> @details Auto-generated COBOL FFI wrapper for C symbol http_config_free.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-CONFIG-FREE.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-CONFIG-FREE Invoke C symbol http_config_free.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "http_config_free"
        USING
            BY VALUE LS-ARG-0
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-CONFIG-FREE.

*> | @brief Executes the http_client_init operation.
*> | @param client The client parameter.
*> | @return 0 on success, or an error code.
*> |
*> @module HTTP-CLIENT-INIT
*> @details Auto-generated COBOL FFI wrapper for C symbol http_client_init.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-CLIENT-INIT.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-CLIENT-INIT Invoke C symbol http_client_init.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "http_client_init"
        USING
            BY VALUE LS-ARG-0
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-CLIENT-INIT.

*> | @brief Executes the http_client_free operation.
*> | @param client The client parameter.
*> | @return 0 on success, or an error code.
*> |
*> @module HTTP-CLIENT-FREE
*> @details Auto-generated COBOL FFI wrapper for C symbol http_client_free.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-CLIENT-FREE.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-CLIENT-FREE Invoke C symbol http_client_free.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "http_client_free"
        USING
            BY VALUE LS-ARG-0
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-CLIENT-FREE.

*> | @brief Executes the http_request_init operation.
*> | @param req The req parameter.
*> | @return 0 on success, or an error code.
*> |
*> @module HTTP-REQUEST-INIT
*> @details Auto-generated COBOL FFI wrapper for C symbol http_request_init.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-REQUEST-INIT.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-REQUEST-INIT Invoke C symbol http_request_init.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "http_request_init"
        USING
            BY VALUE LS-ARG-0
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-REQUEST-INIT.

*> | @brief Executes the http_request_free operation.
*> | @param req The req parameter.
*> | @return 0 on success, or an error code.
*> |
*> @module HTTP-REQUEST-FREE
*> @details Auto-generated COBOL FFI wrapper for C symbol http_request_free.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-REQUEST-FREE.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-REQUEST-FREE Invoke C symbol http_request_free.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "http_request_free"
        USING
            BY VALUE LS-ARG-0
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-REQUEST-FREE.

*> | @brief Initialize a ModalityContext.
*> | @param ctx Context to initialize.
*> | @return 0 on success.
*> |
*> @module HTTP-MODALITY-CONTEXT-INIT
*> @details Auto-generated COBOL FFI wrapper for C symbol http_modality_context_init.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-MODALITY-CONTEXT-INIT.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-MODALITY-CONTEXT-INIT Invoke C symbol http_modality_context_init.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "http_modality_context_init"
        USING
            BY VALUE LS-ARG-0
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-MODALITY-CONTEXT-INIT.

*> | @brief Free a ModalityContext.
*> | @param ctx Context to free.
*> | @return 0 on success, or an error code.
*> |
*> @module HTTP-MODALITY-CONTEXT-FREE
*> @details Auto-generated COBOL FFI wrapper for C symbol http_modality_context_free.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-MODALITY-CONTEXT-FREE.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-MODALITY-CONTEXT-FREE Invoke C symbol http_modality_context_free.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "http_modality_context_free"
        USING
            BY VALUE LS-ARG-0
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-MODALITY-CONTEXT-FREE.

*> | @brief Initialize a HttpFuture.
*> | @param future Future to initialize.
*> | @return 0 on success.
*> |
*> @module HTTP-FUTURE-INIT
*> @details Auto-generated COBOL FFI wrapper for C symbol http_future_init.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-FUTURE-INIT.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-FUTURE-INIT Invoke C symbol http_future_init.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "http_future_init"
        USING
            BY VALUE LS-ARG-0
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-FUTURE-INIT.

*> | @brief Free a HttpFuture.
*> | @param future Future to free.
*> | @return 0 on success, or an error code.
*> |
*> @module HTTP-FUTURE-FREE
*> @details Auto-generated COBOL FFI wrapper for C symbol http_future_free.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-FUTURE-FREE.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-FUTURE-FREE Invoke C symbol http_future_free.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "http_future_free"
        USING
            BY VALUE LS-ARG-0
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-FUTURE-FREE.

*> | @brief Wait for a deferred HttpFuture to complete and return its status enum.
*> | @param[in,out] future Target future handle.
*> | @return Resulting error enum from the completed future, or
*> | C_ABSTRACT_HTTP_ERR_INVAL if unscheduled and unready.
*> |
*> @module HTTP-FUTURE-AWAIT
*> @details Auto-generated COBOL FFI wrapper for C symbol http_future_await.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-FUTURE-AWAIT.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 PIC X(24).
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-FUTURE-AWAIT Invoke C symbol http_future_await.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "http_future_await"
        USING
            BY REFERENCE LS-ARG-0
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-FUTURE-AWAIT.

*> | @brief Mark an HttpFuture as cancelled and notify any waiting callers.
*> | @param[in,out] future Target future handle to cancel.
*> | @return C_ABSTRACT_HTTP_SUCCESS on success, or an error enum on failure.
*> |
*> @module HTTP-FUTURE-CANCEL
*> @details Auto-generated COBOL FFI wrapper for C symbol http_future_cancel.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-FUTURE-CANCEL.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 PIC X(24).
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-FUTURE-CANCEL Invoke C symbol http_future_cancel.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "http_future_cancel"
        USING
            BY REFERENCE LS-ARG-0
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-FUTURE-CANCEL.

*> | @brief Initialize an HttpMultiRequest.
*> | @param multi Multi-request to initialize.
*> | @return 0 on success.
*> |
*> @module HTTP-MULTI-REQUEST-INIT
*> @details Auto-generated COBOL FFI wrapper for C symbol http_multi_request_init.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-MULTI-REQUEST-INIT.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-MULTI-REQUEST-INIT Invoke C symbol http_multi_request_init.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "http_multi_request_init"
        USING
            BY VALUE LS-ARG-0
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-MULTI-REQUEST-INIT.

*> | @brief Free an HttpMultiRequest.
*> | @param multi Multi-request to free.
*> | @return 0 on success, or an error code.
*> |
*> @module HTTP-MULTI-REQUEST-FREE
*> @details Auto-generated COBOL FFI wrapper for C symbol http_multi_request_free.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-MULTI-REQUEST-FREE.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-MULTI-REQUEST-FREE Invoke C symbol http_multi_request_free.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "http_multi_request_free"
        USING
            BY VALUE LS-ARG-0
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-MULTI-REQUEST-FREE.

*> | @brief Add a request to a multi-request struct.
*> | @param multi Multi-request struct.
*> | @param req Request to add.
*> | @return 0 on success, ENOMEM on allocation failure.
*> |
*> @module HTTP-MULTI-REQUEST-ADD
*> @details Auto-generated COBOL FFI wrapper for C symbol http_multi_request_add.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-MULTI-REQUEST-ADD.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-MULTI-REQUEST-ADD Invoke C symbol http_multi_request_add.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "http_multi_request_add"
        USING
            BY VALUE LS-ARG-0
            BY VALUE LS-ARG-1
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-MULTI-REQUEST-ADD.

*> | @brief Executes the http_request_set_auth_bearer operation.
*> | @param req The req parameter.
*> | @param token The token parameter.
*> | @return 0 on success, or an error code.
*> |
*> @module HTTP-REQUEST-SET-AUTH-BEARER
*> @details Auto-generated COBOL FFI wrapper for C symbol http_request_set_auth_bearer.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-REQUEST-SET-AUTH-BEARER.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
*> @record WS-C-STR-1 Null-terminated C string buffer.
01 WS-C-STR-1 PIC X(257).
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 PIC X(256).
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-REQUEST-SET-AUTH-BEARER Invoke C symbol http_request_set_auth_bearer.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    MOVE LOW-VALUES TO WS-C-STR-1
    STRING FUNCTION TRIM(LS-ARG-1 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-1
    END-STRING
    CALL "http_request_set_auth_bearer"
        USING
            BY VALUE LS-ARG-0
            BY REFERENCE WS-C-STR-1
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-REQUEST-SET-AUTH-BEARER.

*> | @brief Set HTTP Basic Authorization header with a pre-encoded token.
*> |
*> | The token must be the base64-encoded "username:password" string.
*> |
*> | @param[in,out] req The request to modify.
*> | @param[in] token Base64-encoded "username:password".
*> | @return 0 on success, error code otherwise.
*> |
*> @module HTTP-REQUEST-SET-AUTH-BASIC
*> @details Auto-generated COBOL FFI wrapper for C symbol http_request_set_auth_basic.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-REQUEST-SET-AUTH-BASIC.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
*> @record WS-C-STR-1 Null-terminated C string buffer.
01 WS-C-STR-1 PIC X(257).
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 PIC X(160).
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 PIC X(256).
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-REQUEST-SET-AUTH-BASIC Invoke C symbol http_request_set_auth_basic.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    MOVE LOW-VALUES TO WS-C-STR-1
    STRING FUNCTION TRIM(LS-ARG-1 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-1
    END-STRING
    CALL "http_request_set_auth_basic"
        USING
            BY REFERENCE LS-ARG-0
            BY REFERENCE WS-C-STR-1
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-REQUEST-SET-AUTH-BASIC.

*> | @brief Set HTTP Basic Authorization header by encoding username and password.
*> |
*> | Base64 encodes the "username:password" and applies the Authorization header.
*> |
*> | @param[in,out] req The request to modify.
*> | @param[in] username The username.
*> | @param[in] password The password.
*> | @return 0 on success, error code otherwise.
*> |
*> @module HTTP-REQUEST-SET-AUTH-BASI-5B9
*> @details Auto-generated COBOL FFI wrapper for C symbol http_request_set_auth_basic_userpwd.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-REQUEST-SET-AUTH-BASI-5B9.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
*> @record WS-C-STR-1 Null-terminated C string buffer.
01 WS-C-STR-1 PIC X(257).
*> @record WS-C-STR-2 Null-terminated C string buffer.
01 WS-C-STR-2 PIC X(257).
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 PIC X(160).
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 PIC X(256).
*> @record LS-ARG-2 FFI linkage parameter 2.
01 LS-ARG-2 PIC X(256).
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-REQUEST-SET-AUTH-BASI-5B9 Invoke C symbol http_request_set_auth_basic_userpwd.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-ARG-2 Linkage argument 2.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-ARG-2 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    MOVE LOW-VALUES TO WS-C-STR-1
    STRING FUNCTION TRIM(LS-ARG-1 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-1
    END-STRING
    MOVE LOW-VALUES TO WS-C-STR-2
    STRING FUNCTION TRIM(LS-ARG-2 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-2
    END-STRING
    CALL "http_request_set_auth_basic_userpwd"
        USING
            BY REFERENCE LS-ARG-0
            BY REFERENCE WS-C-STR-1
            BY REFERENCE WS-C-STR-2
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-REQUEST-SET-AUTH-BASI-5B9.

*> | @brief Construct an OAuth 2.0 Password Grant Request.
*> |
*> | Configures the provided HttpRequest object for a POST to the specified token
*> | endpoint with application/x-www-form-urlencoded content.
*> |
*> | @param[in,out] req The request object to initialize/configure.
*> | @param[in] token_endpoint_url The URL of the OAuth 2.0 token endpoint.
*> | @param[in] username The resource owner username.
*> | @param[in] password The resource owner password.
*> | @param[in] client_id Optional Client ID.
*> | @param[in] client_secret Optional Client Secret.
*> | @param[in] scope Optional scope.
*> | @return 0 on success, or an error code.
*> |
*> @module HTTP-REQUEST-INIT-OAUTH2-P-684
*> @details Auto-generated COBOL FFI wrapper for C symbol http_request_init_oauth2_password_grant.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-REQUEST-INIT-OAUTH2-P-684.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
*> @record WS-C-STR-1 Null-terminated C string buffer.
01 WS-C-STR-1 PIC X(257).
*> @record WS-C-STR-2 Null-terminated C string buffer.
01 WS-C-STR-2 PIC X(257).
*> @record WS-C-STR-3 Null-terminated C string buffer.
01 WS-C-STR-3 PIC X(257).
*> @record WS-C-STR-4 Null-terminated C string buffer.
01 WS-C-STR-4 PIC X(257).
*> @record WS-C-STR-5 Null-terminated C string buffer.
01 WS-C-STR-5 PIC X(257).
*> @record WS-C-STR-6 Null-terminated C string buffer.
01 WS-C-STR-6 PIC X(257).
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 PIC X(160).
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 PIC X(256).
*> @record LS-ARG-2 FFI linkage parameter 2.
01 LS-ARG-2 PIC X(256).
*> @record LS-ARG-3 FFI linkage parameter 3.
01 LS-ARG-3 PIC X(256).
*> @record LS-ARG-4 FFI linkage parameter 4.
01 LS-ARG-4 PIC X(256).
*> @record LS-ARG-5 FFI linkage parameter 5.
01 LS-ARG-5 PIC X(256).
*> @record LS-ARG-6 FFI linkage parameter 6.
01 LS-ARG-6 PIC X(256).
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-REQUEST-INIT-OAUTH2-P-684 Invoke C symbol http_request_init_oauth2_password_grant.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-ARG-2 Linkage argument 2.
*> @param LS-ARG-3 Linkage argument 3.
*> @param LS-ARG-4 Linkage argument 4.
*> @param LS-ARG-5 Linkage argument 5.
*> @param LS-ARG-6 Linkage argument 6.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-ARG-2 LS-ARG-3 LS-ARG-4 LS-ARG-5 LS-ARG-6 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    MOVE LOW-VALUES TO WS-C-STR-1
    STRING FUNCTION TRIM(LS-ARG-1 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-1
    END-STRING
    MOVE LOW-VALUES TO WS-C-STR-2
    STRING FUNCTION TRIM(LS-ARG-2 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-2
    END-STRING
    MOVE LOW-VALUES TO WS-C-STR-3
    STRING FUNCTION TRIM(LS-ARG-3 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-3
    END-STRING
    MOVE LOW-VALUES TO WS-C-STR-4
    STRING FUNCTION TRIM(LS-ARG-4 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-4
    END-STRING
    MOVE LOW-VALUES TO WS-C-STR-5
    STRING FUNCTION TRIM(LS-ARG-5 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-5
    END-STRING
    MOVE LOW-VALUES TO WS-C-STR-6
    STRING FUNCTION TRIM(LS-ARG-6 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-6
    END-STRING
    CALL "http_request_init_oauth2_password_grant"
        USING
            BY REFERENCE LS-ARG-0
            BY REFERENCE WS-C-STR-1
            BY REFERENCE WS-C-STR-2
            BY REFERENCE WS-C-STR-3
            BY REFERENCE WS-C-STR-4
            BY REFERENCE WS-C-STR-5
            BY REFERENCE WS-C-STR-6
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-REQUEST-INIT-OAUTH2-P-684.

*> | @brief Construct an OAuth 2.0 Refresh Token Grant Request.
*> |
*> | Configures the provided HttpRequest object for a POST to the specified token
*> | endpoint with application/x-www-form-urlencoded content.
*> |
*> | @param[in,out] req The request object to initialize/configure.
*> | @param[in] token_endpoint_url The URL of the OAuth 2.0 token endpoint.
*> | @param[in] refresh_token The refresh token string.
*> | @param[in] client_id Optional Client ID.
*> | @param[in] client_secret Optional Client Secret.
*> | @param[in] scope Optional scope.
*> | @return 0 on success, or an error code.
*> |
*> @module HTTP-REQUEST-INIT-OAUTH2-R-BEE
*> @details Auto-generated COBOL FFI wrapper for C symbol http_request_init_oauth2_refresh_token_grant.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-REQUEST-INIT-OAUTH2-R-BEE.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
*> @record WS-C-STR-1 Null-terminated C string buffer.
01 WS-C-STR-1 PIC X(257).
*> @record WS-C-STR-2 Null-terminated C string buffer.
01 WS-C-STR-2 PIC X(257).
*> @record WS-C-STR-3 Null-terminated C string buffer.
01 WS-C-STR-3 PIC X(257).
*> @record WS-C-STR-4 Null-terminated C string buffer.
01 WS-C-STR-4 PIC X(257).
*> @record WS-C-STR-5 Null-terminated C string buffer.
01 WS-C-STR-5 PIC X(257).
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 PIC X(160).
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 PIC X(256).
*> @record LS-ARG-2 FFI linkage parameter 2.
01 LS-ARG-2 PIC X(256).
*> @record LS-ARG-3 FFI linkage parameter 3.
01 LS-ARG-3 PIC X(256).
*> @record LS-ARG-4 FFI linkage parameter 4.
01 LS-ARG-4 PIC X(256).
*> @record LS-ARG-5 FFI linkage parameter 5.
01 LS-ARG-5 PIC X(256).
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-REQUEST-INIT-OAUTH2-R-BEE Invoke C symbol http_request_init_oauth2_refresh_token_grant.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-ARG-2 Linkage argument 2.
*> @param LS-ARG-3 Linkage argument 3.
*> @param LS-ARG-4 Linkage argument 4.
*> @param LS-ARG-5 Linkage argument 5.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-ARG-2 LS-ARG-3 LS-ARG-4 LS-ARG-5 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    MOVE LOW-VALUES TO WS-C-STR-1
    STRING FUNCTION TRIM(LS-ARG-1 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-1
    END-STRING
    MOVE LOW-VALUES TO WS-C-STR-2
    STRING FUNCTION TRIM(LS-ARG-2 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-2
    END-STRING
    MOVE LOW-VALUES TO WS-C-STR-3
    STRING FUNCTION TRIM(LS-ARG-3 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-3
    END-STRING
    MOVE LOW-VALUES TO WS-C-STR-4
    STRING FUNCTION TRIM(LS-ARG-4 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-4
    END-STRING
    MOVE LOW-VALUES TO WS-C-STR-5
    STRING FUNCTION TRIM(LS-ARG-5 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-5
    END-STRING
    CALL "http_request_init_oauth2_refresh_token_grant"
        USING
            BY REFERENCE LS-ARG-0
            BY REFERENCE WS-C-STR-1
            BY REFERENCE WS-C-STR-2
            BY REFERENCE WS-C-STR-3
            BY REFERENCE WS-C-STR-4
            BY REFERENCE WS-C-STR-5
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-REQUEST-INIT-OAUTH2-R-BEE.

*> | @brief Construct an OAuth 2.0 Authorization Code Grant Request.
*> |
*> | Configures the provided HttpRequest object for a POST to the specified token
*> | endpoint with application/x-www-form-urlencoded content.
*> |
*> | @param[in,out] req The request object to initialize/configure.
*> | @param[in] token_endpoint_url The URL of the OAuth 2.0 token endpoint.
*> | @param[in] code The authorization code received from the authorization
*> | server.
*> | @param[in] redirect_uri Optional redirect URI used in the initial
*> | authorization request.
*> | @param[in] client_id Optional Client ID.
*> | @param[in] client_secret Optional Client Secret.
*> | @param[in] code_verifier Optional PKCE code verifier (RFC 7636).
*> | @return 0 on success, or an error code.
*> |
*> @module HTTP-REQUEST-INIT-OAUTH2-A-986
*> @details Auto-generated COBOL FFI wrapper for C symbol http_request_init_oauth2_authorization_code_grant.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-REQUEST-INIT-OAUTH2-A-986.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
*> @record WS-C-STR-1 Null-terminated C string buffer.
01 WS-C-STR-1 PIC X(257).
*> @record WS-C-STR-2 Null-terminated C string buffer.
01 WS-C-STR-2 PIC X(257).
*> @record WS-C-STR-3 Null-terminated C string buffer.
01 WS-C-STR-3 PIC X(257).
*> @record WS-C-STR-4 Null-terminated C string buffer.
01 WS-C-STR-4 PIC X(257).
*> @record WS-C-STR-5 Null-terminated C string buffer.
01 WS-C-STR-5 PIC X(257).
*> @record WS-C-STR-6 Null-terminated C string buffer.
01 WS-C-STR-6 PIC X(257).
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 PIC X(160).
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 PIC X(256).
*> @record LS-ARG-2 FFI linkage parameter 2.
01 LS-ARG-2 PIC X(256).
*> @record LS-ARG-3 FFI linkage parameter 3.
01 LS-ARG-3 PIC X(256).
*> @record LS-ARG-4 FFI linkage parameter 4.
01 LS-ARG-4 PIC X(256).
*> @record LS-ARG-5 FFI linkage parameter 5.
01 LS-ARG-5 PIC X(256).
*> @record LS-ARG-6 FFI linkage parameter 6.
01 LS-ARG-6 PIC X(256).
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-REQUEST-INIT-OAUTH2-A-986 Invoke C symbol http_request_init_oauth2_authorization_code_grant.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-ARG-2 Linkage argument 2.
*> @param LS-ARG-3 Linkage argument 3.
*> @param LS-ARG-4 Linkage argument 4.
*> @param LS-ARG-5 Linkage argument 5.
*> @param LS-ARG-6 Linkage argument 6.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-ARG-2 LS-ARG-3 LS-ARG-4 LS-ARG-5 LS-ARG-6 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    MOVE LOW-VALUES TO WS-C-STR-1
    STRING FUNCTION TRIM(LS-ARG-1 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-1
    END-STRING
    MOVE LOW-VALUES TO WS-C-STR-2
    STRING FUNCTION TRIM(LS-ARG-2 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-2
    END-STRING
    MOVE LOW-VALUES TO WS-C-STR-3
    STRING FUNCTION TRIM(LS-ARG-3 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-3
    END-STRING
    MOVE LOW-VALUES TO WS-C-STR-4
    STRING FUNCTION TRIM(LS-ARG-4 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-4
    END-STRING
    MOVE LOW-VALUES TO WS-C-STR-5
    STRING FUNCTION TRIM(LS-ARG-5 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-5
    END-STRING
    MOVE LOW-VALUES TO WS-C-STR-6
    STRING FUNCTION TRIM(LS-ARG-6 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-6
    END-STRING
    CALL "http_request_init_oauth2_authorization_code_grant"
        USING
            BY REFERENCE LS-ARG-0
            BY REFERENCE WS-C-STR-1
            BY REFERENCE WS-C-STR-2
            BY REFERENCE WS-C-STR-3
            BY REFERENCE WS-C-STR-4
            BY REFERENCE WS-C-STR-5
            BY REFERENCE WS-C-STR-6
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-REQUEST-INIT-OAUTH2-A-986.

*> | @brief Construct an OAuth 2.0 Client Credentials Grant Request.
*> |
*> | Configures the provided HttpRequest object for a POST to the specified token
*> | endpoint with application/x-www-form-urlencoded content.
*> |
*> | @param[in,out] req The request object to initialize/configure.
*> | @param[in] token_endpoint_url The URL of the OAuth 2.0 token endpoint.
*> | @param[in] client_id Optional Client ID.
*> | @param[in] client_secret Optional Client Secret.
*> | @param[in] scope Optional scope.
*> | @return 0 on success, or an error code.
*> |
*> @module HTTP-REQUEST-INIT-OAUTH2-C-79E
*> @details Auto-generated COBOL FFI wrapper for C symbol http_request_init_oauth2_client_credentials_grant.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-REQUEST-INIT-OAUTH2-C-79E.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
*> @record WS-C-STR-1 Null-terminated C string buffer.
01 WS-C-STR-1 PIC X(257).
*> @record WS-C-STR-2 Null-terminated C string buffer.
01 WS-C-STR-2 PIC X(257).
*> @record WS-C-STR-3 Null-terminated C string buffer.
01 WS-C-STR-3 PIC X(257).
*> @record WS-C-STR-4 Null-terminated C string buffer.
01 WS-C-STR-4 PIC X(257).
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 PIC X(160).
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 PIC X(256).
*> @record LS-ARG-2 FFI linkage parameter 2.
01 LS-ARG-2 PIC X(256).
*> @record LS-ARG-3 FFI linkage parameter 3.
01 LS-ARG-3 PIC X(256).
*> @record LS-ARG-4 FFI linkage parameter 4.
01 LS-ARG-4 PIC X(256).
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-REQUEST-INIT-OAUTH2-C-79E Invoke C symbol http_request_init_oauth2_client_credentials_grant.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-ARG-2 Linkage argument 2.
*> @param LS-ARG-3 Linkage argument 3.
*> @param LS-ARG-4 Linkage argument 4.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-ARG-2 LS-ARG-3 LS-ARG-4 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    MOVE LOW-VALUES TO WS-C-STR-1
    STRING FUNCTION TRIM(LS-ARG-1 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-1
    END-STRING
    MOVE LOW-VALUES TO WS-C-STR-2
    STRING FUNCTION TRIM(LS-ARG-2 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-2
    END-STRING
    MOVE LOW-VALUES TO WS-C-STR-3
    STRING FUNCTION TRIM(LS-ARG-3 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-3
    END-STRING
    MOVE LOW-VALUES TO WS-C-STR-4
    STRING FUNCTION TRIM(LS-ARG-4 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-4
    END-STRING
    CALL "http_request_init_oauth2_client_credentials_grant"
        USING
            BY REFERENCE LS-ARG-0
            BY REFERENCE WS-C-STR-1
            BY REFERENCE WS-C-STR-2
            BY REFERENCE WS-C-STR-3
            BY REFERENCE WS-C-STR-4
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-REQUEST-INIT-OAUTH2-C-79E.

*> | @brief Construct an OAuth 2.0 JWT Bearer Grant Request (RFC 7523).
*> |
*> | Configures the provided HttpRequest object for a POST to the specified token
*> | endpoint with application/x-www-form-urlencoded content.
*> |
*> | @param[in,out] req The request object to initialize/configure.
*> | @param[in] token_endpoint_url The URL of the OAuth 2.0 token endpoint.
*> | @param[in] assertion The JWT string.
*> | @param[in] scope Optional scope.
*> | @return 0 on success, or an error code.
*> |
*> @module HTTP-REQUEST-INIT-OAUTH2-J-448
*> @details Auto-generated COBOL FFI wrapper for C symbol http_request_init_oauth2_jwt_bearer_grant.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-REQUEST-INIT-OAUTH2-J-448.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
*> @record WS-C-STR-1 Null-terminated C string buffer.
01 WS-C-STR-1 PIC X(257).
*> @record WS-C-STR-2 Null-terminated C string buffer.
01 WS-C-STR-2 PIC X(257).
*> @record WS-C-STR-3 Null-terminated C string buffer.
01 WS-C-STR-3 PIC X(257).
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 PIC X(160).
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 PIC X(256).
*> @record LS-ARG-2 FFI linkage parameter 2.
01 LS-ARG-2 PIC X(256).
*> @record LS-ARG-3 FFI linkage parameter 3.
01 LS-ARG-3 PIC X(256).
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-REQUEST-INIT-OAUTH2-J-448 Invoke C symbol http_request_init_oauth2_jwt_bearer_grant.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-ARG-2 Linkage argument 2.
*> @param LS-ARG-3 Linkage argument 3.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-ARG-2 LS-ARG-3 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    MOVE LOW-VALUES TO WS-C-STR-1
    STRING FUNCTION TRIM(LS-ARG-1 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-1
    END-STRING
    MOVE LOW-VALUES TO WS-C-STR-2
    STRING FUNCTION TRIM(LS-ARG-2 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-2
    END-STRING
    MOVE LOW-VALUES TO WS-C-STR-3
    STRING FUNCTION TRIM(LS-ARG-3 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-3
    END-STRING
    CALL "http_request_init_oauth2_jwt_bearer_grant"
        USING
            BY REFERENCE LS-ARG-0
            BY REFERENCE WS-C-STR-1
            BY REFERENCE WS-C-STR-2
            BY REFERENCE WS-C-STR-3
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-REQUEST-INIT-OAUTH2-J-448.

*> | @brief Construct an OAuth 2.0 Device Authorization Request (RFC 8628).
*> |
*> | Configures the provided HttpRequest object for a POST to the specified device
*> | authorization endpoint.
*> |
*> | @param[in,out] req The request object to initialize/configure.
*> | @param[in] device_endpoint_url The URL of the device authorization endpoint.
*> | @param[in] client_id The Client ID.
*> | @param[in] scope Optional scope.
*> | @return 0 on success, or an error code.
*> |
*> @module HTTP-REQUEST-INIT-OAUTH2-D-FF0
*> @details Auto-generated COBOL FFI wrapper for C symbol http_request_init_oauth2_device_authorization_request.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-REQUEST-INIT-OAUTH2-D-FF0.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
*> @record WS-C-STR-1 Null-terminated C string buffer.
01 WS-C-STR-1 PIC X(257).
*> @record WS-C-STR-2 Null-terminated C string buffer.
01 WS-C-STR-2 PIC X(257).
*> @record WS-C-STR-3 Null-terminated C string buffer.
01 WS-C-STR-3 PIC X(257).
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 PIC X(160).
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 PIC X(256).
*> @record LS-ARG-2 FFI linkage parameter 2.
01 LS-ARG-2 PIC X(256).
*> @record LS-ARG-3 FFI linkage parameter 3.
01 LS-ARG-3 PIC X(256).
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-REQUEST-INIT-OAUTH2-D-FF0 Invoke C symbol http_request_init_oauth2_device_authorization_request.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-ARG-2 Linkage argument 2.
*> @param LS-ARG-3 Linkage argument 3.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-ARG-2 LS-ARG-3 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    MOVE LOW-VALUES TO WS-C-STR-1
    STRING FUNCTION TRIM(LS-ARG-1 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-1
    END-STRING
    MOVE LOW-VALUES TO WS-C-STR-2
    STRING FUNCTION TRIM(LS-ARG-2 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-2
    END-STRING
    MOVE LOW-VALUES TO WS-C-STR-3
    STRING FUNCTION TRIM(LS-ARG-3 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-3
    END-STRING
    CALL "http_request_init_oauth2_device_authorization_request"
        USING
            BY REFERENCE LS-ARG-0
            BY REFERENCE WS-C-STR-1
            BY REFERENCE WS-C-STR-2
            BY REFERENCE WS-C-STR-3
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-REQUEST-INIT-OAUTH2-D-FF0.

*> | @brief Construct an OAuth 2.0 Device Access Token Request (RFC 8628).
*> |
*> | Configures the provided HttpRequest object for a POST to the token endpoint
*> | to poll for a device code.
*> |
*> | @param[in,out] req The request object to initialize/configure.
*> | @param[in] token_endpoint_url The URL of the token endpoint.
*> | @param[in] client_id The Client ID.
*> | @param[in] device_code The device code from the authorization response.
*> | @return 0 on success, or an error code.
*> |
*> @module HTTP-REQUEST-INIT-OAUTH2-D-4AE
*> @details Auto-generated COBOL FFI wrapper for C symbol http_request_init_oauth2_device_access_token_request.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-REQUEST-INIT-OAUTH2-D-4AE.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
*> @record WS-C-STR-1 Null-terminated C string buffer.
01 WS-C-STR-1 PIC X(257).
*> @record WS-C-STR-2 Null-terminated C string buffer.
01 WS-C-STR-2 PIC X(257).
*> @record WS-C-STR-3 Null-terminated C string buffer.
01 WS-C-STR-3 PIC X(257).
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 PIC X(160).
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 PIC X(256).
*> @record LS-ARG-2 FFI linkage parameter 2.
01 LS-ARG-2 PIC X(256).
*> @record LS-ARG-3 FFI linkage parameter 3.
01 LS-ARG-3 PIC X(256).
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-REQUEST-INIT-OAUTH2-D-4AE Invoke C symbol http_request_init_oauth2_device_access_token_request.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-ARG-2 Linkage argument 2.
*> @param LS-ARG-3 Linkage argument 3.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-ARG-2 LS-ARG-3 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    MOVE LOW-VALUES TO WS-C-STR-1
    STRING FUNCTION TRIM(LS-ARG-1 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-1
    END-STRING
    MOVE LOW-VALUES TO WS-C-STR-2
    STRING FUNCTION TRIM(LS-ARG-2 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-2
    END-STRING
    MOVE LOW-VALUES TO WS-C-STR-3
    STRING FUNCTION TRIM(LS-ARG-3 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-3
    END-STRING
    CALL "http_request_init_oauth2_device_access_token_request"
        USING
            BY REFERENCE LS-ARG-0
            BY REFERENCE WS-C-STR-1
            BY REFERENCE WS-C-STR-2
            BY REFERENCE WS-C-STR-3
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-REQUEST-INIT-OAUTH2-D-4AE.

*> | @brief Construct an OAuth 2.0 Token Revocation Request (RFC 7009).
*> |
*> | Configures the provided HttpRequest object for a POST to the token revocation
*> | endpoint.
*> |
*> | @param[in,out] req The request object to initialize/configure.
*> | @param[in] revocation_endpoint_url The URL of the revocation endpoint.
*> | @param[in] token The token to revoke.
*> | @param[in] token_type_hint Optional token type hint ("access_token" or
*> | "refresh_token").
*> | @param[in] client_id Optional Client ID.
*> | @param[in] client_secret Optional Client Secret.
*> | @return 0 on success, or an error code.
*> |
*> @module HTTP-REQUEST-INIT-OAUTH2-T-758
*> @details Auto-generated COBOL FFI wrapper for C symbol http_request_init_oauth2_token_revocation.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-REQUEST-INIT-OAUTH2-T-758.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
*> @record WS-C-STR-1 Null-terminated C string buffer.
01 WS-C-STR-1 PIC X(257).
*> @record WS-C-STR-2 Null-terminated C string buffer.
01 WS-C-STR-2 PIC X(257).
*> @record WS-C-STR-3 Null-terminated C string buffer.
01 WS-C-STR-3 PIC X(257).
*> @record WS-C-STR-4 Null-terminated C string buffer.
01 WS-C-STR-4 PIC X(257).
*> @record WS-C-STR-5 Null-terminated C string buffer.
01 WS-C-STR-5 PIC X(257).
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 PIC X(160).
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 PIC X(256).
*> @record LS-ARG-2 FFI linkage parameter 2.
01 LS-ARG-2 PIC X(256).
*> @record LS-ARG-3 FFI linkage parameter 3.
01 LS-ARG-3 PIC X(256).
*> @record LS-ARG-4 FFI linkage parameter 4.
01 LS-ARG-4 PIC X(256).
*> @record LS-ARG-5 FFI linkage parameter 5.
01 LS-ARG-5 PIC X(256).
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-REQUEST-INIT-OAUTH2-T-758 Invoke C symbol http_request_init_oauth2_token_revocation.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-ARG-2 Linkage argument 2.
*> @param LS-ARG-3 Linkage argument 3.
*> @param LS-ARG-4 Linkage argument 4.
*> @param LS-ARG-5 Linkage argument 5.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-ARG-2 LS-ARG-3 LS-ARG-4 LS-ARG-5 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    MOVE LOW-VALUES TO WS-C-STR-1
    STRING FUNCTION TRIM(LS-ARG-1 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-1
    END-STRING
    MOVE LOW-VALUES TO WS-C-STR-2
    STRING FUNCTION TRIM(LS-ARG-2 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-2
    END-STRING
    MOVE LOW-VALUES TO WS-C-STR-3
    STRING FUNCTION TRIM(LS-ARG-3 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-3
    END-STRING
    MOVE LOW-VALUES TO WS-C-STR-4
    STRING FUNCTION TRIM(LS-ARG-4 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-4
    END-STRING
    MOVE LOW-VALUES TO WS-C-STR-5
    STRING FUNCTION TRIM(LS-ARG-5 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-5
    END-STRING
    CALL "http_request_init_oauth2_token_revocation"
        USING
            BY REFERENCE LS-ARG-0
            BY REFERENCE WS-C-STR-1
            BY REFERENCE WS-C-STR-2
            BY REFERENCE WS-C-STR-3
            BY REFERENCE WS-C-STR-4
            BY REFERENCE WS-C-STR-5
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-REQUEST-INIT-OAUTH2-T-758.

*> | @brief Construct an OAuth 2.0 Token Introspection Request (RFC 7662).
*> |
*> | Configures the provided HttpRequest object for a POST to the token
*> | introspection endpoint.
*> |
*> | @param[in,out] req The request object to initialize/configure.
*> | @param[in] introspection_endpoint_url The URL of the introspection endpoint.
*> | @param[in] token The token to introspect.
*> | @param[in] token_type_hint Optional token type hint ("access_token" or
*> | "refresh_token").
*> | @param[in] client_id Optional Client ID.
*> | @param[in] client_secret Optional Client Secret.
*> | @return 0 on success, or an error code.
*> |
*> @module HTTP-REQUEST-INIT-OAUTH2-T-71D
*> @details Auto-generated COBOL FFI wrapper for C symbol http_request_init_oauth2_token_introspection.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-REQUEST-INIT-OAUTH2-T-71D.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
*> @record WS-C-STR-1 Null-terminated C string buffer.
01 WS-C-STR-1 PIC X(257).
*> @record WS-C-STR-2 Null-terminated C string buffer.
01 WS-C-STR-2 PIC X(257).
*> @record WS-C-STR-3 Null-terminated C string buffer.
01 WS-C-STR-3 PIC X(257).
*> @record WS-C-STR-4 Null-terminated C string buffer.
01 WS-C-STR-4 PIC X(257).
*> @record WS-C-STR-5 Null-terminated C string buffer.
01 WS-C-STR-5 PIC X(257).
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 PIC X(160).
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 PIC X(256).
*> @record LS-ARG-2 FFI linkage parameter 2.
01 LS-ARG-2 PIC X(256).
*> @record LS-ARG-3 FFI linkage parameter 3.
01 LS-ARG-3 PIC X(256).
*> @record LS-ARG-4 FFI linkage parameter 4.
01 LS-ARG-4 PIC X(256).
*> @record LS-ARG-5 FFI linkage parameter 5.
01 LS-ARG-5 PIC X(256).
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-REQUEST-INIT-OAUTH2-T-71D Invoke C symbol http_request_init_oauth2_token_introspection.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-ARG-2 Linkage argument 2.
*> @param LS-ARG-3 Linkage argument 3.
*> @param LS-ARG-4 Linkage argument 4.
*> @param LS-ARG-5 Linkage argument 5.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-ARG-2 LS-ARG-3 LS-ARG-4 LS-ARG-5 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    MOVE LOW-VALUES TO WS-C-STR-1
    STRING FUNCTION TRIM(LS-ARG-1 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-1
    END-STRING
    MOVE LOW-VALUES TO WS-C-STR-2
    STRING FUNCTION TRIM(LS-ARG-2 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-2
    END-STRING
    MOVE LOW-VALUES TO WS-C-STR-3
    STRING FUNCTION TRIM(LS-ARG-3 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-3
    END-STRING
    MOVE LOW-VALUES TO WS-C-STR-4
    STRING FUNCTION TRIM(LS-ARG-4 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-4
    END-STRING
    MOVE LOW-VALUES TO WS-C-STR-5
    STRING FUNCTION TRIM(LS-ARG-5 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-5
    END-STRING
    CALL "http_request_init_oauth2_token_introspection"
        USING
            BY REFERENCE LS-ARG-0
            BY REFERENCE WS-C-STR-1
            BY REFERENCE WS-C-STR-2
            BY REFERENCE WS-C-STR-3
            BY REFERENCE WS-C-STR-4
            BY REFERENCE WS-C-STR-5
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-REQUEST-INIT-OAUTH2-T-71D.

*> | @brief Construct an OAuth 2.0 Authorization Request URL.
*> |
*> | Builds the URL to redirect the user's browser to for authorization.
*> |
*> | @param[in] auth_endpoint The URL of the authorization endpoint.
*> | @param[in] client_id The Client ID.
*> | @param[in] response_type The response type (e.g., "code", "token").
*> | @param[in] redirect_uri The redirect URI (e.g., "http://127.0.0.1:8080/cb").
*> | @param[in] scope Optional scope.
*> | @param[in] state Optional state string.
*> | @param[in] code_challenge Optional PKCE code challenge (RFC 7636).
*> | @param[in] code_challenge_method Optional PKCE method (e.g., "S256").
*> | @param[out] out_url Pointer to store the newly allocated URL string.
*> | @return 0 on success, or an error code.
*> |
*> @module HTTP-OAUTH2-BUILD-AUTHORIZ-3C1
*> @details Auto-generated COBOL FFI wrapper for C symbol http_oauth2_build_authorization_url.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-OAUTH2-BUILD-AUTHORIZ-3C1.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
*> @record WS-C-STR-0 Null-terminated C string buffer.
01 WS-C-STR-0 PIC X(257).
*> @record WS-C-STR-1 Null-terminated C string buffer.
01 WS-C-STR-1 PIC X(257).
*> @record WS-C-STR-2 Null-terminated C string buffer.
01 WS-C-STR-2 PIC X(257).
*> @record WS-C-STR-3 Null-terminated C string buffer.
01 WS-C-STR-3 PIC X(257).
*> @record WS-C-STR-4 Null-terminated C string buffer.
01 WS-C-STR-4 PIC X(257).
*> @record WS-C-STR-5 Null-terminated C string buffer.
01 WS-C-STR-5 PIC X(257).
*> @record WS-C-STR-6 Null-terminated C string buffer.
01 WS-C-STR-6 PIC X(257).
*> @record WS-C-STR-7 Null-terminated C string buffer.
01 WS-C-STR-7 PIC X(257).
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 PIC X(256).
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 PIC X(256).
*> @record LS-ARG-2 FFI linkage parameter 2.
01 LS-ARG-2 PIC X(256).
*> @record LS-ARG-3 FFI linkage parameter 3.
01 LS-ARG-3 PIC X(256).
*> @record LS-ARG-4 FFI linkage parameter 4.
01 LS-ARG-4 PIC X(256).
*> @record LS-ARG-5 FFI linkage parameter 5.
01 LS-ARG-5 PIC X(256).
*> @record LS-ARG-6 FFI linkage parameter 6.
01 LS-ARG-6 PIC X(256).
*> @record LS-ARG-7 FFI linkage parameter 7.
01 LS-ARG-7 PIC X(256).
*> @record LS-ARG-8 FFI linkage parameter 8.
01 LS-ARG-8 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-OAUTH2-BUILD-AUTHORIZ-3C1 Invoke C symbol http_oauth2_build_authorization_url.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-ARG-2 Linkage argument 2.
*> @param LS-ARG-3 Linkage argument 3.
*> @param LS-ARG-4 Linkage argument 4.
*> @param LS-ARG-5 Linkage argument 5.
*> @param LS-ARG-6 Linkage argument 6.
*> @param LS-ARG-7 Linkage argument 7.
*> @param LS-ARG-8 Linkage argument 8.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-ARG-2 LS-ARG-3 LS-ARG-4 LS-ARG-5 LS-ARG-6 LS-ARG-7 LS-ARG-8 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    MOVE LOW-VALUES TO WS-C-STR-0
    STRING FUNCTION TRIM(LS-ARG-0 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-0
    END-STRING
    MOVE LOW-VALUES TO WS-C-STR-1
    STRING FUNCTION TRIM(LS-ARG-1 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-1
    END-STRING
    MOVE LOW-VALUES TO WS-C-STR-2
    STRING FUNCTION TRIM(LS-ARG-2 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-2
    END-STRING
    MOVE LOW-VALUES TO WS-C-STR-3
    STRING FUNCTION TRIM(LS-ARG-3 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-3
    END-STRING
    MOVE LOW-VALUES TO WS-C-STR-4
    STRING FUNCTION TRIM(LS-ARG-4 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-4
    END-STRING
    MOVE LOW-VALUES TO WS-C-STR-5
    STRING FUNCTION TRIM(LS-ARG-5 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-5
    END-STRING
    MOVE LOW-VALUES TO WS-C-STR-6
    STRING FUNCTION TRIM(LS-ARG-6 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-6
    END-STRING
    MOVE LOW-VALUES TO WS-C-STR-7
    STRING FUNCTION TRIM(LS-ARG-7 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-7
    END-STRING
    CALL "http_oauth2_build_authorization_url"
        USING
            BY REFERENCE WS-C-STR-0
            BY REFERENCE WS-C-STR-1
            BY REFERENCE WS-C-STR-2
            BY REFERENCE WS-C-STR-3
            BY REFERENCE WS-C-STR-4
            BY REFERENCE WS-C-STR-5
            BY REFERENCE WS-C-STR-6
            BY REFERENCE WS-C-STR-7
            BY REFERENCE LS-ARG-8
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-OAUTH2-BUILD-AUTHORIZ-3C1.

*> | @brief Synchronous localhost server intercept for OAuth 2.0 loopback flow.
*> |
*> | Starts a minimal HTTP server on 127.0.0.1 at the specified port, accepts
*> | exactly one incoming connection, parses the HTTP GET request line for
*> | query parameters ('code', 'state', 'error', 'error_description'), and
*> | responds with the provided HTML success/failure message.
*> |
*> | @param[in] port Port to bind to (e.g., 8080).
*> | @param[in] html_response Complete HTTP response to send (e.g., "HTTP/1.1 200
*> | OK\\r\\n\\r\\n...").
*> | @param[out] out_code Allocated string containing 'code' (or NULL if not
*> | found).
*> | @param[out] out_state Allocated string containing 'state' (or NULL if not
*> | found).
*> | @param[out] out_error Allocated string containing 'error' (or NULL if not
*> | found).
*> | @param[out] out_error_desc Allocated string containing 'error_description'
*> | (or NULL if not found).
*> | @return 0 on success, or an error code.
*> |
*> @module HTTP-OAUTH2-LOCALHOST-INTE-52E
*> @details Auto-generated COBOL FFI wrapper for C symbol http_oauth2_localhost_intercept.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-OAUTH2-LOCALHOST-INTE-52E.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
*> @record WS-C-STR-1 Null-terminated C string buffer.
01 WS-C-STR-1 PIC X(257).
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE BINARY-SHORT UNSIGNED.
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 PIC X(256).
*> @record LS-ARG-2 FFI linkage parameter 2.
01 LS-ARG-2 USAGE POINTER.
*> @record LS-ARG-3 FFI linkage parameter 3.
01 LS-ARG-3 USAGE POINTER.
*> @record LS-ARG-4 FFI linkage parameter 4.
01 LS-ARG-4 USAGE POINTER.
*> @record LS-ARG-5 FFI linkage parameter 5.
01 LS-ARG-5 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-OAUTH2-LOCALHOST-INTE-52E Invoke C symbol http_oauth2_localhost_intercept.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-ARG-2 Linkage argument 2.
*> @param LS-ARG-3 Linkage argument 3.
*> @param LS-ARG-4 Linkage argument 4.
*> @param LS-ARG-5 Linkage argument 5.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-ARG-2 LS-ARG-3 LS-ARG-4 LS-ARG-5 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    MOVE LOW-VALUES TO WS-C-STR-1
    STRING FUNCTION TRIM(LS-ARG-1 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-1
    END-STRING
    CALL "http_oauth2_localhost_intercept"
        USING
            BY VALUE LS-ARG-0
            BY REFERENCE WS-C-STR-1
            BY REFERENCE LS-ARG-2
            BY REFERENCE LS-ARG-3
            BY REFERENCE LS-ARG-4
            BY REFERENCE LS-ARG-5
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-OAUTH2-LOCALHOST-INTE-52E.

*> | @brief Executes the http_response_init operation.
*> | @param res The res parameter.
*> | @return 0 on success, or an error code.
*> |
*> @module HTTP-RESPONSE-INIT
*> @details Auto-generated COBOL FFI wrapper for C symbol http_response_init.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-RESPONSE-INIT.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-RESPONSE-INIT Invoke C symbol http_response_init.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "http_response_init"
        USING
            BY VALUE LS-ARG-0
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-RESPONSE-INIT.

*> | @brief Executes the http_response_free operation.
*> | @param res The res parameter.
*> | @return 0 on success, or an error code.
*> |
*> @module HTTP-RESPONSE-FREE
*> @details Auto-generated COBOL FFI wrapper for C symbol http_response_free.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-RESPONSE-FREE.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-RESPONSE-FREE Invoke C symbol http_response_free.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "http_response_free"
        USING
            BY VALUE LS-ARG-0
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-RESPONSE-FREE.

*> | @brief Saves an HTTP response to a file.
*> | @param res The HTTP response object.
*> | @param path The path to the file.
*> | @return 0 on success, or an error code.
*> |
*> @module HTTP-RESPONSE-SAVE-TO-FILE
*> @details Auto-generated COBOL FFI wrapper for C symbol http_response_save_to_file.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-RESPONSE-SAVE-TO-FILE.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
*> @record WS-C-STR-1 Null-terminated C string buffer.
01 WS-C-STR-1 PIC X(257).
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 PIC X(48).
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 PIC X(256).
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-RESPONSE-SAVE-TO-FILE Invoke C symbol http_response_save_to_file.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    MOVE LOW-VALUES TO WS-C-STR-1
    STRING FUNCTION TRIM(LS-ARG-1 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-1
    END-STRING
    CALL "http_response_save_to_file"
        USING
            BY REFERENCE LS-ARG-0
            BY REFERENCE WS-C-STR-1
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-RESPONSE-SAVE-TO-FILE.

*> | @brief Initialize parts container.
*> | @param[out] parts Container to init.
*> | @return 0 on success.
*> |
*> @module HTTP-PARTS-INIT
*> @details Auto-generated COBOL FFI wrapper for C symbol http_parts_init.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-PARTS-INIT.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 PIC X(24).
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-PARTS-INIT Invoke C symbol http_parts_init.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "http_parts_init"
        USING
            BY REFERENCE LS-ARG-0
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-PARTS-INIT.

*> | @brief Free parts container contents.
*> | @param[in] parts Container to clean.
*> | @return 0 on success, or an error code.
*> |
*> @module HTTP-PARTS-FREE
*> @details Auto-generated COBOL FFI wrapper for C symbol http_parts_free.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-PARTS-FREE.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 PIC X(24).
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-PARTS-FREE Invoke C symbol http_parts_free.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "http_parts_free"
        USING
            BY REFERENCE LS-ARG-0
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-PARTS-FREE.

*> | @brief Add a part to the request.
*> |
*> | @param[in,out] req The request object.
*> | @param[in] name Field name.
*> | @param[in] filename Optional filename (NULL for text fields).
*> | @param[in] content_type Optional MIME type (NULL autodetects/defaults).
*> | @param[in] data Pointer to payload.
*> | @param[in] data_len Length of payload.
*> | @return 0 on success, ENOMEM on failure.
*> |
*> @module HTTP-REQUEST-ADD-PART
*> @details Auto-generated COBOL FFI wrapper for C symbol http_request_add_part.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-REQUEST-ADD-PART.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
*> @record WS-C-STR-1 Null-terminated C string buffer.
01 WS-C-STR-1 PIC X(257).
*> @record WS-C-STR-2 Null-terminated C string buffer.
01 WS-C-STR-2 PIC X(257).
*> @record WS-C-STR-3 Null-terminated C string buffer.
01 WS-C-STR-3 PIC X(257).
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 PIC X(160).
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 PIC X(256).
*> @record LS-ARG-2 FFI linkage parameter 2.
01 LS-ARG-2 PIC X(256).
*> @record LS-ARG-3 FFI linkage parameter 3.
01 LS-ARG-3 PIC X(256).
*> @record LS-ARG-4 FFI linkage parameter 4.
01 LS-ARG-4 USAGE POINTER.
*> @record LS-ARG-5 FFI linkage parameter 5.
01 LS-ARG-5 USAGE BINARY-DOUBLE UNSIGNED.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-REQUEST-ADD-PART Invoke C symbol http_request_add_part.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-ARG-2 Linkage argument 2.
*> @param LS-ARG-3 Linkage argument 3.
*> @param LS-ARG-4 Linkage argument 4.
*> @param LS-ARG-5 Linkage argument 5.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-ARG-2 LS-ARG-3 LS-ARG-4 LS-ARG-5 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    MOVE LOW-VALUES TO WS-C-STR-1
    STRING FUNCTION TRIM(LS-ARG-1 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-1
    END-STRING
    MOVE LOW-VALUES TO WS-C-STR-2
    STRING FUNCTION TRIM(LS-ARG-2 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-2
    END-STRING
    MOVE LOW-VALUES TO WS-C-STR-3
    STRING FUNCTION TRIM(LS-ARG-3 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-3
    END-STRING
    CALL "http_request_add_part"
        USING
            BY REFERENCE LS-ARG-0
            BY REFERENCE WS-C-STR-1
            BY REFERENCE WS-C-STR-2
            BY REFERENCE WS-C-STR-3
            BY VALUE LS-ARG-4
            BY VALUE LS-ARG-5
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-REQUEST-ADD-PART.

*> | @brief Add a header to the most recently added multipart part.
*> |
*> | @param[in,out] req The request object.
*> | @param[in] key Header name.
*> | @param[in] value Header value.
*> | @return 0 on success, EINVAL if no part exists or inputs are invalid.
*> |
*> @module HTTP-REQUEST-ADD-PART-HEAD-708
*> @details Auto-generated COBOL FFI wrapper for C symbol http_request_add_part_header_last.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-REQUEST-ADD-PART-HEAD-708.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
*> @record WS-C-STR-1 Null-terminated C string buffer.
01 WS-C-STR-1 PIC X(257).
*> @record WS-C-STR-2 Null-terminated C string buffer.
01 WS-C-STR-2 PIC X(257).
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 PIC X(160).
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 PIC X(256).
*> @record LS-ARG-2 FFI linkage parameter 2.
01 LS-ARG-2 PIC X(256).
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-REQUEST-ADD-PART-HEAD-708 Invoke C symbol http_request_add_part_header_last.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-ARG-2 Linkage argument 2.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-ARG-2 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    MOVE LOW-VALUES TO WS-C-STR-1
    STRING FUNCTION TRIM(LS-ARG-1 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-1
    END-STRING
    MOVE LOW-VALUES TO WS-C-STR-2
    STRING FUNCTION TRIM(LS-ARG-2 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-2
    END-STRING
    CALL "http_request_add_part_header_last"
        USING
            BY REFERENCE LS-ARG-0
            BY REFERENCE WS-C-STR-1
            BY REFERENCE WS-C-STR-2
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-REQUEST-ADD-PART-HEAD-708.

*> | @brief Flatten parts into a single multipart/form-data body buffer.
*> |
*> | Generates the boundary, headers, and payload for all parts, concatenates them
*> | into `req->body`, and sets the `Content-Type` header on `req`.
*> | Used by transport layers that lack native multipart support or for
*> | consistency.
*> |
*> | @param[in,out] req The request structure.
*> | @return 0 on success, ENOMEM on allocation failure.
*> |
*> @module HTTP-REQUEST-FLATTEN-PARTS
*> @details Auto-generated COBOL FFI wrapper for C symbol http_request_flatten_parts.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-REQUEST-FLATTEN-PARTS.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 PIC X(160).
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-REQUEST-FLATTEN-PARTS Invoke C symbol http_request_flatten_parts.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "http_request_flatten_parts"
        USING
            BY REFERENCE LS-ARG-0
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-REQUEST-FLATTEN-PARTS.

*> | @brief Converts a c-multiplatform modality to a c-abstract-http modality.
*> |
*> | @param cmp_mod The c-multiplatform modality (e.g.,
*> | CMP_MODALITY_ASYNC_SINGLE).
*> | @param out_mod Pointer to store the resulting ExecutionModality.
*> | @return 0 on success, EINVAL on invalid input.
*> |
*> @module CMP-HTTP-MODALITY-ADAPTER
*> @details Auto-generated COBOL FFI wrapper for C symbol cmp_http_modality_adapter.
IDENTIFICATION DIVISION.
PROGRAM-ID. CMP-HTTP-MODALITY-ADAPTER.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE BINARY-LONG SIGNED.
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram CMP-HTTP-MODALITY-ADAPTER Invoke C symbol cmp_http_modality_adapter.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "cmp_http_modality_adapter"
        USING
            BY VALUE LS-ARG-0
            BY VALUE LS-ARG-1
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM CMP-HTTP-MODALITY-ADAPTER.

*> | @brief Injects c-multiplatform configuration into the HTTP configuration.
*> |
*> | Applies the framework's modality and thread pool limits to the HTTP layer.
*> |
*> | @param cmp_config Pointer to the framework configuration.
*> | @param http_config Pointer to the HTTP configuration to update.
*> | @return 0 on success, EINVAL on invalid parameters.
*> |
*> @module CMP-HTTP-INJECT-CONFIG
*> @details Auto-generated COBOL FFI wrapper for C symbol cmp_http_inject_config.
IDENTIFICATION DIVISION.
PROGRAM-ID. CMP-HTTP-INJECT-CONFIG.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 PIC X(24).
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram CMP-HTTP-INJECT-CONFIG Invoke C symbol cmp_http_inject_config.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "cmp_http_inject_config"
        USING
            BY REFERENCE LS-ARG-0
            BY VALUE LS-ARG-1
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM CMP-HTTP-INJECT-CONFIG.

*> | @brief Default progress callback that hooks into the CmpProgressBinding.
*> | @param current_bytes Bytes transferred so far.
*> | @param total_bytes Total bytes expected.
*> | @param user_data Should be a pointer to CmpProgressBinding.
*> | @return 0 to continue, non-zero to abort (e.g. if cancel_requested is true).
*> |
*> @module CMP-HTTP-PROGRESS-ADAPTER
*> @details Auto-generated COBOL FFI wrapper for C symbol cmp_http_progress_adapter.
IDENTIFICATION DIVISION.
PROGRAM-ID. CMP-HTTP-PROGRESS-ADAPTER.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE BINARY-DOUBLE UNSIGNED.
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 USAGE BINARY-DOUBLE UNSIGNED.
*> @record LS-ARG-2 FFI linkage parameter 2.
01 LS-ARG-2 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram CMP-HTTP-PROGRESS-ADAPTER Invoke C symbol cmp_http_progress_adapter.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-ARG-2 Linkage argument 2.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-ARG-2 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "cmp_http_progress_adapter"
        USING
            BY VALUE LS-ARG-0
            BY VALUE LS-ARG-1
            BY VALUE LS-ARG-2
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM CMP-HTTP-PROGRESS-ADAPTER.

*> | @brief Bind a `CmpProgressBinding` (progress hook + cooperative cancellation
*> | flag) onto an `HttpRequest`.
*> |
*> | Configures `req->on_progress`, `req->on_progress_user_data`, and
*> | `req->cancel_token` (`&binding->cancel_requested`). Passing `binding == NULL`
*> | detaches any active CMP binding from `req`.
*> |
*> | @param req Target HTTP request to configure.
*> | @param binding Optional CMP progress/cancellation state (must outlive `req`).
*> | @return C_ABSTRACT_HTTP_SUCCESS on success, or C_ABSTRACT_HTTP_ERR_INVAL if
*> | `req` is NULL.
*> |
*> @module CMP-HTTP-BIND-REQUEST
*> @details Auto-generated COBOL FFI wrapper for C symbol cmp_http_bind_request.
IDENTIFICATION DIVISION.
PROGRAM-ID. CMP-HTTP-BIND-REQUEST.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram CMP-HTTP-BIND-REQUEST Invoke C symbol cmp_http_bind_request.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "cmp_http_bind_request"
        USING
            BY VALUE LS-ARG-0
            BY VALUE LS-ARG-1
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM CMP-HTTP-BIND-REQUEST.

*> | @brief Initialize an event loop context using the platform's optimal backend.
*> | @param[out] loop Pointer to receive the allocated loop.
*> | @return 0 on success, ENOMEM on allocation failure.
*> |
*> @module HTTP-LOOP-INIT
*> @details Auto-generated COBOL FFI wrapper for C symbol http_loop_init.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-LOOP-INIT.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-LOOP-INIT Invoke C symbol http_loop_init.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "http_loop_init"
        USING
            BY REFERENCE LS-ARG-0
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-LOOP-INIT.

*> | @brief Initialize an event loop context with an explicit I/O backend.
*> | @param[out] loop Pointer to receive the allocated loop.
*> | @param[in] backend Desired `enum HttpLoopBackend` variant.
*> | @return C_ABSTRACT_HTTP_SUCCESS on success, C_ABSTRACT_HTTP_ERR_NOTSUP if
*> | the requested backend is unavailable on the host OS, or error code.
*> |
*> @module HTTP-LOOP-INIT-WITH-BACKEND
*> @details Auto-generated COBOL FFI wrapper for C symbol http_loop_init_with_backend.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-LOOP-INIT-WITH-BACKEND.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 USAGE BINARY-LONG SIGNED.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-LOOP-INIT-WITH-BACKEND Invoke C symbol http_loop_init_with_backend.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "http_loop_init_with_backend"
        USING
            BY REFERENCE LS-ARG-0
            BY VALUE LS-ARG-1
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-LOOP-INIT-WITH-BACKEND.

*> | @brief Query the active I/O multiplexing backend of an event loop.
*> | @param[in] loop Event loop context.
*> | @param[out] out_backend Pointer receiving active `enum HttpLoopBackend`.
*> | @return C_ABSTRACT_HTTP_SUCCESS or C_ABSTRACT_HTTP_ERR_INVAL.
*> |
*> @module HTTP-LOOP-GET-BACKEND
*> @details Auto-generated COBOL FFI wrapper for C symbol http_loop_get_backend.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-LOOP-GET-BACKEND.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 USAGE BINARY-LONG SIGNED.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-LOOP-GET-BACKEND Invoke C symbol http_loop_get_backend.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "http_loop_get_backend"
        USING
            BY VALUE LS-ARG-0
            BY REFERENCE LS-ARG-1
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-LOOP-GET-BACKEND.

*> | @brief Initialize an event loop context that proxies to an external reactor.
*> | @param[out] loop Pointer to receive the allocated loop.
*> | @param[in] hooks The external hooks to use.
*> | @return 0 on success, ENOMEM on allocation failure.
*> |
*> @module HTTP-LOOP-INIT-EXTERNAL
*> @details Auto-generated COBOL FFI wrapper for C symbol http_loop_init_external.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-LOOP-INIT-EXTERNAL.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 PIC X(56).
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-LOOP-INIT-EXTERNAL Invoke C symbol http_loop_init_external.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "http_loop_init_external"
        USING
            BY REFERENCE LS-ARG-0
            BY REFERENCE LS-ARG-1
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-LOOP-INIT-EXTERNAL.

*> | @brief Free an event loop context.
*> | @param[in] loop The event loop context.
*> | @return 0 on success, or an error code.
*> |
*> @module HTTP-LOOP-FREE
*> @details Auto-generated COBOL FFI wrapper for C symbol http_loop_free.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-LOOP-FREE.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-LOOP-FREE Invoke C symbol http_loop_free.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "http_loop_free"
        USING
            BY VALUE LS-ARG-0
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-LOOP-FREE.

*> | @brief Run the event loop. Mimics Node's uv_run.
*> | Blocks until no more active handles/timers exist or stop is called.
*> | @param[in] loop The event loop context.
*> | @return 0 on success.
*> |
*> @module HTTP-LOOP-RUN
*> @details Auto-generated COBOL FFI wrapper for C symbol http_loop_run.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-LOOP-RUN.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-LOOP-RUN Invoke C symbol http_loop_run.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "http_loop_run"
        USING
            BY VALUE LS-ARG-0
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-LOOP-RUN.

*> | @brief Run a single iteration of the event loop.
*> | Non-blocking by default. Useful for hooking into a framework's idle phase
*> | (e.g. cmp_run_loop).
*> | @param[in] loop The event loop context.
*> | @return 0 on success, non-zero on failure.
*> |
*> @module HTTP-LOOP-TICK
*> @details Auto-generated COBOL FFI wrapper for C symbol http_loop_tick.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-LOOP-TICK.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-LOOP-TICK Invoke C symbol http_loop_tick.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "http_loop_tick"
        USING
            BY VALUE LS-ARG-0
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-LOOP-TICK.

*> | @brief Stop the event loop from running further.
*> | @param[in] loop The event loop context.
*> | @return 0 on success.
*> |
*> @module HTTP-LOOP-STOP
*> @details Auto-generated COBOL FFI wrapper for C symbol http_loop_stop.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-LOOP-STOP.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-LOOP-STOP Invoke C symbol http_loop_stop.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "http_loop_stop"
        USING
            BY VALUE LS-ARG-0
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-LOOP-STOP.

*> | @brief Register a file descriptor/socket for polling.
*> | @param[in] loop Event loop context.
*> | @param[in] fd File descriptor to poll.
*> | @param[in] events Bitmask of HttpLoopEvent.
*> | @param[in] cb Callback to trigger.
*> | @param[in] user_data User context for callback.
*> | @return 0 on success, ENOMEM or EINVAL on error.
*> |
*> @module HTTP-LOOP-ADD-FD
*> @details Auto-generated COBOL FFI wrapper for C symbol http_loop_add_fd.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-LOOP-ADD-FD.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 USAGE BINARY-LONG SIGNED.
*> @record LS-ARG-2 FFI linkage parameter 2.
01 LS-ARG-2 USAGE BINARY-LONG SIGNED.
*> @record LS-ARG-3 FFI linkage parameter 3.
01 LS-ARG-3 USAGE PROGRAM-POINTER.
*> @record LS-ARG-4 FFI linkage parameter 4.
01 LS-ARG-4 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-LOOP-ADD-FD Invoke C symbol http_loop_add_fd.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-ARG-2 Linkage argument 2.
*> @param LS-ARG-3 Linkage argument 3.
*> @param LS-ARG-4 Linkage argument 4.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-ARG-2 LS-ARG-3 LS-ARG-4 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "http_loop_add_fd"
        USING
            BY VALUE LS-ARG-0
            BY VALUE LS-ARG-1
            BY VALUE LS-ARG-2
            BY VALUE LS-ARG-3
            BY VALUE LS-ARG-4
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-LOOP-ADD-FD.

*> | @brief Modify the polled events for a file descriptor.
*> | @param[in] loop Event loop context.
*> | @param[in] fd File descriptor.
*> | @param[in] events New bitmask.
*> | @return 0 on success, ENOENT if not found.
*> |
*> @module HTTP-LOOP-MOD-FD
*> @details Auto-generated COBOL FFI wrapper for C symbol http_loop_mod_fd.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-LOOP-MOD-FD.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 USAGE BINARY-LONG SIGNED.
*> @record LS-ARG-2 FFI linkage parameter 2.
01 LS-ARG-2 USAGE BINARY-LONG SIGNED.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-LOOP-MOD-FD Invoke C symbol http_loop_mod_fd.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-ARG-2 Linkage argument 2.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-ARG-2 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "http_loop_mod_fd"
        USING
            BY VALUE LS-ARG-0
            BY VALUE LS-ARG-1
            BY VALUE LS-ARG-2
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-LOOP-MOD-FD.

*> | @brief Remove a file descriptor from polling.
*> | @param[in] loop Event loop context.
*> | @param[in] fd File descriptor.
*> | @return 0 on success, ENOENT if not found.
*> |
*> @module HTTP-LOOP-REMOVE-FD
*> @details Auto-generated COBOL FFI wrapper for C symbol http_loop_remove_fd.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-LOOP-REMOVE-FD.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 USAGE BINARY-LONG SIGNED.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-LOOP-REMOVE-FD Invoke C symbol http_loop_remove_fd.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "http_loop_remove_fd"
        USING
            BY VALUE LS-ARG-0
            BY VALUE LS-ARG-1
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-LOOP-REMOVE-FD.

*> | @brief Register a timeout using the internal min-heap.
*> | @param[in] loop Event loop context.
*> | @param[in] timeout_ms Milliseconds until timeout.
*> | @param[in] cb Callback to trigger.
*> | @param[in] user_data User context for callback.
*> | @param[out] out_timer_id Pointer to receive the timer ID.
*> | @return 0 on success, ENOMEM on failure.
*> |
*> @module HTTP-LOOP-ADD-TIMER
*> @details Auto-generated COBOL FFI wrapper for C symbol http_loop_add_timer.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-LOOP-ADD-TIMER.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 USAGE BINARY-DOUBLE SIGNED.
*> @record LS-ARG-2 FFI linkage parameter 2.
01 LS-ARG-2 USAGE PROGRAM-POINTER.
*> @record LS-ARG-3 FFI linkage parameter 3.
01 LS-ARG-3 USAGE POINTER.
*> @record LS-ARG-4 FFI linkage parameter 4.
01 LS-ARG-4 USAGE BINARY-LONG SIGNED.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-LOOP-ADD-TIMER Invoke C symbol http_loop_add_timer.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-ARG-2 Linkage argument 2.
*> @param LS-ARG-3 Linkage argument 3.
*> @param LS-ARG-4 Linkage argument 4.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-ARG-2 LS-ARG-3 LS-ARG-4 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "http_loop_add_timer"
        USING
            BY VALUE LS-ARG-0
            BY VALUE LS-ARG-1
            BY VALUE LS-ARG-2
            BY VALUE LS-ARG-3
            BY REFERENCE LS-ARG-4
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-LOOP-ADD-TIMER.

*> | @brief Cancel a timer.
*> | @param[in] loop Event loop context.
*> | @param[in] timer_id Timer ID to cancel.
*> | @return 0 on success, ENOENT if not found.
*> |
*> @module HTTP-LOOP-CANCEL-TIMER
*> @details Auto-generated COBOL FFI wrapper for C symbol http_loop_cancel_timer.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-LOOP-CANCEL-TIMER.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 USAGE BINARY-LONG SIGNED.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-LOOP-CANCEL-TIMER Invoke C symbol http_loop_cancel_timer.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "http_loop_cancel_timer"
        USING
            BY VALUE LS-ARG-0
            BY VALUE LS-ARG-1
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-LOOP-CANCEL-TIMER.

*> | @brief Signal the event loop to wake up from an external thread.
*> | Used for connecting WinHTTP's asynchronous callbacks.
*> | @param[in] loop Event loop context.
*> | @return 0 on success.
*> |
*> @module HTTP-LOOP-WAKEUP
*> @details Auto-generated COBOL FFI wrapper for C symbol http_loop_wakeup.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-LOOP-WAKEUP.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-LOOP-WAKEUP Invoke C symbol http_loop_wakeup.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "http_loop_wakeup"
        USING
            BY VALUE LS-ARG-0
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-LOOP-WAKEUP.

*> | @brief Retrieve the current monotonic/wall clock timestamp in milliseconds.
*> | @param[out] out_ms Pointer to receive the current timestamp in milliseconds.
*> | @return C_ABSTRACT_HTTP_SUCCESS on success, or C_ABSTRACT_HTTP_ERR_INVAL if
*> | out_ms is NULL.
*> |
*> @module C-ABSTRACT-HTTP-GET-TIME-MS
*> @details Auto-generated COBOL FFI wrapper for C symbol c_abstract_http_get_time_ms.
IDENTIFICATION DIVISION.
PROGRAM-ID. C-ABSTRACT-HTTP-GET-TIME-MS.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE BINARY-DOUBLE SIGNED.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram C-ABSTRACT-HTTP-GET-TIME-MS Invoke C symbol c_abstract_http_get_time_ms.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "c_abstract_http_get_time_ms"
        USING
            BY REFERENCE LS-ARG-0
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM C-ABSTRACT-HTTP-GET-TIME-MS.

*> | @brief Unmocked implementation of `c_abstract_http_get_time_ms`.
*> | @param[out] out_ms Pointer to receive the current timestamp in milliseconds.
*> | @return C_ABSTRACT_HTTP_SUCCESS on success, or C_ABSTRACT_HTTP_ERR_INVAL if
*> | out_ms is NULL.
*> |
*> @module REAL-C-ABSTRACT-HTTP-GET-T-BCF
*> @details Auto-generated COBOL FFI wrapper for C symbol real_c_abstract_http_get_time_ms.
IDENTIFICATION DIVISION.
PROGRAM-ID. REAL-C-ABSTRACT-HTTP-GET-T-BCF.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE BINARY-DOUBLE SIGNED.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram REAL-C-ABSTRACT-HTTP-GET-T-BCF Invoke C symbol real_c_abstract_http_get_time_ms.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "real_c_abstract_http_get_time_ms"
        USING
            BY REFERENCE LS-ARG-0
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM REAL-C-ABSTRACT-HTTP-GET-T-BCF.

*> | @brief Clear the stop_requested flag on an event loop for test reuse.
*> | @param[in,out] loop Event loop context.
*> | @return C_ABSTRACT_HTTP_SUCCESS on success.
*> |
*> @module ABSTRACT-HTTP-EVENT-LOOP-T-790
*> @details Auto-generated COBOL FFI wrapper for C symbol abstract_http_event_loop_test_unstop.
IDENTIFICATION DIVISION.
PROGRAM-ID. ABSTRACT-HTTP-EVENT-LOOP-T-790.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram ABSTRACT-HTTP-EVENT-LOOP-T-790 Invoke C symbol abstract_http_event_loop_test_unstop.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "abstract_http_event_loop_test_unstop"
        USING
            BY VALUE LS-ARG-0
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM ABSTRACT-HTTP-EVENT-LOOP-T-790.

*> | @brief Initialize a mutex.
*> | @param[out] mutex Pointer to receive the allocated mutex.
*> | @return 0 on success, error code on failure.
*> |
*> @module ABSTRACT-HTTP-MUTEX-INIT
*> @details Auto-generated COBOL FFI wrapper for C symbol abstract_http_mutex_init.
IDENTIFICATION DIVISION.
PROGRAM-ID. ABSTRACT-HTTP-MUTEX-INIT.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram ABSTRACT-HTTP-MUTEX-INIT Invoke C symbol abstract_http_mutex_init.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "abstract_http_mutex_init"
        USING
            BY REFERENCE LS-ARG-0
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM ABSTRACT-HTTP-MUTEX-INIT.

*> | @brief Lock a mutex.
*> | @param[in] mutex The mutex.
*> | @return 0 on success.
*> |
*> @module ABSTRACT-HTTP-MUTEX-LOCK
*> @details Auto-generated COBOL FFI wrapper for C symbol abstract_http_mutex_lock.
IDENTIFICATION DIVISION.
PROGRAM-ID. ABSTRACT-HTTP-MUTEX-LOCK.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram ABSTRACT-HTTP-MUTEX-LOCK Invoke C symbol abstract_http_mutex_lock.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "abstract_http_mutex_lock"
        USING
            BY VALUE LS-ARG-0
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM ABSTRACT-HTTP-MUTEX-LOCK.

*> | @brief Unlock a mutex.
*> | @param[in] mutex The mutex.
*> | @return 0 on success.
*> |
*> @module ABSTRACT-HTTP-MUTEX-UNLOCK
*> @details Auto-generated COBOL FFI wrapper for C symbol abstract_http_mutex_unlock.
IDENTIFICATION DIVISION.
PROGRAM-ID. ABSTRACT-HTTP-MUTEX-UNLOCK.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram ABSTRACT-HTTP-MUTEX-UNLOCK Invoke C symbol abstract_http_mutex_unlock.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "abstract_http_mutex_unlock"
        USING
            BY VALUE LS-ARG-0
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM ABSTRACT-HTTP-MUTEX-UNLOCK.

*> | @brief Free a mutex wrapper.
*> | @param mutex The mutex.
*> | @return 0 on success.
*> |
*> @module ABSTRACT-HTTP-MUTEX-FREE
*> @details Auto-generated COBOL FFI wrapper for C symbol abstract_http_mutex_free.
IDENTIFICATION DIVISION.
PROGRAM-ID. ABSTRACT-HTTP-MUTEX-FREE.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram ABSTRACT-HTTP-MUTEX-FREE Invoke C symbol abstract_http_mutex_free.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "abstract_http_mutex_free"
        USING
            BY VALUE LS-ARG-0
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM ABSTRACT-HTTP-MUTEX-FREE.

*> | @brief Initialize a condition variable.
*> | @param[out] cond Pointer to receive the allocated condition variable.
*> | @return 0 on success.
*> |
*> @module ABSTRACT-HTTP-COND-INIT
*> @details Auto-generated COBOL FFI wrapper for C symbol abstract_http_cond_init.
IDENTIFICATION DIVISION.
PROGRAM-ID. ABSTRACT-HTTP-COND-INIT.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram ABSTRACT-HTTP-COND-INIT Invoke C symbol abstract_http_cond_init.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "abstract_http_cond_init"
        USING
            BY REFERENCE LS-ARG-0
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM ABSTRACT-HTTP-COND-INIT.

*> | @brief Wait on a condition variable.
*> | @param[in] cond The condition variable.
*> | @param[in] mutex The associated mutex.
*> | @return 0 on success.
*> |
*> @module ABSTRACT-HTTP-COND-WAIT
*> @details Auto-generated COBOL FFI wrapper for C symbol abstract_http_cond_wait.
IDENTIFICATION DIVISION.
PROGRAM-ID. ABSTRACT-HTTP-COND-WAIT.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram ABSTRACT-HTTP-COND-WAIT Invoke C symbol abstract_http_cond_wait.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "abstract_http_cond_wait"
        USING
            BY VALUE LS-ARG-0
            BY VALUE LS-ARG-1
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM ABSTRACT-HTTP-COND-WAIT.

*> | @brief Signal a condition variable (wake one).
*> | @param[in] cond The condition variable.
*> | @return 0 on success.
*> |
*> @module ABSTRACT-HTTP-COND-SIGNAL
*> @details Auto-generated COBOL FFI wrapper for C symbol abstract_http_cond_signal.
IDENTIFICATION DIVISION.
PROGRAM-ID. ABSTRACT-HTTP-COND-SIGNAL.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram ABSTRACT-HTTP-COND-SIGNAL Invoke C symbol abstract_http_cond_signal.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "abstract_http_cond_signal"
        USING
            BY VALUE LS-ARG-0
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM ABSTRACT-HTTP-COND-SIGNAL.

*> | @brief Broadcast a condition variable (wake all).
*> | @param[in] cond The condition variable.
*> | @return 0 on success.
*> |
*> @module ABSTRACT-HTTP-COND-BROADCAST
*> @details Auto-generated COBOL FFI wrapper for C symbol abstract_http_cond_broadcast.
IDENTIFICATION DIVISION.
PROGRAM-ID. ABSTRACT-HTTP-COND-BROADCAST.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram ABSTRACT-HTTP-COND-BROADCAST Invoke C symbol abstract_http_cond_broadcast.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "abstract_http_cond_broadcast"
        USING
            BY VALUE LS-ARG-0
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM ABSTRACT-HTTP-COND-BROADCAST.

*> | @brief Free a condition variable.
*> | @param cond The condition variable.
*> | @return 0 on success.
*> |
*> @module ABSTRACT-HTTP-COND-FREE
*> @details Auto-generated COBOL FFI wrapper for C symbol abstract_http_cond_free.
IDENTIFICATION DIVISION.
PROGRAM-ID. ABSTRACT-HTTP-COND-FREE.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram ABSTRACT-HTTP-COND-FREE Invoke C symbol abstract_http_cond_free.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "abstract_http_cond_free"
        USING
            BY VALUE LS-ARG-0
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM ABSTRACT-HTTP-COND-FREE.

*> | @brief Initialize a thread pool.
*> | @param[out] pool Pointer to receive the allocated thread pool.
*> | @param[in] num_threads Number of worker threads to spawn.
*> | @return 0 on success, ENOMEM or other error on failure.
*> |
*> @module ABSTRACT-HTTP-THREAD-POOL-INIT
*> @details Auto-generated COBOL FFI wrapper for C symbol abstract_http_thread_pool_init.
IDENTIFICATION DIVISION.
PROGRAM-ID. ABSTRACT-HTTP-THREAD-POOL-INIT.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 USAGE BINARY-DOUBLE UNSIGNED.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram ABSTRACT-HTTP-THREAD-POOL-INIT Invoke C symbol abstract_http_thread_pool_init.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "abstract_http_thread_pool_init"
        USING
            BY REFERENCE LS-ARG-0
            BY VALUE LS-ARG-1
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM ABSTRACT-HTTP-THREAD-POOL-INIT.

*> | @brief Initialize a thread pool that delegates tasks to an external worker
*> | pool.
*> | @param[out] pool Pointer to receive the allocated thread pool proxy.
*> | @param[in] hooks External thread pool hooks.
*> | @return 0 on success, error code on failure.
*> |
*> @module ABSTRACT-HTTP-THREAD-POOL-DBF
*> @details Auto-generated COBOL FFI wrapper for C symbol abstract_http_thread_pool_init_external.
IDENTIFICATION DIVISION.
PROGRAM-ID. ABSTRACT-HTTP-THREAD-POOL-DBF.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 PIC X(16).
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram ABSTRACT-HTTP-THREAD-POOL-DBF Invoke C symbol abstract_http_thread_pool_init_external.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "abstract_http_thread_pool_init_external"
        USING
            BY REFERENCE LS-ARG-0
            BY REFERENCE LS-ARG-1
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM ABSTRACT-HTTP-THREAD-POOL-DBF.

*> | @brief Push a task to the thread pool queue.
*> | @param[in] pool The thread pool.
*> | @param[in] cb The function to execute.
*> | @param[in] arg The argument to pass to the function.
*> | @return 0 on success, error code on failure.
*> |
*> @module ABSTRACT-HTTP-THREAD-POOL-PUSH
*> @details Auto-generated COBOL FFI wrapper for C symbol abstract_http_thread_pool_push.
IDENTIFICATION DIVISION.
PROGRAM-ID. ABSTRACT-HTTP-THREAD-POOL-PUSH.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 USAGE PROGRAM-POINTER.
*> @record LS-ARG-2 FFI linkage parameter 2.
01 LS-ARG-2 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram ABSTRACT-HTTP-THREAD-POOL-PUSH Invoke C symbol abstract_http_thread_pool_push.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-ARG-2 Linkage argument 2.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-ARG-2 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "abstract_http_thread_pool_push"
        USING
            BY VALUE LS-ARG-0
            BY VALUE LS-ARG-1
            BY VALUE LS-ARG-2
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM ABSTRACT-HTTP-THREAD-POOL-PUSH.

*> | @brief Destroy the thread pool, waiting for tasks to complete.
*> | @param[in] pool The thread pool.
*> | @return 0 on success.
*> |
*> @module ABSTRACT-HTTP-THREAD-POOL-FREE
*> @details Auto-generated COBOL FFI wrapper for C symbol abstract_http_thread_pool_free.
IDENTIFICATION DIVISION.
PROGRAM-ID. ABSTRACT-HTTP-THREAD-POOL-FREE.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram ABSTRACT-HTTP-THREAD-POOL-FREE Invoke C symbol abstract_http_thread_pool_free.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "abstract_http_thread_pool_free"
        USING
            BY VALUE LS-ARG-0
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM ABSTRACT-HTTP-THREAD-POOL-FREE.

*> | @brief Creates a new TLS key.
*> |
*> | @param[out] key Pointer to the key pointer to initialize.
*> | @param[in] destructor Optional callback to clean up values when a thread
*> | exits.
*> | @return 0 on success, or an error code on failure.
*> |
*> @module ABSTRACT-HTTP-TLS-KEY-CREATE
*> @details Auto-generated COBOL FFI wrapper for C symbol abstract_http_tls_key_create.
IDENTIFICATION DIVISION.
PROGRAM-ID. ABSTRACT-HTTP-TLS-KEY-CREATE.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 USAGE PROGRAM-POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram ABSTRACT-HTTP-TLS-KEY-CREATE Invoke C symbol abstract_http_tls_key_create.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "abstract_http_tls_key_create"
        USING
            BY REFERENCE LS-ARG-0
            BY VALUE LS-ARG-1
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM ABSTRACT-HTTP-TLS-KEY-CREATE.

*> | @brief Sets a thread-local value for the given key.
*> |
*> | @param[in] key The TLS key.
*> | @param[in] value The value to store.
*> | @return 0 on success, or an error code on failure.
*> |
*> @module ABSTRACT-HTTP-TLS-SET
*> @details Auto-generated COBOL FFI wrapper for C symbol abstract_http_tls_set.
IDENTIFICATION DIVISION.
PROGRAM-ID. ABSTRACT-HTTP-TLS-SET.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram ABSTRACT-HTTP-TLS-SET Invoke C symbol abstract_http_tls_set.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "abstract_http_tls_set"
        USING
            BY VALUE LS-ARG-0
            BY VALUE LS-ARG-1
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM ABSTRACT-HTTP-TLS-SET.

*> | @brief Gets the thread-local value for the given key.
*> |
*> | @param[in] key The TLS key.
*> | @param[out] out_value Pointer to a void pointer to store the retrieved value.
*> | @return 0 on success, or an error code on failure.
*> |
*> @module ABSTRACT-HTTP-TLS-GET
*> @details Auto-generated COBOL FFI wrapper for C symbol abstract_http_tls_get.
IDENTIFICATION DIVISION.
PROGRAM-ID. ABSTRACT-HTTP-TLS-GET.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram ABSTRACT-HTTP-TLS-GET Invoke C symbol abstract_http_tls_get.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "abstract_http_tls_get"
        USING
            BY VALUE LS-ARG-0
            BY REFERENCE LS-ARG-1
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM ABSTRACT-HTTP-TLS-GET.

*> | @brief Deletes a TLS key.
*> |
*> | @param[in] key The TLS key to delete.
*> | @return 0 on success, or an error code on failure.
*> |
*> @module ABSTRACT-HTTP-TLS-KEY-DELETE
*> @details Auto-generated COBOL FFI wrapper for C symbol abstract_http_tls_key_delete.
IDENTIFICATION DIVISION.
PROGRAM-ID. ABSTRACT-HTTP-TLS-KEY-DELETE.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram ABSTRACT-HTTP-TLS-KEY-DELETE Invoke C symbol abstract_http_tls_key_delete.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "abstract_http_tls_key_delete"
        USING
            BY VALUE LS-ARG-0
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM ABSTRACT-HTTP-TLS-KEY-DELETE.

*> | @brief Register external coroutine hooks.
*> | @param[in] hooks The hooks structure.
*> | @return 0 on success.
*> |
*> @module ABSTRACT-HTTP-COROUTINE-SE-87C
*> @details Auto-generated COBOL FFI wrapper for C symbol abstract_http_coroutine_set_hooks.
IDENTIFICATION DIVISION.
PROGRAM-ID. ABSTRACT-HTTP-COROUTINE-SE-87C.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 PIC X(40).
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram ABSTRACT-HTTP-COROUTINE-SE-87C Invoke C symbol abstract_http_coroutine_set_hooks.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "abstract_http_coroutine_set_hooks"
        USING
            BY REFERENCE LS-ARG-0
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM ABSTRACT-HTTP-COROUTINE-SE-87C.

*> | @brief Initialize a new coroutine.
*> | @param[out] co Pointer to receive the allocated coroutine handle.
*> | @param[in] stack_size Stack size in bytes (0 for default).
*> | @param[in] cb The entry point function.
*> | @param[in] arg Argument to pass to the entry point.
*> | @return 0 on success, ENOMEM or EINVAL on failure.
*> |
*> @module ABSTRACT-HTTP-COROUTINE-INIT
*> @details Auto-generated COBOL FFI wrapper for C symbol abstract_http_coroutine_init.
IDENTIFICATION DIVISION.
PROGRAM-ID. ABSTRACT-HTTP-COROUTINE-INIT.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 USAGE BINARY-DOUBLE UNSIGNED.
*> @record LS-ARG-2 FFI linkage parameter 2.
01 LS-ARG-2 USAGE PROGRAM-POINTER.
*> @record LS-ARG-3 FFI linkage parameter 3.
01 LS-ARG-3 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram ABSTRACT-HTTP-COROUTINE-INIT Invoke C symbol abstract_http_coroutine_init.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-ARG-2 Linkage argument 2.
*> @param LS-ARG-3 Linkage argument 3.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-ARG-2 LS-ARG-3 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "abstract_http_coroutine_init"
        USING
            BY REFERENCE LS-ARG-0
            BY VALUE LS-ARG-1
            BY VALUE LS-ARG-2
            BY VALUE LS-ARG-3
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM ABSTRACT-HTTP-COROUTINE-INIT.

*> | @brief Free resources associated with a coroutine.
*> | Must be called after the coroutine finishes.
*> | @param[in] co The coroutine handle.
*> | @return 0 on success, or an error code.
*> |
*> @module ABSTRACT-HTTP-COROUTINE-FREE
*> @details Auto-generated COBOL FFI wrapper for C symbol abstract_http_coroutine_free.
IDENTIFICATION DIVISION.
PROGRAM-ID. ABSTRACT-HTTP-COROUTINE-FREE.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram ABSTRACT-HTTP-COROUTINE-FREE Invoke C symbol abstract_http_coroutine_free.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "abstract_http_coroutine_free"
        USING
            BY VALUE LS-ARG-0
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM ABSTRACT-HTTP-COROUTINE-FREE.

*> | @brief Transfer execution to the coroutine.
*> | The caller will block until the coroutine calls
*> | `abstract_http_coroutine_yield` or finishes.
*> | @param[in] co The coroutine handle.
*> | @return 0 on success.
*> |
*> @module ABSTRACT-HTTP-COROUTINE-RESUME
*> @details Auto-generated COBOL FFI wrapper for C symbol abstract_http_coroutine_resume.
IDENTIFICATION DIVISION.
PROGRAM-ID. ABSTRACT-HTTP-COROUTINE-RESUME.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram ABSTRACT-HTTP-COROUTINE-RESUME Invoke C symbol abstract_http_coroutine_resume.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "abstract_http_coroutine_resume"
        USING
            BY VALUE LS-ARG-0
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM ABSTRACT-HTTP-COROUTINE-RESUME.

*> | @brief Yield execution back to the resumer.
*> | MUST be called from within the currently active coroutine.
*> | @return 0 on success.
*> |
*> @module ABSTRACT-HTTP-COROUTINE-YIELD
*> @details Auto-generated COBOL FFI wrapper for C symbol abstract_http_coroutine_yield.
IDENTIFICATION DIVISION.
PROGRAM-ID. ABSTRACT-HTTP-COROUTINE-YIELD.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram ABSTRACT-HTTP-COROUTINE-YIELD Invoke C symbol abstract_http_coroutine_yield.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "abstract_http_coroutine_yield"
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM ABSTRACT-HTTP-COROUTINE-YIELD.

*> | @brief Check if the coroutine has finished executing.
*> | @param[in] co The coroutine handle.
*> | @param[out] out_is_done Pointer to store 1 if finished, 0 if still active.
*> | @return Error enum.
*> |
*> @module ABSTRACT-HTTP-COROUTINE-IS-A03
*> @details Auto-generated COBOL FFI wrapper for C symbol abstract_http_coroutine_is_done.
IDENTIFICATION DIVISION.
PROGRAM-ID. ABSTRACT-HTTP-COROUTINE-IS-A03.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 USAGE BINARY-LONG SIGNED.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram ABSTRACT-HTTP-COROUTINE-IS-A03 Invoke C symbol abstract_http_coroutine_is_done.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "abstract_http_coroutine_is_done"
        USING
            BY VALUE LS-ARG-0
            BY REFERENCE LS-ARG-1
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM ABSTRACT-HTTP-COROUTINE-IS-A03.

*> | @brief Register external actor hooks.
*> | @param[in] hooks The hooks structure.
*> | @return 0 on success.
*> |
*> @module ABSTRACT-HTTP-ACTOR-SET-HOOKS
*> @details Auto-generated COBOL FFI wrapper for C symbol abstract_http_actor_set_hooks.
IDENTIFICATION DIVISION.
PROGRAM-ID. ABSTRACT-HTTP-ACTOR-SET-HOOKS.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 PIC X(56).
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram ABSTRACT-HTTP-ACTOR-SET-HOOKS Invoke C symbol abstract_http_actor_set_hooks.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "abstract_http_actor_set_hooks"
        USING
            BY REFERENCE LS-ARG-0
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM ABSTRACT-HTTP-ACTOR-SET-HOOKS.

*> | @brief Initialize a new global message bus.
*> | @param[out] bus Pointer to receive the bus handle.
*> | @return 0 on success.
*> |
*> @module ABSTRACT-HTTP-MESSAGE-BUS-INIT
*> @details Auto-generated COBOL FFI wrapper for C symbol abstract_http_message_bus_init.
IDENTIFICATION DIVISION.
PROGRAM-ID. ABSTRACT-HTTP-MESSAGE-BUS-INIT.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram ABSTRACT-HTTP-MESSAGE-BUS-INIT Invoke C symbol abstract_http_message_bus_init.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "abstract_http_message_bus_init"
        USING
            BY REFERENCE LS-ARG-0
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM ABSTRACT-HTTP-MESSAGE-BUS-INIT.

*> | @brief Free a message bus.
*> | @param[in] bus The bus handle.
*> | @return 0 on success, or an error code.
*> |
*> @module ABSTRACT-HTTP-MESSAGE-BUS-FREE
*> @details Auto-generated COBOL FFI wrapper for C symbol abstract_http_message_bus_free.
IDENTIFICATION DIVISION.
PROGRAM-ID. ABSTRACT-HTTP-MESSAGE-BUS-FREE.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram ABSTRACT-HTTP-MESSAGE-BUS-FREE Invoke C symbol abstract_http_message_bus_free.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "abstract_http_message_bus_free"
        USING
            BY VALUE LS-ARG-0
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM ABSTRACT-HTTP-MESSAGE-BUS-FREE.

*> | @brief Process all pending messages in the bus queue (run the event loop).
*> | Non-blocking if the queue is empty unless blocked explicitly by the
*> | implementation.
*> | @param[in] bus The bus handle.
*> | @param[out] out_processed Pointer to store the number of messages processed.
*> | @return Error code.
*> |
*> @module ABSTRACT-HTTP-MESSAGE-BUS-DEC
*> @details Auto-generated COBOL FFI wrapper for C symbol abstract_http_message_bus_process.
IDENTIFICATION DIVISION.
PROGRAM-ID. ABSTRACT-HTTP-MESSAGE-BUS-DEC.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 USAGE BINARY-LONG SIGNED.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram ABSTRACT-HTTP-MESSAGE-BUS-DEC Invoke C symbol abstract_http_message_bus_process.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "abstract_http_message_bus_process"
        USING
            BY VALUE LS-ARG-0
            BY REFERENCE LS-ARG-1
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM ABSTRACT-HTTP-MESSAGE-BUS-DEC.

*> | @brief Spawn a new Actor and register it to the bus.
*> | @param[in] bus The bus handle.
*> | @param[in] name The human-readable name of the actor (for debugging/routing).
*> | @param[in] handler The callback function for incoming messages.
*> | @param[in] state Arbitrary state payload attached to the actor.
*> | @param[out] actor Pointer to receive the actor handle.
*> | @return 0 on success.
*> |
*> @module ABSTRACT-HTTP-ACTOR-SPAWN
*> @details Auto-generated COBOL FFI wrapper for C symbol abstract_http_actor_spawn.
IDENTIFICATION DIVISION.
PROGRAM-ID. ABSTRACT-HTTP-ACTOR-SPAWN.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
*> @record WS-C-STR-1 Null-terminated C string buffer.
01 WS-C-STR-1 PIC X(257).
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 PIC X(256).
*> @record LS-ARG-2 FFI linkage parameter 2.
01 LS-ARG-2 USAGE PROGRAM-POINTER.
*> @record LS-ARG-3 FFI linkage parameter 3.
01 LS-ARG-3 USAGE POINTER.
*> @record LS-ARG-4 FFI linkage parameter 4.
01 LS-ARG-4 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram ABSTRACT-HTTP-ACTOR-SPAWN Invoke C symbol abstract_http_actor_spawn.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-ARG-2 Linkage argument 2.
*> @param LS-ARG-3 Linkage argument 3.
*> @param LS-ARG-4 Linkage argument 4.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-ARG-2 LS-ARG-3 LS-ARG-4 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    MOVE LOW-VALUES TO WS-C-STR-1
    STRING FUNCTION TRIM(LS-ARG-1 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-1
    END-STRING
    CALL "abstract_http_actor_spawn"
        USING
            BY VALUE LS-ARG-0
            BY REFERENCE WS-C-STR-1
            BY VALUE LS-ARG-2
            BY VALUE LS-ARG-3
            BY REFERENCE LS-ARG-4
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM ABSTRACT-HTTP-ACTOR-SPAWN.

*> | @brief Send a message directly to a target Actor asynchronously.
*> | @param[in] bus The bus handle.
*> | @param[in] msg The message structure (copied internally).
*> | @return 0 on success.
*> |
*> @module ABSTRACT-HTTP-ACTOR-SEND
*> @details Auto-generated COBOL FFI wrapper for C symbol abstract_http_actor_send.
IDENTIFICATION DIVISION.
PROGRAM-ID. ABSTRACT-HTTP-ACTOR-SEND.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 PIC X(32).
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram ABSTRACT-HTTP-ACTOR-SEND Invoke C symbol abstract_http_actor_send.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "abstract_http_actor_send"
        USING
            BY VALUE LS-ARG-0
            BY REFERENCE LS-ARG-1
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM ABSTRACT-HTTP-ACTOR-SEND.

*> | @brief Retrieve the state of an actor.
*> | @param[in] actor The actor handle.
*> | @param[out] state Pointer to receive the state.
*> | @return 0 on success.
*> |
*> @module ABSTRACT-HTTP-ACTOR-GET-STATE
*> @details Auto-generated COBOL FFI wrapper for C symbol abstract_http_actor_get_state.
IDENTIFICATION DIVISION.
PROGRAM-ID. ABSTRACT-HTTP-ACTOR-GET-STATE.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram ABSTRACT-HTTP-ACTOR-GET-STATE Invoke C symbol abstract_http_actor_get_state.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "abstract_http_actor_get_state"
        USING
            BY VALUE LS-ARG-0
            BY REFERENCE LS-ARG-1
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM ABSTRACT-HTTP-ACTOR-GET-STATE.

*> | @brief Retrieve the name of an actor.
*> | @param[in] actor The actor handle.
*> | @param[out] name Pointer to receive the name.
*> | @return 0 on success.
*> |
*> @module ABSTRACT-HTTP-ACTOR-GET-NAME
*> @details Auto-generated COBOL FFI wrapper for C symbol abstract_http_actor_get_name.
IDENTIFICATION DIVISION.
PROGRAM-ID. ABSTRACT-HTTP-ACTOR-GET-NAME.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram ABSTRACT-HTTP-ACTOR-GET-NAME Invoke C symbol abstract_http_actor_get_name.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "abstract_http_actor_get_name"
        USING
            BY VALUE LS-ARG-0
            BY REFERENCE LS-ARG-1
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM ABSTRACT-HTTP-ACTOR-GET-NAME.

*> | @brief Register external process hooks.
*> | @param[in] hooks The hooks structure (copied internally).
*> | @return 0 on success.
*> |
*> @module ABSTRACT-HTTP-PROCESS-SET-FAB
*> @details Auto-generated COBOL FFI wrapper for C symbol abstract_http_process_set_hooks.
IDENTIFICATION DIVISION.
PROGRAM-ID. ABSTRACT-HTTP-PROCESS-SET-FAB.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 PIC X(32).
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram ABSTRACT-HTTP-PROCESS-SET-FAB Invoke C symbol abstract_http_process_set_hooks.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "abstract_http_process_set_hooks"
        USING
            BY REFERENCE LS-ARG-0
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM ABSTRACT-HTTP-PROCESS-SET-FAB.

*> | @brief Initialize an IPC pipe pair.
*> | @param[out] ipc_pipe The pipe structure to populate.
*> | @return 0 on success, error code on failure.
*> |
*> @module ABSTRACT-HTTP-IPC-PIPE-INIT
*> @details Auto-generated COBOL FFI wrapper for C symbol abstract_http_ipc_pipe_init.
IDENTIFICATION DIVISION.
PROGRAM-ID. ABSTRACT-HTTP-IPC-PIPE-INIT.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 PIC X(16).
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram ABSTRACT-HTTP-IPC-PIPE-INIT Invoke C symbol abstract_http_ipc_pipe_init.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "abstract_http_ipc_pipe_init"
        USING
            BY REFERENCE LS-ARG-0
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM ABSTRACT-HTTP-IPC-PIPE-INIT.

*> | @brief Close an IPC pipe.
*> | @param[in] ipc_pipe The pipe to close.
*> | @return 0 on success, or an error code.
*> |
*> @module ABSTRACT-HTTP-IPC-PIPE-FREE
*> @details Auto-generated COBOL FFI wrapper for C symbol abstract_http_ipc_pipe_free.
IDENTIFICATION DIVISION.
PROGRAM-ID. ABSTRACT-HTTP-IPC-PIPE-FREE.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 PIC X(16).
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram ABSTRACT-HTTP-IPC-PIPE-FREE Invoke C symbol abstract_http_ipc_pipe_free.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "abstract_http_ipc_pipe_free"
        USING
            BY REFERENCE LS-ARG-0
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM ABSTRACT-HTTP-IPC-PIPE-FREE.

*> | @brief Spawn a child process.
*> | The child process will execute the current executable but with a specific
*> | internal argument flag that routes it to the worker main.
*> |
*> | @param[out] proc Pointer to receive the allocated process handle.
*> | @param[out] parent_to_child The pipe for parent -> child communication.
*> | @param[out] child_to_parent The pipe for child -> parent communication.
*> | @return 0 on success, error code on failure.
*> |
*> @module ABSTRACT-HTTP-PROCESS-SPAWN
*> @details Auto-generated COBOL FFI wrapper for C symbol abstract_http_process_spawn.
IDENTIFICATION DIVISION.
PROGRAM-ID. ABSTRACT-HTTP-PROCESS-SPAWN.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 PIC X(16).
*> @record LS-ARG-2 FFI linkage parameter 2.
01 LS-ARG-2 PIC X(16).
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram ABSTRACT-HTTP-PROCESS-SPAWN Invoke C symbol abstract_http_process_spawn.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-ARG-2 Linkage argument 2.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-ARG-2 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "abstract_http_process_spawn"
        USING
            BY REFERENCE LS-ARG-0
            BY REFERENCE LS-ARG-1
            BY REFERENCE LS-ARG-2
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM ABSTRACT-HTTP-PROCESS-SPAWN.

*> | @brief Wait for a process to exit and free its handle.
*> | @param[in] proc The process handle.
*> | @param[out] exit_code Pointer to store the exit code (optional).
*> | @return 0 on success.
*> |
*> @module ABSTRACT-HTTP-PROCESS-WAIT-67A
*> @details Auto-generated COBOL FFI wrapper for C symbol abstract_http_process_wait_and_free.
IDENTIFICATION DIVISION.
PROGRAM-ID. ABSTRACT-HTTP-PROCESS-WAIT-67A.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 USAGE BINARY-LONG SIGNED.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram ABSTRACT-HTTP-PROCESS-WAIT-67A Invoke C symbol abstract_http_process_wait_and_free.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "abstract_http_process_wait_and_free"
        USING
            BY VALUE LS-ARG-0
            BY REFERENCE LS-ARG-1
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM ABSTRACT-HTTP-PROCESS-WAIT-67A.

*> | @brief Serialize an HttpRequest into a buffer.
*> | @param[in] req The request.
*> | @param[out] out_buf Pointer to receive the allocated buffer.
*> | @param[out] out_len Length of the buffer.
*> | @return 0 on success.
*> |
*> @module ABSTRACT-HTTP-IPC-SERIALIZ-600
*> @details Auto-generated COBOL FFI wrapper for C symbol abstract_http_ipc_serialize_request.
IDENTIFICATION DIVISION.
PROGRAM-ID. ABSTRACT-HTTP-IPC-SERIALIZ-600.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 PIC X(160).
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 USAGE POINTER.
*> @record LS-ARG-2 FFI linkage parameter 2.
01 LS-ARG-2 USAGE BINARY-DOUBLE UNSIGNED.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram ABSTRACT-HTTP-IPC-SERIALIZ-600 Invoke C symbol abstract_http_ipc_serialize_request.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-ARG-2 Linkage argument 2.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-ARG-2 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "abstract_http_ipc_serialize_request"
        USING
            BY REFERENCE LS-ARG-0
            BY REFERENCE LS-ARG-1
            BY REFERENCE LS-ARG-2
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM ABSTRACT-HTTP-IPC-SERIALIZ-600.

*> | @brief Deserialize a buffer into an HttpRequest.
*> | @param[in] buf The buffer.
*> | @param[in] len Length of the buffer.
*> | @param[out] req The request to populate.
*> | @return 0 on success.
*> |
*> @module ABSTRACT-HTTP-IPC-DESERIAL-96C
*> @details Auto-generated COBOL FFI wrapper for C symbol abstract_http_ipc_deserialize_request.
IDENTIFICATION DIVISION.
PROGRAM-ID. ABSTRACT-HTTP-IPC-DESERIAL-96C.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
*> @record WS-C-STR-0 Null-terminated C string buffer.
01 WS-C-STR-0 PIC X(257).
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 PIC X(256).
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 USAGE BINARY-DOUBLE UNSIGNED.
*> @record LS-ARG-2 FFI linkage parameter 2.
01 LS-ARG-2 PIC X(160).
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram ABSTRACT-HTTP-IPC-DESERIAL-96C Invoke C symbol abstract_http_ipc_deserialize_request.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-ARG-2 Linkage argument 2.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-ARG-2 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    MOVE LOW-VALUES TO WS-C-STR-0
    STRING FUNCTION TRIM(LS-ARG-0 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-0
    END-STRING
    CALL "abstract_http_ipc_deserialize_request"
        USING
            BY REFERENCE WS-C-STR-0
            BY VALUE LS-ARG-1
            BY REFERENCE LS-ARG-2
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM ABSTRACT-HTTP-IPC-DESERIAL-96C.

*> | @brief Serialize an HttpResponse into a buffer.
*> | @param[in] res The response.
*> | @param[out] out_buf Pointer to receive the allocated buffer.
*> | @param[out] out_len Length of the buffer.
*> | @return 0 on success.
*> |
*> @module ABSTRACT-HTTP-IPC-SERIALIZ-474
*> @details Auto-generated COBOL FFI wrapper for C symbol abstract_http_ipc_serialize_response.
IDENTIFICATION DIVISION.
PROGRAM-ID. ABSTRACT-HTTP-IPC-SERIALIZ-474.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 PIC X(48).
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 USAGE POINTER.
*> @record LS-ARG-2 FFI linkage parameter 2.
01 LS-ARG-2 USAGE BINARY-DOUBLE UNSIGNED.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram ABSTRACT-HTTP-IPC-SERIALIZ-474 Invoke C symbol abstract_http_ipc_serialize_response.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-ARG-2 Linkage argument 2.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-ARG-2 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "abstract_http_ipc_serialize_response"
        USING
            BY REFERENCE LS-ARG-0
            BY REFERENCE LS-ARG-1
            BY REFERENCE LS-ARG-2
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM ABSTRACT-HTTP-IPC-SERIALIZ-474.

*> | @brief Deserialize a buffer into an HttpResponse.
*> | @param[in] buf The buffer.
*> | @param[in] len Length of the buffer.
*> | @param[out] res The response to populate.
*> | @return 0 on success.
*> |
*> @module ABSTRACT-HTTP-IPC-DESERIAL-133
*> @details Auto-generated COBOL FFI wrapper for C symbol abstract_http_ipc_deserialize_response.
IDENTIFICATION DIVISION.
PROGRAM-ID. ABSTRACT-HTTP-IPC-DESERIAL-133.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
*> @record WS-C-STR-0 Null-terminated C string buffer.
01 WS-C-STR-0 PIC X(257).
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 PIC X(256).
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 USAGE BINARY-DOUBLE UNSIGNED.
*> @record LS-ARG-2 FFI linkage parameter 2.
01 LS-ARG-2 PIC X(48).
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram ABSTRACT-HTTP-IPC-DESERIAL-133 Invoke C symbol abstract_http_ipc_deserialize_response.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-ARG-2 Linkage argument 2.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-ARG-2 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    MOVE LOW-VALUES TO WS-C-STR-0
    STRING FUNCTION TRIM(LS-ARG-0 TRAILING) DELIMITED BY SIZE
           X"00" DELIMITED BY SIZE
           INTO WS-C-STR-0
    END-STRING
    CALL "abstract_http_ipc_deserialize_response"
        USING
            BY REFERENCE WS-C-STR-0
            BY VALUE LS-ARG-1
            BY REFERENCE LS-ARG-2
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM ABSTRACT-HTTP-IPC-DESERIAL-133.

*> | @brief Write data to an IPC pipe endpoint securely.
*> | @param handle The handle parameter.
*> | @param data The data parameter.
*> | @param len The len parameter.
*> | @return 0 on success, or an error code.
*> |
*> @module ABSTRACT-HTTP-IPC-WRITE
*> @details Auto-generated COBOL FFI wrapper for C symbol abstract_http_ipc_write.
IDENTIFICATION DIVISION.
PROGRAM-ID. ABSTRACT-HTTP-IPC-WRITE.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 USAGE POINTER.
*> @record LS-ARG-2 FFI linkage parameter 2.
01 LS-ARG-2 USAGE BINARY-DOUBLE UNSIGNED.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram ABSTRACT-HTTP-IPC-WRITE Invoke C symbol abstract_http_ipc_write.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-ARG-2 Linkage argument 2.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-ARG-2 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "abstract_http_ipc_write"
        USING
            BY VALUE LS-ARG-0
            BY VALUE LS-ARG-1
            BY VALUE LS-ARG-2
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM ABSTRACT-HTTP-IPC-WRITE.

*> | @brief Read data from an IPC pipe endpoint securely.
*> | @param handle The handle parameter.
*> | @param data The data parameter.
*> | @param len The len parameter.
*> | @return 0 on success, or an error code.
*> |
*> @module ABSTRACT-HTTP-IPC-READ
*> @details Auto-generated COBOL FFI wrapper for C symbol abstract_http_ipc_read.
IDENTIFICATION DIVISION.
PROGRAM-ID. ABSTRACT-HTTP-IPC-READ.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 USAGE POINTER.
*> @record LS-ARG-2 FFI linkage parameter 2.
01 LS-ARG-2 USAGE BINARY-DOUBLE UNSIGNED.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram ABSTRACT-HTTP-IPC-READ Invoke C symbol abstract_http_ipc_read.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-ARG-2 Linkage argument 2.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-ARG-2 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "abstract_http_ipc_read"
        USING
            BY VALUE LS-ARG-0
            BY VALUE LS-ARG-1
            BY VALUE LS-ARG-2
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM ABSTRACT-HTTP-IPC-READ.

*> | @brief Initialize the global transport layer.
*> | @return 0 on success, error code on failure.
*> |
*> @module TRANSPORT-GLOBAL-INIT
*> @details Auto-generated COBOL FFI wrapper for C symbol transport_global_init.
IDENTIFICATION DIVISION.
PROGRAM-ID. TRANSPORT-GLOBAL-INIT.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram TRANSPORT-GLOBAL-INIT Invoke C symbol transport_global_init.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "transport_global_init"
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM TRANSPORT-GLOBAL-INIT.

*> | @brief Clean up the global transport layer.
*> | @return 0 on success.
*> |
*> @module TRANSPORT-GLOBAL-CLEANUP
*> @details Auto-generated COBOL FFI wrapper for C symbol transport_global_cleanup.
IDENTIFICATION DIVISION.
PROGRAM-ID. TRANSPORT-GLOBAL-CLEANUP.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram TRANSPORT-GLOBAL-CLEANUP Invoke C symbol transport_global_cleanup.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "transport_global_cleanup"
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM TRANSPORT-GLOBAL-CLEANUP.

*> | @brief Initialize a new HTTP client transport.
*> | @param[in,out] client The HTTP client to initialize.
*> | @return 0 on success, error code on failure.
*> |
*> @module TRANSPORT-FACTORY-INIT-CLIENT
*> @details Auto-generated COBOL FFI wrapper for C symbol transport_factory_init_client.
IDENTIFICATION DIVISION.
PROGRAM-ID. TRANSPORT-FACTORY-INIT-CLIENT.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 PIC X(272).
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram TRANSPORT-FACTORY-INIT-CLIENT Invoke C symbol transport_factory_init_client.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "transport_factory_init_client"
        USING
            BY REFERENCE LS-ARG-0
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM TRANSPORT-FACTORY-INIT-CLIENT.

*> | @brief Clean up an HTTP client transport.
*> | @param[in] client The HTTP client to clean up.
*> | @return 0 on success.
*> |
*> @module TRANSPORT-FACTORY-CLEANUP-8CF
*> @details Auto-generated COBOL FFI wrapper for C symbol transport_factory_cleanup_client.
IDENTIFICATION DIVISION.
PROGRAM-ID. TRANSPORT-FACTORY-CLEANUP-8CF.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 PIC X(272).
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram TRANSPORT-FACTORY-CLEANUP-8CF Invoke C symbol transport_factory_cleanup_client.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "transport_factory_cleanup_client"
        USING
            BY REFERENCE LS-ARG-0
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM TRANSPORT-FACTORY-CLEANUP-8CF.

*> | @brief Initialize the global raw socket environment.
*> | @return 0 on success.
*> |
*> @module HTTP-RAW-GLOBAL-INIT
*> @details Auto-generated COBOL FFI wrapper for C symbol http_raw_global_init.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-RAW-GLOBAL-INIT.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-RAW-GLOBAL-INIT Invoke C symbol http_raw_global_init.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "http_raw_global_init"
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-RAW-GLOBAL-INIT.

*> | @brief Cleanup the global raw socket environment.
*> | @return 0 on success.
*> |
*> @module HTTP-RAW-GLOBAL-CLEANUP
*> @details Auto-generated COBOL FFI wrapper for C symbol http_raw_global_cleanup.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-RAW-GLOBAL-CLEANUP.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-RAW-GLOBAL-CLEANUP Invoke C symbol http_raw_global_cleanup.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "http_raw_global_cleanup"
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-RAW-GLOBAL-CLEANUP.

*> | @brief Initialize a new raw socket transport context.
*> | @param ctx Pointer to the newly allocated context.
*> | @return 0 on success.
*> |
*> @module HTTP-RAW-CONTEXT-INIT
*> @details Auto-generated COBOL FFI wrapper for C symbol http_raw_context_init.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-RAW-CONTEXT-INIT.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-RAW-CONTEXT-INIT Invoke C symbol http_raw_context_init.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "http_raw_context_init"
        USING
            BY REFERENCE LS-ARG-0
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-RAW-CONTEXT-INIT.

*> | @brief Free a raw socket transport context.
*> | @param ctx Context to free.
*> | @return 0 on success.
*> |
*> @module HTTP-RAW-CONTEXT-FREE
*> @details Auto-generated COBOL FFI wrapper for C symbol http_raw_context_free.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-RAW-CONTEXT-FREE.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-RAW-CONTEXT-FREE Invoke C symbol http_raw_context_free.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "http_raw_context_free"
        USING
            BY VALUE LS-ARG-0
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-RAW-CONTEXT-FREE.

*> | @brief Apply configuration to a raw socket transport context.
*> | @param ctx Transport context.
*> | @param config Configuration to apply.
*> | @return 0 on success.
*> |
*> @module HTTP-RAW-CONFIG-APPLY
*> @details Auto-generated COBOL FFI wrapper for C symbol http_raw_config_apply.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-RAW-CONFIG-APPLY.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 PIC X(208).
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-RAW-CONFIG-APPLY Invoke C symbol http_raw_config_apply.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "http_raw_config_apply"
        USING
            BY VALUE LS-ARG-0
            BY REFERENCE LS-ARG-1
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-RAW-CONFIG-APPLY.

*> | @brief Register or clear custom TLS hooks on a raw socket transport context.
*> | @param ctx Transport context.
*> | @param hooks Optional custom TLS hooks to copy, or NULL to use native
*> | OS/crypto TLS.
*> | @return 0 on success, or C_ABSTRACT_HTTP_ERR_INVAL if @p ctx or required hook
*> | pointers are invalid.
*> |
*> @module HTTP-RAW-SET-TLS-HOOKS
*> @details Auto-generated COBOL FFI wrapper for C symbol http_raw_set_tls_hooks.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-RAW-SET-TLS-HOOKS.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 PIC X(48).
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-RAW-SET-TLS-HOOKS Invoke C symbol http_raw_set_tls_hooks.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "http_raw_set_tls_hooks"
        USING
            BY VALUE LS-ARG-0
            BY REFERENCE LS-ARG-1
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-RAW-SET-TLS-HOOKS.

*> | @brief Send an HTTP request synchronously using raw sockets.
*> | @param ctx Transport context.
*> | @param req Request to send.
*> | @param res Response to return.
*> | @return 0 on success.
*> |
*> @module HTTP-RAW-SEND
*> @details Auto-generated COBOL FFI wrapper for C symbol http_raw_send.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-RAW-SEND.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 PIC X(160).
*> @record LS-ARG-2 FFI linkage parameter 2.
01 LS-ARG-2 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-RAW-SEND Invoke C symbol http_raw_send.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-ARG-2 Linkage argument 2.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-ARG-2 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "http_raw_send"
        USING
            BY VALUE LS-ARG-0
            BY REFERENCE LS-ARG-1
            BY REFERENCE LS-ARG-2
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-RAW-SEND.

*> | @brief Send multiple HTTP requests asynchronously using raw sockets.
*> | @param ctx Transport context.
*> | @param loop Event loop.
*> | @param reqs Multiple requests to send.
*> | @param future Futures to return.
*> | @return 0 on success.
*> |
*> @module HTTP-RAW-SEND-MULTI
*> @details Auto-generated COBOL FFI wrapper for C symbol http_raw_send_multi.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-RAW-SEND-MULTI.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 USAGE POINTER.
*> @record LS-ARG-2 FFI linkage parameter 2.
01 LS-ARG-2 PIC X(24).
*> @record LS-ARG-3 FFI linkage parameter 3.
01 LS-ARG-3 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-RAW-SEND-MULTI Invoke C symbol http_raw_send_multi.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-ARG-2 Linkage argument 2.
*> @param LS-ARG-3 Linkage argument 3.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-ARG-2 LS-ARG-3 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "http_raw_send_multi"
        USING
            BY VALUE LS-ARG-0
            BY VALUE LS-ARG-1
            BY REFERENCE LS-ARG-2
            BY REFERENCE LS-ARG-3
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-RAW-SEND-MULTI.

*> | @brief Initialize a WebSocket request.
*> |
*> | @param req The HTTP request to initialize.
*> | @param config Optional WebSocket configuration.
*> | @return 0 on success, or a negative error code.
*> |
*> @module C-ABSTRACT-HTTP-WS-INIT
*> @details Auto-generated COBOL FFI wrapper for C symbol c_abstract_http_ws_init.
IDENTIFICATION DIVISION.
PROGRAM-ID. C-ABSTRACT-HTTP-WS-INIT.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 PIC X(24).
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram C-ABSTRACT-HTTP-WS-INIT Invoke C symbol c_abstract_http_ws_init.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "c_abstract_http_ws_init"
        USING
            BY VALUE LS-ARG-0
            BY REFERENCE LS-ARG-1
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM C-ABSTRACT-HTTP-WS-INIT.

*> | @brief Run a blocking loop to read WebSocket frames for the given connection.
*> | @param client The HTTP client.
*> | @param req The connected request.
*> | @param on_msg The callback to trigger on messages.
*> | @param on_err The callback to trigger on errors.
*> | @param on_close The callback to trigger when the stream closes.
*> | @param user_data Opaque pointer to pass to the callbacks.
*> | @param exit_flag Optional volatile int pointer. Loop exits cleanly when
*> | *exit_flag != 0.
*> | @return 0 on clean exit, negative error code on failure.
*> |
*> @module C-ABSTRACT-HTTP-WS-SYNC-RE-35A
*> @details Auto-generated COBOL FFI wrapper for C symbol c_abstract_http_ws_sync_read_loop.
IDENTIFICATION DIVISION.
PROGRAM-ID. C-ABSTRACT-HTTP-WS-SYNC-RE-35A.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 USAGE POINTER.
*> @record LS-ARG-2 FFI linkage parameter 2.
01 LS-ARG-2 USAGE PROGRAM-POINTER.
*> @record LS-ARG-3 FFI linkage parameter 3.
01 LS-ARG-3 USAGE PROGRAM-POINTER.
*> @record LS-ARG-4 FFI linkage parameter 4.
01 LS-ARG-4 USAGE PROGRAM-POINTER.
*> @record LS-ARG-5 FFI linkage parameter 5.
01 LS-ARG-5 USAGE POINTER.
*> @record LS-ARG-6 FFI linkage parameter 6.
01 LS-ARG-6 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram C-ABSTRACT-HTTP-WS-SYNC-RE-35A Invoke C symbol c_abstract_http_ws_sync_read_loop.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-ARG-2 Linkage argument 2.
*> @param LS-ARG-3 Linkage argument 3.
*> @param LS-ARG-4 Linkage argument 4.
*> @param LS-ARG-5 Linkage argument 5.
*> @param LS-ARG-6 Linkage argument 6.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-ARG-2 LS-ARG-3 LS-ARG-4 LS-ARG-5 LS-ARG-6 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "c_abstract_http_ws_sync_read_loop"
        USING
            BY VALUE LS-ARG-0
            BY VALUE LS-ARG-1
            BY VALUE LS-ARG-2
            BY VALUE LS-ARG-3
            BY VALUE LS-ARG-4
            BY VALUE LS-ARG-5
            BY VALUE LS-ARG-6
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM C-ABSTRACT-HTTP-WS-SYNC-RE-35A.

*> | @brief Perform an HTTP/1.1 `101 Switching Protocols` WebSocket handshake,
*> | detach persistent ownership of the upgraded non-blocking socket, and
*> | register full-duplex frame read/write handlers on `client->loop`.
*> | @param client The HTTP client with an initialized `ModalityEventLoop`.
*> | @param req The WebSocket request (`ws://` or `http://` URL).
*> | @param on_msg Callback invoked on incoming WebSocket messages/control frames.
*> | @param on_err Callback invoked on framing or socket errors.
*> | @param on_close Callback invoked when the WebSocket connection closes.
*> | @param user_data Opaque pointer passed to callbacks.
*> | @return C_ABSTRACT_HTTP_SUCCESS on upgrade and registration, or error enum.
*> |
*> @module C-ABSTRACT-HTTP-WS-ASYNC-C-95A
*> @details Auto-generated COBOL FFI wrapper for C symbol c_abstract_http_ws_async_connect.
IDENTIFICATION DIVISION.
PROGRAM-ID. C-ABSTRACT-HTTP-WS-ASYNC-C-95A.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 USAGE POINTER.
*> @record LS-ARG-2 FFI linkage parameter 2.
01 LS-ARG-2 USAGE PROGRAM-POINTER.
*> @record LS-ARG-3 FFI linkage parameter 3.
01 LS-ARG-3 USAGE PROGRAM-POINTER.
*> @record LS-ARG-4 FFI linkage parameter 4.
01 LS-ARG-4 USAGE PROGRAM-POINTER.
*> @record LS-ARG-5 FFI linkage parameter 5.
01 LS-ARG-5 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram C-ABSTRACT-HTTP-WS-ASYNC-C-95A Invoke C symbol c_abstract_http_ws_async_connect.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-ARG-2 Linkage argument 2.
*> @param LS-ARG-3 Linkage argument 3.
*> @param LS-ARG-4 Linkage argument 4.
*> @param LS-ARG-5 Linkage argument 5.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-ARG-2 LS-ARG-3 LS-ARG-4 LS-ARG-5 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "c_abstract_http_ws_async_connect"
        USING
            BY VALUE LS-ARG-0
            BY VALUE LS-ARG-1
            BY VALUE LS-ARG-2
            BY VALUE LS-ARG-3
            BY VALUE LS-ARG-4
            BY VALUE LS-ARG-5
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM C-ABSTRACT-HTTP-WS-ASYNC-C-95A.

*> | @brief Register a WebSocket connection with the underlying transport's
*> | asynchronous event loop (or thread pool fallback).
*> | @param client The HTTP client.
*> | @param req The connected request.
*> | @param on_msg The callback to trigger on messages.
*> | @param on_err The callback to trigger on errors.
*> | @param on_close The callback to trigger when the stream closes.
*> | @param user_data Opaque pointer to pass to the callbacks.
*> | @return 0 on success, negative error code on failure.
*> |
*> @module C-ABSTRACT-HTTP-WS-ASYNC-R-CDE
*> @details Auto-generated COBOL FFI wrapper for C symbol c_abstract_http_ws_async_register.
IDENTIFICATION DIVISION.
PROGRAM-ID. C-ABSTRACT-HTTP-WS-ASYNC-R-CDE.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 USAGE POINTER.
*> @record LS-ARG-2 FFI linkage parameter 2.
01 LS-ARG-2 USAGE PROGRAM-POINTER.
*> @record LS-ARG-3 FFI linkage parameter 3.
01 LS-ARG-3 USAGE PROGRAM-POINTER.
*> @record LS-ARG-4 FFI linkage parameter 4.
01 LS-ARG-4 USAGE PROGRAM-POINTER.
*> @record LS-ARG-5 FFI linkage parameter 5.
01 LS-ARG-5 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram C-ABSTRACT-HTTP-WS-ASYNC-R-CDE Invoke C symbol c_abstract_http_ws_async_register.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-ARG-2 Linkage argument 2.
*> @param LS-ARG-3 Linkage argument 3.
*> @param LS-ARG-4 Linkage argument 4.
*> @param LS-ARG-5 Linkage argument 5.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-ARG-2 LS-ARG-3 LS-ARG-4 LS-ARG-5 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "c_abstract_http_ws_async_register"
        USING
            BY VALUE LS-ARG-0
            BY VALUE LS-ARG-1
            BY VALUE LS-ARG-2
            BY VALUE LS-ARG-3
            BY VALUE LS-ARG-4
            BY VALUE LS-ARG-5
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM C-ABSTRACT-HTTP-WS-ASYNC-R-CDE.

*> | @brief Queue a WebSocket frame to be sent asynchronously or from a thread
*> | pool.
*> |
*> | @param req The HTTP request (acting as the connection handle).
*> | @param opcode The WebSocket opcode to send.
*> | @param payload The payload data to send.
*> | @param len The length of the payload data.
*> | @return 0 on success, or a negative error code.
*> |
*> @module C-ABSTRACT-HTTP-WS-SEND-ASYNC
*> @details Auto-generated COBOL FFI wrapper for C symbol c_abstract_http_ws_send_async.
IDENTIFICATION DIVISION.
PROGRAM-ID. C-ABSTRACT-HTTP-WS-SEND-ASYNC.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 USAGE BINARY-LONG SIGNED.
*> @record LS-ARG-2 FFI linkage parameter 2.
01 LS-ARG-2 USAGE BINARY-CHAR UNSIGNED.
*> @record LS-ARG-3 FFI linkage parameter 3.
01 LS-ARG-3 USAGE BINARY-DOUBLE UNSIGNED.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram C-ABSTRACT-HTTP-WS-SEND-ASYNC Invoke C symbol c_abstract_http_ws_send_async.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-ARG-2 Linkage argument 2.
*> @param LS-ARG-3 Linkage argument 3.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-ARG-2 LS-ARG-3 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "c_abstract_http_ws_send_async"
        USING
            BY VALUE LS-ARG-0
            BY VALUE LS-ARG-1
            BY REFERENCE LS-ARG-2
            BY VALUE LS-ARG-3
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM C-ABSTRACT-HTTP-WS-SEND-ASYNC.

*> | @brief Send a WebSocket frame.
*> |
*> | @param req The HTTP request (acting as the connection handle).
*> | @param opcode The WebSocket opcode to send.
*> | @param payload The payload data to send.
*> | @param len The length of the payload data.
*> | @return 0 on success, or a negative error code.
*> |
*> @module C-ABSTRACT-HTTP-WS-SEND
*> @details Auto-generated COBOL FFI wrapper for C symbol c_abstract_http_ws_send.
IDENTIFICATION DIVISION.
PROGRAM-ID. C-ABSTRACT-HTTP-WS-SEND.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 USAGE BINARY-LONG SIGNED.
*> @record LS-ARG-2 FFI linkage parameter 2.
01 LS-ARG-2 USAGE BINARY-CHAR UNSIGNED.
*> @record LS-ARG-3 FFI linkage parameter 3.
01 LS-ARG-3 USAGE BINARY-DOUBLE UNSIGNED.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram C-ABSTRACT-HTTP-WS-SEND Invoke C symbol c_abstract_http_ws_send.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-ARG-2 Linkage argument 2.
*> @param LS-ARG-3 Linkage argument 3.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-ARG-2 LS-ARG-3 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "c_abstract_http_ws_send"
        USING
            BY VALUE LS-ARG-0
            BY VALUE LS-ARG-1
            BY REFERENCE LS-ARG-2
            BY VALUE LS-ARG-3
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM C-ABSTRACT-HTTP-WS-SEND.

*> | @brief Close a WebSocket connection.
*> |
*> | @param req The HTTP request (acting as the connection handle).
*> | @param status_code The closure status code (e.g., 1000 for normal closure).
*> | @return 0 on success, or a negative error code.
*> |
*> @module C-ABSTRACT-HTTP-WS-CLOSE
*> @details Auto-generated COBOL FFI wrapper for C symbol c_abstract_http_ws_close.
IDENTIFICATION DIVISION.
PROGRAM-ID. C-ABSTRACT-HTTP-WS-CLOSE.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 USAGE BINARY-LONG SIGNED.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram C-ABSTRACT-HTTP-WS-CLOSE Invoke C symbol c_abstract_http_ws_close.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "c_abstract_http_ws_close"
        USING
            BY VALUE LS-ARG-0
            BY VALUE LS-ARG-1
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM C-ABSTRACT-HTTP-WS-CLOSE.

*> | @brief Register or clear custom TLS hooks on a WebSocket request for `wss://`
*> | connections.
*> |
*> | When @p hooks is NULL, `wss://` connections fall back to the library's
*> | default TLS provider (`c_abstract_http_get_default_tls_hooks`).
*> |
*> | @param req The HTTP request acting as the WebSocket handle.
*> | @param hooks Optional TLS hook table to copy, or NULL to clear custom hooks.
*> | @return C_ABSTRACT_HTTP_SUCCESS on success, or C_ABSTRACT_HTTP_ERR_INVAL /
*> | C_ABSTRACT_HTTP_ERR_NOMEM on failure.
*> |
*> @module C-ABSTRACT-HTTP-WS-SET-TLS-BD3
*> @details Auto-generated COBOL FFI wrapper for C symbol c_abstract_http_ws_set_tls_hooks.
IDENTIFICATION DIVISION.
PROGRAM-ID. C-ABSTRACT-HTTP-WS-SET-TLS-BD3.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 PIC X(48).
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram C-ABSTRACT-HTTP-WS-SET-TLS-BD3 Invoke C symbol c_abstract_http_ws_set_tls_hooks.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "c_abstract_http_ws_set_tls_hooks"
        USING
            BY VALUE LS-ARG-0
            BY REFERENCE LS-ARG-1
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM C-ABSTRACT-HTTP-WS-SET-TLS-BD3.

*> | @brief Free WebSocket stream resources attached to an HTTP request.
*> |
*> | @param req The HTTP request containing WebSocket context to free.
*> | @return C_ABSTRACT_HTTP_SUCCESS on success, or an error code.
*> |
*> @module C-ABSTRACT-HTTP-WS-FREE
*> @details Auto-generated COBOL FFI wrapper for C symbol c_abstract_http_ws_free.
IDENTIFICATION DIVISION.
PROGRAM-ID. C-ABSTRACT-HTTP-WS-FREE.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram C-ABSTRACT-HTTP-WS-FREE Invoke C symbol c_abstract_http_ws_free.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "c_abstract_http_ws_free"
        USING
            BY VALUE LS-ARG-0
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM C-ABSTRACT-HTTP-WS-FREE.

*> | @brief Initialize an SSE stream request.
*> |
*> | @param req The HTTP request to initialize.
*> | @param config Optional SSE configuration.
*> | @return 0 on success, or a negative error code.
*> |
*> @module C-ABSTRACT-HTTP-SSE-INIT
*> @details Auto-generated COBOL FFI wrapper for C symbol c_abstract_http_sse_init.
IDENTIFICATION DIVISION.
PROGRAM-ID. C-ABSTRACT-HTTP-SSE-INIT.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 PIC X(16).
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram C-ABSTRACT-HTTP-SSE-INIT Invoke C symbol c_abstract_http_sse_init.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "c_abstract_http_sse_init"
        USING
            BY VALUE LS-ARG-0
            BY REFERENCE LS-ARG-1
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM C-ABSTRACT-HTTP-SSE-INIT.

*> | @brief Run a blocking loop to read SSE events for the given connection.
*> | @param client The HTTP client.
*> | @param req The connected request.
*> | @param on_evt The callback to trigger on events.
*> | @param on_err The callback to trigger on errors.
*> | @param on_close The callback to trigger when the stream closes permanently.
*> | @param user_data Opaque pointer to pass to the callbacks.
*> | @param exit_flag Optional volatile int pointer. Loop exits cleanly when
*> | *exit_flag != 0.
*> | @return 0 on clean exit, negative error code on failure.
*> |
*> @module C-ABSTRACT-HTTP-SSE-SYNC-R-4C2
*> @details Auto-generated COBOL FFI wrapper for C symbol c_abstract_http_sse_sync_read_loop.
IDENTIFICATION DIVISION.
PROGRAM-ID. C-ABSTRACT-HTTP-SSE-SYNC-R-4C2.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 USAGE POINTER.
*> @record LS-ARG-2 FFI linkage parameter 2.
01 LS-ARG-2 USAGE PROGRAM-POINTER.
*> @record LS-ARG-3 FFI linkage parameter 3.
01 LS-ARG-3 USAGE PROGRAM-POINTER.
*> @record LS-ARG-4 FFI linkage parameter 4.
01 LS-ARG-4 USAGE PROGRAM-POINTER.
*> @record LS-ARG-5 FFI linkage parameter 5.
01 LS-ARG-5 USAGE POINTER.
*> @record LS-ARG-6 FFI linkage parameter 6.
01 LS-ARG-6 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram C-ABSTRACT-HTTP-SSE-SYNC-R-4C2 Invoke C symbol c_abstract_http_sse_sync_read_loop.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-ARG-2 Linkage argument 2.
*> @param LS-ARG-3 Linkage argument 3.
*> @param LS-ARG-4 Linkage argument 4.
*> @param LS-ARG-5 Linkage argument 5.
*> @param LS-ARG-6 Linkage argument 6.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-ARG-2 LS-ARG-3 LS-ARG-4 LS-ARG-5 LS-ARG-6 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "c_abstract_http_sse_sync_read_loop"
        USING
            BY VALUE LS-ARG-0
            BY VALUE LS-ARG-1
            BY VALUE LS-ARG-2
            BY VALUE LS-ARG-3
            BY VALUE LS-ARG-4
            BY VALUE LS-ARG-5
            BY VALUE LS-ARG-6
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM C-ABSTRACT-HTTP-SSE-SYNC-R-4C2.

*> | @brief Register an SSE connection with the underlying transport's
*> | asynchronous event loop.
*> | @param client The HTTP client.
*> | @param req The connected request.
*> | @param on_evt The callback to trigger on events.
*> | @param on_err The callback to trigger on errors.
*> | @param on_close The callback to trigger when the stream closes permanently.
*> | @param user_data Opaque pointer to pass to the callbacks.
*> | @return 0 on success, negative error code on failure.
*> |
*> @module C-ABSTRACT-HTTP-SSE-ASYNC-476
*> @details Auto-generated COBOL FFI wrapper for C symbol c_abstract_http_sse_async_register.
IDENTIFICATION DIVISION.
PROGRAM-ID. C-ABSTRACT-HTTP-SSE-ASYNC-476.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 USAGE POINTER.
*> @record LS-ARG-2 FFI linkage parameter 2.
01 LS-ARG-2 USAGE PROGRAM-POINTER.
*> @record LS-ARG-3 FFI linkage parameter 3.
01 LS-ARG-3 USAGE PROGRAM-POINTER.
*> @record LS-ARG-4 FFI linkage parameter 4.
01 LS-ARG-4 USAGE PROGRAM-POINTER.
*> @record LS-ARG-5 FFI linkage parameter 5.
01 LS-ARG-5 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram C-ABSTRACT-HTTP-SSE-ASYNC-476 Invoke C symbol c_abstract_http_sse_async_register.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-ARG-2 Linkage argument 2.
*> @param LS-ARG-3 Linkage argument 3.
*> @param LS-ARG-4 Linkage argument 4.
*> @param LS-ARG-5 Linkage argument 5.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-ARG-2 LS-ARG-3 LS-ARG-4 LS-ARG-5 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "c_abstract_http_sse_async_register"
        USING
            BY VALUE LS-ARG-0
            BY VALUE LS-ARG-1
            BY VALUE LS-ARG-2
            BY VALUE LS-ARG-3
            BY VALUE LS-ARG-4
            BY VALUE LS-ARG-5
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM C-ABSTRACT-HTTP-SSE-ASYNC-476.

*> | @brief Clean up internal SSE resources attached to an HttpRequest.
*> |
*> | @param req The HTTP request containing the SSE context.
*> | @return C_ABSTRACT_HTTP_SUCCESS on success, or an error code.
*> |
*> @module C-ABSTRACT-HTTP-SSE-FREE
*> @details Auto-generated COBOL FFI wrapper for C symbol c_abstract_http_sse_free.
IDENTIFICATION DIVISION.
PROGRAM-ID. C-ABSTRACT-HTTP-SSE-FREE.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram C-ABSTRACT-HTTP-SSE-FREE Invoke C symbol c_abstract_http_sse_free.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "c_abstract_http_sse_free"
        USING
            BY VALUE LS-ARG-0
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM C-ABSTRACT-HTTP-SSE-FREE.

*> | @brief Initialize global Apple networking environment.
*> | @return 0 on success.
*> |
*> @module HTTP-APPLE-GLOBAL-INIT
*> @details Auto-generated COBOL FFI wrapper for C symbol http_apple_global_init.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-APPLE-GLOBAL-INIT.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-APPLE-GLOBAL-INIT Invoke C symbol http_apple_global_init.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "http_apple_global_init"
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-APPLE-GLOBAL-INIT.

*> | @brief Cleanup global Apple networking environment.
*> | @return 0 on success.
*> |
*> @module HTTP-APPLE-GLOBAL-CLEANUP
*> @details Auto-generated COBOL FFI wrapper for C symbol http_apple_global_cleanup.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-APPLE-GLOBAL-CLEANUP.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-APPLE-GLOBAL-CLEANUP Invoke C symbol http_apple_global_cleanup.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "http_apple_global_cleanup"
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-APPLE-GLOBAL-CLEANUP.

*> | @brief Create a new Apple-backed transport context.
*> |
*> | @param[out] ctx Double pointer to receive the allocated context.
*> | @return 0 on success.
*> |
*> @module HTTP-APPLE-CONTEXT-INIT
*> @details Auto-generated COBOL FFI wrapper for C symbol http_apple_context_init.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-APPLE-CONTEXT-INIT.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-APPLE-CONTEXT-INIT Invoke C symbol http_apple_context_init.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "http_apple_context_init"
        USING
            BY REFERENCE LS-ARG-0
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-APPLE-CONTEXT-INIT.

*> | @brief Free the transport context.
*> |
*> | @param[in] ctx The context to free. Satisfies NULL-safety.
*> | @return 0 on success.
*> |
*> @module HTTP-APPLE-CONTEXT-FREE
*> @details Auto-generated COBOL FFI wrapper for C symbol http_apple_context_free.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-APPLE-CONTEXT-FREE.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-APPLE-CONTEXT-FREE Invoke C symbol http_apple_context_free.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "http_apple_context_free"
        USING
            BY VALUE LS-ARG-0
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-APPLE-CONTEXT-FREE.

*> | @brief Apply configuration settings to the Apple session.
*> |
*> | @param[in] ctx The transport context.
*> | @param[in] config The configuration to apply.
*> | @return 0 on success.
*> |
*> @module HTTP-APPLE-CONFIG-APPLY
*> @details Auto-generated COBOL FFI wrapper for C symbol http_apple_config_apply.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-APPLE-CONFIG-APPLY.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 PIC X(208).
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-APPLE-CONFIG-APPLY Invoke C symbol http_apple_config_apply.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "http_apple_config_apply"
        USING
            BY VALUE LS-ARG-0
            BY REFERENCE LS-ARG-1
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-APPLE-CONFIG-APPLY.

*> | @brief Select between the modern NSURLSession C-bridge and legacy CFStream.
*> |
*> | When compiled with `MACOSX_DEPLOYMENT_TARGET >= 10.11`, deprecated
*> | `CFReadStreamCreateForHTTPRequest` APIs are omitted at compile time and
*> | attempting to disable `NSURLSession` returns `C_ABSTRACT_HTTP_ERR_NOTSUP`.
*> |
*> | @param[in] ctx The transport context.
*> | @param[in] enabled Non-zero to dispatch via `NSURLSession`, 0 for `CFStream`.
*> | @return `C_ABSTRACT_HTTP_SUCCESS` on success, or an error enum.
*> |
*> @module HTTP-APPLE-SET-USE-NSURLSE-CE8
*> @details Auto-generated COBOL FFI wrapper for C symbol http_apple_set_use_nsurlsession.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-APPLE-SET-USE-NSURLSE-CE8.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 USAGE BINARY-LONG SIGNED.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-APPLE-SET-USE-NSURLSE-CE8 Invoke C symbol http_apple_set_use_nsurlsession.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "http_apple_set_use_nsurlsession"
        USING
            BY VALUE LS-ARG-0
            BY VALUE LS-ARG-1
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-APPLE-SET-USE-NSURLSE-CE8.

*> | @brief The send implementation for Apple.
*> |
*> | @param[in] ctx The transport context.
*> | @param[in] req The request to send.
*> | @param[out] res Double pointer to receive the allocated response object.
*> | @return 0 on success.
*> |
*> @module HTTP-APPLE-SEND
*> @details Auto-generated COBOL FFI wrapper for C symbol http_apple_send.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-APPLE-SEND.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 PIC X(160).
*> @record LS-ARG-2 FFI linkage parameter 2.
01 LS-ARG-2 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-APPLE-SEND Invoke C symbol http_apple_send.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-ARG-2 Linkage argument 2.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-ARG-2 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "http_apple_send"
        USING
            BY VALUE LS-ARG-0
            BY REFERENCE LS-ARG-1
            BY REFERENCE LS-ARG-2
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-APPLE-SEND.

*> | @brief The send_multi implementation for Apple.
*> | Matches `http_send_multi_fn` signature.
*> |
*> | @param[in] ctx The transport context.
*> | @param[in] loop Optional event loop for asynchronous notification.
*> | @param[in] multi Container holding multiple requests.
*> | @param[out] futures Array of future handles tracking per-request completion.
*> | @return 0 on success.
*> |
*> @module HTTP-APPLE-SEND-MULTI
*> @details Auto-generated COBOL FFI wrapper for C symbol http_apple_send_multi.
IDENTIFICATION DIVISION.
PROGRAM-ID. HTTP-APPLE-SEND-MULTI.
DATA DIVISION.
WORKING-STORAGE SECTION.
COPY "c_abstract_http.cpy".
LINKAGE SECTION.
*> @record LS-ARG-0 FFI linkage parameter 0.
01 LS-ARG-0 USAGE POINTER.
*> @record LS-ARG-1 FFI linkage parameter 1.
01 LS-ARG-1 USAGE POINTER.
*> @record LS-ARG-2 FFI linkage parameter 2.
01 LS-ARG-2 PIC X(24).
*> @record LS-ARG-3 FFI linkage parameter 3.
01 LS-ARG-3 USAGE POINTER.
*> @record LS-RET FFI scalar return slot.
01 LS-RET USAGE BINARY-LONG SIGNED.
*> @subprogram HTTP-APPLE-SEND-MULTI Invoke C symbol http_apple_send_multi.
*> @param LS-ARG-0 Linkage argument 0.
*> @param LS-ARG-1 Linkage argument 1.
*> @param LS-ARG-2 Linkage argument 2.
*> @param LS-ARG-3 Linkage argument 3.
*> @param LS-RET Output return slot.
*> @return Populates LS-RET when non-void and executes GOBACK.
*> @errors Propagates C status via LS-RET; zero STOP RUN.
PROCEDURE DIVISION USING LS-ARG-0 LS-ARG-1 LS-ARG-2 LS-ARG-3 LS-RET.
*> @paragraph MAIN-ENTRY Marshal arguments and invoke C target.
MAIN-ENTRY.
    CALL "http_apple_send_multi"
        USING
            BY VALUE LS-ARG-0
            BY VALUE LS-ARG-1
            BY REFERENCE LS-ARG-2
            BY REFERENCE LS-ARG-3
        RETURNING LS-RET
    END-CALL
    GOBACK.
END PROGRAM HTTP-APPLE-SEND-MULTI.

