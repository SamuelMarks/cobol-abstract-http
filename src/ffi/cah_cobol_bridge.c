/**
 * @file cah_cobol_bridge.c
 * @brief Strict ISO C89 buffer marshaling, error normalization, and complete
 *        subsystem FFI entry points for cobol-abstract-http.
 * @ingroup cah_cobol_bridge
 */

/* clang-format off */
#include "cah_cobol_bridge.h"
#include <errno.h>
#include <signal.h>
#include <stdlib.h>
#include <string.h>
/* clang-format on */

/**
 * @brief Wrapper pairing `HttpClient` with transport mode ownership metadata.
 */
typedef struct cah_client_wrap {
  struct HttpClient client; /**< Embedded upstream HTTP client */
  int is_raw_transport;     /**< Non-zero when bound to `http_raw_*` */
  cah_handle_wire_t jar_h;  /**< Attached cookie jar handle for gen check */
} cah_client_wrap_t;

/**
 * @brief Wrapper pairing `HttpRequest` with persistent callback bindings and
 *        cooperative cancellation storage.
 */
typedef struct cah_req_wrap {
  struct HttpRequest req;         /**< Embedded upstream HTTP request */
  cah_cb_binding_t on_chunk_cb;   /**< Download chunk callback state */
  cah_cb_binding_t read_chunk_cb; /**< Upload chunk callback state */
  cah_cb_binding_t progress_cb;   /**< Transfer progress callback state */
  volatile int cancel_flag;       /**< Persistent cancel token target */
} cah_req_wrap_t;

/**
 * @brief Wrapper managing an `HttpMultiRequest` batch and its `HttpFuture`s.
 */
typedef struct cah_multi_wrap {
  struct HttpMultiRequest multi; /**< Upstream multi-request array */
  struct HttpFuture **futures;   /**< Allocated array of future pointers */
  size_t futures_count;          /**< Number of futures in `futures` */
  cah_cb_binding_t progress_cb;  /**< Multi-transfer progress binding */
} cah_multi_wrap_t;

/**
 * @brief Wrapper managing a single `HttpFuture` reference in a multi batch.
 */
typedef struct cah_fut_wrap {
  struct HttpFuture *fut; /**< Pointer to upstream `HttpFuture` */
} cah_fut_wrap_t;

/**
 * @brief Wrapper managing an RFC 6455 WebSocket session and callback state.
 */
typedef struct cah_ws_wrap {
  cah_req_wrap_t *req_wrap;           /**< Associated request wrapper */
  struct c_abstract_http_ws_config c; /**< WebSocket configuration */
  char *subproto_str;                 /**< Owned subprotocols C string */
  cah_cb_binding_t cb;                /**< Callback/pull binding */
  volatile int exit_flag;             /**< Sync loop exit flag */
} cah_ws_wrap_t;

/**
 * @brief Wrapper managing a W3C Server-Sent Events session and callback state.
 */
typedef struct cah_sse_wrap {
  cah_req_wrap_t *req_wrap;            /**< Associated request wrapper */
  struct c_abstract_http_sse_config c; /**< SSE configuration */
  char *last_id_str;                   /**< Owned Last-Event-ID C string */
  cah_cb_binding_t cb;                 /**< Callback/pull binding */
  volatile int exit_flag;              /**< Sync loop exit flag */
} cah_sse_wrap_t;

/**
 * @brief Wrapper managing a `ModalityEventLoop` and FD/timer callback bindings.
 */
typedef struct cah_loop_wrap {
  struct ModalityEventLoop *loop; /**< Upstream event loop handle */
  cah_cb_binding_t fd_cb;         /**< Socket readiness callback binding */
  cah_cb_binding_t timer_cb;      /**< Timer expiration callback binding */
} cah_loop_wrap_t;

/**
 * @brief Wrapper managing an `AbstractHttpThreadPool` and worker task binding.
 */
typedef struct cah_pool_wrap {
  struct AbstractHttpThreadPool *pool; /**< Upstream thread pool */
  cah_cb_binding_t task_cb;            /**< Worker task callback binding */
  int32_t submitted_count;             /**< Submitted task counter */
} cah_pool_wrap_t;

/**
 * @brief Wrapper managing an `AbstractHttpTlsKey` and integer slot storage.
 */
typedef struct cah_tls_wrap {
  struct AbstractHttpTlsKey *key; /**< Upstream thread-local key */
  int64_t stored_val;             /**< Thread-local 64-bit value slot */
} cah_tls_wrap_t;

/**
 * @brief Wrapper managing an `AbstractHttpCoroutine` and entry binding.
 */
typedef struct cah_coro_wrap {
  struct AbstractHttpCoroutine *coro; /**< Upstream coroutine handle */
  cah_cb_binding_t cb;                /**< Coroutine entry binding */
} cah_coro_wrap_t;

/**
 * @brief Wrapper managing an `AbstractHttpActor` and message handler binding.
 */
typedef struct cah_actor_wrap {
  struct AbstractHttpActor *actor; /**< Upstream actor handle */
  cah_cb_binding_t cb;             /**< Actor mailbox handler binding */
  char **payloads;                 /**< Retained message payload buffers */
  size_t payload_cnt;              /**< Active count in `payloads` */
  size_t payload_cap;              /**< Allocated slot cap of `payloads` */
} cah_actor_wrap_t;

/**
 * @brief Combines primary and cleanup errors without discarding `NO_DISCARD`.
 * @param[in] primary Primary status code.
 * @param[in] secondary Secondary status code.
 * @return `primary` if non-zero, else `secondary`.
 */
static NO_DISCARD c_abstract_http_error_t cah_keep_err(
    c_abstract_http_error_t primary, c_abstract_http_error_t secondary) {
  return (primary != C_ABSTRACT_HTTP_SUCCESS) ? primary : secondary;
}

/**
 * @brief Pads a fixed-width COBOL `PIC X` field from an optional C string.
 * @param[out] dst Destination character array.
 * @param[in] cap Capacity of `dst` in bytes.
 * @param[in] src Optional NUL-terminated source string.
 * @return C_ABSTRACT_HTTP_SUCCESS.
 */
static NO_DISCARD c_abstract_http_error_t cah_pad_fixed(char *dst, size_t cap,
                                                        const char *src) {
  size_t n = 0;
  memset(dst, ' ', cap);
  if (src != NULL) {
    n = strlen(src);
    if (n > cap) {
      n = cap;
    }
    if (n > 0) {
      memcpy(dst, src, n);
    }
  }
  return C_ABSTRACT_HTTP_SUCCESS;
}

/**
 * @brief Replaces a heap-allocated `char *` field using
 * `c_abstract_http_strdup`.
 * @param[in,out] slot Pointer to `char *` field to replace.
 * @param[in] new_val New NUL-terminated string (or NULL to clear).
 * @return C_ABSTRACT_HTTP_SUCCESS or C_ABSTRACT_HTTP_ERR_NOMEM.
 */
static NO_DISCARD c_abstract_http_error_t cah_replace_str(char **slot,
                                                          const char *new_val) {
  void *raw = NULL;
  if (new_val != NULL) {
    size_t n = strlen(new_val);
    c_abstract_http_error_t rc = cah_bridge_alloc(n + 1u, &raw);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return rc;
    }
    memcpy(raw, new_val, n + 1u);
  }
  if (*slot != NULL) {
    free(*slot);
  }
  *slot = (char *)raw;
  return C_ABSTRACT_HTTP_SUCCESS;
}

/**
 * @brief Deep-copies an `HttpConfig` structure onto `dst`.
 * @param[out] dst Initialized destination `HttpConfig`.
 * @param[in] src Source `HttpConfig`.
 * @return C_ABSTRACT_HTTP_SUCCESS or C_ABSTRACT_HTTP_ERR_NOMEM.
 */
static NO_DISCARD c_abstract_http_error_t
cah_copy_config(struct HttpConfig *dst, const struct HttpConfig *src) {
  c_abstract_http_error_t rc;
  dst->timeout_ms = src->timeout_ms;
  dst->connect_timeout_ms = src->connect_timeout_ms;
  dst->read_timeout_ms = src->read_timeout_ms;
  dst->write_timeout_ms = src->write_timeout_ms;
  dst->verify_peer = src->verify_peer;
  dst->verify_host = src->verify_host;
  dst->follow_redirects = src->follow_redirects;
  dst->retry_count = src->retry_count;
  dst->retry_policy = src->retry_policy;
  dst->cookie_jar = src->cookie_jar;
  dst->modality = src->modality;
  dst->min_threads = src->min_threads;
  dst->max_threads = src->max_threads;
  dst->version_mask = src->version_mask;
  dst->tls_version_mask = src->tls_version_mask;
  dst->http3_fallback = src->http3_fallback;
  dst->keep_alive_enabled = src->keep_alive_enabled;
  dst->keep_alive_idle_ms = src->keep_alive_idle_ms;
  dst->max_idle_conns = src->max_idle_conns;

  rc = cah_replace_str(&dst->user_agent, src->user_agent);
  if (rc == C_ABSTRACT_HTTP_SUCCESS) {
    rc = cah_replace_str(&dst->proxy_url, src->proxy_url);
  }
  if (rc == C_ABSTRACT_HTTP_SUCCESS) {
    rc = cah_replace_str(&dst->proxy_username, src->proxy_username);
  }
  if (rc == C_ABSTRACT_HTTP_SUCCESS) {
    rc = cah_replace_str(&dst->proxy_password, src->proxy_password);
  }
  if (rc == C_ABSTRACT_HTTP_SUCCESS) {
    rc = cah_replace_str(&dst->ca_path, src->ca_path);
  }
  if (rc == C_ABSTRACT_HTTP_SUCCESS) {
    rc = cah_replace_str(&dst->client_cert_path, src->client_cert_path);
  }
  if (rc == C_ABSTRACT_HTTP_SUCCESS) {
    rc = cah_replace_str(&dst->client_key_path, src->client_key_path);
  }
  if (rc == C_ABSTRACT_HTTP_SUCCESS) {
    rc = cah_replace_str(&dst->cert_pin_sha256, src->cert_pin_sha256);
  }
  if (rc == C_ABSTRACT_HTTP_SUCCESS && src->ca_buffer != NULL) {
    void *cbuf = NULL;
    rc = cah_bridge_alloc(src->ca_buffer_len, &cbuf);
    if (rc == C_ABSTRACT_HTTP_SUCCESS) {
      free(dst->ca_buffer);
      memcpy(cbuf, src->ca_buffer, src->ca_buffer_len);
      dst->ca_buffer = (unsigned char *)cbuf;
      dst->ca_buffer_len = src->ca_buffer_len;
    }
  }
  return rc;
}

NO_DISCARD c_abstract_http_error_t cah_normalize_error(
    c_abstract_http_error_t err, int32_t *out_cob_code, int16_t *out_category) {
  int e = (int)err;
  int32_t code = -3;
  int16_t cat = 3;

  if (out_cob_code == NULL || out_category == NULL) {
    return C_ABSTRACT_HTTP_ERR_INVAL;
  }

  if (e == 0) {
    code = 0;
    cat = 0;
  } else if (e == -1) {
    code = -1;
    cat = 1;
  } else if (e == -2) {
    code = -2;
    cat = 2;
  } else if (e == -3) {
    code = -3;
    cat = 3;
  } else if (e == -4) {
    code = -4;
    cat = 1;
  } else if (e == -5) {
    code = -5;
    cat = 6;
  } else if (e == -6) {
    code = -6;
    cat = 8;
  } else if (e == -1001 || e == -1002 || e == -1003 || e == -1005) {
    code = (int32_t)e;
    cat = 4;
  } else if (e == -1004) {
    code = -1004;
    cat = 2;
  } else if (e <= -2001 && e >= -2009) {
    code = (int32_t)e;
    cat = (e == -2007) ? (int16_t)2 : (int16_t)1;
  } else {
    int mag = (e < 0 && e > -1000) ? -e : e;
    if (mag == EACCES || e == -1101) {
      code = CAH_COB_ERR_ACCES;
      cat = 5;
    } else if (mag == EEXIST || e == -1102) {
      code = CAH_COB_ERR_EXIST;
      cat = 1;
    } else if (mag == ELOOP || e == -1103) {
      code = CAH_COB_ERR_LOOP;
      cat = 4;
    } else if (mag == EMSGSIZE || e == -1104) {
      code = CAH_COB_ERR_MSGSIZE;
      cat = 4;
    } else if (mag == 61 || mag == 111 || e == -1105) {
      code = CAH_COB_ERR_CONNREFUSED;
      cat = 3;
    } else if (mag == 65 || mag == 113 || e == -1106) {
      code = CAH_COB_ERR_HOSTUNREACH;
      cat = 3;
    } else if (mag == 89 || mag == 125 || e == -1107) {
      code = CAH_COB_ERR_CANCELED;
      cat = 7;
    }
  }

  *out_cob_code = code;
  *out_category = cat;
  return C_ABSTRACT_HTTP_SUCCESS;
}

/**
 * @brief Returns a default human-readable message for a normalized COBOL code.
 * @param[in] cob_code Normalized `CAH-ERR-*` code.
 * @param[out] out_msg Receives static diagnostic string.
 * @return C_ABSTRACT_HTTP_SUCCESS.
 */
static NO_DISCARD c_abstract_http_error_t
cah_default_err_msg(int32_t cob_code, const char **out_msg) {
  switch (cob_code) {
  case 0:
    *out_msg = "OK";
    break;
  case -1:
    *out_msg = "Invalid argument";
    break;
  case -2:
    *out_msg = "Out of memory";
    break;
  case -4:
    *out_msg = "Operation not supported";
    break;
  case -5:
    *out_msg = "Operation timed out";
    break;
  case -6:
    *out_msg = "Underlying OS syscall failed";
    break;
  case -1001:
    *out_msg = "WebSocket framing violation";
    break;
  case -1002:
    *out_msg = "WebSocket handshake failed";
    break;
  case -1003:
    *out_msg = "SSE stream parse error";
    break;
  case -1004:
    *out_msg = "SSE stream buffer limit exceeded";
    break;
  case -1005:
    *out_msg = "WebSocket connection closed";
    break;
  case CAH_COB_ERR_ACCES:
    *out_msg = "Permission or TLS verification denied";
    break;
  case CAH_COB_ERR_EXIST:
    *out_msg = "Resource already exists";
    break;
  case CAH_COB_ERR_LOOP:
    *out_msg = "Redirect loop limit exceeded";
    break;
  case CAH_COB_ERR_MSGSIZE:
    *out_msg = "Message or frame exceeds maximum size";
    break;
  case CAH_COB_ERR_CONNREFUSED:
    *out_msg = "Remote connection refused";
    break;
  case CAH_COB_ERR_HOSTUNREACH:
    *out_msg = "Destination host unreachable";
    break;
  case CAH_COB_ERR_CANCELED:
    *out_msg = "Operation canceled";
    break;
  case CAH_COB_ERR_NULL_HANDLE:
    *out_msg = "Null or uninitialized handle";
    break;
  case CAH_COB_ERR_BAD_TAG:
    *out_msg = "Handle or buffer magic tag mismatch";
    break;
  case CAH_COB_ERR_STALE_GEN:
    *out_msg = "Stale handle generation";
    break;
  case CAH_COB_ERR_BUF_TRUNCATED:
    *out_msg = "Caller buffer truncated";
    break;
  case CAH_COB_ERR_INVALID_LEN:
    *out_msg = "Buffer length exceeds capacity";
    break;
  case CAH_COB_ERR_CALLBACK:
    *out_msg = "COBOL callback execution failed";
    break;
  case CAH_COB_ERR_REGISTRY_FULL:
    *out_msg = "Handle registry capacity exhausted";
    break;
  case CAH_COB_ERR_UTF8_INVAL:
    *out_msg = "Invalid UTF-8 byte sequence";
    break;
  case CAH_COB_ERR_QUEUE_EMPTY:
    *out_msg = "Pull event queue is empty";
    break;
  default:
    *out_msg = "Network or I/O failure";
    break;
  }
  return C_ABSTRACT_HTTP_SUCCESS;
}

NO_DISCARD c_abstract_http_error_t cah_wire_set_error(
    cah_error_wire_t *out_err, int32_t cob_code, int32_t http_status,
    uint32_t detail_len, const char *op, const char *msg) {
  int32_t norm_code = 0;
  int16_t cat = 0;
  const char *def_msg = "OK";
  c_abstract_http_error_t rc;

  if (out_err == NULL) {
    return C_ABSTRACT_HTTP_SUCCESS;
  }
  rc = cah_normalize_error((c_abstract_http_error_t)cob_code, &norm_code, &cat);
  if (cob_code <= -2001 && cob_code >= -2009) {
    norm_code = cob_code;
    cat = (cob_code == CAH_COB_ERR_REGISTRY_FULL) ? (int16_t)2 : (int16_t)1;
  }

  rc = cah_keep_err(rc, cah_default_err_msg(norm_code, &def_msg));
  memcpy(out_err->tag, "CAHERR01", 8);
  out_err->code = norm_code;
  out_err->category = cat;
  out_err->reserved = 0;
  out_err->http_status = http_status;
  out_err->detail_len = detail_len;
  rc = cah_keep_err(rc, cah_pad_fixed(out_err->op, sizeof(out_err->op), op));
  rc = cah_keep_err(
      rc, cah_pad_fixed(out_err->msg, sizeof(out_err->msg),
                        (msg != NULL && msg[0] != '\0') ? msg : def_msg));
  return rc;
}

NO_DISCARD c_abstract_http_error_t cah_wire_from_c_err(
    cah_error_wire_t *out_err, c_abstract_http_error_t err, const char *op) {
  int32_t cob_code = 0;
  int16_t cat = 0;
  c_abstract_http_error_t rc = cah_normalize_error(err, &cob_code, &cat);
  rc = cah_keep_err(rc, cah_wire_set_error(out_err, cob_code, 0, 0, op, NULL));
  return cah_keep_err(err, rc);
}

NO_DISCARD c_abstract_http_error_t cah_validate_utf8(const unsigned char *data,
                                                     size_t len) {
  size_t i = 0;
  if (len == 0) {
    return C_ABSTRACT_HTTP_SUCCESS;
  }
  if (data == NULL) {
    return C_ABSTRACT_HTTP_ERR_INVAL;
  }
  while (i < len) {
    unsigned char b0 = data[i];
    if (b0 < 0x80u) {
      i += 1u;
    } else if (b0 >= 0xC2u && b0 <= 0xDFu) {
      if (i + 1u >= len || (data[i + 1u] & 0xC0u) != 0x80u) {
        return C_ABSTRACT_HTTP_ERR_INVAL;
      }
      i += 2u;
    } else if (b0 >= 0xE0u && b0 <= 0xEFu) {
      unsigned char b1;
      unsigned char b2;
      if (i + 2u >= len) {
        return C_ABSTRACT_HTTP_ERR_INVAL;
      }
      b1 = data[i + 1u];
      b2 = data[i + 2u];
      if ((b1 & 0xC0u) != 0x80u || (b2 & 0xC0u) != 0x80u) {
        return C_ABSTRACT_HTTP_ERR_INVAL;
      }
      if (b0 == 0xE0u && b1 < 0xA0u) {
        return C_ABSTRACT_HTTP_ERR_INVAL;
      }
      if (b0 == 0xEDu && b1 >= 0xA0u) {
        return C_ABSTRACT_HTTP_ERR_INVAL;
      }
      i += 3u;
    } else if (b0 >= 0xF0u && b0 <= 0xF4u) {
      unsigned char b1;
      unsigned char b2;
      unsigned char b3;
      if (i + 3u >= len) {
        return C_ABSTRACT_HTTP_ERR_INVAL;
      }
      b1 = data[i + 1u];
      b2 = data[i + 2u];
      b3 = data[i + 3u];
      if ((b1 & 0xC0u) != 0x80u || (b2 & 0xC0u) != 0x80u ||
          (b3 & 0xC0u) != 0x80u) {
        return C_ABSTRACT_HTTP_ERR_INVAL;
      }
      if (b0 == 0xF0u && b1 < 0x90u) {
        return C_ABSTRACT_HTTP_ERR_INVAL;
      }
      if (b0 == 0xF4u && b1 >= 0x90u) {
        return C_ABSTRACT_HTTP_ERR_INVAL;
      }
      i += 4u;
    } else {
      return C_ABSTRACT_HTTP_ERR_INVAL;
    }
  }
  return C_ABSTRACT_HTTP_SUCCESS;
}

NO_DISCARD c_abstract_http_error_t cah_cob_to_cstr(const char *buf,
                                                   uint32_t len, uint32_t cap,
                                                   int trim_spaces,
                                                   char **out_str,
                                                   cah_error_wire_t *out_err) {
  size_t eff_len;
  void *raw = NULL;
  char *s;
  c_abstract_http_error_t rc;
  c_abstract_http_error_t wrc;

  if (out_str == NULL) {
    return C_ABSTRACT_HTTP_ERR_INVAL;
  }
  *out_str = NULL;

  if (len > cap) {
    wrc = cah_wire_set_error(out_err, CAH_COB_ERR_INVALID_LEN, 0, len,
                             "cah_cob_to_cstr", "Buffer len > cap");
    return cah_keep_err(C_ABSTRACT_HTTP_ERR_INVAL, wrc);
  }
  if (buf == NULL && (len > 0u || (trim_spaces != 0 && cap > 0u))) {
    wrc = cah_wire_set_error(out_err, -1, 0, 0, "cah_cob_to_cstr",
                             "NULL input buffer");
    return cah_keep_err(C_ABSTRACT_HTTP_ERR_INVAL, wrc);
  }

  eff_len = (len == 0u && trim_spaces != 0) ? (size_t)cap : (size_t)len;
  if (trim_spaces != 0 && buf != NULL) {
    while (eff_len > 0u &&
           (buf[eff_len - 1u] == ' ' || buf[eff_len - 1u] == '\0')) {
      eff_len--;
    }
  }
  if (trim_spaces == 2 && eff_len > 0u) {
    rc = cah_validate_utf8((const unsigned char *)buf, eff_len);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      wrc = cah_wire_set_error(out_err, CAH_COB_ERR_UTF8_INVAL, 0, 0,
                               "cah_cob_to_cstr", "Invalid UTF-8 string");
      return cah_keep_err(rc, wrc);
    }
  }

  rc = cah_bridge_alloc(eff_len + 1u, &raw);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    wrc = cah_wire_from_c_err(out_err, rc, "cah_cob_to_cstr");
    return cah_keep_err(rc, wrc);
  }
  s = (char *)raw;
  if (eff_len > 0u) {
    memcpy(s, buf, eff_len);
  }
  s[eff_len] = '\0';
  *out_str = s;
  return cah_wire_set_error(out_err, 0, 0, 0, "cah_cob_to_cstr", "OK");
}

NO_DISCARD c_abstract_http_error_t cah_cob_to_bytes(const void *buf,
                                                    uint32_t len, uint32_t cap,
                                                    void **out_data,
                                                    size_t *out_len,
                                                    cah_error_wire_t *out_err) {
  void *raw = NULL;
  c_abstract_http_error_t rc;
  c_abstract_http_error_t wrc;

  if (out_data == NULL || out_len == NULL) {
    return C_ABSTRACT_HTTP_ERR_INVAL;
  }
  *out_data = NULL;
  *out_len = 0;

  if (len > cap) {
    wrc = cah_wire_set_error(out_err, CAH_COB_ERR_INVALID_LEN, 0, len,
                             "cah_cob_to_bytes", "Binary len > cap");
    return cah_keep_err(C_ABSTRACT_HTTP_ERR_INVAL, wrc);
  }
  if (len == 0u) {
    return cah_wire_set_error(out_err, 0, 0, 0, "cah_cob_to_bytes", "OK");
  }
  if (buf == NULL) {
    wrc = cah_wire_set_error(out_err, -1, 0, 0, "cah_cob_to_bytes",
                             "NULL binary source buffer");
    return cah_keep_err(C_ABSTRACT_HTTP_ERR_INVAL, wrc);
  }

  rc = cah_bridge_alloc((size_t)len, &raw);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    wrc = cah_wire_from_c_err(out_err, rc, "cah_cob_to_bytes");
    return cah_keep_err(rc, wrc);
  }
  memcpy(raw, buf, (size_t)len);
  *out_data = raw;
  *out_len = (size_t)len;
  return cah_wire_set_error(out_err, 0, 0, 0, "cah_cob_to_bytes", "OK");
}

NO_DISCARD c_abstract_http_error_t cah_bytes_to_cob(
    const void *src, size_t src_len, char *dst, uint32_t dst_cap,
    int pad_spaces, uint32_t *out_actual_len, cah_error_wire_t *out_err) {
  size_t copy_n;
  c_abstract_http_error_t wrc;

  if (out_actual_len != NULL) {
    *out_actual_len = (uint32_t)src_len;
  }
  if (dst == NULL && dst_cap > 0u) {
    wrc = cah_wire_set_error(out_err, -1, 0, 0, "cah_bytes_to_cob",
                             "NULL destination COBOL buffer");
    return cah_keep_err(C_ABSTRACT_HTTP_ERR_INVAL, wrc);
  }
  if (src == NULL && src_len > 0u) {
    wrc = cah_wire_set_error(out_err, -1, 0, 0, "cah_bytes_to_cob",
                             "NULL source C buffer");
    return cah_keep_err(C_ABSTRACT_HTTP_ERR_INVAL, wrc);
  }

  copy_n = (src_len < (size_t)dst_cap) ? src_len : (size_t)dst_cap;
  if (copy_n > 0u) {
    memcpy(dst, src, copy_n);
  }
  if (pad_spaces != 0 && copy_n < (size_t)dst_cap) {
    memset(dst + copy_n, ' ', (size_t)dst_cap - copy_n);
  }
  if (src_len > (size_t)dst_cap) {
    wrc = cah_wire_set_error(out_err, CAH_COB_ERR_BUF_TRUNCATED, 0,
                             (uint32_t)src_len, "cah_bytes_to_cob",
                             "Caller PIC X buffer smaller than payload");
    return cah_keep_err(C_ABSTRACT_HTTP_ERR_MSGSIZE, wrc);
  }
  return cah_wire_set_error(out_err, 0, 0, 0, "cah_bytes_to_cob", "OK");
}

NO_DISCARD c_abstract_http_error_t
cah_desc_to_cstr(const cah_buf_desc_wire_t *desc, const char *buf,
                 char **out_str, cah_error_wire_t *out_err) {
  c_abstract_http_error_t wrc;
  if (desc == NULL || out_str == NULL) {
    wrc = cah_wire_set_error(out_err, -1, 0, 0, "cah_desc_to_cstr",
                             "NULL buffer descriptor");
    return cah_keep_err(C_ABSTRACT_HTTP_ERR_INVAL, wrc);
  }
  if (memcmp(desc->tag, "CAHBUF01", 8) != 0) {
    wrc = cah_wire_set_error(out_err, CAH_COB_ERR_BAD_TAG, 0, 0,
                             "cah_desc_to_cstr", "Invalid CAHBUF01 tag");
    return cah_keep_err(C_ABSTRACT_HTTP_ERR_INVAL, wrc);
  }
  return cah_cob_to_cstr(buf, desc->len, desc->cap, (int)desc->trim_mode,
                         out_str, out_err);
}

NO_DISCARD c_abstract_http_error_t
cah_bytes_to_desc(const void *src, size_t src_len, cah_buf_desc_wire_t *desc,
                  char *buf, cah_error_wire_t *out_err) {
  uint32_t actual = 0;
  c_abstract_http_error_t rc;
  c_abstract_http_error_t wrc;
  if (desc == NULL) {
    wrc = cah_wire_set_error(out_err, -1, 0, 0, "cah_bytes_to_desc",
                             "NULL buffer descriptor");
    return cah_keep_err(C_ABSTRACT_HTTP_ERR_INVAL, wrc);
  }
  if (memcmp(desc->tag, "CAHBUF01", 8) != 0) {
    wrc = cah_wire_set_error(out_err, CAH_COB_ERR_BAD_TAG, 0, 0,
                             "cah_bytes_to_desc", "Invalid CAHBUF01 tag");
    return cah_keep_err(C_ABSTRACT_HTTP_ERR_INVAL, wrc);
  }
  rc = cah_bytes_to_cob(src, src_len, buf, desc->cap,
                        (desc->trim_mode != 0) ? 1 : 0, &actual, out_err);
  desc->len = (actual <= desc->cap) ? actual : desc->cap;
  return rc;
}

/**
 * @brief Populates a `cah_cb_binding_t` from COBOL mode, pointer, or name.
 * @param[out] b Target callback binding.
 * @param[in] mode `0`=pull, `1`=prog_ptr, `2`=subprog_name.
 * @param[in] prog_ptr Optional COBOL `PROGRAM-POINTER`.
 * @param[in] subprog_name Optional space-padded 32-char COBOL name.
 * @return C_ABSTRACT_HTTP_SUCCESS or C_ABSTRACT_HTTP_ERR_INVAL.
 */
static NO_DISCARD c_abstract_http_error_t
cah_init_cb_binding(cah_cb_binding_t *b, int32_t mode, void (*prog_ptr)(void),
                    const char *subprog_name) {
  size_t len = 0;
  if (mode < 0 || mode > 2) {
    return C_ABSTRACT_HTTP_ERR_INVAL;
  }
  b->mode = (cah_cb_mode_t)mode;
  b->prog_ptr = prog_ptr;
  memset(b->subprog_name, 0, sizeof(b->subprog_name));
  if (mode == 2 && subprog_name != NULL) {
    while (len < 30u && subprog_name[len] != '\0' && subprog_name[len] != ' ') {
      b->subprog_name[len] = subprog_name[len];
      len++;
    }
    b->subprog_name[len] = '\0';
    if (len == 0u) {
      return C_ABSTRACT_HTTP_ERR_INVAL;
    }
  } else if (mode == 1 && prog_ptr == NULL) {
    return C_ABSTRACT_HTTP_ERR_INVAL;
  } else if (mode == 2) {
    return C_ABSTRACT_HTTP_ERR_INVAL;
  }
  return C_ABSTRACT_HTTP_SUCCESS;
}

NO_DISCARD c_abstract_http_error_t cah_ffi_req_attach_stream(
    const cah_handle_wire_t *req_hdl, int32_t hook_selector, int32_t mode,
    void (*prog_ptr)(void), const char *subprog_name,
    const cah_buf_desc_wire_t *upload_desc, const char *upload_buf,
    cah_error_wire_t *out_err) {
  void *raw_obj = NULL;
  cah_req_wrap_t *rw;
  c_abstract_http_error_t rc;
  c_abstract_http_error_t wrc;

  rc = cah_registry_resolve(req_hdl, CAH_KIND_REQ, &raw_obj, out_err);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return rc;
  }
  rw = (cah_req_wrap_t *)raw_obj;

  if (hook_selector == 1) {
    rc = cah_init_cb_binding(&rw->on_chunk_cb, mode, prog_ptr, subprog_name);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return cah_wire_from_c_err(out_err, rc, "cah_ffi_req_attach_stream");
    }
    rw->req.on_chunk = cah_tramp_on_chunk;
    rw->req.on_chunk_user_data = &rw->on_chunk_cb;
  } else if (hook_selector == 2) {
    rc = cah_init_cb_binding(&rw->read_chunk_cb, mode, prog_ptr, subprog_name);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return cah_wire_from_c_err(out_err, rc, "cah_ffi_req_attach_stream");
    }
    if (rw->read_chunk_cb.upload_buf != NULL) {
      rc = cah_bridge_free(rw->read_chunk_cb.upload_buf);
      rw->read_chunk_cb.upload_buf = NULL;
      rw->read_chunk_cb.upload_len = 0;
      rw->read_chunk_cb.upload_pos = 0;
    }
    if (mode == 0 && upload_desc != NULL) {
      void *up_mem = NULL;
      size_t up_len = 0;
      if (memcmp(upload_desc->tag, "CAHBUF01", 8) != 0) {
        wrc = cah_wire_set_error(out_err, CAH_COB_ERR_BAD_TAG, 0, 0,
                                 "cah_ffi_req_attach_stream", "Bad upload tag");
        return cah_keep_err(C_ABSTRACT_HTTP_ERR_INVAL, wrc);
      }
      rc = cah_cob_to_bytes(upload_buf, upload_desc->len, upload_desc->cap,
                            &up_mem, &up_len, out_err);
      if (rc != C_ABSTRACT_HTTP_SUCCESS) {
        return rc;
      }
      rw->read_chunk_cb.upload_buf = (unsigned char *)up_mem;
      rw->read_chunk_cb.upload_len = up_len;
      rw->read_chunk_cb.upload_pos = 0;
      rw->req.expected_body_len = up_len;
    }
    rw->req.read_chunk = cah_tramp_read_chunk;
    rw->req.read_chunk_user_data = &rw->read_chunk_cb;
  } else if (hook_selector == 3) {
    rc = cah_init_cb_binding(&rw->progress_cb, mode, prog_ptr, subprog_name);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return cah_wire_from_c_err(out_err, rc, "cah_ffi_req_attach_stream");
    }
    rw->req.on_progress = cah_tramp_on_progress;
    rw->req.on_progress_user_data = &rw->progress_cb;
  } else {
    wrc = cah_wire_set_error(out_err, -1, 0, 0, "cah_ffi_req_attach_stream",
                             "Invalid stream hook selector");
    return cah_keep_err(C_ABSTRACT_HTTP_ERR_INVAL, wrc);
  }
  return cah_wire_set_error(out_err, 0, 0, 0, "cah_ffi_req_attach_stream",
                            "OK");
}

NO_DISCARD c_abstract_http_error_t
cah_ffi_global_init(cah_error_wire_t *out_err) {
  c_abstract_http_error_t rc;
#ifdef SIGPIPE
  (void)signal(SIGPIPE, SIG_IGN);
#endif
  rc = cah_registry_init();
  if (rc == C_ABSTRACT_HTTP_SUCCESS) {
    rc = cah_cb_queue_init(256u);
  }
  if (rc == C_ABSTRACT_HTTP_SUCCESS) {
    rc = transport_global_init();
    rc = cah_keep_err(rc, http_raw_global_init());
  }
  return cah_wire_from_c_err(out_err, rc, "cah_ffi_global_init");
}

NO_DISCARD c_abstract_http_error_t
cah_ffi_global_cleanup(cah_error_wire_t *out_err) {
  c_abstract_http_error_t rc = http_raw_global_cleanup();
  rc = cah_keep_err(rc, transport_global_cleanup());
  rc = cah_keep_err(rc, cah_cb_queue_shutdown());
  rc = cah_keep_err(rc, cah_registry_shutdown());
  return cah_wire_from_c_err(out_err, rc, "cah_ffi_global_cleanup");
}

NO_DISCARD c_abstract_http_error_t
cah_ffi_config_create(cah_handle_wire_t *out_cfg, cah_error_wire_t *out_err) {
  void *mem = NULL;
  struct HttpConfig *cfg;
  c_abstract_http_error_t rc;

  rc = cah_bridge_alloc(sizeof(struct HttpConfig), &mem);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return cah_wire_from_c_err(out_err, rc, "cah_ffi_config_create");
  }
  cfg = (struct HttpConfig *)mem;
  rc = http_config_init(cfg);
  rc = cah_keep_err(
      rc, cah_registry_register(CAH_KIND_CONFIG, cfg, out_cfg, out_err));
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    c_abstract_http_error_t frc = http_config_free(cfg);
    frc = cah_keep_err(frc, cah_bridge_free(cfg));
    return cah_keep_err(rc, frc);
  }
  return C_ABSTRACT_HTTP_SUCCESS;
}

NO_DISCARD c_abstract_http_error_t
cah_ffi_config_destroy(cah_handle_wire_t *cfg_hdl, cah_error_wire_t *out_err) {
  void *obj = NULL;
  c_abstract_http_error_t rc =
      cah_registry_unregister(cfg_hdl, CAH_KIND_CONFIG, &obj, out_err);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return rc;
  }
  rc = http_config_free((struct HttpConfig *)obj);
  rc = cah_keep_err(rc, cah_bridge_free(obj));
  return cah_wire_from_c_err(out_err, rc, "cah_ffi_config_destroy");
}

NO_DISCARD c_abstract_http_error_t cah_ffi_config_int_prop(
    const cah_handle_wire_t *cfg_hdl, int32_t is_set, int32_t field_id,
    int64_t *io_val, cah_error_wire_t *out_err) {
  void *obj = NULL;
  struct HttpConfig *cfg;
  c_abstract_http_error_t rc;
  c_abstract_http_error_t wrc;

  if (io_val == NULL) {
    wrc = cah_wire_set_error(out_err, -1, 0, 0, "cah_ffi_config_int_prop",
                             "NULL io_val pointer");
    return cah_keep_err(C_ABSTRACT_HTTP_ERR_INVAL, wrc);
  }
  rc = cah_registry_resolve(cfg_hdl, CAH_KIND_CONFIG, &obj, out_err);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return rc;
  }
  cfg = (struct HttpConfig *)obj;

  switch (field_id) {
  case 1:
    if (is_set)
      cfg->timeout_ms = (long)*io_val;
    else
      *io_val = (int64_t)cfg->timeout_ms;
    break;
  case 2:
    if (is_set)
      cfg->connect_timeout_ms = (long)*io_val;
    else
      *io_val = (int64_t)cfg->connect_timeout_ms;
    break;
  case 3:
    if (is_set)
      cfg->read_timeout_ms = (long)*io_val;
    else
      *io_val = (int64_t)cfg->read_timeout_ms;
    break;
  case 4:
    if (is_set)
      cfg->write_timeout_ms = (long)*io_val;
    else
      *io_val = (int64_t)cfg->write_timeout_ms;
    break;
  case 5:
    if (is_set)
      cfg->follow_redirects = (int)*io_val;
    else
      *io_val = (int64_t)cfg->follow_redirects;
    break;
  case 6:
    if (is_set)
      cfg->verify_peer = (int)*io_val;
    else
      *io_val = (int64_t)cfg->verify_peer;
    break;
  case 7:
    if (is_set)
      cfg->verify_host = (int)*io_val;
    else
      *io_val = (int64_t)cfg->verify_host;
    break;
  case 8:
    if (is_set)
      cfg->tls_version_mask = (unsigned int)*io_val;
    else
      *io_val = (int64_t)cfg->tls_version_mask;
    break;
  case 9:
    if (is_set)
      cfg->retry_count = (int)*io_val;
    else
      *io_val = (int64_t)cfg->retry_count;
    break;
  case 10:
    if (is_set)
      cfg->retry_policy = (enum HttpRetryPolicy)(int)*io_val;
    else
      *io_val = (int64_t)cfg->retry_policy;
    break;
  case 11:
    if (is_set)
      cfg->version_mask = (unsigned int)*io_val;
    else
      *io_val = (int64_t)cfg->version_mask;
    break;
  case 12:
    if (is_set)
      cfg->http3_fallback = (int)*io_val;
    else
      *io_val = (int64_t)cfg->http3_fallback;
    break;
  case 13:
    if (is_set)
      cfg->keep_alive_enabled = (int)*io_val;
    else
      *io_val = (int64_t)cfg->keep_alive_enabled;
    break;
  case 14:
    if (is_set)
      cfg->keep_alive_idle_ms = (long)*io_val;
    else
      *io_val = (int64_t)cfg->keep_alive_idle_ms;
    break;
  case 15:
    if (is_set)
      cfg->max_idle_conns = (size_t)*io_val;
    else
      *io_val = (int64_t)cfg->max_idle_conns;
    break;
  case 16:
    if (is_set)
      cfg->modality = (enum ExecutionModality)(int)*io_val;
    else
      *io_val = (int64_t)cfg->modality;
    break;
  case 17:
    if (is_set)
      cfg->min_threads = (size_t)*io_val;
    else
      *io_val = (int64_t)cfg->min_threads;
    break;
  case 18:
    if (is_set)
      cfg->max_threads = (size_t)*io_val;
    else
      *io_val = (int64_t)cfg->max_threads;
    break;
  default:
    wrc = cah_wire_set_error(out_err, -1, 0, 0, "cah_ffi_config_int_prop",
                             "Unknown integer config field ID");
    return cah_keep_err(C_ABSTRACT_HTTP_ERR_INVAL, wrc);
  }
  return cah_wire_set_error(out_err, 0, 0, 0, "cah_ffi_config_int_prop", "OK");
}

NO_DISCARD c_abstract_http_error_t cah_ffi_config_str_prop(
    const cah_handle_wire_t *cfg_hdl, int32_t is_set, int32_t field_id,
    cah_buf_desc_wire_t *desc, char *buf, cah_error_wire_t *out_err) {
  void *obj = NULL;
  struct HttpConfig *cfg;
  char **target = NULL;
  c_abstract_http_error_t rc;
  c_abstract_http_error_t wrc;

  rc = cah_registry_resolve(cfg_hdl, CAH_KIND_CONFIG, &obj, out_err);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return rc;
  }
  cfg = (struct HttpConfig *)obj;

  if (field_id == 9) {
    if (desc == NULL || memcmp(desc->tag, "CAHBUF01", 8) != 0) {
      wrc = cah_wire_set_error(out_err, CAH_COB_ERR_BAD_TAG, 0, 0,
                               "cah_ffi_config_str_prop", "Invalid CAHBUF01");
      return cah_keep_err(C_ABSTRACT_HTTP_ERR_INVAL, wrc);
    }
    if (is_set) {
      void *b_mem = NULL;
      size_t b_len = 0;
      rc = cah_cob_to_bytes(buf, desc->len, desc->cap, &b_mem, &b_len, out_err);
      if (rc != C_ABSTRACT_HTTP_SUCCESS) {
        return rc;
      }
      if (cfg->ca_buffer != NULL) {
        free(cfg->ca_buffer);
      }
      if (b_len == 0u) {
        rc = cah_bridge_free(b_mem);
        cfg->ca_buffer = NULL;
        cfg->ca_buffer_len = 0u;
      } else {
        cfg->ca_buffer = (unsigned char *)b_mem;
        cfg->ca_buffer_len = b_len;
      }
      return cah_keep_err(rc,
                          cah_wire_set_error(out_err, 0, 0, 0,
                                             "cah_ffi_config_str_prop", "OK"));
    }
    return cah_bytes_to_desc(cfg->ca_buffer, cfg->ca_buffer_len, desc, buf,
                             out_err);
  }

  switch (field_id) {
  case 1:
    target = &cfg->user_agent;
    break;
  case 2:
    target = &cfg->proxy_url;
    break;
  case 3:
    target = &cfg->proxy_username;
    break;
  case 4:
    target = &cfg->proxy_password;
    break;
  case 5:
    target = &cfg->ca_path;
    break;
  case 6:
    target = &cfg->client_cert_path;
    break;
  case 7:
    target = &cfg->client_key_path;
    break;
  case 8:
    target = &cfg->cert_pin_sha256;
    break;
  default:
    wrc = cah_wire_set_error(out_err, -1, 0, 0, "cah_ffi_config_str_prop",
                             "Unknown string config field ID");
    return cah_keep_err(C_ABSTRACT_HTTP_ERR_INVAL, wrc);
  }

  if (is_set) {
    char *s = NULL;
    rc = cah_desc_to_cstr(desc, buf, &s, out_err);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return rc;
    }
    if (*target != NULL) {
      free(*target);
    }
    if (s[0] == '\0') {
      rc = cah_bridge_free(s);
      *target = NULL;
    } else {
      *target = s;
    }
    return cah_keep_err(
        rc,
        cah_wire_set_error(out_err, 0, 0, 0, "cah_ffi_config_str_prop", "OK"));
  }
  return cah_bytes_to_desc(*target, (*target != NULL) ? strlen(*target) : 0u,
                           desc, buf, out_err);
}

NO_DISCARD c_abstract_http_error_t cah_ffi_client_create(
    const cah_handle_wire_t *cfg_hdl, int32_t use_raw_transport,
    cah_handle_wire_t *out_cli, cah_error_wire_t *out_err) {
  void *mem = NULL;
  cah_client_wrap_t *cw;
  c_abstract_http_error_t rc;

  rc = cah_bridge_alloc(sizeof(cah_client_wrap_t), &mem);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return cah_wire_from_c_err(out_err, rc, "cah_ffi_client_create");
  }
  cw = (cah_client_wrap_t *)mem;
  rc = http_client_init(&cw->client);

  if (cfg_hdl != NULL && cfg_hdl->slot != 0u) {
    void *cfg_obj = NULL;
    rc = cah_keep_err(
        rc, cah_registry_resolve(cfg_hdl, CAH_KIND_CONFIG, &cfg_obj, out_err));
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      c_abstract_http_error_t frc = http_client_free(&cw->client);
      frc = cah_keep_err(frc, cah_bridge_free(cw));
      return cah_keep_err(rc, frc);
    }
    rc =
        cah_copy_config(&cw->client.config, (const struct HttpConfig *)cfg_obj);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      c_abstract_http_error_t frc = http_client_free(&cw->client);
      c_abstract_http_error_t wrc =
          cah_wire_from_c_err(out_err, rc, "cah_ffi_client_create");
      frc = cah_keep_err(frc, cah_bridge_free(cw));
      return cah_keep_err(wrc, frc);
    }
  }

  if (use_raw_transport != 0) {
    cw->is_raw_transport = 1;
    rc = cah_keep_err(rc, http_raw_context_init(&cw->client.transport));
    rc = cah_keep_err(
        rc, http_raw_config_apply(cw->client.transport, &cw->client.config));
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      c_abstract_http_error_t frc = http_raw_context_free(cw->client.transport);
      c_abstract_http_error_t wrc;
      cw->client.transport = NULL;
      cw->client.config.cookie_jar = NULL;
      frc = cah_keep_err(frc, http_client_free(&cw->client));
      frc = cah_keep_err(frc, cah_bridge_free(cw));
      wrc = cah_wire_from_c_err(out_err, rc, "cah_ffi_client_create");
      return cah_keep_err(wrc, frc);
    }
    cw->client.send = http_raw_send;
    cw->client.send_multi = http_raw_send_multi;
  } else {
    cw->is_raw_transport = 0;
    rc = cah_keep_err(rc, transport_factory_init_client(&cw->client));
  }

  rc = cah_keep_err(
      rc, cah_registry_register(CAH_KIND_CLIENT, cw, out_cli, out_err));
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    c_abstract_http_error_t frc =
        cw->is_raw_transport ? http_raw_context_free(cw->client.transport)
                             : transport_factory_cleanup_client(&cw->client);
    cw->client.config.cookie_jar = NULL;
    frc = cah_keep_err(frc, http_client_free(&cw->client));
    frc = cah_keep_err(frc, cah_bridge_free(cw));
    return cah_keep_err(rc, frc);
  }
  return C_ABSTRACT_HTTP_SUCCESS;
}

NO_DISCARD c_abstract_http_error_t cah_ffi_client_configure(
    const cah_handle_wire_t *cli_hdl, const cah_buf_desc_wire_t *base_desc,
    const char *base_buf, const cah_handle_wire_t *jar_hdl,
    cah_error_wire_t *out_err) {
  void *obj = NULL;
  cah_client_wrap_t *cw;
  c_abstract_http_error_t rc;

  rc = cah_registry_resolve(cli_hdl, CAH_KIND_CLIENT, &obj, out_err);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return rc;
  }
  cw = (cah_client_wrap_t *)obj;

  if (base_desc != NULL && base_desc->cap > 0u) {
    char *s = NULL;
    rc = cah_desc_to_cstr(base_desc, base_buf, &s, out_err);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return rc;
    }
    if (cw->client.base_url != NULL) {
      free(cw->client.base_url);
    }
    cw->client.base_url = s;
  }
  if (jar_hdl != NULL && jar_hdl->slot != 0u) {
    void *jar_obj = NULL;
    rc = cah_registry_resolve(jar_hdl, CAH_KIND_JAR, &jar_obj, out_err);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return rc;
    }
    cw->jar_h = *jar_hdl;
    cw->client.config.cookie_jar = (struct HttpCookieJar *)jar_obj;
  }
  return cah_wire_set_error(out_err, 0, 0, 0, "cah_ffi_client_configure", "OK");
}

NO_DISCARD c_abstract_http_error_t
cah_ffi_client_destroy(cah_handle_wire_t *cli_hdl, cah_error_wire_t *out_err) {
  void *obj = NULL;
  cah_client_wrap_t *cw;
  c_abstract_http_error_t rc;

  rc = cah_registry_unregister(cli_hdl, CAH_KIND_CLIENT, &obj, out_err);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return rc;
  }
  cw = (cah_client_wrap_t *)obj;
  if (cw->is_raw_transport) {
    rc = http_raw_context_free(cw->client.transport);
    cw->client.transport = NULL;
    if (cw->client.loop != NULL) {
      rc = cah_keep_err(rc, http_loop_free(cw->client.loop));
      cw->client.loop = NULL;
    }
  } else {
    rc = transport_factory_cleanup_client(&cw->client);
  }
  cw->client.config.cookie_jar = NULL;
  rc = cah_keep_err(rc, http_client_free(&cw->client));
  rc = cah_keep_err(rc, cah_bridge_free(cw));
  return cah_wire_from_c_err(out_err, rc, "cah_ffi_client_destroy");
}

NO_DISCARD c_abstract_http_error_t cah_ffi_headers_op(
    int32_t op, cah_handle_wire_t *hdrs_hdl, uint32_t *index_or_count,
    cah_buf_desc_wire_t *key_desc, char *key_buf, cah_buf_desc_wire_t *val_desc,
    char *val_buf, cah_error_wire_t *out_err) {
  void *obj = NULL;
  struct HttpHeaders *hdrs;
  c_abstract_http_error_t rc;
  c_abstract_http_error_t wrc;

  if (op == 1) {
    void *mem = NULL;
    rc = cah_bridge_alloc(sizeof(struct HttpHeaders), &mem);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return cah_wire_from_c_err(out_err, rc, "cah_ffi_headers_op");
    }
    hdrs = (struct HttpHeaders *)mem;
    rc = http_headers_init(hdrs);
    rc = cah_keep_err(
        rc, cah_registry_register(CAH_KIND_HDRS, hdrs, hdrs_hdl, out_err));
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      c_abstract_http_error_t frc = http_headers_free(hdrs);
      frc = cah_keep_err(frc, cah_bridge_free(hdrs));
      return cah_keep_err(rc, frc);
    }
    return C_ABSTRACT_HTTP_SUCCESS;
  }

  if (op == 7) {
    rc = cah_registry_unregister(hdrs_hdl, CAH_KIND_HDRS, &obj, out_err);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return rc;
    }
    rc = http_headers_free((struct HttpHeaders *)obj);
    rc = cah_keep_err(rc, cah_bridge_free(obj));
    return cah_wire_from_c_err(out_err, rc, "cah_ffi_headers_op");
  }

  rc = cah_registry_resolve(hdrs_hdl, CAH_KIND_HDRS, &obj, out_err);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return rc;
  }
  hdrs = (struct HttpHeaders *)obj;

  if (op == 2) {
    char *k = NULL;
    char *v = NULL;
    rc = cah_desc_to_cstr(key_desc, key_buf, &k, out_err);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return rc;
    }
    rc = cah_desc_to_cstr(val_desc, val_buf, &v, out_err);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return cah_keep_err(rc, cah_bridge_free(k));
    }
    rc = http_headers_add(hdrs, k, v);
    rc = cah_keep_err(rc, cah_bridge_free(k));
    rc = cah_keep_err(rc, cah_bridge_free(v));
    return cah_wire_from_c_err(out_err, rc, "cah_ffi_headers_op");
  }
  if (op == 3) {
    char *k = NULL;
    const char *found = NULL;
    rc = cah_desc_to_cstr(key_desc, key_buf, &k, out_err);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return rc;
    }
    rc = http_headers_get(hdrs, k, &found);
    rc = cah_keep_err(rc, cah_bridge_free(k));
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return cah_wire_from_c_err(out_err, rc, "cah_ffi_headers_op");
    }
    return cah_bytes_to_desc(found, strlen(found), val_desc, val_buf, out_err);
  }
  if (op == 4) {
    if (index_or_count == NULL) {
      wrc = cah_wire_set_error(out_err, -1, 0, 0, "cah_ffi_headers_op",
                               "NULL count output");
      return cah_keep_err(C_ABSTRACT_HTTP_ERR_INVAL, wrc);
    }
    *index_or_count = (uint32_t)hdrs->count;
    return cah_wire_set_error(out_err, 0, 0, 0, "cah_ffi_headers_op", "OK");
  }
  if (op == 5) {
    uint32_t idx;
    if (index_or_count == NULL || (size_t)(*index_or_count) >= hdrs->count) {
      wrc = cah_wire_set_error(out_err, -1, 0, 0, "cah_ffi_headers_op",
                               "Header index out of range");
      return cah_keep_err(C_ABSTRACT_HTTP_ERR_INVAL, wrc);
    }
    idx = *index_or_count;
    rc = cah_bytes_to_desc(hdrs->headers[idx].key,
                           strlen(hdrs->headers[idx].key), key_desc, key_buf,
                           out_err);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return rc;
    }
    return cah_bytes_to_desc(hdrs->headers[idx].value,
                             strlen(hdrs->headers[idx].value), val_desc,
                             val_buf, out_err);
  }
  if (op == 6) {
    char *k = NULL;
    rc = cah_desc_to_cstr(key_desc, key_buf, &k, out_err);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return rc;
    }
    rc = http_headers_remove(hdrs, k);
    rc = cah_keep_err(rc, cah_bridge_free(k));
    return cah_wire_from_c_err(out_err, rc, "cah_ffi_headers_op");
  }

  wrc = cah_wire_set_error(out_err, -1, 0, 0, "cah_ffi_headers_op",
                           "Invalid headers op");
  return cah_keep_err(C_ABSTRACT_HTTP_ERR_INVAL, wrc);
}

NO_DISCARD c_abstract_http_error_t cah_ffi_cookie_jar_op(
    int32_t op, cah_handle_wire_t *jar_hdl, cah_buf_desc_wire_t *a_desc,
    char *a_buf, cah_buf_desc_wire_t *b_desc, char *b_buf,
    cah_error_wire_t *out_err) {
  void *obj = NULL;
  struct HttpCookieJar *jar;
  c_abstract_http_error_t rc;
  c_abstract_http_error_t wrc;

  if (op == 1) {
    void *mem = NULL;
    rc = cah_bridge_alloc(sizeof(struct HttpCookieJar), &mem);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return cah_wire_from_c_err(out_err, rc, "cah_ffi_cookie_jar_op");
    }
    jar = (struct HttpCookieJar *)mem;
    rc = http_cookie_jar_init(jar);
    rc = cah_keep_err(
        rc, cah_registry_register(CAH_KIND_JAR, jar, jar_hdl, out_err));
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      c_abstract_http_error_t frc = http_cookie_jar_free(jar);
      frc = cah_keep_err(frc, cah_bridge_free(jar));
      return cah_keep_err(rc, frc);
    }
    return C_ABSTRACT_HTTP_SUCCESS;
  }

  if (op == 6) {
    rc = cah_registry_unregister(jar_hdl, CAH_KIND_JAR, &obj, out_err);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return rc;
    }
    rc = http_cookie_jar_free((struct HttpCookieJar *)obj);
    rc = cah_keep_err(rc, cah_bridge_free(obj));
    return cah_wire_from_c_err(out_err, rc, "cah_ffi_cookie_jar_op");
  }

  rc = cah_registry_resolve(jar_hdl, CAH_KIND_JAR, &obj, out_err);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return rc;
  }
  jar = (struct HttpCookieJar *)obj;

  if (op == 2) {
    char *n = NULL;
    char *v = NULL;
    rc = cah_desc_to_cstr(a_desc, a_buf, &n, out_err);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return rc;
    }
    rc = cah_desc_to_cstr(b_desc, b_buf, &v, out_err);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return cah_keep_err(rc, cah_bridge_free(n));
    }
    rc = http_cookie_jar_set(jar, n, v);
    rc = cah_keep_err(rc, cah_bridge_free(n));
    rc = cah_keep_err(rc, cah_bridge_free(v));
    return cah_wire_from_c_err(out_err, rc, "cah_ffi_cookie_jar_op");
  }
  if (op == 3) {
    char *n = NULL;
    const char *found = NULL;
    rc = cah_desc_to_cstr(a_desc, a_buf, &n, out_err);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return rc;
    }
    rc = http_cookie_jar_get(jar, n, &found);
    rc = cah_keep_err(rc, cah_bridge_free(n));
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return cah_wire_from_c_err(out_err, rc, "cah_ffi_cookie_jar_op");
    }
    return cah_bytes_to_desc(found, strlen(found), b_desc, b_buf, out_err);
  }
  if (op == 4) {
    char *sc = NULL;
    rc = cah_desc_to_cstr(a_desc, a_buf, &sc, out_err);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return rc;
    }
    rc = http_cookie_jar_parse_set_cookie(jar, sc);
    rc = cah_keep_err(rc, cah_bridge_free(sc));
    return cah_wire_from_c_err(out_err, rc, "cah_ffi_cookie_jar_op");
  }
  if (op == 5) {
    char *u = NULL;
    char *built = NULL;
    if (a_desc != NULL && a_desc->cap > 0u) {
      rc = cah_desc_to_cstr(a_desc, a_buf, &u, out_err);
      if (rc != C_ABSTRACT_HTTP_SUCCESS) {
        return rc;
      }
    }
    rc = http_cookie_jar_build_header(
        jar, (u != NULL && u[0] != '\0') ? u : NULL, &built);
    if (u != NULL) {
      rc = cah_keep_err(rc, cah_bridge_free(u));
    }
    rc = cah_keep_err(
        rc, cah_bytes_to_desc(built, (built != NULL) ? strlen(built) : 0u,
                              b_desc, b_buf, out_err));
    free(built);
    return rc;
  }

  wrc = cah_wire_set_error(out_err, -1, 0, 0, "cah_ffi_cookie_jar_op",
                           "Invalid cookie jar op");
  return cah_keep_err(C_ABSTRACT_HTTP_ERR_INVAL, wrc);
}

/**
 * @brief Releases bridge-owned `part->data` buffers inside `parts`.
 * @param[in,out] parts Multipart collection whose owned `data` slices are
 * freed.
 * @return C_ABSTRACT_HTTP_SUCCESS.
 */
static NO_DISCARD c_abstract_http_error_t
cah_free_owned_part_data(struct HttpParts *parts) {
  size_t i;
  c_abstract_http_error_t rc = C_ABSTRACT_HTTP_SUCCESS;
  if (parts->parts != NULL) {
    for (i = 0; i < parts->count; ++i) {
      if (parts->parts[i].data != NULL) {
        rc = cah_keep_err(rc, cah_bridge_free(parts->parts[i].data));
        parts->parts[i].data = NULL;
        parts->parts[i].data_len = 0;
      }
    }
  }
  return rc;
}

NO_DISCARD c_abstract_http_error_t cah_ffi_multipart_op(
    int32_t op, cah_handle_wire_t *hdl, const cah_buf_desc_wire_t *name_desc,
    const char *name_buf, const cah_buf_desc_wire_t *file_desc,
    const char *file_buf, const cah_buf_desc_wire_t *ctype_desc,
    const char *ctype_buf, const cah_buf_desc_wire_t *body_desc,
    const char *body_buf, cah_error_wire_t *out_err) {
  void *obj = NULL;
  c_abstract_http_error_t rc;
  c_abstract_http_error_t wrc;

  if (op == 1) {
    void *mem = NULL;
    struct HttpParts *parts;
    rc = cah_bridge_alloc(sizeof(struct HttpParts), &mem);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return cah_wire_from_c_err(out_err, rc, "cah_ffi_multipart_op");
    }
    parts = (struct HttpParts *)mem;
    rc = http_parts_init(parts);
    rc = cah_keep_err(
        rc, cah_registry_register(CAH_KIND_PARTS, parts, hdl, out_err));
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      c_abstract_http_error_t frc = http_parts_free(parts);
      frc = cah_keep_err(frc, cah_bridge_free(parts));
      return cah_keep_err(rc, frc);
    }
    return C_ABSTRACT_HTTP_SUCCESS;
  }
  if (op == 5) {
    rc = cah_registry_unregister(hdl, CAH_KIND_PARTS, &obj, out_err);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return rc;
    }
    rc = cah_free_owned_part_data((struct HttpParts *)obj);
    rc = cah_keep_err(rc, http_parts_free((struct HttpParts *)obj));
    rc = cah_keep_err(rc, cah_bridge_free(obj));
    return cah_wire_from_c_err(out_err, rc, "cah_ffi_multipart_op");
  }

  rc = cah_registry_resolve(hdl, CAH_KIND_REQ, &obj, out_err);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return rc;
  }

  if (op == 2) {
    cah_req_wrap_t *rw = (cah_req_wrap_t *)obj;
    char *nm = NULL;
    char *fn = NULL;
    char *ct = NULL;
    void *bd = NULL;
    size_t bd_len = 0;

    rc = cah_desc_to_cstr(name_desc, name_buf, &nm, out_err);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return rc;
    }
    if (file_desc != NULL && file_desc->cap > 0u) {
      rc = cah_desc_to_cstr(file_desc, file_buf, &fn, out_err);
    }
    if (rc == C_ABSTRACT_HTTP_SUCCESS && ctype_desc != NULL &&
        ctype_desc->cap > 0u) {
      rc = cah_desc_to_cstr(ctype_desc, ctype_buf, &ct, out_err);
    }
    if (rc == C_ABSTRACT_HTTP_SUCCESS && body_desc != NULL) {
      if (memcmp(body_desc->tag, "CAHBUF01", 8) != 0) {
        wrc = cah_wire_set_error(out_err, CAH_COB_ERR_BAD_TAG, 0, 0,
                                 "cah_ffi_multipart_op", "Bad body CAHBUF01");
        rc = cah_keep_err(C_ABSTRACT_HTTP_ERR_INVAL, wrc);
      } else {
        rc = cah_cob_to_bytes(body_buf, body_desc->len, body_desc->cap, &bd,
                              &bd_len, out_err);
      }
    }
    if (rc == C_ABSTRACT_HTTP_SUCCESS) {
      rc = http_request_add_part(&rw->req, (nm[0] != '\0') ? nm : NULL,
                                 (fn != NULL && fn[0] != '\0') ? fn : NULL,
                                 (ct != NULL && ct[0] != '\0') ? ct : NULL, bd,
                                 bd_len);
      if (rc == C_ABSTRACT_HTTP_SUCCESS) {
        bd = NULL;
      }
      rc = cah_wire_from_c_err(out_err, rc, "cah_ffi_multipart_op");
    }
    rc = cah_keep_err(rc, cah_bridge_free(nm));
    rc = cah_keep_err(rc, cah_bridge_free(fn));
    rc = cah_keep_err(rc, cah_bridge_free(ct));
    rc = cah_keep_err(rc, cah_bridge_free(bd));
    return rc;
  }
  if (op == 3) {
    cah_req_wrap_t *rw = (cah_req_wrap_t *)obj;
    char *hk = NULL;
    char *hv = NULL;
    rc = cah_desc_to_cstr(name_desc, name_buf, &hk, out_err);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return rc;
    }
    rc = cah_desc_to_cstr(file_desc, file_buf, &hv, out_err);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return cah_keep_err(rc, cah_bridge_free(hk));
    }
    rc = http_request_add_part_header_last(&rw->req, hk, hv);
    rc = cah_keep_err(rc, cah_bridge_free(hk));
    rc = cah_keep_err(rc, cah_bridge_free(hv));
    return cah_wire_from_c_err(out_err, rc, "cah_ffi_multipart_op");
  }
  if (op == 4) {
    cah_req_wrap_t *rw = (cah_req_wrap_t *)obj;
    rc = http_request_flatten_parts(&rw->req);
    return cah_wire_from_c_err(out_err, rc, "cah_ffi_multipart_op");
  }

  wrc = cah_wire_set_error(out_err, -1, 0, 0, "cah_ffi_multipart_op",
                           "Invalid multipart op");
  return cah_keep_err(C_ABSTRACT_HTTP_ERR_INVAL, wrc);
}

NO_DISCARD c_abstract_http_error_t
cah_ffi_request_op(int32_t op, cah_handle_wire_t *req_hdl, int32_t int_arg,
                   const cah_buf_desc_wire_t *a_desc, const char *a_buf,
                   const cah_buf_desc_wire_t *b_desc, const char *b_buf,
                   cah_error_wire_t *out_err) {
  void *obj = NULL;
  cah_req_wrap_t *rw;
  c_abstract_http_error_t rc;
  c_abstract_http_error_t wrc;

  if (op == 1) {
    void *mem = NULL;
    rc = cah_bridge_alloc(sizeof(cah_req_wrap_t), &mem);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return cah_wire_from_c_err(out_err, rc, "cah_ffi_request_op");
    }
    rw = (cah_req_wrap_t *)mem;
    rc = http_request_init(&rw->req);
    rc = cah_keep_err(
        rc, cah_registry_register(CAH_KIND_REQ, rw, req_hdl, out_err));
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      c_abstract_http_error_t frc = http_request_free(&rw->req);
      frc = cah_keep_err(frc, cah_bridge_free(rw));
      return cah_keep_err(rc, frc);
    }
    return C_ABSTRACT_HTTP_SUCCESS;
  }

  if (op == 7) {
    rc = cah_registry_unregister(req_hdl, CAH_KIND_REQ, &obj, out_err);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return rc;
    }
    rw = (cah_req_wrap_t *)obj;
    if (rw->read_chunk_cb.upload_buf != NULL) {
      rc = cah_keep_err(rc, cah_bridge_free(rw->read_chunk_cb.upload_buf));
      rw->read_chunk_cb.upload_buf = NULL;
    }
    rc = cah_keep_err(rc, cah_free_owned_part_data(&rw->req.parts));
    rc = cah_keep_err(rc, http_request_free(&rw->req));
    rc = cah_keep_err(rc, cah_bridge_free(rw));
    return cah_wire_from_c_err(out_err, rc, "cah_ffi_request_op");
  }

  rc = cah_registry_resolve(req_hdl, CAH_KIND_REQ, &obj, out_err);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return rc;
  }
  rw = (cah_req_wrap_t *)obj;

  if (op == 2) {
    if (int_arg < (int32_t)HTTP_GET || int_arg > (int32_t)HTTP_CONNECT) {
      wrc = cah_wire_set_error(out_err, -1, 0, 0, "cah_ffi_request_op",
                               "Invalid HttpMethod enum value");
      return cah_keep_err(C_ABSTRACT_HTTP_ERR_INVAL, wrc);
    }
    rw->req.method = (enum HttpMethod)int_arg;
    return cah_wire_set_error(out_err, 0, 0, 0, "cah_ffi_request_op", "OK");
  }
  if (op == 3) {
    char *u = NULL;
    rc = cah_desc_to_cstr(a_desc, a_buf, &u, out_err);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return rc;
    }
    if (rw->req.url != NULL) {
      free(rw->req.url);
    }
    rw->req.url = u;
    return cah_wire_set_error(out_err, 0, 0, 0, "cah_ffi_request_op", "OK");
  }
  if (op == 4) {
    char *k = NULL;
    char *v = NULL;
    rc = cah_desc_to_cstr(a_desc, a_buf, &k, out_err);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return rc;
    }
    rc = cah_desc_to_cstr(b_desc, b_buf, &v, out_err);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return cah_keep_err(rc, cah_bridge_free(k));
    }
    rc = http_headers_add(&rw->req.headers, k, v);
    rc = cah_keep_err(rc, cah_bridge_free(k));
    rc = cah_keep_err(rc, cah_bridge_free(v));
    return cah_wire_from_c_err(out_err, rc, "cah_ffi_request_op");
  }
  if (op == 5) {
    void *bd = NULL;
    size_t bd_len = 0;
    uint32_t eff_len;
    if (a_desc == NULL || memcmp(a_desc->tag, "CAHBUF01", 8) != 0) {
      wrc = cah_wire_set_error(out_err, CAH_COB_ERR_BAD_TAG, 0, 0,
                               "cah_ffi_request_op", "Invalid body CAHBUF01");
      return cah_keep_err(C_ABSTRACT_HTTP_ERR_INVAL, wrc);
    }
    eff_len = a_desc->len;
    if (a_desc->trim_mode != 0 && a_buf != NULL) {
      size_t tl = (eff_len == 0u) ? (size_t)a_desc->cap : (size_t)eff_len;
      while (tl > 0u && a_buf[tl - 1u] == ' ') {
        tl--;
      }
      if (a_desc->trim_mode == 2 && tl > 0u) {
        rc = cah_validate_utf8((const unsigned char *)a_buf, tl);
        if (rc != C_ABSTRACT_HTTP_SUCCESS) {
          wrc = cah_wire_set_error(out_err, CAH_COB_ERR_UTF8_INVAL, 0, 0,
                                   "cah_ffi_request_op", "Invalid UTF-8 body");
          return cah_keep_err(rc, wrc);
        }
      }
      eff_len = (uint32_t)tl;
    }
    rc = cah_cob_to_bytes(a_buf, eff_len, a_desc->cap, &bd, &bd_len, out_err);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return rc;
    }
    if (rw->req.body != NULL) {
      free(rw->req.body);
    }
    rw->req.body = bd;
    rw->req.body_len = bd_len;
    return cah_wire_set_error(out_err, 0, 0, 0, "cah_ffi_request_op", "OK");
  }
  if (op == 6) {
    rw->cancel_flag = int_arg;
    rw->req.cancel_token = &rw->cancel_flag;
    return cah_wire_set_error(out_err, 0, 0, 0, "cah_ffi_request_op", "OK");
  }

  wrc = cah_wire_set_error(out_err, -1, 0, 0, "cah_ffi_request_op",
                           "Invalid request op");
  return cah_keep_err(C_ABSTRACT_HTTP_ERR_INVAL, wrc);
}

NO_DISCARD c_abstract_http_error_t cah_ffi_send(
    const cah_handle_wire_t *cli_hdl, const cah_handle_wire_t *req_hdl,
    int32_t force_raw, cah_handle_wire_t *out_res, cah_error_wire_t *out_err) {
  void *cli_obj = NULL;
  void *req_obj = NULL;
  cah_client_wrap_t *cw;
  cah_req_wrap_t *rw;
  struct HttpResponse *res = NULL;
  c_abstract_http_error_t rc;

  rc = cah_registry_resolve(cli_hdl, CAH_KIND_CLIENT, &cli_obj, out_err);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return rc;
  }
  rc = cah_registry_resolve(req_hdl, CAH_KIND_REQ, &req_obj, out_err);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return rc;
  }
  cw = (cah_client_wrap_t *)cli_obj;
  rw = (cah_req_wrap_t *)req_obj;
  if (cw->jar_h.slot != 0u) {
    void *live_jar = NULL;
    if (cah_registry_resolve(&cw->jar_h, CAH_KIND_JAR, &live_jar, NULL) !=
        C_ABSTRACT_HTTP_SUCCESS) {
      cw->client.config.cookie_jar = NULL;
      cw->jar_h.slot = 0u;
    }
  }

  if (force_raw != 0) {
    struct HttpTransportContext *raw_ctx = NULL;
    c_abstract_http_error_t rci = http_raw_context_init(&raw_ctx);
    rci = cah_keep_err(rci, http_raw_config_apply(raw_ctx, &cw->client.config));
    if (rci == C_ABSTRACT_HTTP_SUCCESS) {
      rc = http_raw_send(raw_ctx, &rw->req, &res);
    } else {
      rc = rci;
    }
    rci = http_raw_context_free(raw_ctx);
    rc = cah_keep_err(rc, rci);
  } else {
    rc = http_client_send(&cw->client, &rw->req, &res);
  }

  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return cah_wire_from_c_err(out_err, rc, "cah_ffi_send");
  }

  rc = cah_registry_register(CAH_KIND_RES, res, out_res, out_err);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    c_abstract_http_error_t frc = http_response_free(res);
    free(res);
    return cah_keep_err(rc, frc);
  }
  if (out_err != NULL) {
    out_err->http_status = (int32_t)res->status_code;
  }
  return C_ABSTRACT_HTTP_SUCCESS;
}

NO_DISCARD c_abstract_http_error_t cah_ffi_response_op(
    int32_t op, cah_handle_wire_t *res_hdl, uint32_t *io_u32,
    cah_buf_desc_wire_t *a_desc, char *a_buf, cah_buf_desc_wire_t *b_desc,
    char *b_buf, cah_error_wire_t *out_err) {
  void *obj = NULL;
  struct HttpResponse *res;
  c_abstract_http_error_t rc;
  c_abstract_http_error_t wrc;

  if (op == 8) {
    rc = cah_registry_unregister(res_hdl, CAH_KIND_RES, &obj, out_err);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return rc;
    }
    res = (struct HttpResponse *)obj;
    rc = http_response_free(res);
    free(res);
    return cah_wire_from_c_err(out_err, rc, "cah_ffi_response_op");
  }

  rc = cah_registry_resolve(res_hdl, CAH_KIND_RES, &obj, out_err);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return rc;
  }
  res = (struct HttpResponse *)obj;

  if (op == 1) {
    if (io_u32 == NULL) {
      wrc = cah_wire_set_error(out_err, -1, 0, 0, "cah_ffi_response_op",
                               "NULL status output");
      return cah_keep_err(C_ABSTRACT_HTTP_ERR_INVAL, wrc);
    }
    *io_u32 = (uint32_t)res->status_code;
    return cah_wire_set_error(out_err, 0, res->status_code, 0,
                              "cah_ffi_response_op", "OK");
  }
  if (op == 2) {
    if (io_u32 == NULL) {
      wrc = cah_wire_set_error(out_err, -1, 0, 0, "cah_ffi_response_op",
                               "NULL body_len output");
      return cah_keep_err(C_ABSTRACT_HTTP_ERR_INVAL, wrc);
    }
    *io_u32 = (uint32_t)res->body_len;
    return cah_wire_set_error(out_err, 0, res->status_code, 0,
                              "cah_ffi_response_op", "OK");
  }
  if (op == 3) {
    size_t off = (io_u32 != NULL) ? (size_t)(*io_u32) : 0u;
    const char *src_p = NULL;
    size_t rem = 0u;
    if (off < res->body_len) {
      src_p = (const char *)res->body + off;
      rem = res->body_len - off;
    }
    return cah_bytes_to_desc(src_p, rem, a_desc, a_buf, out_err);
  }
  if (op == 4) {
    char *k = NULL;
    const char *found = NULL;
    rc = cah_desc_to_cstr(a_desc, a_buf, &k, out_err);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return rc;
    }
    rc = http_headers_get(&res->headers, k, &found);
    rc = cah_keep_err(rc, cah_bridge_free(k));
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return cah_wire_from_c_err(out_err, rc, "cah_ffi_response_op");
    }
    return cah_bytes_to_desc(found, strlen(found), b_desc, b_buf, out_err);
  }
  if (op == 5) {
    if (io_u32 == NULL) {
      wrc = cah_wire_set_error(out_err, -1, 0, 0, "cah_ffi_response_op",
                               "NULL header count output");
      return cah_keep_err(C_ABSTRACT_HTTP_ERR_INVAL, wrc);
    }
    *io_u32 = (uint32_t)res->headers.count;
    return cah_wire_set_error(out_err, 0, res->status_code, 0,
                              "cah_ffi_response_op", "OK");
  }
  if (op == 6) {
    uint32_t idx;
    if (io_u32 == NULL || (size_t)(*io_u32) >= res->headers.count) {
      wrc = cah_wire_set_error(out_err, -1, 0, 0, "cah_ffi_response_op",
                               "Response header index out of range");
      return cah_keep_err(C_ABSTRACT_HTTP_ERR_INVAL, wrc);
    }
    idx = *io_u32;
    rc = cah_bytes_to_desc(res->headers.headers[idx].key,
                           strlen(res->headers.headers[idx].key), a_desc, a_buf,
                           out_err);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return rc;
    }
    return cah_bytes_to_desc(res->headers.headers[idx].value,
                             strlen(res->headers.headers[idx].value), b_desc,
                             b_buf, out_err);
  }
  if (op == 7) {
    char *path = NULL;
    rc = cah_desc_to_cstr(a_desc, a_buf, &path, out_err);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return rc;
    }
    rc = http_response_save_to_file(res, path);
    rc = cah_keep_err(rc, cah_bridge_free(path));
    return cah_wire_from_c_err(out_err, rc, "cah_ffi_response_op");
  }

  wrc = cah_wire_set_error(out_err, -1, 0, 0, "cah_ffi_response_op",
                           "Invalid response op");
  return cah_keep_err(C_ABSTRACT_HTTP_ERR_INVAL, wrc);
}

NO_DISCARD c_abstract_http_error_t
cah_ffi_multi_op(int32_t op, cah_handle_wire_t *primary_hdl,
                 const cah_handle_wire_t *aux_hdl, int32_t *io_i32,
                 cah_handle_wire_t *out_hdl, cah_error_wire_t *out_err) {
  void *obj = NULL;
  c_abstract_http_error_t rc;
  c_abstract_http_error_t wrc;

  if (op == 1) {
    void *mem = NULL;
    cah_multi_wrap_t *mw;
    rc = cah_bridge_alloc(sizeof(cah_multi_wrap_t), &mem);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return cah_wire_from_c_err(out_err, rc, "cah_ffi_multi_op");
    }
    mw = (cah_multi_wrap_t *)mem;
    rc = http_multi_request_init(&mw->multi);
    rc = cah_keep_err(
        rc, cah_registry_register(CAH_KIND_MULTI, mw, primary_hdl, out_err));
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      c_abstract_http_error_t frc = http_multi_request_free(&mw->multi);
      frc = cah_keep_err(frc, cah_bridge_free(mw));
      return cah_keep_err(rc, frc);
    }
    return C_ABSTRACT_HTTP_SUCCESS;
  }

  if (op == 10) {
    cah_multi_wrap_t *mw;
    size_t i;
    rc = cah_registry_unregister(primary_hdl, CAH_KIND_MULTI, &obj, out_err);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return rc;
    }
    mw = (cah_multi_wrap_t *)obj;
    if (mw->futures != NULL) {
      for (i = 0; i < mw->futures_count; i++) {
        if (mw->futures[i] != NULL) {
          if (mw->futures[i]->response != NULL) {
            rc = cah_keep_err(rc, http_response_free(mw->futures[i]->response));
            free(mw->futures[i]->response);
            mw->futures[i]->response = NULL;
          }
          rc = cah_keep_err(rc, http_future_free(mw->futures[i]));
          rc = cah_keep_err(rc, cah_bridge_free(mw->futures[i]));
        }
      }
      rc = cah_keep_err(rc, cah_bridge_free(mw->futures));
    }
    rc = cah_keep_err(rc, http_multi_request_free(&mw->multi));
    rc = cah_keep_err(rc, cah_bridge_free(mw));
    return cah_wire_from_c_err(out_err, rc, "cah_ffi_multi_op");
  }

  if (op == 2 || op == 3 || op == 4) {
    cah_multi_wrap_t *mw;
    rc = cah_registry_resolve(primary_hdl, CAH_KIND_MULTI, &obj, out_err);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return rc;
    }
    mw = (cah_multi_wrap_t *)obj;
    if (op == 2) {
      void *req_obj = NULL;
      rc = cah_registry_resolve(aux_hdl, CAH_KIND_REQ, &req_obj, out_err);
      if (rc != C_ABSTRACT_HTTP_SUCCESS) {
        return rc;
      }
      rc =
          http_multi_request_add(&mw->multi, &((cah_req_wrap_t *)req_obj)->req);
      return cah_wire_from_c_err(out_err, rc, "cah_ffi_multi_op");
    }
    if (op == 3) {
      void *cli_obj = NULL;
      void *farr = NULL;
      size_t i;
      int fail_fast = (io_i32 != NULL) ? (int)(*io_i32) : 0;
      rc = cah_registry_resolve(aux_hdl, CAH_KIND_CLIENT, &cli_obj, out_err);
      if (rc != C_ABSTRACT_HTTP_SUCCESS) {
        return rc;
      }
      if (mw->multi.count == 0u) {
        wrc = cah_wire_set_error(out_err, -1, 0, 0, "cah_ffi_multi_op",
                                 "Empty multi-request batch");
        return cah_keep_err(C_ABSTRACT_HTTP_ERR_INVAL, wrc);
      }
      rc = cah_bridge_alloc(mw->multi.count * sizeof(struct HttpFuture *),
                            &farr);
      if (rc != C_ABSTRACT_HTTP_SUCCESS) {
        return cah_wire_from_c_err(out_err, rc, "cah_ffi_multi_op");
      }
      mw->futures = (struct HttpFuture **)farr;
      mw->futures_count = mw->multi.count;
      for (i = 0; i < mw->futures_count; i++) {
        void *fmem = NULL;
        rc = cah_bridge_alloc(sizeof(struct HttpFuture), &fmem);
        if (rc != C_ABSTRACT_HTTP_SUCCESS) {
          return cah_wire_from_c_err(out_err, rc, "cah_ffi_multi_op");
        }
        mw->futures[i] = (struct HttpFuture *)fmem;
        rc = cah_keep_err(rc, http_future_init(mw->futures[i]));
      }
      rc = cah_keep_err(
          rc, http_client_send_multi(&((cah_client_wrap_t *)cli_obj)->client,
                                     mw->multi.requests, mw->multi.count,
                                     mw->futures, cah_tramp_on_progress,
                                     &mw->progress_cb, fail_fast));
      return cah_wire_from_c_err(out_err, rc, "cah_ffi_multi_op");
    }
    {
      void *fw_mem = NULL;
      cah_fut_wrap_t *fw;
      size_t idx;
      if (io_i32 == NULL || *io_i32 < 0 ||
          (size_t)(*io_i32) >= mw->futures_count) {
        wrc = cah_wire_set_error(out_err, -1, 0, 0, "cah_ffi_multi_op",
                                 "Future index out of range");
        return cah_keep_err(C_ABSTRACT_HTTP_ERR_INVAL, wrc);
      }
      idx = (size_t)(*io_i32);
      rc = cah_bridge_alloc(sizeof(cah_fut_wrap_t), &fw_mem);
      if (rc != C_ABSTRACT_HTTP_SUCCESS) {
        return cah_wire_from_c_err(out_err, rc, "cah_ffi_multi_op");
      }
      fw = (cah_fut_wrap_t *)fw_mem;
      fw->fut = mw->futures[idx];
      rc = cah_registry_register(CAH_KIND_FUT, fw, out_hdl, out_err);
      if (rc != C_ABSTRACT_HTTP_SUCCESS) {
        return cah_keep_err(rc, cah_bridge_free(fw));
      }
      return C_ABSTRACT_HTTP_SUCCESS;
    }
  }

  if (op == 9) {
    cah_fut_wrap_t *fw;
    rc = cah_registry_unregister(primary_hdl, CAH_KIND_FUT, &obj, out_err);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return rc;
    }
    fw = (cah_fut_wrap_t *)obj;
    rc = cah_keep_err(rc, cah_bridge_free(fw));
    return cah_wire_from_c_err(out_err, rc, "cah_ffi_multi_op");
  }

  if (op >= 5 && op <= 8) {
    cah_fut_wrap_t *fw;
    rc = cah_registry_resolve(primary_hdl, CAH_KIND_FUT, &obj, out_err);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return rc;
    }
    fw = (cah_fut_wrap_t *)obj;
    if (op == 5) {
      rc = http_future_await(fw->fut);
      return cah_wire_from_c_err(out_err, rc, "cah_ffi_multi_op");
    }
    if (op == 6) {
      rc = http_future_cancel(fw->fut);
      return cah_wire_from_c_err(out_err, rc, "cah_ffi_multi_op");
    }
    if (op == 7) {
      if (io_i32 == NULL) {
        wrc = cah_wire_set_error(out_err, -1, 0, 0, "cah_ffi_multi_op",
                                 "NULL is_ready pointer");
        return cah_keep_err(C_ABSTRACT_HTTP_ERR_INVAL, wrc);
      }
      *io_i32 = fw->fut->is_ready;
      return cah_wire_set_error(out_err, 0, 0, 0, "cah_ffi_multi_op", "OK");
    }
    {
      struct HttpResponse *detached;
      if (fw->fut->response == NULL) {
        c_abstract_http_error_t fe =
            (fw->fut->error_code != 0)
                ? (c_abstract_http_error_t)fw->fut->error_code
                : C_ABSTRACT_HTTP_ERR_INVAL;
        return cah_wire_from_c_err(out_err, fe, "cah_ffi_multi_op");
      }
      detached = fw->fut->response;
      fw->fut->response = NULL;
      if (io_i32 != NULL) {
        *io_i32 = detached->status_code;
      }
      rc = cah_registry_register(CAH_KIND_RES, detached, out_hdl, out_err);
      if (rc != C_ABSTRACT_HTTP_SUCCESS) {
        c_abstract_http_error_t frc = http_response_free(detached);
        free(detached);
        return cah_keep_err(rc, frc);
      }
      return C_ABSTRACT_HTTP_SUCCESS;
    }
  }

  wrc = cah_wire_set_error(out_err, -1, 0, 0, "cah_ffi_multi_op",
                           "Invalid multi/future op");
  return cah_keep_err(C_ABSTRACT_HTTP_ERR_INVAL, wrc);
}

/**
 * @brief Extracts an optional C string (`NULL` when empty) from `descs[idx]`.
 * @param[in] descs Array of descriptors.
 * @param[in] bufs Array of buffer pointers.
 * @param[in] idx Slot index (`0..7`).
 * @param[in] required Non-zero if empty/missing string is an error.
 * @param[out] out_s Receives heap string or `NULL`.
 * @param[out] out_err COBOL error wire record.
 * @return C_ABSTRACT_HTTP_SUCCESS or error code.
 */
static NO_DISCARD c_abstract_http_error_t
cah_oauth_arg(const cah_buf_desc_wire_t *descs, char **bufs, size_t idx,
              int required, char **out_s, cah_error_wire_t *out_err) {
  char *s = NULL;
  c_abstract_http_error_t rc;
  *out_s = NULL;
  if (descs[idx].cap == 0u) {
    if (required) {
      c_abstract_http_error_t wrc = cah_wire_set_error(
          out_err, -1, 0, 0, "cah_ffi_auth_oauth2_op", "Missing required arg");
      return cah_keep_err(C_ABSTRACT_HTTP_ERR_INVAL, wrc);
    }
    return C_ABSTRACT_HTTP_SUCCESS;
  }
  rc = cah_desc_to_cstr(&descs[idx], bufs[idx], &s, out_err);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return rc;
  }
  if (s[0] == '\0' && !required) {
    rc = cah_bridge_free(s);
    return rc;
  }
  *out_s = s;
  return C_ABSTRACT_HTTP_SUCCESS;
}

/**
 * @brief Releases prior owned allocations inside an initialized request wrapper
 *        before re-initializing it via an OAuth 2.0 helper.
 * @param[in,out] rw Request wrapper to reset.
 * @return C_ABSTRACT_HTTP_SUCCESS or error code.
 */
static NO_DISCARD c_abstract_http_error_t
cah_req_reset_for_reinit(cah_req_wrap_t *rw) {
  c_abstract_http_error_t rc = cah_free_owned_part_data(&rw->req.parts);
  rc = cah_keep_err(rc, http_request_free(&rw->req));
  rc = cah_keep_err(rc, http_request_init(&rw->req));
  return rc;
}

NO_DISCARD c_abstract_http_error_t cah_ffi_auth_oauth2_op(
    int32_t op, const cah_handle_wire_t *req_hdl, uint16_t port,
    cah_buf_desc_wire_t *descs, char **bufs, cah_error_wire_t *out_err) {
  void *req_obj = NULL;
  struct HttpRequest *req = NULL;
  char *s[8];
  size_t i;
  c_abstract_http_error_t rc = C_ABSTRACT_HTTP_SUCCESS;
  c_abstract_http_error_t wrc;

  if (descs == NULL || bufs == NULL) {
    wrc = cah_wire_set_error(out_err, -1, 0, 0, "cah_ffi_auth_oauth2_op",
                             "NULL descriptors or buffers");
    return cah_keep_err(C_ABSTRACT_HTTP_ERR_INVAL, wrc);
  }
  for (i = 0; i < 8u; i++) {
    s[i] = NULL;
  }

  if (op >= 1 && op <= 18) {
    rc = cah_registry_resolve(req_hdl, CAH_KIND_REQ, &req_obj, out_err);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return rc;
    }
    req = &((cah_req_wrap_t *)req_obj)->req;
  }

  switch (op) {
  case 1: /* set_auth_bearer */
    rc = cah_oauth_arg(descs, bufs, 0, 1, &s[0], out_err);
    if (rc == C_ABSTRACT_HTTP_SUCCESS) {
      rc = cah_wire_from_c_err(out_err, http_request_set_auth_bearer(req, s[0]),
                               "cah_ffi_auth_oauth2_op");
    }
    break;
  case 2: /* set_auth_basic */
    rc = cah_oauth_arg(descs, bufs, 0, 1, &s[0], out_err);
    if (rc == C_ABSTRACT_HTTP_SUCCESS) {
      rc = cah_wire_from_c_err(out_err, http_request_set_auth_basic(req, s[0]),
                               "cah_ffi_auth_oauth2_op");
    }
    break;
  case 3: /* set_auth_basic_userpwd */
    rc = cah_oauth_arg(descs, bufs, 0, 1, &s[0], out_err);
    if (rc == C_ABSTRACT_HTTP_SUCCESS)
      rc = cah_oauth_arg(descs, bufs, 1, 1, &s[1], out_err);
    if (rc == C_ABSTRACT_HTTP_SUCCESS) {
      rc = cah_wire_from_c_err(
          out_err, http_request_set_auth_basic_userpwd(req, s[0], s[1]),
          "cah_ffi_auth_oauth2_op");
    }
    break;
  case 10: /* password_grant */
    rc = cah_oauth_arg(descs, bufs, 0, 1, &s[0], out_err);
    if (rc == C_ABSTRACT_HTTP_SUCCESS)
      rc = cah_oauth_arg(descs, bufs, 1, 1, &s[1], out_err);
    if (rc == C_ABSTRACT_HTTP_SUCCESS)
      rc = cah_oauth_arg(descs, bufs, 2, 1, &s[2], out_err);
    if (rc == C_ABSTRACT_HTTP_SUCCESS)
      rc = cah_oauth_arg(descs, bufs, 3, 0, &s[3], out_err);
    if (rc == C_ABSTRACT_HTTP_SUCCESS)
      rc = cah_oauth_arg(descs, bufs, 4, 0, &s[4], out_err);
    if (rc == C_ABSTRACT_HTTP_SUCCESS)
      rc = cah_oauth_arg(descs, bufs, 5, 0, &s[5], out_err);
    if (rc == C_ABSTRACT_HTTP_SUCCESS) {
      rc = cah_req_reset_for_reinit((cah_req_wrap_t *)req_obj);
      rc = cah_keep_err(rc, http_request_init_oauth2_password_grant(
                                req, s[0], s[1], s[2], s[3], s[4], s[5]));
      rc = cah_wire_from_c_err(out_err, rc, "cah_ffi_auth_oauth2_op");
    }
    break;
  case 11: /* refresh_token_grant */
    rc = cah_oauth_arg(descs, bufs, 0, 1, &s[0], out_err);
    if (rc == C_ABSTRACT_HTTP_SUCCESS)
      rc = cah_oauth_arg(descs, bufs, 1, 1, &s[1], out_err);
    if (rc == C_ABSTRACT_HTTP_SUCCESS)
      rc = cah_oauth_arg(descs, bufs, 2, 0, &s[2], out_err);
    if (rc == C_ABSTRACT_HTTP_SUCCESS)
      rc = cah_oauth_arg(descs, bufs, 3, 0, &s[3], out_err);
    if (rc == C_ABSTRACT_HTTP_SUCCESS)
      rc = cah_oauth_arg(descs, bufs, 4, 0, &s[4], out_err);
    if (rc == C_ABSTRACT_HTTP_SUCCESS) {
      rc = cah_req_reset_for_reinit((cah_req_wrap_t *)req_obj);
      rc = cah_keep_err(rc, http_request_init_oauth2_refresh_token_grant(
                                req, s[0], s[1], s[2], s[3], s[4]));
      rc = cah_wire_from_c_err(out_err, rc, "cah_ffi_auth_oauth2_op");
    }
    break;
  case 12: /* authorization_code_grant */
    rc = cah_oauth_arg(descs, bufs, 0, 1, &s[0], out_err);
    if (rc == C_ABSTRACT_HTTP_SUCCESS)
      rc = cah_oauth_arg(descs, bufs, 1, 1, &s[1], out_err);
    if (rc == C_ABSTRACT_HTTP_SUCCESS)
      rc = cah_oauth_arg(descs, bufs, 2, 0, &s[2], out_err);
    if (rc == C_ABSTRACT_HTTP_SUCCESS)
      rc = cah_oauth_arg(descs, bufs, 3, 0, &s[3], out_err);
    if (rc == C_ABSTRACT_HTTP_SUCCESS)
      rc = cah_oauth_arg(descs, bufs, 4, 0, &s[4], out_err);
    if (rc == C_ABSTRACT_HTTP_SUCCESS)
      rc = cah_oauth_arg(descs, bufs, 5, 0, &s[5], out_err);
    if (rc == C_ABSTRACT_HTTP_SUCCESS) {
      rc = cah_req_reset_for_reinit((cah_req_wrap_t *)req_obj);
      rc = cah_keep_err(rc, http_request_init_oauth2_authorization_code_grant(
                                req, s[0], s[1], s[2], s[3], s[4], s[5]));
      rc = cah_wire_from_c_err(out_err, rc, "cah_ffi_auth_oauth2_op");
    }
    break;
  case 13: /* client_credentials_grant */
    rc = cah_oauth_arg(descs, bufs, 0, 1, &s[0], out_err);
    if (rc == C_ABSTRACT_HTTP_SUCCESS)
      rc = cah_oauth_arg(descs, bufs, 1, 0, &s[1], out_err);
    if (rc == C_ABSTRACT_HTTP_SUCCESS)
      rc = cah_oauth_arg(descs, bufs, 2, 0, &s[2], out_err);
    if (rc == C_ABSTRACT_HTTP_SUCCESS)
      rc = cah_oauth_arg(descs, bufs, 3, 0, &s[3], out_err);
    if (rc == C_ABSTRACT_HTTP_SUCCESS) {
      rc = cah_req_reset_for_reinit((cah_req_wrap_t *)req_obj);
      rc = cah_keep_err(rc, http_request_init_oauth2_client_credentials_grant(
                                req, s[0], s[1], s[2], s[3]));
      rc = cah_wire_from_c_err(out_err, rc, "cah_ffi_auth_oauth2_op");
    }
    break;
  case 14: /* jwt_bearer_grant */
    rc = cah_oauth_arg(descs, bufs, 0, 1, &s[0], out_err);
    if (rc == C_ABSTRACT_HTTP_SUCCESS)
      rc = cah_oauth_arg(descs, bufs, 1, 1, &s[1], out_err);
    if (rc == C_ABSTRACT_HTTP_SUCCESS)
      rc = cah_oauth_arg(descs, bufs, 2, 0, &s[2], out_err);
    if (rc == C_ABSTRACT_HTTP_SUCCESS) {
      rc = cah_req_reset_for_reinit((cah_req_wrap_t *)req_obj);
      rc = cah_keep_err(
          rc, http_request_init_oauth2_jwt_bearer_grant(req, s[0], s[1], s[2]));
      rc = cah_wire_from_c_err(out_err, rc, "cah_ffi_auth_oauth2_op");
    }
    break;
  case 15: /* device_authorization */
    rc = cah_oauth_arg(descs, bufs, 0, 1, &s[0], out_err);
    if (rc == C_ABSTRACT_HTTP_SUCCESS)
      rc = cah_oauth_arg(descs, bufs, 1, 1, &s[1], out_err);
    if (rc == C_ABSTRACT_HTTP_SUCCESS)
      rc = cah_oauth_arg(descs, bufs, 2, 0, &s[2], out_err);
    if (rc == C_ABSTRACT_HTTP_SUCCESS) {
      rc = cah_req_reset_for_reinit((cah_req_wrap_t *)req_obj);
      rc = cah_keep_err(rc,
                        http_request_init_oauth2_device_authorization_request(
                            req, s[0], s[1], s[2]));
      rc = cah_wire_from_c_err(out_err, rc, "cah_ffi_auth_oauth2_op");
    }
    break;
  case 16: /* device_access_token */
    rc = cah_oauth_arg(descs, bufs, 0, 1, &s[0], out_err);
    if (rc == C_ABSTRACT_HTTP_SUCCESS)
      rc = cah_oauth_arg(descs, bufs, 1, 1, &s[1], out_err);
    if (rc == C_ABSTRACT_HTTP_SUCCESS)
      rc = cah_oauth_arg(descs, bufs, 2, 1, &s[2], out_err);
    if (rc == C_ABSTRACT_HTTP_SUCCESS) {
      rc = cah_req_reset_for_reinit((cah_req_wrap_t *)req_obj);
      rc =
          cah_keep_err(rc, http_request_init_oauth2_device_access_token_request(
                               req, s[0], s[1], s[2]));
      rc = cah_wire_from_c_err(out_err, rc, "cah_ffi_auth_oauth2_op");
    }
    break;
  case 17: /* token_revocation */
    rc = cah_oauth_arg(descs, bufs, 0, 1, &s[0], out_err);
    if (rc == C_ABSTRACT_HTTP_SUCCESS)
      rc = cah_oauth_arg(descs, bufs, 1, 1, &s[1], out_err);
    if (rc == C_ABSTRACT_HTTP_SUCCESS)
      rc = cah_oauth_arg(descs, bufs, 2, 0, &s[2], out_err);
    if (rc == C_ABSTRACT_HTTP_SUCCESS)
      rc = cah_oauth_arg(descs, bufs, 3, 0, &s[3], out_err);
    if (rc == C_ABSTRACT_HTTP_SUCCESS)
      rc = cah_oauth_arg(descs, bufs, 4, 0, &s[4], out_err);
    if (rc == C_ABSTRACT_HTTP_SUCCESS) {
      rc = cah_req_reset_for_reinit((cah_req_wrap_t *)req_obj);
      rc = cah_keep_err(rc, http_request_init_oauth2_token_revocation(
                                req, s[0], s[1], s[2], s[3], s[4]));
      rc = cah_wire_from_c_err(out_err, rc, "cah_ffi_auth_oauth2_op");
    }
    break;
  case 18: /* token_introspection */
    rc = cah_oauth_arg(descs, bufs, 0, 1, &s[0], out_err);
    if (rc == C_ABSTRACT_HTTP_SUCCESS)
      rc = cah_oauth_arg(descs, bufs, 1, 1, &s[1], out_err);
    if (rc == C_ABSTRACT_HTTP_SUCCESS)
      rc = cah_oauth_arg(descs, bufs, 2, 0, &s[2], out_err);
    if (rc == C_ABSTRACT_HTTP_SUCCESS)
      rc = cah_oauth_arg(descs, bufs, 3, 0, &s[3], out_err);
    if (rc == C_ABSTRACT_HTTP_SUCCESS)
      rc = cah_oauth_arg(descs, bufs, 4, 0, &s[4], out_err);
    if (rc == C_ABSTRACT_HTTP_SUCCESS) {
      rc = cah_req_reset_for_reinit((cah_req_wrap_t *)req_obj);
      rc = cah_keep_err(rc, http_request_init_oauth2_token_introspection(
                                req, s[0], s[1], s[2], s[3], s[4]));
      rc = cah_wire_from_c_err(out_err, rc, "cah_ffi_auth_oauth2_op");
    }
    break;
  case 19: { /* build_authorization_url -> slot 7 */
    char *built_url = NULL;
    rc = cah_oauth_arg(descs, bufs, 0, 1, &s[0], out_err);
    if (rc == C_ABSTRACT_HTTP_SUCCESS)
      rc = cah_oauth_arg(descs, bufs, 1, 1, &s[1], out_err);
    if (rc == C_ABSTRACT_HTTP_SUCCESS)
      rc = cah_oauth_arg(descs, bufs, 2, 1, &s[2], out_err);
    if (rc == C_ABSTRACT_HTTP_SUCCESS)
      rc = cah_oauth_arg(descs, bufs, 3, 0, &s[3], out_err);
    if (rc == C_ABSTRACT_HTTP_SUCCESS)
      rc = cah_oauth_arg(descs, bufs, 4, 0, &s[4], out_err);
    if (rc == C_ABSTRACT_HTTP_SUCCESS)
      rc = cah_oauth_arg(descs, bufs, 5, 0, &s[5], out_err);
    if (rc == C_ABSTRACT_HTTP_SUCCESS)
      rc = cah_oauth_arg(descs, bufs, 6, 0, &s[6], out_err);
    if (rc == C_ABSTRACT_HTTP_SUCCESS) {
      const char *pkce_m = (s[6] != NULL) ? "S256" : NULL;
      rc = http_oauth2_build_authorization_url(s[0], s[1], s[2], s[3], s[4],
                                               s[5], s[6], pkce_m, &built_url);
      rc = cah_keep_err(rc, cah_bytes_to_desc(built_url, strlen(built_url),
                                              &descs[7], bufs[7], out_err));
      free(built_url);
    }
    break;
  }
  case 20: { /* localhost_intercept -> slots 1..4 */
    char *c_code = NULL;
    char *c_state = NULL;
    char *c_err = NULL;
    char *c_desc = NULL;
    rc = cah_oauth_arg(descs, bufs, 0, 0, &s[0], out_err);
    if (rc == C_ABSTRACT_HTTP_SUCCESS) {
      const char *html = (s[0] != NULL)
                             ? s[0]
                             : "HTTP/1.1 200 OK\r\nContent-Length: 2\r\n\r\nOK";
      rc = http_oauth2_localhost_intercept(port, html, &c_code, &c_state,
                                           &c_err, &c_desc);
      if (rc != C_ABSTRACT_HTTP_SUCCESS) {
        rc = cah_wire_from_c_err(out_err, rc, "cah_ffi_auth_oauth2_op");
      } else {
        rc = cah_bytes_to_desc(c_code, c_code ? strlen(c_code) : 0u, &descs[1],
                               bufs[1], out_err);
        if (rc == C_ABSTRACT_HTTP_SUCCESS)
          rc = cah_bytes_to_desc(c_state, c_state ? strlen(c_state) : 0u,
                                 &descs[2], bufs[2], out_err);
        if (rc == C_ABSTRACT_HTTP_SUCCESS)
          rc = cah_bytes_to_desc(c_err, c_err ? strlen(c_err) : 0u, &descs[3],
                                 bufs[3], out_err);
        if (rc == C_ABSTRACT_HTTP_SUCCESS)
          rc = cah_bytes_to_desc(c_desc, c_desc ? strlen(c_desc) : 0u,
                                 &descs[4], bufs[4], out_err);
      }
      free(c_code);
      free(c_state);
      free(c_err);
      free(c_desc);
    }
    break;
  }
  default:
    wrc = cah_wire_set_error(out_err, -1, 0, 0, "cah_ffi_auth_oauth2_op",
                             "Invalid auth/OAuth2 op");
    rc = cah_keep_err(C_ABSTRACT_HTTP_ERR_INVAL, wrc);
    break;
  }

  for (i = 0; i < 8u; i++) {
    if (s[i] != NULL) {
      rc = cah_keep_err(rc, cah_bridge_free(s[i]));
    }
  }
  return rc;
}

NO_DISCARD c_abstract_http_error_t
cah_ffi_oauth2_flat(int32_t op, const cah_handle_wire_t *req_hdl, uint16_t port,
                    uint32_t stride, cah_buf_desc_wire_t *descs,
                    char *flat_bufs, cah_error_wire_t *out_err) {
  char *ptrs[8];
  size_t i;
  if (flat_bufs == NULL || stride == 0u) {
    c_abstract_http_error_t wrc = cah_wire_set_error(
        out_err, -1, 0, 0, "cah_ffi_oauth2_flat", "Invalid flat buffer stride");
    return cah_keep_err(C_ABSTRACT_HTTP_ERR_INVAL, wrc);
  }
  for (i = 0; i < 8u; i++) {
    ptrs[i] = flat_bufs + (i * (size_t)stride);
  }
  return cah_ffi_auth_oauth2_op(op, req_hdl, port, descs, ptrs, out_err);
}

NO_DISCARD c_abstract_http_error_t cah_ffi_ws_op(
    int32_t op, cah_handle_wire_t *ws_hdl, const cah_handle_wire_t *cli_hdl,
    const cah_handle_wire_t *req_hdl, int32_t int_arg,
    cah_buf_desc_wire_t *desc, char *buf, cah_event_wire_t *out_ev,
    cah_error_wire_t *out_err) {
  void *obj = NULL;
  cah_ws_wrap_t *ww;
  c_abstract_http_error_t rc;
  c_abstract_http_error_t wrc;

  if (op == 1) {
    void *req_obj = NULL;
    void *mem = NULL;
    rc = cah_registry_resolve(req_hdl, CAH_KIND_REQ, &req_obj, out_err);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return rc;
    }
    rc = cah_bridge_alloc(sizeof(cah_ws_wrap_t), &mem);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return cah_wire_from_c_err(out_err, rc, "cah_ffi_ws_op");
    }
    ww = (cah_ws_wrap_t *)mem;
    ww->req_wrap = (cah_req_wrap_t *)req_obj;
    ww->c.masking_preference = int_arg;
    ww->cb.mode = CAH_CB_MODE_PULL;
    ww->cb.exit_flag = &ww->exit_flag;
    if (desc != NULL && desc->cap > 0u) {
      rc = cah_desc_to_cstr(desc, buf, &ww->subproto_str, out_err);
      if (rc != C_ABSTRACT_HTTP_SUCCESS) {
        return cah_keep_err(rc, cah_bridge_free(ww));
      }
      if (ww->subproto_str[0] != '\0') {
        ww->c.subprotocols = ww->subproto_str;
      }
    }
    rc = c_abstract_http_ws_init(&ww->req_wrap->req, &ww->c);
    rc = cah_keep_err(rc,
                      cah_registry_register(CAH_KIND_WS, ww, ws_hdl, out_err));
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      c_abstract_http_error_t frc = c_abstract_http_ws_free(&ww->req_wrap->req);
      ww->req_wrap->req.on_chunk = NULL;
      ww->req_wrap->req.on_chunk_user_data = NULL;
      ww->req_wrap->req.read_chunk = NULL;
      ww->req_wrap->req.read_chunk_user_data = NULL;
      frc = cah_keep_err(frc, cah_bridge_free(ww->subproto_str));
      frc = cah_keep_err(frc, cah_bridge_free(ww));
      return cah_keep_err(rc, frc);
    }
    return C_ABSTRACT_HTTP_SUCCESS;
  }

  if (op == 8) {
    return cah_cb_poll_next_event(out_ev, desc, buf, out_err);
  }

  if (op == 10) {
    rc = cah_registry_unregister(ws_hdl, CAH_KIND_WS, &obj, out_err);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return rc;
    }
    ww = (cah_ws_wrap_t *)obj;
    rc = c_abstract_http_ws_free(&ww->req_wrap->req);
    ww->req_wrap->req.on_chunk = NULL;
    ww->req_wrap->req.on_chunk_user_data = NULL;
    ww->req_wrap->req.read_chunk = NULL;
    ww->req_wrap->req.read_chunk_user_data = NULL;
    rc = cah_keep_err(rc, cah_bridge_free(ww->subproto_str));
    rc = cah_keep_err(rc, cah_bridge_free(ww));
    return cah_wire_from_c_err(out_err, rc, "cah_ffi_ws_op");
  }

  rc = cah_registry_resolve(ws_hdl, CAH_KIND_WS, &obj, out_err);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return rc;
  }
  ww = (cah_ws_wrap_t *)obj;

  if (op == 2) {
    rc = c_abstract_http_ws_set_tls_hooks(&ww->req_wrap->req, NULL);
    return cah_wire_from_c_err(out_err, rc, "cah_ffi_ws_op");
  }
  if (op == 3 || op == 4 || op == 5) {
    void *cli_obj = NULL;
    struct HttpClient *cli;
    rc = cah_registry_resolve(cli_hdl, CAH_KIND_CLIENT, &cli_obj, out_err);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return rc;
    }
    cli = &((cah_client_wrap_t *)cli_obj)->client;
    ww->exit_flag = 0;
    ww->cb.seen_events = 0;
    ww->cb.auto_exit_count = (int_arg > 0) ? int_arg : 0;
    if (op == 3) {
      struct HttpClient ws_cli = *cli;
      ws_cli.send = NULL;
      rc = c_abstract_http_ws_sync_read_loop(
          &ws_cli, &ww->req_wrap->req, cah_tramp_ws_on_message,
          cah_tramp_ws_on_error, cah_tramp_ws_on_close, &ww->cb,
          &ww->exit_flag);
    } else if (op == 4) {
      if (cli->loop == NULL) {
        rc = cah_keep_err(rc, http_loop_init(&cli->loop));
      }
      rc = cah_keep_err(rc, c_abstract_http_ws_async_connect(
                                cli, &ww->req_wrap->req,
                                cah_tramp_ws_on_message, cah_tramp_ws_on_error,
                                cah_tramp_ws_on_close, &ww->cb));
    } else {
      if (cli->loop == NULL) {
        rc = cah_keep_err(rc, http_loop_init(&cli->loop));
      }
      rc = cah_keep_err(rc, c_abstract_http_ws_async_register(
                                cli, &ww->req_wrap->req,
                                cah_tramp_ws_on_message, cah_tramp_ws_on_error,
                                cah_tramp_ws_on_close, &ww->cb));
    }
    return cah_wire_from_c_err(out_err, rc, "cah_ffi_ws_op");
  }
  if (op == 6 || op == 7) {
    void *payload = NULL;
    size_t plen = 0;
    if (desc != NULL) {
      if (memcmp(desc->tag, "CAHBUF01", 8) != 0) {
        wrc = cah_wire_set_error(out_err, CAH_COB_ERR_BAD_TAG, 0, 0,
                                 "cah_ffi_ws_op", "Bad WS payload CAHBUF01");
        return cah_keep_err(C_ABSTRACT_HTTP_ERR_INVAL, wrc);
      }
      if (int_arg == (int32_t)C_ABSTRACT_HTTP_WS_OPCODE_TEXT &&
          desc->len > 0u) {
        rc = cah_validate_utf8((const unsigned char *)buf, (size_t)desc->len);
        if (rc != C_ABSTRACT_HTTP_SUCCESS) {
          wrc = cah_wire_set_error(out_err, CAH_COB_ERR_UTF8_INVAL, 0, 0,
                                   "cah_ffi_ws_op", "Invalid UTF-8 WS text");
          return cah_keep_err(rc, wrc);
        }
      }
      rc =
          cah_cob_to_bytes(buf, desc->len, desc->cap, &payload, &plen, out_err);
      if (rc != C_ABSTRACT_HTTP_SUCCESS) {
        return rc;
      }
    }
    if (op == 6) {
      rc = c_abstract_http_ws_send(&ww->req_wrap->req,
                                   (enum c_abstract_http_ws_opcode)int_arg,
                                   (const unsigned char *)payload, plen);
    } else {
      rc = c_abstract_http_ws_send_async(
          &ww->req_wrap->req, (enum c_abstract_http_ws_opcode)int_arg,
          (const unsigned char *)payload, plen);
    }
    rc = cah_keep_err(rc, cah_bridge_free(payload));
    return cah_wire_from_c_err(out_err, rc, "cah_ffi_ws_op");
  }
  if (op == 9) {
    rc = c_abstract_http_ws_close(&ww->req_wrap->req, (int)int_arg);
    return cah_wire_from_c_err(out_err, rc, "cah_ffi_ws_op");
  }

  wrc = cah_wire_set_error(out_err, -1, 0, 0, "cah_ffi_ws_op", "Invalid WS op");
  return cah_keep_err(C_ABSTRACT_HTTP_ERR_INVAL, wrc);
}

NO_DISCARD c_abstract_http_error_t cah_ffi_sse_op(
    int32_t op, cah_handle_wire_t *sse_hdl, const cah_handle_wire_t *cli_hdl,
    const cah_handle_wire_t *req_hdl, int32_t retry_ms,
    cah_buf_desc_wire_t *desc, char *buf, cah_event_wire_t *out_ev,
    cah_error_wire_t *out_err) {
  void *obj = NULL;
  cah_sse_wrap_t *sw;
  c_abstract_http_error_t rc;
  c_abstract_http_error_t wrc;

  if (op == 1) {
    void *req_obj = NULL;
    void *mem = NULL;
    rc = cah_registry_resolve(req_hdl, CAH_KIND_REQ, &req_obj, out_err);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return rc;
    }
    rc = cah_bridge_alloc(sizeof(cah_sse_wrap_t), &mem);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return cah_wire_from_c_err(out_err, rc, "cah_ffi_sse_op");
    }
    sw = (cah_sse_wrap_t *)mem;
    sw->req_wrap = (cah_req_wrap_t *)req_obj;
    sw->c.retry_timeout_ms = (int)retry_ms;
    sw->cb.mode = CAH_CB_MODE_PULL;
    sw->cb.exit_flag = &sw->exit_flag;
    if (desc != NULL && desc->cap > 0u) {
      rc = cah_desc_to_cstr(desc, buf, &sw->last_id_str, out_err);
      if (rc != C_ABSTRACT_HTTP_SUCCESS) {
        return cah_keep_err(rc, cah_bridge_free(sw));
      }
      if (sw->last_id_str[0] != '\0') {
        sw->c.last_event_id = sw->last_id_str;
      }
    }
    rc = c_abstract_http_sse_init(&sw->req_wrap->req, &sw->c);
    rc = cah_keep_err(
        rc, cah_registry_register(CAH_KIND_SSE, sw, sse_hdl, out_err));
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      c_abstract_http_error_t frc =
          c_abstract_http_sse_free(&sw->req_wrap->req);
      frc = cah_keep_err(frc, cah_bridge_free(sw->last_id_str));
      frc = cah_keep_err(frc, cah_bridge_free(sw));
      return cah_keep_err(rc, frc);
    }
    return C_ABSTRACT_HTTP_SUCCESS;
  }

  if (op == 4) {
    return cah_cb_poll_next_event(out_ev, desc, buf, out_err);
  }

  if (op == 5) {
    rc = cah_registry_unregister(sse_hdl, CAH_KIND_SSE, &obj, out_err);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return rc;
    }
    sw = (cah_sse_wrap_t *)obj;
    rc = c_abstract_http_sse_free(&sw->req_wrap->req);
    rc = cah_keep_err(rc, cah_bridge_free(sw->last_id_str));
    rc = cah_keep_err(rc, cah_bridge_free(sw));
    return cah_wire_from_c_err(out_err, rc, "cah_ffi_sse_op");
  }

  rc = cah_registry_resolve(sse_hdl, CAH_KIND_SSE, &obj, out_err);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return rc;
  }
  sw = (cah_sse_wrap_t *)obj;

  if (op == 2 || op == 3) {
    void *cli_obj = NULL;
    struct HttpClient *cli;
    rc = cah_registry_resolve(cli_hdl, CAH_KIND_CLIENT, &cli_obj, out_err);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return rc;
    }
    cli = &((cah_client_wrap_t *)cli_obj)->client;
    sw->exit_flag = 0;
    sw->cb.seen_events = 0;
    sw->cb.auto_exit_count = (retry_ms > 0) ? retry_ms : 0;
    if (op == 2) {
      rc = c_abstract_http_sse_sync_read_loop(
          cli, &sw->req_wrap->req, cah_tramp_sse_on_event,
          cah_tramp_sse_on_error, cah_tramp_sse_on_close, &sw->cb,
          &sw->exit_flag);
    } else {
      rc = c_abstract_http_sse_async_register(
          cli, &sw->req_wrap->req, cah_tramp_sse_on_event,
          cah_tramp_sse_on_error, cah_tramp_sse_on_close, &sw->cb);
    }
    return cah_wire_from_c_err(out_err, rc, "cah_ffi_sse_op");
  }

  wrc =
      cah_wire_set_error(out_err, -1, 0, 0, "cah_ffi_sse_op", "Invalid SSE op");
  return cah_keep_err(C_ABSTRACT_HTTP_ERR_INVAL, wrc);
}

/**
 * @brief Executes Group 1 (`ModalityEventLoop`) operations.
 * @param[in] op Loop operation (`1..13`).
 * @param[in,out] hdl_a `CAH-LOOP-HDL`.
 * @param[in,out] io_i64 Timeout or timestamp parameter.
 * @param[in,out] io_i32 Backend, FD, events, or timer ID parameter.
 * @param[out] out_err COBOL error wire record.
 * @return C_ABSTRACT_HTTP_SUCCESS or error code.
 */
static NO_DISCARD c_abstract_http_error_t
cah_mod_loop_op(int32_t op, cah_handle_wire_t *hdl_a, int64_t *io_i64,
                int32_t *io_i32, cah_error_wire_t *out_err) {
  void *obj = NULL;
  cah_loop_wrap_t *lw;
  c_abstract_http_error_t rc;
  c_abstract_http_error_t wrc;

  if (op == 12) {
    abstract_http_int64_t now_ms = 0;
    if (io_i64 == NULL) {
      wrc = cah_wire_set_error(out_err, -1, 0, 0, "cah_mod_loop_op",
                               "NULL timestamp output");
      return cah_keep_err(C_ABSTRACT_HTTP_ERR_INVAL, wrc);
    }
    rc = c_abstract_http_get_time_ms(&now_ms);
    *io_i64 = (int64_t)now_ms;
    return cah_wire_from_c_err(out_err, rc, "cah_mod_loop_op");
  }
  if (op == 1 || op == 2) {
    void *mem = NULL;
    rc = cah_bridge_alloc(sizeof(cah_loop_wrap_t), &mem);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return cah_wire_from_c_err(out_err, rc, "cah_mod_loop_op");
    }
    lw = (cah_loop_wrap_t *)mem;
    if (op == 1) {
      rc = http_loop_init(&lw->loop);
    } else {
      enum HttpLoopBackend be = (io_i32 != NULL)
                                    ? (enum HttpLoopBackend)(*io_i32)
                                    : HTTP_LOOP_BACKEND_AUTO;
      rc = http_loop_init_with_backend(&lw->loop, be);
    }
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      wrc = cah_wire_from_c_err(out_err, rc, "cah_mod_loop_op");
      return cah_keep_err(wrc, cah_bridge_free(lw));
    }
    rc = cah_registry_register(CAH_KIND_LOOP, lw, hdl_a, out_err);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      c_abstract_http_error_t frc = http_loop_free(lw->loop);
      frc = cah_keep_err(frc, cah_bridge_free(lw));
      return cah_keep_err(rc, frc);
    }
    return C_ABSTRACT_HTTP_SUCCESS;
  }
  if (op == 13) {
    rc = cah_registry_unregister(hdl_a, CAH_KIND_LOOP, &obj, out_err);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return rc;
    }
    lw = (cah_loop_wrap_t *)obj;
    rc = http_loop_free(lw->loop);
    rc = cah_keep_err(rc, cah_bridge_free(lw));
    return cah_wire_from_c_err(out_err, rc, "cah_mod_loop_op");
  }

  rc = cah_registry_resolve(hdl_a, CAH_KIND_LOOP, &obj, out_err);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return rc;
  }
  lw = (cah_loop_wrap_t *)obj;

  switch (op) {
  case 3: {
    enum HttpLoopBackend be = HTTP_LOOP_BACKEND_AUTO;
    if (io_i32 == NULL) {
      wrc = cah_wire_set_error(out_err, -1, 0, 0, "cah_mod_loop_op", "NULL be");
      return cah_keep_err(C_ABSTRACT_HTTP_ERR_INVAL, wrc);
    }
    rc = http_loop_get_backend(lw->loop, &be);
    *io_i32 = (int32_t)be;
    break;
  }
  case 4:
    rc = http_loop_run(lw->loop);
    break;
  case 5:
    rc = http_loop_tick(lw->loop);
    break;
  case 6:
    rc = http_loop_stop(lw->loop);
    break;
  case 7:
    if (io_i32 == NULL || io_i64 == NULL) {
      return cah_wire_from_c_err(out_err, C_ABSTRACT_HTTP_ERR_INVAL,
                                 "cah_mod_loop_op");
    }
    rc = http_loop_add_fd(lw->loop, (int)(*io_i32), (int)(*io_i64),
                          cah_tramp_loop_fd, &lw->fd_cb);
    break;
  case 8:
    if (io_i32 == NULL || io_i64 == NULL) {
      return cah_wire_from_c_err(out_err, C_ABSTRACT_HTTP_ERR_INVAL,
                                 "cah_mod_loop_op");
    }
    rc = http_loop_mod_fd(lw->loop, (int)(*io_i32), (int)(*io_i64));
    break;
  case 9:
    if (io_i32 == NULL) {
      return cah_wire_from_c_err(out_err, C_ABSTRACT_HTTP_ERR_INVAL,
                                 "cah_mod_loop_op");
    }
    rc = http_loop_remove_fd(lw->loop, (int)(*io_i32));
    break;
  case 10: {
    int tid = 0;
    if (io_i64 == NULL || io_i32 == NULL) {
      return cah_wire_from_c_err(out_err, C_ABSTRACT_HTTP_ERR_INVAL,
                                 "cah_mod_loop_op");
    }
    rc = http_loop_add_timer(lw->loop, (long)(*io_i64), cah_tramp_loop_timer,
                             &lw->timer_cb, &tid);
    *io_i32 = (int32_t)tid;
    break;
  }
  case 11:
    if (io_i32 == NULL) {
      return cah_wire_from_c_err(out_err, C_ABSTRACT_HTTP_ERR_INVAL,
                                 "cah_mod_loop_op");
    }
    rc = http_loop_cancel_timer(lw->loop, (int)(*io_i32));
    break;
  case 14:
    rc = http_loop_wakeup(lw->loop);
    break;
  default:
    rc = C_ABSTRACT_HTTP_ERR_INVAL;
    break;
  }
  return cah_wire_from_c_err(out_err, rc, "cah_mod_loop_op");
}

/**
 * @brief Executes Group 2 (`Mutex`, `Cond`, `ThreadPool`, `TLS`) operations.
 * @param[in] op Thread/sync operation (`1..17`).
 * @param[in,out] hdl_a Primary handle.
 * @param[in] hdl_b Secondary mutex handle (`cond_wait`).
 * @param[in,out] io_i64 64-bit TLS value or thread count.
 * @param[in,out] io_i32 32-bit active/submitted count.
 * @param[out] out_err COBOL error wire record.
 * @return C_ABSTRACT_HTTP_SUCCESS or error code.
 */
static NO_DISCARD c_abstract_http_error_t cah_mod_thrd_op(
    int32_t op, cah_handle_wire_t *hdl_a, const cah_handle_wire_t *hdl_b,
    int64_t *io_i64, int32_t *io_i32, cah_error_wire_t *out_err) {
  void *obj = NULL;
  c_abstract_http_error_t rc = C_ABSTRACT_HTTP_ERR_INVAL;

  switch (op) {
  case 1: { /* mutex_init */
    struct AbstractHttpMutex *mtx = NULL;
    rc = abstract_http_mutex_init(&mtx);
    rc = cah_keep_err(rc,
                      cah_registry_register(CAH_KIND_MTX, mtx, hdl_a, out_err));
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return cah_keep_err(rc, abstract_http_mutex_free(mtx));
    }
    return C_ABSTRACT_HTTP_SUCCESS;
  }
  case 2: /* mutex_lock */
    rc = cah_registry_resolve(hdl_a, CAH_KIND_MTX, &obj, out_err);
    if (rc == C_ABSTRACT_HTTP_SUCCESS)
      rc = abstract_http_mutex_lock((struct AbstractHttpMutex *)obj);
    break;
  case 3: /* mutex_unlock */
    rc = cah_registry_resolve(hdl_a, CAH_KIND_MTX, &obj, out_err);
    if (rc == C_ABSTRACT_HTTP_SUCCESS)
      rc = abstract_http_mutex_unlock((struct AbstractHttpMutex *)obj);
    break;
  case 4: /* mutex_free */
    rc = cah_registry_unregister(hdl_a, CAH_KIND_MTX, &obj, out_err);
    if (rc == C_ABSTRACT_HTTP_SUCCESS)
      rc = abstract_http_mutex_free((struct AbstractHttpMutex *)obj);
    else
      return rc;
    break;
  case 5: { /* cond_init */
    struct AbstractHttpCond *cnd = NULL;
    rc = abstract_http_cond_init(&cnd);
    rc = cah_keep_err(
        rc, cah_registry_register(CAH_KIND_COND, cnd, hdl_a, out_err));
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return cah_keep_err(rc, abstract_http_cond_free(cnd));
    }
    return C_ABSTRACT_HTTP_SUCCESS;
  }
  case 6: { /* cond_wait */
    void *mobj = NULL;
    rc = cah_registry_resolve(hdl_a, CAH_KIND_COND, &obj, out_err);
    if (rc == C_ABSTRACT_HTTP_SUCCESS)
      rc = cah_registry_resolve(hdl_b, CAH_KIND_MTX, &mobj, out_err);
    if (rc != C_ABSTRACT_HTTP_SUCCESS)
      return rc;
    rc = abstract_http_cond_wait((struct AbstractHttpCond *)obj,
                                 (struct AbstractHttpMutex *)mobj);
    break;
  }
  case 7: /* cond_signal */
    rc = cah_registry_resolve(hdl_a, CAH_KIND_COND, &obj, out_err);
    if (rc == C_ABSTRACT_HTTP_SUCCESS)
      rc = abstract_http_cond_signal((struct AbstractHttpCond *)obj);
    break;
  case 8: /* cond_broadcast */
    rc = cah_registry_resolve(hdl_a, CAH_KIND_COND, &obj, out_err);
    if (rc == C_ABSTRACT_HTTP_SUCCESS)
      rc = abstract_http_cond_broadcast((struct AbstractHttpCond *)obj);
    break;
  case 9: /* cond_free */
    rc = cah_registry_unregister(hdl_a, CAH_KIND_COND, &obj, out_err);
    if (rc == C_ABSTRACT_HTTP_SUCCESS)
      rc = abstract_http_cond_free((struct AbstractHttpCond *)obj);
    else
      return rc;
    break;
  case 10: { /* pool_init */
    void *mem = NULL;
    cah_pool_wrap_t *pw;
    size_t nth = (io_i32 != NULL && *io_i32 > 0) ? (size_t)(*io_i32) : 2u;
    rc = cah_bridge_alloc(sizeof(cah_pool_wrap_t), &mem);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return cah_wire_from_c_err(out_err, rc, "cah_mod_thrd_op");
    }
    pw = (cah_pool_wrap_t *)mem;
    rc = abstract_http_thread_pool_init(&pw->pool, nth);
    rc = cah_keep_err(rc,
                      cah_registry_register(CAH_KIND_POOL, pw, hdl_a, out_err));
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      c_abstract_http_error_t frc = abstract_http_thread_pool_free(pw->pool);
      frc = cah_keep_err(frc, cah_bridge_free(pw));
      return cah_keep_err(rc, frc);
    }
    return C_ABSTRACT_HTTP_SUCCESS;
  }
  case 11: { /* pool_submit */
    cah_pool_wrap_t *pw;
    rc = cah_registry_resolve(hdl_a, CAH_KIND_POOL, &obj, out_err);
    if (rc != C_ABSTRACT_HTTP_SUCCESS)
      return rc;
    pw = (cah_pool_wrap_t *)obj;
    pw->submitted_count++;
    rc = abstract_http_thread_pool_push(pw->pool, cah_tramp_thread_task,
                                        &pw->task_cb);
    break;
  }
  case 12: { /* pool_get_count */
    cah_pool_wrap_t *pw;
    rc = cah_registry_resolve(hdl_a, CAH_KIND_POOL, &obj, out_err);
    if (rc != C_ABSTRACT_HTTP_SUCCESS)
      return rc;
    if (io_i32 == NULL) {
      return cah_wire_from_c_err(out_err, C_ABSTRACT_HTTP_ERR_INVAL,
                                 "cah_mod_thrd_op");
    }
    pw = (cah_pool_wrap_t *)obj;
    *io_i32 = pw->submitted_count;
    rc = C_ABSTRACT_HTTP_SUCCESS;
    break;
  }
  case 13: { /* pool_free */
    cah_pool_wrap_t *pw;
    rc = cah_registry_unregister(hdl_a, CAH_KIND_POOL, &obj, out_err);
    if (rc != C_ABSTRACT_HTTP_SUCCESS)
      return rc;
    pw = (cah_pool_wrap_t *)obj;
    rc = abstract_http_thread_pool_free(pw->pool);
    rc = cah_keep_err(rc, cah_bridge_free(pw));
    break;
  }
  case 14: { /* tls_key_create */
    void *mem = NULL;
    cah_tls_wrap_t *tw;
    rc = cah_bridge_alloc(sizeof(cah_tls_wrap_t), &mem);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return cah_wire_from_c_err(out_err, rc, "cah_mod_thrd_op");
    }
    tw = (cah_tls_wrap_t *)mem;
    rc = abstract_http_tls_key_create(&tw->key, NULL);
    rc = cah_keep_err(rc,
                      cah_registry_register(CAH_KIND_TLS, tw, hdl_a, out_err));
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      c_abstract_http_error_t frc = abstract_http_tls_key_delete(tw->key);
      frc = cah_keep_err(frc, cah_bridge_free(tw));
      return cah_keep_err(rc, frc);
    }
    return C_ABSTRACT_HTTP_SUCCESS;
  }
  case 15: { /* tls_set */
    cah_tls_wrap_t *tw;
    if (io_i64 == NULL) {
      return cah_wire_from_c_err(out_err, C_ABSTRACT_HTTP_ERR_INVAL,
                                 "cah_mod_thrd_op");
    }
    rc = cah_registry_resolve(hdl_a, CAH_KIND_TLS, &obj, out_err);
    if (rc != C_ABSTRACT_HTTP_SUCCESS)
      return rc;
    tw = (cah_tls_wrap_t *)obj;
    tw->stored_val = *io_i64;
    rc = abstract_http_tls_set(tw->key, &tw->stored_val);
    break;
  }
  case 16: { /* tls_get */
    cah_tls_wrap_t *tw;
    void *got = NULL;
    if (io_i64 == NULL) {
      return cah_wire_from_c_err(out_err, C_ABSTRACT_HTTP_ERR_INVAL,
                                 "cah_mod_thrd_op");
    }
    rc = cah_registry_resolve(hdl_a, CAH_KIND_TLS, &obj, out_err);
    if (rc != C_ABSTRACT_HTTP_SUCCESS)
      return rc;
    tw = (cah_tls_wrap_t *)obj;
    rc = abstract_http_tls_get(tw->key, &got);
    *io_i64 = (got != NULL) ? *((const int64_t *)got) : 0;
    break;
  }
  case 17: { /* tls_delete */
    cah_tls_wrap_t *tw;
    rc = cah_registry_unregister(hdl_a, CAH_KIND_TLS, &obj, out_err);
    if (rc != C_ABSTRACT_HTTP_SUCCESS)
      return rc;
    tw = (cah_tls_wrap_t *)obj;
    rc = abstract_http_tls_key_delete(tw->key);
    rc = cah_keep_err(rc, cah_bridge_free(tw));
    break;
  }
  default:
    rc = C_ABSTRACT_HTTP_ERR_INVAL;
    break;
  }
  return cah_wire_from_c_err(out_err, rc, "cah_mod_thrd_op");
}

NO_DISCARD c_abstract_http_error_t
cah_ffi_modality_op(int32_t group, int32_t op, cah_handle_wire_t *hdl_a,
                    cah_handle_wire_t *hdl_b, cah_handle_wire_t *hdl_c,
                    int64_t *io_i64, int32_t *io_i32, cah_buf_desc_wire_t *desc,
                    char *buf, cah_error_wire_t *out_err) {
  void *obj = NULL;
  c_abstract_http_error_t rc = C_ABSTRACT_HTTP_ERR_INVAL;

  if (group == 1) {
    return cah_mod_loop_op(op, hdl_a, io_i64, io_i32, out_err);
  }
  if (group == 2) {
    return cah_mod_thrd_op(op, hdl_a, hdl_b, io_i64, io_i32, out_err);
  }
  if (group == 3) { /* Coroutine */
    if (op == 1) {
      void *mem = NULL;
      cah_coro_wrap_t *cw;
      size_t st_sz =
          (io_i64 != NULL && *io_i64 > 0) ? (size_t)(*io_i64) : 65536u;
      rc = cah_bridge_alloc(sizeof(cah_coro_wrap_t), &mem);
      if (rc != C_ABSTRACT_HTTP_SUCCESS) {
        return cah_wire_from_c_err(out_err, rc, "cah_ffi_modality_op");
      }
      cw = (cah_coro_wrap_t *)mem;
      rc = abstract_http_coroutine_init(&cw->coro, st_sz, cah_tramp_coroutine,
                                        &cw->cb);
      rc = cah_keep_err(
          rc, cah_registry_register(CAH_KIND_CORO, cw, hdl_a, out_err));
      if (rc != C_ABSTRACT_HTTP_SUCCESS) {
        c_abstract_http_error_t frc = abstract_http_coroutine_free(cw->coro);
        frc = cah_keep_err(frc, cah_bridge_free(cw));
        return cah_keep_err(rc, frc);
      }
      return C_ABSTRACT_HTTP_SUCCESS;
    }
    if (op == 3) {
      rc = abstract_http_coroutine_yield();
      return cah_wire_from_c_err(out_err, rc, "cah_ffi_modality_op");
    }
    if (op == 5) {
      cah_coro_wrap_t *cw;
      rc = cah_registry_unregister(hdl_a, CAH_KIND_CORO, &obj, out_err);
      if (rc != C_ABSTRACT_HTTP_SUCCESS)
        return rc;
      cw = (cah_coro_wrap_t *)obj;
      rc = abstract_http_coroutine_free(cw->coro);
      rc = cah_keep_err(rc, cah_bridge_free(cw));
      return cah_wire_from_c_err(out_err, rc, "cah_ffi_modality_op");
    }
    rc = cah_registry_resolve(hdl_a, CAH_KIND_CORO, &obj, out_err);
    if (rc != C_ABSTRACT_HTTP_SUCCESS)
      return rc;
    if (op == 2) {
      rc = abstract_http_coroutine_resume(((cah_coro_wrap_t *)obj)->coro);
    } else if (op == 4) {
      int done = 0;
      if (io_i32 == NULL)
        return cah_wire_from_c_err(out_err, C_ABSTRACT_HTTP_ERR_INVAL,
                                   "cah_ffi_modality_op");
      rc = abstract_http_coroutine_is_done(((cah_coro_wrap_t *)obj)->coro,
                                           &done);
      *io_i32 = (int32_t)done;
    } else {
      rc = C_ABSTRACT_HTTP_ERR_INVAL;
    }
    return cah_wire_from_c_err(out_err, rc, "cah_ffi_modality_op");
  }

  if (group == 4) { /* MessageBus & Actor */
    if (op == 1) {
      struct AbstractHttpMessageBus *bus = NULL;
      rc = abstract_http_message_bus_init(&bus);
      rc = cah_keep_err(
          rc, cah_registry_register(CAH_KIND_BUS, bus, hdl_a, out_err));
      if (rc != C_ABSTRACT_HTTP_SUCCESS)
        return cah_keep_err(rc, abstract_http_message_bus_free(bus));
      return C_ABSTRACT_HTTP_SUCCESS;
    }
    if (op == 2) {
      int proc = 0;
      rc = cah_registry_resolve(hdl_a, CAH_KIND_BUS, &obj, out_err);
      if (rc != C_ABSTRACT_HTTP_SUCCESS)
        return rc;
      rc = abstract_http_message_bus_process(
          (struct AbstractHttpMessageBus *)obj, &proc);
      if (io_i32 != NULL)
        *io_i32 = (int32_t)proc;
      return cah_wire_from_c_err(out_err, rc, "cah_ffi_modality_op");
    }
    if (op == 3) { /* actor_spawn */
      void *mem = NULL;
      char *nm = NULL;
      cah_actor_wrap_t *aw;
      rc = cah_registry_resolve(hdl_a, CAH_KIND_BUS, &obj, out_err);
      if (rc != C_ABSTRACT_HTTP_SUCCESS)
        return rc;
      rc = cah_desc_to_cstr(desc, buf, &nm, out_err);
      if (rc != C_ABSTRACT_HTTP_SUCCESS)
        return rc;
      rc = cah_bridge_alloc(sizeof(cah_actor_wrap_t), &mem);
      if (rc != C_ABSTRACT_HTTP_SUCCESS) {
        c_abstract_http_error_t wrc =
            cah_wire_from_c_err(out_err, rc, "cah_ffi_modality_op");
        return cah_keep_err(wrc, cah_bridge_free(nm));
      }
      aw = (cah_actor_wrap_t *)mem;
      rc = abstract_http_actor_spawn((struct AbstractHttpMessageBus *)obj, nm,
                                     cah_tramp_actor_handler, &aw->cb,
                                     &aw->actor);
      rc = cah_keep_err(rc, cah_bridge_free(nm));
      rc = cah_keep_err(
          rc, cah_registry_register(CAH_KIND_ACT, aw, hdl_b, out_err));
      if (rc != C_ABSTRACT_HTTP_SUCCESS)
        return cah_keep_err(rc, cah_bridge_free(aw));
      return C_ABSTRACT_HTTP_SUCCESS;
    }
    if (op == 4) { /* actor_send */
      void *aobj = NULL;
      cah_actor_wrap_t *aw;
      struct AbstractHttpMessage msg;
      char *pl = NULL;
      rc = cah_registry_resolve(hdl_a, CAH_KIND_BUS, &obj, out_err);
      if (rc != C_ABSTRACT_HTTP_SUCCESS)
        return rc;
      rc = cah_registry_resolve(hdl_b, CAH_KIND_ACT, &aobj, out_err);
      if (rc != C_ABSTRACT_HTTP_SUCCESS)
        return rc;
      aw = (cah_actor_wrap_t *)aobj;
      if (desc != NULL && desc->cap > 0u) {
        rc = cah_desc_to_cstr(desc, buf, &pl, out_err);
        if (rc != C_ABSTRACT_HTTP_SUCCESS)
          return rc;
      }
      if (pl != NULL) {
        if (aw->payload_cnt == aw->payload_cap) {
          size_t ncap = (aw->payload_cap == 0u) ? 8u : (aw->payload_cap * 2u);
          void *narr = NULL;
          rc = cah_bridge_realloc(aw->payloads, ncap * sizeof(char *), &narr);
          if (rc != C_ABSTRACT_HTTP_SUCCESS) {
            c_abstract_http_error_t wrc =
                cah_wire_from_c_err(out_err, rc, "cah_ffi_modality_op");
            return cah_keep_err(wrc, cah_bridge_free(pl));
          }
          aw->payloads = (char **)narr;
          aw->payload_cap = ncap;
        }
        aw->payloads[aw->payload_cnt++] = pl;
      }
      memset(&msg, 0, sizeof(msg));
      msg.type = (io_i32 != NULL) ? (int)(*io_i32) : 1000;
      msg.payload = pl;
      msg.receiver = aw->actor;
      rc = abstract_http_actor_send((struct AbstractHttpMessageBus *)obj, &msg);
      return cah_wire_from_c_err(out_err, rc, "cah_ffi_modality_op");
    }
    if (op == 5) { /* actor_get_name */
      const char *aname = NULL;
      rc = cah_registry_resolve(hdl_a, CAH_KIND_ACT, &obj, out_err);
      if (rc != C_ABSTRACT_HTTP_SUCCESS)
        return rc;
      rc = abstract_http_actor_get_name(((cah_actor_wrap_t *)obj)->actor,
                                        &aname);
      return cah_keep_err(
          rc, cah_bytes_to_desc(aname, strlen(aname), desc, buf, out_err));
    }
    if (op == 6) { /* actor_detach_wrap */
      cah_actor_wrap_t *aw;
      size_t pi;
      rc = cah_registry_unregister(hdl_a, CAH_KIND_ACT, &obj, out_err);
      if (rc != C_ABSTRACT_HTTP_SUCCESS)
        return rc;
      aw = (cah_actor_wrap_t *)obj;
      for (pi = 0; pi < aw->payload_cnt; ++pi) {
        rc = cah_keep_err(rc, cah_bridge_free(aw->payloads[pi]));
      }
      rc = cah_keep_err(rc, cah_bridge_free(aw->payloads));
      rc = cah_keep_err(rc, cah_bridge_free(aw));
      return cah_wire_from_c_err(out_err, rc, "cah_ffi_modality_op");
    }
    if (op == 7) { /* bus_free */
      rc = cah_registry_unregister(hdl_a, CAH_KIND_BUS, &obj, out_err);
      if (rc != C_ABSTRACT_HTTP_SUCCESS)
        return rc;
      rc = abstract_http_message_bus_free((struct AbstractHttpMessageBus *)obj);
      return cah_wire_from_c_err(out_err, rc, "cah_ffi_modality_op");
    }
  }

  if (group == 5) { /* Process & IPC */
    if (op == 1) {  /* pipe_init */
      void *mem = NULL;
      struct AbstractHttpIpcPipe *pp;
      rc = cah_bridge_alloc(sizeof(struct AbstractHttpIpcPipe), &mem);
      if (rc != C_ABSTRACT_HTTP_SUCCESS)
        return cah_wire_from_c_err(out_err, rc, "cah_ffi_modality_op");
      pp = (struct AbstractHttpIpcPipe *)mem;
      rc = abstract_http_ipc_pipe_init(pp);
      rc = cah_keep_err(
          rc, cah_registry_register(CAH_KIND_PIPE, pp, hdl_a, out_err));
      if (rc != C_ABSTRACT_HTTP_SUCCESS) {
        c_abstract_http_error_t frc = abstract_http_ipc_pipe_free(pp);
        frc = cah_keep_err(frc, cah_bridge_free(pp));
        return cah_keep_err(rc, frc);
      }
      return C_ABSTRACT_HTTP_SUCCESS;
    }
    if (op == 2) { /* pipe_free */
      rc = cah_registry_unregister(hdl_a, CAH_KIND_PIPE, &obj, out_err);
      if (rc != C_ABSTRACT_HTTP_SUCCESS)
        return rc;
      rc = abstract_http_ipc_pipe_free((struct AbstractHttpIpcPipe *)obj);
      rc = cah_keep_err(rc, cah_bridge_free(obj));
      return cah_wire_from_c_err(out_err, rc, "cah_ffi_modality_op");
    }
    if (op == 3) { /* ipc_write */
      struct AbstractHttpIpcPipe *pp;
      void *wdata = NULL;
      void *frame = NULL;
      size_t wlen = 0;
      uint32_t ulen;
      rc = cah_registry_resolve(hdl_a, CAH_KIND_PIPE, &obj, out_err);
      if (rc != C_ABSTRACT_HTTP_SUCCESS)
        return rc;
      if (desc == NULL || memcmp(desc->tag, "CAHBUF01", 8) != 0)
        return cah_wire_from_c_err(out_err, C_ABSTRACT_HTTP_ERR_INVAL,
                                   "cah_ffi_modality_op");
      pp = (struct AbstractHttpIpcPipe *)obj;
      rc = cah_cob_to_bytes(buf, desc->len, desc->cap, &wdata, &wlen, out_err);
      if (rc != C_ABSTRACT_HTTP_SUCCESS)
        return rc;
      rc = cah_bridge_alloc(sizeof(ulen) + wlen, &frame);
      if (rc != C_ABSTRACT_HTTP_SUCCESS) {
        c_abstract_http_error_t wrc =
            cah_wire_from_c_err(out_err, rc, "cah_ffi_modality_op");
        return cah_keep_err(wrc, cah_bridge_free(wdata));
      }
      ulen = (uint32_t)wlen;
      memcpy(frame, &ulen, sizeof(ulen));
      if (wlen > 0u) {
        memcpy((char *)frame + sizeof(ulen), wdata, wlen);
      }
      rc =
          abstract_http_ipc_write(pp->write_handle, frame, sizeof(ulen) + wlen);
      rc = cah_keep_err(rc, cah_bridge_free(frame));
      rc = cah_keep_err(rc, cah_bridge_free(wdata));
      return cah_wire_from_c_err(out_err, rc, "cah_ffi_modality_op");
    }
    if (op == 4) { /* ipc_read */
      struct AbstractHttpIpcPipe *pp;
      uint32_t ulen = 0;
      void *rdata = NULL;
      rc = cah_registry_resolve(hdl_a, CAH_KIND_PIPE, &obj, out_err);
      if (rc != C_ABSTRACT_HTTP_SUCCESS)
        return rc;
      pp = (struct AbstractHttpIpcPipe *)obj;
      rc = abstract_http_ipc_read(pp->read_handle, &ulen, sizeof(ulen));
      if (rc != C_ABSTRACT_HTTP_SUCCESS)
        return cah_wire_from_c_err(out_err, rc, "cah_ffi_modality_op");
      if (ulen > 0u) {
        rc = cah_bridge_alloc((size_t)ulen, &rdata);
        if (rc != C_ABSTRACT_HTTP_SUCCESS)
          return cah_wire_from_c_err(out_err, rc, "cah_ffi_modality_op");
        rc = abstract_http_ipc_read(pp->read_handle, rdata, (size_t)ulen);
        if (rc != C_ABSTRACT_HTTP_SUCCESS) {
          c_abstract_http_error_t wrc =
              cah_wire_from_c_err(out_err, rc, "cah_ffi_modality_op");
          return cah_keep_err(wrc, cah_bridge_free(rdata));
        }
      }
      rc = cah_bytes_to_desc(rdata, (size_t)ulen, desc, buf, out_err);
      rc = cah_keep_err(rc, cah_bridge_free(rdata));
      return rc;
    }
    if (op == 5) { /* serialize_request */
      char *sbuf = NULL;
      size_t slen = 0;
      rc = cah_registry_resolve(hdl_a, CAH_KIND_REQ, &obj, out_err);
      if (rc != C_ABSTRACT_HTTP_SUCCESS)
        return rc;
      rc = abstract_http_ipc_serialize_request(&((cah_req_wrap_t *)obj)->req,
                                               &sbuf, &slen);
      rc = cah_keep_err(rc, cah_bytes_to_desc(sbuf, slen, desc, buf, out_err));
      free(sbuf);
      return rc;
    }
    if (op == 6) { /* deserialize_request */
      void *rb = NULL;
      size_t rlen = 0;
      rc = cah_registry_resolve(hdl_a, CAH_KIND_REQ, &obj, out_err);
      if (rc != C_ABSTRACT_HTTP_SUCCESS)
        return rc;
      if (desc == NULL || memcmp(desc->tag, "CAHBUF01", 8) != 0)
        return cah_wire_from_c_err(out_err, C_ABSTRACT_HTTP_ERR_INVAL,
                                   "cah_ffi_modality_op");
      rc = cah_cob_to_bytes(buf, desc->len, desc->cap, &rb, &rlen, out_err);
      if (rc != C_ABSTRACT_HTTP_SUCCESS)
        return rc;
      rc = cah_keep_err(
          rc, cah_free_owned_part_data(&((cah_req_wrap_t *)obj)->req.parts));
      rc = cah_keep_err(rc, http_request_free(&((cah_req_wrap_t *)obj)->req));
      rc = cah_keep_err(
          rc, abstract_http_ipc_deserialize_request(
                  (const char *)rb, rlen, &((cah_req_wrap_t *)obj)->req));
      rc = cah_keep_err(rc, cah_bridge_free(rb));
      return cah_wire_from_c_err(out_err, rc, "cah_ffi_modality_op");
    }
    if (op == 7) { /* serialize_response */
      char *sbuf = NULL;
      size_t slen = 0;
      rc = cah_registry_resolve(hdl_a, CAH_KIND_RES, &obj, out_err);
      if (rc != C_ABSTRACT_HTTP_SUCCESS)
        return rc;
      rc = abstract_http_ipc_serialize_response(
          (const struct HttpResponse *)obj, &sbuf, &slen);
      rc = cah_keep_err(rc, cah_bytes_to_desc(sbuf, slen, desc, buf, out_err));
      free(sbuf);
      return rc;
    }
    if (op == 8) { /* deserialize_response -> creates CAH_KIND_RES in hdl_a */
      void *rb = NULL;
      void *rmem = NULL;
      size_t rlen = 0;
      struct HttpResponse *res;
      if (desc == NULL || memcmp(desc->tag, "CAHBUF01", 8) != 0)
        return cah_wire_from_c_err(out_err, C_ABSTRACT_HTTP_ERR_INVAL,
                                   "cah_ffi_modality_op");
      rc = cah_cob_to_bytes(buf, desc->len, desc->cap, &rb, &rlen, out_err);
      if (rc != C_ABSTRACT_HTTP_SUCCESS)
        return rc;
      rc = cah_bridge_alloc(sizeof(struct HttpResponse), &rmem);
      if (rc != C_ABSTRACT_HTTP_SUCCESS) {
        c_abstract_http_error_t wrc =
            cah_wire_from_c_err(out_err, rc, "cah_ffi_modality_op");
        return cah_keep_err(wrc, cah_bridge_free(rb));
      }
      res = (struct HttpResponse *)rmem;
      rc = http_response_init(res);
      rc = cah_keep_err(rc, abstract_http_ipc_deserialize_response(
                                (const char *)rb, rlen, res));
      rc = cah_keep_err(rc, cah_bridge_free(rb));
      if (rc != C_ABSTRACT_HTTP_SUCCESS) {
        c_abstract_http_error_t frc = http_response_free(res);
        c_abstract_http_error_t wrc =
            cah_wire_from_c_err(out_err, rc, "cah_ffi_modality_op");
        free(res);
        return cah_keep_err(wrc, frc);
      }
      rc = cah_registry_register(CAH_KIND_RES, res, hdl_a, out_err);
      if (rc != C_ABSTRACT_HTTP_SUCCESS) {
        c_abstract_http_error_t frc = http_response_free(res);
        free(res);
        return cah_keep_err(rc, frc);
      }
      return C_ABSTRACT_HTTP_SUCCESS;
    }
    if (op == 9) { /* process_spawn */
      struct AbstractHttpProcess *proc = NULL;
      void *p2c_m = NULL;
      void *c2p_m = NULL;
      if (hdl_a == NULL || hdl_b == NULL || hdl_c == NULL) {
        return cah_wire_from_c_err(out_err, C_ABSTRACT_HTTP_ERR_INVAL,
                                   "cah_ffi_modality_op");
      }
      rc = cah_bridge_alloc(sizeof(struct AbstractHttpIpcPipe), &p2c_m);
      if (rc != C_ABSTRACT_HTTP_SUCCESS)
        return cah_wire_from_c_err(out_err, rc, "cah_ffi_modality_op");
      rc = cah_bridge_alloc(sizeof(struct AbstractHttpIpcPipe), &c2p_m);
      if (rc != C_ABSTRACT_HTTP_SUCCESS) {
        c_abstract_http_error_t wrc =
            cah_wire_from_c_err(out_err, rc, "cah_ffi_modality_op");
        return cah_keep_err(wrc, cah_bridge_free(p2c_m));
      }
      rc = abstract_http_ipc_pipe_init((struct AbstractHttpIpcPipe *)p2c_m);
      rc = cah_keep_err(
          rc, abstract_http_ipc_pipe_init((struct AbstractHttpIpcPipe *)c2p_m));
      rc = cah_keep_err(rc, abstract_http_process_spawn(
                                &proc, (struct AbstractHttpIpcPipe *)p2c_m,
                                (struct AbstractHttpIpcPipe *)c2p_m));
      rc = cah_keep_err(
          rc, cah_registry_register(CAH_KIND_PROC, proc, hdl_a, out_err));
      rc = cah_keep_err(
          rc, cah_registry_register(CAH_KIND_PIPE, p2c_m, hdl_b, out_err));
      rc = cah_keep_err(
          rc, cah_registry_register(CAH_KIND_PIPE, c2p_m, hdl_c, out_err));
      return rc;
    }
    if (op == 10) { /* process_wait_and_free */
      int ec = 0;
      rc = cah_registry_unregister(hdl_a, CAH_KIND_PROC, &obj, out_err);
      if (rc != C_ABSTRACT_HTTP_SUCCESS)
        return rc;
      rc = abstract_http_process_wait_and_free(
          (struct AbstractHttpProcess *)obj, &ec);
      if (io_i32 != NULL)
        *io_i32 = (int32_t)ec;
      return cah_wire_from_c_err(out_err, rc, "cah_ffi_modality_op");
    }
  }

  if (group == 6) { /* CMP integration */
    if (op == 1) {  /* cmp_http_modality_adapter */
      enum ExecutionModality em = MODALITY_SYNC;
      if (io_i32 == NULL || io_i64 == NULL)
        return cah_wire_from_c_err(out_err, C_ABSTRACT_HTTP_ERR_INVAL,
                                   "cah_ffi_modality_op");
      rc = cmp_http_modality_adapter((int)(*io_i32), &em);
      *io_i64 = (int64_t)em;
      return cah_wire_from_c_err(out_err, rc, "cah_ffi_modality_op");
    }
    if (op == 2) { /* cmp_http_inject_config */
      struct CmpAppConfig app_cfg;
      rc = cah_registry_resolve(hdl_a, CAH_KIND_CONFIG, &obj, out_err);
      if (rc != C_ABSTRACT_HTTP_SUCCESS)
        return rc;
      app_cfg.modality = (io_i32 != NULL) ? (int)(*io_i32) : 0;
      app_cfg.min_threads =
          (io_i64 != NULL && *io_i64 > 0) ? (size_t)(*io_i64 & 0xFFFF) : 2u;
      app_cfg.max_threads = (io_i64 != NULL && (*io_i64 >> 16) > 0)
                                ? (size_t)((*io_i64 >> 16) & 0xFFFF)
                                : 8u;
      rc = cmp_http_inject_config(&app_cfg, (struct HttpConfig *)obj);
      return cah_wire_from_c_err(out_err, rc, "cah_ffi_modality_op");
    }
    if (op == 3) { /* create CmpProgressBinding + bind_request */
      void *mem = NULL;
      void *robj = NULL;
      struct CmpProgressBinding *pb;
      rc = cah_registry_resolve(hdl_b, CAH_KIND_REQ, &robj, out_err);
      if (rc != C_ABSTRACT_HTTP_SUCCESS)
        return rc;
      rc = cah_bridge_alloc(sizeof(struct CmpProgressBinding), &mem);
      if (rc != C_ABSTRACT_HTTP_SUCCESS)
        return cah_wire_from_c_err(out_err, rc, "cah_ffi_modality_op");
      pb = (struct CmpProgressBinding *)mem;
      pb->cancel_requested = (io_i32 != NULL) ? (int)(*io_i32) : 0;
      rc = cmp_http_bind_request(&((cah_req_wrap_t *)robj)->req, pb);
      rc = cah_keep_err(
          rc, cah_registry_register(CAH_KIND_CMP, pb, hdl_a, out_err));
      if (rc != C_ABSTRACT_HTTP_SUCCESS)
        return cah_keep_err(rc, cah_bridge_free(pb));
      return C_ABSTRACT_HTTP_SUCCESS;
    }
    if (op == 4) { /* set cancel_requested / destroy CmpProgressBinding */
      rc = cah_registry_unregister(hdl_a, CAH_KIND_CMP, &obj, out_err);
      if (rc != C_ABSTRACT_HTTP_SUCCESS)
        return rc;
      if (hdl_b != NULL && hdl_b->slot != 0u) {
        void *robj = NULL;
        if (cah_registry_resolve(hdl_b, CAH_KIND_REQ, &robj, NULL) ==
            C_ABSTRACT_HTTP_SUCCESS) {
          rc = cmp_http_bind_request(&((cah_req_wrap_t *)robj)->req, NULL);
        }
      }
      rc = cah_keep_err(rc, cah_bridge_free(obj));
      return cah_wire_from_c_err(out_err, rc, "cah_ffi_modality_op");
    }
  }

  return cah_wire_from_c_err(out_err, rc, "cah_ffi_modality_op");
}
