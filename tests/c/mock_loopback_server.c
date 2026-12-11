/**
 * @file mock_loopback_server.c
 * @brief Cross-platform loopback mock HTTP/1.1, Chunked, Redirect, Retry,
 *        Multipart, OAuth 2.0, RFC 6455 WebSocket, and W3C SSE server.
 * @ingroup cah_cobol_bridge
 */

/* clang-format off */
#include "mock_loopback_server.h"
#include <ctype.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#ifdef _WIN32
#include <winsock2.h>
#include <ws2tcpip.h>
#include <process.h>
typedef SOCKET cah_sock_t;
#define CAH_INVALID_SOCK INVALID_SOCKET
#define cah_close_sock closesocket
#else
#include <arpa/inet.h>
#include <netinet/in.h>
#include <pthread.h>
#include <signal.h>
#include <sys/select.h>
#include <sys/socket.h>
#include <unistd.h>
typedef int cah_sock_t;
#define CAH_INVALID_SOCK (-1)
#define cah_close_sock close
#endif
/* clang-format on */

static cah_sock_t g_listen_sock = CAH_INVALID_SOCK;
static volatile int g_srv_running = 0;
static volatile int g_retry_hits = 0;
static uint16_t g_bound_port = 0;
#ifdef _WIN32
static HANDLE g_srv_thread = NULL;
static volatile LONG g_active_workers = 0;
static volatile int g_wsa_ready = 0;

/** @brief Ensures Winsock 2.2 is initialized on Windows hosts. */
static void cah_mock_ensure_wsa(void) {
  if (!g_wsa_ready) {
    WSADATA wsa;
    if (WSAStartup(MAKEWORD(2, 2), &wsa) == 0) {
      g_wsa_ready = 1;
    }
  }
}

/** @brief Increments active mock connection worker count. */
static void cah_mock_worker_enter(void) {
  (void)InterlockedIncrement(&g_active_workers);
}

/** @brief Decrements active mock connection worker count. */
static void cah_mock_worker_leave(void) {
  (void)InterlockedDecrement(&g_active_workers);
}

/**
 * @brief Queries active mock connection worker count.
 * @return Active worker thread count.
 */
static int cah_mock_workers_active(void) {
  return (int)InterlockedCompareExchange(&g_active_workers, 0, 0);
}
#else
static pthread_t g_srv_thread;
static pthread_mutex_t g_worker_mu = PTHREAD_MUTEX_INITIALIZER;
static int g_active_workers = 0;

/** @brief No-op Winsock initializer on POSIX hosts. */
static void cah_mock_ensure_wsa(void) {}

/** @brief Increments active mock connection worker count. */
static void cah_mock_worker_enter(void) {
  (void)pthread_mutex_lock(&g_worker_mu);
  g_active_workers++;
  (void)pthread_mutex_unlock(&g_worker_mu);
}

/** @brief Decrements active mock connection worker count. */
static void cah_mock_worker_leave(void) {
  (void)pthread_mutex_lock(&g_worker_mu);
  if (g_active_workers > 0) {
    g_active_workers--;
  }
  (void)pthread_mutex_unlock(&g_worker_mu);
}

/**
 * @brief Queries active mock connection worker count.
 * @return Active worker thread count.
 */
static int cah_mock_workers_active(void) {
  int n;
  (void)pthread_mutex_lock(&g_worker_mu);
  n = g_active_workers;
  (void)pthread_mutex_unlock(&g_worker_mu);
  return n;
}
#endif

/* --- Minimal RFC 3174 SHA-1 + RFC 4648 Base64 for RFC 6455 Handshake --- */

static uint32_t sha1_rol(uint32_t v, unsigned int bits) {
  return (v << bits) | (v >> (32u - bits));
}

static void sha1_compute(const unsigned char *msg, size_t len,
                         unsigned char out20[20]) {
  uint32_t h0 = 0x67452301u;
  uint32_t h1 = 0xEFCDAB89u;
  uint32_t h2 = 0x98BADCFEu;
  uint32_t h3 = 0x10325476u;
  uint32_t h4 = 0xC3D2E1F0u;
  unsigned char pad[128];
  size_t pad_len = 0;
  uint64_t bit_len = (uint64_t)len * 8u;
  size_t off = 0;
  size_t rem = len % 64u;
  size_t i;

  while (off + 64u <= len) {
    uint32_t w[80];
    uint32_t a = h0, b = h1, c = h2, d = h3, e = h4;
    for (i = 0; i < 16; i++) {
      const unsigned char *p = msg + off + i * 4u;
      w[i] = ((uint32_t)p[0] << 24) | ((uint32_t)p[1] << 16) |
             ((uint32_t)p[2] << 8) | (uint32_t)p[3];
    }
    for (i = 16; i < 80; i++) {
      w[i] = sha1_rol(w[i - 3] ^ w[i - 8] ^ w[i - 14] ^ w[i - 16], 1u);
    }
    for (i = 0; i < 80; i++) {
      uint32_t f, k, tmp;
      if (i < 20) {
        f = (b & c) | ((~b) & d);
        k = 0x5A827999u;
      } else if (i < 40) {
        f = b ^ c ^ d;
        k = 0x6ED9EBA1u;
      } else if (i < 60) {
        f = (b & c) | (b & d) | (c & d);
        k = 0x8F1BBCDCu;
      } else {
        f = b ^ c ^ d;
        k = 0xCA62C1D6u;
      }
      tmp = sha1_rol(a, 5u) + f + e + k + w[i];
      e = d;
      d = c;
      c = sha1_rol(b, 30u);
      b = a;
      a = tmp;
    }
    h0 += a;
    h1 += b;
    h2 += c;
    h3 += d;
    h4 += e;
    off += 64u;
  }

  memset(pad, 0, sizeof(pad));
  if (rem > 0) {
    memcpy(pad, msg + off, rem);
  }
  pad[rem] = 0x80u;
  pad_len = (rem < 56u) ? 64u : 128u;
  for (i = 0; i < 8; i++) {
    pad[pad_len - 1u - i] = (unsigned char)((bit_len >> (i * 8u)) & 0xFFu);
  }

  for (off = 0; off < pad_len; off += 64u) {
    uint32_t w[80];
    uint32_t a = h0, b = h1, c = h2, d = h3, e = h4;
    for (i = 0; i < 16; i++) {
      const unsigned char *p = pad + off + i * 4u;
      w[i] = ((uint32_t)p[0] << 24) | ((uint32_t)p[1] << 16) |
             ((uint32_t)p[2] << 8) | (uint32_t)p[3];
    }
    for (i = 16; i < 80; i++) {
      w[i] = sha1_rol(w[i - 3] ^ w[i - 8] ^ w[i - 14] ^ w[i - 16], 1u);
    }
    for (i = 0; i < 80; i++) {
      uint32_t f, k, tmp;
      if (i < 20) {
        f = (b & c) | ((~b) & d);
        k = 0x5A827999u;
      } else if (i < 40) {
        f = b ^ c ^ d;
        k = 0x6ED9EBA1u;
      } else if (i < 60) {
        f = (b & c) | (b & d) | (c & d);
        k = 0x8F1BBCDCu;
      } else {
        f = b ^ c ^ d;
        k = 0xCA62C1D6u;
      }
      tmp = sha1_rol(a, 5u) + f + e + k + w[i];
      e = d;
      d = c;
      c = sha1_rol(b, 30u);
      b = a;
      a = tmp;
    }
    h0 += a;
    h1 += b;
    h2 += c;
    h3 += d;
    h4 += e;
  }

  out20[0] = (unsigned char)(h0 >> 24);
  out20[1] = (unsigned char)(h0 >> 16);
  out20[2] = (unsigned char)(h0 >> 8);
  out20[3] = (unsigned char)h0;
  out20[4] = (unsigned char)(h1 >> 24);
  out20[5] = (unsigned char)(h1 >> 16);
  out20[6] = (unsigned char)(h1 >> 8);
  out20[7] = (unsigned char)h1;
  out20[8] = (unsigned char)(h2 >> 24);
  out20[9] = (unsigned char)(h2 >> 16);
  out20[10] = (unsigned char)(h2 >> 8);
  out20[11] = (unsigned char)h2;
  out20[12] = (unsigned char)(h3 >> 24);
  out20[13] = (unsigned char)(h3 >> 16);
  out20[14] = (unsigned char)(h3 >> 8);
  out20[15] = (unsigned char)h3;
  out20[16] = (unsigned char)(h4 >> 24);
  out20[17] = (unsigned char)(h4 >> 16);
  out20[18] = (unsigned char)(h4 >> 8);
  out20[19] = (unsigned char)h4;
}

static void b64_encode20(const unsigned char in20[20], char out29[29]) {
  static const char tbl[] =
      "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";
  size_t i = 0;
  size_t o = 0;
  while (i < 18u) {
    uint32_t v = ((uint32_t)in20[i] << 16) | ((uint32_t)in20[i + 1u] << 8) |
                 (uint32_t)in20[i + 2u];
    out29[o++] = tbl[(v >> 18) & 0x3Fu];
    out29[o++] = tbl[(v >> 12) & 0x3Fu];
    out29[o++] = tbl[(v >> 6) & 0x3Fu];
    out29[o++] = tbl[v & 0x3Fu];
    i += 3u;
  }
  {
    uint32_t v = ((uint32_t)in20[18] << 16) | ((uint32_t)in20[19] << 8);
    out29[o++] = tbl[(v >> 18) & 0x3Fu];
    out29[o++] = tbl[(v >> 12) & 0x3Fu];
    out29[o++] = tbl[(v >> 6) & 0x3Fu];
    out29[o++] = '=';
  }
  out29[o] = '\0';
}

static void send_all(cah_sock_t s, const void *buf, size_t len) {
  const char *p = (const char *)buf;
  size_t sent = 0;
  while (sent < len) {
#ifdef _WIN32
    int n = send(s, p + sent, (int)(len - sent), 0);
#else
    ssize_t n = send(s, p + sent, len - sent, 0);
#endif
    if (n <= 0) {
      break;
    }
    sent += (size_t)n;
  }
}

static int recv_exact(cah_sock_t s, unsigned char *buf, size_t len) {
  size_t got = 0;
  while (got < len) {
#ifdef _WIN32
    int n = recv(s, (char *)(buf + got), (int)(len - got), 0);
#else
    ssize_t n = recv(s, buf + got, len - got, 0);
#endif
    if (n <= 0) {
      return 0;
    }
    got += (size_t)n;
  }
  return 1;
}

static int find_header_ci(const char *headers, const char *name, char *out_val,
                          size_t cap) {
  const char *p = headers;
  size_t nlen = strlen(name);
  out_val[0] = '\0';
  while (*p != '\0') {
    const char *le = strstr(p, "\r\n");
    if (le == NULL || le == p) {
      break;
    }
    if ((size_t)(le - p) > nlen && p[nlen] == ':') {
      size_t i;
      int match = 1;
      for (i = 0; i < nlen; i++) {
        if (tolower((unsigned char)p[i]) != tolower((unsigned char)name[i])) {
          match = 0;
          break;
        }
      }
      if (match) {
        const char *v = p + nlen + 1u;
        size_t vlen;
        while (v < le && (*v == ' ' || *v == '\t')) {
          v++;
        }
        vlen = (size_t)(le - v);
        if (vlen >= cap) {
          vlen = cap - 1u;
        }
        memcpy(out_val, v, vlen);
        out_val[vlen] = '\0';
        return 1;
      }
    }
    p = le + 2u;
  }
  return 0;
}

static void ws_send_frame(cah_sock_t s, unsigned char opcode,
                          const unsigned char *payload, size_t len) {
  unsigned char hdr[10];
  size_t hlen = 2u;
  hdr[0] = (unsigned char)(0x80u | (opcode & 0x0Fu));
  if (len < 126u) {
    hdr[1] = (unsigned char)len;
  } else {
    hdr[1] = 126u;
    hdr[2] = (unsigned char)((len >> 8) & 0xFFu);
    hdr[3] = (unsigned char)(len & 0xFFu);
    hlen = 4u;
  }
  send_all(s, hdr, hlen);
  if (len > 0u && payload != NULL) {
    send_all(s, payload, len);
  }
}

static void handle_ws_session(cah_sock_t s, const char *path,
                              const char *ws_key) {
  char concat[192];
  unsigned char sha[20];
  char accept_b64[29];
  char resp[512];

  sprintf(concat, "%s258EAFA5-E914-47DA-95CA-C5AB0DC85B11", ws_key);
  sha1_compute((const unsigned char *)concat, strlen(concat), sha);
  b64_encode20(sha, accept_b64);
  sprintf(resp,
          "HTTP/1.1 101 Switching Protocols\r\n"
          "Upgrade: websocket\r\n"
          "Connection: Upgrade\r\n"
          "Sec-WebSocket-Accept: %s\r\n\r\n",
          accept_b64);
  send_all(s, resp, strlen(resp));

  if (strncmp(path, "/ws-push", 8) == 0) {
    ws_send_frame(s, 0x01u, (const unsigned char *)"ws-pushed", 9u);
  } else if (strncmp(path, "/ws-big", 7) == 0) {
    unsigned char big_ws[4104];
    memset(big_ws, 'W', sizeof(big_ws));
    ws_send_frame(s, 0x01u, big_ws, sizeof(big_ws));
  }

  for (;;) {
    unsigned char fh[2];
    unsigned char opcode;
    int masked;
    size_t plen;
    unsigned char mask[4];
    unsigned char *payload = NULL;
    size_t i;

    if (!recv_exact(s, fh, 2u)) {
      break;
    }
    opcode = (unsigned char)(fh[0] & 0x0Fu);
    masked = (fh[1] & 0x80u) != 0;
    plen = (size_t)(fh[1] & 0x7Fu);
    if (plen == 126u) {
      unsigned char ext[2];
      if (!recv_exact(s, ext, 2u)) {
        break;
      }
      plen = ((size_t)ext[0] << 8) | (size_t)ext[1];
    } else if (plen == 127u) {
      unsigned char ext8[8];
      if (!recv_exact(s, ext8, 8u)) {
        break;
      }
      plen = ((size_t)ext8[4] << 24) | ((size_t)ext8[5] << 16) |
             ((size_t)ext8[6] << 8) | (size_t)ext8[7];
    }
    if (masked && !recv_exact(s, mask, 4u)) {
      break;
    }
    if (plen > 0u) {
      payload = (unsigned char *)malloc(plen);
      if (payload == NULL || !recv_exact(s, payload, plen)) {
        free(payload);
        break;
      }
      if (masked) {
        for (i = 0; i < plen; i++) {
          payload[i] ^= mask[i & 3u];
        }
      }
    }
    if (opcode == 0x08u) { /* Close */
      unsigned char cl[2] = {0x03u, 0xE8u};
      ws_send_frame(s, 0x08u, cl, 2u);
      free(payload);
      break;
    } else if (opcode == 0x09u) { /* Ping -> Pong */
      ws_send_frame(s, 0x0Au, payload, plen);
    } else if (opcode == 0x01u || opcode == 0x02u) { /* Echo Text/Binary */
      ws_send_frame(s, opcode, payload, plen);
    }
    free(payload);
  }
}

static void handle_client_conn(cah_sock_t s) {
  char buf[65536];
  size_t used = 0;
  char *hdr_end = NULL;
  char method[16];
  char path[256];
  size_t content_len = 0;
  char cl_val[32];
  char ws_key[128];
  char echo_hdr[256];
  char cookie_hdr[256];
  char last_id[128];
  char resp_hdr[1024];
  const char *body_ptr;
  size_t hdr_bytes;

  while (used + 1u < sizeof(buf)) {
#ifdef _WIN32
    int n = recv(s, buf + used, (int)(sizeof(buf) - 1u - used), 0);
#else
    ssize_t n = recv(s, buf + used, sizeof(buf) - 1u - used, 0);
#endif
    if (n <= 0) {
      return;
    }
    used += (size_t)n;
    buf[used] = '\0';
    hdr_end = strstr(buf, "\r\n\r\n");
    if (hdr_end != NULL) {
      break;
    }
  }
  if (hdr_end == NULL) {
    return;
  }

  method[0] = '\0';
  path[0] = '\0';
  sscanf(buf, "%15s %255s", method, path);
  hdr_bytes = (size_t)(hdr_end - buf) + 4u;

  if (find_header_ci(buf, "Content-Length", cl_val, sizeof(cl_val))) {
    content_len = (size_t)strtoul(cl_val, NULL, 10);
  }
  while (used < hdr_bytes + content_len && used + 1u < sizeof(buf)) {
#ifdef _WIN32
    int n = recv(s, buf + used, (int)(sizeof(buf) - 1u - used), 0);
#else
    ssize_t n = recv(s, buf + used, sizeof(buf) - 1u - used, 0);
#endif
    if (n <= 0) {
      break;
    }
    used += (size_t)n;
    buf[used] = '\0';
  }
  body_ptr = buf + hdr_bytes;
  if (used < hdr_bytes + content_len) {
    content_len = used - hdr_bytes;
  }

  /* RFC 6455 WebSocket upgrade */
  if (strncmp(path, "/ws", 3) == 0 &&
      find_header_ci(buf, "Sec-WebSocket-Key", ws_key, sizeof(ws_key))) {
    handle_ws_session(s, path, ws_key);
    return;
  }

  /* W3C SSE stream */
  if (strncmp(path, "/sse", 4) == 0) {
    const char *sse_payload;
    char resumed_buf[512];
    char big_sse[4120];
    if (strcmp(path, "/sse-big") == 0) {
      memcpy(big_sse, "data: ", 6u);
      memset(big_sse + 6u, 'S', 4104u);
      memcpy(big_sse + 4110u, "\n\n\0", 3u);
      sse_payload = big_sse;
    } else if (find_header_ci(buf, "Last-Event-ID", last_id, sizeof(last_id)) &&
               last_id[0] != '\0') {
      sprintf(resumed_buf,
              "id: evt-2\n"
              "event: update\n"
              "retry: 50\n"
              "data: resumed-after-%s\n\n",
              last_id);
      sse_payload = resumed_buf;
    } else {
      sse_payload = "id: evt-1\n"
                    "event: greeting\n"
                    "retry: 100\n"
                    "data: alpha\n"
                    "data: beta\n\n"
                    "id: evt-2\n"
                    "event: done\n"
                    "data: omega\n\n";
    }
    sprintf(resp_hdr, "HTTP/1.1 200 OK\r\n"
                      "Content-Type: text/event-stream\r\n"
                      "Cache-Control: no-cache\r\n"
                      "Connection: close\r\n\r\n");
    send_all(s, resp_hdr, strlen(resp_hdr));
    send_all(s, sse_payload, strlen(sse_payload));
    return;
  }

  /* Chunked transfer encoding */
  if (strcmp(path, "/chunked") == 0) {
    const char *raw = "HTTP/1.1 200 OK\r\n"
                      "Transfer-Encoding: chunked\r\n"
                      "Connection: close\r\n\r\n"
                      "5\r\nhello\r\n6\r\n-world\r\n0\r\n\r\n";
    send_all(s, raw, strlen(raw));
    return;
  }

  /* 302 Redirect */
  if (strcmp(path, "/redirect") == 0) {
    sprintf(resp_hdr,
            "HTTP/1.1 302 Found\r\n"
            "Location: http://127.0.0.1:%u/ok\r\n"
            "Content-Length: 0\r\n"
            "Connection: close\r\n\r\n",
            (unsigned int)g_bound_port);
    send_all(s, resp_hdr, strlen(resp_hdr));
    return;
  }

  /* 503 Retry-After -> 200 recovery */
  if (strcmp(path, "/retry") == 0) {
    g_retry_hits++;
    if (g_retry_hits == 1) {
      const char *r503 = "HTTP/1.1 503 Service Unavailable\r\n"
                         "Retry-After: 0\r\n"
                         "Content-Length: 4\r\n"
                         "Connection: close\r\n\r\nbusy";
      send_all(s, r503, strlen(r503));
    } else {
      const char *r200 = "HTTP/1.1 200 OK\r\n"
                         "Content-Length: 9\r\n"
                         "Connection: close\r\n\r\nrecovered";
      send_all(s, r200, strlen(r200));
    }
    return;
  }

  /* Multipart inspection */
  if (strcmp(path, "/multipart") == 0) {
    char ct[256];
    int ok = find_header_ci(buf, "Content-Type", ct, sizeof(ct)) &&
             strstr(ct, "multipart/form-data") != NULL && content_len > 16u;
    const char *r = ok ? "HTTP/1.1 200 OK\r\nContent-Length: 12\r\n"
                         "Connection: close\r\n\r\nmultipart-ok"
                       : "HTTP/1.1 400 Bad Request\r\nContent-Length: 3\r\n"
                         "Connection: close\r\n\r\nbad";
    send_all(s, r, strlen(r));
    return;
  }

  /* OAuth 2.0 mock endpoints */
  if (strncmp(path, "/oauth/", 7) == 0) {
    const char *json = "{}";
    if (strcmp(path, "/oauth/token") == 0) {
      json = "{\"access_token\":\"mock_tok_abc\",\"token_type\":\"Bearer\","
             "\"expires_in\":3600,\"refresh_token\":\"mock_ref_xyz\"}";
    } else if (strcmp(path, "/oauth/device") == 0) {
      json = "{\"device_code\":\"dev_123\",\"user_code\":\"ABCD-EFGH\","
             "\"verification_uri\":\"http://127.0.0.1/activate\","
             "\"interval\":1,\"expires_in\":600}";
    } else if (strcmp(path, "/oauth/introspect") == 0) {
      json = "{\"active\":true,\"scope\":\"read write\",\"client_id\":\"cid\"}";
    }
    sprintf(resp_hdr,
            "HTTP/1.1 200 OK\r\n"
            "Content-Type: application/json\r\n"
            "Content-Length: %lu\r\n"
            "Connection: close\r\n\r\n",
            (unsigned long)strlen(json));
    send_all(s, resp_hdr, strlen(resp_hdr));
    send_all(s, json, strlen(json));
    return;
  }

  /* JSON REST echo endpoints for COBOL-2023 */
  if (strncmp(path, "/json", 5) == 0) {
    char long_json[320];
    const char *jbody = "{\"ok\":true,\"echo\":\"cobol-2023-utf8-ok\"}";
    if (strcmp(path, "/json-false") == 0) {
      jbody = "{\"ok\":false,\"echo\":\"\"}";
    } else if (strcmp(path, "/json-long") == 0) {
      memcpy(long_json, "{\"ok\":true,\"echo\":\"", 19u);
      memset(long_json + 19u, 'J', 260u);
      memcpy(long_json + 279u, "\"}", 3u);
      jbody = long_json;
    }
    sprintf(resp_hdr,
            "HTTP/1.1 200 OK\r\n"
            "Content-Type: application/json; charset=utf-8\r\n"
            "Content-Length: %lu\r\n"
            "Connection: close\r\n\r\n",
            (unsigned long)strlen(jbody));
    send_all(s, resp_hdr, strlen(resp_hdr));
    send_all(s, jbody, strlen(jbody));
    return;
  }

  /* General /ok & /echo (GET/POST/PUT/DELETE/PATCH/HEAD/OPTIONS) */
  {
    const char *default_body = "cobol-http-ok";
    const char *out_body = (content_len > 0u) ? body_ptr : default_body;
    size_t out_len = (content_len > 0u) ? content_len : strlen(default_body);
    int is_head = (strcmp(method, "HEAD") == 0);

    (void)find_header_ci(buf, "X-Echo", echo_hdr, sizeof(echo_hdr));
    (void)find_header_ci(buf, "Cookie", cookie_hdr, sizeof(cookie_hdr));

    sprintf(resp_hdr,
            "HTTP/1.1 200 OK\r\n"
            "Content-Type: application/octet-stream\r\n"
            "X-Method: %s\r\n"
            "X-Echo-Reply: %s\r\n"
            "X-Cookie-Seen: %s\r\n"
            "Set-Cookie: sid=cobol123; Path=/\r\n"
            "Content-Length: %lu\r\n"
            "Connection: close\r\n\r\n",
            method, echo_hdr[0] ? echo_hdr : "none",
            cookie_hdr[0] ? cookie_hdr : "none", (unsigned long)out_len);
    send_all(s, resp_hdr, strlen(resp_hdr));
    if (!is_head && out_len > 0u) {
      send_all(s, out_body, out_len);
    }
  }
}

#ifdef _WIN32
static unsigned __stdcall client_conn_worker(void *arg) {
  cah_sock_t cli = *(cah_sock_t *)arg;
  free(arg);
  handle_client_conn(cli);
  cah_close_sock(cli);
  cah_mock_worker_leave();
  return 0;
}
#else
static void *client_conn_worker(void *arg) {
  cah_sock_t cli = *(cah_sock_t *)arg;
  free(arg);
  handle_client_conn(cli);
  cah_close_sock(cli);
  cah_mock_worker_leave();
  return NULL;
}
#endif

#ifdef _WIN32
static unsigned __stdcall srv_accept_loop(void *arg) {
#else
static void *srv_accept_loop(void *arg) {
#endif
  (void)arg;
  while (g_srv_running) {
    fd_set rfds;
    struct timeval tv;
    int ready;
    FD_ZERO(&rfds);
    FD_SET(g_listen_sock, &rfds);
    tv.tv_sec = 0;
    tv.tv_usec = 50000;
    ready = select((int)g_listen_sock + 1, &rfds, NULL, NULL, &tv);
    if (ready > 0 && g_srv_running) {
      cah_sock_t cli = accept(g_listen_sock, NULL, NULL);
      if (cli != CAH_INVALID_SOCK) {
        cah_sock_t *carg;
#if defined(SO_NOSIGPIPE)
        int nosig = 1;
        (void)setsockopt(cli, SOL_SOCKET, SO_NOSIGPIPE, (const char *)&nosig,
                         sizeof(nosig));
#endif
        carg = (cah_sock_t *)malloc(sizeof(cah_sock_t));
        if (carg != NULL) {
          *carg = cli;
#ifdef _WIN32
          {
            HANDLE th;
            cah_mock_worker_enter();
            th = (HANDLE)_beginthreadex(NULL, 0, client_conn_worker, carg, 0,
                                        NULL);
            if (th != NULL) {
              CloseHandle(th);
            } else {
              cah_mock_worker_leave();
              free(carg);
              handle_client_conn(cli);
              cah_close_sock(cli);
            }
          }
#else
          {
            pthread_t th;
            cah_mock_worker_enter();
            if (pthread_create(&th, NULL, client_conn_worker, carg) == 0) {
              (void)pthread_detach(th);
            } else {
              cah_mock_worker_leave();
              free(carg);
              handle_client_conn(cli);
              cah_close_sock(cli);
            }
          }
#endif
        } else {
          handle_client_conn(cli);
          cah_close_sock(cli);
        }
      }
    }
  }
#ifdef _WIN32
  return 0;
#else
  return NULL;
#endif
}

NO_DISCARD c_abstract_http_error_t cah_mock_server_start(uint16_t *out_port) {
  struct sockaddr_in addr;
#ifdef _WIN32
  int alen = (int)sizeof(addr);
#else
  socklen_t alen = (socklen_t)sizeof(addr);
#endif
  int opt = 1;

  if (out_port == NULL) {
    return C_ABSTRACT_HTTP_ERR_INVAL;
  }
  if (g_srv_running) {
    *out_port = g_bound_port;
    return C_ABSTRACT_HTTP_SUCCESS;
  }
  cah_mock_ensure_wsa();
#ifndef _WIN32
  (void)signal(SIGPIPE, SIG_IGN);
#endif

  g_listen_sock = socket(AF_INET, SOCK_STREAM, 0);
  if (g_listen_sock == CAH_INVALID_SOCK) {
    return C_ABSTRACT_HTTP_ERR_SYSCALL;
  }
  (void)setsockopt(g_listen_sock, SOL_SOCKET, SO_REUSEADDR, (const char *)&opt,
                   sizeof(opt));

  memset(&addr, 0, sizeof(addr));
  addr.sin_family = AF_INET;
  addr.sin_addr.s_addr = htonl(INADDR_LOOPBACK);
  addr.sin_port = htons(0);

  if (bind(g_listen_sock, (struct sockaddr *)&addr, sizeof(addr)) != 0 ||
      listen(g_listen_sock, 32) != 0 ||
      getsockname(g_listen_sock, (struct sockaddr *)&addr, &alen) != 0) {
    cah_close_sock(g_listen_sock);
    g_listen_sock = CAH_INVALID_SOCK;
    return C_ABSTRACT_HTTP_ERR_IO;
  }

  g_bound_port = ntohs(addr.sin_port);
  g_retry_hits = 0;
  g_srv_running = 1;

#ifdef _WIN32
  g_srv_thread =
      (HANDLE)_beginthreadex(NULL, 0, srv_accept_loop, NULL, 0, NULL);
  if (g_srv_thread == NULL) {
    g_srv_running = 0;
    cah_close_sock(g_listen_sock);
    g_listen_sock = CAH_INVALID_SOCK;
    return C_ABSTRACT_HTTP_ERR_SYSCALL;
  }
#else
  if (pthread_create(&g_srv_thread, NULL, srv_accept_loop, NULL) != 0) {
    g_srv_running = 0;
    cah_close_sock(g_listen_sock);
    g_listen_sock = CAH_INVALID_SOCK;
    return C_ABSTRACT_HTTP_ERR_SYSCALL;
  }
#endif

  *out_port = g_bound_port;
  return C_ABSTRACT_HTTP_SUCCESS;
}

NO_DISCARD c_abstract_http_error_t cah_mock_server_stop(void) {
  int wait_i;
  if (!g_srv_running) {
    return C_ABSTRACT_HTTP_SUCCESS;
  }
  g_srv_running = 0;
#ifdef _WIN32
  WaitForSingleObject(g_srv_thread, INFINITE);
  CloseHandle(g_srv_thread);
  g_srv_thread = NULL;
#else
  (void)pthread_join(g_srv_thread, NULL);
#endif
  for (wait_i = 0; wait_i < 200 && cah_mock_workers_active() > 0; wait_i++) {
#ifdef _WIN32
    Sleep(5);
#else
    struct timeval tv;
    tv.tv_sec = 0;
    tv.tv_usec = 5000;
    (void)select(0, NULL, NULL, NULL, &tv);
#endif
  }
  if (g_listen_sock != CAH_INVALID_SOCK) {
    cah_close_sock(g_listen_sock);
    g_listen_sock = CAH_INVALID_SOCK;
  }
  g_bound_port = 0;
  return C_ABSTRACT_HTTP_SUCCESS;
}

NO_DISCARD c_abstract_http_error_t cah_mock_reset_counters(void) {
  g_retry_hits = 0;
  return C_ABSTRACT_HTTP_SUCCESS;
}

NO_DISCARD c_abstract_http_error_t cah_mock_cob_start(int32_t *out_port,
                                                      char *out_http_base_64,
                                                      char *out_ws_base_64) {
  uint16_t p = 0;
  char tmp[64];
  size_t n;
  c_abstract_http_error_t rc = cah_mock_server_start(&p);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return rc;
  }
  if (out_port != NULL) {
    *out_port = (int32_t)p;
  }
  if (out_http_base_64 != NULL) {
    memset(out_http_base_64, ' ', 64u);
    sprintf(tmp, "http://127.0.0.1:%u", (unsigned int)p);
    n = strlen(tmp);
    memcpy(out_http_base_64, tmp, n);
  }
  if (out_ws_base_64 != NULL) {
    memset(out_ws_base_64, ' ', 64u);
    sprintf(tmp, "ws://127.0.0.1:%u", (unsigned int)p);
    n = strlen(tmp);
    memcpy(out_ws_base_64, tmp, n);
  }
  return C_ABSTRACT_HTTP_SUCCESS;
}

NO_DISCARD c_abstract_http_error_t cah_mock_cob_url(const char *sfx,
                                                    uint32_t sfx_len,
                                                    char *out_url_256,
                                                    uint32_t *out_url_len) {
  char clean_sfx[192];
  char full[256];
  size_t n;
  const char *scheme = "http";

  if (sfx == NULL || out_url_256 == NULL || g_bound_port == 0) {
    return C_ABSTRACT_HTTP_ERR_INVAL;
  }
  while (sfx_len > 0u && sfx[sfx_len - 1u] == ' ') {
    sfx_len--;
  }
  if (sfx_len >= sizeof(clean_sfx)) {
    sfx_len = (uint32_t)(sizeof(clean_sfx) - 1u);
  }
  memcpy(clean_sfx, sfx, (size_t)sfx_len);
  clean_sfx[sfx_len] = '\0';

  if (strncmp(clean_sfx, "/ws", 3) == 0) {
    scheme = "ws";
  }
  sprintf(full, "%s://127.0.0.1:%u%s", scheme, (unsigned int)g_bound_port,
          clean_sfx);
  n = strlen(full);
  memset(out_url_256, ' ', 256u);
  memcpy(out_url_256, full, n);
  if (out_url_len != NULL) {
    *out_url_len = (uint32_t)n;
  }
  return C_ABSTRACT_HTTP_SUCCESS;
}

#ifdef _WIN32
static unsigned __stdcall oauth_redir_worker(void *arg) {
#else
static void *oauth_redir_worker(void *arg) {
#endif
  int raw_port = *(int *)arg;
  int is_eof = (raw_port > 100000) ? 1 : 0;
  int is_err = (raw_port < 0) ? 1 : 0;
  int port = is_eof ? (raw_port - 100000) : (is_err ? (-raw_port) : raw_port);
  int attempt;
  free(arg);
  for (attempt = 0; attempt < 200; attempt++) {
    cah_sock_t s;
    struct sockaddr_in a;
#ifdef _WIN32
    Sleep(15);
#else
    struct timeval tv;
    tv.tv_sec = 0;
    tv.tv_usec = 15000;
    (void)select(0, NULL, NULL, NULL, &tv);
#endif
    s = socket(AF_INET, SOCK_STREAM, 0);
    if (s == CAH_INVALID_SOCK) {
      continue;
    }
    memset(&a, 0, sizeof(a));
    a.sin_family = AF_INET;
    a.sin_addr.s_addr = htonl(INADDR_LOOPBACK);
    a.sin_port = htons((uint16_t)port);
    if (connect(s, (struct sockaddr *)&a, sizeof(a)) == 0) {
      if (!is_eof) {
        const char *req =
            is_err ? "GET /cb?error=access_denied&error_description=denied "
                     "HTTP/1.1\r\nHost: 127.0.0.1\r\nConnection: close\r\n\r\n"
                   : "GET /cb?code=MOCK_AUTH_CODE_777&state=ST_OK HTTP/1.1\r\n"
                     "Host: 127.0.0.1\r\nConnection: close\r\n\r\n";
        char sink[512];
#ifdef _WIN32
        int rcv_n;
#else
        ssize_t rcv_n;
#endif
        send_all(s, req, strlen(req));
        rcv_n = recv(s, sink, sizeof(sink), 0);
        (void)rcv_n;
      }
      cah_close_sock(s);
      break;
    }
    cah_close_sock(s);
  }
#ifdef _WIN32
  return 0;
#else
  return NULL;
#endif
}

NO_DISCARD c_abstract_http_error_t
cah_mock_schedule_oauth_redirect(int32_t port) {
  int *arg = (int *)malloc(sizeof(int));
  if (arg == NULL || port == 0) {
    free(arg);
    return C_ABSTRACT_HTTP_ERR_INVAL;
  }
  *arg = (int)port;
#ifdef _WIN32
  {
    HANDLE h =
        (HANDLE)_beginthreadex(NULL, 0, oauth_redir_worker, arg, 0, NULL);
    if (h == NULL) {
      free(arg);
      return C_ABSTRACT_HTTP_ERR_SYSCALL;
    }
    CloseHandle(h);
  }
#else
  {
    pthread_t t;
    if (pthread_create(&t, NULL, oauth_redir_worker, arg) != 0) {
      free(arg);
      return C_ABSTRACT_HTTP_ERR_SYSCALL;
    }
    (void)pthread_detach(t);
  }
#endif
  return C_ABSTRACT_HTTP_SUCCESS;
}

NO_DISCARD c_abstract_http_error_t
cah_mock_pick_unused_port(int32_t *out_port) {
  cah_sock_t s;
  struct sockaddr_in addr;
#ifdef _WIN32
  int alen = (int)sizeof(addr);
#else
  socklen_t alen = (socklen_t)sizeof(addr);
#endif
  int opt = 1;
  if (out_port == NULL) {
    return C_ABSTRACT_HTTP_ERR_INVAL;
  }
  cah_mock_ensure_wsa();
  s = socket(AF_INET, SOCK_STREAM, 0);
  if (s == CAH_INVALID_SOCK) {
    return C_ABSTRACT_HTTP_ERR_SYSCALL;
  }
  (void)setsockopt(s, SOL_SOCKET, SO_REUSEADDR, (const char *)&opt,
                   sizeof(opt));
  memset(&addr, 0, sizeof(addr));
  addr.sin_family = AF_INET;
  addr.sin_addr.s_addr = htonl(INADDR_LOOPBACK);
  addr.sin_port = htons(0);
  if (bind(s, (struct sockaddr *)&addr, sizeof(addr)) != 0 ||
      getsockname(s, (struct sockaddr *)&addr, &alen) != 0) {
    cah_close_sock(s);
    return C_ABSTRACT_HTTP_ERR_IO;
  }
  *out_port = (int32_t)ntohs(addr.sin_port);
  cah_close_sock(s);
  return C_ABSTRACT_HTTP_SUCCESS;
}

typedef struct cah_cond_sig_arg {
  cah_handle_wire_t mtx;
  cah_handle_wire_t cnd;
} cah_cond_sig_arg_t;

#ifdef _WIN32
static unsigned __stdcall cond_sig_worker(void *raw) {
#else
static void *cond_sig_worker(void *raw) {
#endif
  cah_cond_sig_arg_t *a = (cah_cond_sig_arg_t *)raw;
  cah_error_wire_t err;
  c_abstract_http_error_t ign_rc;
#ifdef _WIN32
  Sleep(25);
#else
  struct timeval tv;
  tv.tv_sec = 0;
  tv.tv_usec = 25000;
  (void)select(0, NULL, NULL, NULL, &tv);
#endif
  ign_rc = cah_ffi_modality_op(2, 2, &a->mtx, NULL, NULL, NULL, NULL, NULL,
                               NULL, &err);
  ign_rc = cah_ffi_modality_op(2, 7, &a->cnd, NULL, NULL, NULL, NULL, NULL,
                               NULL, &err);
  ign_rc = cah_ffi_modality_op(2, 3, &a->mtx, NULL, NULL, NULL, NULL, NULL,
                               NULL, &err);
  (void)ign_rc;
  free(a);
#ifdef _WIN32
  return 0;
#else
  return NULL;
#endif
}

NO_DISCARD c_abstract_http_error_t cah_mock_signal_cond_async(
    const cah_handle_wire_t *mtx_hdl, const cah_handle_wire_t *cnd_hdl) {
  cah_cond_sig_arg_t *a;
  if (mtx_hdl == NULL || cnd_hdl == NULL) {
    return C_ABSTRACT_HTTP_ERR_INVAL;
  }
  a = (cah_cond_sig_arg_t *)malloc(sizeof(*a));
  if (a == NULL) {
    return C_ABSTRACT_HTTP_ERR_NOMEM;
  }
  a->mtx = *mtx_hdl;
  a->cnd = *cnd_hdl;
#ifdef _WIN32
  {
    HANDLE h = (HANDLE)_beginthreadex(NULL, 0, cond_sig_worker, a, 0, NULL);
    if (h == NULL) {
      free(a);
      return C_ABSTRACT_HTTP_ERR_SYSCALL;
    }
    CloseHandle(h);
  }
#else
  {
    pthread_t t;
    if (pthread_create(&t, NULL, cond_sig_worker, a) != 0) {
      free(a);
      return C_ABSTRACT_HTTP_ERR_SYSCALL;
    }
    (void)pthread_detach(t);
  }
#endif
  return C_ABSTRACT_HTTP_SUCCESS;
}

NO_DISCARD c_abstract_http_error_t cah_mock_open_udp_sock(int32_t *out_fd) {
  cah_sock_t s;
  if (out_fd == NULL) {
    return C_ABSTRACT_HTTP_ERR_INVAL;
  }
  cah_mock_ensure_wsa();
  s = socket(AF_INET, SOCK_DGRAM, 0);
  if (s == CAH_INVALID_SOCK) {
    *out_fd = -1;
    return C_ABSTRACT_HTTP_ERR_SYSCALL;
  }
  *out_fd = (int32_t)s;
  return C_ABSTRACT_HTTP_SUCCESS;
}

NO_DISCARD c_abstract_http_error_t cah_mock_close_sock(int32_t fd) {
  if (fd >= 0) {
    cah_close_sock((cah_sock_t)fd);
  }
  return C_ABSTRACT_HTTP_SUCCESS;
}
