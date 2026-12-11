/**
 * @file cah_cobol_bridge.h
 * @brief Strict ISO C89 handle registry, arbitrary-length buffer marshaling,
 *        dual-mode callback/pull-queue trampolines, and Era-I (COBOL-60..65)
 *        shared communication dispatcher for cobol-abstract-http.
 * @defgroup cah_cobol_bridge COBOL C89 FFI Bridge
 * @{
 */

#ifndef COBOL_ABSTRACT_HTTP_BRIDGE_H
#define COBOL_ABSTRACT_HTTP_BRIDGE_H

/* clang-format off */
#include "cah_ffi_umbrella.h"
/* clang-format on */

#ifdef __cplusplus
extern "C" {
#endif /* __cplusplus */

/** @brief Normalized COBOL error code: null or uninitialized handle (-2001). */
#define CAH_COB_ERR_NULL_HANDLE (-2001)
/** @brief Normalized COBOL error code: 8-byte magic tag mismatch (-2002). */
#define CAH_COB_ERR_BAD_TAG (-2002)
/** @brief Normalized COBOL error code: stale slot generation (-2003). */
#define CAH_COB_ERR_STALE_GEN (-2003)
/** @brief Normalized COBOL error code: caller buffer truncated (-2004). */
#define CAH_COB_ERR_BUF_TRUNCATED (-2004)
/** @brief Normalized COBOL error code: length > capacity (-2005). */
#define CAH_COB_ERR_INVALID_LEN (-2005)
/** @brief Normalized COBOL error code: COBOL callback failed (-2006). */
#define CAH_COB_ERR_CALLBACK (-2006)
/** @brief Normalized COBOL error code: handle registry full/OOM (-2007). */
#define CAH_COB_ERR_REGISTRY_FULL (-2007)
/** @brief Normalized COBOL error code: invalid UTF-8 sequence (-2008). */
#define CAH_COB_ERR_UTF8_INVAL (-2008)
/** @brief Normalized COBOL error code: pull event queue empty (-2009). */
#define CAH_COB_ERR_QUEUE_EMPTY (-2009)

/** @brief Normalized cross-OS errno code: EACCES (-1101). */
#define CAH_COB_ERR_ACCES (-1101)
/** @brief Normalized cross-OS errno code: EEXIST (-1102). */
#define CAH_COB_ERR_EXIST (-1102)
/** @brief Normalized cross-OS errno code: ELOOP (-1103). */
#define CAH_COB_ERR_LOOP (-1103)
/** @brief Normalized cross-OS errno code: EMSGSIZE (-1104). */
#define CAH_COB_ERR_MSGSIZE (-1104)
/** @brief Normalized cross-OS errno code: ECONNREFUSED (-1105). */
#define CAH_COB_ERR_CONNREFUSED (-1105)
/** @brief Normalized cross-OS errno code: EHOSTUNREACH (-1106). */
#define CAH_COB_ERR_HOSTUNREACH (-1106)
/** @brief Normalized cross-OS errno code: ECANCELED (-1107). */
#define CAH_COB_ERR_CANCELED (-1107)

/**
 * @brief Discriminated domain handle kinds matching `include/cah-types.cpy`.
 */
typedef enum cah_handle_kind {
  CAH_KIND_NONE = 0,   /**< Unassigned slot */
  CAH_KIND_CONFIG = 1, /**< struct HttpConfig ("CAHCFG01") */
  CAH_KIND_CLIENT = 2, /**< struct HttpClient ("CAHCLI01") */
  CAH_KIND_REQ = 3,    /**< struct HttpRequest ("CAHREQ01") */
  CAH_KIND_RES = 4,    /**< struct HttpResponse ("CAHRES01") */
  CAH_KIND_HDRS = 5,   /**< struct HttpHeaders ("CAHHDR01") */
  CAH_KIND_JAR = 6,    /**< struct HttpCookieJar ("CAHJAR01") */
  CAH_KIND_PARTS = 7,  /**< struct HttpParts ("CAHPRT01") */
  CAH_KIND_MULTI = 8,  /**< cah_multi_bundle_t ("CAHMUL01") */
  CAH_KIND_FUT = 9,    /**< struct HttpFuture ("CAHFUT01") */
  CAH_KIND_WS = 10,    /**< cah_ws_session_t ("CAHWS001") */
  CAH_KIND_SSE = 11,   /**< cah_sse_session_t ("CAHSSE01") */
  CAH_KIND_LOOP = 12,  /**< struct ModalityEventLoop ("CAHLOP01") */
  CAH_KIND_POOL = 13,  /**< struct AbstractHttpThreadPool ("CAHPOL01") */
  CAH_KIND_MTX = 14,   /**< struct AbstractHttpMutex ("CAHMTX01") */
  CAH_KIND_COND = 15,  /**< struct AbstractHttpCond ("CAHCND01") */
  CAH_KIND_TLS = 16,   /**< struct AbstractHttpTlsKey ("CAHTLS01") */
  CAH_KIND_CORO = 17,  /**< struct AbstractHttpCoroutine ("CAHCOR01") */
  CAH_KIND_BUS = 18,   /**< struct AbstractHttpMessageBus ("CAHBUS01") */
  CAH_KIND_ACT = 19,   /**< struct AbstractHttpActor ("CAHACT01") */
  CAH_KIND_PROC = 20,  /**< struct AbstractHttpProcess ("CAHPRC01") */
  CAH_KIND_PIPE = 21,  /**< struct AbstractHttpIpcPipe ("CAHPIP01") */
  CAH_KIND_CMP = 22    /**< struct CmpProgressBinding ("CAHCMP01") */
} cah_handle_kind_t;

/**
 * @brief Callback delivery mode across COBOL-60..COBOL-2023.
 */
typedef enum cah_cb_mode {
  CAH_CB_MODE_PULL = 0,    /**< Enqueue events into bounded ring buffer */
  CAH_CB_MODE_PROGPTR = 1, /**< Direct COBOL-2002+ PROGRAM-POINTER call */
  CAH_CB_MODE_NAME = 2     /**< Resolve COBOL-68..85 subprogram via libcob */
} cah_cb_mode_t;

/**
 * @brief Discriminated event kinds stored in the pull-mode ring queue.
 */
typedef enum cah_event_kind {
  CAH_EV_NONE = 0,        /**< Empty event slot */
  CAH_EV_HTTP_CHUNK = 1,  /**< Streaming download body chunk */
  CAH_EV_PROGRESS = 2,    /**< Single or multi transfer progress */
  CAH_EV_WS_MESSAGE = 3,  /**< RFC 6455 WebSocket frame */
  CAH_EV_WS_ERROR = 4,    /**< WebSocket error notification */
  CAH_EV_WS_CLOSE = 5,    /**< WebSocket close handshake frame */
  CAH_EV_SSE_EVENT = 6,   /**< W3C Server-Sent Event record */
  CAH_EV_SSE_ERROR = 7,   /**< SSE stream error notification */
  CAH_EV_SSE_CLOSE = 8,   /**< SSE stream permanent close */
  CAH_EV_LOOP_FD = 9,     /**< ModalityEventLoop socket readiness */
  CAH_EV_LOOP_TIMER = 10, /**< ModalityEventLoop timer expiration */
  CAH_EV_TASK_RUN = 11,   /**< ThreadPool worker task invocation */
  CAH_EV_CORO_RUN = 12,   /**< Coroutine entry invocation */
  CAH_EV_ACTOR_MSG = 13   /**< Actor mailbox message delivery */
} cah_event_kind_t;

/**
 * @brief Byte-exact 184-byte wire mirror of `01 CAH-ERROR` (`cah-err.cpy`).
 */
typedef struct cah_error_wire {
  char tag[8];         /**< 8-byte magic tag ("CAHERR01") */
  int32_t code;        /**< Normalized CAH-ERR-* variant code */
  int16_t category;    /**< High-level CAH-CAT-* category */
  int16_t reserved;    /**< Explicit 2-byte alignment pad */
  int32_t http_status; /**< Associated HTTP status code or 0 */
  uint32_t detail_len; /**< Exact required byte count on truncation */
  char op[32];         /**< Space-padded originating operation name */
  char msg[128];       /**< Space-padded diagnostic text */
} cah_error_wire_t;

/**
 * @brief Byte-exact 24-byte wire mirror of `01 CAH-*-HDL` (`cah-types.cpy`).
 */
typedef struct cah_handle_wire {
  char tag[8];              /**< 8-byte domain magic tag */
  uint32_t slot;            /**< 1-based registry slot index */
  uint32_t gen;             /**< Monotonic generation counter */
  unsigned char raw_ptr[8]; /**< Cached native pointer bytes */
} cah_handle_wire_t;

/**
 * @brief Byte-exact 20-byte wire mirror of `01 CAH-BUF-DESC` (`cah-types.cpy`).
 */
typedef struct cah_buf_desc_wire {
  char tag[8];        /**< 8-byte buffer magic tag ("CAHBUF01") */
  uint32_t len;       /**< Active byte length (0..cap) */
  uint32_t cap;       /**< Caller storage capacity in bytes */
  uint16_t trim_mode; /**< 0=exact binary, 1=trim spaces, 2=trim+UTF-8 */
  uint16_t pad;       /**< Explicit 2-byte alignment pad */
} cah_buf_desc_wire_t;

/**
 * @brief Polled/callback event wire envelope passed to COBOL consumers.
 */
typedef struct cah_event_wire {
  int32_t kind;         /**< `cah_event_kind_t` event discriminator */
  int32_t opcode_or_fd; /**< WS opcode, socket FD, timer ID, or msg type */
  int32_t status_code;  /**< Close/error status or event bitmask */
  int32_t is_fin;       /**< Non-zero if WS FIN bit set */
  uint64_t current_b;   /**< Progress current bytes */
  uint64_t total_b;     /**< Progress total bytes */
  uint32_t payload_len; /**< Actual payload/data byte length */
  uint32_t reserved;    /**< Explicit 4-byte 64-bit alignment pad */
  char id_buf[64];      /**< Space-padded SSE id or actor name */
  char event_buf[64];   /**< Space-padded SSE event type */
} cah_event_wire_t;

/**
 * @brief COBOL callback target descriptor supporting Pull, PROGRAM-POINTER,
 *        and named `cob_resolve` dispatch across all 14 C callback hooks.
 */
typedef struct cah_cb_binding {
  cah_cb_mode_t mode;        /**< Delivery mode (Pull, ProgPtr, or Name) */
  void (*prog_ptr)(void);    /**< Direct COBOL-2002+ entry pointer */
  char subprog_name[32];     /**< NUL-terminated COBOL subprogram name */
  unsigned char *upload_buf; /**< Optional staged upload payload bytes */
  size_t upload_len;         /**< Total byte length of `upload_buf` */
  size_t upload_pos;         /**< Current read cursor in `upload_buf` */
  volatile int *exit_flag;   /**< Optional loop exit flag pointer */
  int auto_exit_count;       /**< Auto-set `*exit_flag = 1` after N events */
  int seen_events;           /**< Number of events delivered on this binding */
} cah_cb_binding_t;

/**
 * @brief Fixed-layout Era-I (`COBOL-60`..`COBOL-65`) communication block
 *        synchronized with `cah60-com.cpy`, `cah61-com.cpy`,
 *        `cah61x-com.cpy`, and `cah65-com.cpy`.
 */
typedef struct cah_comm60_area {
  char magic[8];        /**< Magic tag ("CAHCOM60") */
  int32_t opcode;       /**< Era-I dispatcher operation code */
  uint32_t client_slot; /**< Client registry slot */
  uint32_t client_gen;  /**< Client registry generation */
  uint32_t req_slot;    /**< Request/WS/SSE registry slot */
  uint32_t req_gen;     /**< Request/WS/SSE registry generation */
  uint32_t res_slot;    /**< Response registry slot */
  uint32_t res_gen;     /**< Response registry generation */
  int32_t method_code;  /**< HTTP method enum value (0=GET, 1=POST, ...) */
  int32_t status_code;  /**< Resulting HTTP/WS status code */
  int32_t err_code;     /**< Resulting normalized CAH-ERR-* code */
  int32_t err_category; /**< Resulting CAH-CAT-* category */
  uint32_t url_len;     /**< Active length of `url` (0 = auto-trim) */
  uint32_t hdr_key_len; /**< Active length of `hdr_key` */
  uint32_t hdr_val_len; /**< Active length of `hdr_val` */
  uint32_t body_len;    /**< Active request/response body length */
  char url[256];        /**< Space-padded target URL or endpoint */
  char hdr_key[64];     /**< Space-padded header name or client_id */
  char hdr_val[256];    /**< Space-padded header value or client_secret */
  char body[4096];      /**< Request/response/WS/SSE payload buffer */
  char err_msg[128];    /**< Space-padded human-readable error message */
} cah_comm60_area_t;

/* --- Allocator & OOM Fault Injection (cah_cobol_registry.c) --- */

/**
 * @brief Sets a deterministic allocation failure countdown for OOM testing.
 * @param[in] countdown Fail on the Nth allocation (`<= 0` disables injection).
 * @return C_ABSTRACT_HTTP_SUCCESS.
 */
NO_DISCARD C_ABSTRACT_HTTP_API c_abstract_http_error_t
cah_bridge_set_alloc_fail_countdown(int countdown);

/**
 * @brief Allocates `size` zero-initialized bytes using the OOM-testable hook.
 * @param[in] size Number of bytes to allocate (`> 0`).
 * @param[out] out_ptr Receives newly allocated zeroed block.
 * @return C_ABSTRACT_HTTP_SUCCESS or C_ABSTRACT_HTTP_ERR_NOMEM.
 */
NO_DISCARD C_ABSTRACT_HTTP_API c_abstract_http_error_t
cah_bridge_alloc(size_t size, void **out_ptr);

/**
 * @brief Reallocates an existing heap buffer using the OOM-testable hook.
 * @param[in,out] ptr Existing pointer (or NULL).
 * @param[in] new_size Desired capacity in bytes (`> 0`).
 * @param[out] out_ptr Receives resized pointer.
 * @return C_ABSTRACT_HTTP_SUCCESS or C_ABSTRACT_HTTP_ERR_NOMEM.
 */
NO_DISCARD C_ABSTRACT_HTTP_API c_abstract_http_error_t
cah_bridge_realloc(void *ptr, size_t new_size, void **out_ptr);

/**
 * @brief Frees a heap allocation obtained from `cah_bridge_alloc` or `malloc`.
 * @param[in,out] ptr Heap pointer to release (NULL-safe).
 * @return C_ABSTRACT_HTTP_SUCCESS.
 */
NO_DISCARD C_ABSTRACT_HTTP_API c_abstract_http_error_t
cah_bridge_free(void *ptr);

/* --- Generation-Counted Handle Registry (cah_cobol_registry.c) --- */

/**
 * @brief Initializes the global thread-safe COBOL handle registry.
 * @return C_ABSTRACT_HTTP_SUCCESS or C_ABSTRACT_HTTP_ERR_NOMEM.
 */
NO_DISCARD C_ABSTRACT_HTTP_API c_abstract_http_error_t cah_registry_init(void);

/**
 * @brief Shuts down and releases internal storage of the COBOL handle registry.
 * @return C_ABSTRACT_HTTP_SUCCESS.
 */
NO_DISCARD C_ABSTRACT_HTTP_API c_abstract_http_error_t
cah_registry_shutdown(void);

/**
 * @brief Looks up the canonical 8-byte magic tag for `kind`.
 * @param[in] kind Handle domain kind (`1..22`).
 * @param[out] out_tag Receives pointer to 8-char magic string.
 * @return C_ABSTRACT_HTTP_SUCCESS or C_ABSTRACT_HTTP_ERR_INVAL.
 */
NO_DISCARD C_ABSTRACT_HTTP_API c_abstract_http_error_t
cah_kind_magic_tag(cah_handle_kind_t kind, const char **out_tag);

/**
 * @brief Registers a C object pointer in the generation-counted slot table.
 * @param[in] kind Domain kind (`CAH_KIND_*`).
 * @param[in] c_obj Non-NULL C object pointer to register.
 * @param[out] out_hdl Populated 24-byte COBOL handle wire record.
 * @param[out] out_err Optional COBOL error wire record populated on failure.
 * @return C_ABSTRACT_HTTP_SUCCESS or error code.
 */
NO_DISCARD C_ABSTRACT_HTTP_API c_abstract_http_error_t
cah_registry_register(cah_handle_kind_t kind, void *c_obj,
                      cah_handle_wire_t *out_hdl, cah_error_wire_t *out_err);

/**
 * @brief Resolves and validates a 24-byte COBOL handle against `expected_kind`.
 * @param[in] hdl Candidate COBOL handle wire record.
 * @param[in] expected_kind Expected `cah_handle_kind_t`.
 * @param[out] out_obj Receives validated C object pointer.
 * @param[out] out_err Optional COBOL error wire record populated on failure.
 * @return C_ABSTRACT_HTTP_SUCCESS or error code.
 */
NO_DISCARD C_ABSTRACT_HTTP_API c_abstract_http_error_t cah_registry_resolve(
    const cah_handle_wire_t *hdl, cah_handle_kind_t expected_kind,
    void **out_obj, cah_error_wire_t *out_err);

/**
 * @brief Releases a live slot, incrementing its generation counter to catch
 *        subsequent double-free or use-after-free accesses.
 * @param[in,out] hdl COBOL handle wire record (`slot` zeroed on success).
 * @param[in] expected_kind Expected `cah_handle_kind_t`.
 * @param[out] out_obj Receives detached C object pointer for caller cleanup.
 * @param[out] out_err Optional COBOL error wire record populated on failure.
 * @return C_ABSTRACT_HTTP_SUCCESS or error code.
 */
NO_DISCARD C_ABSTRACT_HTTP_API c_abstract_http_error_t
cah_registry_unregister(cah_handle_wire_t *hdl, cah_handle_kind_t expected_kind,
                        void **out_obj, cah_error_wire_t *out_err);

/* --- Buffer Marshaling & Error Normalization (cah_cobol_bridge.c) --- */

/**
 * @brief Normalizes a `c_abstract_http_error_t` (including OS-specific `errno`
 *        constants) into portable COBOL `CAH-ERR-*` and `CAH-CAT-*` codes.
 * @param[in] err Upstream C error code.
 * @param[out] out_cob_code Receives normalized `int32_t` COBOL error code.
 * @param[out] out_category Receives `int16_t` `CAH-CAT-*` category code.
 * @return C_ABSTRACT_HTTP_SUCCESS or C_ABSTRACT_HTTP_ERR_INVAL.
 */
NO_DISCARD C_ABSTRACT_HTTP_API c_abstract_http_error_t cah_normalize_error(
    c_abstract_http_error_t err, int32_t *out_cob_code, int16_t *out_category);

/**
 * @brief Populates a 184-byte `cah_error_wire_t` record deterministically.
 * @param[out] out_err Target COBOL error wire record.
 * @param[in] cob_code Normalized `CAH-ERR-*` code (`0` for `CAH-OK`).
 * @param[in] http_status Optional HTTP status code (`0` when N/A).
 * @param[in] detail_len Optional required byte count on truncation (`0` N/A).
 * @param[in] op Originating operation identifier string.
 * @param[in] msg Optional human-readable diagnostic summary.
 * @return C_ABSTRACT_HTTP_SUCCESS or C_ABSTRACT_HTTP_ERR_INVAL.
 */
NO_DISCARD C_ABSTRACT_HTTP_API c_abstract_http_error_t cah_wire_set_error(
    cah_error_wire_t *out_err, int32_t cob_code, int32_t http_status,
    uint32_t detail_len, const char *op, const char *msg);

/**
 * @brief Populates `out_err` directly from a `c_abstract_http_error_t` result.
 * @param[out] out_err Target COBOL error wire record.
 * @param[in] err Upstream `c_abstract_http_error_t` status.
 * @param[in] op Originating operation identifier string.
 * @return `err` unchanged for seamless error percolation.
 */
NO_DISCARD C_ABSTRACT_HTTP_API c_abstract_http_error_t cah_wire_from_c_err(
    cah_error_wire_t *out_err, c_abstract_http_error_t err, const char *op);

/**
 * @brief Validates RFC 3629 UTF-8 encoding over `len` bytes.
 * @param[in] data Byte buffer to inspect (may be NULL when `len == 0`).
 * @param[in] len Number of bytes to validate.
 * @return C_ABSTRACT_HTTP_SUCCESS or C_ABSTRACT_HTTP_ERR_INVAL on bad UTF-8.
 */
NO_DISCARD C_ABSTRACT_HTTP_API c_abstract_http_error_t
cah_validate_utf8(const unsigned char *data, size_t len);

/**
 * @brief Converts a COBOL `PIC X` buffer slice into a NUL-terminated heap C
 *        string without mutating caller storage.
 * @param[in] buf Caller `PIC X` byte buffer.
 * @param[in] len Active length (`0` with `trim_spaces != 0` scans `cap`).
 * @param[in] cap Total capacity of `buf` in bytes.
 * @param[in] trim_spaces `0`=exact, `1`=trim trailing spaces, `2`=trim+UTF-8.
 * @param[out] out_str Receives newly allocated NUL-terminated string.
 * @param[out] out_err Optional COBOL error wire record populated on failure.
 * @return C_ABSTRACT_HTTP_SUCCESS or error code.
 */
NO_DISCARD C_ABSTRACT_HTTP_API c_abstract_http_error_t
cah_cob_to_cstr(const char *buf, uint32_t len, uint32_t cap, int trim_spaces,
                char **out_str, cah_error_wire_t *out_err);

/**
 * @brief Copies arbitrary binary bytes (preserving embedded `0x00` and `0x20`)
 *        from COBOL storage onto the C heap.
 * @param[in] buf Caller byte buffer.
 * @param[in] len Exact byte count to copy (`<= cap`).
 * @param[in] cap Capacity of `buf` in bytes.
 * @param[out] out_data Receives newly allocated byte buffer (`NULL` if len==0).
 * @param[out] out_len Receives `len`.
 * @param[out] out_err Optional COBOL error wire record populated on failure.
 * @return C_ABSTRACT_HTTP_SUCCESS or error code.
 */
NO_DISCARD C_ABSTRACT_HTTP_API c_abstract_http_error_t
cah_cob_to_bytes(const void *buf, uint32_t len, uint32_t cap, void **out_data,
                 size_t *out_len, cah_error_wire_t *out_err);

/**
 * @brief Copies a C payload into a COBOL `PIC X` buffer with optional space
 *        padding and exact truncation reporting (`CAH_COB_ERR_BUF_TRUNCATED`).
 * @param[in] src Source C byte buffer (may be NULL when `src_len == 0`).
 * @param[in] src_len Source byte length.
 * @param[out] dst Destination COBOL `PIC X` buffer.
 * @param[in] dst_cap Capacity of `dst` in bytes.
 * @param[in] pad_spaces Non-zero to pad unused tail bytes with ASCII space
 * (`0x20`).
 * @param[out] out_actual_len Receives `src_len` (even on truncation).
 * @param[out] out_err Optional COBOL error wire record populated on truncation.
 * @return C_ABSTRACT_HTTP_SUCCESS or C_ABSTRACT_HTTP_ERR_MSGSIZE on truncation.
 */
NO_DISCARD C_ABSTRACT_HTTP_API c_abstract_http_error_t cah_bytes_to_cob(
    const void *src, size_t src_len, char *dst, uint32_t dst_cap,
    int pad_spaces, uint32_t *out_actual_len, cah_error_wire_t *out_err);

/**
 * @brief Unpacks a validated `CAH-BUF-DESC` + `PIC X` pair into a heap C str.
 * @param[in] desc 20-byte `CAH-BUF-DESC` descriptor.
 * @param[in] buf Caller `PIC X` buffer.
 * @param[out] out_str Receives heap C string.
 * @param[out] out_err COBOL error wire record.
 * @return C_ABSTRACT_HTTP_SUCCESS or error code.
 */
NO_DISCARD C_ABSTRACT_HTTP_API c_abstract_http_error_t
cah_desc_to_cstr(const cah_buf_desc_wire_t *desc, const char *buf,
                 char **out_str, cah_error_wire_t *out_err);

/**
 * @brief Copies C bytes into a `CAH-BUF-DESC` + `PIC X` pair.
 * @param[in] src Source bytes (NULL treated as empty).
 * @param[in] src_len Byte length of `src`.
 * @param[in,out] desc `CAH-BUF-DESC` (`len` updated to copied length).
 * @param[out] buf Destination `PIC X` buffer.
 * @param[out] out_err COBOL error wire record.
 * @return C_ABSTRACT_HTTP_SUCCESS or error code.
 */
NO_DISCARD C_ABSTRACT_HTTP_API c_abstract_http_error_t
cah_bytes_to_desc(const void *src, size_t src_len, cah_buf_desc_wire_t *desc,
                  char *buf, cah_error_wire_t *out_err);

/* --- Callback Trampolines & Pull Event Queue (cah_cobol_callbacks.c) --- */

/**
 * @brief Initializes or resets the internal bounded pull-event ring queue.
 * @param[in] capacity Desired ring capacity (`0` selects default `256`).
 * @return C_ABSTRACT_HTTP_SUCCESS or C_ABSTRACT_HTTP_ERR_NOMEM.
 */
NO_DISCARD C_ABSTRACT_HTTP_API c_abstract_http_error_t
cah_cb_queue_init(size_t capacity);

/**
 * @brief Releases all queued events and frees the pull-event ring buffer.
 * @return C_ABSTRACT_HTTP_SUCCESS.
 */
NO_DISCARD C_ABSTRACT_HTTP_API c_abstract_http_error_t
cah_cb_queue_shutdown(void);

/**
 * @brief Enqueues an event and optional payload into the pull-event ring queue.
 * @param[in] ev Event metadata header.
 * @param[in] payload Optional payload bytes (copied onto heap).
 * @param[in] payload_len Number of bytes in `payload`.
 * @return C_ABSTRACT_HTTP_SUCCESS or C_ABSTRACT_HTTP_ERR_NOMEM.
 */
NO_DISCARD C_ABSTRACT_HTTP_API c_abstract_http_error_t cah_cb_queue_push(
    const cah_event_wire_t *ev, const void *payload, size_t payload_len);

/**
 * @brief Pops the next queued event into COBOL caller buffers without blocking.
 * @param[out] out_ev Receives event metadata.
 * @param[in,out] payload_desc Optional destination buffer descriptor.
 * @param[out] payload_buf Optional destination `PIC X` payload buffer.
 * @param[out] out_err COBOL error wire record (`CAH-ERR-QUEUE-EMPTY` if empty).
 * @return C_ABSTRACT_HTTP_SUCCESS or error code.
 */
NO_DISCARD C_ABSTRACT_HTTP_API c_abstract_http_error_t cah_cb_poll_next_event(
    cah_event_wire_t *out_ev, cah_buf_desc_wire_t *payload_desc,
    char *payload_buf, cah_error_wire_t *out_err);

/**
 * @brief Dispatches an event through `binding` (Pull, `PROGRAM-POINTER`, or
 *        `cob_resolve`) and updates `auto_exit_count` when configured.
 * @param[in,out] binding Callback binding configuration (NULL defaults to
 * Pull).
 * @param[in] ev Event metadata header.
 * @param[in] payload Optional event payload bytes.
 * @param[in] payload_len Length of `payload` in bytes.
 * @return C_ABSTRACT_HTTP_SUCCESS or error code from COBOL callback.
 */
NO_DISCARD C_ABSTRACT_HTTP_API c_abstract_http_error_t
cah_cb_dispatch(cah_cb_binding_t *binding, const cah_event_wire_t *ev,
                const void *payload, size_t payload_len);

/**
 * @brief Trampoline for `http_on_chunk_fn` streaming download chunks.
 * @param[in] user_data Pointer to `cah_cb_binding_t`.
 * @param[in] chunk Received chunk bytes.
 * @param[in] len Byte length of `chunk`.
 * @return C_ABSTRACT_HTTP_SUCCESS or callback abort code.
 */
NO_DISCARD C_ABSTRACT_HTTP_API c_abstract_http_error_t
cah_tramp_on_chunk(void *user_data, const void *chunk, size_t len);

/**
 * @brief Trampoline for `http_read_chunk_fn` streaming upload chunks.
 * @param[in] user_data Pointer to `cah_cb_binding_t`.
 * @param[out] buf Destination upload chunk buffer.
 * @param[in] buf_len Maximum capacity of `buf`.
 * @param[out] out_len Actual bytes written (`0` signals EOF).
 * @return C_ABSTRACT_HTTP_SUCCESS or callback abort code.
 */
NO_DISCARD C_ABSTRACT_HTTP_API c_abstract_http_error_t cah_tramp_read_chunk(
    void *user_data, void *buf, size_t buf_len, size_t *out_len);

/**
 * @brief Trampoline for `http_on_progress_fn` and `http_multi_progress_cb`.
 * @param[in] current_bytes Transferred byte count.
 * @param[in] total_bytes Expected total byte count (`0` if unknown).
 * @param[in] user_data Pointer to `cah_cb_binding_t`.
 * @return C_ABSTRACT_HTTP_SUCCESS or callback abort code.
 */
NO_DISCARD C_ABSTRACT_HTTP_API c_abstract_http_error_t cah_tramp_on_progress(
    size_t current_bytes, size_t total_bytes, void *user_data);

/**
 * @brief Trampoline for `c_abstract_http_ws_on_message`.
 * @param[in] ev Parsed RFC 6455 WebSocket frame event.
 * @param[in] user_data Pointer to `cah_cb_binding_t`.
 * @return C_ABSTRACT_HTTP_SUCCESS or callback error.
 */
NO_DISCARD C_ABSTRACT_HTTP_API c_abstract_http_error_t cah_tramp_ws_on_message(
    const struct c_abstract_http_ws_event *ev, void *user_data);

/**
 * @brief Trampoline for `c_abstract_http_ws_on_error`.
 * @param[in] error_code WebSocket error status.
 * @param[in] user_data Pointer to `cah_cb_binding_t`.
 * @return C_ABSTRACT_HTTP_SUCCESS or callback error.
 */
NO_DISCARD C_ABSTRACT_HTTP_API c_abstract_http_error_t
cah_tramp_ws_on_error(int error_code, void *user_data);

/**
 * @brief Trampoline for `c_abstract_http_ws_on_close`.
 * @param[in] status_code RFC 6455 close status code (e.g. `1000`).
 * @param[in] user_data Pointer to `cah_cb_binding_t`.
 * @return C_ABSTRACT_HTTP_SUCCESS or callback error.
 */
NO_DISCARD C_ABSTRACT_HTTP_API c_abstract_http_error_t
cah_tramp_ws_on_close(int status_code, void *user_data);

/**
 * @brief Trampoline for `c_abstract_http_sse_on_event`.
 * @param[in] ev Parsed W3C Server-Sent Event record.
 * @param[in] user_data Pointer to `cah_cb_binding_t`.
 * @return C_ABSTRACT_HTTP_SUCCESS or callback error.
 */
NO_DISCARD C_ABSTRACT_HTTP_API c_abstract_http_error_t cah_tramp_sse_on_event(
    const struct c_abstract_http_sse_event *ev, void *user_data);

/**
 * @brief Trampoline for `c_abstract_http_sse_on_error`.
 * @param[in] error_code SSE stream error status.
 * @param[in] user_data Pointer to `cah_cb_binding_t`.
 * @return C_ABSTRACT_HTTP_SUCCESS or callback error.
 */
NO_DISCARD C_ABSTRACT_HTTP_API c_abstract_http_error_t
cah_tramp_sse_on_error(int error_code, void *user_data);

/**
 * @brief Trampoline for `c_abstract_http_sse_on_close`.
 * @param[in] user_data Pointer to `cah_cb_binding_t`.
 * @return C_ABSTRACT_HTTP_SUCCESS or callback error.
 */
NO_DISCARD C_ABSTRACT_HTTP_API c_abstract_http_error_t
cah_tramp_sse_on_close(void *user_data);

/**
 * @brief Trampoline for `http_loop_cb` socket readiness events.
 * @param[in] loop Owning `ModalityEventLoop`.
 * @param[in] fd Ready file descriptor.
 * @param[in] events Triggered `HttpLoopEvent` bitmask.
 * @param[in] user_data Pointer to `cah_cb_binding_t`.
 * @return C_ABSTRACT_HTTP_SUCCESS or callback error.
 */
NO_DISCARD C_ABSTRACT_HTTP_API c_abstract_http_error_t cah_tramp_loop_fd(
    struct ModalityEventLoop *loop, int fd, int events, void *user_data);

/**
 * @brief Trampoline for `http_timer_cb` timer expiration events.
 * @param[in] loop Owning `ModalityEventLoop`.
 * @param[in] timer_id Fired timer identifier.
 * @param[in] user_data Pointer to `cah_cb_binding_t`.
 * @return C_ABSTRACT_HTTP_SUCCESS or callback error.
 */
NO_DISCARD C_ABSTRACT_HTTP_API c_abstract_http_error_t cah_tramp_loop_timer(
    struct ModalityEventLoop *loop, int timer_id, void *user_data);

/**
 * @brief Trampoline for `abstract_http_thread_task_cb` worker pool tasks.
 * @param[in] arg Pointer to `cah_cb_binding_t`.
 * @return C_ABSTRACT_HTTP_SUCCESS or callback error.
 */
NO_DISCARD C_ABSTRACT_HTTP_API c_abstract_http_error_t
cah_tramp_thread_task(void *arg);

/**
 * @brief Trampoline for `abstract_http_coroutine_cb` greenthread entry points.
 * @param[in] arg Pointer to `cah_cb_binding_t`.
 * @return C_ABSTRACT_HTTP_SUCCESS or callback error.
 */
NO_DISCARD C_ABSTRACT_HTTP_API c_abstract_http_error_t
cah_tramp_coroutine(void *arg);

/**
 * @brief Trampoline for `abstract_http_actor_handler_cb` actor messages.
 * @param[in] actor Target actor instance.
 * @param[in] msg Incoming `AbstractHttpMessage`.
 * @return C_ABSTRACT_HTTP_SUCCESS or callback error.
 */
NO_DISCARD C_ABSTRACT_HTTP_API c_abstract_http_error_t cah_tramp_actor_handler(
    struct AbstractHttpActor *actor, struct AbstractHttpMessage *msg);

/**
 * @brief Attaches streaming download/upload/progress hooks onto a `CAH-REQ-HDL`
 *        using `PROGRAM-POINTER`, subprogram name (`cob_resolve`), or pull
 * mode.
 * @param[in] req_hdl Live `CAH-REQ-HDL`.
 * @param[in] hook_selector `1`=on_chunk, `2`=read_chunk, `3`=on_progress.
 * @param[in] mode `0`=pull/static-upload, `1`=PROGRAM-POINTER, `2`=subprog
 * name.
 * @param[in] prog_ptr Optional COBOL `PROGRAM-POINTER` (`mode == 1`).
 * @param[in] subprog_name Optional 32-char space-padded name (`mode == 2`).
 * @param[in] upload_desc Optional upload payload descriptor (`hook == 2`).
 * @param[in] upload_buf Optional upload payload bytes (`hook == 2`).
 * @param[out] out_err COBOL error wire record.
 * @return C_ABSTRACT_HTTP_SUCCESS or error code.
 */
NO_DISCARD C_ABSTRACT_HTTP_API c_abstract_http_error_t
cah_ffi_req_attach_stream(const cah_handle_wire_t *req_hdl,
                          int32_t hook_selector, int32_t mode,
                          void (*prog_ptr)(void), const char *subprog_name,
                          const cah_buf_desc_wire_t *upload_desc,
                          const char *upload_buf, cah_error_wire_t *out_err);

/* --- High-Level C89 Subsystem Bridge Entry Points (cah_cobol_bridge.c) --- */

/**
 * @brief Initializes the global HTTP transport layer (`transport_global_init`).
 * @param[out] out_err COBOL error wire record.
 * @return C_ABSTRACT_HTTP_SUCCESS or error code.
 */
NO_DISCARD C_ABSTRACT_HTTP_API c_abstract_http_error_t
cah_ffi_global_init(cah_error_wire_t *out_err);

/**
 * @brief Cleans up the global HTTP transport layer
 * (`transport_global_cleanup`).
 * @param[out] out_err COBOL error wire record.
 * @return C_ABSTRACT_HTTP_SUCCESS or error code.
 */
NO_DISCARD C_ABSTRACT_HTTP_API c_abstract_http_error_t
cah_ffi_global_cleanup(cah_error_wire_t *out_err);

/**
 * @brief Allocates, initializes, and registers a `CAH-CONFIG-HDL`.
 * @param[out] out_cfg Populated config handle.
 * @param[out] out_err COBOL error wire record.
 * @return C_ABSTRACT_HTTP_SUCCESS or error code.
 */
NO_DISCARD C_ABSTRACT_HTTP_API c_abstract_http_error_t
cah_ffi_config_create(cah_handle_wire_t *out_cfg, cah_error_wire_t *out_err);

/**
 * @brief Frees and unregisters a `CAH-CONFIG-HDL`.
 * @param[in,out] cfg_hdl Config handle to destroy.
 * @param[out] out_err COBOL error wire record.
 * @return C_ABSTRACT_HTTP_SUCCESS or error code.
 */
NO_DISCARD C_ABSTRACT_HTTP_API c_abstract_http_error_t
cah_ffi_config_destroy(cah_handle_wire_t *cfg_hdl, cah_error_wire_t *out_err);

/**
 * @brief Sets or queries integer/numeric `HttpConfig` fields by field ID.
 * @param[in] cfg_hdl Live `CAH-CONFIG-HDL`.
 * @param[in] is_set Non-zero to set `*io_val`, `0` to read into `*io_val`.
 * @param[in] field_id Numeric config field selector (`1..20`).
 * @param[in,out] io_val Signed 64-bit value written or read.
 * @param[out] out_err COBOL error wire record.
 * @return C_ABSTRACT_HTTP_SUCCESS or error code.
 */
NO_DISCARD C_ABSTRACT_HTTP_API c_abstract_http_error_t cah_ffi_config_int_prop(
    const cah_handle_wire_t *cfg_hdl, int32_t is_set, int32_t field_id,
    int64_t *io_val, cah_error_wire_t *out_err);

/**
 * @brief Sets or queries string/binary `HttpConfig` fields (TLS certs, proxy,
 *        user_agent, SPKI pin) by field ID.
 * @param[in] cfg_hdl Live `CAH-CONFIG-HDL`.
 * @param[in] is_set Non-zero to set from `buf`, `0` to read into `buf`.
 * @param[in] field_id String config field selector (`1..10`).
 * @param[in,out] desc Buffer descriptor.
 * @param[in,out] buf Caller `PIC X` storage.
 * @param[out] out_err COBOL error wire record.
 * @return C_ABSTRACT_HTTP_SUCCESS or error code.
 */
NO_DISCARD C_ABSTRACT_HTTP_API c_abstract_http_error_t cah_ffi_config_str_prop(
    const cah_handle_wire_t *cfg_hdl, int32_t is_set, int32_t field_id,
    cah_buf_desc_wire_t *desc, char *buf, cah_error_wire_t *out_err);

/**
 * @brief Creates and initializes an `HttpClient` from optional
 * `CAH-CONFIG-HDL`.
 * @param[in] cfg_hdl Optional `CAH-CONFIG-HDL` (`slot == 0` uses defaults).
 * @param[in] use_raw_transport Non-zero to bind raw BSD/Winsock HTTP/1.1
 * transport.
 * @param[out] out_cli Populated `CAH-CLIENT-HDL`.
 * @param[out] out_err COBOL error wire record.
 * @return C_ABSTRACT_HTTP_SUCCESS or error code.
 */
NO_DISCARD C_ABSTRACT_HTTP_API c_abstract_http_error_t cah_ffi_client_create(
    const cah_handle_wire_t *cfg_hdl, int32_t use_raw_transport,
    cah_handle_wire_t *out_cli, cah_error_wire_t *out_err);

/**
 * @brief Configures `base_url` and/or attaches a `CAH-JAR-HDL` on a client.
 * @param[in] cli_hdl Live `CAH-CLIENT-HDL`.
 * @param[in] base_desc Optional `CAH-BUF-DESC` for `base_url` (NULL skips).
 * @param[in] base_buf Optional `PIC X` buffer for `base_url`.
 * @param[in] jar_hdl Optional `CAH-JAR-HDL` (`slot == 0` skips).
 * @param[out] out_err COBOL error wire record.
 * @return C_ABSTRACT_HTTP_SUCCESS or error code.
 */
NO_DISCARD C_ABSTRACT_HTTP_API c_abstract_http_error_t cah_ffi_client_configure(
    const cah_handle_wire_t *cli_hdl, const cah_buf_desc_wire_t *base_desc,
    const char *base_buf, const cah_handle_wire_t *jar_hdl,
    cah_error_wire_t *out_err);

/**
 * @brief Cleans up transport state, frees, and unregisters a `CAH-CLIENT-HDL`.
 * @param[in,out] cli_hdl Client handle to destroy.
 * @param[out] out_err COBOL error wire record.
 * @return C_ABSTRACT_HTTP_SUCCESS or error code.
 */
NO_DISCARD C_ABSTRACT_HTTP_API c_abstract_http_error_t
cah_ffi_client_destroy(cah_handle_wire_t *cli_hdl, cah_error_wire_t *out_err);

/**
 * @brief Standalone `HttpHeaders` operations (`create`, `add`, `get`, `count`,
 *        `at`, `remove`, `destroy`).
 * @param[in] op Operation (`1..7`).
 * @param[in,out] hdrs_hdl `CAH-HDRS-HDL` handle.
 * @param[in,out] index_or_count 0-based index (`op==5`) or out count (`op==4`).
 * @param[in,out] key_desc Key buffer descriptor.
 * @param[in,out] key_buf Key `PIC X` buffer.
 * @param[in,out] val_desc Value buffer descriptor.
 * @param[in,out] val_buf Value `PIC X` buffer.
 * @param[out] out_err COBOL error wire record.
 * @return C_ABSTRACT_HTTP_SUCCESS or error code.
 */
NO_DISCARD C_ABSTRACT_HTTP_API c_abstract_http_error_t cah_ffi_headers_op(
    int32_t op, cah_handle_wire_t *hdrs_hdl, uint32_t *index_or_count,
    cah_buf_desc_wire_t *key_desc, char *key_buf, cah_buf_desc_wire_t *val_desc,
    char *val_buf, cah_error_wire_t *out_err);

/**
 * @brief `HttpCookieJar` operations (`create`, `set`, `get`,
 * `parse_set_cookie`, `build_header`, `destroy`).
 * @param[in] op Operation (`1..6`).
 * @param[in,out] jar_hdl `CAH-JAR-HDL` handle.
 * @param[in,out] a_desc First buffer descriptor (name / set-cookie / url).
 * @param[in,out] a_buf First `PIC X` buffer.
 * @param[in,out] b_desc Second buffer descriptor (value / built header).
 * @param[in,out] b_buf Second `PIC X` buffer.
 * @param[out] out_err COBOL error wire record.
 * @return C_ABSTRACT_HTTP_SUCCESS or error code.
 */
NO_DISCARD C_ABSTRACT_HTTP_API c_abstract_http_error_t cah_ffi_cookie_jar_op(
    int32_t op, cah_handle_wire_t *jar_hdl, cah_buf_desc_wire_t *a_desc,
    char *a_buf, cah_buf_desc_wire_t *b_desc, char *b_buf,
    cah_error_wire_t *out_err);

/**
 * @brief RFC 7578 Multipart operations (`parts_create`, `req_add_part`,
 *        `req_add_part_hdr`, `req_flatten`, `parts_destroy`).
 * @param[in] op Operation (`1..5`).
 * @param[in,out] hdl `CAH-PARTS-HDL` (`op==1,5`) or `CAH-REQ-HDL` (`op==2..4`).
 * @param[in] name_desc Field/header name descriptor.
 * @param[in] name_buf Field/header name buffer.
 * @param[in] file_desc Optional filename or header value descriptor.
 * @param[in] file_buf Optional filename or header value buffer.
 * @param[in] ctype_desc Optional MIME content-type descriptor.
 * @param[in] ctype_buf Optional MIME content-type buffer.
 * @param[in] body_desc Optional binary part payload descriptor.
 * @param[in] body_buf Optional binary part payload buffer.
 * @param[out] out_err COBOL error wire record.
 * @return C_ABSTRACT_HTTP_SUCCESS or error code.
 */
NO_DISCARD C_ABSTRACT_HTTP_API c_abstract_http_error_t cah_ffi_multipart_op(
    int32_t op, cah_handle_wire_t *hdl, const cah_buf_desc_wire_t *name_desc,
    const char *name_buf, const cah_buf_desc_wire_t *file_desc,
    const char *file_buf, const cah_buf_desc_wire_t *ctype_desc,
    const char *ctype_buf, const cah_buf_desc_wire_t *body_desc,
    const char *body_buf, cah_error_wire_t *out_err);

/**
 * @brief `HttpRequest` lifecycle & configuration operations (`create`,
 *        `set_method`, `set_url`, `add_hdr`, `set_body`, `set_cancel_flag`,
 *        `destroy`).
 * @param[in] op Operation (`1..7`).
 * @param[in,out] req_hdl `CAH-REQ-HDL` handle.
 * @param[in] int_arg Method enum (`op==2`) or cooperative cancel flag
 * (`op==6`).
 * @param[in] a_desc URL / header-key / body descriptor.
 * @param[in] a_buf URL / header-key / body buffer.
 * @param[in] b_desc Header-value descriptor (`op==4`).
 * @param[in] b_buf Header-value buffer (`op==4`).
 * @param[out] out_err COBOL error wire record.
 * @return C_ABSTRACT_HTTP_SUCCESS or error code.
 */
NO_DISCARD C_ABSTRACT_HTTP_API c_abstract_http_error_t
cah_ffi_request_op(int32_t op, cah_handle_wire_t *req_hdl, int32_t int_arg,
                   const cah_buf_desc_wire_t *a_desc, const char *a_buf,
                   const cah_buf_desc_wire_t *b_desc, const char *b_buf,
                   cah_error_wire_t *out_err);

/**
 * @brief Executes an HTTP request synchronously (`http_client_send` or
 *        `http_raw_send`).
 * @param[in] cli_hdl Live `CAH-CLIENT-HDL`.
 * @param[in] req_hdl Live `CAH-REQ-HDL`.
 * @param[in] force_raw Non-zero to invoke `http_raw_send` directly.
 * @param[out] out_res Populated `CAH-RES-HDL`.
 * @param[out] out_err COBOL error wire record.
 * @return C_ABSTRACT_HTTP_SUCCESS or error code.
 */
NO_DISCARD C_ABSTRACT_HTTP_API c_abstract_http_error_t cah_ffi_send(
    const cah_handle_wire_t *cli_hdl, const cah_handle_wire_t *req_hdl,
    int32_t force_raw, cah_handle_wire_t *out_res, cah_error_wire_t *out_err);

/**
 * @brief `HttpResponse` inspection & teardown (`status`, `body_len`,
 *        `read_body_slice`, `get_hdr`, `hdr_count`, `hdr_at`, `save_file`,
 *        `destroy`).
 * @param[in] op Operation (`1..8`).
 * @param[in,out] res_hdl `CAH-RES-HDL` handle.
 * @param[in,out] io_u32 Status (`1`), body_len (`2`), slice offset (`3`),
 *                header count (`5`), or 0-based header index (`6`).
 * @param[in,out] a_desc Body/key/path descriptor.
 * @param[in,out] a_buf Body/key/path buffer.
 * @param[in,out] b_desc Header value descriptor.
 * @param[in,out] b_buf Header value buffer.
 * @param[out] out_err COBOL error wire record.
 * @return C_ABSTRACT_HTTP_SUCCESS or error code.
 */
NO_DISCARD C_ABSTRACT_HTTP_API c_abstract_http_error_t cah_ffi_response_op(
    int32_t op, cah_handle_wire_t *res_hdl, uint32_t *io_u32,
    cah_buf_desc_wire_t *a_desc, char *a_buf, cah_buf_desc_wire_t *b_desc,
    char *b_buf, cah_error_wire_t *out_err);

/**
 * @brief Multi-request batching & `HttpFuture` lifecycle (`multi_create`,
 *        `multi_add`, `multi_send`, `multi_get_future`, `fut_await`,
 *        `fut_cancel`, `fut_poll`, `fut_take_res`, `fut_destroy`,
 *        `multi_destroy`).
 * @param[in] op Operation (`1..10`).
 * @param[in,out] primary_hdl `CAH-MULTI-HDL` or `CAH-FUT-HDL`.
 * @param[in] aux_hdl `CAH-REQ-HDL` (`op==2`) or `CAH-CLIENT-HDL` (`op==3`).
 * @param[in,out] io_i32 `fail_fast` (`op==3`), `index` (`op==4`), `is_ready`
 *                (`op==7`), or future status (`op==8`).
 * @param[out] out_hdl Output `CAH-FUT-HDL` (`op==4`) or `CAH-RES-HDL`
 * (`op==8`).
 * @param[out] out_err COBOL error wire record.
 * @return C_ABSTRACT_HTTP_SUCCESS or error code.
 */
NO_DISCARD C_ABSTRACT_HTTP_API c_abstract_http_error_t
cah_ffi_multi_op(int32_t op, cah_handle_wire_t *primary_hdl,
                 const cah_handle_wire_t *aux_hdl, int32_t *io_i32,
                 cah_handle_wire_t *out_hdl, cah_error_wire_t *out_err);

/**
 * @brief Request authentication & full 11-operation OAuth 2.0 suite.
 * @param[in] op Auth/OAuth2 selector (`1..3` Basic/Bearer, `10..20` OAuth2).
 * @param[in] req_hdl Optional `CAH-REQ-HDL` (`op==1..18`).
 * @param[in] port Loopback port for `localhost_intercept` (`op==20`).
 * @param[in,out] descs Array of 8 `cah_buf_desc_wire_t` descriptors.
 * @param[in,out] bufs Array of 8 caller `PIC X` buffer pointers.
 * @param[out] out_err COBOL error wire record.
 * @return C_ABSTRACT_HTTP_SUCCESS or error code.
 */
NO_DISCARD C_ABSTRACT_HTTP_API c_abstract_http_error_t cah_ffi_auth_oauth2_op(
    int32_t op, const cah_handle_wire_t *req_hdl, uint16_t port,
    cah_buf_desc_wire_t *descs, char **bufs, cah_error_wire_t *out_err);

/**
 * @brief Pointer-free COBOL-68..85 entry point for `cah_ffi_auth_oauth2_op`
 *        accepting 8 contiguous fixed-stride `PIC X(stride)` slots.
 * @param[in] op Auth/OAuth2 selector (`1..3` Basic/Bearer, `10..20` OAuth2).
 * @param[in] req_hdl Optional `CAH-REQ-HDL` (`op==1..18`).
 * @param[in] port Loopback port for `localhost_intercept` (`op==20`).
 * @param[in] stride Byte stride of each of the 8 slots in `flat_bufs`.
 * @param[in,out] descs Contiguous array of 8 `cah_buf_desc_wire_t` records.
 * @param[in,out] flat_bufs Contiguous `8 * stride` byte buffer.
 * @param[out] out_err COBOL error wire record.
 * @return C_ABSTRACT_HTTP_SUCCESS or error code.
 */
NO_DISCARD C_ABSTRACT_HTTP_API c_abstract_http_error_t
cah_ffi_oauth2_flat(int32_t op, const cah_handle_wire_t *req_hdl, uint16_t port,
                    uint32_t stride, cah_buf_desc_wire_t *descs,
                    char *flat_bufs, cah_error_wire_t *out_err);

/**
 * @brief RFC 6455 WebSocket operations (`init`, `clear_tls_hooks`, `sync_loop`,
 *        `async_connect`, `async_register`, `send`, `send_async`, `poll`,
 *        `close`, `free`).
 * @param[in] op Operation (`1..10`).
 * @param[in,out] ws_hdl `CAH-WS-HDL` handle.
 * @param[in] cli_hdl Optional `CAH-CLIENT-HDL`.
 * @param[in] req_hdl Optional `CAH-REQ-HDL`.
 * @param[in] int_arg Masking flag (`1`), opcode (`6,7`), or close status (`9`).
 * @param[in,out] desc Subprotocol / frame payload descriptor.
 * @param[in,out] buf Subprotocol / frame payload buffer.
 * @param[out] out_ev Optional polled event metadata (`op==8`).
 * @param[out] out_err COBOL error wire record.
 * @return C_ABSTRACT_HTTP_SUCCESS or error code.
 */
NO_DISCARD C_ABSTRACT_HTTP_API c_abstract_http_error_t cah_ffi_ws_op(
    int32_t op, cah_handle_wire_t *ws_hdl, const cah_handle_wire_t *cli_hdl,
    const cah_handle_wire_t *req_hdl, int32_t int_arg,
    cah_buf_desc_wire_t *desc, char *buf, cah_event_wire_t *out_ev,
    cah_error_wire_t *out_err);

/**
 * @brief W3C Server-Sent Events operations (`init`, `sync_loop`,
 *        `async_register`, `poll`, `free`).
 * @param[in] op Operation (`1..5`).
 * @param[in,out] sse_hdl `CAH-SSE-HDL` handle.
 * @param[in] cli_hdl Optional `CAH-CLIENT-HDL`.
 * @param[in] req_hdl Optional `CAH-REQ-HDL`.
 * @param[in] retry_ms Initial reconnect timeout in ms (`op==1`).
 * @param[in,out] desc `last_event_id` (`1`) or event `data` (`4`) descriptor.
 * @param[in,out] buf `last_event_id` (`1`) or event `data` (`4`) buffer.
 * @param[out] out_ev Optional polled SSE event metadata (`op==4`).
 * @param[out] out_err COBOL error wire record.
 * @return C_ABSTRACT_HTTP_SUCCESS or error code.
 */
NO_DISCARD C_ABSTRACT_HTTP_API c_abstract_http_error_t cah_ffi_sse_op(
    int32_t op, cah_handle_wire_t *sse_hdl, const cah_handle_wire_t *cli_hdl,
    const cah_handle_wire_t *req_hdl, int32_t retry_ms,
    cah_buf_desc_wire_t *desc, char *buf, cah_event_wire_t *out_ev,
    cah_error_wire_t *out_err);

/**
 * @brief Execution & Concurrency Modality operations covering EventLoop,
 *        Mutex/Cond/ThreadPool/TLS, Coroutine, MessageBus/Actor, Process/IPC,
 *        and CMP adapters (`CAHLOOP`, `CAHTHRD`, `CAHCORO`, `CAHACT`,
 *        `CAHPROC`, `CAHCMP`).
 * @param[in] group Subsystem (`1`=loop, `2`=thrd, `3`=coro, `4`=actor,
 *                  `5`=proc, `6`=cmp).
 * @param[in] op Group-specific operation code.
 * @param[in,out] hdl_a Primary handle.
 * @param[in,out] hdl_b Secondary handle.
 * @param[in,out] hdl_c Tertiary handle.
 * @param[in,out] io_i64 Signed 64-bit parameter/result slot.
 * @param[in,out] io_i32 Signed 32-bit parameter/result slot.
 * @param[in,out] desc Optional buffer descriptor (IPC / actor name).
 * @param[in,out] buf Optional `PIC X` buffer.
 * @param[out] out_err COBOL error wire record.
 * @return C_ABSTRACT_HTTP_SUCCESS or error code.
 */
NO_DISCARD C_ABSTRACT_HTTP_API c_abstract_http_error_t
cah_ffi_modality_op(int32_t group, int32_t op, cah_handle_wire_t *hdl_a,
                    cah_handle_wire_t *hdl_b, cah_handle_wire_t *hdl_c,
                    int64_t *io_i64, int32_t *io_i32, cah_buf_desc_wire_t *desc,
                    char *buf, cah_error_wire_t *out_err);

/* --- Era-I Shared Communication Dispatcher (cah_cobol_comm60.c) --- */

/**
 * @brief Synchronizes and executes an Era-I (`COBOL-60`..`COBOL-65`) operation
 *        against a `cah_comm60_area_t` shared communication block.
 * @param[in,out] comm Shared Era-I communication block.
 * @return C_ABSTRACT_HTTP_SUCCESS or normalized error code.
 */
NO_DISCARD C_ABSTRACT_HTTP_API c_abstract_http_error_t
cah_comm60_exec(cah_comm60_area_t *comm);

#ifdef __cplusplus
}
#endif /* __cplusplus */

#endif /* COBOL_ABSTRACT_HTTP_BRIDGE_H */
/** @} */
