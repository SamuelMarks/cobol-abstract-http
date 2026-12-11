/**
 * @file test_cah_bridge.c
 * @brief Exhaustive C89 unit, integration, callback trampoline, Era-I comm60,
 *        static-tool verifier, and deterministic OOM fault-injection suite.
 */

/* clang-format off */
#include "cah_cobol_bridge.h"
#include "cah_tool_io.h"
#include "mock_loopback_server.h"
#if defined(__clang__) || defined(__GNUC__)
#pragma GCC diagnostic push
#pragma GCC diagnostic ignored "-Wlong-long"
#pragma GCC diagnostic ignored "-Wstrict-prototypes"
#endif
#include <libcob.h>
#if defined(__clang__) || defined(__GNUC__)
#pragma GCC diagnostic pop
#endif
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#ifdef _WIN32
#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#include <windows.h>
#define CAH_TEST_CB_EXPORT __declspec(dllexport)
#else
#include <unistd.h>
#define CAH_TEST_CB_EXPORT
#endif
/* clang-format on */

extern int cdd_cobol_str_to_pic_x(const char *c_str, char *cob_buf,
                                  unsigned int cob_len);
CAH_TEST_CB_EXPORT int cah_test_named_cb(cah_event_wire_t *ev,
                                         char *payload_buf,
                                         cah_error_wire_t *cb_err);

static int g_failures = 0;

#define CHECK(cond)                                                            \
  do {                                                                         \
    if (!(cond)) {                                                             \
      fprintf(stderr, "[BRIDGE-FAIL] %s:%d: %s\n", __FILE__, __LINE__, #cond); \
      g_failures++;                                                            \
    }                                                                          \
  } while (0)

static void init_desc(cah_buf_desc_wire_t *d, uint32_t len, uint32_t cap,
                      uint16_t trim) {
  memcpy(d->tag, "CAHBUF01", 8);
  d->len = len;
  d->cap = cap;
  d->trim_mode = trim;
  d->pad = 0;
}

static int g_cb_hits = 0;
static int g_cb_force_err = 0;

CAH_TEST_CB_EXPORT int cah_test_named_cb(cah_event_wire_t *ev,
                                         char *payload_buf,
                                         cah_error_wire_t *cb_err) {
  (void)ev;
  (void)payload_buf;
  (void)cb_err;
  g_cb_hits++;
  return 0;
}

static int mock_cob_event_cb(cah_event_wire_t *ev, char *payload_buf,
                             cah_error_wire_t *cb_err) {
  (void)ev;
  (void)payload_buf;
  g_cb_hits++;
  if (g_cb_force_err) {
    cb_err->code = -1;
  }
  return 0;
}

static int mock_cob_upload_cb(cah_buf_desc_wire_t *desc, char *buf,
                              cah_error_wire_t *cb_err) {
  if (g_cb_force_err) {
    cb_err->code = -3;
    return 0;
  }
  if (g_cb_hits == 0 && desc->cap >= 4u) {
    memcpy(buf, "upok", 4u);
    desc->len = 4u;
    g_cb_hits++;
  } else {
    desc->len = 0u;
  }
  return 0;
}

static void test_shim_and_registry(void) {
  char pic[8];
  void *p = NULL;
  void *p2 = NULL;
  const char *tag = NULL;
  cah_handle_wire_t hdls[70];
  cah_handle_wire_t bad_h;
  cah_error_wire_t err;
  int dummy_objs[70];
  int i;

  CHECK(cdd_cobol_str_to_pic_x("abc", NULL, 8u) == -1);
  CHECK(cdd_cobol_str_to_pic_x("abc", pic, 0u) == 0);
  CHECK(cdd_cobol_str_to_pic_x(NULL, pic, 8u) == 0);
  CHECK(memcmp(pic, "        ", 8u) == 0);
  CHECK(cdd_cobol_str_to_pic_x("", pic, 8u) == 0);
  CHECK(cdd_cobol_str_to_pic_x("hi", pic, 8u) == 0);
  CHECK(memcmp(pic, "hi      ", 8u) == 0);
  CHECK(cdd_cobol_str_to_pic_x("0123456789", pic, 8u) == 0);
  CHECK(memcmp(pic, "01234567", 8u) == 0);

  CHECK(cah_bridge_alloc(0u, &p) == C_ABSTRACT_HTTP_ERR_INVAL);
  CHECK(cah_bridge_alloc(8u, NULL) == C_ABSTRACT_HTTP_ERR_INVAL);
  CHECK(cah_bridge_realloc(NULL, 0u, &p) == C_ABSTRACT_HTTP_ERR_INVAL);
  CHECK(cah_bridge_realloc(NULL, 8u, NULL) == C_ABSTRACT_HTTP_ERR_INVAL);
  CHECK(cah_bridge_free(NULL) == C_ABSTRACT_HTTP_SUCCESS);

  CHECK(cah_bridge_set_alloc_fail_countdown(1) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_bridge_alloc(16u, &p) == C_ABSTRACT_HTTP_ERR_NOMEM);
  CHECK(cah_bridge_set_alloc_fail_countdown(1) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_bridge_realloc(NULL, 16u, &p) == C_ABSTRACT_HTTP_ERR_NOMEM);
  CHECK(cah_bridge_set_alloc_fail_countdown(0) == C_ABSTRACT_HTTP_SUCCESS);

  CHECK(cah_bridge_alloc(16u, &p) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_bridge_realloc(p, 32u, &p2) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_bridge_free(p2) == C_ABSTRACT_HTTP_SUCCESS);

  CHECK(cah_kind_magic_tag(CAH_KIND_NONE, &tag) == C_ABSTRACT_HTTP_ERR_INVAL);
  CHECK(cah_kind_magic_tag((cah_handle_kind_t)99, &tag) ==
        C_ABSTRACT_HTTP_ERR_INVAL);
  CHECK(cah_kind_magic_tag(CAH_KIND_CLIENT, NULL) == C_ABSTRACT_HTTP_ERR_INVAL);
  for (i = 1; i <= 22; i++) {
    CHECK(cah_kind_magic_tag((cah_handle_kind_t)i, &tag) ==
          C_ABSTRACT_HTTP_SUCCESS);
    CHECK(tag != NULL && strlen(tag) == 8u);
  }

  CHECK(cah_registry_shutdown() == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_bridge_set_alloc_fail_countdown(1) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_registry_init() == C_ABSTRACT_HTTP_ERR_NOMEM);
  CHECK(cah_bridge_set_alloc_fail_countdown(2) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_registry_init() == C_ABSTRACT_HTTP_ERR_NOMEM);
  CHECK(cah_bridge_set_alloc_fail_countdown(0) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_registry_shutdown() == C_ABSTRACT_HTTP_SUCCESS);

  /* Register/resolve/unregister validation & growth past 64 slots */
  CHECK(cah_registry_register(CAH_KIND_CLIENT, NULL, &hdls[0], &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(err.code == CAH_COB_ERR_NULL_HANDLE);
  CHECK(cah_registry_register(CAH_KIND_NONE, &dummy_objs[0], &hdls[0], &err) !=
        C_ABSTRACT_HTTP_SUCCESS);

  for (i = 0; i < 70; i++) {
    dummy_objs[i] = i + 100;
    CHECK(cah_registry_register(CAH_KIND_CONFIG, &dummy_objs[i], &hdls[i],
                                &err) == C_ABSTRACT_HTTP_SUCCESS);
  }

  CHECK(cah_registry_resolve(NULL, CAH_KIND_CONFIG, &p, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_registry_resolve(&hdls[0], CAH_KIND_CONFIG, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_registry_resolve(&hdls[0], CAH_KIND_NONE, &p, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);

  bad_h = hdls[0];
  memcpy(bad_h.tag, "BADTAG00", 8);
  CHECK(cah_registry_resolve(&bad_h, CAH_KIND_CONFIG, &p, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(err.code == CAH_COB_ERR_BAD_TAG);

  /* Forged valid tag for wrong kind */
  bad_h = hdls[0];
  memcpy(bad_h.tag, "CAHCLI01", 8);
  CHECK(cah_registry_resolve(&bad_h, CAH_KIND_CLIENT, &p, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(err.code == CAH_COB_ERR_BAD_TAG);

  bad_h = hdls[0];
  bad_h.slot = 0u;
  CHECK(cah_registry_resolve(&bad_h, CAH_KIND_CONFIG, &p, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(err.code == CAH_COB_ERR_NULL_HANDLE);

  bad_h = hdls[0];
  bad_h.slot = 9999u;
  CHECK(cah_registry_resolve(&bad_h, CAH_KIND_CONFIG, &p, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);

  CHECK(cah_registry_unregister(NULL, CAH_KIND_CONFIG, &p, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_registry_unregister(&hdls[0], CAH_KIND_CONFIG, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_registry_unregister(&hdls[0], CAH_KIND_NONE, &p, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);

  bad_h = hdls[0];
  memcpy(bad_h.tag, "CAHCLI01", 8);
  CHECK(cah_registry_unregister(&bad_h, CAH_KIND_CLIENT, &p, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);

  bad_h = hdls[0];
  CHECK(cah_registry_unregister(&hdls[0], CAH_KIND_CONFIG, &p, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(p == &dummy_objs[0]);
  /* Stale generation on resolve & double-free unregister */
  CHECK(cah_registry_resolve(&bad_h, CAH_KIND_CONFIG, &p, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(err.code == CAH_COB_ERR_STALE_GEN);
  CHECK(cah_registry_unregister(&bad_h, CAH_KIND_CONFIG, &p, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(err.code == CAH_COB_ERR_STALE_GEN);

  for (i = 1; i < 70; i++) {
    CHECK(cah_registry_unregister(&hdls[i], CAH_KIND_CONFIG, &p, &err) ==
          C_ABSTRACT_HTTP_SUCCESS);
  }
  /* Second cah_registry_init when already initialized + cap >= 64 */
  CHECK(cah_registry_init() == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_registry_shutdown() == C_ABSTRACT_HTTP_SUCCESS);
}

static void test_errors_utf8_and_buffers(void) {
  static const int codes[] = {
      0,     -1,    -2,    -3,    -4,    -5,    -6,    -1001, -1002,
      -1003, -1004, -1005, -1101, -1102, -1103, -1104, -1105, -1106,
      -1107, 13,    -13,   17,    -17,   40,    -40,   62,    -62,
      90,    -90,   111,   -111,  61,    -61,   113,   -113,  65,
      -65,   125,   -125,  89,    -89,   -2001, -2002, -2003, -2004,
      -2005, -2006, -2007, -2008, -2009, -9999, 9999};
  int32_t cob_c = 0;
  int16_t cat = 0;
  cah_error_wire_t err;
  cah_buf_desc_wire_t d;
  char *s = NULL;
  void *bytes = NULL;
  size_t blen = 0;
  char cob[16];
  uint32_t actual = 0;
  size_t i;

  CHECK(cah_normalize_error(C_ABSTRACT_HTTP_SUCCESS, NULL, &cat) ==
        C_ABSTRACT_HTTP_ERR_INVAL);
  CHECK(cah_normalize_error(C_ABSTRACT_HTTP_SUCCESS, &cob_c, NULL) ==
        C_ABSTRACT_HTTP_ERR_INVAL);
  CHECK(cah_wire_set_error(NULL, 0, 0, 0, "op", NULL) ==
        C_ABSTRACT_HTTP_SUCCESS);

  for (i = 0; i < sizeof(codes) / sizeof(codes[0]); i++) {
    CHECK(cah_normalize_error((c_abstract_http_error_t)codes[i], &cob_c,
                              &cat) == C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_wire_set_error(&err, codes[i], 200, 12u, "test_op", NULL) ==
          C_ABSTRACT_HTTP_SUCCESS);
  }
  CHECK(cah_wire_set_error(&err, -9999, 0, 0,
                           "012345678901234567890123456789012345",
                           "custom msg") == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_wire_set_error(&err, 0, 0, 0, NULL, "") == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_wire_set_error(&err, 0, 0, 0, "", "") == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_wire_from_c_err(&err, C_ABSTRACT_HTTP_ERR_IO, "io") ==
        C_ABSTRACT_HTTP_ERR_IO);

  /* Exhaustive RFC 3629 UTF-8 branches */
  CHECK(cah_validate_utf8(NULL, 0u) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_validate_utf8(NULL, 1u) == C_ABSTRACT_HTTP_ERR_INVAL);
  {
    const unsigned char ok_utf8[] = {'A',   0xC3u, 0xA9u, 0xE2u, 0x82u, 0xACu,
                                     0xE0u, 0xA0u, 0x80u, 0xEDu, 0x9Fu, 0x80u,
                                     0xF0u, 0x9Fu, 0x98u, 0x80u, 0xF1u, 0x80u,
                                     0x80u, 0x80u, 0xF4u, 0x8Fu, 0x80u, 0x80u};
    const unsigned char bad0[] = {0x80u};
    const unsigned char bad1[] = {0xC2u};
    const unsigned char bad2[] = {0xC2u, 0x20u};
    const unsigned char bad3[] = {0xE0u, 0x80u, 0x80u};
    const unsigned char bad4[] = {0xEDu, 0xA0u, 0x80u};
    const unsigned char bad5[] = {0xE2u, 0x82u};
    const unsigned char bad6[] = {0xE2u, 0x20u, 0x80u};
    const unsigned char bad6b[] = {0xE2u, 0x82u, 0x20u};
    const unsigned char bad7[] = {0xF0u, 0x80u, 0x80u, 0x80u};
    const unsigned char bad8[] = {0xF4u, 0x90u, 0x80u, 0x80u};
    const unsigned char bad9[] = {0xF0u, 0x9Fu, 0x98u};
    const unsigned char bad10[] = {0xF0u, 0x20u, 0x80u, 0x80u};
    const unsigned char bad10b[] = {0xF0u, 0x9Fu, 0x20u, 0x80u};
    const unsigned char bad10c[] = {0xF0u, 0x9Fu, 0x98u, 0x20u};
    const unsigned char bad11[] = {0xFFu};
    CHECK(cah_validate_utf8(ok_utf8, sizeof(ok_utf8)) ==
          C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_validate_utf8(bad0, sizeof(bad0)) != C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_validate_utf8(bad1, sizeof(bad1)) != C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_validate_utf8(bad2, sizeof(bad2)) != C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_validate_utf8(bad3, sizeof(bad3)) != C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_validate_utf8(bad4, sizeof(bad4)) != C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_validate_utf8(bad5, sizeof(bad5)) != C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_validate_utf8(bad6, sizeof(bad6)) != C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_validate_utf8(bad6b, sizeof(bad6b)) != C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_validate_utf8(bad7, sizeof(bad7)) != C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_validate_utf8(bad8, sizeof(bad8)) != C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_validate_utf8(bad9, sizeof(bad9)) != C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_validate_utf8(bad10, sizeof(bad10)) != C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_validate_utf8(bad10b, sizeof(bad10b)) != C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_validate_utf8(bad10c, sizeof(bad10c)) != C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_validate_utf8(bad11, sizeof(bad11)) != C_ABSTRACT_HTTP_SUCCESS);
  }

  /* Buffer marshaling */
  CHECK(cah_cob_to_cstr("abc", 3u, 3u, 0, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_cob_to_cstr("abc", 5u, 3u, 0, &s, &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(err.code == CAH_COB_ERR_INVALID_LEN);
  CHECK(cah_cob_to_cstr(NULL, 2u, 4u, 0, &s, &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_cob_to_cstr("hi   ", 0u, 5u, 2, &s, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(strcmp(s, "hi") == 0);
  free(s);
  CHECK(cah_cob_to_cstr("\xFF  ", 1u, 3u, 2, &s, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(err.code == CAH_COB_ERR_UTF8_INVAL);
  CHECK(cah_cob_to_cstr(NULL, 0u, 0u, 1, &s, &err) == C_ABSTRACT_HTTP_SUCCESS);
  free(s);
  CHECK(cah_cob_to_cstr("hi\0\0", 4u, 4u, 1, &s, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  free(s);
  CHECK(cah_cob_to_cstr("   ", 0u, 3u, 2, &s, &err) == C_ABSTRACT_HTTP_SUCCESS);
  free(s);

  CHECK(cah_cob_to_bytes("a\0b", 3u, 3u, &bytes, &blen, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(blen == 3u && memcmp(bytes, "a\0b", 3u) == 0);
  free(bytes);
  CHECK(cah_cob_to_bytes("", 0u, 0u, &bytes, &blen, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(bytes == NULL && blen == 0u);

  CHECK(cah_bytes_to_cob("0123456789ABCDEF!", 17u, cob, 8u, 1, &actual, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(err.code == CAH_COB_ERR_BUF_TRUNCATED && err.detail_len == 17u &&
        actual == 17u);
  CHECK(cah_bytes_to_cob("xy", 2u, cob, 6u, 1, &actual, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(memcmp(cob, "xy    ", 6u) == 0);

  init_desc(&d, 4u, 8u, 1u);
  memcpy(d.tag, "BADTAG00", 8);
  CHECK(cah_desc_to_cstr(&d, "test    ", &s, &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_bytes_to_desc("ok", 2u, &d, cob, &err) != C_ABSTRACT_HTTP_SUCCESS);
}

static void test_callbacks_and_trampolines(void) {
  cah_event_wire_t ev;
  cah_event_wire_t out_ev;
  cah_buf_desc_wire_t desc;
  cah_error_wire_t err;
  cah_cb_binding_t bind;
  char pbuf[64];
  volatile int exit_flag = 0;
  size_t out_n = 0;
  struct c_abstract_http_ws_event wsev;
  struct c_abstract_http_sse_event sseev;

  CHECK(cah_cb_queue_init(2u) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_cb_poll_next_event(NULL, &desc, pbuf, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_cb_poll_next_event(&out_ev, &desc, pbuf, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(err.code == CAH_COB_ERR_QUEUE_EMPTY);

  memset(&ev, 0, sizeof(ev));
  ev.kind = (int32_t)CAH_EV_HTTP_CHUNK;
  CHECK(cah_cb_queue_push(NULL, "a", 1u) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_cb_queue_push(&ev, NULL, 2u) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_cb_queue_push(&ev, "p1", 2u) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_cb_queue_push(&ev, "p2", 2u) == C_ABSTRACT_HTTP_SUCCESS);
  /* Ring full (cap == 2) */
  CHECK(cah_cb_queue_push(&ev, "p3", 2u) == C_ABSTRACT_HTTP_ERR_NOMEM);

  init_desc(&desc, 0u, sizeof(pbuf), 0u);
  CHECK(cah_cb_poll_next_event(&out_ev, &desc, pbuf, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(desc.len == 2u && memcmp(pbuf, "p1", 2u) == 0);
  CHECK(cah_cb_poll_next_event(&out_ev, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_cb_queue_shutdown() == C_ABSTRACT_HTTP_SUCCESS);

  /* PROGRAM-POINTER & cob_resolve dispatch */
  memset(&bind, 0, sizeof(bind));
  bind.mode = CAH_CB_MODE_PROGPTR;
  CHECK(cah_cb_dispatch(&bind, &ev, "x", 1u) != C_ABSTRACT_HTTP_SUCCESS);
  bind.prog_ptr = (void (*)(void))mock_cob_event_cb;
  bind.exit_flag = &exit_flag;
  bind.auto_exit_count = 0;
  CHECK(cah_cb_dispatch(&bind, &ev, "hello", 5u) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(exit_flag == 0);
  bind.seen_events = 0;
  bind.auto_exit_count = 2;
  CHECK(cah_cb_dispatch(&bind, &ev, "hello", 5u) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(exit_flag == 0);
  CHECK(cah_cb_dispatch(&bind, &ev, "hello", 5u) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(exit_flag == 1);

  g_cb_force_err = 1;
  CHECK(cah_cb_dispatch(&bind, &ev, "hello", 5u) ==
        C_ABSTRACT_HTTP_ERR_CANCELED);
  g_cb_force_err = 0;

  memset(&bind, 0, sizeof(bind));
  bind.mode = CAH_CB_MODE_NAME;
  CHECK(cah_cb_dispatch(&bind, &ev, NULL, 0u) != C_ABSTRACT_HTTP_SUCCESS);
  strcpy(bind.subprog_name, "NO_SUCH_COB_PROG");
  CHECK(cah_cb_dispatch(&bind, &ev, NULL, 0u) != C_ABSTRACT_HTTP_SUCCESS);
  g_cb_hits = 0;
  strcpy(bind.subprog_name, "cah_test_named_cb");
  CHECK(cah_cb_dispatch(&bind, &ev, "ok", 2u) == C_ABSTRACT_HTTP_SUCCESS &&
        g_cb_hits == 1);

  /* Exercise all 14 trampolines */
  memset(&bind, 0, sizeof(bind));
  bind.mode = CAH_CB_MODE_PULL;
  CHECK(cah_tramp_on_chunk(&bind, "chk", 3u) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_tramp_on_progress(5u, 10u, &bind) == C_ABSTRACT_HTTP_SUCCESS);

  CHECK(cah_tramp_ws_on_message(NULL, &bind) != C_ABSTRACT_HTTP_SUCCESS);
  wsev.opcode = C_ABSTRACT_HTTP_WS_OPCODE_TEXT;
  wsev.payload = (const unsigned char *)"ws";
  wsev.payload_len = 2u;
  wsev.is_fin = 1;
  CHECK(cah_tramp_ws_on_message(&wsev, &bind) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_tramp_ws_on_error(-1001, &bind) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_tramp_ws_on_close(1000, &bind) == C_ABSTRACT_HTTP_SUCCESS);

  CHECK(cah_tramp_sse_on_event(NULL, &bind) != C_ABSTRACT_HTTP_SUCCESS);
  sseev.id = "1";
  sseev.event = NULL;
  sseev.data = "d";
  sseev.data_len = 1u;
  CHECK(cah_tramp_sse_on_event(&sseev, &bind) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_tramp_sse_on_error(-1003, &bind) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_tramp_sse_on_close(&bind) == C_ABSTRACT_HTTP_SUCCESS);

  CHECK(cah_tramp_loop_fd(NULL, 3, 1, &bind) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_tramp_loop_timer(NULL, 7, &bind) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_tramp_thread_task(&bind) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_tramp_coroutine(&bind) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_tramp_actor_handler(NULL, NULL) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_tramp_actor_handler((struct AbstractHttpActor *)&ev, NULL) !=
        C_ABSTRACT_HTTP_SUCCESS);

  /* Upload read_chunk trampoline (Pull & ProgPtr) */
  CHECK(cah_tramp_read_chunk(NULL, NULL, 8u, &out_n) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_tramp_read_chunk(NULL, pbuf, 8u, &out_n) ==
        C_ABSTRACT_HTTP_SUCCESS);
  bind.upload_buf = (unsigned char *)"abcdef";
  bind.upload_len = 6u;
  bind.upload_pos = 0u;
  CHECK(cah_tramp_read_chunk(&bind, pbuf, 4u, &out_n) ==
            C_ABSTRACT_HTTP_SUCCESS &&
        out_n == 4u);
  CHECK(cah_tramp_read_chunk(&bind, pbuf, 4u, &out_n) ==
            C_ABSTRACT_HTTP_SUCCESS &&
        out_n == 2u);
  CHECK(cah_tramp_read_chunk(&bind, pbuf, 4u, &out_n) ==
            C_ABSTRACT_HTTP_SUCCESS &&
        out_n == 0u);

  memset(&bind, 0, sizeof(bind));
  bind.mode = CAH_CB_MODE_PROGPTR;
  bind.prog_ptr = (void (*)(void))mock_cob_upload_cb;
  g_cb_hits = 0;
  g_cb_force_err = 0;
  CHECK(cah_tramp_read_chunk(&bind, pbuf, 16u, &out_n) ==
            C_ABSTRACT_HTTP_SUCCESS &&
        out_n == 4u);
  g_cb_force_err = 1;
  CHECK(cah_tramp_read_chunk(&bind, pbuf, 16u, &out_n) !=
        C_ABSTRACT_HTTP_SUCCESS);
  g_cb_force_err = 0;

  CHECK(cah_cb_queue_shutdown() == C_ABSTRACT_HTTP_SUCCESS);
}

static void test_live_http_oauth2_ws_sse_modality_comm60(uint16_t port) {
  cah_error_wire_t err;
  cah_handle_wire_t cfg_h, cli_h, req_h, res_h, hdr_h, jar_h, prt_h;
  cah_handle_wire_t mul_h, fut_h, ws_h, sse_h;
  cah_handle_wire_t loop_h, mtx_h, cnd_h, pol_h, tls_h, cor_h, bus_h, act_h;
  cah_handle_wire_t pip_h, prc_h, cmp_h, p2c_h, c2p_h;
  cah_buf_desc_wire_t d1, d2, d3, d4;
  cah_buf_desc_wire_t oa_d[8];
  char oa_flat[8 * 512];
  char b1[4096], b2[4096], url[256];
  int64_t v64 = 0;
  int32_t v32 = 0;
  uint32_t u32 = 0;
  int f;
  c_abstract_http_error_t ign_rc;

  memset(&cfg_h, 0, sizeof(cfg_h));
  memset(&cli_h, 0, sizeof(cli_h));
  memset(&req_h, 0, sizeof(req_h));
  memset(&res_h, 0, sizeof(res_h));
  memset(&hdr_h, 0, sizeof(hdr_h));
  memset(&jar_h, 0, sizeof(jar_h));
  memset(&prt_h, 0, sizeof(prt_h));
  memset(&mul_h, 0, sizeof(mul_h));
  memset(&fut_h, 0, sizeof(fut_h));
  memset(&ws_h, 0, sizeof(ws_h));
  memset(&sse_h, 0, sizeof(sse_h));
  memset(&loop_h, 0, sizeof(loop_h));
  memset(&mtx_h, 0, sizeof(mtx_h));
  memset(&cnd_h, 0, sizeof(cnd_h));
  memset(&pol_h, 0, sizeof(pol_h));
  memset(&tls_h, 0, sizeof(tls_h));
  memset(&cor_h, 0, sizeof(cor_h));
  memset(&bus_h, 0, sizeof(bus_h));
  memset(&act_h, 0, sizeof(act_h));
  memset(&pip_h, 0, sizeof(pip_h));
  memset(&prc_h, 0, sizeof(prc_h));
  memset(&cmp_h, 0, sizeof(cmp_h));
  memset(&p2c_h, 0, sizeof(p2c_h));
  memset(&c2p_h, 0, sizeof(c2p_h));

  CHECK(cah_ffi_global_init(&err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_config_create(&cfg_h, &err) == C_ABSTRACT_HTTP_SUCCESS);

  for (f = 1; f <= 18; f++) {
    v64 = ((f >= 1 && f <= 4) || f == 14) ? 5000 : 1;
    ign_rc = cah_ffi_config_int_prop(&cfg_h, 1, f, &v64, &err);
    ign_rc = cah_ffi_config_int_prop(&cfg_h, 0, f, &v64, &err);
  }
  v64 = 3;
  ign_rc = cah_ffi_config_int_prop(&cfg_h, 1, 11, &v64, &err);
  v64 = 0;
  ign_rc = cah_ffi_config_int_prop(&cfg_h, 1, 16, &v64, &err);
  CHECK(cah_ffi_config_int_prop(&cfg_h, 1, 99, &v64, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);

  for (f = 1; f <= 9; f++) {
    init_desc(&d1, 4u, sizeof(b1), 0u);
    memcpy(b1, "test", 4u);
    ign_rc = cah_ffi_config_str_prop(&cfg_h, 1, f, &d1, b1, &err);
    init_desc(&d2, 0u, sizeof(b2), 1u);
    ign_rc = cah_ffi_config_str_prop(&cfg_h, 0, f, &d2, b2, &err);
  }
  /* Clear proxy_url & cert paths before creating live loopback client */
  init_desc(&d1, 0u, sizeof(b1), 0u);
  for (f = 2; f <= 9; f++) {
    ign_rc = cah_ffi_config_str_prop(&cfg_h, 1, f, &d1, b1, &err);
  }
  CHECK(cah_ffi_config_str_prop(&cfg_h, 1, 99, &d1, b1, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);

  /* Headers & CookieJar & Parts standalone ops */
  CHECK(cah_ffi_headers_op(1, &hdr_h, &u32, NULL, NULL, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  init_desc(&d1, 6u, 32u, 0u);
  init_desc(&d2, 5u, 32u, 0u);
  CHECK(cah_ffi_headers_op(2, &hdr_h, &u32, &d1, "X-Test", &d2, "val42",
                           &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_headers_op(4, &hdr_h, &u32, NULL, NULL, NULL, NULL, &err) ==
            C_ABSTRACT_HTTP_SUCCESS &&
        u32 == 1u);
  init_desc(&d2, 0u, sizeof(b2), 1u);
  CHECK(cah_ffi_headers_op(3, &hdr_h, &u32, &d1, "x-test", &d2, b2, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  u32 = 0u;
  init_desc(&d3, 0u, sizeof(b1), 1u);
  init_desc(&d4, 0u, sizeof(b2), 1u);
  CHECK(cah_ffi_headers_op(5, &hdr_h, &u32, &d3, b1, &d4, b2, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_headers_op(6, &hdr_h, &u32, &d1, "X-Test", NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_headers_op(7, &hdr_h, &u32, NULL, NULL, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_headers_op(99, &hdr_h, &u32, NULL, NULL, NULL, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);

  CHECK(cah_ffi_cookie_jar_op(1, &jar_h, NULL, NULL, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  init_desc(&d1, 3u, 16u, 0u);
  init_desc(&d2, 3u, 16u, 0u);
  CHECK(cah_ffi_cookie_jar_op(2, &jar_h, &d1, "tok", &d2, "xyz", &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  init_desc(&d2, 0u, sizeof(b2), 1u);
  CHECK(cah_ffi_cookie_jar_op(3, &jar_h, &d1, "tok", &d2, b2, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  init_desc(&d1, 21u, 64u, 0u);
  CHECK(cah_ffi_cookie_jar_op(4, &jar_h, &d1, "sid=abc; Path=/; HttpOnly", NULL,
                              NULL, &err) == C_ABSTRACT_HTTP_SUCCESS);
  init_desc(&d1, 20u, 64u, 0u);
  init_desc(&d2, 0u, sizeof(b2), 1u);
  CHECK(cah_ffi_cookie_jar_op(5, &jar_h, &d1, "http://127.0.0.1/ok ", &d2, b2,
                              &err) == C_ABSTRACT_HTTP_SUCCESS);

  /* Client create + configure + HTTP send + Multipart + Streaming */
  CHECK(cah_ffi_client_create(&cfg_h, 1, &cli_h, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  sprintf(url, "http://127.0.0.1:%u", (unsigned int)port);
  init_desc(&d1, (uint32_t)strlen(url), sizeof(url), 0u);
  CHECK(cah_ffi_client_configure(&cli_h, &d1, url, &jar_h, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);

  CHECK(cah_ffi_request_op(1, &req_h, 0, NULL, NULL, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_request_op(2, &req_h, (int32_t)HTTP_POST, NULL, NULL, NULL,
                           NULL, &err) == C_ABSTRACT_HTTP_SUCCESS);
  sprintf(url, "http://127.0.0.1:%u/echo", (unsigned int)port);
  init_desc(&d1, (uint32_t)strlen(url), sizeof(url), 0u);
  CHECK(cah_ffi_request_op(3, &req_h, 0, &d1, url, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  init_desc(&d1, 6u, 16u, 0u);
  init_desc(&d2, 5u, 16u, 0u);
  CHECK(cah_ffi_request_op(4, &req_h, 0, &d1, "X-Echo", &d2, "ping!", &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  init_desc(&d1, 9u, 16u, 0u);
  CHECK(cah_ffi_request_op(5, &req_h, 0, &d1, "body-data", NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_request_op(6, &req_h, 0, NULL, NULL, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);

  CHECK(cah_ffi_send(&cli_h, &req_h, 0, &res_h, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_response_op(1, &res_h, &u32, NULL, NULL, NULL, NULL, &err) ==
            C_ABSTRACT_HTTP_SUCCESS &&
        u32 == 200u);
  CHECK(cah_ffi_response_op(2, &res_h, &u32, NULL, NULL, NULL, NULL, &err) ==
            C_ABSTRACT_HTTP_SUCCESS &&
        u32 == 9u);
  u32 = 0u;
  init_desc(&d2, 0u, sizeof(b2), 1u);
  CHECK(cah_ffi_response_op(3, &res_h, &u32, &d2, b2, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  init_desc(&d1, 12u, 32u, 0u);
  init_desc(&d2, 0u, sizeof(b2), 1u);
  CHECK(cah_ffi_response_op(4, &res_h, NULL, &d1, "X-Echo-Reply", &d2, b2,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_response_op(5, &res_h, &u32, NULL, NULL, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  u32 = 0u;
  init_desc(&d1, 0u, sizeof(b1), 1u);
  init_desc(&d2, 0u, sizeof(b2), 1u);
  CHECK(cah_ffi_response_op(6, &res_h, &u32, &d1, b1, &d2, b2, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  init_desc(&d1, 18u, 64u, 0u);
  CHECK(cah_ffi_response_op(7, &res_h, NULL, &d1, "tmp_saved_body.bin       ",
                            NULL, NULL, &err) == C_ABSTRACT_HTTP_SUCCESS);
  remove("tmp_saved_body.bin");

  /* Also test IPC serialize/deserialize response & request while live */
  init_desc(&d1, 0u, sizeof(b1), 0u);
  CHECK(cah_ffi_modality_op(5, 5, &req_h, NULL, NULL, &v64, &v32, &d1, b1,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  init_desc(&d2, d1.len, sizeof(b1), 0u);
  CHECK(cah_ffi_modality_op(5, 6, &req_h, NULL, NULL, &v64, &v32, &d2, b1,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  init_desc(&d1, 0u, sizeof(b1), 0u);
  CHECK(cah_ffi_modality_op(5, 7, &res_h, NULL, NULL, &v64, &v32, &d1, b1,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_response_op(8, &res_h, NULL, NULL, NULL, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  init_desc(&d2, d1.len, sizeof(b1), 0u);
  CHECK(cah_ffi_modality_op(5, 8, &res_h, NULL, NULL, &v64, &v32, &d2, b1,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_response_op(8, &res_h, NULL, NULL, NULL, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_request_op(7, &req_h, 0, NULL, NULL, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);

  /* Multipart parts + flatten + send */
  CHECK(cah_ffi_multipart_op(1, &prt_h, NULL, NULL, NULL, NULL, NULL, NULL,
                             NULL, NULL, &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_multipart_op(5, &prt_h, NULL, NULL, NULL, NULL, NULL, NULL,
                             NULL, NULL, &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_request_op(1, &req_h, 0, NULL, NULL, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_request_op(2, &req_h, (int32_t)HTTP_POST, NULL, NULL, NULL,
                           NULL, &err) == C_ABSTRACT_HTTP_SUCCESS);
  sprintf(url, "http://127.0.0.1:%u/multipart", (unsigned int)port);
  init_desc(&d1, (uint32_t)strlen(url), sizeof(url), 0u);
  CHECK(cah_ffi_request_op(3, &req_h, 0, &d1, url, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  init_desc(&d1, 5u, 16u, 0u);
  init_desc(&d2, 8u, 16u, 0u);
  init_desc(&d3, 10u, 16u, 0u);
  init_desc(&d4, 7u, 16u, 0u);
  CHECK(cah_ffi_multipart_op(2, &req_h, &d1, "field", &d2, "file.txt", &d3,
                             "text/plain", &d4, "part123",
                             &err) == C_ABSTRACT_HTTP_SUCCESS);
  init_desc(&d1, 0u, 8u, 0u);
  CHECK(cah_ffi_multipart_op(2, &req_h, &d1, "        ", NULL, NULL, NULL, NULL,
                             &d4, "part123", &err) != C_ABSTRACT_HTTP_SUCCESS);
  init_desc(&d1, 6u, 16u, 0u);
  init_desc(&d2, 3u, 16u, 0u);
  CHECK(cah_ffi_multipart_op(3, &req_h, &d1, "X-Part", &d2, "yes", NULL, NULL,
                             NULL, NULL, &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_multipart_op(4, &req_h, NULL, NULL, NULL, NULL, NULL, NULL,
                             NULL, NULL, &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_send(&cli_h, &req_h, 1, &res_h, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_response_op(8, &res_h, NULL, NULL, NULL, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);

  /* Attach streaming hooks on req_h */
  CHECK(cah_ffi_req_attach_stream(&req_h, 1, 0, NULL, NULL, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  init_desc(&d1, 4u, 8u, 0u);
  CHECK(cah_ffi_req_attach_stream(&req_h, 2, 0, NULL, NULL, &d1, "data",
                                  &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_req_attach_stream(&req_h, 3, 0, NULL, NULL, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);

  /* Multi-request & Future ops */
  CHECK(cah_ffi_multi_op(1, &mul_h, NULL, &v32, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  sprintf(url, "http://127.0.0.1:%u/ok", (unsigned int)port);
  init_desc(&d1, (uint32_t)strlen(url), sizeof(url), 0u);
  CHECK(cah_ffi_request_op(2, &req_h, (int32_t)HTTP_GET, NULL, NULL, NULL, NULL,
                           &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_request_op(3, &req_h, 0, &d1, url, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_multi_op(2, &mul_h, &req_h, &v32, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  v32 = 0;
  CHECK(cah_ffi_multi_op(3, &mul_h, &cli_h, &v32, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  v32 = 0;
  CHECK(cah_ffi_multi_op(4, &mul_h, NULL, &v32, &fut_h, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_multi_op(7, &fut_h, NULL, &v32, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_multi_op(5, &fut_h, NULL, &v32, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_multi_op(8, &fut_h, NULL, &v32, &res_h, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  if (res_h.slot != 0u) {
    ign_rc = cah_ffi_response_op(8, &res_h, NULL, NULL, NULL, NULL, NULL, &err);
  }
  ign_rc = cah_ffi_multi_op(6, &fut_h, NULL, &v32, NULL, &err);
  CHECK(cah_ffi_multi_op(9, &fut_h, NULL, &v32, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_multi_op(10, &mul_h, NULL, &v32, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);

  /* Auth + all 11 OAuth2 ops */
  for (f = 0; f < 8; f++) {
    init_desc(&oa_d[f], 4u, 512u, 0u);
    memset(oa_flat + f * 512, ' ', 512u);
    memcpy(oa_flat + f * 512, "argx", 4u);
  }
  sprintf(oa_flat, "http://127.0.0.1:%u/oauth/token", (unsigned int)port);
  oa_d[0].len = (uint32_t)strlen(oa_flat);
  for (f = 1; f <= 3; f++) {
    CHECK(cah_ffi_oauth2_flat(f, &req_h, 0u, 512u, oa_d, oa_flat, &err) ==
          C_ABSTRACT_HTTP_SUCCESS);
  }
  for (f = 10; f <= 18; f++) {
    CHECK(cah_ffi_oauth2_flat(f, &req_h, 0u, 512u, oa_d, oa_flat, &err) ==
          C_ABSTRACT_HTTP_SUCCESS);
  }
  /* Op 19: build_authorization_url */
  memcpy(oa_flat + 6 * 512, "S256", 4u);
  oa_d[6].len = 4u;
  init_desc(&oa_d[7], 0u, 512u, 1u);
  CHECK(cah_ffi_oauth2_flat(19, NULL, 0u, 512u, oa_d, oa_flat, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  /* Op 20: live localhost_intercept */
  {
    int32_t cb_port = 0;
    CHECK(cah_mock_pick_unused_port(&cb_port) == C_ABSTRACT_HTTP_SUCCESS &&
          cb_port > 0);
    if (cb_port > 0) {
      init_desc(&oa_d[0], 11u, 512u, 0u);
      memcpy(oa_flat, "<html>ok</html>", 11u);
      for (f = 1; f <= 4; f++) {
        init_desc(&oa_d[f], 0u, 512u, 1u);
      }
      CHECK(cah_mock_schedule_oauth_redirect(cb_port) ==
            C_ABSTRACT_HTTP_SUCCESS);
      CHECK(cah_ffi_oauth2_flat(20, NULL, (uint16_t)cb_port, 512u, oa_d,
                                oa_flat, &err) == C_ABSTRACT_HTTP_SUCCESS);
    }
  }

  /* WebSocket ops (sync read loop + async connect) against live mock server */
  CHECK(cah_ffi_request_op(7, &req_h, 0, NULL, NULL, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_request_op(1, &req_h, 0, NULL, NULL, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  ign_rc = cah_cb_queue_init(64u);
  sprintf(url, "ws://127.0.0.1:%u/ws", (unsigned int)port);
  init_desc(&d1, (uint32_t)strlen(url), sizeof(url), 0u);
  CHECK(cah_ffi_request_op(3, &req_h, 0, &d1, url, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  init_desc(&d2, 0u, 0u, 0u);
  CHECK(cah_ffi_ws_op(1, &ws_h, &cli_h, &req_h, 1, &d2, b2, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_ws_op(2, &ws_h, NULL, NULL, 0, NULL, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  init_desc(&d1, 5u, 16u, 0u);
  CHECK(cah_ffi_ws_op(6, &ws_h, NULL, NULL,
                      (int32_t)C_ABSTRACT_HTTP_WS_OPCODE_TEXT, &d1, "hello",
                      NULL, &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_ws_op(3, &ws_h, &cli_h, &req_h, 1, NULL, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  {
    cah_event_wire_t wev;
    init_desc(&d2, 0u, sizeof(b2), 1u);
    CHECK(cah_ffi_ws_op(8, &ws_h, NULL, NULL, 0, &d2, b2, &wev, &err) ==
          C_ABSTRACT_HTTP_SUCCESS);
    CHECK(d2.len == 5u && memcmp(b2, "hello", 5u) == 0);
  }
  CHECK(cah_ffi_ws_op(10, &ws_h, NULL, NULL, 0, NULL, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);

  /* Also test async connect + send_async + close on /ws */
  init_desc(&d2, 4u, 8u, 0u);
  CHECK(cah_ffi_ws_op(1, &ws_h, &cli_h, &req_h, 1, &d2, "chat", NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_ws_op(4, &ws_h, &cli_h, &req_h, 0, NULL, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  init_desc(&d1, 2u, 8u, 0u);
  CHECK(cah_ffi_ws_op(7, &ws_h, NULL, NULL,
                      (int32_t)C_ABSTRACT_HTTP_WS_OPCODE_BINARY, &d1, "hi",
                      NULL, &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_ws_op(9, &ws_h, NULL, NULL, 1000, NULL, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_ws_op(10, &ws_h, NULL, NULL, 0, NULL, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_request_op(7, &req_h, 0, NULL, NULL, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);

  /* SSE ops against live mock server */
  ign_rc = cah_cb_queue_init(64u);
  v64 = 0;
  ign_rc = cah_ffi_config_int_prop(&cfg_h, 1, 9, &v64, &err);
  CHECK(cah_ffi_request_op(1, &req_h, 0, NULL, NULL, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  sprintf(url, "http://127.0.0.1:%u/sse", (unsigned int)port);
  init_desc(&d1, (uint32_t)strlen(url), sizeof(url), 0u);
  CHECK(cah_ffi_request_op(3, &req_h, 0, &d1, url, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  init_desc(&d2, 5u, 16u, 0u);
  CHECK(cah_ffi_sse_op(1, &sse_h, &cli_h, &req_h, 50, &d2, "evt-1", NULL,
                       &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_sse_op(2, &sse_h, &cli_h, &req_h, 1, NULL, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  {
    cah_event_wire_t sev;
    init_desc(&d2, 0u, sizeof(b2), 1u);
    CHECK(cah_ffi_sse_op(4, &sse_h, NULL, NULL, 0, &d2, b2, &sev, &err) ==
          C_ABSTRACT_HTTP_SUCCESS);
    CHECK(memcmp(b2, "resumed-after-evt-1", 19u) == 0);
  }
  CHECK(cah_ffi_sse_op(5, &sse_h, NULL, NULL, 0, NULL, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);

  /* Modality groups 1..6 */
  CHECK(cah_ffi_modality_op(1, 12, NULL, NULL, NULL, &v64, &v32, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS &&
        v64 > 0);
  CHECK(cah_ffi_modality_op(1, 1, &loop_h, NULL, NULL, &v64, &v32, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(1, 3, &loop_h, NULL, NULL, &v64, &v32, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  v64 = 1;
  CHECK(cah_ffi_modality_op(1, 10, &loop_h, NULL, NULL, &v64, &v32, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(1, 11, &loop_h, NULL, NULL, &v64, &v32, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(1, 5, &loop_h, NULL, NULL, &v64, &v32, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(1, 14, &loop_h, NULL, NULL, &v64, &v32, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(1, 6, &loop_h, NULL, NULL, &v64, &v32, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(1, 4, &loop_h, NULL, NULL, &v64, &v32, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(1, 13, &loop_h, NULL, NULL, &v64, &v32, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);

  CHECK(cah_ffi_modality_op(2, 1, &mtx_h, NULL, NULL, &v64, &v32, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(2, 2, &mtx_h, NULL, NULL, &v64, &v32, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(2, 3, &mtx_h, NULL, NULL, &v64, &v32, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(2, 5, &cnd_h, NULL, NULL, &v64, &v32, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(2, 2, &mtx_h, NULL, NULL, &v64, &v32, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_mock_signal_cond_async(&mtx_h, &cnd_h) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(2, 6, &cnd_h, &mtx_h, NULL, &v64, &v32, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(2, 3, &mtx_h, NULL, NULL, &v64, &v32, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(2, 7, &cnd_h, NULL, NULL, &v64, &v32, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(2, 8, &cnd_h, NULL, NULL, &v64, &v32, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(2, 9, &cnd_h, NULL, NULL, &v64, &v32, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(2, 4, &mtx_h, NULL, NULL, &v64, &v32, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);

  v32 = 2;
  CHECK(cah_ffi_modality_op(2, 10, &pol_h, NULL, NULL, &v64, &v32, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(2, 11, &pol_h, NULL, NULL, &v64, &v32, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(2, 12, &pol_h, NULL, NULL, &v64, &v32, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(2, 13, &pol_h, NULL, NULL, &v64, &v32, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);

  CHECK(cah_ffi_modality_op(2, 14, &tls_h, NULL, NULL, &v64, &v32, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  v64 = 777;
  CHECK(cah_ffi_modality_op(2, 15, &tls_h, NULL, NULL, &v64, &v32, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  v64 = 0;
  CHECK(cah_ffi_modality_op(2, 16, &tls_h, NULL, NULL, &v64, &v32, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS &&
        v64 == 777);
  CHECK(cah_ffi_modality_op(2, 17, &tls_h, NULL, NULL, &v64, &v32, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);

  v64 = 65536;
  CHECK(cah_ffi_modality_op(3, 1, &cor_h, NULL, NULL, &v64, &v32, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(3, 2, &cor_h, NULL, NULL, &v64, &v32, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(3, 4, &cor_h, NULL, NULL, &v64, &v32, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(3, 5, &cor_h, NULL, NULL, &v64, &v32, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);

  CHECK(cah_ffi_modality_op(4, 1, &bus_h, NULL, NULL, &v64, &v32, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  init_desc(&d1, 5u, 16u, 0u);
  CHECK(cah_ffi_modality_op(4, 3, &bus_h, &act_h, NULL, &v64, &v32, &d1,
                            "act01", &err) == C_ABSTRACT_HTTP_SUCCESS);
  ign_rc = cah_cb_queue_init(128u);
  v32 = 1000;
  init_desc(&d1, 4u, 16u, 0u);
  for (f = 0; f < 65; f++) {
    CHECK(cah_ffi_modality_op(4, 4, &bus_h, &act_h, NULL, &v64, &v32, &d1,
                              "ping", &err) == C_ABSTRACT_HTTP_SUCCESS);
  }
  CHECK(cah_ffi_modality_op(4, 2, &bus_h, NULL, NULL, &v64, &v32, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  init_desc(&d2, 0u, sizeof(b2), 1u);
  CHECK(cah_ffi_modality_op(4, 5, &act_h, NULL, NULL, &v64, &v32, &d2, b2,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(4, 6, &act_h, NULL, NULL, &v64, &v32, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(4, 7, &bus_h, NULL, NULL, &v64, &v32, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);

  CHECK(cah_ffi_modality_op(5, 1, &pip_h, NULL, NULL, &v64, &v32, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  init_desc(&d1, 6u, 16u, 0u);
  CHECK(cah_ffi_modality_op(5, 3, &pip_h, NULL, NULL, &v64, &v32, &d1, "ipcmsg",
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  init_desc(&d2, 0u, sizeof(b2), 1u);
  CHECK(cah_ffi_modality_op(5, 4, &pip_h, NULL, NULL, &v64, &v32, &d2, b2,
                            &err) == C_ABSTRACT_HTTP_SUCCESS &&
        d2.len == 6u);
  CHECK(cah_ffi_modality_op(5, 2, &pip_h, NULL, NULL, &v64, &v32, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  if (cah_ffi_modality_op(5, 9, &prc_h, &p2c_h, &c2p_h, &v64, &v32, NULL, NULL,
                          &err) == C_ABSTRACT_HTTP_SUCCESS) {
    ign_rc = cah_ffi_modality_op(5, 2, &p2c_h, NULL, NULL, &v64, &v32, NULL,
                                 NULL, &err);
    ign_rc = cah_ffi_modality_op(5, 2, &c2p_h, NULL, NULL, &v64, &v32, NULL,
                                 NULL, &err);
    ign_rc = cah_ffi_modality_op(5, 10, &prc_h, NULL, NULL, &v64, &v32, NULL,
                                 NULL, &err);
  }
  (void)ign_rc;

  v32 = 1;
  CHECK(cah_ffi_modality_op(6, 1, NULL, NULL, NULL, &v64, &v32, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  v64 = (4L << 16) | 1L;
  CHECK(cah_ffi_modality_op(6, 2, &cfg_h, NULL, NULL, &v64, &v32, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  v32 = 0;
  CHECK(cah_ffi_modality_op(6, 3, &cmp_h, &req_h, NULL, &v64, &v32, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(6, 4, &cmp_h, &req_h, NULL, &v64, &v32, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(99, 1, NULL, NULL, NULL, &v64, &v32, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);

  CHECK(cah_ffi_cookie_jar_op(6, &jar_h, NULL, NULL, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  sprintf(url, "http://127.0.0.1:%u/echo", (unsigned int)port);
  init_desc(&d1, (uint32_t)strlen(url), sizeof(url), 0u);
  CHECK(cah_ffi_request_op(3, &req_h, 0, &d1, url, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_send(&cli_h, &req_h, 0, &res_h, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_response_op(8, &res_h, NULL, NULL, NULL, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_request_op(7, &req_h, 0, NULL, NULL, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_client_destroy(&cli_h, &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_config_destroy(&cfg_h, &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_global_cleanup(&err) == C_ABSTRACT_HTTP_SUCCESS);

  /* Era-I cah_comm60_exec full lifecycle */
  {
    cah_comm60_area_t comm;
    CHECK(cah_comm60_exec(NULL) == C_ABSTRACT_HTTP_ERR_INVAL);
    memset(&comm, 0, sizeof(comm));
    memcpy(comm.magic, "BADMAGIC", 8);
    CHECK(cah_comm60_exec(&comm) != C_ABSTRACT_HTTP_SUCCESS);

    memset(&comm, 0, sizeof(comm));
    memcpy(comm.magic, "CAHCOM60", 8);
    comm.opcode = 99;
    CHECK(cah_comm60_exec(&comm) != C_ABSTRACT_HTTP_SUCCESS);

    comm.opcode = 1;
    CHECK(cah_comm60_exec(&comm) == C_ABSTRACT_HTTP_SUCCESS);
    comm.opcode = 2;
    CHECK(cah_comm60_exec(&comm) == C_ABSTRACT_HTTP_SUCCESS);
    comm.opcode = 3;
    memset(comm.hdr_key, ' ', sizeof(comm.hdr_key));
    memcpy(comm.hdr_key, "X-Echo", 6u);
    memset(comm.hdr_val, ' ', sizeof(comm.hdr_val));
    memcpy(comm.hdr_val, "era60", 5u);
    CHECK(cah_comm60_exec(&comm) == C_ABSTRACT_HTTP_SUCCESS);

    comm.opcode = 4;
    comm.method_code = 1;
    memset(comm.url, ' ', sizeof(comm.url));
    sprintf(url, "http://127.0.0.1:%u/echo", (unsigned int)port);
    memcpy(comm.url, url, strlen(url));
    memcpy(comm.body, "60body", 6u);
    comm.body_len = 6u;
    CHECK(cah_comm60_exec(&comm) == C_ABSTRACT_HTTP_SUCCESS &&
          comm.status_code == 200);

    comm.opcode = 5;
    memset(comm.url, ' ', sizeof(comm.url));
    sprintf(url, "http://127.0.0.1:%u/oauth/token", (unsigned int)port);
    memcpy(comm.url, url, strlen(url));
    CHECK(cah_comm60_exec(&comm) == C_ABSTRACT_HTTP_SUCCESS);

    comm.opcode = 6;
    memset(comm.url, ' ', sizeof(comm.url));
    sprintf(url, "ws://127.0.0.1:%u/ws", (unsigned int)port);
    memcpy(comm.url, url, strlen(url));
    memcpy(comm.body, "ws60", 4u);
    comm.body_len = 4u;
    CHECK(cah_comm60_exec(&comm) == C_ABSTRACT_HTTP_SUCCESS &&
          comm.status_code == 101);

    comm.opcode = 7;
    memset(comm.url, ' ', sizeof(comm.url));
    sprintf(url, "http://127.0.0.1:%u/sse", (unsigned int)port);
    memcpy(comm.url, url, strlen(url));
    CHECK(cah_comm60_exec(&comm) == C_ABSTRACT_HTTP_SUCCESS &&
          comm.status_code == 200);

    comm.opcode = 8;
    CHECK(cah_comm60_exec(&comm) == C_ABSTRACT_HTTP_SUCCESS);
  }
}

static int mock_cob_upload_overflow_cb(cah_buf_desc_wire_t *desc, char *buf,
                                       cah_error_wire_t *cb_err) {
  (void)buf;
  (void)cb_err;
  desc->len = desc->cap + 10u;
  return 0;
}

static void test_oom_countdown_sweep(uint16_t port) {
  int cd;
  cah_error_wire_t err;
  cah_handle_wire_t bad_h, cfg_h, cli_h, req_h, res_h, hdr_h, jar_h, prt_h;
  cah_handle_wire_t mul_h, fut_h, ws_h, sse_h, loop_h, mtx_h, cnd_h, pol_h;
  cah_handle_wire_t tls_h, cor_h, bus_h, act_h, pip_h, cmp_h;
  cah_buf_desc_wire_t d1, d2, bad_d;
  cah_buf_desc_wire_t oa_d[8];
  char oa_flat[8 * 128];
  char b1[5120], b2[512];
  char url[256];
  uint32_t u32 = 0;
  int32_t v32 = 0;
  int64_t v64 = 0;
  void *obj = NULL;
  int i;
  int k_i;
  c_abstract_http_error_t ign_rc;

  memset(&bad_h, 0, sizeof(bad_h));
  memcpy(bad_h.tag, "BADTAG00", 8);
  bad_h.slot = 1u;
  bad_h.gen = 1u;
  memcpy(bad_d.tag, "BADTAG00", 8);
  bad_d.len = 2u;
  bad_d.cap = 8u;
  bad_d.trim_mode = 0u;
  bad_d.pad = 0u;

  /* 1. Registry edge branches (no-mutex resolve/unregister, growth OOM) */
  CHECK(cah_registry_shutdown() == C_ABSTRACT_HTTP_SUCCESS);
  {
    cah_handle_wire_t uninit_h;
    cah_handle_wire_t grow_h[65];
    int grow_obj[65];
    memcpy(uninit_h.tag, "CAHCFG01", 8);
    uninit_h.slot = 1u;
    uninit_h.gen = 1u;
    CHECK(cah_registry_resolve(&uninit_h, CAH_KIND_CONFIG, &obj, &err) !=
          C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_registry_unregister(&uninit_h, CAH_KIND_CONFIG, &obj, &err) !=
          C_ABSTRACT_HTTP_SUCCESS);
    uninit_h.gen = 0u;
    CHECK(cah_registry_resolve(&uninit_h, CAH_KIND_CONFIG, &obj, &err) !=
          C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_registry_unregister(&uninit_h, CAH_KIND_CONFIG, &obj, &err) !=
          C_ABSTRACT_HTTP_SUCCESS);
    uninit_h.slot = 0u;
    CHECK(cah_registry_unregister(&uninit_h, CAH_KIND_CONFIG, &obj, &err) !=
          C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_registry_unregister(&bad_h, CAH_KIND_CONFIG, &obj, &err) !=
          C_ABSTRACT_HTTP_SUCCESS);

    CHECK(cah_bridge_set_alloc_fail_countdown(1) == C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_registry_register(CAH_KIND_CONFIG, &grow_obj[0], &grow_h[0],
                                &err) != C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_bridge_set_alloc_fail_countdown(0) == C_ABSTRACT_HTTP_SUCCESS);

    for (i = 0; i < 64; i++) {
      grow_obj[i] = i + 1;
      CHECK(cah_registry_register(CAH_KIND_CONFIG, &grow_obj[i], &grow_h[i],
                                  &err) == C_ABSTRACT_HTTP_SUCCESS);
    }
    CHECK(cah_bridge_set_alloc_fail_countdown(1) == C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_registry_register(CAH_KIND_CONFIG, &grow_obj[64], &grow_h[64],
                                &err) != C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_bridge_set_alloc_fail_countdown(0) == C_ABSTRACT_HTTP_SUCCESS);
    uninit_h = grow_h[0];
    uninit_h.slot = 9999u;
    CHECK(cah_registry_unregister(&uninit_h, CAH_KIND_CONFIG, &obj, &err) !=
          C_ABSTRACT_HTTP_SUCCESS);
    uninit_h = grow_h[0];
    uninit_h.gen = 9999u;
    CHECK(cah_registry_resolve(&uninit_h, CAH_KIND_CONFIG, &obj, &err) !=
          C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_registry_unregister(&uninit_h, CAH_KIND_CONFIG, &obj, &err) !=
          C_ABSTRACT_HTTP_SUCCESS);
    for (i = 0; i < 64; i++) {
      CHECK(cah_registry_unregister(&grow_h[i], CAH_KIND_CONFIG, &obj, &err) ==
            C_ABSTRACT_HTTP_SUCCESS);
    }
    CHECK(cah_registry_shutdown() == C_ABSTRACT_HTTP_SUCCESS);
  }

  /* 2. Callback queue & trampoline edge branches */
  {
    cah_event_wire_t ev, oev;
    cah_cb_binding_t bind;
    struct c_abstract_http_sse_event sseev;
    size_t out_n = 0;

    memset(&ev, 0, sizeof(ev));
    CHECK(cah_cb_queue_shutdown() == C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_cb_poll_next_event(&oev, NULL, NULL, &err) !=
          C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_bridge_set_alloc_fail_countdown(1) == C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_cb_queue_push(&ev, "a", 1u) != C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_bridge_set_alloc_fail_countdown(0) == C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_cb_queue_push(&ev, NULL, 0u) == C_ABSTRACT_HTTP_SUCCESS);
    init_desc(&d1, 0u, 16u, 0u);
    CHECK(cah_cb_poll_next_event(&oev, &d1, NULL, &err) ==
          C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_bridge_set_alloc_fail_countdown(1) == C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_cb_queue_push(&ev, "abc", 3u) != C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_bridge_set_alloc_fail_countdown(0) == C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_cb_queue_push(&ev, "abc", 3u) == C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_cb_queue_push(&ev, NULL, 0u) == C_ABSTRACT_HTTP_SUCCESS);
    /* Shutdown while ring contains both non-NULL and NULL payloads */
    CHECK(cah_cb_queue_shutdown() == C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_cb_queue_init(0u) == C_ABSTRACT_HTTP_SUCCESS);

    CHECK(cah_cb_dispatch(NULL, NULL, NULL, 0u) != C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_cb_dispatch(NULL, &ev, NULL, 2u) != C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_cb_dispatch(NULL, &ev, NULL, 0u) == C_ABSTRACT_HTTP_SUCCESS);

    memset(&bind, 0, sizeof(bind));
    bind.mode = CAH_CB_MODE_PROGPTR;
    bind.prog_ptr = (void (*)(void))mock_cob_event_cb;
    memset(b1, 'A', sizeof(b1));
    CHECK(cah_bridge_set_alloc_fail_countdown(1) == C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_cb_dispatch(&bind, &ev, b1, 5000u) != C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_bridge_set_alloc_fail_countdown(0) == C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_cb_dispatch(&bind, &ev, b1, 5000u) == C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_cb_dispatch(&bind, &ev, NULL, 0u) == C_ABSTRACT_HTTP_SUCCESS);

    /* cob_resolve on exported 3-arg callback symbol */
    memset(&bind, 0, sizeof(bind));
    bind.mode = CAH_CB_MODE_NAME;
    strcpy(bind.subprog_name, "cah_test_named_cb");
    CHECK(cah_cb_dispatch(&bind, &ev, "x", 1u) == C_ABSTRACT_HTTP_SUCCESS);

    CHECK(cah_tramp_read_chunk(NULL, b2, 8u, NULL) != C_ABSTRACT_HTTP_SUCCESS);
    memset(&bind, 0, sizeof(bind));
    bind.mode = CAH_CB_MODE_PULL;
    CHECK(cah_tramp_read_chunk(&bind, b2, 8u, &out_n) ==
              C_ABSTRACT_HTTP_SUCCESS &&
          out_n == 0u);
    bind.mode = CAH_CB_MODE_PROGPTR;
    CHECK(cah_tramp_read_chunk(&bind, b2, 8u, &out_n) !=
          C_ABSTRACT_HTTP_SUCCESS);
    bind.prog_ptr = (void (*)(void))mock_cob_upload_overflow_cb;
    CHECK(cah_tramp_read_chunk(&bind, b2, 8u, &out_n) !=
          C_ABSTRACT_HTTP_SUCCESS);

    sseev.id = NULL;
    sseev.event = "012345678901234567890123456789012345678901234567890123456789"
                  "0123456789";
    sseev.data = NULL;
    sseev.data_len = 0u;
    CHECK(cah_tramp_sse_on_event(&sseev, NULL) == C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_cb_queue_shutdown() == C_ABSTRACT_HTTP_SUCCESS);
  }

  /* 3. Buffer & error helper remaining guards */
  {
    char *s = NULL;
    void *bd = NULL;
    size_t bl = 0;
    CHECK(cah_cob_to_cstr(NULL, 0u, 4u, 1, &s, &err) !=
          C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_cob_to_cstr(NULL, 0u, 0u, 0, &s, &err) ==
          C_ABSTRACT_HTTP_SUCCESS);
    free(s);
    CHECK(cah_bridge_set_alloc_fail_countdown(1) == C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_cob_to_cstr("abc", 3u, 3u, 0, &s, &err) !=
          C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_bridge_set_alloc_fail_countdown(0) == C_ABSTRACT_HTTP_SUCCESS);

    CHECK(cah_cob_to_bytes("a", 1u, 1u, NULL, &bl, &err) !=
          C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_cob_to_bytes("a", 1u, 1u, &bd, NULL, &err) !=
          C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_cob_to_bytes("a", 5u, 2u, &bd, &bl, &err) !=
          C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_cob_to_bytes(NULL, 2u, 2u, &bd, &bl, &err) !=
          C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_bridge_set_alloc_fail_countdown(1) == C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_cob_to_bytes("ab", 2u, 2u, &bd, &bl, &err) !=
          C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_bridge_set_alloc_fail_countdown(0) == C_ABSTRACT_HTTP_SUCCESS);

    CHECK(cah_bytes_to_cob("a", 1u, NULL, 4u, 0, NULL, &err) !=
          C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_bytes_to_cob(NULL, 2u, b2, 4u, 0, NULL, &err) !=
          C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_bytes_to_cob(NULL, 0u, NULL, 0u, 0, NULL, &err) ==
          C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_desc_to_cstr(NULL, "a", &s, &err) != C_ABSTRACT_HTTP_SUCCESS);
    init_desc(&d1, 1u, 2u, 0u);
    CHECK(cah_desc_to_cstr(&d1, "a ", NULL, &err) != C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_bytes_to_desc("a", 1u, NULL, b2, &err) !=
          C_ABSTRACT_HTTP_SUCCESS);
  }

  /* 4. Bridge subsystem error guards & NULL out_hdl rollbacks */
  CHECK(cah_ffi_global_init(&err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_bridge_set_alloc_fail_countdown(1) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_config_create(&cfg_h, &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_bridge_set_alloc_fail_countdown(0) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_config_create(NULL, &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_config_destroy(&bad_h, &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_config_create(&cfg_h, &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_config_int_prop(&cfg_h, 1, 1, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_config_int_prop(&bad_h, 1, 1, &v64, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_config_str_prop(&bad_h, 1, 1, &d1, b1, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_config_str_prop(&cfg_h, 1, 9, NULL, b1, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_config_str_prop(&cfg_h, 1, 9, &bad_d, b1, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  init_desc(&d1, 10u, 2u, 0u);
  CHECK(cah_ffi_config_str_prop(&cfg_h, 1, 9, &d1, b1, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_config_str_prop(&cfg_h, 1, 1, &bad_d, b1, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  /* Populate all 9 config string/ca_buffer props and sweep copy_config OOM */
  for (i = 1; i <= 9; i++) {
    init_desc(&d1, 11u, 32u, 0u);
    CHECK(cah_ffi_config_str_prop(&cfg_h, 1, i, &d1, "http://127.0.0.1    ",
                                  &err) == C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_ffi_config_str_prop(&cfg_h, 1, i, &d1, "http://127.0.0.1    ",
                                  &err) == C_ABSTRACT_HTTP_SUCCESS);
  }
  for (cd = 1; cd <= 12; cd++) {
    CHECK(cah_bridge_set_alloc_fail_countdown(cd) == C_ABSTRACT_HTTP_SUCCESS);
    if (cah_ffi_client_create(&cfg_h, 1, &cli_h, &err) ==
        C_ABSTRACT_HTTP_SUCCESS) {
      ign_rc = cah_bridge_set_alloc_fail_countdown(0);
      ign_rc = cah_ffi_client_destroy(&cli_h, &err);
    }
    CHECK(cah_bridge_set_alloc_fail_countdown(0) == C_ABSTRACT_HTTP_SUCCESS);
  }
  init_desc(&d1, 0u, 32u, 0u);
  for (i = 2; i <= 9; i++) {
    CHECK(cah_ffi_config_str_prop(&cfg_h, 1, i, &d1, b1, &err) ==
          C_ABSTRACT_HTTP_SUCCESS);
    init_desc(&d2, 0u, 32u, 0u);
    CHECK(cah_ffi_config_str_prop(&cfg_h, 0, i, &d2, b2, &err) ==
          C_ABSTRACT_HTTP_SUCCESS);
  }

  /* Client create/configure/destroy branches (raw=0, raw=1, invalid version) */
  CHECK(cah_ffi_client_create(&bad_h, 1, &cli_h, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_client_create(NULL, 1, NULL, &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_client_create(NULL, 0, NULL, &err) != C_ABSTRACT_HTTP_SUCCESS);
  if (cah_ffi_client_create(NULL, 0, &cli_h, &err) == C_ABSTRACT_HTTP_SUCCESS) {
    CHECK(cah_ffi_client_destroy(&cli_h, &err) == C_ABSTRACT_HTTP_SUCCESS);
  }
  v64 = 4; /* HTTP/2 only -> rejected by raw transport */
  CHECK(cah_ffi_config_int_prop(&cfg_h, 1, 11, &v64, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_client_create(&cfg_h, 1, &cli_h, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  v64 = 3;
  CHECK(cah_ffi_config_int_prop(&cfg_h, 1, 11, &v64, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_client_create(&cfg_h, 1, &cli_h, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_client_configure(&bad_h, NULL, NULL, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_client_configure(&cli_h, &bad_d, b1, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  init_desc(&d1, 16u, 32u, 0u);
  CHECK(cah_ffi_client_configure(&cli_h, NULL, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_client_configure(&cli_h, &d1, "http://127.0.0.1", NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  {
    cah_handle_wire_t zero_jar;
    memset(&zero_jar, 0, sizeof(zero_jar));
    init_desc(&d2, 0u, 0u, 0u);
    CHECK(cah_ffi_client_configure(&cli_h, &d2, "", &zero_jar, &err) ==
          C_ABSTRACT_HTTP_SUCCESS);
  }
  CHECK(cah_ffi_client_configure(&cli_h, &d1, "http://127.0.0.1", &bad_h,
                                 &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_client_destroy(&bad_h, &err) != C_ABSTRACT_HTTP_SUCCESS);

  /* Headers, CookieJar, Multipart, Request, Response, Multi error paths */
  CHECK(cah_ffi_headers_op(1, NULL, NULL, NULL, NULL, NULL, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_headers_op(7, &bad_h, NULL, NULL, NULL, NULL, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_headers_op(2, &bad_h, NULL, NULL, NULL, NULL, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_headers_op(1, &hdr_h, NULL, NULL, NULL, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  init_desc(&d1, 3u, 8u, 0u);
  CHECK(cah_ffi_headers_op(2, &hdr_h, NULL, &bad_d, "Key", &d1, "Val", &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_headers_op(2, &hdr_h, NULL, &d1, "Key", &bad_d, "Val", &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_headers_op(2, &hdr_h, NULL, &d1, "Key", &d1, "Val", &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_headers_op(3, &hdr_h, NULL, &bad_d, "Key", &d1, b2, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  init_desc(&d2, 0u, 32u, 0u);
  CHECK(cah_ffi_headers_op(3, &hdr_h, NULL, &d1, "Mis", &d2, b2, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_headers_op(4, &hdr_h, NULL, NULL, NULL, NULL, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  u32 = 99u;
  CHECK(cah_ffi_headers_op(5, &hdr_h, NULL, &d1, b1, &d2, b2, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_headers_op(5, &hdr_h, &u32, &d1, b1, &d2, b2, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  u32 = 0u;
  CHECK(cah_ffi_headers_op(5, &hdr_h, &u32, &bad_d, b1, &d2, b2, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_headers_op(6, &hdr_h, NULL, &bad_d, "Key", NULL, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_headers_op(99, &hdr_h, NULL, NULL, NULL, NULL, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_headers_op(7, &hdr_h, NULL, NULL, NULL, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);

  CHECK(cah_ffi_cookie_jar_op(1, NULL, NULL, NULL, NULL, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_cookie_jar_op(6, &bad_h, NULL, NULL, NULL, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_cookie_jar_op(2, &bad_h, NULL, NULL, NULL, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_cookie_jar_op(1, &jar_h, NULL, NULL, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  init_desc(&d1, 1u, 4u, 0u);
  CHECK(cah_ffi_cookie_jar_op(2, &jar_h, &bad_d, "a", &d1, "b", &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_cookie_jar_op(2, &jar_h, &d1, "a", &bad_d, "b", &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_cookie_jar_op(3, &jar_h, &bad_d, "a", &d1, b2, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_cookie_jar_op(3, &jar_h, &d1, "z", &d1, b2, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_cookie_jar_op(4, &jar_h, &bad_d, "a=b", NULL, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_cookie_jar_op(5, &jar_h, &bad_d, "u", &d1, b2, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  init_desc(&d2, 0u, 32u, 0u);
  CHECK(cah_ffi_cookie_jar_op(5, &jar_h, NULL, NULL, &d2, b2, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  init_desc(&d1, 0u, 0u, 0u);
  CHECK(cah_ffi_cookie_jar_op(5, &jar_h, &d1, "", &d2, b2, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  init_desc(&d1, 0u, 4u, 1u);
  CHECK(cah_ffi_cookie_jar_op(5, &jar_h, &d1, "    ", &d2, b2, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_cookie_jar_op(99, &jar_h, NULL, NULL, NULL, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_cookie_jar_op(6, &jar_h, NULL, NULL, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);

  CHECK(cah_ffi_multipart_op(1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL,
                             NULL, &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_multipart_op(5, &bad_h, NULL, NULL, NULL, NULL, NULL, NULL,
                             NULL, NULL, &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_multipart_op(2, &bad_h, NULL, NULL, NULL, NULL, NULL, NULL,
                             NULL, NULL, &err) != C_ABSTRACT_HTTP_SUCCESS);

  CHECK(cah_ffi_request_op(1, NULL, 0, NULL, NULL, NULL, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_request_op(7, &bad_h, 0, NULL, NULL, NULL, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_request_op(2, &bad_h, 0, NULL, NULL, NULL, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_request_op(1, &req_h, 0, NULL, NULL, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_request_op(2, &req_h, -5, NULL, NULL, NULL, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_request_op(2, &req_h, 99, NULL, NULL, NULL, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_request_op(3, &req_h, 0, &bad_d, url, NULL, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  init_desc(&d1, 3u, 8u, 0u);
  CHECK(cah_ffi_request_op(4, &req_h, 0, &bad_d, "Key", &d1, "Val", &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_request_op(4, &req_h, 0, &d1, "Key", &bad_d, "Val", &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_request_op(5, &req_h, 0, NULL, NULL, NULL, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_request_op(5, &req_h, 0, &bad_d, "abc", NULL, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  init_desc(&d1, 0u, 6u, 2u);
  CHECK(cah_ffi_request_op(5, &req_h, 0, &d1, "ok    ", NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_request_op(5, &req_h, 0, &d1, "ok2   ", NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_request_op(5, &req_h, 0, &d1, "      ", NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  init_desc(&d2, 2u, 4u, 1u);
  CHECK(cah_ffi_request_op(5, &req_h, 0, &d2, "hi  ", NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  init_desc(&d2, 0u, 0u, 1u);
  CHECK(cah_ffi_request_op(5, &req_h, 0, &d2, NULL, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_request_op(5, &req_h, 0, &d1, "\xFF     ", NULL, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  init_desc(&d1, 10u, 2u, 0u);
  CHECK(cah_ffi_request_op(5, &req_h, 0, &d1, "ab", NULL, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_request_op(99, &req_h, 0, NULL, NULL, NULL, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);

  /* Multipart ops 2, 3, 99 error branches on req_h */
  init_desc(&d1, 3u, 8u, 0u);
  CHECK(cah_ffi_multipart_op(2, &req_h, &bad_d, "fld     ", NULL, NULL, NULL,
                             NULL, NULL, NULL,
                             &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_multipart_op(2, &req_h, &d1, "fld     ", &bad_d, "fn      ",
                             NULL, NULL, NULL, NULL,
                             &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_multipart_op(2, &req_h, &d1, "fld     ", NULL, NULL, &bad_d,
                             "ct      ", NULL, NULL,
                             &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_multipart_op(2, &req_h, &d1, "fld     ", NULL, NULL, NULL, NULL,
                             &bad_d, "bd      ",
                             &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_multipart_op(2, &req_h, &d1, "fld     ", NULL, NULL, NULL, NULL,
                             NULL, NULL, &err) == C_ABSTRACT_HTTP_SUCCESS);
  init_desc(&d2, 0u, 0u, 0u);
  CHECK(cah_ffi_multipart_op(2, &req_h, &d1, "fld     ", &d2, "", &d2, "", NULL,
                             NULL, &err) == C_ABSTRACT_HTTP_SUCCESS);
  init_desc(&d2, 0u, 4u, 1u);
  CHECK(cah_ffi_multipart_op(2, &req_h, &d1, "fld     ", &d2, "    ", &d2,
                             "    ", NULL, NULL,
                             &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_multipart_op(3, &req_h, &bad_d, "key     ", &d1, "val     ",
                             NULL, NULL, NULL, NULL,
                             &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_multipart_op(3, &req_h, &d1, "key     ", &bad_d, "val     ",
                             NULL, NULL, NULL, NULL,
                             &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_multipart_op(99, &req_h, NULL, NULL, NULL, NULL, NULL, NULL,
                             NULL, NULL, &err) != C_ABSTRACT_HTTP_SUCCESS);

  /* Stream attach error branches */
  CHECK(cah_ffi_req_attach_stream(&bad_h, 1, 0, NULL, NULL, NULL, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_req_attach_stream(&req_h, 1, -1, NULL, NULL, NULL, NULL,
                                  &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_req_attach_stream(&req_h, 1, 5, NULL, NULL, NULL, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_req_attach_stream(&req_h, 1, 1, NULL, NULL, NULL, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_req_attach_stream(&req_h, 1, 1,
                                  (void (*)(void))mock_cob_event_cb, NULL, NULL,
                                  NULL, &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_req_attach_stream(&req_h, 1, 2, NULL, NULL, NULL, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_req_attach_stream(&req_h, 1, 2, NULL, "     ", NULL, NULL,
                                  &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_req_attach_stream(&req_h, 1, 2, NULL, "MYPROG", NULL, NULL,
                                  &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_req_attach_stream(&req_h, 1, 2, NULL,
                                  "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456", NULL,
                                  NULL, &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_req_attach_stream(&req_h, 2, -1, NULL, NULL, NULL, NULL,
                                  &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_req_attach_stream(&req_h, 2, 0, NULL, NULL, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_req_attach_stream(&req_h, 2, 1,
                                  (void (*)(void))mock_cob_upload_cb, NULL,
                                  NULL, NULL, &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_req_attach_stream(&req_h, 2, 0, NULL, NULL, &bad_d, "x",
                                  &err) != C_ABSTRACT_HTTP_SUCCESS);
  init_desc(&d1, 9u, 2u, 0u);
  CHECK(cah_ffi_req_attach_stream(&req_h, 2, 0, NULL, NULL, &d1, "x", &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  init_desc(&d1, 2u, 4u, 0u);
  CHECK(cah_ffi_req_attach_stream(&req_h, 2, 0, NULL, NULL, &d1, "xy", &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_req_attach_stream(&req_h, 2, 0, NULL, NULL, &d1, "zz", &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_req_attach_stream(&req_h, 3, -1, NULL, NULL, NULL, NULL,
                                  &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_req_attach_stream(&req_h, 99, 0, NULL, NULL, NULL, NULL,
                                  &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_request_op(7, &req_h, 0, NULL, NULL, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);

  /* Send + Response error branches */
  CHECK(cah_ffi_request_op(1, &req_h, 0, NULL, NULL, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_send(&bad_h, &req_h, 0, &res_h, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_send(&cli_h, &bad_h, 0, &res_h, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  init_desc(&d1, 22u, 32u, 0u);
  CHECK(cah_ffi_request_op(3, &req_h, 0, &d1, "http://127.0.0.1:1/bad", NULL,
                           NULL, &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_send(&cli_h, &req_h, 0, &res_h, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  sprintf(url, "http://127.0.0.1:%u/ok", (unsigned int)port);
  init_desc(&d1, (uint32_t)strlen(url), sizeof(url), 0u);
  CHECK(cah_ffi_request_op(3, &req_h, 0, &d1, url, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_send(&cli_h, &req_h, 0, NULL, &err) != C_ABSTRACT_HTTP_SUCCESS);
  /* force_raw = 1 when client config has HTTP/2-only version_mask */
  {
    cah_handle_wire_t h2_cfg, h2_cli;
    CHECK(cah_ffi_config_create(&h2_cfg, &err) == C_ABSTRACT_HTTP_SUCCESS);
    v64 = 4;
    CHECK(cah_ffi_config_int_prop(&h2_cfg, 1, 11, &v64, &err) ==
          C_ABSTRACT_HTTP_SUCCESS);
    if (cah_ffi_client_create(&h2_cfg, 0, &h2_cli, &err) ==
        C_ABSTRACT_HTTP_SUCCESS) {
      CHECK(cah_ffi_send(&h2_cli, &req_h, 1, &res_h, &err) !=
            C_ABSTRACT_HTTP_SUCCESS);
      CHECK(cah_ffi_client_destroy(&h2_cli, &err) == C_ABSTRACT_HTTP_SUCCESS);
    }
    CHECK(cah_ffi_config_destroy(&h2_cfg, &err) == C_ABSTRACT_HTTP_SUCCESS);
  }
  CHECK(cah_ffi_send(&cli_h, &req_h, 0, &res_h, NULL) ==
        C_ABSTRACT_HTTP_SUCCESS);

  CHECK(cah_ffi_response_op(8, &bad_h, NULL, NULL, NULL, NULL, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_response_op(1, &bad_h, &u32, NULL, NULL, NULL, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_response_op(1, &res_h, NULL, NULL, NULL, NULL, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_response_op(2, &res_h, NULL, NULL, NULL, NULL, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  u32 = 99999u;
  init_desc(&d1, 0u, 16u, 0u);
  CHECK(cah_ffi_response_op(3, &res_h, &u32, &d1, b2, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  init_desc(&d1, 0u, 32u, 0u);
  CHECK(cah_ffi_response_op(3, &res_h, NULL, &d1, b2, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_response_op(4, &res_h, NULL, &bad_d, "X", &d1, b2, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  init_desc(&d2, 7u, 16u, 0u);
  CHECK(cah_ffi_response_op(4, &res_h, NULL, &d2, "Missing", &d1, b2, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_response_op(5, &res_h, NULL, NULL, NULL, NULL, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  u32 = 999u;
  CHECK(cah_ffi_response_op(6, &res_h, NULL, &d1, b1, &d2, b2, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_response_op(6, &res_h, &u32, &d1, b1, &d2, b2, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  u32 = 0u;
  CHECK(cah_ffi_response_op(6, &res_h, &u32, &bad_d, b1, &d2, b2, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_response_op(7, &res_h, NULL, &bad_d, "x", NULL, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_response_op(99, &res_h, NULL, NULL, NULL, NULL, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_response_op(8, &res_h, NULL, NULL, NULL, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);

  /* Multi & Future error/OOM branches */
  CHECK(cah_ffi_multi_op(1, NULL, NULL, NULL, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_multi_op(10, &bad_h, NULL, NULL, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_multi_op(2, &bad_h, &req_h, NULL, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_multi_op(1, &mul_h, NULL, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_multi_op(10, &mul_h, NULL, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_multi_op(1, &mul_h, NULL, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_multi_op(2, &mul_h, &bad_h, NULL, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_multi_op(3, &mul_h, &bad_h, NULL, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  /* Empty batch error */
  CHECK(cah_ffi_multi_op(3, &mul_h, &cli_h, NULL, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_multi_op(2, &mul_h, &req_h, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_bridge_set_alloc_fail_countdown(1) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_multi_op(3, &mul_h, &cli_h, NULL, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_bridge_set_alloc_fail_countdown(2) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_multi_op(3, &mul_h, &cli_h, NULL, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_bridge_set_alloc_fail_countdown(0) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_multi_op(10, &mul_h, NULL, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);

  /* Multi batch with unconsumed response cleaned up by op 10 */
  CHECK(cah_ffi_multi_op(1, &mul_h, NULL, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_multi_op(10, &mul_h, NULL, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_multi_op(1, &mul_h, NULL, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_multi_op(2, &mul_h, &req_h, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_multi_op(3, &mul_h, &cli_h, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  v32 = -1;
  CHECK(cah_ffi_multi_op(4, &mul_h, NULL, NULL, &fut_h, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_multi_op(4, &mul_h, NULL, &v32, &fut_h, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  v32 = 99;
  CHECK(cah_ffi_multi_op(4, &mul_h, NULL, &v32, &fut_h, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  v32 = 0;
  CHECK(cah_bridge_set_alloc_fail_countdown(1) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_multi_op(4, &mul_h, NULL, &v32, &fut_h, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_bridge_set_alloc_fail_countdown(0) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_multi_op(4, &mul_h, NULL, &v32, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_multi_op(4, &mul_h, NULL, &v32, &fut_h, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_multi_op(5, &bad_h, NULL, NULL, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_multi_op(7, &fut_h, NULL, NULL, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_multi_op(8, &fut_h, NULL, NULL, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  /* Second op 8 on already-detached response hits response == NULL branch */
  CHECK(cah_ffi_multi_op(8, &fut_h, NULL, NULL, &res_h, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_multi_op(9, &bad_h, NULL, NULL, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_multi_op(9, &fut_h, NULL, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_multi_op(-1, &mul_h, NULL, NULL, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_multi_op(99, &mul_h, NULL, NULL, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_multi_op(10, &mul_h, NULL, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  /* Failed future in batch (fw->fut->error_code != 0) */
  {
    cah_handle_wire_t bad_req_h;
    CHECK(cah_ffi_request_op(1, &bad_req_h, 0, NULL, NULL, NULL, NULL, &err) ==
          C_ABSTRACT_HTTP_SUCCESS);
    init_desc(&d1, 22u, 32u, 0u);
    CHECK(cah_ffi_request_op(3, &bad_req_h, 0, &d1, "http://127.0.0.1:1/bad",
                             NULL, NULL, &err) == C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_ffi_multi_op(1, &mul_h, NULL, NULL, NULL, &err) ==
          C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_ffi_multi_op(2, &mul_h, &bad_req_h, NULL, NULL, &err) ==
          C_ABSTRACT_HTTP_SUCCESS);
    ign_rc = cah_ffi_multi_op(3, &mul_h, &cli_h, NULL, NULL, &err);
    v32 = 0;
    CHECK(cah_ffi_multi_op(4, &mul_h, NULL, &v32, &fut_h, &err) ==
          C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_ffi_multi_op(8, &fut_h, NULL, NULL, &res_h, &err) !=
          C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_ffi_multi_op(9, &fut_h, NULL, NULL, NULL, &err) ==
          C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_ffi_multi_op(10, &mul_h, NULL, NULL, NULL, &err) ==
          C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_ffi_request_op(7, &bad_req_h, 0, NULL, NULL, NULL, NULL, &err) ==
          C_ABSTRACT_HTTP_SUCCESS);
  }
  /* Also test op 10 freeing non-detached future->response */
  CHECK(cah_ffi_multi_op(1, &mul_h, NULL, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_multi_op(10, &mul_h, NULL, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_multi_op(1, &mul_h, NULL, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_multi_op(2, &mul_h, &req_h, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_multi_op(3, &mul_h, &cli_h, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_multi_op(10, &mul_h, NULL, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);

  /* Auth & OAuth2 missing-arg / OOM / error sweep */
  CHECK(cah_ffi_oauth2_flat(1, &req_h, 0u, 0u, oa_d, oa_flat, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_oauth2_flat(1, &req_h, 0u, 128u, oa_d, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_auth_oauth2_op(1, &req_h, 0u, NULL, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_auth_oauth2_op(1, &req_h, 0u, oa_d, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_oauth2_flat(1, &bad_h, 0u, 128u, oa_d, oa_flat, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_oauth2_flat(0, &req_h, 0u, 128u, oa_d, oa_flat, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_oauth2_flat(99, &req_h, 0u, 128u, oa_d, oa_flat, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  oa_d[0] = bad_d;
  CHECK(cah_ffi_oauth2_flat(1, &req_h, 0u, 128u, oa_d, oa_flat, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_oauth2_flat(20, NULL, 0u, 128u, oa_d, oa_flat, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  init_desc(&oa_d[0], 0u, 8u, 1u);
  memset(oa_flat, ' ', 128u);
  CHECK(cah_ffi_oauth2_flat(1, &req_h, 0u, 128u, oa_d, oa_flat, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  /* Op 20 localhost_intercept: EOF error, default HTML, error query, trunc */
  {
    int32_t op_port = 0;
    CHECK(cah_mock_pick_unused_port(&op_port) == C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_mock_schedule_oauth_redirect(100000 + op_port) ==
          C_ABSTRACT_HTTP_SUCCESS);
    init_desc(&oa_d[0], 0u, 0u, 0u);
    CHECK(cah_ffi_oauth2_flat(20, NULL, (uint16_t)op_port, 128u, oa_d, oa_flat,
                              &err) != C_ABSTRACT_HTTP_SUCCESS);
    for (k_i = 0; k_i < 4; k_i++) {
      int is_err_cb = (k_i >= 2) ? 1 : 0;
      CHECK(cah_mock_pick_unused_port(&op_port) == C_ABSTRACT_HTTP_SUCCESS);
      CHECK(cah_mock_schedule_oauth_redirect(is_err_cb ? -op_port : op_port) ==
            C_ABSTRACT_HTTP_SUCCESS);
      init_desc(&oa_d[0], 0u, 0u, 0u);
      init_desc(&oa_d[1], 0u, (k_i == 0) ? 1u : 64u, 0u);
      init_desc(&oa_d[2], 0u, (k_i == 1) ? 1u : 64u, 0u);
      init_desc(&oa_d[3], 0u, (k_i == 2) ? 1u : 64u, 0u);
      init_desc(&oa_d[4], 0u, (k_i == 3) ? 1u : 64u, 0u);
      ign_rc = cah_ffi_oauth2_flat(20, NULL, (uint16_t)op_port, 128u, oa_d,
                                   oa_flat, &err);
    }
    CHECK(cah_mock_pick_unused_port(&op_port) == C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_mock_schedule_oauth_redirect(-op_port) ==
          C_ABSTRACT_HTTP_SUCCESS);
    init_desc(&oa_d[0], 0u, 0u, 0u);
    for (i = 1; i <= 4; i++) {
      init_desc(&oa_d[i], 0u, 64u, 0u);
    }
    CHECK(cah_ffi_oauth2_flat(20, NULL, (uint16_t)op_port, 128u, oa_d, oa_flat,
                              &err) == C_ABSTRACT_HTTP_SUCCESS);
  }
  for (i = 0; i < 8; i++) {
    init_desc(&oa_d[i], 0u, 128u, 1u);
    memset(oa_flat + i * 128, ' ', 128u);
  }
  /* Empty optional args & missing required args across ops */
  for (i = 1; i <= 20; i++) {
    int k;
    if (i > 3 && i < 10) {
      continue;
    }
    for (k = 0; k < 7; k++) {
      int j;
      for (j = 0; j < 8; j++) {
        init_desc(&oa_d[j], (j < k) ? 4u : 0u, (j < k) ? 128u : 0u, 0u);
        memcpy(oa_flat + j * 128, "valx", 4u);
      }
      if (i == 20) {
        continue;
      }
      ign_rc = cah_ffi_oauth2_flat(i, &req_h, 0u, 128u, oa_d, oa_flat, &err);
    }
  }
  /* Op 19 with optional args empty (trim_spaces -> s[0] == '\0') */
  for (i = 0; i < 7; i++) {
    init_desc(&oa_d[i], (i < 3) ? 4u : 0u, 128u, 1u);
    memset(oa_flat + i * 128, ' ', 128u);
    if (i < 3) {
      memcpy(oa_flat + i * 128, "http", 4u);
    }
  }
  init_desc(&oa_d[7], 0u, 128u, 1u);
  CHECK(cah_ffi_oauth2_flat(19, NULL, 0u, 128u, oa_d, oa_flat, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);

  /* WS & SSE error/async/OOM branches */
  CHECK(cah_ffi_request_op(7, &req_h, 0, NULL, NULL, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_request_op(1, &req_h, 0, NULL, NULL, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  /* WS sync_read_loop with req.url == NULL and http:// URL */
  CHECK(cah_ffi_ws_op(1, &ws_h, &cli_h, &req_h, 1, NULL, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  ign_rc = cah_ffi_ws_op(3, &ws_h, &cli_h, &req_h, 1, NULL, NULL, NULL, &err);
  init_desc(&d1, 21u, 32u, 0u);
  CHECK(cah_ffi_request_op(3, &req_h, 0, &d1, "http://127.0.0.1:1/ws", NULL,
                           NULL, &err) == C_ABSTRACT_HTTP_SUCCESS);
  ign_rc = cah_ffi_ws_op(3, &ws_h, &cli_h, &req_h, 1, NULL, NULL, NULL, &err);
  CHECK(cah_ffi_ws_op(10, &ws_h, NULL, NULL, 0, NULL, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  sprintf(url, "ws://127.0.0.1:%u/ws", (unsigned int)port);
  init_desc(&d1, (uint32_t)strlen(url), sizeof(url), 0u);
  CHECK(cah_ffi_request_op(3, &req_h, 0, &d1, url, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_bridge_set_alloc_fail_countdown(1) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_ws_op(1, &ws_h, &cli_h, &req_h, 1, NULL, NULL, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_bridge_set_alloc_fail_countdown(0) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_ws_op(1, &ws_h, &cli_h, &bad_h, 1, NULL, NULL, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_ws_op(1, NULL, &cli_h, &req_h, 1, NULL, NULL, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_ws_op(1, &ws_h, &cli_h, &req_h, 1, &bad_d, "x", NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_ws_op(10, &bad_h, NULL, NULL, 0, NULL, NULL, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_ws_op(2, &bad_h, NULL, NULL, 0, NULL, NULL, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  init_desc(&d1, 0u, 8u, 1u);
  CHECK(cah_ffi_ws_op(1, &ws_h, &cli_h, &req_h, 1, &d1, "        ", NULL,
                      &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_ws_op(3, &ws_h, &bad_h, &req_h, 0, NULL, NULL, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  /* Op 5 when cli->loop == NULL on fresh client, then op 4 when loop != NULL */
  {
    cah_handle_wire_t ws_cli2, req_h2, ws_h2;
    CHECK(cah_ffi_client_create(NULL, 1, &ws_cli2, &err) ==
          C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_ffi_request_op(1, &req_h2, 0, NULL, NULL, NULL, NULL, &err) ==
          C_ABSTRACT_HTTP_SUCCESS);
    init_desc(&d1, 19u, 32u, 0u);
    CHECK(cah_ffi_request_op(3, &req_h2, 0, &d1, "ws://127.0.0.1:1/ws", NULL,
                             NULL, &err) == C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_ffi_ws_op(1, &ws_h2, &ws_cli2, &req_h2, 1, NULL, NULL, NULL,
                        &err) == C_ABSTRACT_HTTP_SUCCESS);
    ign_rc =
        cah_ffi_ws_op(5, &ws_h2, &ws_cli2, &req_h2, 0, NULL, NULL, NULL, &err);
    ign_rc =
        cah_ffi_ws_op(5, &ws_h2, &ws_cli2, &req_h2, 0, NULL, NULL, NULL, &err);
    ign_rc =
        cah_ffi_ws_op(4, &ws_h2, &ws_cli2, &req_h2, 0, NULL, NULL, NULL, &err);
    CHECK(cah_ffi_ws_op(10, &ws_h2, NULL, NULL, 0, NULL, NULL, NULL, &err) ==
          C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_ffi_request_op(7, &req_h2, 0, NULL, NULL, NULL, NULL, &err) ==
          C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_ffi_client_destroy(&ws_cli2, &err) == C_ABSTRACT_HTTP_SUCCESS);
  }
  /* Op 5 async_register on live /ws */
  CHECK(cah_ffi_ws_op(5, &ws_h, &cli_h, &req_h, 0, NULL, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_ws_op(6, &ws_h, NULL, NULL,
                      (int32_t)C_ABSTRACT_HTTP_WS_OPCODE_PING, NULL, NULL, NULL,
                      &err) == C_ABSTRACT_HTTP_SUCCESS);
  init_desc(&d1, 0u, 4u, 0u);
  ign_rc = cah_ffi_ws_op(6, &ws_h, NULL, NULL,
                         (int32_t)C_ABSTRACT_HTTP_WS_OPCODE_TEXT, &d1, "", NULL,
                         &err);
  CHECK(cah_ffi_ws_op(6, &ws_h, NULL, NULL, 1, &bad_d, "x", NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  init_desc(&d1, 1u, 4u, 0u);
  CHECK(cah_ffi_ws_op(6, &ws_h, NULL, NULL,
                      (int32_t)C_ABSTRACT_HTTP_WS_OPCODE_TEXT, &d1, "\xFF",
                      NULL, &err) != C_ABSTRACT_HTTP_SUCCESS);
  init_desc(&d1, 9u, 2u, 0u);
  CHECK(cah_ffi_ws_op(6, &ws_h, NULL, NULL, 2, &d1, "ab", NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_ws_op(99, &ws_h, NULL, NULL, 0, NULL, NULL, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  ign_rc = cah_ffi_ws_op(9, &ws_h, NULL, NULL, 1000, NULL, NULL, NULL, &err);
  /* wss:// URL branch in op 3 (fails handshake cleanly without TLS hooks) */
  init_desc(&d1, 20u, 32u, 0u);
  CHECK(cah_ffi_request_op(3, &req_h, 0, &d1, "wss://127.0.0.1:1/ws", NULL,
                           NULL, &err) == C_ABSTRACT_HTTP_SUCCESS);
  ign_rc = cah_ffi_ws_op(3, &ws_h, &cli_h, &req_h, 1, NULL, NULL, NULL, &err);
  CHECK(cah_ffi_ws_op(10, &ws_h, NULL, NULL, 0, NULL, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);

  CHECK(cah_bridge_set_alloc_fail_countdown(1) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_sse_op(1, &sse_h, &cli_h, &req_h, 0, NULL, NULL, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_bridge_set_alloc_fail_countdown(0) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_sse_op(1, &sse_h, &cli_h, &bad_h, 0, NULL, NULL, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_sse_op(1, NULL, &cli_h, &req_h, 0, NULL, NULL, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_sse_op(1, &sse_h, &cli_h, &req_h, 0, &bad_d, "x", NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_sse_op(5, &bad_h, NULL, NULL, 0, NULL, NULL, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_sse_op(2, &bad_h, &cli_h, &req_h, 0, NULL, NULL, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  init_desc(&d1, 0u, 8u, 1u);
  CHECK(cah_ffi_sse_op(1, &sse_h, &cli_h, &req_h, 0, &d1, "        ", NULL,
                       &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_sse_op(2, &sse_h, &bad_h, &req_h, 0, NULL, NULL, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  sprintf(url, "http://127.0.0.1:%u/sse", (unsigned int)port);
  init_desc(&d1, (uint32_t)strlen(url), sizeof(url), 0u);
  CHECK(cah_ffi_request_op(3, &req_h, 0, &d1, url, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  ign_rc = cah_ffi_sse_op(3, &sse_h, &cli_h, &req_h, 0, NULL, NULL, NULL, &err);
  ign_rc = cah_ffi_sse_op(3, &sse_h, &cli_h, &req_h, 1, NULL, NULL, NULL, &err);
  CHECK(cah_ffi_sse_op(99, &sse_h, NULL, NULL, 0, NULL, NULL, NULL, &err) !=
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_sse_op(5, &sse_h, NULL, NULL, 0, NULL, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);

  /* Modality error & FD/Timer/IPC/CMP branches */
  CHECK(cah_ffi_modality_op(1, 12, NULL, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_bridge_set_alloc_fail_countdown(1) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(1, 1, &loop_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_bridge_set_alloc_fail_countdown(0) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(1, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(1, 2, &loop_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(1, 13, &loop_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  v32 = 999;
  CHECK(cah_ffi_modality_op(1, 2, &loop_h, NULL, NULL, NULL, &v32, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  v32 = 0;
  CHECK(cah_ffi_modality_op(1, 2, &loop_h, NULL, NULL, NULL, &v32, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(1, 3, &loop_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(1, 7, &loop_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(1, 7, &loop_h, NULL, NULL, NULL, &v32, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(1, 8, &loop_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(1, 8, &loop_h, NULL, NULL, NULL, &v32, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(1, 9, &loop_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(1, 10, &loop_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(1, 10, &loop_h, NULL, NULL, &v64, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(1, 11, &loop_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(1, 99, &loop_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  /* Register stdin/pipe fd on loop (ops 7, 8, 9) */
  v32 = 0;
  v64 = 1;
  ign_rc = cah_ffi_modality_op(1, 7, &loop_h, NULL, NULL, &v64, &v32, NULL,
                               NULL, &err);
  ign_rc = cah_ffi_modality_op(1, 8, &loop_h, NULL, NULL, &v64, &v32, NULL,
                               NULL, &err);
  ign_rc = cah_ffi_modality_op(1, 9, &loop_h, NULL, NULL, &v64, &v32, NULL,
                               NULL, &err);
  CHECK(cah_ffi_modality_op(1, 13, &bad_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(1, 3, &bad_h, NULL, NULL, NULL, &v32, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(1, 13, &loop_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);

  CHECK(cah_ffi_modality_op(2, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(2, 2, &bad_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(2, 3, &bad_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(2, 4, &bad_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(2, 5, NULL, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(2, 5, &cnd_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(2, 6, &cnd_h, &bad_h, NULL, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(2, 9, &cnd_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(2, 6, &bad_h, &bad_h, NULL, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(2, 7, &bad_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(2, 8, &bad_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(2, 9, &bad_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_bridge_set_alloc_fail_countdown(1) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(2, 10, &pol_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_bridge_set_alloc_fail_countdown(0) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(2, 10, NULL, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(2, 11, &bad_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(2, 12, &bad_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(2, 13, &bad_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  v32 = 0;
  CHECK(cah_ffi_modality_op(2, 10, &pol_h, NULL, NULL, NULL, &v32, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(2, 12, &pol_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(2, 13, &pol_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_bridge_set_alloc_fail_countdown(1) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(2, 14, &tls_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_bridge_set_alloc_fail_countdown(0) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(2, 14, NULL, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(2, 15, &bad_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(2, 15, &bad_h, NULL, NULL, &v64, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(2, 16, &bad_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(2, 16, &bad_h, NULL, NULL, &v64, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(2, 17, &bad_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(2, 99, &bad_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  /* TLS get before set (got == NULL -> 0) */
  CHECK(cah_ffi_modality_op(2, 14, &tls_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(2, 16, &tls_h, NULL, NULL, &v64, NULL, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS &&
        v64 == 0);
  CHECK(cah_ffi_modality_op(2, 17, &tls_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);

  CHECK(cah_bridge_set_alloc_fail_countdown(1) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(3, 1, &cor_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_bridge_set_alloc_fail_countdown(0) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(3, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  ign_rc =
      cah_ffi_modality_op(3, 3, NULL, NULL, NULL, NULL, NULL, NULL, NULL, &err);
  CHECK(cah_ffi_modality_op(3, 5, &bad_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(3, 2, &bad_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  v64 = 0;
  CHECK(cah_ffi_modality_op(3, 1, &cor_h, NULL, NULL, &v64, NULL, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(3, 4, &cor_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(3, 99, &cor_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(3, 5, &cor_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);

  CHECK(cah_ffi_modality_op(4, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(4, 2, &bad_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(4, 3, &bad_h, &act_h, NULL, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(4, 4, &bad_h, &act_h, NULL, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(4, 5, &bad_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(4, 6, &bad_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(4, 7, &bad_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(4, 1, &bus_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(4, 3, &bus_h, &act_h, NULL, NULL, NULL, &bad_d, "a",
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  init_desc(&d1, 2u, 4u, 0u);
  CHECK(cah_bridge_set_alloc_fail_countdown(2) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(4, 3, &bus_h, &act_h, NULL, NULL, NULL, &d1, "ac",
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_bridge_set_alloc_fail_countdown(0) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(4, 3, &bus_h, NULL, NULL, NULL, NULL, &d1, "ac",
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(4, 3, &bus_h, &act_h, NULL, NULL, NULL, &d1, "ac",
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(4, 4, &bus_h, &bad_h, NULL, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(4, 4, &bus_h, &act_h, NULL, NULL, NULL, &bad_d, "x",
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  /* Send NULL payload + cap==0 + realloc OOM + growable payload retention */
  init_desc(&d2, 0u, 0u, 0u);
  CHECK(cah_ffi_modality_op(4, 4, &bus_h, &act_h, NULL, NULL, NULL, &d2, "",
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(4, 4, &bus_h, &act_h, NULL, NULL, NULL, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_bridge_set_alloc_fail_countdown(2) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(4, 4, &bus_h, &act_h, NULL, NULL, NULL, &d1, "m0",
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_bridge_set_alloc_fail_countdown(0) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(4, 4, &bus_h, &act_h, NULL, NULL, NULL, &d1, "m1",
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(4, 4, &bus_h, &act_h, NULL, NULL, NULL, &d1, "m2",
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(4, 2, &bus_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(4, 99, &bus_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(4, 6, &act_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(4, 7, &bus_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);

  /* Group 5 & 6 error branches */
  CHECK(cah_bridge_set_alloc_fail_countdown(1) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(5, 1, &pip_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_bridge_set_alloc_fail_countdown(0) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(5, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(5, 2, &bad_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(5, 3, &bad_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(5, 4, &bad_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(5, 5, &bad_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(5, 6, &bad_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(5, 7, &bad_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(5, 8, &res_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(5, 8, &res_h, NULL, NULL, NULL, NULL, &bad_d, "x",
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(5, 10, &bad_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(5, 1, &pip_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(5, 3, &pip_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(5, 3, &pip_h, NULL, NULL, NULL, NULL, &bad_d, "x",
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  init_desc(&d1, 9u, 2u, 0u);
  CHECK(cah_ffi_modality_op(5, 3, &pip_h, NULL, NULL, NULL, NULL, &d1, "x",
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  /* Frame OOM on ipc_write */
  init_desc(&d1, 2u, 4u, 0u);
  CHECK(cah_bridge_set_alloc_fail_countdown(2) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(5, 3, &pip_h, NULL, NULL, NULL, NULL, &d1, "hi",
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_bridge_set_alloc_fail_countdown(0) == C_ABSTRACT_HTTP_SUCCESS);
  /* Zero-length IPC message write & read */
  init_desc(&d1, 0u, 4u, 0u);
  CHECK(cah_ffi_modality_op(5, 3, &pip_h, NULL, NULL, NULL, NULL, &d1, "",
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  init_desc(&d2, 0u, 8u, 0u);
  CHECK(cah_ffi_modality_op(5, 4, &pip_h, NULL, NULL, NULL, NULL, &d2, b2,
                            &err) == C_ABSTRACT_HTTP_SUCCESS &&
        d2.len == 0u);
  /* OOM & EOF branches on ipc_read (op 4) */
  init_desc(&d1, 3u, 4u, 0u);
  CHECK(cah_ffi_modality_op(5, 3, &pip_h, NULL, NULL, NULL, NULL, &d1, "abc",
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_bridge_set_alloc_fail_countdown(1) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(5, 4, &pip_h, NULL, NULL, NULL, NULL, &d2, b2,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_bridge_set_alloc_fail_countdown(0) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(5, 2, &pip_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  /* Truncated pipe body + empty closed pipe on ipc_read */
  CHECK(cah_ffi_modality_op(5, 1, &pip_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  if (cah_registry_resolve(&pip_h, CAH_KIND_PIPE, &obj, &err) ==
      C_ABSTRACT_HTTP_SUCCESS) {
    struct AbstractHttpIpcPipe *pp = (struct AbstractHttpIpcPipe *)obj;
    uint32_t fake_len = 8u;
    ign_rc =
        abstract_http_ipc_write(pp->write_handle, &fake_len, sizeof(fake_len));
#ifdef _WIN32
    (void)CloseHandle((HANDLE)pp->write_handle);
#else
    (void)close((int)(intptr_t)pp->write_handle);
#endif
    pp->write_handle = NULL;
    CHECK(cah_ffi_modality_op(5, 4, &pip_h, NULL, NULL, NULL, NULL, &d2, b2,
                              &err) != C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_ffi_modality_op(5, 4, &pip_h, NULL, NULL, NULL, NULL, &d2, b2,
                              &err) != C_ABSTRACT_HTTP_SUCCESS);
  }
  CHECK(cah_ffi_modality_op(5, 2, &pip_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);

  CHECK(cah_ffi_modality_op(5, 6, &req_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(5, 6, &req_h, NULL, NULL, NULL, NULL, &bad_d, "x",
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  init_desc(&d1, 9u, 2u, 0u);
  CHECK(cah_ffi_modality_op(5, 6, &req_h, NULL, NULL, NULL, NULL, &d1, "x",
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(5, 8, &res_h, NULL, NULL, NULL, NULL, &d1, "x",
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  init_desc(&d1, 2u, 4u, 0u);
  CHECK(cah_bridge_set_alloc_fail_countdown(2) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(5, 8, &res_h, NULL, NULL, NULL, NULL, &d1, "no",
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_bridge_set_alloc_fail_countdown(0) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(5, 8, &res_h, NULL, NULL, NULL, NULL, &d1, "no",
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  /* Valid serialized response into NULL out_hdl triggers L3276 rollback */
  {
    cah_handle_wire_t tmp_req, tmp_res;
    CHECK(cah_ffi_request_op(1, &tmp_req, 0, NULL, NULL, NULL, NULL, &err) ==
          C_ABSTRACT_HTTP_SUCCESS);
    sprintf(url, "http://127.0.0.1:%u/ok", (unsigned int)port);
    init_desc(&d1, (uint32_t)strlen(url), sizeof(url), 0u);
    CHECK(cah_ffi_request_op(3, &tmp_req, 0, &d1, url, NULL, NULL, &err) ==
          C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_ffi_send(&cli_h, &tmp_req, 0, &tmp_res, &err) ==
          C_ABSTRACT_HTTP_SUCCESS);
    init_desc(&d2, 0u, sizeof(b2), 0u);
    CHECK(cah_ffi_modality_op(5, 7, &tmp_res, NULL, NULL, NULL, NULL, &d2, b2,
                              &err) == C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_ffi_modality_op(5, 8, NULL, NULL, NULL, NULL, NULL, &d2, b2,
                              &err) != C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_ffi_response_op(8, &tmp_res, NULL, NULL, NULL, NULL, NULL,
                              &err) == C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_ffi_request_op(7, &tmp_req, 0, NULL, NULL, NULL, NULL, &err) ==
          C_ABSTRACT_HTTP_SUCCESS);
  }
  /* Process spawn (5, 9) NULL handles, OOMs, and wait with NULL io_i32 */
  CHECK(cah_ffi_modality_op(5, 9, NULL, &mtx_h, &cnd_h, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(5, 9, &pip_h, NULL, &cnd_h, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(5, 9, &pip_h, &mtx_h, NULL, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_bridge_set_alloc_fail_countdown(1) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(5, 9, &pip_h, &mtx_h, &cnd_h, NULL, NULL, NULL,
                            NULL, &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_bridge_set_alloc_fail_countdown(2) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(5, 9, &pip_h, &mtx_h, &cnd_h, NULL, NULL, NULL,
                            NULL, &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_bridge_set_alloc_fail_countdown(0) == C_ABSTRACT_HTTP_SUCCESS);
  {
    cah_handle_wire_t pr_h, p2c_h, c2p_h;
    CHECK(cah_ffi_modality_op(5, 9, &pr_h, &p2c_h, &c2p_h, NULL, NULL, NULL,
                              NULL, &err) == C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_ffi_modality_op(5, 2, &p2c_h, NULL, NULL, NULL, NULL, NULL, NULL,
                              &err) == C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_ffi_modality_op(5, 2, &c2p_h, NULL, NULL, NULL, NULL, NULL, NULL,
                              &err) == C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_ffi_modality_op(5, 10, &pr_h, NULL, NULL, NULL, NULL, NULL, NULL,
                              &err) == C_ABSTRACT_HTTP_SUCCESS);
  }
  CHECK(cah_ffi_modality_op(5, 99, &req_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);

  CHECK(cah_ffi_modality_op(6, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(6, 1, NULL, NULL, NULL, NULL, &v32, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(6, 2, &bad_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(6, 2, &cfg_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  v64 = 0;
  CHECK(cah_ffi_modality_op(6, 2, &cfg_h, NULL, NULL, &v64, NULL, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  v64 = 1;
  CHECK(cah_ffi_modality_op(6, 2, &cfg_h, NULL, NULL, &v64, NULL, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(6, 3, &cmp_h, &bad_h, NULL, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_bridge_set_alloc_fail_countdown(1) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(6, 3, &cmp_h, &req_h, NULL, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_bridge_set_alloc_fail_countdown(0) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(6, 3, NULL, &req_h, NULL, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(6, 3, &cmp_h, &req_h, NULL, NULL, NULL, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(6, 4, &bad_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);
  {
    cah_handle_wire_t zero_h;
    memset(&zero_h, 0, sizeof(zero_h));
    CHECK(cah_ffi_modality_op(6, 4, &cmp_h, &zero_h, NULL, NULL, NULL, NULL,
                              NULL, &err) == C_ABSTRACT_HTTP_SUCCESS);
  }
  CHECK(cah_ffi_modality_op(6, 3, &cmp_h, &req_h, NULL, NULL, NULL, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(6, 4, &cmp_h, &bad_h, NULL, NULL, NULL, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(6, 3, &cmp_h, &req_h, NULL, NULL, NULL, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(6, 4, &cmp_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_modality_op(6, 99, &cfg_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) != C_ABSTRACT_HTTP_SUCCESS);

  /* OOM countdown sweep across remaining allocations (destroy any succeeded) */
  for (cd = 1; cd <= 2; cd++) {
    cah_handle_wire_t tmp_req_h;
    cah_handle_wire_t pr_h, p2c_h, c2p_h;

    CHECK(cah_bridge_set_alloc_fail_countdown(cd) == C_ABSTRACT_HTTP_SUCCESS);
    if (cah_ffi_headers_op(1, &hdr_h, NULL, NULL, NULL, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS) {
      CHECK(cah_bridge_set_alloc_fail_countdown(0) == C_ABSTRACT_HTTP_SUCCESS);
      ign_rc =
          cah_ffi_headers_op(7, &hdr_h, NULL, NULL, NULL, NULL, NULL, &err);
    }
    CHECK(cah_bridge_set_alloc_fail_countdown(cd) == C_ABSTRACT_HTTP_SUCCESS);
    if (cah_ffi_cookie_jar_op(1, &jar_h, NULL, NULL, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS) {
      CHECK(cah_bridge_set_alloc_fail_countdown(0) == C_ABSTRACT_HTTP_SUCCESS);
      ign_rc = cah_ffi_cookie_jar_op(6, &jar_h, NULL, NULL, NULL, NULL, &err);
    }
    CHECK(cah_bridge_set_alloc_fail_countdown(cd) == C_ABSTRACT_HTTP_SUCCESS);
    if (cah_ffi_multipart_op(1, &prt_h, NULL, NULL, NULL, NULL, NULL, NULL,
                             NULL, NULL, &err) == C_ABSTRACT_HTTP_SUCCESS) {
      CHECK(cah_bridge_set_alloc_fail_countdown(0) == C_ABSTRACT_HTTP_SUCCESS);
      ign_rc = cah_ffi_multipart_op(5, &prt_h, NULL, NULL, NULL, NULL, NULL,
                                    NULL, NULL, NULL, &err);
    }
    CHECK(cah_bridge_set_alloc_fail_countdown(cd) == C_ABSTRACT_HTTP_SUCCESS);
    if (cah_ffi_request_op(1, &tmp_req_h, 0, NULL, NULL, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS) {
      CHECK(cah_bridge_set_alloc_fail_countdown(0) == C_ABSTRACT_HTTP_SUCCESS);
      ign_rc =
          cah_ffi_request_op(7, &tmp_req_h, 0, NULL, NULL, NULL, NULL, &err);
    }
    CHECK(cah_bridge_set_alloc_fail_countdown(cd) == C_ABSTRACT_HTTP_SUCCESS);
    if (cah_ffi_multi_op(1, &mul_h, NULL, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS) {
      CHECK(cah_bridge_set_alloc_fail_countdown(0) == C_ABSTRACT_HTTP_SUCCESS);
      ign_rc = cah_ffi_multi_op(10, &mul_h, NULL, NULL, NULL, &err);
    }
    CHECK(cah_bridge_set_alloc_fail_countdown(cd) == C_ABSTRACT_HTTP_SUCCESS);
    if (cah_ffi_ws_op(1, &ws_h, &cli_h, &req_h, 1, NULL, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS) {
      CHECK(cah_bridge_set_alloc_fail_countdown(0) == C_ABSTRACT_HTTP_SUCCESS);
      ign_rc = cah_ffi_ws_op(10, &ws_h, NULL, NULL, 0, NULL, NULL, NULL, &err);
    }
    CHECK(cah_bridge_set_alloc_fail_countdown(cd) == C_ABSTRACT_HTTP_SUCCESS);
    if (cah_ffi_sse_op(1, &sse_h, &cli_h, &req_h, 0, NULL, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS) {
      CHECK(cah_bridge_set_alloc_fail_countdown(0) == C_ABSTRACT_HTTP_SUCCESS);
      ign_rc = cah_ffi_sse_op(5, &sse_h, NULL, NULL, 0, NULL, NULL, NULL, &err);
    }
    CHECK(cah_bridge_set_alloc_fail_countdown(cd) == C_ABSTRACT_HTTP_SUCCESS);
    if (cah_ffi_modality_op(1, 1, &loop_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS) {
      CHECK(cah_bridge_set_alloc_fail_countdown(0) == C_ABSTRACT_HTTP_SUCCESS);
      ign_rc = cah_ffi_modality_op(1, 13, &loop_h, NULL, NULL, NULL, NULL, NULL,
                                   NULL, &err);
    }
    CHECK(cah_bridge_set_alloc_fail_countdown(cd) == C_ABSTRACT_HTTP_SUCCESS);
    if (cah_ffi_modality_op(2, 10, &pol_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS) {
      CHECK(cah_bridge_set_alloc_fail_countdown(0) == C_ABSTRACT_HTTP_SUCCESS);
      ign_rc = cah_ffi_modality_op(2, 13, &pol_h, NULL, NULL, NULL, NULL, NULL,
                                   NULL, &err);
    }
    CHECK(cah_bridge_set_alloc_fail_countdown(cd) == C_ABSTRACT_HTTP_SUCCESS);
    if (cah_ffi_modality_op(2, 14, &tls_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS) {
      CHECK(cah_bridge_set_alloc_fail_countdown(0) == C_ABSTRACT_HTTP_SUCCESS);
      ign_rc = cah_ffi_modality_op(2, 17, &tls_h, NULL, NULL, NULL, NULL, NULL,
                                   NULL, &err);
    }
    CHECK(cah_bridge_set_alloc_fail_countdown(cd) == C_ABSTRACT_HTTP_SUCCESS);
    if (cah_ffi_modality_op(3, 1, &cor_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS) {
      CHECK(cah_bridge_set_alloc_fail_countdown(0) == C_ABSTRACT_HTTP_SUCCESS);
      ign_rc = cah_ffi_modality_op(3, 5, &cor_h, NULL, NULL, NULL, NULL, NULL,
                                   NULL, &err);
    }
    CHECK(cah_bridge_set_alloc_fail_countdown(cd) == C_ABSTRACT_HTTP_SUCCESS);
    if (cah_ffi_modality_op(5, 1, &pip_h, NULL, NULL, NULL, NULL, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS) {
      CHECK(cah_bridge_set_alloc_fail_countdown(0) == C_ABSTRACT_HTTP_SUCCESS);
      ign_rc = cah_ffi_modality_op(5, 2, &pip_h, NULL, NULL, NULL, NULL, NULL,
                                   NULL, &err);
    }
    CHECK(cah_bridge_set_alloc_fail_countdown(cd) == C_ABSTRACT_HTTP_SUCCESS);
    if (cah_ffi_modality_op(5, 9, &pr_h, &p2c_h, &c2p_h, NULL, NULL, NULL, NULL,
                            &err) == C_ABSTRACT_HTTP_SUCCESS) {
      CHECK(cah_bridge_set_alloc_fail_countdown(0) == C_ABSTRACT_HTTP_SUCCESS);
      ign_rc = cah_ffi_modality_op(5, 2, &p2c_h, NULL, NULL, NULL, NULL, NULL,
                                   NULL, &err);
      ign_rc = cah_ffi_modality_op(5, 2, &c2p_h, NULL, NULL, NULL, NULL, NULL,
                                   NULL, &err);
      ign_rc = cah_ffi_modality_op(5, 10, &pr_h, NULL, NULL, NULL, NULL, NULL,
                                   NULL, &err);
    }
    CHECK(cah_bridge_set_alloc_fail_countdown(0) == C_ABSTRACT_HTTP_SUCCESS);
  }
  CHECK(cah_ffi_request_op(7, &req_h, 0, NULL, NULL, NULL, NULL, &err) ==
        C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_client_destroy(&cli_h, &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_config_destroy(&cfg_h, &err) == C_ABSTRACT_HTTP_SUCCESS);
  CHECK(cah_ffi_global_cleanup(&err) == C_ABSTRACT_HTTP_SUCCESS);

  /* 5. Era-I cah_comm60_exec error & OOM sweep */
  for (cd = 1; cd <= 8; cd++) {
    cah_comm60_area_t comm;
    memset(&comm, 0, sizeof(comm));
    memcpy(comm.magic, "CAHCOM60", 8);
    CHECK(cah_bridge_set_alloc_fail_countdown(cd) == C_ABSTRACT_HTTP_SUCCESS);
    comm.opcode = 1;
    ign_rc = cah_comm60_exec(&comm);
    CHECK(cah_bridge_set_alloc_fail_countdown(0) == C_ABSTRACT_HTTP_SUCCESS);
    comm.opcode = 8;
    ign_rc = cah_comm60_exec(&comm);
  }
  (void)ign_rc;
  {
    cah_comm60_area_t comm;
    memset(&comm, 0, sizeof(comm));
    memcpy(comm.magic, "CAHCOM60", 8);
    comm.opcode = 1;
    CHECK(cah_comm60_exec(&comm) == C_ABSTRACT_HTTP_SUCCESS);
    /* Temp-req send (req_slot == 0, body_len == 0) + invalid method */
    comm.opcode = 4;
    comm.method_code = 99;
    CHECK(cah_comm60_exec(&comm) != C_ABSTRACT_HTTP_SUCCESS);
    comm.method_code = 0;
    sprintf(url, "http://127.0.0.1:%u/ok", (unsigned int)port);
    memset(comm.url, ' ', sizeof(comm.url));
    memcpy(comm.url, url, strlen(url));
    comm.body_len = 0u;
    CHECK(cah_comm60_exec(&comm) == C_ABSTRACT_HTTP_SUCCESS);
    /* OOM on opcode 2, 4, 5, 6, 7 */
    CHECK(cah_bridge_set_alloc_fail_countdown(1) == C_ABSTRACT_HTTP_SUCCESS);
    comm.opcode = 2;
    CHECK(cah_comm60_exec(&comm) != C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_bridge_set_alloc_fail_countdown(1) == C_ABSTRACT_HTTP_SUCCESS);
    comm.opcode = 4;
    CHECK(cah_comm60_exec(&comm) != C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_bridge_set_alloc_fail_countdown(1) == C_ABSTRACT_HTTP_SUCCESS);
    comm.opcode = 5;
    CHECK(cah_comm60_exec(&comm) != C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_bridge_set_alloc_fail_countdown(1) == C_ABSTRACT_HTTP_SUCCESS);
    comm.opcode = 6;
    CHECK(cah_comm60_exec(&comm) != C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_bridge_set_alloc_fail_countdown(1) == C_ABSTRACT_HTTP_SUCCESS);
    comm.opcode = 7;
    CHECK(cah_comm60_exec(&comm) != C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_bridge_set_alloc_fail_countdown(0) == C_ABSTRACT_HTTP_SUCCESS);

    /* Opcode 5 oauth2 missing required URL (L271 false) */
    comm.opcode = 5;
    memset(comm.url, ' ', sizeof(comm.url));
    comm.url_len = 9999u;
    CHECK(cah_comm60_exec(&comm) != C_ABSTRACT_HTTP_SUCCESS);
    comm.url_len = 0u;

    /* Opcode 6 WS: url_len > cap (L296), ws_init OOM (L302/310), connref
       (L314), body_len == 0 /ws-push (L302), /ws-big trunc (L320) */
    comm.opcode = 6;
    comm.url_len = 9999u;
    CHECK(cah_comm60_exec(&comm) != C_ABSTRACT_HTTP_SUCCESS);
    comm.url_len = 0u;
    sprintf(url, "ws://127.0.0.1:%u/ws-push", (unsigned int)port);
    memset(comm.url, ' ', sizeof(comm.url));
    memcpy(comm.url, url, strlen(url));
    comm.body_len = 0u;
    CHECK(cah_bridge_set_alloc_fail_countdown(3) == C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_comm60_exec(&comm) != C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_bridge_set_alloc_fail_countdown(0) == C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_comm60_exec(&comm) == C_ABSTRACT_HTTP_SUCCESS);
    memset(comm.url, ' ', sizeof(comm.url));
    memcpy(comm.url, "ws://127.0.0.1:1/ws", 19u);
    CHECK(cah_comm60_exec(&comm) != C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_cb_queue_init(256u) == C_ABSTRACT_HTTP_SUCCESS);
    comm.body_len = 0u;
    sprintf(url, "ws://127.0.0.1:%u/ws-big", (unsigned int)port);
    memset(comm.url, ' ', sizeof(comm.url));
    memcpy(comm.url, url, strlen(url));
    CHECK(cah_comm60_exec(&comm) != C_ABSTRACT_HTTP_SUCCESS);

    /* Opcode 7 SSE: url_len > cap (L349), sse_init OOM (L355), connref (L359),
       /sse-big trunc (L365) */
    CHECK(cah_cb_queue_init(256u) == C_ABSTRACT_HTTP_SUCCESS);
    comm.opcode = 7;
    comm.url_len = 9999u;
    CHECK(cah_comm60_exec(&comm) != C_ABSTRACT_HTTP_SUCCESS);
    comm.url_len = 0u;
    sprintf(url, "http://127.0.0.1:%u/sse", (unsigned int)port);
    memset(comm.url, ' ', sizeof(comm.url));
    memcpy(comm.url, url, strlen(url));
    CHECK(cah_bridge_set_alloc_fail_countdown(3) == C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_comm60_exec(&comm) != C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_bridge_set_alloc_fail_countdown(0) == C_ABSTRACT_HTTP_SUCCESS);
    memset(comm.url, ' ', sizeof(comm.url));
    memcpy(comm.url, "http://127.0.0.1:1/sse", 22u);
    CHECK(cah_comm60_exec(&comm) != C_ABSTRACT_HTTP_SUCCESS);
    CHECK(cah_cb_queue_init(256u) == C_ABSTRACT_HTTP_SUCCESS);
    sprintf(url, "http://127.0.0.1:%u/sse-big", (unsigned int)port);
    memset(comm.url, ' ', sizeof(comm.url));
    memcpy(comm.url, url, strlen(url));
    CHECK(cah_comm60_exec(&comm) != C_ABSTRACT_HTTP_SUCCESS);

    /* Close with active req_slot */
    comm.opcode = 2;
    CHECK(cah_comm60_exec(&comm) == C_ABSTRACT_HTTP_SUCCESS);
    comm.opcode = 8;
    CHECK(cah_comm60_exec(&comm) == C_ABSTRACT_HTTP_SUCCESS);
  }
}

static void test_tool_io_engine(void) {
  cah_doc_stats_t ds;
  cah_type_stats_t ts;
  cah_lint_stats_t ls;
  const char *bad_doc = "       IDENTIFICATION DIVISION.\n"
                        "       PROGRAM-ID. BADDOC.\n"
                        "       DATA DIVISION.\n"
                        "       WORKING-STORAGE SECTION.\n"
                        "       01  X PIC X(4).\n"
                        "           05  Y PIC X(4).\n"
                        "       PROCEDURE DIVISION USING X.\n"
                        "       P1.\n"
                        "           STOP RUN.\n"
                        "       END PROGRAM BADDOC.\n";
  const char *bad_type = "       01  BAD-HDL.\n"
                         "           05  PTR USAGE POINTER.\n"
                         "       IDENTIFICATION DIVISION.\n"
                         "       PROGRAM-ID. BADSDK.\n"
                         "       PROCEDURE DIVISION.\n"
                         "           GOBACK RETURNING 1.\n"
                         "       END PROGRAM BADSDK.\n";

  CHECK(cah_tool_set_quiet(1) == CAH_TOOL_OK);
  CHECK(cah_tool_check_doc_buf(NULL, 0u, bad_doc, 10u, &ds) ==
        CAH_TOOL_ERR_INVAL);
  memset(&ds, 0, sizeof(ds));
  CHECK(cah_tool_check_doc_buf("src/bad.cbl", 11u, bad_doc,
                               (unsigned int)strlen(bad_doc),
                               &ds) == CAH_TOOL_ERR_VIOLATION);

  memset(&ts, 0, sizeof(ts));
  CHECK(cah_tool_check_type_buf("include/bad.cpy", 15u, bad_type,
                                (unsigned int)strlen(bad_type),
                                &ts) == CAH_TOOL_ERR_VIOLATION);
  CHECK(cah_tool_check_type_buf("src/bad.cbl", 11u, bad_type,
                                (unsigned int)strlen(bad_type),
                                &ts) == CAH_TOOL_ERR_VIOLATION);

  memset(&ls, 0, sizeof(ls));
  CHECK(cah_tool_check_lint_buf("src/bad.cbl", 11u, bad_doc,
                                (unsigned int)strlen(bad_doc),
                                &ls) == CAH_TOOL_ERR_VIOLATION);

  CHECK(cah_tool_set_manifest("no/such/manifest.lst") == CAH_TOOL_OK);
  CHECK(cah_tool_check_doc_repo(&ds) == CAH_TOOL_ERR_IO);
  CHECK(cah_tool_set_manifest(NULL) == CAH_TOOL_OK);
  CHECK(cah_tool_set_quiet(0) == CAH_TOOL_OK);
}

int main(int argc, char **argv) {
  uint16_t port = 0;
  if (argc > 1 && strcmp(argv[1], "--test-worker") == 0) {
    return 0;
  }
  cob_init(0, NULL);

  test_shim_and_registry();
  test_errors_utf8_and_buffers();
  test_callbacks_and_trampolines();

  CHECK(cah_mock_server_start(&port) == C_ABSTRACT_HTTP_SUCCESS && port > 0);
  if (port > 0) {
    test_live_http_oauth2_ws_sse_modality_comm60(port);
    test_oom_countdown_sweep(port);
  }
  CHECK(cah_mock_server_stop() == C_ABSTRACT_HTTP_SUCCESS);

  test_tool_io_engine();

  if (g_failures > 0) {
    fprintf(stderr, "[BRIDGE] FAILED (%d assertion failures).\n", g_failures);
    return 1;
  }
  printf("[BRIDGE] PASS: All C89 bridge, callback, comm60, OOM, and tool tests "
         "passed.\n");
  return 0;
}
