/**
 * @file cah_ffi_umbrella.h
 * @brief Platform-independent C89 umbrella header exposing the complete
 *        cross-platform c-abstract-http API surface (including RFC 6455
 *        WebSockets, W3C SSE, OAuth 2.0, and Modalities) for deterministic
 *        COBOL FFI binding generation via cdd-c across all host OSes and
 *        compilers.
 * @defgroup cah_ffi_umbrella COBOL FFI Umbrella Header
 * @{
 */

#ifndef COBOL_ABSTRACT_HTTP_FFI_UMBRELLA_H
#define COBOL_ABSTRACT_HTTP_FFI_UMBRELLA_H

#ifndef C_ABSTRACT_HTTP_ENABLE_WEBSOCKETS
/** @brief Enable RFC 6455 WebSocket subsystem declarations. */
#define C_ABSTRACT_HTTP_ENABLE_WEBSOCKETS 1
#endif

#ifndef C_ABSTRACT_HTTP_ENABLE_SSE
/** @brief Enable W3C Server-Sent Events subsystem declarations. */
#define C_ABSTRACT_HTTP_ENABLE_SSE 1
#endif

#ifndef C_ABSTRACT_HTTP_MULTIPLATFORM_INTEGRATION
/** @brief Enable c-multiplatform modality adapter declarations. */
#define C_ABSTRACT_HTTP_MULTIPLATFORM_INTEGRATION 1
#endif

/*
 * Directly include the 12 platform-neutral c-abstract-http subsystem headers
 * rather than c_abstract_http.h (which conditionally dispatches on _WIN32 and
 * __APPLE__ && __clang__ to select http_winhttp.h, http_apple.h, or
 * http_curl.h), ensuring byte-identical cdd-c FFI output across Linux, macOS,
 * BSD, and Windows toolchains.
 */
/* clang-format off */
#include "c_abstract_http/http_types.h"
#include "c_abstract_http/cmp_integration.h"
#include "c_abstract_http/event_loop.h"
#include "c_abstract_http/thread_pool.h"
#include "c_abstract_http/c_abstract_http_tls.h"
#include "c_abstract_http/coroutine.h"
#include "c_abstract_http/actor.h"
#include "c_abstract_http/process.h"
#include "c_abstract_http/transport.h"
#include "c_abstract_http/http_raw.h"
#include "c_abstract_http/http_ws.h"
#include "c_abstract_http/http_sse.h"
/* clang-format on */

#endif /* COBOL_ABSTRACT_HTTP_FFI_UMBRELLA_H */
/** @} */
