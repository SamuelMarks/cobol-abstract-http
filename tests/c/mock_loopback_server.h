/**
 * @file mock_loopback_server.h
 * @brief Ephemeral `127.0.0.1:0` loopback HTTP/1.1, Multipart, OAuth 2.0,
 *        RFC 6455 WebSocket, and W3C SSE test server callable from C89 and all
 *        10 COBOL dialect suites.
 * @ingroup cah_cobol_bridge
 */

#ifndef COBOL_ABSTRACT_HTTP_MOCK_LOOPBACK_SERVER_H
#define COBOL_ABSTRACT_HTTP_MOCK_LOOPBACK_SERVER_H

/* clang-format off */
#include "cah_cobol_bridge.h"
/* clang-format on */

#ifdef __cplusplus
extern "C" {
#endif /* __cplusplus */

/**
 * @brief Starts the ephemeral loopback test server on `127.0.0.1:0`.
 * @param[out] out_port Receives the bound TCP port in host byte order.
 * @return C_ABSTRACT_HTTP_SUCCESS or socket/thread error.
 */
NO_DISCARD c_abstract_http_error_t cah_mock_server_start(uint16_t *out_port);

/**
 * @brief Stops the active loopback test server and joins its accept thread.
 * @return C_ABSTRACT_HTTP_SUCCESS.
 */
NO_DISCARD c_abstract_http_error_t cah_mock_server_stop(void);

/**
 * @brief Resets transient server counters (e.g. `/retry` 503->200 state).
 * @return C_ABSTRACT_HTTP_SUCCESS.
 */
NO_DISCARD c_abstract_http_error_t cah_mock_reset_counters(void);

/**
 * @brief COBOL-friendly startup helper populating port, `http://` base URL, and
 *        `ws://` base URL (each space-padded to 64 bytes).
 * @param[out] out_port Receives bound TCP port (`PIC S9(9) COMP-5`).
 * @param[out] out_http_base_64 64-byte space-padded `http://127.0.0.1:<port>`.
 * @param[out] out_ws_base_64 64-byte space-padded `ws://127.0.0.1:<port>`.
 * @return C_ABSTRACT_HTTP_SUCCESS or error code.
 */
NO_DISCARD c_abstract_http_error_t cah_mock_cob_start(int32_t *out_port,
                                                      char *out_http_base_64,
                                                      char *out_ws_base_64);

/**
 * @brief COBOL-friendly endpoint builder writing `http://127.0.0.1:<port><sfx>`
 *        (or `ws://` when `sfx` starts with `"/ws"`) into a 256-byte buffer.
 * @param[in] sfx Endpoint suffix (e.g. `"/echo"`, `"/ws"`).
 * @param[in] sfx_len Active byte length of `sfx`.
 * @param[out] out_url_256 256-byte space-padded destination buffer.
 * @param[out] out_url_len Exact non-padded URL byte length.
 * @return C_ABSTRACT_HTTP_SUCCESS or C_ABSTRACT_HTTP_ERR_INVAL.
 */
NO_DISCARD c_abstract_http_error_t cah_mock_cob_url(const char *sfx,
                                                    uint32_t sfx_len,
                                                    char *out_url_256,
                                                    uint32_t *out_url_len);

/**
 * @brief Spawns a short-delayed background client connecting to
 *        `127.0.0.1:<port>` to deliver an OAuth 2.0 redirect callback for
 *        testing `http_oauth2_localhost_intercept` (`CAHOA2LI`).
 * @param[in] port Loopback TCP port where `CAHOA2LI` will listen.
 * @return C_ABSTRACT_HTTP_SUCCESS or thread spawn error.
 */
NO_DISCARD c_abstract_http_error_t
cah_mock_schedule_oauth_redirect(int32_t port);

/**
 * @brief Allocates an ephemeral unused loopback TCP port by binding and closing
 *        a temporary socket on `127.0.0.1:0`.
 * @param[out] out_port Receives an available loopback port number.
 * @return C_ABSTRACT_HTTP_SUCCESS or socket error.
 */
NO_DISCARD c_abstract_http_error_t cah_mock_pick_unused_port(int32_t *out_port);

/**
 * @brief Signals `cnd_hdl` under `mtx_hdl` after a short background delay so
 *        synchronous `cond_wait` callers unblock deterministically.
 * @param[in] mtx_hdl Live `CAH-MTX-HDL` mutex handle.
 * @param[in] cnd_hdl Live `CAH-COND-HDL` condition variable handle.
 * @return C_ABSTRACT_HTTP_SUCCESS or thread spawn error.
 */
NO_DISCARD c_abstract_http_error_t cah_mock_signal_cond_async(
    const cah_handle_wire_t *mtx_hdl, const cah_handle_wire_t *cnd_hdl);

/**
 * @brief Opens a cross-platform UDP socket descriptor for event loop FD tests.
 * @param[out] out_fd Receives OS socket descriptor (`PIC S9(9) COMP-5`).
 * @return C_ABSTRACT_HTTP_SUCCESS or socket creation error.
 */
NO_DISCARD c_abstract_http_error_t cah_mock_open_udp_sock(int32_t *out_fd);

/**
 * @brief Closes a cross-platform socket descriptor opened by
 *        `cah_mock_open_udp_sock`.
 * @param[in] fd OS socket descriptor (`PIC S9(9) COMP-5`).
 * @return C_ABSTRACT_HTTP_SUCCESS.
 */
NO_DISCARD c_abstract_http_error_t cah_mock_close_sock(int32_t fd);

#ifdef __cplusplus
}
#endif /* __cplusplus */

#endif /* COBOL_ABSTRACT_HTTP_MOCK_LOOPBACK_SERVER_H */
