/**
 * @file cah_cobol_callbacks.c
 * @brief Dual-mode COBOL callback trampolines (`PROGRAM-POINTER` +
 * `cob_resolve` named subprograms) and bounded pull-event ring queue across all
 * 14 c-abstract-http callback signatures.
 * @ingroup cah_cobol_bridge
 */

/* clang-format off */
#include "cah_cobol_bridge.h"
#if defined(__clang__) || defined(__GNUC__)
#pragma GCC diagnostic push
#pragma GCC diagnostic ignored "-Wlong-long"
#pragma GCC diagnostic ignored "-Wstrict-prototypes"
#endif
#include <libcob.h>
#if defined(__clang__) || defined(__GNUC__)
#pragma GCC diagnostic pop
#endif
#include <stdlib.h>
#include <string.h>
/* clang-format on */

/**
 * @brief Signature of a COBOL callback subprogram invoked `BY REFERENCE`:
 *        `CALL subprog USING EV-WIRE PAYLOAD-BUF CB-ERR`.
 */
typedef int (*cah_cob_subprog_fn)(cah_event_wire_t *ev, char *payload_buf,
                                  cah_error_wire_t *cb_err);

/**
 * @brief Signature of a COBOL streaming upload callback subprogram:
 *        `CALL subprog USING BUF-DESC UPLOAD-BUF CB-ERR`.
 */
typedef int (*cah_cob_upload_fn)(cah_buf_desc_wire_t *desc, char *buf,
                                 cah_error_wire_t *cb_err);

/**
 * @brief Internal entry in the bounded pull-event ring buffer.
 */
typedef struct cah_ring_entry {
  cah_event_wire_t ev; /**< Event metadata */
  char *payload;       /**< Heap copy of event payload (`NULL` if len == 0) */
  size_t payload_len;  /**< Exact payload byte length */
} cah_ring_entry_t;

/** @brief Ring buffer storage array. */
static cah_ring_entry_t *g_cah_ring = NULL;
/** @brief Ring buffer slot capacity. */
static size_t g_cah_ring_cap = 0;
/** @brief Read index into `g_cah_ring`. */
static size_t g_cah_ring_head = 0;
/** @brief Write index into `g_cah_ring`. */
static size_t g_cah_ring_tail = 0;
/** @brief Active queued event count. */
static size_t g_cah_ring_count = 0;

/**
 * @brief Copies a C string into a fixed space-padded COBOL `PIC X` field.
 * @param[out] dst Destination fixed character array.
 * @param[in] cap Capacity of `dst` in bytes.
 * @param[in] src Optional NUL-terminated source string.
 * @return C_ABSTRACT_HTTP_SUCCESS.
 */
static NO_DISCARD c_abstract_http_error_t cah_cb_pad_str(char *dst, size_t cap,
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
 * @brief Preserves primary error when combining cleanup return codes.
 * @param[in] primary Primary status code.
 * @param[in] secondary Cleanup status code.
 * @return `primary` if non-zero, else `secondary`.
 */
static NO_DISCARD c_abstract_http_error_t cah_cb_keep_err(
    c_abstract_http_error_t primary, c_abstract_http_error_t secondary) {
  return (primary != C_ABSTRACT_HTTP_SUCCESS) ? primary : secondary;
}

NO_DISCARD c_abstract_http_error_t cah_cb_queue_init(size_t capacity) {
  size_t eff_cap = (capacity == 0) ? 256u : capacity;
  void *mem = NULL;
  c_abstract_http_error_t rc;

  rc = cah_cb_queue_shutdown();
  rc = cah_cb_keep_err(
      rc, cah_bridge_alloc(eff_cap * sizeof(cah_ring_entry_t), &mem));
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return rc;
  }
  g_cah_ring = (cah_ring_entry_t *)mem;
  g_cah_ring_cap = eff_cap;
  g_cah_ring_head = 0;
  g_cah_ring_tail = 0;
  g_cah_ring_count = 0;
  return C_ABSTRACT_HTTP_SUCCESS;
}

NO_DISCARD c_abstract_http_error_t cah_cb_queue_shutdown(void) {
  size_t i;
  c_abstract_http_error_t rc = C_ABSTRACT_HTTP_SUCCESS;

  if (g_cah_ring != NULL) {
    for (i = 0; i < g_cah_ring_count; i++) {
      size_t idx = (g_cah_ring_head + i) % g_cah_ring_cap;
      if (g_cah_ring[idx].payload != NULL) {
        rc = cah_cb_keep_err(rc, cah_bridge_free(g_cah_ring[idx].payload));
        g_cah_ring[idx].payload = NULL;
      }
    }
    rc = cah_cb_keep_err(rc, cah_bridge_free(g_cah_ring));
    g_cah_ring = NULL;
  }
  g_cah_ring_cap = 0;
  g_cah_ring_head = 0;
  g_cah_ring_tail = 0;
  g_cah_ring_count = 0;
  return rc;
}

NO_DISCARD c_abstract_http_error_t cah_cb_queue_push(const cah_event_wire_t *ev,
                                                     const void *payload,
                                                     size_t payload_len) {
  void *copy_p = NULL;
  c_abstract_http_error_t rc;

  if (ev == NULL || (payload == NULL && payload_len > 0)) {
    return C_ABSTRACT_HTTP_ERR_INVAL;
  }
  if (g_cah_ring == NULL) {
    rc = cah_cb_queue_init(256u);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return rc;
    }
  }
  if (g_cah_ring_count >= g_cah_ring_cap) {
    return C_ABSTRACT_HTTP_ERR_NOMEM;
  }
  if (payload_len > 0) {
    rc = cah_bridge_alloc(payload_len, &copy_p);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return rc;
    }
    memcpy(copy_p, payload, payload_len);
  }
  g_cah_ring[g_cah_ring_tail].ev = *ev;
  g_cah_ring[g_cah_ring_tail].ev.payload_len = (uint32_t)payload_len;
  g_cah_ring[g_cah_ring_tail].payload = (char *)copy_p;
  g_cah_ring[g_cah_ring_tail].payload_len = payload_len;
  g_cah_ring_tail = (g_cah_ring_tail + 1u) % g_cah_ring_cap;
  g_cah_ring_count++;
  return C_ABSTRACT_HTTP_SUCCESS;
}

NO_DISCARD c_abstract_http_error_t cah_cb_poll_next_event(
    cah_event_wire_t *out_ev, cah_buf_desc_wire_t *payload_desc,
    char *payload_buf, cah_error_wire_t *out_err) {
  cah_ring_entry_t item;
  c_abstract_http_error_t rc = C_ABSTRACT_HTTP_SUCCESS;
  c_abstract_http_error_t wrc;

  if (out_ev == NULL) {
    wrc = cah_wire_set_error(out_err, -1, 0, 0, "cah_cb_poll_next_event",
                             "NULL event output record");
    return cah_cb_keep_err(C_ABSTRACT_HTTP_ERR_INVAL, wrc);
  }
  if (g_cah_ring == NULL || g_cah_ring_count == 0) {
    memset(out_ev, 0, sizeof(*out_ev));
    wrc = cah_wire_set_error(out_err, CAH_COB_ERR_QUEUE_EMPTY, 0, 0,
                             "cah_cb_poll_next_event", "Event queue empty");
    return cah_cb_keep_err(C_ABSTRACT_HTTP_ERR_IO, wrc);
  }

  item = g_cah_ring[g_cah_ring_head];
  g_cah_ring[g_cah_ring_head].payload = NULL;
  g_cah_ring[g_cah_ring_head].payload_len = 0;
  g_cah_ring_head = (g_cah_ring_head + 1u) % g_cah_ring_cap;
  g_cah_ring_count--;

  *out_ev = item.ev;
  if (payload_desc != NULL && payload_buf != NULL) {
    rc = cah_bytes_to_desc(item.payload, item.payload_len, payload_desc,
                           payload_buf, out_err);
  } else {
    wrc = cah_wire_set_error(out_err, 0, 0, 0, "cah_cb_poll_next_event", "OK");
    rc = cah_cb_keep_err(rc, wrc);
  }

  if (item.payload != NULL) {
    rc = cah_cb_keep_err(rc, cah_bridge_free(item.payload));
  }
  return rc;
}

/**
 * @brief Resolves the callable C/COBOL function pointer for `binding`.
 * @param[in] binding Active callback binding (`mode == 1` or `mode == 2`).
 * @param[out] out_fn Receives resolved raw function pointer.
 * @return C_ABSTRACT_HTTP_SUCCESS or C_ABSTRACT_HTTP_ERR_INVAL.
 */
static NO_DISCARD c_abstract_http_error_t
cah_cb_resolve_target(const cah_cb_binding_t *binding, void (**out_fn)(void)) {
  void *sym;
  *out_fn = NULL;
  if (binding->mode == CAH_CB_MODE_PROGPTR) {
    if (binding->prog_ptr == NULL) {
      return C_ABSTRACT_HTTP_ERR_INVAL;
    }
    *out_fn = binding->prog_ptr;
    return C_ABSTRACT_HTTP_SUCCESS;
  }
  if (binding->subprog_name[0] == '\0') {
    return C_ABSTRACT_HTTP_ERR_INVAL;
  }
  sym = cob_resolve(binding->subprog_name);
  if (sym == NULL) {
    return C_ABSTRACT_HTTP_ERR_INVAL;
  }
  memcpy(out_fn, &sym, sizeof(*out_fn));
  return C_ABSTRACT_HTTP_SUCCESS;
}

NO_DISCARD c_abstract_http_error_t cah_cb_dispatch(cah_cb_binding_t *binding,
                                                   const cah_event_wire_t *ev,
                                                   const void *payload,
                                                   size_t payload_len) {
  cah_event_wire_t local_ev;
  cah_error_wire_t cb_err;
  void (*raw_fn)(void) = NULL;
  cah_cob_subprog_fn sub_fn = NULL;
  char *stage_buf = NULL;
  void *alloc_p = NULL;
  size_t stage_cap;
  c_abstract_http_error_t rc;

  if (ev == NULL || (payload == NULL && payload_len > 0u)) {
    return C_ABSTRACT_HTTP_ERR_INVAL;
  }

  if (binding != NULL) {
    binding->seen_events++;
    if (binding->exit_flag != NULL && binding->auto_exit_count > 0 &&
        binding->seen_events >= binding->auto_exit_count) {
      *(binding->exit_flag) = 1;
    }
  }

  if (binding == NULL || binding->mode == CAH_CB_MODE_PULL) {
    return cah_cb_queue_push(ev, payload, payload_len);
  }

  rc = cah_cb_resolve_target(binding, &raw_fn);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return rc;
  }

  stage_cap = (payload_len > 4096u) ? payload_len : 4096u;
  rc = cah_bridge_alloc(stage_cap, &alloc_p);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return rc;
  }
  stage_buf = (char *)alloc_p;
  memset(stage_buf, ' ', stage_cap);
  if (payload_len > 0u) {
    memcpy(stage_buf, payload, payload_len);
  }

  local_ev = *ev;
  local_ev.payload_len = (uint32_t)payload_len;
  rc = cah_wire_set_error(&cb_err, 0, 0, 0, "cah_cb_dispatch", "OK");

  memcpy(&sub_fn, &raw_fn, sizeof(sub_fn));
  (void)sub_fn(&local_ev, stage_buf, &cb_err);
  rc = cah_cb_keep_err(rc, cah_bridge_free(stage_buf));
  if (cb_err.code != 0) {
    return C_ABSTRACT_HTTP_ERR_CANCELED;
  }
  return rc;
}

NO_DISCARD c_abstract_http_error_t cah_tramp_on_chunk(void *user_data,
                                                      const void *chunk,
                                                      size_t len) {
  cah_event_wire_t ev;
  c_abstract_http_error_t rc;
  memset(&ev, 0, sizeof(ev));
  ev.kind = (int32_t)CAH_EV_HTTP_CHUNK;
  rc = cah_cb_pad_str(ev.id_buf, sizeof(ev.id_buf), "");
  rc = cah_cb_keep_err(rc,
                       cah_cb_pad_str(ev.event_buf, sizeof(ev.event_buf), ""));
  rc = cah_cb_keep_err(
      rc, cah_cb_dispatch((cah_cb_binding_t *)user_data, &ev, chunk, len));
  return rc;
}

NO_DISCARD c_abstract_http_error_t cah_tramp_read_chunk(void *user_data,
                                                        void *buf,
                                                        size_t buf_len,
                                                        size_t *out_len) {
  cah_cb_binding_t *b = (cah_cb_binding_t *)user_data;
  void (*raw_fn)(void) = NULL;
  cah_cob_upload_fn up_fn = NULL;
  cah_buf_desc_wire_t desc;
  cah_error_wire_t cb_err;
  c_abstract_http_error_t rc;

  if (buf == NULL || out_len == NULL) {
    return C_ABSTRACT_HTTP_ERR_INVAL;
  }
  *out_len = 0;
  if (b == NULL) {
    return C_ABSTRACT_HTTP_SUCCESS;
  }

  if (b->mode == CAH_CB_MODE_PULL) {
    size_t rem;
    size_t n;
    if (b->upload_buf == NULL || b->upload_pos >= b->upload_len) {
      return C_ABSTRACT_HTTP_SUCCESS;
    }
    rem = b->upload_len - b->upload_pos;
    n = (rem < buf_len) ? rem : buf_len;
    memcpy(buf, b->upload_buf + b->upload_pos, n);
    b->upload_pos += n;
    *out_len = n;
    return C_ABSTRACT_HTTP_SUCCESS;
  }

  rc = cah_cb_resolve_target(b, &raw_fn);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return rc;
  }
  memcpy(desc.tag, "CAHBUF01", 8);
  desc.len = 0;
  desc.cap = (uint32_t)buf_len;
  desc.trim_mode = 0;
  desc.pad = 0;
  rc = cah_wire_set_error(&cb_err, 0, 0, 0, "cah_tramp_read_chunk", "OK");
  memcpy(&up_fn, &raw_fn, sizeof(up_fn));
  (void)up_fn(&desc, (char *)buf, &cb_err);
  if (cb_err.code != 0 || desc.len > desc.cap) {
    return C_ABSTRACT_HTTP_ERR_IO;
  }
  *out_len = (size_t)desc.len;
  return rc;
}

NO_DISCARD c_abstract_http_error_t cah_tramp_on_progress(size_t current_bytes,
                                                         size_t total_bytes,
                                                         void *user_data) {
  cah_event_wire_t ev;
  c_abstract_http_error_t rc;
  memset(&ev, 0, sizeof(ev));
  ev.kind = (int32_t)CAH_EV_PROGRESS;
  ev.current_b = (uint64_t)current_bytes;
  ev.total_b = (uint64_t)total_bytes;
  rc = cah_cb_pad_str(ev.id_buf, sizeof(ev.id_buf), "");
  rc = cah_cb_keep_err(rc,
                       cah_cb_pad_str(ev.event_buf, sizeof(ev.event_buf), ""));
  return cah_cb_keep_err(
      rc, cah_cb_dispatch((cah_cb_binding_t *)user_data, &ev, NULL, 0));
}

NO_DISCARD c_abstract_http_error_t cah_tramp_ws_on_message(
    const struct c_abstract_http_ws_event *ev, void *user_data) {
  cah_event_wire_t w;
  c_abstract_http_error_t rc;
  if (ev == NULL) {
    return C_ABSTRACT_HTTP_ERR_INVAL;
  }
  memset(&w, 0, sizeof(w));
  w.kind = (int32_t)CAH_EV_WS_MESSAGE;
  w.opcode_or_fd = (int32_t)ev->opcode;
  w.is_fin = ev->is_fin;
  rc = cah_cb_pad_str(w.id_buf, sizeof(w.id_buf), "");
  rc =
      cah_cb_keep_err(rc, cah_cb_pad_str(w.event_buf, sizeof(w.event_buf), ""));
  return cah_cb_keep_err(rc, cah_cb_dispatch((cah_cb_binding_t *)user_data, &w,
                                             ev->payload, ev->payload_len));
}

NO_DISCARD c_abstract_http_error_t cah_tramp_ws_on_error(int error_code,
                                                         void *user_data) {
  cah_event_wire_t w;
  c_abstract_http_error_t rc;
  memset(&w, 0, sizeof(w));
  w.kind = (int32_t)CAH_EV_WS_ERROR;
  w.status_code = (int32_t)error_code;
  rc = cah_cb_pad_str(w.id_buf, sizeof(w.id_buf), "");
  rc =
      cah_cb_keep_err(rc, cah_cb_pad_str(w.event_buf, sizeof(w.event_buf), ""));
  return cah_cb_keep_err(
      rc, cah_cb_dispatch((cah_cb_binding_t *)user_data, &w, NULL, 0));
}

NO_DISCARD c_abstract_http_error_t cah_tramp_ws_on_close(int status_code,
                                                         void *user_data) {
  cah_event_wire_t w;
  c_abstract_http_error_t rc;
  memset(&w, 0, sizeof(w));
  w.kind = (int32_t)CAH_EV_WS_CLOSE;
  w.status_code = (int32_t)status_code;
  rc = cah_cb_pad_str(w.id_buf, sizeof(w.id_buf), "");
  rc =
      cah_cb_keep_err(rc, cah_cb_pad_str(w.event_buf, sizeof(w.event_buf), ""));
  return cah_cb_keep_err(
      rc, cah_cb_dispatch((cah_cb_binding_t *)user_data, &w, NULL, 0));
}

NO_DISCARD c_abstract_http_error_t cah_tramp_sse_on_event(
    const struct c_abstract_http_sse_event *ev, void *user_data) {
  cah_event_wire_t w;
  c_abstract_http_error_t rc;
  if (ev == NULL) {
    return C_ABSTRACT_HTTP_ERR_INVAL;
  }
  memset(&w, 0, sizeof(w));
  w.kind = (int32_t)CAH_EV_SSE_EVENT;
  rc = cah_cb_pad_str(w.id_buf, sizeof(w.id_buf), ev->id);
  rc = cah_cb_keep_err(
      rc, cah_cb_pad_str(w.event_buf, sizeof(w.event_buf),
                         ev->event != NULL ? ev->event : "message"));
  return cah_cb_keep_err(rc, cah_cb_dispatch((cah_cb_binding_t *)user_data, &w,
                                             ev->data, ev->data_len));
}

NO_DISCARD c_abstract_http_error_t cah_tramp_sse_on_error(int error_code,
                                                          void *user_data) {
  cah_event_wire_t w;
  c_abstract_http_error_t rc;
  memset(&w, 0, sizeof(w));
  w.kind = (int32_t)CAH_EV_SSE_ERROR;
  w.status_code = (int32_t)error_code;
  rc = cah_cb_pad_str(w.id_buf, sizeof(w.id_buf), "");
  rc =
      cah_cb_keep_err(rc, cah_cb_pad_str(w.event_buf, sizeof(w.event_buf), ""));
  return cah_cb_keep_err(
      rc, cah_cb_dispatch((cah_cb_binding_t *)user_data, &w, NULL, 0));
}

NO_DISCARD c_abstract_http_error_t cah_tramp_sse_on_close(void *user_data) {
  cah_event_wire_t w;
  c_abstract_http_error_t rc;
  memset(&w, 0, sizeof(w));
  w.kind = (int32_t)CAH_EV_SSE_CLOSE;
  rc = cah_cb_pad_str(w.id_buf, sizeof(w.id_buf), "");
  rc =
      cah_cb_keep_err(rc, cah_cb_pad_str(w.event_buf, sizeof(w.event_buf), ""));
  return cah_cb_keep_err(
      rc, cah_cb_dispatch((cah_cb_binding_t *)user_data, &w, NULL, 0));
}

NO_DISCARD c_abstract_http_error_t cah_tramp_loop_fd(
    struct ModalityEventLoop *loop, int fd, int events, void *user_data) {
  cah_event_wire_t w;
  c_abstract_http_error_t rc;
  (void)loop;
  memset(&w, 0, sizeof(w));
  w.kind = (int32_t)CAH_EV_LOOP_FD;
  w.opcode_or_fd = (int32_t)fd;
  w.status_code = (int32_t)events;
  rc = cah_cb_pad_str(w.id_buf, sizeof(w.id_buf), "");
  rc =
      cah_cb_keep_err(rc, cah_cb_pad_str(w.event_buf, sizeof(w.event_buf), ""));
  return cah_cb_keep_err(
      rc, cah_cb_dispatch((cah_cb_binding_t *)user_data, &w, NULL, 0));
}

NO_DISCARD c_abstract_http_error_t cah_tramp_loop_timer(
    struct ModalityEventLoop *loop, int timer_id, void *user_data) {
  cah_event_wire_t w;
  c_abstract_http_error_t rc;
  (void)loop;
  memset(&w, 0, sizeof(w));
  w.kind = (int32_t)CAH_EV_LOOP_TIMER;
  w.opcode_or_fd = (int32_t)timer_id;
  rc = cah_cb_pad_str(w.id_buf, sizeof(w.id_buf), "");
  rc =
      cah_cb_keep_err(rc, cah_cb_pad_str(w.event_buf, sizeof(w.event_buf), ""));
  return cah_cb_keep_err(
      rc, cah_cb_dispatch((cah_cb_binding_t *)user_data, &w, NULL, 0));
}

NO_DISCARD c_abstract_http_error_t cah_tramp_thread_task(void *arg) {
  cah_event_wire_t w;
  c_abstract_http_error_t rc;
  memset(&w, 0, sizeof(w));
  w.kind = (int32_t)CAH_EV_TASK_RUN;
  rc = cah_cb_pad_str(w.id_buf, sizeof(w.id_buf), "");
  rc =
      cah_cb_keep_err(rc, cah_cb_pad_str(w.event_buf, sizeof(w.event_buf), ""));
  return cah_cb_keep_err(rc,
                         cah_cb_dispatch((cah_cb_binding_t *)arg, &w, NULL, 0));
}

NO_DISCARD c_abstract_http_error_t cah_tramp_coroutine(void *arg) {
  cah_event_wire_t w;
  c_abstract_http_error_t rc;
  memset(&w, 0, sizeof(w));
  w.kind = (int32_t)CAH_EV_CORO_RUN;
  rc = cah_cb_pad_str(w.id_buf, sizeof(w.id_buf), "");
  rc =
      cah_cb_keep_err(rc, cah_cb_pad_str(w.event_buf, sizeof(w.event_buf), ""));
  return cah_cb_keep_err(rc,
                         cah_cb_dispatch((cah_cb_binding_t *)arg, &w, NULL, 0));
}

NO_DISCARD c_abstract_http_error_t cah_tramp_actor_handler(
    struct AbstractHttpActor *actor, struct AbstractHttpMessage *msg) {
  cah_event_wire_t w;
  void *state_ptr = NULL;
  const char *actor_name = NULL;
  const char *msg_str = NULL;
  size_t msg_len = 0;
  c_abstract_http_error_t rc;

  if (actor == NULL || msg == NULL) {
    return C_ABSTRACT_HTTP_ERR_INVAL;
  }
  rc = abstract_http_actor_get_state(actor, &state_ptr);
  rc = cah_cb_keep_err(rc, abstract_http_actor_get_name(actor, &actor_name));
  if (msg->payload != NULL) {
    msg_str = (const char *)msg->payload;
    msg_len = strlen(msg_str);
  }
  memset(&w, 0, sizeof(w));
  w.kind = (int32_t)CAH_EV_ACTOR_MSG;
  w.opcode_or_fd = (int32_t)msg->type;
  rc = cah_cb_keep_err(rc,
                       cah_cb_pad_str(w.id_buf, sizeof(w.id_buf), actor_name));
  rc =
      cah_cb_keep_err(rc, cah_cb_pad_str(w.event_buf, sizeof(w.event_buf), ""));
  return cah_cb_keep_err(
      rc, cah_cb_dispatch((cah_cb_binding_t *)state_ptr, &w, msg_str, msg_len));
}
