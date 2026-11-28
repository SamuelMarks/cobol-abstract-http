/**
 * @file test_abi_layout.c
 * @brief Cross-language C89 ABI `sizeof(...)` and `offsetof(...)` oracle
 *        queried at runtime by `tests/cobol/TGENABI.cbl`.
 * @ingroup cah_cobol_bridge
 */

/* clang-format off */
#include "cah_cobol_bridge.h"
#include <stddef.h>
#include <stdio.h>
#include <string.h>
#ifdef _WIN32
#include <direct.h>
#define cah_mkdir(p) _mkdir(p)
#else
#include <sys/stat.h>
#define cah_mkdir(p) mkdir((p), 0755)
#endif
/* clang-format on */

/**
 * @brief Writes a single-file manifest (`tools/CAHCOVR.cbl`) and creates
 *        `build-cov/cobol-inst` for `TTOOLS.cbl`.
 * @param[in] manifest_path NUL-terminated path to write.
 * @return C_ABSTRACT_HTTP_SUCCESS or C_ABSTRACT_HTTP_ERR_IO.
 */
NO_DISCARD C_ABSTRACT_HTTP_API c_abstract_http_error_t
cah_test_write_tiny_manifest(const char *manifest_path);

/**
 * @brief Queries the native C `sizeof(...)` for struct selector `struct_id`.
 * @param[in] struct_id Struct identifier (`1..32`).
 * @param[out] out_size Receives exact byte size.
 * @return C_ABSTRACT_HTTP_SUCCESS or C_ABSTRACT_HTTP_ERR_INVAL.
 */
NO_DISCARD C_ABSTRACT_HTTP_API c_abstract_http_error_t
cah_test_abi_sizeof(int32_t struct_id, uint32_t *out_size);

/**
 * @brief Queries the native C `offsetof(...)` for `(struct_id, field_id)`.
 * @param[in] struct_id Struct identifier.
 * @param[in] field_id Field identifier within `struct_id`.
 * @param[out] out_offset Receives exact byte offset from struct base.
 * @return C_ABSTRACT_HTTP_SUCCESS or C_ABSTRACT_HTTP_ERR_INVAL.
 */
NO_DISCARD C_ABSTRACT_HTTP_API c_abstract_http_error_t cah_test_abi_offsetof(
    int32_t struct_id, int32_t field_id, uint32_t *out_offset);

/**
 * @brief Computes exact byte offset `member_ptr - base_ptr` for COBOL records.
 * @param[in] base_ptr Address of enclosing `01` COBOL record.
 * @param[in] member_ptr Address of elementary/group member inside `base_ptr`.
 * @param[out] out_offset Receives measured byte offset.
 * @return C_ABSTRACT_HTTP_SUCCESS or C_ABSTRACT_HTTP_ERR_INVAL.
 */
NO_DISCARD C_ABSTRACT_HTTP_API c_abstract_http_error_t cah_test_abi_ptr_diff(
    const void *base_ptr, const void *member_ptr, uint32_t *out_offset);

NO_DISCARD c_abstract_http_error_t cah_test_abi_sizeof(int32_t struct_id,
                                                       uint32_t *out_size) {
  if (out_size == NULL) {
    return C_ABSTRACT_HTTP_ERR_INVAL;
  }
  switch (struct_id) {
  case 1:
    *out_size = (uint32_t)sizeof(struct HttpHeader);
    break;
  case 2:
    *out_size = (uint32_t)sizeof(struct HttpHeaders);
    break;
  case 3:
    *out_size = (uint32_t)sizeof(struct HttpCookie);
    break;
  case 4:
    *out_size = (uint32_t)sizeof(struct HttpCookieJar);
    break;
  case 5:
    *out_size = (uint32_t)sizeof(struct HttpPart);
    break;
  case 6:
    *out_size = (uint32_t)sizeof(struct HttpParts);
    break;
  case 7:
    *out_size = (uint32_t)sizeof(struct HttpRequest);
    break;
  case 8:
    *out_size = (uint32_t)sizeof(struct HttpResponse);
    break;
  case 9:
    *out_size = (uint32_t)sizeof(struct HttpConfig);
    break;
  case 10:
    *out_size = (uint32_t)sizeof(struct HttpClient);
    break;
  case 11:
    *out_size = (uint32_t)sizeof(struct HttpMultiRequest);
    break;
  case 12:
    *out_size = (uint32_t)sizeof(struct HttpFuture);
    break;
  case 13:
    *out_size = (uint32_t)sizeof(struct c_abstract_http_ws_config);
    break;
  case 14:
    *out_size = (uint32_t)sizeof(struct c_abstract_http_ws_event);
    break;
  case 15:
    *out_size = (uint32_t)sizeof(struct c_abstract_http_sse_config);
    break;
  case 16:
    *out_size = (uint32_t)sizeof(struct c_abstract_http_sse_event);
    break;
  case 17:
    *out_size = (uint32_t)sizeof(struct CmpAppConfig);
    break;
  case 18:
    *out_size = (uint32_t)sizeof(struct CmpProgressBinding);
    break;
  case 19:
    *out_size = (uint32_t)sizeof(cah_error_wire_t);
    break;
  case 20:
    *out_size = (uint32_t)sizeof(cah_handle_wire_t);
    break;
  case 21:
    *out_size = (uint32_t)sizeof(cah_buf_desc_wire_t);
    break;
  case 22:
    *out_size = (uint32_t)sizeof(cah_comm60_area_t);
    break;
  case 23:
    *out_size = (uint32_t)sizeof(cah_event_wire_t);
    break;
  default:
    return C_ABSTRACT_HTTP_ERR_INVAL;
  }
  return C_ABSTRACT_HTTP_SUCCESS;
}

NO_DISCARD c_abstract_http_error_t cah_test_abi_offsetof(int32_t struct_id,
                                                         int32_t field_id,
                                                         uint32_t *out_offset) {
  if (out_offset == NULL) {
    return C_ABSTRACT_HTTP_ERR_INVAL;
  }
  if (struct_id == 7) { /* HttpRequest */
    if (field_id == 1) {
      *out_offset = (uint32_t)offsetof(struct HttpRequest, url);
      return C_ABSTRACT_HTTP_SUCCESS;
    }
    if (field_id == 2) {
      *out_offset = (uint32_t)offsetof(struct HttpRequest, method);
      return C_ABSTRACT_HTTP_SUCCESS;
    }
    if (field_id == 3) {
      *out_offset = (uint32_t)offsetof(struct HttpRequest, body_len);
      return C_ABSTRACT_HTTP_SUCCESS;
    }
  } else if (struct_id == 8) { /* HttpResponse */
    if (field_id == 1) {
      *out_offset = (uint32_t)offsetof(struct HttpResponse, status_code);
      return C_ABSTRACT_HTTP_SUCCESS;
    }
    if (field_id == 2) {
      *out_offset = (uint32_t)offsetof(struct HttpResponse, body_len);
      return C_ABSTRACT_HTTP_SUCCESS;
    }
  } else if (struct_id == 14) { /* c_abstract_http_ws_event */
    if (field_id == 1) {
      *out_offset = (uint32_t)offsetof(struct c_abstract_http_ws_event, opcode);
      return C_ABSTRACT_HTTP_SUCCESS;
    }
    if (field_id == 2) {
      *out_offset =
          (uint32_t)offsetof(struct c_abstract_http_ws_event, payload_len);
      return C_ABSTRACT_HTTP_SUCCESS;
    }
  } else if (struct_id == 16) { /* c_abstract_http_sse_event */
    if (field_id == 1) {
      *out_offset = (uint32_t)offsetof(struct c_abstract_http_sse_event, event);
      return C_ABSTRACT_HTTP_SUCCESS;
    }
    if (field_id == 2) {
      *out_offset =
          (uint32_t)offsetof(struct c_abstract_http_sse_event, data_len);
      return C_ABSTRACT_HTTP_SUCCESS;
    }
  } else if (struct_id == 19) { /* cah_error_wire_t */
    if (field_id == 1) {
      *out_offset = (uint32_t)offsetof(cah_error_wire_t, code);
      return C_ABSTRACT_HTTP_SUCCESS;
    }
    if (field_id == 2) {
      *out_offset = (uint32_t)offsetof(cah_error_wire_t, category);
      return C_ABSTRACT_HTTP_SUCCESS;
    }
    if (field_id == 3) {
      *out_offset = (uint32_t)offsetof(cah_error_wire_t, http_status);
      return C_ABSTRACT_HTTP_SUCCESS;
    }
    if (field_id == 4) {
      *out_offset = (uint32_t)offsetof(cah_error_wire_t, op);
      return C_ABSTRACT_HTTP_SUCCESS;
    }
    if (field_id == 5) {
      *out_offset = (uint32_t)offsetof(cah_error_wire_t, msg);
      return C_ABSTRACT_HTTP_SUCCESS;
    }
  }
  return C_ABSTRACT_HTTP_ERR_INVAL;
}

NO_DISCARD c_abstract_http_error_t cah_test_abi_ptr_diff(const void *base_ptr,
                                                         const void *member_ptr,
                                                         uint32_t *out_offset) {
  const unsigned char *b = (const unsigned char *)base_ptr;
  const unsigned char *m = (const unsigned char *)member_ptr;
  if (b == NULL || m == NULL || out_offset == NULL || m < b) {
    return C_ABSTRACT_HTTP_ERR_INVAL;
  }
  *out_offset = (uint32_t)(m - b);
  return C_ABSTRACT_HTTP_SUCCESS;
}

NO_DISCARD c_abstract_http_error_t
cah_test_write_tiny_manifest(const char *manifest_path) {
  FILE *fp;
  int ign_mk;
  if (manifest_path == NULL) {
    return C_ABSTRACT_HTTP_ERR_INVAL;
  }
  ign_mk = cah_mkdir("build-cov");
  ign_mk = cah_mkdir("build-cov/cobol-inst");
  (void)ign_mk;
  fp = fopen(manifest_path, "wb");
  if (fp == NULL) {
    return C_ABSTRACT_HTTP_ERR_IO;
  }
  fputs("tools/CAHCOVR.cbl\n", fp);
  fclose(fp);
  return C_ABSTRACT_HTTP_SUCCESS;
}
