/**
 * @file c_abstract_http_cobol_shim.h
 * @brief Strict ISO C89 COBOL ABI shim declarations.
 * @defgroup cobol_shim_c_abstract_http COBOL C89 ABI Shims
 * @{
 */
#ifndef CDD_COBOL_SHIM_C_ABSTRACT_HTTP_H
#define CDD_COBOL_SHIM_C_ABSTRACT_HTTP_H

#ifdef __cplusplus
extern "C" {
#endif /* __cplusplus */

/* clang-format off */
#include <stddef.h>
/* clang-format on */

#if defined(_MSC_VER)
/** @brief Portable 64-bit signed integer for COBOL ABI shims. */
typedef __int64 cdd_cob_i64;
/** @brief Portable 64-bit unsigned integer for COBOL ABI shims. */
typedef unsigned __int64 cdd_cob_u64;
#elif defined(__GNUC__) || defined(__clang__)
/** @brief Portable 64-bit signed integer for COBOL ABI shims. */
__extension__ typedef long long cdd_cob_i64;
/** @brief Portable 64-bit unsigned integer for COBOL ABI shims. */
__extension__ typedef unsigned long long cdd_cob_u64;
#else
/** @brief Portable 64-bit signed integer for COBOL ABI shims. */
typedef long cdd_cob_i64;
/** @brief Portable 64-bit unsigned integer for COBOL ABI shims. */
typedef unsigned long cdd_cob_u64;
#endif

/**
 * @brief Copies a NUL-terminated C string into a space-padded COBOL PIC X
 * buffer.
 * @param[in] c_str Optional source C string (NULL space-fills cob_buf).
 * @param[out] cob_buf Destination COBOL PIC X character buffer.
 * @param[in] cob_len Capacity of cob_buf in bytes.
 * @return 0 on success, or -1 if cob_buf is NULL.
 */
int cdd_cobol_str_to_pic_x(const char *c_str, char *cob_buf,
                           unsigned int cob_len);

/**
 * @brief ABI layout mirror for C struct HttpHeader.
 */
struct HttpHeader {
  char *key;   /**< Field key. */
  char *value; /**< Field value. */
};

/**
 * @brief ABI layout mirror for C struct HttpHeaders.
 */
struct HttpHeaders {
  struct HttpHeader *headers; /**< Field headers. */
  size_t count;               /**< Field count. */
  size_t capacity;            /**< Field capacity. */
};

/**
 * @brief ABI layout mirror for C struct HttpPart.
 */
struct HttpPart {
  char *name;                 /**< Field name. */
  char *filename;             /**< Field filename. */
  char *content_type;         /**< Field content_type. */
  struct HttpHeaders headers; /**< Field headers. */
  void *data;                 /**< Field data. */
  size_t data_len;            /**< Field data_len. */
};

/**
 * @brief ABI layout mirror for C struct HttpParts.
 */
struct HttpParts {
  struct HttpPart *parts; /**< Field parts. */
  size_t count;           /**< Field count. */
  size_t capacity;        /**< Field capacity. */
};

/**
 * @brief ABI layout mirror for C struct HttpRequest.
 */
struct HttpRequest {
  char *url;                   /**< Field url. */
  int method;                  /**< Field method. */
  struct HttpHeaders headers;  /**< Field headers. */
  void *body;                  /**< Field body. */
  size_t body_len;             /**< Field body_len. */
  struct HttpParts parts;      /**< Field parts. */
  void (*on_chunk)(void);      /**< Field on_chunk. */
  void *on_chunk_user_data;    /**< Field on_chunk_user_data. */
  void (*read_chunk)(void);    /**< Field read_chunk. */
  void *read_chunk_user_data;  /**< Field read_chunk_user_data. */
  size_t expected_body_len;    /**< Field expected_body_len. */
  void (*on_progress)(void);   /**< Field on_progress. */
  void *on_progress_user_data; /**< Field on_progress_user_data. */
  const int *cancel_token;     /**< Field cancel_token. */
  void *ws_ctx;                /**< Field ws_ctx. */
  void *sse_ctx;               /**< Field sse_ctx. */
};

/**
 * @brief ABI layout mirror for C struct HttpResponse.
 */
struct HttpResponse {
  int status_code;            /**< Field status_code. */
  struct HttpHeaders headers; /**< Field headers. */
  void *body;                 /**< Field body. */
  size_t body_len;            /**< Field body_len. */
};

/**
 * @brief ABI layout mirror for C struct HttpCookie.
 */
struct HttpCookie {
  char *name;      /**< Field name. */
  char *value;     /**< Field value. */
  char *domain;    /**< Field domain. */
  char *path;      /**< Field path. */
  char *same_site; /**< Field same_site. */
  long expires;    /**< Field expires. */
  int secure;      /**< Field secure. */
  int http_only;   /**< Field http_only. */
};

/**
 * @brief ABI layout mirror for C struct HttpCookieJar.
 */
struct HttpCookieJar {
  struct HttpCookie *cookies; /**< Field cookies. */
  size_t count;               /**< Field count. */
  size_t capacity;            /**< Field capacity. */
};

/**
 * @brief ABI layout mirror for C struct ModalityContext.
 */
struct ModalityContext {
  int modality;       /**< Field modality. */
  void *internal_ctx; /**< Field internal_ctx. */
};

/**
 * @brief ABI layout mirror for C struct HttpFuture.
 */
struct HttpFuture {
  int is_ready;                  /**< Field is_ready. */
  int error_code;                /**< Field error_code. */
  struct HttpResponse *response; /**< Field response. */
  void *internal_state;          /**< Field internal_state. */
};

/**
 * @brief ABI layout mirror for C struct HttpMultiRequest.
 */
struct HttpMultiRequest {
  struct HttpRequest **requests; /**< Field requests. */
  size_t count;                  /**< Field count. */
  size_t capacity;               /**< Field capacity. */
};

/**
 * @brief ABI layout mirror for C struct HttpConfig.
 */
struct HttpConfig {
  long timeout_ms;                  /**< Field timeout_ms. */
  long connect_timeout_ms;          /**< Field connect_timeout_ms. */
  long read_timeout_ms;             /**< Field read_timeout_ms. */
  long write_timeout_ms;            /**< Field write_timeout_ms. */
  int verify_peer;                  /**< Field verify_peer. */
  int verify_host;                  /**< Field verify_host. */
  int follow_redirects;             /**< Field follow_redirects. */
  char *user_agent;                 /**< Field user_agent. */
  char *proxy_url;                  /**< Field proxy_url. */
  char *proxy_username;             /**< Field proxy_username. */
  char *proxy_password;             /**< Field proxy_password. */
  int retry_count;                  /**< Field retry_count. */
  int retry_policy;                 /**< Field retry_policy. */
  struct HttpCookieJar *cookie_jar; /**< Field cookie_jar. */
  int modality;                     /**< Field modality. */
  size_t min_threads;               /**< Field min_threads. */
  size_t max_threads;               /**< Field max_threads. */
  unsigned int version_mask;        /**< Field version_mask. */
  unsigned int tls_version_mask;    /**< Field tls_version_mask. */
  int http3_fallback;               /**< Field http3_fallback. */
  char *ca_path;                    /**< Field ca_path. */
  unsigned char *ca_buffer;         /**< Field ca_buffer. */
  size_t ca_buffer_len;             /**< Field ca_buffer_len. */
  char *client_cert_path;           /**< Field client_cert_path. */
  char *client_key_path;            /**< Field client_key_path. */
  char *cert_pin_sha256;            /**< Field cert_pin_sha256. */
  int keep_alive_enabled;           /**< Field keep_alive_enabled. */
  long keep_alive_idle_ms;          /**< Field keep_alive_idle_ms. */
  size_t max_idle_conns;            /**< Field max_idle_conns. */
};

/**
 * @brief ABI layout mirror for C struct HttpClient.
 */
struct HttpClient {
  void *transport;          /**< Field transport. */
  void (*send)(void);       /**< Field send. */
  void (*send_multi)(void); /**< Field send_multi. */
  char *base_url;           /**< Field base_url. */
  struct HttpConfig config; /**< Field config. */
  void *loop;               /**< Field loop. */
  void *thread_pool;        /**< Field thread_pool. */
  void *message_bus;        /**< Field message_bus. */
  int use_multiprocess_ipc; /**< Field use_multiprocess_ipc. */
};

/**
 * @brief ABI layout mirror for C struct CmpAppConfig.
 */
struct CmpAppConfig {
  int modality;       /**< Field modality. */
  size_t min_threads; /**< Field min_threads. */
  size_t max_threads; /**< Field max_threads. */
};

/**
 * @brief ABI layout mirror for C struct CmpProgressBinding.
 */
struct CmpProgressBinding {
  void *ui_component;            /**< Field ui_component. */
  void (*update_progress)(void); /**< Field update_progress. */
  int cancel_requested;          /**< Field cancel_requested. */
  void *framework_cb;            /**< Field framework_cb. */
  void *context;                 /**< Field context. */
};

/**
 * @brief ABI layout mirror for C struct HttpLoopHooks.
 */
struct HttpLoopHooks {
  void *external_context;     /**< Field external_context. */
  void (*add_fd)(void);       /**< Field add_fd. */
  void (*mod_fd)(void);       /**< Field mod_fd. */
  void (*remove_fd)(void);    /**< Field remove_fd. */
  void (*add_timer)(void);    /**< Field add_timer. */
  void (*cancel_timer)(void); /**< Field cancel_timer. */
  void (*wakeup)(void);       /**< Field wakeup. */
};

/**
 * @brief ABI layout mirror for C struct AbstractHttpThreadPoolHooks.
 */
struct AbstractHttpThreadPoolHooks {
  void *external_context; /**< Field external_context. */
  void (*push)(void);     /**< Field push. */
};

/**
 * @brief ABI layout mirror for C struct AbstractHttpCoroutineHooks.
 */
struct AbstractHttpCoroutineHooks {
  void (*init)(void);    /**< Field init. */
  void (*free)(void);    /**< Field free. */
  void (*resume)(void);  /**< Field resume. */
  void (*yield)(void);   /**< Field yield. */
  void (*is_done)(void); /**< Field is_done. */
};

/**
 * @brief ABI layout mirror for C struct AbstractHttpMessage.
 */
struct AbstractHttpMessage {
  int type;       /**< Field type. */
  void *payload;  /**< Field payload. */
  void *sender;   /**< Field sender. */
  void *receiver; /**< Field receiver. */
};

/**
 * @brief ABI layout mirror for C struct AbstractHttpActorHooks.
 */
struct AbstractHttpActorHooks {
  void (*bus_init)(void);        /**< Field bus_init. */
  void (*bus_free)(void);        /**< Field bus_free. */
  void (*bus_process)(void);     /**< Field bus_process. */
  void (*actor_spawn)(void);     /**< Field actor_spawn. */
  void (*actor_send)(void);      /**< Field actor_send. */
  void (*actor_get_state)(void); /**< Field actor_get_state. */
  void (*actor_get_name)(void);  /**< Field actor_get_name. */
};

/**
 * @brief ABI layout mirror for C struct AbstractHttpIpcPipe.
 */
struct AbstractHttpIpcPipe {
  void *read_handle;  /**< Field read_handle. */
  void *write_handle; /**< Field write_handle. */
};

/**
 * @brief ABI layout mirror for C struct AbstractHttpProcessHooks.
 */
struct AbstractHttpProcessHooks {
  void (*spawn)(void);         /**< Field spawn. */
  void (*wait_and_free)(void); /**< Field wait_and_free. */
  void (*ipc_write)(void);     /**< Field ipc_write. */
  void (*ipc_read)(void);      /**< Field ipc_read. */
};

/**
 * @brief ABI layout mirror for C struct HttpRawTlsHooks.
 */
struct HttpRawTlsHooks {
  void *provider_data;     /**< Field provider_data. */
  void (*open)(void);      /**< Field open. */
  void (*handshake)(void); /**< Field handshake. */
  void (*read)(void);      /**< Field read. */
  void (*write)(void);     /**< Field write. */
  void (*close)(void);     /**< Field close. */
};

/**
 * @brief ABI layout mirror for C struct c_abstract_http_ws_event.
 */
struct c_abstract_http_ws_event {
  int opcode;                   /**< Field opcode. */
  const unsigned char *payload; /**< Field payload. */
  size_t payload_len;           /**< Field payload_len. */
  int is_fin;                   /**< Field is_fin. */
};

/**
 * @brief ABI layout mirror for C struct c_abstract_http_ws_config.
 */
struct c_abstract_http_ws_config {
  const char **custom_headers; /**< Field custom_headers. */
  const char *subprotocols;    /**< Field subprotocols. */
  int masking_preference;      /**< Field masking_preference. */
};

/**
 * @brief ABI layout mirror for C struct c_abstract_http_sse_event.
 */
struct c_abstract_http_sse_event {
  const char *id;    /**< Field id. */
  const char *event; /**< Field event. */
  const char *data;  /**< Field data. */
  size_t data_len;   /**< Field data_len. */
};

/**
 * @brief ABI layout mirror for C struct c_abstract_http_sse_config.
 */
struct c_abstract_http_sse_config {
  const char *last_event_id; /**< Field last_event_id. */
  int retry_timeout_ms;      /**< Field retry_timeout_ms. */
};

#ifdef __cplusplus
}
#endif /* __cplusplus */

#endif /* CDD_COBOL_SHIM_C_ABSTRACT_HTTP_H */
/** @} */
