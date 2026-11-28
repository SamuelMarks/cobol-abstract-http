/**
 * @file cah_cobol_registry.c
 * @brief Thread-safe, generation-counted C89 handle registry and OOM-injectable
 *        allocator implementation for cobol-abstract-http.
 * @ingroup cah_cobol_bridge
 */

/* clang-format off */
#include "cah_cobol_bridge.h"
#include <stdlib.h>
#include <string.h>
/* clang-format on */

/**
 * @brief Internal slot entry in the generation-counted handle registry.
 */
typedef struct cah_registry_slot {
  void *c_obj;            /**< Registered C object pointer (`NULL` if free) */
  uint32_t generation;    /**< Monotonic generation counter (`>= 1`) */
  cah_handle_kind_t kind; /**< Active domain handle kind (`CAH_KIND_*`) */
  int in_use;             /**< Non-zero while slot holds a live handle */
} cah_registry_slot_t;

/** @brief Deterministic OOM countdown (`> 0` decrements on each alloc). */
static int g_cah_alloc_fail_countdown = 0;

/** @brief Dynamic array of handle registry slots. */
static cah_registry_slot_t *g_cah_slots = NULL;

/** @brief Current allocated slot capacity in `g_cah_slots`. */
static uint32_t g_cah_slot_cap = 0;

/** @brief Optional mutex protecting `g_cah_slots` across worker threads. */
static struct AbstractHttpMutex *g_cah_reg_mutex = NULL;

/** @brief Canonical 8-byte magic tags indexed by `cah_handle_kind_t`. */
static const char *const k_cah_magic_tags[23] = {
    "CAHNON00", "CAHCFG01", "CAHCLI01", "CAHREQ01", "CAHRES01", "CAHHDR01",
    "CAHJAR01", "CAHPRT01", "CAHMUL01", "CAHFUT01", "CAHWS001", "CAHSSE01",
    "CAHLOP01", "CAHPOL01", "CAHMTX01", "CAHCND01", "CAHTLS01", "CAHCOR01",
    "CAHBUS01", "CAHACT01", "CAHPRC01", "CAHPIP01", "CAHCMP01"};

/**
 * @brief Combines primary and secondary cleanup errors without discarding
 *        `NO_DISCARD` return values.
 * @param[in] primary Primary status code.
 * @param[in] secondary Secondary cleanup status code.
 * @return `primary` if non-zero, otherwise `secondary`.
 */
static NO_DISCARD c_abstract_http_error_t cah_reg_keep_err(
    c_abstract_http_error_t primary, c_abstract_http_error_t secondary) {
  return (primary != C_ABSTRACT_HTTP_SUCCESS) ? primary : secondary;
}

/**
 * @brief Acquires the registry mutex when initialized.
 * @return C_ABSTRACT_HTTP_SUCCESS or lock error.
 */
static NO_DISCARD c_abstract_http_error_t cah_reg_lock(void) {
  if (g_cah_reg_mutex != NULL) {
    return abstract_http_mutex_lock(g_cah_reg_mutex);
  }
  return C_ABSTRACT_HTTP_SUCCESS;
}

/**
 * @brief Releases the registry mutex when initialized.
 * @return C_ABSTRACT_HTTP_SUCCESS or unlock error.
 */
static NO_DISCARD c_abstract_http_error_t cah_reg_unlock(void) {
  if (g_cah_reg_mutex != NULL) {
    return abstract_http_mutex_unlock(g_cah_reg_mutex);
  }
  return C_ABSTRACT_HTTP_SUCCESS;
}

NO_DISCARD c_abstract_http_error_t
cah_bridge_set_alloc_fail_countdown(int countdown) {
  g_cah_alloc_fail_countdown = countdown;
  return C_ABSTRACT_HTTP_SUCCESS;
}

NO_DISCARD c_abstract_http_error_t cah_bridge_alloc(size_t size,
                                                    void **out_ptr) {
  void *p;
  if (out_ptr == NULL || size == 0) {
    return C_ABSTRACT_HTTP_ERR_INVAL;
  }
  *out_ptr = NULL;
  p = (g_cah_alloc_fail_countdown > 0 && --g_cah_alloc_fail_countdown == 0)
          ? NULL
          : calloc(1, size);
  if (p == NULL) {
    return C_ABSTRACT_HTTP_ERR_NOMEM;
  }
  *out_ptr = p;
  return C_ABSTRACT_HTTP_SUCCESS;
}

NO_DISCARD c_abstract_http_error_t cah_bridge_realloc(void *ptr,
                                                      size_t new_size,
                                                      void **out_ptr) {
  void *p;
  if (out_ptr == NULL || new_size == 0) {
    return C_ABSTRACT_HTTP_ERR_INVAL;
  }
  *out_ptr = NULL;
  p = (g_cah_alloc_fail_countdown > 0 && --g_cah_alloc_fail_countdown == 0)
          ? NULL
          : realloc(ptr, new_size);
  if (p == NULL) {
    return C_ABSTRACT_HTTP_ERR_NOMEM;
  }
  *out_ptr = p;
  return C_ABSTRACT_HTTP_SUCCESS;
}

NO_DISCARD c_abstract_http_error_t cah_bridge_free(void *ptr) {
  if (ptr != NULL) {
    free(ptr);
  }
  return C_ABSTRACT_HTTP_SUCCESS;
}

NO_DISCARD c_abstract_http_error_t cah_kind_magic_tag(cah_handle_kind_t kind,
                                                      const char **out_tag) {
  if (out_tag == NULL || (int)kind < (int)CAH_KIND_CONFIG ||
      (int)kind > (int)CAH_KIND_CMP) {
    return C_ABSTRACT_HTTP_ERR_INVAL;
  }
  *out_tag = k_cah_magic_tags[(int)kind];
  return C_ABSTRACT_HTTP_SUCCESS;
}

/**
 * @brief Ensures `g_cah_slots` has at least `min_cap` allocated entries.
 * @param[in] min_cap Required minimum slot capacity.
 * @return C_ABSTRACT_HTTP_SUCCESS or C_ABSTRACT_HTTP_ERR_NOMEM.
 */
static NO_DISCARD c_abstract_http_error_t
cah_reg_ensure_capacity(uint32_t min_cap) {
  uint32_t new_cap;
  uint32_t i;
  void *raw_mem = NULL;
  cah_registry_slot_t *grown;
  c_abstract_http_error_t rc;

  if (g_cah_slot_cap >= min_cap) {
    return C_ABSTRACT_HTTP_SUCCESS;
  }
  new_cap = (min_cap > 64u) ? min_cap : 64u;
  rc = cah_bridge_realloc(
      g_cah_slots, (size_t)new_cap * sizeof(cah_registry_slot_t), &raw_mem);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    return rc;
  }
  grown = (cah_registry_slot_t *)raw_mem;
  for (i = g_cah_slot_cap; i < new_cap; i++) {
    grown[i].c_obj = NULL;
    grown[i].generation = 1u;
    grown[i].kind = CAH_KIND_NONE;
    grown[i].in_use = 0;
  }
  g_cah_slots = grown;
  g_cah_slot_cap = new_cap;
  return C_ABSTRACT_HTTP_SUCCESS;
}

NO_DISCARD c_abstract_http_error_t cah_registry_init(void) {
  c_abstract_http_error_t rc;
  c_abstract_http_error_t lrc;
  if (g_cah_reg_mutex == NULL) {
    rc = (g_cah_alloc_fail_countdown > 0 && --g_cah_alloc_fail_countdown == 0)
             ? C_ABSTRACT_HTTP_ERR_NOMEM
             : abstract_http_mutex_init(&g_cah_reg_mutex);
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      return rc;
    }
  }
  lrc = cah_reg_lock();
  rc = cah_reg_keep_err(lrc, cah_reg_ensure_capacity(64u));
  return cah_reg_keep_err(rc, cah_reg_unlock());
}

NO_DISCARD c_abstract_http_error_t cah_registry_shutdown(void) {
  c_abstract_http_error_t rc = C_ABSTRACT_HTTP_SUCCESS;
  if (g_cah_slots != NULL) {
    rc = cah_reg_keep_err(rc, cah_bridge_free(g_cah_slots));
    g_cah_slots = NULL;
    g_cah_slot_cap = 0;
  }
  if (g_cah_reg_mutex != NULL) {
    rc = cah_reg_keep_err(rc, abstract_http_mutex_free(g_cah_reg_mutex));
    g_cah_reg_mutex = NULL;
  }
  return rc;
}

NO_DISCARD c_abstract_http_error_t
cah_registry_register(cah_handle_kind_t kind, void *c_obj,
                      cah_handle_wire_t *out_hdl, cah_error_wire_t *out_err) {
  const char *tag_str = NULL;
  uint32_t idx;
  uint32_t chosen = 0;
  int found = 0;
  void *ptr_copy;
  c_abstract_http_error_t rc;
  c_abstract_http_error_t wrc;

  if (c_obj == NULL || out_hdl == NULL) {
    wrc = cah_wire_set_error(out_err, CAH_COB_ERR_NULL_HANDLE, 0, 0,
                             "cah_registry_register",
                             "NULL C object or output handle");
    return cah_reg_keep_err(C_ABSTRACT_HTTP_ERR_INVAL, wrc);
  }
  rc = cah_kind_magic_tag(kind, &tag_str);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    wrc = cah_wire_set_error(out_err, -1, 0, 0, "cah_registry_register",
                             "Invalid handle kind");
    return cah_reg_keep_err(rc, wrc);
  }

  if (g_cah_slots == NULL) {
    rc = cah_registry_init();
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      wrc = cah_wire_set_error(out_err, CAH_COB_ERR_REGISTRY_FULL, 0, 0,
                               "cah_registry_register",
                               "Registry initialization OOM");
      return cah_reg_keep_err(rc, wrc);
    }
  }

  rc = cah_reg_lock();

  for (idx = 0; idx < g_cah_slot_cap; idx++) {
    if (!g_cah_slots[idx].in_use) {
      chosen = idx;
      found = 1;
      break;
    }
  }

  if (!found) {
    uint32_t old_cap = g_cah_slot_cap;
    rc = cah_reg_keep_err(rc, cah_reg_ensure_capacity(old_cap * 2u));
    if (rc != C_ABSTRACT_HTTP_SUCCESS) {
      c_abstract_http_error_t urc = cah_reg_unlock();
      wrc = cah_wire_set_error(out_err, CAH_COB_ERR_REGISTRY_FULL, 0, 0,
                               "cah_registry_register",
                               "Handle registry growth OOM");
      return cah_reg_keep_err(rc, cah_reg_keep_err(urc, wrc));
    }
    chosen = old_cap;
  }

  g_cah_slots[chosen].c_obj = c_obj;
  g_cah_slots[chosen].kind = kind;
  g_cah_slots[chosen].in_use = 1;

  memcpy(out_hdl->tag, tag_str, 8);
  out_hdl->slot = chosen + 1u;
  out_hdl->gen = g_cah_slots[chosen].generation;
  memset(out_hdl->raw_ptr, 0, sizeof(out_hdl->raw_ptr));
  ptr_copy = c_obj;
  memcpy(out_hdl->raw_ptr, &ptr_copy, sizeof(ptr_copy));

  wrc = cah_wire_set_error(out_err, 0, 0, 0, "cah_registry_register", "OK");
  rc = cah_reg_keep_err(rc, cah_reg_unlock());
  return cah_reg_keep_err(rc, wrc);
}

NO_DISCARD c_abstract_http_error_t cah_registry_resolve(
    const cah_handle_wire_t *hdl, cah_handle_kind_t expected_kind,
    void **out_obj, cah_error_wire_t *out_err) {
  const char *expected_tag = NULL;
  uint32_t idx;
  c_abstract_http_error_t rc;
  c_abstract_http_error_t wrc;

  if (out_obj == NULL) {
    return C_ABSTRACT_HTTP_ERR_INVAL;
  }
  *out_obj = NULL;

  if (hdl == NULL) {
    wrc = cah_wire_set_error(out_err, CAH_COB_ERR_NULL_HANDLE, 0, 0,
                             "cah_registry_resolve", "NULL handle pointer");
    return cah_reg_keep_err(C_ABSTRACT_HTTP_ERR_INVAL, wrc);
  }

  rc = cah_kind_magic_tag(expected_kind, &expected_tag);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    wrc = cah_wire_set_error(out_err, -1, 0, 0, "cah_registry_resolve",
                             "Invalid expected handle kind");
    return cah_reg_keep_err(rc, wrc);
  }

  if (memcmp(hdl->tag, expected_tag, 8) != 0) {
    wrc = cah_wire_set_error(out_err, CAH_COB_ERR_BAD_TAG, 0, 0,
                             "cah_registry_resolve",
                             "8-byte magic handle tag mismatch");
    return cah_reg_keep_err(C_ABSTRACT_HTTP_ERR_INVAL, wrc);
  }

  if (hdl->slot == 0u || hdl->gen == 0u) {
    wrc = cah_wire_set_error(out_err, CAH_COB_ERR_NULL_HANDLE, 0, 0,
                             "cah_registry_resolve",
                             "Uninitialized handle slot or generation");
    return cah_reg_keep_err(C_ABSTRACT_HTTP_ERR_INVAL, wrc);
  }

  rc = cah_reg_lock();

  idx = hdl->slot - 1u;
  if (g_cah_slots == NULL || idx >= g_cah_slot_cap) {
    c_abstract_http_error_t urc = cah_reg_unlock();
    wrc = cah_wire_set_error(out_err, CAH_COB_ERR_NULL_HANDLE, 0, 0,
                             "cah_registry_resolve",
                             "Handle slot out of registry bounds");
    return cah_reg_keep_err(C_ABSTRACT_HTTP_ERR_INVAL,
                            cah_reg_keep_err(rc, cah_reg_keep_err(urc, wrc)));
  }

  if (!g_cah_slots[idx].in_use || g_cah_slots[idx].generation != hdl->gen) {
    c_abstract_http_error_t urc = cah_reg_unlock();
    wrc = cah_wire_set_error(out_err, CAH_COB_ERR_STALE_GEN, 0, 0,
                             "cah_registry_resolve",
                             "Stale handle generation (use-after-free)");
    return cah_reg_keep_err(C_ABSTRACT_HTTP_ERR_INVAL,
                            cah_reg_keep_err(rc, cah_reg_keep_err(urc, wrc)));
  }

  if (g_cah_slots[idx].kind != expected_kind) {
    c_abstract_http_error_t urc = cah_reg_unlock();
    wrc = cah_wire_set_error(out_err, CAH_COB_ERR_BAD_TAG, 0, 0,
                             "cah_registry_resolve",
                             "Registered slot kind mismatch");
    return cah_reg_keep_err(C_ABSTRACT_HTTP_ERR_INVAL,
                            cah_reg_keep_err(rc, cah_reg_keep_err(urc, wrc)));
  }

  *out_obj = g_cah_slots[idx].c_obj;
  return cah_reg_keep_err(rc, cah_reg_unlock());
}

NO_DISCARD c_abstract_http_error_t
cah_registry_unregister(cah_handle_wire_t *hdl, cah_handle_kind_t expected_kind,
                        void **out_obj, cah_error_wire_t *out_err) {
  const char *expected_tag = NULL;
  uint32_t idx;
  c_abstract_http_error_t rc;
  c_abstract_http_error_t wrc;

  if (out_obj == NULL) {
    return C_ABSTRACT_HTTP_ERR_INVAL;
  }
  *out_obj = NULL;

  if (hdl == NULL) {
    wrc = cah_wire_set_error(out_err, CAH_COB_ERR_NULL_HANDLE, 0, 0,
                             "cah_registry_unregister", "NULL handle pointer");
    return cah_reg_keep_err(C_ABSTRACT_HTTP_ERR_INVAL, wrc);
  }

  rc = cah_kind_magic_tag(expected_kind, &expected_tag);
  if (rc != C_ABSTRACT_HTTP_SUCCESS) {
    wrc = cah_wire_set_error(out_err, -1, 0, 0, "cah_registry_unregister",
                             "Invalid expected handle kind");
    return cah_reg_keep_err(rc, wrc);
  }

  if (memcmp(hdl->tag, expected_tag, 8) != 0) {
    wrc = cah_wire_set_error(out_err, CAH_COB_ERR_BAD_TAG, 0, 0,
                             "cah_registry_unregister",
                             "8-byte magic handle tag mismatch");
    return cah_reg_keep_err(C_ABSTRACT_HTTP_ERR_INVAL, wrc);
  }

  if (hdl->slot == 0u || hdl->gen == 0u) {
    wrc = cah_wire_set_error(out_err, CAH_COB_ERR_STALE_GEN, 0, 0,
                             "cah_registry_unregister",
                             "Handle already freed or uninitialized");
    return cah_reg_keep_err(C_ABSTRACT_HTTP_ERR_INVAL, wrc);
  }

  rc = cah_reg_lock();

  idx = hdl->slot - 1u;
  if (g_cah_slots == NULL || idx >= g_cah_slot_cap ||
      !g_cah_slots[idx].in_use || g_cah_slots[idx].generation != hdl->gen) {
    c_abstract_http_error_t urc = cah_reg_unlock();
    wrc = cah_wire_set_error(out_err, CAH_COB_ERR_STALE_GEN, 0, 0,
                             "cah_registry_unregister",
                             "Double-free or stale handle generation");
    return cah_reg_keep_err(C_ABSTRACT_HTTP_ERR_INVAL,
                            cah_reg_keep_err(rc, cah_reg_keep_err(urc, wrc)));
  }

  if (g_cah_slots[idx].kind != expected_kind) {
    c_abstract_http_error_t urc = cah_reg_unlock();
    wrc = cah_wire_set_error(out_err, CAH_COB_ERR_BAD_TAG, 0, 0,
                             "cah_registry_unregister",
                             "Registered slot kind mismatch");
    return cah_reg_keep_err(C_ABSTRACT_HTTP_ERR_INVAL,
                            cah_reg_keep_err(rc, cah_reg_keep_err(urc, wrc)));
  }

  *out_obj = g_cah_slots[idx].c_obj;
  g_cah_slots[idx].c_obj = NULL;
  g_cah_slots[idx].in_use = 0;
  g_cah_slots[idx].kind = CAH_KIND_NONE;
  g_cah_slots[idx].generation++;

  hdl->slot = 0u;
  memset(hdl->raw_ptr, 0, sizeof(hdl->raw_ptr));

  wrc = cah_wire_set_error(out_err, 0, 0, 0, "cah_registry_unregister", "OK");
  rc = cah_reg_keep_err(rc, cah_reg_unlock());
  return cah_reg_keep_err(rc, wrc);
}
