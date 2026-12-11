/**
 * @file cah_cobol_comm60.c
 * @brief Era-I (`COBOL-60`, `COBOL-61`, `COBOL-61 Extended`, `COBOL-65`)
 *        shared communication block dispatcher (`cah_comm60_exec`).
 * @ingroup cah_cobol_bridge
 */

/* clang-format off */
#include "cah_cobol_bridge.h"
#include <string.h>
/* clang-format on */

/** @brief Era-I opcode 1: initialize global transport + client slot. */
#define CAH_COMM60_OP_INIT 1
/** @brief Era-I opcode 2: create request handle on `req_slot`. */
#define CAH_COMM60_OP_REQ_NEW 2
/** @brief Era-I opcode 3: append HTTP header (`hdr_key`, `hdr_val`). */
#define CAH_COMM60_OP_ADD_HDR 3
/** @brief Era-I opcode 4: send HTTP GET/POST/etc. and copy body. */
#define CAH_COMM60_OP_SEND 4
/** @brief Era-I opcode 5: OAuth 2.0 client_credentials token grant. */
#define CAH_COMM60_OP_OAUTH2 5
/** @brief Era-I opcode 6: WebSocket connect, send, echo/poll, and close. */
#define CAH_COMM60_OP_WS_ROUNDTRIP 6
/** @brief Era-I opcode 7: SSE stream connect, read first event, and close. */
#define CAH_COMM60_OP_SSE_POLL 7
/** @brief Era-I opcode 8: release response/request/client handles. */
#define CAH_COMM60_OP_CLOSE 8

/**
 * @brief Preserves primary error when combining `NO_DISCARD` return codes.
 * @param[in] primary Primary status code.
 * @param[in] secondary Secondary status code.
 * @return `primary` if non-zero, else `secondary`.
 */
static NO_DISCARD c_abstract_http_error_t cah_comm60_keep_err(
    c_abstract_http_error_t primary, c_abstract_http_error_t secondary) {
  return (primary != C_ABSTRACT_HTTP_SUCCESS) ? primary : secondary;
}

/**
 * @brief Reconstructs a 24-byte `cah_handle_wire_t` from Era-I slot + gen.
 * @param[in] kind Handle domain kind.
 * @param[in] slot 1-based slot index.
 * @param[in] gen Slot generation counter.
 * @param[out] out_hdl Reconstructed 24-byte handle wire record.
 * @return C_ABSTRACT_HTTP_SUCCESS or C_ABSTRACT_HTTP_ERR_INVAL.
 */
static NO_DISCARD c_abstract_http_error_t
cah_comm60_pack_hdl(cah_handle_kind_t kind, uint32_t slot, uint32_t gen,
                    cah_handle_wire_t *out_hdl) {
  const char *tag = NULL;
  c_abstract_http_error_t rc = cah_kind_magic_tag(kind, &tag);
  memcpy(out_hdl->tag, tag, 8);
  out_hdl->slot = slot;
  out_hdl->gen = gen;
  memset(out_hdl->raw_ptr, 0, sizeof(out_hdl->raw_ptr));
  return rc;
}

/**
 * @brief Initializes a `cah_buf_desc_wire_t` for a fixed Era-I field.
 * @param[out] out_desc Output buffer descriptor.
 * @param[in] len Explicit length (`0` triggers trailing-space trim).
 * @param[in] cap Total field capacity in bytes.
 * @param[in] trim_mode `0`=exact, `1`=trim spaces.
 * @return C_ABSTRACT_HTTP_SUCCESS.
 */
static NO_DISCARD c_abstract_http_error_t
cah_comm60_init_desc(cah_buf_desc_wire_t *out_desc, uint32_t len, uint32_t cap,
                     uint16_t trim_mode) {
  memcpy(out_desc->tag, "CAHBUF01", 8);
  out_desc->len = len;
  out_desc->cap = cap;
  out_desc->trim_mode = trim_mode;
  out_desc->pad = 0;
  return C_ABSTRACT_HTTP_SUCCESS;
}

/**
 * @brief Writes a `cah_error_wire_t` summary back into `comm`.
 * @param[in,out] comm Target Era-I communication block.
 * @param[in] err Populated error wire record.
 * @return C_ABSTRACT_HTTP_SUCCESS.
 */
static NO_DISCARD c_abstract_http_error_t
cah_comm60_sync_err(cah_comm60_area_t *comm, const cah_error_wire_t *err) {
  comm->err_code = err->code;
  comm->err_category = (int32_t)err->category;
  memcpy(comm->err_msg, err->msg, sizeof(comm->err_msg));
  return C_ABSTRACT_HTTP_SUCCESS;
}

/**
 * @brief Executes `CAH_COMM60_OP_SEND` (`opcode == 4`) on `comm`.
 * @param[in,out] comm Shared Era-I communication block.
 * @param[out] out_err Error wire record.
 * @return C_ABSTRACT_HTTP_SUCCESS or error code.
 */
static NO_DISCARD c_abstract_http_error_t
cah_comm60_do_send(cah_comm60_area_t *comm, cah_error_wire_t *out_err) {
  cah_handle_wire_t cli_h;
  cah_handle_wire_t req_h;
  cah_handle_wire_t res_h;
  cah_buf_desc_wire_t u_desc;
  cah_buf_desc_wire_t b_desc;
  uint32_t st_u32 = 0;
  uint32_t off_u32 = 0;
  int created_temp_req = 0;
  c_abstract_http_error_t rc;
  c_abstract_http_error_t cl_rc;

  rc = cah_comm60_pack_hdl(CAH_KIND_CLIENT, comm->client_slot, comm->client_gen,
                           &cli_h);

  if (comm->req_slot == 0u) {
    rc = cah_comm60_keep_err(
        rc, cah_ffi_request_op(1, &req_h, 0, NULL, NULL, NULL, NULL, out_err));
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return rc;
    }
    created_temp_req = 1;
  } else {
    rc = cah_comm60_keep_err(rc,
                             cah_comm60_pack_hdl(CAH_KIND_REQ, comm->req_slot,
                                                 comm->req_gen, &req_h));
  }

  rc = cah_comm60_keep_err(rc,
                           cah_ffi_request_op(2, &req_h, comm->method_code,
                                              NULL, NULL, NULL, NULL, out_err));
  if (rc == C_ABSTRACT_HTTP_SUCCESS) {
    cl_rc = cah_comm60_init_desc(&u_desc, comm->url_len,
                                 (uint32_t)sizeof(comm->url), 1u);
    rc = cah_comm60_keep_err(cl_rc, cah_ffi_request_op(3, &req_h, 0, &u_desc,
                                                       comm->url, NULL, NULL,
                                                       out_err));
  }
  if (rc == C_ABSTRACT_HTTP_SUCCESS && comm->body_len > 0u) {
    cl_rc = cah_comm60_init_desc(&b_desc, comm->body_len,
                                 (uint32_t)sizeof(comm->body), 0u);
    rc = cah_comm60_keep_err(cl_rc, cah_ffi_request_op(5, &req_h, 0, &b_desc,
                                                       comm->body, NULL, NULL,
                                                       out_err));
  }
  if (rc == C_ABSTRACT_HTTP_SUCCESS) {
    rc = cah_ffi_send(&cli_h, &req_h, 0, &res_h, out_err);
  }
  if (rc == C_ABSTRACT_HTTP_SUCCESS) {
    comm->res_slot = res_h.slot;
    comm->res_gen = res_h.gen;
    rc = cah_ffi_response_op(1, &res_h, &st_u32, NULL, NULL, NULL, NULL,
                             out_err);
    comm->status_code = (int32_t)st_u32;
    cl_rc = cah_comm60_init_desc(&b_desc, 0u, (uint32_t)sizeof(comm->body), 1u);
    rc = cah_comm60_keep_err(
        rc, cah_comm60_keep_err(
                cl_rc, cah_ffi_response_op(3, &res_h, &off_u32, &b_desc,
                                           comm->body, NULL, NULL, out_err)));
    comm->body_len = b_desc.len;
    cl_rc = cah_ffi_response_op(8, &res_h, NULL, NULL, NULL, NULL, NULL, NULL);
    rc = cah_comm60_keep_err(rc, cl_rc);
    comm->res_slot = 0u;
  }

  if (created_temp_req) {
    cl_rc = cah_ffi_request_op(7, &req_h, 0, NULL, NULL, NULL, NULL, NULL);
    rc = cah_comm60_keep_err(rc, cl_rc);
  }
  return rc;
}

NO_DISCARD c_abstract_http_error_t cah_comm60_exec(cah_comm60_area_t *comm) {
  cah_error_wire_t err;
  cah_handle_wire_t cli_h;
  cah_handle_wire_t req_h;
  cah_handle_wire_t aux_h;
  cah_buf_desc_wire_t descs[8];
  char *bufs[8];
  cah_event_wire_t ev;
  size_t i;
  c_abstract_http_error_t rc;
  c_abstract_http_error_t sync_rc;

  if (comm == NULL) {
    return C_ABSTRACT_HTTP_ERR_INVAL;
  }
  if (memcmp(comm->magic, "CAHCOM60", 8) != 0) {
    rc = cah_wire_set_error(&err, CAH_COB_ERR_BAD_TAG, 0, 0, "cah_comm60_exec",
                            "Invalid Era-I CAHCOM60 magic tag");
    sync_rc = cah_comm60_sync_err(comm, &err);
    return cah_comm60_keep_err(C_ABSTRACT_HTTP_ERR_INVAL,
                               cah_comm60_keep_err(rc, sync_rc));
  }

  rc = cah_wire_set_error(&err, 0, 0, 0, "cah_comm60_exec", "OK");
  memset(&cli_h, 0, sizeof(cli_h));
  memset(&req_h, 0, sizeof(req_h));
  memset(&aux_h, 0, sizeof(aux_h));

  switch (comm->opcode) {
  case CAH_COMM60_OP_INIT:
    rc = cah_comm60_keep_err(rc, cah_ffi_global_init(&err));
    if (rc == C_ABSTRACT_HTTP_SUCCESS) {
      memset(&aux_h, 0, sizeof(aux_h));
      rc = cah_ffi_client_create(&aux_h, 1, &cli_h, &err);
      if (rc == C_ABSTRACT_HTTP_SUCCESS) {
        comm->client_slot = cli_h.slot;
        comm->client_gen = cli_h.gen;
      }
    }
    break;

  case CAH_COMM60_OP_REQ_NEW:
    rc = cah_comm60_keep_err(
        rc, cah_ffi_request_op(1, &req_h, 0, NULL, NULL, NULL, NULL, &err));
    if (rc == C_ABSTRACT_HTTP_SUCCESS) {
      comm->req_slot = req_h.slot;
      comm->req_gen = req_h.gen;
    }
    break;

  case CAH_COMM60_OP_ADD_HDR:
    sync_rc = cah_comm60_pack_hdl(CAH_KIND_REQ, comm->req_slot, comm->req_gen,
                                  &req_h);
    sync_rc = cah_comm60_keep_err(
        sync_rc, cah_comm60_init_desc(&descs[0], comm->hdr_key_len,
                                      (uint32_t)sizeof(comm->hdr_key), 1u));
    sync_rc = cah_comm60_keep_err(
        sync_rc, cah_comm60_init_desc(&descs[1], comm->hdr_val_len,
                                      (uint32_t)sizeof(comm->hdr_val), 1u));
    rc = cah_comm60_keep_err(
        sync_rc, cah_ffi_request_op(4, &req_h, 0, &descs[0], comm->hdr_key,
                                    &descs[1], comm->hdr_val, &err));
    break;

  case CAH_COMM60_OP_SEND:
    rc = cah_comm60_keep_err(rc, cah_comm60_do_send(comm, &err));
    break;

  case CAH_COMM60_OP_OAUTH2:
    if (comm->req_slot != 0u) {
      sync_rc = cah_comm60_pack_hdl(CAH_KIND_REQ, comm->req_slot, comm->req_gen,
                                    &req_h);
      sync_rc = cah_comm60_keep_err(
          sync_rc,
          cah_ffi_request_op(7, &req_h, 0, NULL, NULL, NULL, NULL, NULL));
      comm->req_slot = 0u;
      (void)sync_rc;
    }
    rc = cah_comm60_keep_err(
        rc, cah_ffi_request_op(1, &req_h, 0, NULL, NULL, NULL, NULL, &err));
    if (rc == C_ABSTRACT_HTTP_SUCCESS) {
      for (i = 0; i < 8; i++) {
        sync_rc = cah_comm60_init_desc(&descs[i], 0u, 1u, 1u);
        bufs[i] = comm->url;
        (void)sync_rc;
      }
      sync_rc = cah_comm60_init_desc(&descs[0], comm->url_len,
                                     (uint32_t)sizeof(comm->url), 1u);
      bufs[0] = comm->url;
      sync_rc = cah_comm60_keep_err(
          sync_rc, cah_comm60_init_desc(&descs[1], comm->hdr_key_len,
                                        (uint32_t)sizeof(comm->hdr_key), 1u));
      bufs[1] = comm->hdr_key;
      sync_rc = cah_comm60_keep_err(
          sync_rc, cah_comm60_init_desc(&descs[2], comm->hdr_val_len,
                                        (uint32_t)sizeof(comm->hdr_val), 1u));
      bufs[2] = comm->hdr_val;
      sync_rc = cah_comm60_keep_err(
          sync_rc, cah_comm60_init_desc(&descs[3], 0u, 0u, 0u));
      rc = cah_comm60_keep_err(
          sync_rc, cah_ffi_auth_oauth2_op(13, &req_h, 0, descs, bufs, &err));
      if (rc == C_ABSTRACT_HTTP_SUCCESS) {
        comm->req_slot = req_h.slot;
        comm->req_gen = req_h.gen;
        comm->method_code = (int32_t)HTTP_POST;
        comm->body_len = 0u;
        rc = cah_comm60_do_send(comm, &err);
      }
      sync_rc = cah_ffi_request_op(7, &req_h, 0, NULL, NULL, NULL, NULL, NULL);
      rc = cah_comm60_keep_err(rc, sync_rc);
      comm->req_slot = 0u;
    }
    break;

  case CAH_COMM60_OP_WS_ROUNDTRIP:
    sync_rc = cah_comm60_pack_hdl(CAH_KIND_CLIENT, comm->client_slot,
                                  comm->client_gen, &cli_h);
    rc = cah_comm60_keep_err(
        sync_rc,
        cah_ffi_request_op(1, &req_h, 0, NULL, NULL, NULL, NULL, &err));
    if (rc == C_ABSTRACT_HTTP_SUCCESS) {
      sync_rc = cah_comm60_init_desc(&descs[0], comm->url_len,
                                     (uint32_t)sizeof(comm->url), 1u);
      rc = cah_comm60_keep_err(sync_rc,
                               cah_ffi_request_op(3, &req_h, 0, &descs[0],
                                                  comm->url, NULL, NULL, &err));
      if (rc == C_ABSTRACT_HTTP_SUCCESS) {
        sync_rc = cah_comm60_init_desc(&descs[1], 0u, 0u, 0u);
        rc = cah_comm60_keep_err(sync_rc, cah_ffi_ws_op(1, &aux_h, &cli_h,
                                                        &req_h, 1, &descs[1],
                                                        comm->url, NULL, &err));
      }
      if (rc == C_ABSTRACT_HTTP_SUCCESS && comm->body_len > 0u) {
        sync_rc = cah_comm60_init_desc(&descs[2], comm->body_len,
                                       (uint32_t)sizeof(comm->body), 0u);
        rc = cah_comm60_keep_err(
            sync_rc, cah_ffi_ws_op(6, &aux_h, &cli_h, &req_h,
                                   (int32_t)C_ABSTRACT_HTTP_WS_OPCODE_TEXT,
                                   &descs[2], comm->body, NULL, &err));
      }
      if (rc == C_ABSTRACT_HTTP_SUCCESS) {
        rc =
            cah_ffi_ws_op(3, &aux_h, &cli_h, &req_h, 1, NULL, NULL, NULL, &err);
      }
      if (rc == C_ABSTRACT_HTTP_SUCCESS) {
        sync_rc = cah_comm60_init_desc(&descs[3], 0u,
                                       (uint32_t)sizeof(comm->body), 1u);
        rc = cah_comm60_keep_err(sync_rc, cah_ffi_ws_op(8, &aux_h, NULL, NULL,
                                                        0, &descs[3],
                                                        comm->body, &ev, &err));
        if (rc == C_ABSTRACT_HTTP_SUCCESS) {
          comm->body_len = descs[3].len;
          comm->status_code = 101;
        }
      }
      sync_rc =
          cah_ffi_ws_op(9, &aux_h, NULL, &req_h, 1000, NULL, NULL, NULL, NULL);
      sync_rc = cah_comm60_keep_err(
          sync_rc,
          cah_ffi_ws_op(10, &aux_h, NULL, &req_h, 0, NULL, NULL, NULL, NULL));
      sync_rc = cah_comm60_keep_err(
          sync_rc,
          cah_ffi_request_op(7, &req_h, 0, NULL, NULL, NULL, NULL, NULL));
      (void)sync_rc;
    }
    break;

  case CAH_COMM60_OP_SSE_POLL:
    sync_rc = cah_comm60_pack_hdl(CAH_KIND_CLIENT, comm->client_slot,
                                  comm->client_gen, &cli_h);
    rc = cah_comm60_keep_err(
        sync_rc,
        cah_ffi_request_op(1, &req_h, 0, NULL, NULL, NULL, NULL, &err));
    if (rc == C_ABSTRACT_HTTP_SUCCESS) {
      sync_rc = cah_comm60_init_desc(&descs[0], comm->url_len,
                                     (uint32_t)sizeof(comm->url), 1u);
      rc = cah_comm60_keep_err(sync_rc,
                               cah_ffi_request_op(3, &req_h, 0, &descs[0],
                                                  comm->url, NULL, NULL, &err));
      if (rc == C_ABSTRACT_HTTP_SUCCESS) {
        sync_rc = cah_comm60_init_desc(&descs[1], 0u, 0u, 0u);
        rc = cah_comm60_keep_err(
            sync_rc, cah_ffi_sse_op(1, &aux_h, &cli_h, &req_h, 0, &descs[1],
                                    comm->url, NULL, &err));
      }
      if (rc == C_ABSTRACT_HTTP_SUCCESS) {
        rc = cah_ffi_sse_op(2, &aux_h, &cli_h, &req_h, 1, NULL, NULL, NULL,
                            &err);
      }
      if (rc == C_ABSTRACT_HTTP_SUCCESS) {
        sync_rc = cah_comm60_init_desc(&descs[2], 0u,
                                       (uint32_t)sizeof(comm->body), 1u);
        rc = cah_comm60_keep_err(
            sync_rc, cah_ffi_sse_op(4, &aux_h, NULL, NULL, 0, &descs[2],
                                    comm->body, &ev, &err));
        if (rc == C_ABSTRACT_HTTP_SUCCESS) {
          comm->body_len = descs[2].len;
          comm->status_code = 200;
        }
      }
      sync_rc =
          cah_ffi_sse_op(5, &aux_h, NULL, &req_h, 0, NULL, NULL, NULL, NULL);
      sync_rc = cah_comm60_keep_err(
          sync_rc,
          cah_ffi_request_op(7, &req_h, 0, NULL, NULL, NULL, NULL, NULL));
      (void)sync_rc;
    }
    break;

  case CAH_COMM60_OP_CLOSE:
    if (comm->req_slot != 0u) {
      sync_rc = cah_comm60_pack_hdl(CAH_KIND_REQ, comm->req_slot, comm->req_gen,
                                    &req_h);
      sync_rc = cah_comm60_keep_err(
          sync_rc,
          cah_ffi_request_op(7, &req_h, 0, NULL, NULL, NULL, NULL, &err));
      comm->req_slot = 0u;
      (void)sync_rc;
    }
    if (comm->client_slot != 0u) {
      sync_rc = cah_comm60_pack_hdl(CAH_KIND_CLIENT, comm->client_slot,
                                    comm->client_gen, &cli_h);
      rc = cah_comm60_keep_err(sync_rc, cah_ffi_client_destroy(&cli_h, &err));
      comm->client_slot = 0u;
    }
    sync_rc = cah_ffi_global_cleanup(NULL);
    (void)sync_rc;
    break;

  default:
    sync_rc = cah_wire_set_error(&err, -1, 0, 0, "cah_comm60_exec",
                                 "Unsupported Era-I comm60 opcode");
    rc = cah_comm60_keep_err(C_ABSTRACT_HTTP_ERR_INVAL, sync_rc);
    break;
  }

  sync_rc = cah_comm60_sync_err(comm, &err);
  return cah_comm60_keep_err(rc, sync_rc);
}
