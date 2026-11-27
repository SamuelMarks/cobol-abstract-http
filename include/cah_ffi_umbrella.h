/**
 * @file cah_ffi_umbrella.h
 * @brief Umbrella C89 header exposing the complete c-abstract-http API surface
 *        (including RFC 6455 WebSockets, W3C SSE, OAuth 2.0, and Modalities)
 *        for deterministic COBOL FFI binding generation via cdd-c.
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

/* clang-format off */
#include "c_abstract_http/c_abstract_http.h"
/* clang-format on */

#endif /* COBOL_ABSTRACT_HTTP_FFI_UMBRELLA_H */
/** @} */
