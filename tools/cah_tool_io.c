/**
 * @file cah_tool_io.c
 * @brief Strict ISO C89 implementation of COBOL documentation, strong-typing,
 *        zero-panic static analysis, source coverage instrumentation, runtime
 *        probe recording, and 100% coverage verification.
 * @ingroup cah_tool_io
 */

/* clang-format off */
#include "cah_tool_io.h"
#include <ctype.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
/* clang-format on */

/** @brief Maximum stored Era-I header names/prefixes per file. */
#define CAH_MAX_META_NAMES 64
/** @brief Maximum `PROCEDURE DIVISION USING` parameters per unit. */
#define CAH_MAX_PARAMS 32
/** @brief Maximum identifier token length for static analyzers. */
#define CAH_TOK_LEN 64
/** @brief Maximum token length for source instrumenter (literals included). */
#define CAH_INST_TOK_LEN 256
/** @brief Maximum supported probe IDs across a repository run. */
#define CAH_MAX_PROBES 16384
/** @brief Maximum nested `IF` depth tracked per compilation unit. */
#define CAH_MAX_IF_DEPTH 32

/** @brief Active manifest file path (empty selects default). */
static char g_manifest_path[512] = "";
/** @brief Active coverage probe TSV path (empty checks env/default). */
static char g_probes_path[512] = "";
/** @brief Active coverage binary hit path (empty checks env/default). */
static char g_cov_data_path[512] = "";
/** @brief Non-zero suppresses violation stderr messages during negative tests.
 */
static int g_quiet_mode = 0;
/** @brief Per-process seen-probe bitmap avoiding duplicate disk writes. */
static unsigned char g_cov_seen[CAH_MAX_PROBES];
/** @brief Separate bitmap mirroring hits to `$CAH_COV_DATA_FILE` during tests.
 */
static unsigned char g_cov_env_seen[CAH_MAX_PROBES];

/**
 * @brief Per-file mutable parser state for `cah_tool_check_doc_buf`.
 */
typedef struct cah_doc_parse_state {
  int has_file;                                     /**< File tag seen */
  int has_brief;                                    /**< Brief tag seen */
  int has_mod;                                      /**< Module tag seen */
  int pend_mod;                                     /**< Pending module tag */
  int pend_class;                                   /**< Pending class tag */
  int pend_record;                                  /**< Pending record tag */
  int pend_typedef;                                 /**< Pending typedef tag */
  int pend_field;                                   /**< Pending field tag */
  int pend_subprog;                                 /**< Pending subprog tag */
  int pend_method;                                  /**< Pending method tag */
  int pend_func;                                    /**< Pending function tag */
  int pend_section;                                 /**< Pending section tag */
  int pend_para;                                    /**< Pending para tag */
  int pend_return;                                  /**< Pending return tag */
  int pend_errors;                                  /**< Pending errors tag */
  unsigned int pend_param_cnt;                      /**< Pending param count */
  char pend_params[CAH_MAX_PARAMS][CAH_TOK_LEN];    /**< Pending param names */
  unsigned int rec_cnt;                             /**< Header record count */
  char rec_names[CAH_MAX_META_NAMES][CAH_TOK_LEN];  /**< Header record names */
  unsigned int pfx_cnt;                             /**< Header field* count */
  char fld_pfxs[CAH_MAX_META_NAMES][CAH_TOK_LEN];   /**< Header field* pfxs */
  unsigned int para_cnt;                            /**< Header para count */
  char para_names[CAH_MAX_META_NAMES][CAH_TOK_LEN]; /**< Header para names */
} cah_doc_parse_state_t;

/**
 * @brief Mutable output writer & control-flow state for `cah_tool_inst_buf`.
 */
typedef struct cah_inst_writer {
  const char *vpath;                 /**< Virtual source path */
  int is_free;                       /**< Non-zero for Free format */
  int is_covr_unit;                  /**< Non-zero inside `CAHCOVR` */
  char *out_src;                     /**< Output COBOL text buffer */
  unsigned int out_cap;              /**< Output buffer capacity */
  unsigned int out_len;              /**< Current output byte length */
  char line_buf[256];                /**< Current Area B line accumulator */
  unsigned int line_len;             /**< Active length in `line_buf` */
  unsigned int *next_id;             /**< Next 1-based probe ID pointer */
  char *out_tsv;                     /**< Output TSV probe manifest buffer */
  unsigned int tsv_cap;              /**< TSV buffer capacity */
  unsigned int *tsv_len;             /**< Active TSV byte length pointer */
  cah_inst_stats_t *stats;           /**< Probe counter accumulator */
  int overflow;                      /**< Set to 1 if output/TSV overflows */
  int if_depth;                      /**< Open `IF` nesting depth */
  int if_has_else[CAH_MAX_IF_DEPTH]; /**< Whether open `IF` saw `ELSE` */
  unsigned int if_line[CAH_MAX_IF_DEPTH]; /**< Source line of open `IF` */
  int in_cond;                            /**< Active condition kind (`0..5`) */
  int in_search;          /**< Non-zero inside `SEARCH` statement */
  unsigned int last_line; /**< Last line number with an `L` probe */
} cah_inst_writer_t;

/** @brief Static manifest read buffer (64 KB). */
static char g_manifest_buf[65536];
/** @brief Static COBOL source read buffer (512 KB). */
static char g_source_buf[524288];
/** @brief Static instrumented COBOL output buffer (1 MB). */
static char g_inst_out_buf[1048576];
/** @brief Static TSV probe manifest buffer (1 MB). */
static char g_tsv_buf[1048576];

/**
 * @brief Logs a verifier diagnostic message unless `g_quiet_mode != 0`.
 * @param[in] tool Tool prefix tag.
 * @param[in] path Source path label.
 * @param[in] line_no 1-based line number.
 * @param[in] detail Diagnostic detail string.
 * @param[in] ident Related identifier or empty string.
 * @return CAH_TOOL_OK.
 */
static NO_DISCARD cah_tool_err_t cah_log_violation(const char *tool,
                                                   const char *path,
                                                   unsigned int line_no,
                                                   const char *detail,
                                                   const char *ident) {
  if (!g_quiet_mode) {
    fprintf(stderr, "[%s] %s:%u: %s %s\n", tool, path, line_no, detail, ident);
  }
  return CAH_TOOL_OK;
}

/**
 * @brief Compares two NUL-terminated ASCII strings case-insensitively.
 * @param[in] a First string.
 * @param[in] b Second string.
 * @param[out] out_eq Receives 1 when equal ignoring ASCII case, 0 otherwise.
 * @return CAH_TOOL_OK.
 */
static NO_DISCARD cah_tool_err_t cah_str_ieq(const char *a, const char *b,
                                             int *out_eq) {
  while (*a != '\0' && *b != '\0') {
    if (toupper((unsigned char)*a) != toupper((unsigned char)*b)) {
      *out_eq = 0;
      return CAH_TOOL_OK;
    }
    a++;
    b++;
  }
  *out_eq = (*a == '\0' && *b == '\0') ? 1 : 0;
  return CAH_TOOL_OK;
}

/**
 * @brief Checks if `str` starts with `prefix` ignoring ASCII case.
 * @param[in] str Input string.
 * @param[in] prefix Prefix string.
 * @param[out] out_match Receives 1 if `str` starts with `prefix`, else 0.
 * @return CAH_TOOL_OK.
 */
static NO_DISCARD cah_tool_err_t cah_starts_ieq(const char *str,
                                                const char *prefix,
                                                int *out_match) {
  while (*prefix != '\0') {
    if (*str == '\0' ||
        toupper((unsigned char)*str) != toupper((unsigned char)*prefix)) {
      *out_match = 0;
      return CAH_TOOL_OK;
    }
    str++;
    prefix++;
  }
  *out_match = 1;
  return CAH_TOOL_OK;
}

/**
 * @brief Copies a trimmed COBOL path slice into a NUL-terminated C buffer.
 * @param[in] raw Raw path buffer.
 * @param[in] raw_len Capacity/length of `raw`.
 * @param[out] out_buf Output buffer (at least 256 bytes).
 * @return CAH_TOOL_OK.
 */
static NO_DISCARD cah_tool_err_t cah_trim_path(const char *raw,
                                               unsigned int raw_len,
                                               char out_buf[256]) {
  unsigned int end = raw_len;
  while (end > 0u && (raw[end - 1u] == ' ' || raw[end - 1u] == '\0' ||
                      raw[end - 1u] == '\r' || raw[end - 1u] == '\n')) {
    end--;
  }
  if (end > 255u) {
    end = 255u;
  }
  if (end > 0u) {
    memcpy(out_buf, raw, (size_t)end);
  }
  out_buf[end] = '\0';
  return CAH_TOOL_OK;
}

/**
 * @brief Extracts the next whitespace-delimited token into a bounded buffer.
 * @param[in,out] io_cur Scan cursor updated past extracted token.
 * @param[in] end Slice end pointer.
 * @param[out] out_tok Output NUL-terminated token buffer.
 * @param[in] tok_cap Capacity of `out_tok` in bytes.
 * @return CAH_TOOL_OK.
 */
static NO_DISCARD cah_tool_err_t cah_next_tok_cap(const char **io_cur,
                                                  const char *end,
                                                  char *out_tok,
                                                  unsigned int tok_cap) {
  const char *p = *io_cur;
  unsigned int n = 0u;
  while (p < end && (*p == ' ' || *p == '\t' || *p == '\r' || *p == '\n' ||
                     *p == ',' || *p == ';')) {
    p++;
  }
  if (p < end && (*p == '"' || *p == '\'' ||
                  (p + 1 < end && (p[1] == '"' || p[1] == '\'') &&
                   (toupper((unsigned char)*p) == 'X' ||
                    toupper((unsigned char)*p) == 'Z' ||
                    toupper((unsigned char)*p) == 'U' ||
                    toupper((unsigned char)*p) == 'N')))) {
    char q;
    if (*p != '"' && *p != '\'') {
      out_tok[n++] = *p++;
    }
    q = *p++;
    out_tok[n++] = q;
    while (p < end) {
      if (*p == q) {
        if (n + 1u < tok_cap) {
          out_tok[n++] = *p;
        }
        p++;
        if (p < end && *p == q) {
          if (n + 1u < tok_cap) {
            out_tok[n++] = *p;
          }
          p++;
          continue;
        }
        break;
      }
      if (n + 1u < tok_cap) {
        out_tok[n++] = *p;
      }
      p++;
    }
    if (p < end && *p == '.') {
      if (n + 1u < tok_cap) {
        out_tok[n++] = *p;
      }
      p++;
    }
  } else {
    while (p < end && *p != ' ' && *p != '\t' && *p != '\r' && *p != '\n' &&
           *p != ',' && *p != ';') {
      if (n + 1u < tok_cap) {
        out_tok[n++] = *p;
      }
      p++;
    }
  }
  out_tok[n] = '\0';
  *io_cur = p;
  return CAH_TOOL_OK;
}

/**
 * @brief Extracts the next token using default `CAH_TOK_LEN` capacity.
 * @param[in,out] io_cur Scan cursor updated past extracted token.
 * @param[in] end Slice end pointer.
 * @param[out] out_tok Output token buffer (`CAH_TOK_LEN`).
 * @return CAH_TOOL_OK.
 */
static NO_DISCARD cah_tool_err_t cah_next_tok(const char **io_cur,
                                              const char *end,
                                              char out_tok[CAH_TOK_LEN]) {
  return cah_next_tok_cap(io_cur, end, out_tok, CAH_TOK_LEN);
}

/**
 * @brief Strips a trailing period `.` from `tok` in place.
 * @param[in,out] tok Token buffer.
 * @param[out] out_had_dot Receives 1 if trailing `.` was stripped, else 0.
 * @return CAH_TOOL_OK.
 */
static NO_DISCARD cah_tool_err_t cah_strip_dot(char *tok, int *out_had_dot) {
  size_t len = strlen(tok);
  if (len > 0u && tok[len - 1u] == '.') {
    tok[len - 1u] = '\0';
    *out_had_dot = 1;
  } else {
    *out_had_dot = 0;
  }
  return CAH_TOOL_OK;
}

/**
 * @brief Copies a NUL-terminated string into a `CAH_TOK_LEN` buffer with
 *        truncation.
 * @param[out] dst Destination token buffer (`CAH_TOK_LEN` bytes).
 * @param[in] src Source NUL-terminated string.
 * @return CAH_TOOL_OK.
 */
static NO_DISCARD cah_tool_err_t cah_copy_tok_trunc(char dst[CAH_TOK_LEN],
                                                    const char *src) {
  size_t n = strlen(src);
  if (n >= (size_t)CAH_TOK_LEN) {
    n = (size_t)CAH_TOK_LEN - 1u;
  }
  if (n > 0u) {
    memcpy(dst, src, n);
  }
  dst[n] = '\0';
  return CAH_TOOL_OK;
}

/**
 * @brief Checks if `name` matches any entry in `list[0..cnt-1]` (exact or
 *        prefix).
 * @param[in] name Identifier to test.
 * @param[in] list Stored names or prefixes.
 * @param[in] cnt Active count in `list`.
 * @param[in] prefix_mode Non-zero for prefix match, zero for exact match.
 * @param[out] out_hit Receives 1 on match, else 0.
 * @return CAH_TOOL_OK.
 */
static NO_DISCARD cah_tool_err_t
cah_match_list(const char *name, char list[CAH_MAX_META_NAMES][CAH_TOK_LEN],
               unsigned int cnt, int prefix_mode, int *out_hit) {
  unsigned int i;
  cah_tool_err_t ign_rc = CAH_TOOL_OK;
  for (i = 0u; i < cnt; i++) {
    int eq = 0;
    if (prefix_mode) {
      ign_rc = cah_starts_ieq(name, list[i], &eq);
    } else {
      ign_rc = cah_str_ieq(name, list[i], &eq);
    }
    if (eq) {
      *out_hit = 1;
      (void)ign_rc;
      return CAH_TOOL_OK;
    }
  }
  (void)ign_rc;
  *out_hit = 0;
  return CAH_TOOL_OK;
}

/**
 * @brief Scans a single comment/REMARKS/DOC-META slice for `@` doc tags.
 * @param[in] slice Text slice start.
 * @param[in] len Byte length of `slice`.
 * @param[in] header_only Non-zero during pass 1 (`REMARKS.`/`DOC-META` only).
 * @param[in,out] st Mutable doc parser state.
 * @return CAH_TOOL_OK.
 */
static NO_DISCARD cah_tool_err_t cah_scan_doc_tags(const char *slice,
                                                   unsigned int len,
                                                   int header_only,
                                                   cah_doc_parse_state_t *st) {
  const char *p = slice;
  const char *end = slice + len;
  char tag[CAH_TOK_LEN];
  char arg[CAH_TOK_LEN];
  int eq = 0;
  cah_tool_err_t ign_rc = CAH_TOOL_OK;

  while (p < end && (*p == ' ' || *p == '\t')) {
    p++;
  }
  if (!header_only && p < end && *p == '|') {
    return CAH_TOOL_OK;
  }

  while (p < end) {
    size_t tlen;
    if (*p != '@') {
      p++;
      continue;
    }
    ign_rc = cah_next_tok(&p, end, tag);
    tlen = strlen(tag);
    if (tlen > 0u && tag[tlen - 1u] == '"') {
      tag[tlen - 1u] = '\0';
    }
    ign_rc = cah_str_ieq(tag, "@file", &eq);
    if (eq) {
      st->has_file = 1;
      continue;
    }
    ign_rc = cah_str_ieq(tag, "@brief", &eq);
    if (eq) {
      st->has_brief = 1;
      continue;
    }
    ign_rc = cah_str_ieq(tag, "@module", &eq);
    if (eq) {
      st->has_mod = 1;
      if (!header_only) {
        st->pend_mod = 1;
      }
      continue;
    }
    ign_rc = cah_str_ieq(tag, "@class", &eq);
    if (eq) {
      if (!header_only) {
        st->pend_class = 1;
      }
      continue;
    }
    ign_rc = cah_str_ieq(tag, "@typedef", &eq);
    if (eq) {
      if (!header_only) {
        st->pend_typedef = 1;
      }
      continue;
    }
    ign_rc = cah_str_ieq(tag, "@record", &eq);
    if (eq) {
      if (!header_only) {
        st->pend_record = 1;
      }
      ign_rc = cah_next_tok(&p, end, arg);
      if (arg[0] != '\0' && st->rec_cnt < CAH_MAX_META_NAMES) {
        int d = 0;
        ign_rc = cah_strip_dot(arg, &d);
        strcpy(st->rec_names[st->rec_cnt++], arg);
      }
      continue;
    }
    ign_rc = cah_str_ieq(tag, "@field", &eq);
    if (eq) {
      if (!header_only) {
        st->pend_field = 1;
      }
      ign_rc = cah_next_tok(&p, end, arg);
      if (arg[0] != '\0') {
        char *star = strchr(arg, '*');
        char *dots = strstr(arg, "..");
        if ((star != NULL || dots != NULL) &&
            st->pfx_cnt < CAH_MAX_META_NAMES) {
          if (star != NULL) {
            *star = '\0';
          } else if (dots >= arg + 2) {
            *(dots - 2) = '\0';
          }
          if (arg[0] != '\0') {
            strcpy(st->fld_pfxs[st->pfx_cnt++], arg);
          }
        }
      }
      continue;
    }
    ign_rc = cah_str_ieq(tag, "@subprogram", &eq);
    if (eq) {
      st->pend_subprog = 1;
      continue;
    }
    ign_rc = cah_str_ieq(tag, "@method", &eq);
    if (eq) {
      if (!header_only) {
        st->pend_method = 1;
      }
      continue;
    }
    ign_rc = cah_str_ieq(tag, "@function", &eq);
    if (eq) {
      if (!header_only) {
        st->pend_func = 1;
      }
      continue;
    }
    ign_rc = cah_str_ieq(tag, "@section", &eq);
    if (eq) {
      if (!header_only) {
        st->pend_section = 1;
      }
      continue;
    }
    ign_rc = cah_str_ieq(tag, "@paragraph", &eq);
    if (eq) {
      if (!header_only) {
        st->pend_para = 1;
      }
      ign_rc = cah_next_tok(&p, end, arg);
      if (arg[0] != '\0' && st->para_cnt < CAH_MAX_META_NAMES) {
        int d = 0;
        ign_rc = cah_strip_dot(arg, &d);
        strcpy(st->para_names[st->para_cnt++], arg);
      }
      continue;
    }
    ign_rc = cah_str_ieq(tag, "@return", &eq);
    if (eq) {
      st->pend_return = 1;
      continue;
    }
    ign_rc = cah_str_ieq(tag, "@errors", &eq);
    if (eq) {
      st->pend_errors = 1;
      continue;
    }
    ign_rc = cah_str_ieq(tag, "@param", &eq);
    if (eq) {
      ign_rc = cah_next_tok(&p, end, arg);
      if (arg[0] != '\0' && st->pend_param_cnt < CAH_MAX_PARAMS) {
        int d = 0;
        ign_rc = cah_strip_dot(arg, &d);
        if (!header_only || st->has_file) {
          strcpy(st->pend_params[st->pend_param_cnt++], arg);
        }
      }
    }
  }
  (void)ign_rc;
  return CAH_TOOL_OK;
}

/**
 * @brief Strips inline `*>` comments outside string literals from a code slice.
 * @param[in] code Code slice start.
 * @param[in] len Raw length of `code`.
 * @param[out] out_len Effective code length before inline `*>`.
 * @return CAH_TOOL_OK.
 */
static NO_DISCARD cah_tool_err_t cah_strip_inline_comment(
    const char *code, unsigned int len, unsigned int *out_len) {
  unsigned int i;
  char quote = '\0';
  for (i = 0u; i < len; i++) {
    if (quote != '\0') {
      if (code[i] == quote) {
        quote = '\0';
      }
    } else if (code[i] == '"' || code[i] == '\'') {
      quote = code[i];
    } else if (code[i] == '*' && i + 1u < len && code[i + 1u] == '>') {
      *out_len = i;
      return CAH_TOOL_OK;
    }
  }
  *out_len = len;
  return CAH_TOOL_OK;
}

/**
 * @brief Checks if a statement up to its next period `.` contains keyword `kw`.
 * @param[in] start Pointer in `src` where statement starts.
 * @param[in] src_end End of `src` buffer.
 * @param[in] kw Uppercase keyword to find (e.g. `"TYPEDEF"`).
 * @param[out] out_found Receives 1 if `kw` appears before `.`, else 0.
 * @return CAH_TOOL_OK.
 */
static NO_DISCARD cah_tool_err_t cah_stmt_has_kw(const char *start,
                                                 const char *src_end,
                                                 const char *kw,
                                                 int *out_found) {
  const char *p = start;
  const char *stmt_end = start;
  char tok[CAH_TOK_LEN];
  cah_tool_err_t ign_rc = CAH_TOOL_OK;
  while (stmt_end < src_end && *stmt_end != '.') {
    stmt_end++;
  }
  while (p < stmt_end) {
    int eq = 0;
    int dot = 0;
    ign_rc = cah_next_tok(&p, stmt_end, tok);
    if (tok[0] == '\0') {
      break;
    }
    ign_rc = cah_strip_dot(tok, &dot);
    ign_rc = cah_str_ieq(tok, kw, &eq);
    if (eq) {
      *out_found = 1;
      (void)ign_rc;
      return CAH_TOOL_OK;
    }
  }
  (void)ign_rc;
  *out_found = 0;
  return CAH_TOOL_OK;
}

/**
 * @brief Extracts `PROCEDURE DIVISION USING` parameter names from header text.
 * @param[in] hdr Header text between `PROCEDURE DIVISION` and `.`.
 * @param[in] hdr_len Byte length of `hdr`.
 * @param[out] out_params Extracted parameter identifiers.
 * @param[out] out_cnt Extracted parameter count.
 * @return CAH_TOOL_OK.
 */
static NO_DISCARD cah_tool_err_t cah_parse_using_params(
    const char *hdr, unsigned int hdr_len,
    char out_params[CAH_MAX_PARAMS][CAH_TOK_LEN], unsigned int *out_cnt) {
  const char *p = hdr;
  const char *end = hdr + hdr_len;
  char tok[CAH_TOK_LEN];
  int in_using = 0;
  cah_tool_err_t ign_rc = CAH_TOOL_OK;
  *out_cnt = 0u;

  while (p < end) {
    int dot = 0;
    int eq_u = 0;
    int eq_r = 0;
    int eq_by = 0;
    int eq_ref = 0;
    int eq_val = 0;
    int eq_con = 0;
    ign_rc = cah_next_tok(&p, end, tok);
    if (tok[0] == '\0') {
      break;
    }
    ign_rc = cah_strip_dot(tok, &dot);
    if (tok[0] == '\0') {
      break;
    }
    ign_rc = cah_str_ieq(tok, "USING", &eq_u);
    ign_rc = cah_str_ieq(tok, "RETURNING", &eq_r);
    if (eq_u) {
      in_using = 1;
      if (dot) {
        break;
      }
      continue;
    }
    if (eq_r) {
      break;
    }
    if (in_using) {
      ign_rc = cah_str_ieq(tok, "BY", &eq_by);
      ign_rc = cah_str_ieq(tok, "REFERENCE", &eq_ref);
      ign_rc = cah_str_ieq(tok, "VALUE", &eq_val);
      ign_rc = cah_str_ieq(tok, "CONTENT", &eq_con);
      if (!eq_by && !eq_ref && !eq_val && !eq_con &&
          *out_cnt < CAH_MAX_PARAMS) {
        strcpy(out_params[*out_cnt], tok);
        (*out_cnt)++;
      }
    }
    if (dot) {
      break;
    }
  }
  (void)ign_rc;
  return CAH_TOOL_OK;
}

/**
 * @brief Verifies callable unit doc tags + positional `@param` list once a
 *        `PROCEDURE DIVISION` header completes.
 * @param[in] path File path label.
 * @param[in] line_no Line number of `PROCEDURE DIVISION` header period.
 * @param[in] proc_hdr Accumulated `PROCEDURE DIVISION` header text.
 * @param[in] proc_hdr_len Byte length of `proc_hdr`.
 * @param[in,out] io_cur_unit_doc Cleared after check.
 * @param[in,out] st Mutable doc parser state.
 * @param[in,out] io_stats Doc stats accumulator.
 * @return CAH_TOOL_OK.
 */
static NO_DISCARD cah_tool_err_t cah_verify_proc_hdr_doc(
    const char *path, unsigned int line_no, const char *proc_hdr,
    unsigned int proc_hdr_len, int *io_cur_unit_doc, cah_doc_parse_state_t *st,
    cah_doc_stats_t *io_stats) {
  char uparams[CAH_MAX_PARAMS][CAH_TOK_LEN];
  unsigned int ucnt = 0u;
  unsigned int pi;
  cah_tool_err_t ign_rc = CAH_TOOL_OK;

  io_stats->fn_tot++;
  if ((*io_cur_unit_doc || st->pend_subprog || st->pend_method ||
       st->pend_func) &&
      st->pend_return && st->pend_errors) {
    io_stats->fn_cov++;
  } else {
    io_stats->violations++;
    ign_rc = cah_log_violation("COB-DOC", path, line_no,
                               "Incomplete callable unit doc", "");
  }
  ign_rc = cah_parse_using_params(proc_hdr, proc_hdr_len, uparams, &ucnt);
  for (pi = 0u; pi < ucnt; pi++) {
    int peq = 0;
    io_stats->arg_tot++;
    if (pi < st->pend_param_cnt) {
      ign_rc = cah_str_ieq(uparams[pi], st->pend_params[pi], &peq);
    }
    if (peq) {
      io_stats->arg_cov++;
    } else {
      io_stats->violations++;
      ign_rc = cah_log_violation("COB-DOC", path, line_no,
                                 "Undocumented/mismatched @param", uparams[pi]);
    }
  }
  if (st->pend_param_cnt > ucnt) {
    io_stats->violations++;
    ign_rc = cah_log_violation("COB-DOC", path, line_no,
                               "Extra @param without USING arg", "");
  }
  (void)ign_rc;
  *io_cur_unit_doc = 0;
  st->pend_subprog = 0;
  st->pend_method = 0;
  st->pend_func = 0;
  st->pend_return = 0;
  st->pend_errors = 0;
  st->pend_param_cnt = 0u;
  return CAH_TOOL_OK;
}

/**
 * @brief Detects whether `src` begins with `>>SOURCE FORMAT IS FREE`.
 * @param[in] src Source buffer.
 * @param[in] src_len Byte length of `src`.
 * @param[out] out_free Receives 1 if Free format, else 0.
 * @return CAH_TOOL_OK.
 */
static NO_DISCARD cah_tool_err_t cah_detect_free_fmt(const char *src,
                                                     unsigned int src_len,
                                                     int *out_free) {
  unsigned int i = 0u;
  char head[64];
  unsigned int n = 0u;
  int m = 0;
  cah_tool_err_t ign_rc;
  while (i < src_len && (src[i] == ' ' || src[i] == '\t' || src[i] == '\r' ||
                         src[i] == '\n')) {
    i++;
  }
  while (i < src_len && src[i] != '\r' && src[i] != '\n' &&
         n + 1u < sizeof(head)) {
    head[n++] = src[i++];
  }
  head[n] = '\0';
  ign_rc = cah_starts_ieq(head, ">>SOURCE FORMAT IS FREE", &m);
  (void)ign_rc;
  *out_free = m;
  return CAH_TOOL_OK;
}

/**
 * @brief Reads a file into a caller-supplied fixed buffer.
 * @param[in] path NUL-terminated file path.
 * @param[out] dst Destination byte buffer.
 * @param[in] cap Capacity of `dst` in bytes (`>= 2`).
 * @param[out] out_len Receives number of bytes read.
 * @return CAH_TOOL_OK or CAH_TOOL_ERR_IO.
 */
static NO_DISCARD cah_tool_err_t cah_read_into_buf(const char *path, char *dst,
                                                   size_t cap,
                                                   unsigned int *out_len) {
  FILE *fp;
  size_t rd;
  *out_len = 0u;
  fp = fopen(path, "rb");
  if (fp == NULL) {
    return CAH_TOOL_ERR_IO;
  }
  rd = fread(dst, 1u, cap - 1u, fp);
  fclose(fp);
  dst[rd] = '\0';
  *out_len = (unsigned int)rd;
  return CAH_TOOL_OK;
}

/**
 * @brief Writes `len` bytes from `src` to `path` (`wb`).
 * @param[in] path NUL-terminated destination file path.
 * @param[in] src Source bytes.
 * @param[in] len Byte count to write.
 * @return CAH_TOOL_OK or CAH_TOOL_ERR_IO.
 */
static NO_DISCARD cah_tool_err_t cah_write_buf_file(const char *path,
                                                    const char *src,
                                                    unsigned int len) {
  FILE *fp = fopen(path, "wb");
  size_t wr;
  if (fp == NULL) {
    return CAH_TOOL_ERR_IO;
  }
  wr = (len > 0u) ? fwrite(src, 1u, (size_t)len, fp) : 0u;
  fclose(fp);
  return (wr == (size_t)len) ? CAH_TOOL_OK : CAH_TOOL_ERR_IO;
}

NO_DISCARD cah_tool_err_t cah_tool_set_manifest(const char *manifest_path) {
  size_t len;
  if (manifest_path == NULL || manifest_path[0] == '\0') {
    g_manifest_path[0] = '\0';
    return CAH_TOOL_OK;
  }
  len = strlen(manifest_path);
  if (len >= sizeof(g_manifest_path)) {
    return CAH_TOOL_ERR_INVAL;
  }
  memcpy(g_manifest_path, manifest_path, len + 1u);
  return CAH_TOOL_OK;
}

NO_DISCARD cah_tool_err_t cah_tool_set_quiet(int quiet) {
  g_quiet_mode = (quiet != 0) ? 1 : 0;
  return CAH_TOOL_OK;
}

NO_DISCARD cah_tool_err_t cah_tool_check_doc_buf(const char *vpath,
                                                 unsigned int vpath_len,
                                                 const char *src,
                                                 unsigned int src_len,
                                                 cah_doc_stats_t *io_stats) {
  char path[256];
  cah_doc_parse_state_t st;
  int is_free = 0;
  unsigned int pos = 0u;
  unsigned int line_no = 0u;
  unsigned int start_violations;
  int div = 0;
  int seen_unit = 0;
  int cur_unit_doc = 0;
  int in_proc_hdr = 0;
  char proc_hdr[2048];
  unsigned int proc_hdr_len = 0u;
  cah_tool_err_t ign_rc = CAH_TOOL_OK;

  if (vpath == NULL || src == NULL || io_stats == NULL) {
    return CAH_TOOL_ERR_INVAL;
  }
  ign_rc = cah_trim_path(vpath, vpath_len, path);
  memset(&st, 0, sizeof(st));
  start_violations = io_stats->violations;
  ign_rc = cah_detect_free_fmt(src, src_len, &is_free);

  /* Pass 1: Seed Era-I REMARKS. and "@..." DOC-META header metadata */
  if (!is_free) {
    int in_remarks = 0;
    pos = 0u;
    while (pos < src_len) {
      unsigned int ls = pos;
      unsigned int le = pos;
      while (le < src_len && src[le] != '\n') {
        le++;
      }
      pos = (le < src_len) ? (le + 1u) : le;
      if (le > ls && src[le - 1u] == '\r') {
        le--;
      }
      if (le - ls > 6u && src[ls + 6u] != '*') {
        const char *c = src + ls + 6u;
        unsigned int cl = (le - ls - 6u > 66u) ? 66u : (le - ls - 6u);
        const char *q = c;
        char t1[CAH_TOK_LEN];
        int d = 0;
        int eq_rem = 0;
        int eq_env = 0;
        int eq_dat = 0;
        int eq_prc = 0;
        ign_rc = cah_next_tok(&q, c + cl, t1);
        ign_rc = cah_strip_dot(t1, &d);
        ign_rc = cah_str_ieq(t1, "REMARKS", &eq_rem);
        ign_rc = cah_str_ieq(t1, "ENVIRONMENT", &eq_env);
        ign_rc = cah_str_ieq(t1, "DATA", &eq_dat);
        ign_rc = cah_str_ieq(t1, "PROCEDURE", &eq_prc);
        if (eq_rem) {
          in_remarks = 1;
        } else if (eq_env || eq_dat || eq_prc) {
          in_remarks = 0;
        } else if (in_remarks || strstr(c, "\"@") != NULL) {
          ign_rc = cah_scan_doc_tags(c, cl, 1, &st);
        }
      }
    }
    cur_unit_doc = st.pend_subprog;
  }

  /* Pass 2: Full structural and inline doc verification */
  pos = 0u;
  while (pos < src_len) {
    unsigned int ls = pos;
    unsigned int le = pos;
    unsigned int raw_len;
    const char *code = NULL;
    unsigned int code_len = 0u;
    int is_cont = 0;
    const char *p;
    char t1[CAH_TOK_LEN];
    char t2[CAH_TOK_LEN];
    int d1 = 0;
    int d2 = 0;
    int eq = 0;

    while (le < src_len && src[le] != '\n') {
      le++;
    }
    pos = (le < src_len) ? (le + 1u) : le;
    line_no++;
    raw_len = le - ls;
    if (raw_len > 0u && src[ls + raw_len - 1u] == '\r') {
      raw_len--;
    }

    if (is_free) {
      unsigned int sp = 0u;
      while (sp < raw_len && (src[ls + sp] == ' ' || src[ls + sp] == '\t')) {
        sp++;
      }
      if (sp + 1u < raw_len && src[ls + sp] == '*' &&
          src[ls + sp + 1u] == '>') {
        ign_rc =
            cah_scan_doc_tags(src + ls + sp + 2u, raw_len - sp - 2u, 0, &st);
        continue;
      }
      code = src + ls;
      ign_rc = cah_strip_inline_comment(code, raw_len, &code_len);
    } else {
      if (raw_len <= 6u) {
        continue;
      }
      if (src[ls + 6u] == '*' || src[ls + 6u] == '/') {
        const char *cb = src + ls + 7u;
        unsigned int cbl = raw_len - 7u;
        if (cbl > 0u && cb[0] == '>') {
          cb++;
          cbl--;
        }
        ign_rc = cah_scan_doc_tags(cb, cbl, 0, &st);
        continue;
      }
      is_cont = (src[ls + 6u] == '-') ? 1 : 0;
      code = src + ls + 6u;
      code_len = (raw_len - 6u > 66u) ? 66u : (raw_len - 6u);
      ign_rc = cah_strip_inline_comment(code, code_len, &code_len);
    }

    p = code;
    ign_rc = cah_next_tok(&p, code + code_len, t1);
    if (t1[0] == '\0' || (t1[0] == '>' && t1[1] == '>')) {
      continue;
    }
    ign_rc = cah_next_tok(&p, code + code_len, t2);
    ign_rc = cah_strip_dot(t1, &d1);
    ign_rc = cah_strip_dot(t2, &d2);

    if (in_proc_hdr) {
      unsigned int cp =
          (code_len + 1u + proc_hdr_len < sizeof(proc_hdr))
              ? code_len
              : (unsigned int)(sizeof(proc_hdr) - proc_hdr_len - 2u);
      if (cp > 0u) {
        proc_hdr[proc_hdr_len++] = ' ';
        memcpy(proc_hdr + proc_hdr_len, code, (size_t)cp);
        proc_hdr_len += cp;
        proc_hdr[proc_hdr_len] = '\0';
      }
      if (memchr(code, '.', (size_t)code_len) != NULL) {
        in_proc_hdr = 0;
        div = 4;
        ign_rc = cah_verify_proc_hdr_doc(path, line_no, proc_hdr, proc_hdr_len,
                                         &cur_unit_doc, &st, io_stats);
      }
      continue;
    }

    ign_rc = cah_str_ieq(t1, "IDENTIFICATION", &eq);
    if (eq) {
      div = 1;
      continue;
    }
    ign_rc = cah_str_ieq(t1, "ENVIRONMENT", &eq);
    if (eq) {
      div = 2;
      continue;
    }
    ign_rc = cah_str_ieq(t1, "DATA", &eq);
    if (eq) {
      div = 3;
      continue;
    }
    ign_rc = cah_str_ieq(t1, "PROCEDURE", &eq);
    if (eq) {
      int eq_div = 0;
      ign_rc = cah_str_ieq(t2, "DIVISION", &eq_div);
      if (eq_div) {
        proc_hdr_len = (code_len < sizeof(proc_hdr) - 1u)
                           ? code_len
                           : (unsigned int)(sizeof(proc_hdr) - 1u);
        memcpy(proc_hdr, code, (size_t)proc_hdr_len);
        proc_hdr[proc_hdr_len] = '\0';
        if (memchr(code, '.', (size_t)code_len) != NULL) {
          div = 4;
          ign_rc =
              cah_verify_proc_hdr_doc(path, line_no, proc_hdr, proc_hdr_len,
                                      &cur_unit_doc, &st, io_stats);
        } else {
          in_proc_hdr = 1;
        }
        continue;
      }
    }

    ign_rc = cah_str_ieq(t1, "END", &eq);
    if (eq) {
      int ep = 0;
      int em = 0;
      int ef = 0;
      int ec = 0;
      ign_rc = cah_str_ieq(t2, "PROGRAM", &ep);
      ign_rc = cah_str_ieq(t2, "METHOD", &em);
      ign_rc = cah_str_ieq(t2, "FUNCTION", &ef);
      ign_rc = cah_str_ieq(t2, "CLASS", &ec);
      if (ep || em || ef || ec) {
        div = 0;
        continue;
      }
    }

    if (div == 1) {
      int is_cls = 0;
      int is_prg = 0;
      int is_fn = 0;
      int is_mth = 0;
      ign_rc = cah_str_ieq(t1, "CLASS-ID", &is_cls);
      ign_rc = cah_str_ieq(t1, "PROGRAM-ID", &is_prg);
      ign_rc = cah_str_ieq(t1, "FUNCTION-ID", &is_fn);
      ign_rc = cah_str_ieq(t1, "METHOD-ID", &is_mth);
      if (is_cls || is_prg || is_fn) {
        io_stats->mod_tot++;
        if (st.pend_mod || (!seen_unit && st.has_mod)) {
          io_stats->mod_cov++;
        } else {
          io_stats->violations++;
          ign_rc = cah_log_violation("COB-DOC", path, line_no,
                                     "Missing @module on unit", t2);
        }
        st.pend_mod = 0;
        seen_unit = 1;
      }
      if (is_cls) {
        io_stats->cls_tot++;
        if (st.pend_class) {
          io_stats->cls_cov++;
        } else {
          io_stats->violations++;
          ign_rc = cah_log_violation("COB-DOC", path, line_no,
                                     "Missing @class on CLASS-ID", t2);
        }
        st.pend_class = 0;
      } else if (is_prg) {
        cur_unit_doc = st.pend_subprog;
        st.pend_subprog = 0;
      } else if (is_fn) {
        cur_unit_doc = st.pend_func;
        st.pend_func = 0;
      } else if (is_mth) {
        cur_unit_doc = st.pend_method;
        st.pend_method = 0;
      }
    } else if ((div == 3 || div == 0) && !is_cont &&
               isdigit((unsigned char)t1[0])) {
      int lvl = atoi(t1);
      if (((lvl >= 1 && lvl <= 49) || lvl == 66 || lvl == 77 || lvl == 88) &&
          t2[0] != '\0') {
        int is_td = 0;
        ign_rc = cah_stmt_has_kw(src + ls, src + src_len, "TYPEDEF", &is_td);
        if (is_td) {
          io_stats->cls_tot++;
          if (st.pend_typedef) {
            io_stats->cls_cov++;
          } else {
            io_stats->violations++;
            ign_rc = cah_log_violation("COB-DOC", path, line_no,
                                       "Missing @typedef on", t2);
          }
          st.pend_typedef = 0;
        } else if (lvl == 1 || lvl == 77) {
          int hit = 0;
          ign_rc = cah_match_list(t2, st.rec_names, st.rec_cnt, 0, &hit);
          io_stats->cls_tot++;
          if (st.pend_record || hit) {
            io_stats->cls_cov++;
          } else {
            io_stats->violations++;
            ign_rc = cah_log_violation("COB-DOC", path, line_no,
                                       "Missing @record on", t2);
          }
          st.pend_record = 0;
        } else {
          int hit = 0;
          ign_rc = cah_match_list(t2, st.fld_pfxs, st.pfx_cnt, 1, &hit);
          io_stats->fld_tot++;
          if (st.pend_field || hit) {
            io_stats->fld_cov++;
          } else {
            io_stats->violations++;
            ign_rc = cah_log_violation("COB-DOC", path, line_no,
                                       "Missing @field on", t2);
          }
          st.pend_field = 0;
        }
      }
    } else if (div == 4 && !is_cont) {
      int area_a = 0;
      if (is_free) {
        area_a = (code_len > 0u && isalpha((unsigned char)code[0])) ? 1 : 0;
      } else {
        unsigned int k;
        for (k = 1u; k <= 4u && k < code_len; k++) {
          if (code[k] != ' ') {
            area_a = 1;
          }
        }
      }
      if (area_a) {
        int is_sec = 0;
        int is_decl = 0;
        ign_rc = cah_str_ieq(t2, "SECTION", &is_sec);
        ign_rc = cah_str_ieq(t1, "DECLARATIVES", &is_decl);
        if (!is_decl) {
          if (is_sec) {
            io_stats->fn_tot++;
            if (st.pend_section) {
              io_stats->fn_cov++;
            } else {
              io_stats->violations++;
              ign_rc = cah_log_violation("COB-DOC", path, line_no,
                                         "Missing @section on", t1);
            }
            st.pend_section = 0;
          } else if (d1) {
            int hit = 0;
            ign_rc = cah_match_list(t1, st.para_names, st.para_cnt, 0, &hit);
            io_stats->fn_tot++;
            if (st.pend_para || hit) {
              io_stats->fn_cov++;
            } else {
              io_stats->violations++;
              ign_rc = cah_log_violation("COB-DOC", path, line_no,
                                         "Missing @paragraph on", t1);
            }
            st.pend_para = 0;
          }
        }
      }
    }
  }

  io_stats->file_tot++;
  if (st.has_file && st.has_brief) {
    io_stats->file_cov++;
  } else {
    io_stats->violations++;
    ign_rc =
        cah_log_violation("COB-DOC", path, 1u, "Missing @file or @brief", "");
  }

  if (!seen_unit) {
    io_stats->mod_tot++;
    if (st.has_mod) {
      io_stats->mod_cov++;
    } else {
      io_stats->violations++;
      ign_rc = cah_log_violation("COB-DOC", path, 1u,
                                 "Missing @module on copybook", "");
    }
  }
  (void)ign_rc;

  return (io_stats->violations == start_violations) ? CAH_TOOL_OK
                                                    : CAH_TOOL_ERR_VIOLATION;
}

/**
 * @brief Verifies that an SDK `PROCEDURE DIVISION` ends its `USING` list with
 *        `CAH-ERROR`.
 * @param[in] path File path label.
 * @param[in] line_no Line number of header `.`.
 * @param[in] proc_hdr Accumulated `PROCEDURE DIVISION` header.
 * @param[in] proc_hdr_len Byte length of `proc_hdr`.
 * @param[in,out] io_stats Type stats accumulator.
 * @return CAH_TOOL_OK.
 */
static NO_DISCARD cah_tool_err_t cah_verify_sdk_err_param(
    const char *path, unsigned int line_no, const char *proc_hdr,
    unsigned int proc_hdr_len, cah_type_stats_t *io_stats) {
  char uparams[CAH_MAX_PARAMS][CAH_TOK_LEN];
  unsigned int ucnt = 0u;
  int ok_err = 0;
  cah_tool_err_t ign_rc;
  io_stats->subprogs_checked++;
  ign_rc = cah_parse_using_params(proc_hdr, proc_hdr_len, uparams, &ucnt);
  if (ucnt > 0u) {
    ign_rc = cah_str_ieq(uparams[ucnt - 1u], "CAH-ERROR", &ok_err);
  }
  if (!ok_err) {
    io_stats->violations++;
    ign_rc = cah_log_violation("COB-TYPE", path, line_no,
                               "Final USING parameter must be CAH-ERROR", "");
  }
  (void)ign_rc;
  return CAH_TOOL_OK;
}

NO_DISCARD cah_tool_err_t cah_tool_check_type_buf(const char *vpath,
                                                  unsigned int vpath_len,
                                                  const char *src,
                                                  unsigned int src_len,
                                                  cah_type_stats_t *io_stats) {
  char path[256];
  int is_free = 0;
  int is_cpy = 0;
  int is_era12_cpy = 0;
  int is_sdk_src = 0;
  unsigned int start_violations;
  unsigned int pos = 0u;
  unsigned int line_no = 0u;
  int in_hdl_rec = 0;
  int hdl_has_x8 = 0;
  int hdl_has_88 = 0;
  char cur_hdl_name[CAH_TOK_LEN];
  int in_sdk_unit = 0;
  int in_proc_hdr = 0;
  char proc_hdr[2048];
  unsigned int proc_hdr_len = 0u;
  cah_tool_err_t ign_rc = CAH_TOOL_OK;

  if (vpath == NULL || src == NULL || io_stats == NULL) {
    return CAH_TOOL_ERR_INVAL;
  }
  ign_rc = cah_trim_path(vpath, vpath_len, path);
  start_violations = io_stats->violations;
  ign_rc = cah_detect_free_fmt(src, src_len, &is_free);

  {
    size_t plen = strlen(path);
    is_cpy = (plen >= 4u && strcmp(path + plen - 4u, ".cpy") == 0) ? 1 : 0;
    if (is_cpy && strncmp(path, "include/", 8u) == 0 &&
        strstr(path, "cobol2002") == NULL &&
        strstr(path, "cobol2014") == NULL &&
        strstr(path, "cobol2023") == NULL) {
      is_era12_cpy = 1;
      io_stats->copybooks_checked++;
    }
    if (!is_cpy && strncmp(path, "src/", 4u) == 0) {
      is_sdk_src = 1;
    }
  }
  cur_hdl_name[0] = '\0';

  while (pos < src_len) {
    unsigned int ls = pos;
    unsigned int le = pos;
    unsigned int raw_len;
    const char *code = NULL;
    unsigned int code_len = 0u;
    const char *p;
    char t1[CAH_TOK_LEN];
    char t2[CAH_TOK_LEN];
    int d1 = 0;
    int d2 = 0;

    while (le < src_len && src[le] != '\n') {
      le++;
    }
    pos = (le < src_len) ? (le + 1u) : le;
    line_no++;
    raw_len = le - ls;
    if (raw_len > 0u && src[ls + raw_len - 1u] == '\r') {
      raw_len--;
    }

    if (is_free) {
      unsigned int sp = 0u;
      while (sp < raw_len && (src[ls + sp] == ' ' || src[ls + sp] == '\t')) {
        sp++;
      }
      if (sp + 1u < raw_len && src[ls + sp] == '*' &&
          src[ls + sp + 1u] == '>') {
        continue;
      }
      code = src + ls;
      ign_rc = cah_strip_inline_comment(code, raw_len, &code_len);
    } else {
      if (raw_len <= 6u || src[ls + 6u] == '*' || src[ls + 6u] == '/') {
        continue;
      }
      code = src + ls + 6u;
      code_len = (raw_len - 6u > 66u) ? 66u : (raw_len - 6u);
      ign_rc = cah_strip_inline_comment(code, code_len, &code_len);
    }

    if (is_era12_cpy) {
      const char *scan = code;
      char tok[CAH_TOK_LEN];
      while (scan < code + code_len) {
        int td = 0;
        int ep1 = 0;
        int ep2 = 0;
        ign_rc = cah_next_tok(&scan, code + code_len, tok);
        if (tok[0] == '\0') {
          break;
        }
        ign_rc = cah_strip_dot(tok, &td);
        ign_rc = cah_str_ieq(tok, "POINTER", &ep1);
        ign_rc = cah_str_ieq(tok, "PROGRAM-POINTER", &ep2);
        if (ep1 || ep2) {
          io_stats->violations++;
          ign_rc = cah_log_violation(
              "COB-TYPE", path, line_no,
              "Forbidden USAGE POINTER in Era-I/II copybook", tok);
        }
      }
    }

    p = code;
    ign_rc = cah_next_tok(&p, code + code_len, t1);
    if (t1[0] == '\0' || (t1[0] == '>' && t1[1] == '>')) {
      continue;
    }
    ign_rc = cah_next_tok(&p, code + code_len, t2);
    ign_rc = cah_strip_dot(t1, &d1);
    ign_rc = cah_strip_dot(t2, &d2);

    if (is_cpy && isdigit((unsigned char)t1[0])) {
      int lvl = atoi(t1);
      if (lvl == 1) {
        size_t nlen = strlen(t2);
        if (in_hdl_rec && (!hdl_has_x8 || !hdl_has_88)) {
          io_stats->violations++;
          ign_rc = cah_log_violation(
              "COB-TYPE", path, line_no,
              "Handle missing PIC X(8) tag or 88 validator", cur_hdl_name);
        }
        in_hdl_rec = 0;
        if ((nlen > 4u && strcmp(t2 + nlen - 4u, "-HDL") == 0) ||
            (nlen > 10u && strcmp(t2 + nlen - 10u, "-COMM-AREA") == 0)) {
          int is_td = 0;
          ign_rc = cah_stmt_has_kw(src + ls, src + src_len, "TYPEDEF", &is_td);
          if (!is_td) {
            in_hdl_rec = 1;
            hdl_has_x8 = 0;
            hdl_has_88 = 0;
            strcpy(cur_hdl_name, t2);
            io_stats->handles_checked++;
          }
        }
      } else if (in_hdl_rec) {
        if ((lvl >= 2 && lvl <= 49) && !hdl_has_x8) {
          int has_x8 = 0;
          ign_rc = cah_stmt_has_kw(src + ls, src + src_len, "X(8)", &has_x8);
          if (has_x8) {
            hdl_has_x8 = 1;
          }
        } else if (lvl == 88 && hdl_has_x8) {
          hdl_has_88 = 1;
        }
      }
    }

    if (is_sdk_src) {
      int eq_prg = 0;
      int eq_mth = 0;
      int eq_fn = 0;
      int eq_prc = 0;
      int eq_div = 0;
      ign_rc = cah_str_ieq(t1, "PROGRAM-ID", &eq_prg);
      ign_rc = cah_str_ieq(t1, "METHOD-ID", &eq_mth);
      ign_rc = cah_str_ieq(t1, "FUNCTION-ID", &eq_fn);
      ign_rc = cah_str_ieq(t1, "PROCEDURE", &eq_prc);
      ign_rc = cah_str_ieq(t2, "DIVISION", &eq_div);

      if (eq_prg || eq_mth) {
        in_sdk_unit = 1;
      } else if (eq_fn) {
        in_sdk_unit = 0;
      } else if (in_proc_hdr) {
        unsigned int cp =
            (code_len + 1u + proc_hdr_len < sizeof(proc_hdr))
                ? code_len
                : (unsigned int)(sizeof(proc_hdr) - proc_hdr_len - 2u);
        if (cp > 0u) {
          proc_hdr[proc_hdr_len++] = ' ';
          memcpy(proc_hdr + proc_hdr_len, code, (size_t)cp);
          proc_hdr_len += cp;
          proc_hdr[proc_hdr_len] = '\0';
        }
        if (memchr(code, '.', (size_t)code_len) != NULL) {
          in_proc_hdr = 0;
          in_sdk_unit = 0;
          ign_rc = cah_verify_sdk_err_param(path, line_no, proc_hdr,
                                            proc_hdr_len, io_stats);
        }
      } else if (in_sdk_unit && eq_prc && eq_div) {
        proc_hdr_len = (code_len < sizeof(proc_hdr) - 1u)
                           ? code_len
                           : (unsigned int)(sizeof(proc_hdr) - 1u);
        memcpy(proc_hdr, code, (size_t)proc_hdr_len);
        proc_hdr[proc_hdr_len] = '\0';
        if (memchr(code, '.', (size_t)code_len) != NULL) {
          in_sdk_unit = 0;
          ign_rc = cah_verify_sdk_err_param(path, line_no, proc_hdr,
                                            proc_hdr_len, io_stats);
        } else {
          in_proc_hdr = 1;
        }
      }
    }
  }

  if (in_hdl_rec && (!hdl_has_x8 || !hdl_has_88)) {
    io_stats->violations++;
    ign_rc = cah_log_violation("COB-TYPE", path, line_no,
                               "Handle missing PIC X(8) tag or 88 validator",
                               cur_hdl_name);
  }
  (void)ign_rc;

  return (io_stats->violations == start_violations) ? CAH_TOOL_OK
                                                    : CAH_TOOL_ERR_VIOLATION;
}

NO_DISCARD cah_tool_err_t cah_tool_check_lint_buf(const char *vpath,
                                                  unsigned int vpath_len,
                                                  const char *src,
                                                  unsigned int src_len,
                                                  cah_lint_stats_t *io_stats) {
  char path[256];
  int is_free = 0;
  unsigned int start_violations;
  unsigned int pos = 0u;
  unsigned int line_no = 0u;
  int in_call = 0;
  int call_checked = 0;
  int await_post_call_if = 0;
  cah_tool_err_t ign_rc = CAH_TOOL_OK;

  if (vpath == NULL || src == NULL || io_stats == NULL) {
    return CAH_TOOL_ERR_INVAL;
  }
  ign_rc = cah_trim_path(vpath, vpath_len, path);
  start_violations = io_stats->violations;
  io_stats->files_checked++;
  ign_rc = cah_detect_free_fmt(src, src_len, &is_free);

  while (pos < src_len) {
    unsigned int ls = pos;
    unsigned int le = pos;
    unsigned int raw_len;
    const char *code = NULL;
    unsigned int code_len = 0u;
    const char *scan;
    char prev_tok[CAH_TOK_LEN];

    while (le < src_len && src[le] != '\n') {
      le++;
    }
    pos = (le < src_len) ? (le + 1u) : le;
    line_no++;
    raw_len = le - ls;
    if (raw_len > 0u && src[ls + raw_len - 1u] == '\r') {
      raw_len--;
    }

    if (!is_free) {
      io_stats->lines_checked++;
      if (raw_len > 72u) {
        io_stats->violations++;
        ign_rc =
            cah_log_violation("COB-LINT", path, line_no,
                              "Line exceeds 72-column Fixed/Dual bound", "");
      }
    }

    if (is_free) {
      unsigned int sp = 0u;
      while (sp < raw_len && (src[ls + sp] == ' ' || src[ls + sp] == '\t')) {
        sp++;
      }
      if (sp + 1u < raw_len && src[ls + sp] == '*' &&
          src[ls + sp + 1u] == '>') {
        continue;
      }
      code = src + ls;
      ign_rc = cah_strip_inline_comment(code, raw_len, &code_len);
    } else {
      if (raw_len <= 6u || src[ls + 6u] == '*' || src[ls + 6u] == '/') {
        continue;
      }
      code = src + ls + 6u;
      code_len = (raw_len - 6u > 66u) ? 66u : (raw_len - 6u);
      ign_rc = cah_strip_inline_comment(code, code_len, &code_len);
    }

    prev_tok[0] = '\0';
    scan = code;
    while (scan < code + code_len) {
      char tok[CAH_TOK_LEN];
      int dot = 0;
      int eq = 0;
      int prev_eq = 0;
      ign_rc = cah_next_tok(&scan, code + code_len, tok);
      if (tok[0] == '\0' || (tok[0] == '>' && tok[1] == '>')) {
        break;
      }
      ign_rc = cah_strip_dot(tok, &dot);

      if (await_post_call_if) {
        int is_if = 0;
        await_post_call_if = 0;
        ign_rc = cah_str_ieq(tok, "IF", &is_if);
        if (!is_if) {
          io_stats->violations++;
          ign_rc = cah_log_violation("COB-LINT", path, line_no,
                                     "Unchecked CALL return/error status", tok);
        }
      }

      ign_rc = cah_str_ieq(prev_tok, "STOP", &prev_eq);
      ign_rc = cah_str_ieq(tok, "RUN", &eq);
      if (prev_eq && eq) {
        io_stats->violations++;
        ign_rc = cah_log_violation("COB-LINT", path, line_no,
                                   "Prohibited STOP RUN in library code", "");
      }
      ign_rc = cah_str_ieq(prev_tok, "GOBACK", &prev_eq);
      ign_rc = cah_str_ieq(tok, "RETURNING", &eq);
      if (prev_eq && eq) {
        io_stats->violations++;
        ign_rc = cah_log_violation(
            "COB-LINT", path, line_no,
            "Prohibited GOBACK RETURNING in library code", "");
      }
      ign_rc = cah_str_ieq(prev_tok, "PROGRAM", &prev_eq);
      if (prev_eq && eq) {
        io_stats->violations++;
        ign_rc = cah_log_violation(
            "COB-LINT", path, line_no,
            "Prohibited EXIT PROGRAM RETURNING in library code", "");
      }

      ign_rc = cah_str_ieq(tok, "CALL", &eq);
      if (eq) {
        in_call = 1;
        call_checked = 0;
        io_stats->calls_checked++;
      } else if (in_call) {
        int is_ret = 0;
        int is_exc = 0;
        int is_end = 0;
        ign_rc = cah_str_ieq(tok, "RETURNING", &is_ret);
        ign_rc = cah_str_ieq(tok, "EXCEPTION", &is_exc);
        ign_rc = cah_str_ieq(tok, "END-CALL", &is_end);
        if (is_ret || is_exc || strstr(tok, "ERR") != NULL) {
          call_checked = 1;
        }
        if (is_end || dot) {
          in_call = 0;
          if (!call_checked) {
            await_post_call_if = 1;
          }
        }
      }

      strcpy(prev_tok, tok);
    }
  }

  if (await_post_call_if) {
    io_stats->violations++;
    ign_rc = cah_log_violation("COB-LINT", path, line_no,
                               "Unchecked CALL at end of file", "");
  }
  (void)ign_rc;

  return (io_stats->violations == start_violations) ? CAH_TOOL_OK
                                                    : CAH_TOOL_ERR_VIOLATION;
}

/**
 * @brief Iterates over every path in the active manifest and invokes `mode`
 *        (`1=doc`, `2=type`, `3=lint`).
 * @param[in] mode Verifier selector (`1`, `2`, or `3`).
 * @param[in,out] stats_ptr Target stats struct pointer.
 * @return CAH_TOOL_OK, CAH_TOOL_ERR_VIOLATION, or CAH_TOOL_ERR_IO.
 */
static NO_DISCARD cah_tool_err_t cah_run_manifest_pass(int mode,
                                                       void *stats_ptr) {
  const char *mpath = (g_manifest_path[0] != '\0') ? g_manifest_path
                                                   : "config/cobol-sources.lst";
  unsigned int mlen = 0u;
  unsigned int pos = 0u;
  cah_tool_err_t rc;
  cah_tool_err_t ign_rc = CAH_TOOL_OK;
  int had_violation = 0;

  rc = cah_read_into_buf(mpath, g_manifest_buf, sizeof(g_manifest_buf), &mlen);
  if (rc != CAH_TOOL_OK) {
    return rc;
  }

  while (pos < mlen) {
    unsigned int ls = pos;
    unsigned int le = pos;
    char rel[256];
    unsigned int flen = 0u;
    cah_tool_err_t frc;

    while (le < mlen && g_manifest_buf[le] != '\n') {
      le++;
    }
    pos = (le < mlen) ? (le + 1u) : le;
    ign_rc = cah_trim_path(g_manifest_buf + ls, le - ls, rel);
    if (rel[0] == '\0' || rel[0] == '#') {
      continue;
    }
    if (mode == 3) {
      int is_lib =
          (strncmp(rel, "include/", 8u) == 0 || strncmp(rel, "src/", 4u) == 0 ||
           strcmp(rel, "generated/cobol_abstract_http_raw.cbl") == 0)
              ? 1
              : 0;
      if (!is_lib) {
        continue;
      }
    }

    frc = cah_read_into_buf(rel, g_source_buf, sizeof(g_source_buf), &flen);
    if (frc != CAH_TOOL_OK) {
      (void)ign_rc;
      return frc;
    }
    if (mode == 1) {
      frc = cah_tool_check_doc_buf(rel, (unsigned int)strlen(rel), g_source_buf,
                                   flen, (cah_doc_stats_t *)stats_ptr);
    } else if (mode == 2) {
      frc =
          cah_tool_check_type_buf(rel, (unsigned int)strlen(rel), g_source_buf,
                                  flen, (cah_type_stats_t *)stats_ptr);
    } else {
      frc =
          cah_tool_check_lint_buf(rel, (unsigned int)strlen(rel), g_source_buf,
                                  flen, (cah_lint_stats_t *)stats_ptr);
    }
    if (frc != CAH_TOOL_OK) {
      had_violation = 1;
    }
  }
  (void)ign_rc;

  return had_violation ? CAH_TOOL_ERR_VIOLATION : CAH_TOOL_OK;
}

NO_DISCARD cah_tool_err_t cah_tool_check_doc_repo(cah_doc_stats_t *out_stats) {
  if (out_stats == NULL) {
    return CAH_TOOL_ERR_INVAL;
  }
  memset(out_stats, 0, sizeof(*out_stats));
  return cah_run_manifest_pass(1, out_stats);
}

NO_DISCARD cah_tool_err_t
cah_tool_check_type_repo(cah_type_stats_t *out_stats) {
  if (out_stats == NULL) {
    return CAH_TOOL_ERR_INVAL;
  }
  memset(out_stats, 0, sizeof(*out_stats));
  return cah_run_manifest_pass(2, out_stats);
}

NO_DISCARD cah_tool_err_t
cah_tool_check_lint_repo(cah_lint_stats_t *out_stats) {
  if (out_stats == NULL) {
    return CAH_TOOL_ERR_INVAL;
  }
  memset(out_stats, 0, sizeof(*out_stats));
  return cah_run_manifest_pass(3, out_stats);
}

/* ========================================================================= */
/* COBOL Source Coverage Instrumenter, Runtime Recorder & 100% Gate          */
/* ========================================================================= */

/**
 * @brief Resolves active coverage TSV or binary hit file path.
 * @param[in] override_buf Configured override buffer (`g_probes_path` etc.).
 * @param[in] env_name Environment variable name to consult when empty.
 * @param[in] def_path Default path fallback.
 * @param[out] out_path Receives resolved file path pointer.
 * @return CAH_TOOL_OK.
 */
static NO_DISCARD cah_tool_err_t cah_resolve_cov_path(const char *override_buf,
                                                      const char *env_name,
                                                      const char *def_path,
                                                      const char **out_path) {
  const char *ev;
  if (override_buf[0] != '\0') {
    *out_path = override_buf;
    return CAH_TOOL_OK;
  }
  ev = getenv(env_name);
  *out_path = (ev != NULL && ev[0] != '\0') ? ev : def_path;
  return CAH_TOOL_OK;
}

NO_DISCARD cah_tool_err_t cah_cov_set_paths(const char *probes_path,
                                            const char *data_path) {
  memset(g_cov_seen, 0, sizeof(g_cov_seen));
  if (probes_path == NULL || probes_path[0] == '\0') {
    g_probes_path[0] = '\0';
  } else {
    size_t plen = strlen(probes_path);
    if (plen >= sizeof(g_probes_path)) {
      return CAH_TOOL_ERR_INVAL;
    }
    memcpy(g_probes_path, probes_path, plen + 1u);
  }
  if (data_path == NULL || data_path[0] == '\0') {
    g_cov_data_path[0] = '\0';
  } else {
    size_t dlen = strlen(data_path);
    if (dlen >= sizeof(g_cov_data_path)) {
      return CAH_TOOL_ERR_INVAL;
    }
    memcpy(g_cov_data_path, data_path, dlen + 1u);
  }
  return CAH_TOOL_OK;
}

NO_DISCARD cah_tool_err_t cah_cov_hit_str(const char *id6) {
  unsigned int pid = 0u;
  unsigned int i;
  const char *dpath = NULL;
  FILE *fp;
  size_t wr;
  cah_tool_err_t ign_rc = CAH_TOOL_OK;

  if (id6 == NULL) {
    return CAH_TOOL_ERR_INVAL;
  }
  for (i = 0u; i < 6u; i++) {
    if (!isdigit((unsigned char)id6[i])) {
      return CAH_TOOL_ERR_INVAL;
    }
    pid = pid * 10u + (unsigned int)(id6[i] - '0');
  }
  if (pid == 0u || pid >= CAH_MAX_PROBES) {
    return CAH_TOOL_ERR_INVAL;
  }
  if (g_cov_seen[pid] == 0u) {
    g_cov_seen[pid] = 1u;
    ign_rc = cah_resolve_cov_path(g_cov_data_path, "CAH_COV_DATA_FILE",
                                  "build-cov/cov-hits.bin", &dpath);
    fp = fopen(dpath, "ab");
    if (fp == NULL) {
      (void)ign_rc;
      return CAH_TOOL_ERR_IO;
    }
    wr = fwrite(&pid, sizeof(unsigned int), 1u, fp);
    (void)wr;
    fclose(fp);
  }
  if (g_cov_data_path[0] != '\0' && g_cov_env_seen[pid] == 0u) {
    const char *env_dpath = getenv("CAH_COV_DATA_FILE");
    if (env_dpath != NULL && env_dpath[0] != '\0' &&
        strcmp(env_dpath, g_cov_data_path) != 0) {
      FILE *efp = fopen(env_dpath, "ab");
      g_cov_env_seen[pid] = 1u;
      if (efp != NULL) {
        wr = fwrite(&pid, sizeof(unsigned int), 1u, efp);
        (void)wr;
        fclose(efp);
      }
    }
  }
  (void)ign_rc;
  return CAH_TOOL_OK;
}

/**
 * @brief Appends raw bytes + newline into `w->out_src`.
 * @param[in,out] w Instrumenter writer state.
 * @param[in] text Line text without trailing newline.
 * @param[in] len Byte length of `text`.
 * @return CAH_TOOL_OK.
 */
static NO_DISCARD cah_tool_err_t cah_inst_raw_line(cah_inst_writer_t *w,
                                                   const char *text,
                                                   unsigned int len) {
  if (w->out_len + len + 2u > w->out_cap) {
    w->overflow = 1;
    return CAH_TOOL_OK;
  }
  if (len > 0u) {
    memcpy(w->out_src + w->out_len, text, (size_t)len);
    w->out_len += len;
  }
  w->out_src[w->out_len++] = '\n';
  w->out_src[w->out_len] = '\0';
  return CAH_TOOL_OK;
}

/**
 * @brief Flushes any buffered Area B tokens in `w->line_buf` to `w->out_src`.
 * @param[in,out] w Instrumenter writer state.
 * @return CAH_TOOL_OK.
 */
static NO_DISCARD cah_tool_err_t cah_inst_flush_line(cah_inst_writer_t *w) {
  cah_tool_err_t ign_rc;
  if (w->line_len > 0u) {
    ign_rc = cah_inst_raw_line(w, w->line_buf, w->line_len);
    (void)ign_rc;
    w->line_len = 0u;
  }
  return CAH_TOOL_OK;
}

/**
 * @brief Appends one Area B token to `w->line_buf`, wrapping at column 71 in
 *        Fixed format.
 * @param[in,out] w Instrumenter writer state.
 * @param[in] tok NUL-terminated token string.
 * @return CAH_TOOL_OK.
 */
static NO_DISCARD cah_tool_err_t cah_inst_put_tok(cah_inst_writer_t *w,
                                                  const char *tok) {
  unsigned int tlen = (unsigned int)strlen(tok);
  unsigned int max_col = w->is_free ? 200u : 71u;
  const char *indent = w->is_free ? "    " : "000000     ";
  unsigned int ilen = w->is_free ? 4u : 11u;
  cah_tool_err_t ign_rc;

  if (w->line_len > 0u && w->line_len + 1u + tlen > max_col) {
    ign_rc = cah_inst_flush_line(w);
    (void)ign_rc;
  }
  if (w->line_len == 0u) {
    memcpy(w->line_buf, indent, (size_t)ilen);
    w->line_len = ilen;
  } else {
    w->line_buf[w->line_len++] = ' ';
  }
  memcpy(w->line_buf + w->line_len, tok, (size_t)tlen);
  w->line_len += tlen;
  return CAH_TOOL_OK;
}

/**
 * @brief Appends a period `.` onto the active Area B line and flushes it.
 * @param[in,out] w Instrumenter writer state.
 * @return CAH_TOOL_OK.
 */
static NO_DISCARD cah_tool_err_t cah_inst_put_dot(cah_inst_writer_t *w) {
  cah_tool_err_t ign_rc;
  if (w->line_len == 0u) {
    ign_rc = cah_inst_put_tok(w, ".");
    (void)ign_rc;
  } else {
    w->line_buf[w->line_len++] = '.';
  }
  return cah_inst_flush_line(w);
}

/**
 * @brief Emits a coverage probe `CALL` line and records a TSV row.
 * @param[in,out] w Instrumenter writer state.
 * @param[in] kind Probe metric kind (`'F'`, `'L'`, or `'B'`).
 * @param[in] line_no 1-based original COBOL line number.
 * @param[in] detail Human-readable unit/statement/branch label.
 * @return CAH_TOOL_OK.
 */
static NO_DISCARD cah_tool_err_t cah_inst_emit_probe(cah_inst_writer_t *w,
                                                     char kind,
                                                     unsigned int line_no,
                                                     const char *detail) {
  unsigned int pid = (*w->next_id)++;
  char call_line[80];
  char tsv_row[600];
  int tsv_n;
  const char *callee = w->is_covr_unit ? "cah_cov_hit_str" : "CAHCOVR";
  cah_tool_err_t ign_rc;

  ign_rc = cah_inst_flush_line(w);
  if (w->is_free) {
    sprintf(call_line, "    CALL \"%s\" USING \"%06u\" RETURNING %s END-CALL",
            callee, pid, w->is_covr_unit ? "WS-RC" : "OMITTED");
  } else {
    sprintf(call_line, "000000     CALL \"%s\" USING \"%06u\" RETURNING %s",
            callee, pid, w->is_covr_unit ? "WS-RC" : "OMITTED");
    ign_rc = cah_inst_raw_line(w, call_line, (unsigned int)strlen(call_line));
    strcpy(call_line, "000000     END-CALL");
  }
  ign_rc = cah_inst_raw_line(w, call_line, (unsigned int)strlen(call_line));
  (void)ign_rc;

  if (kind == 'F') {
    w->stats->fn_probes++;
  } else if (kind == 'L') {
    w->stats->line_probes++;
  } else {
    w->stats->branch_probes++;
  }

  tsv_n = sprintf(tsv_row, "%06u\t%c\t%s\t%u\t%s\n", pid, kind, w->vpath,
                  line_no, detail);
  if (*w->tsv_len + (unsigned int)tsv_n + 1u > w->tsv_cap) {
    w->overflow = 1;
    return CAH_TOOL_OK;
  }
  memcpy(w->out_tsv + *w->tsv_len, tsv_row, (size_t)tsv_n);
  *w->tsv_len += (unsigned int)tsv_n;
  w->out_tsv[*w->tsv_len] = '\0';
  return CAH_TOOL_OK;
}

/**
 * @brief Unwinds all open period-terminated `IF` scopes before `.`.
 * @param[in,out] w Instrumenter writer state.
 * @return CAH_TOOL_OK.
 */
static NO_DISCARD cah_tool_err_t
cah_inst_unwind_ifs_for_dot(cah_inst_writer_t *w) {
  cah_tool_err_t ign_rc = CAH_TOOL_OK;
  while (w->if_depth > 0) {
    w->if_depth--;
    if (!w->if_has_else[w->if_depth]) {
      ign_rc = cah_inst_flush_line(w);
      ign_rc = cah_inst_put_tok(w, "ELSE");
      ign_rc = cah_inst_flush_line(w);
      ign_rc = cah_inst_emit_probe(w, 'B', w->if_line[w->if_depth],
                                   "IF-IMPLICIT-ELSE");
    }
  }
  (void)ign_rc;
  return CAH_TOOL_OK;
}

/**
 * @brief Classifies whether `tok` is an executable COBOL statement-starter
 * verb.
 * @param[in] tok Candidate token (without trailing `.`).
 * @param[out] out_is_verb Receives 1 if `tok` starts a statement, else 0.
 * @return CAH_TOOL_OK.
 */
static NO_DISCARD cah_tool_err_t cah_is_stmt_verb(const char *tok,
                                                  int *out_is_verb) {
  static const char *const verbs[] = {
      "MOVE",       "COMPUTE",  "ADD",     "SUBTRACT", "MULTIPLY", "DIVIDE",
      "STRING",     "UNSTRING", "INSPECT", "CALL",     "PERFORM",  "SET",
      "INITIALIZE", "DISPLAY",  "ACCEPT",  "JSON",     "IF",       "EVALUATE",
      "SEARCH",     "CONTINUE", "NEXT",    "GOBACK",   "EXIT",     "STOP"};
  unsigned int i;
  cah_tool_err_t ign_rc = CAH_TOOL_OK;
  if (tok[0] == '"' || tok[0] == '\'' || !isalpha((unsigned char)tok[0])) {
    *out_is_verb = 0;
    return CAH_TOOL_OK;
  }
  for (i = 0u; i < (unsigned int)(sizeof(verbs) / sizeof(verbs[0])); i++) {
    int eq = 0;
    ign_rc = cah_str_ieq(tok, verbs[i], &eq);
    if (eq) {
      *out_is_verb = 1;
      (void)ign_rc;
      return CAH_TOOL_OK;
    }
  }
  (void)ign_rc;
  *out_is_verb = 0;
  return CAH_TOOL_OK;
}

/**
 * @brief Processes one `PROCEDURE DIVISION` Area B token in
 * `cah_tool_inst_buf`.
 * @param[in,out] w Instrumenter writer state.
 * @param[in] raw_tok Raw token (may carry trailing `.`).
 * @param[in] line_no 1-based original line number.
 * @return CAH_TOOL_OK.
 */
static NO_DISCARD cah_tool_err_t cah_inst_proc_token(cah_inst_writer_t *w,
                                                     const char *raw_tok,
                                                     unsigned int line_no) {
  char tok[CAH_INST_TOK_LEN];
  int dot = 0;
  int eq = 0;
  int is_verb = 0;
  cah_tool_err_t ign_rc = CAH_TOOL_OK;

  strcpy(tok, raw_tok);
  ign_rc = cah_strip_dot(tok, &dot);

  if (tok[0] == '\0' && dot) {
    ign_rc = cah_inst_unwind_ifs_for_dot(w);
    ign_rc = cah_inst_put_dot(w);
    (void)ign_rc;
    w->in_cond = 0;
    w->in_search = 0;
    return CAH_TOOL_OK;
  }

  /* Follow-ups for two-token control headers: WHEN OTHER, AT END, PERFORM */
  if (w->in_cond == 2) {
    ign_rc = cah_str_ieq(tok, "OTHER", &eq);
    if (eq) {
      ign_rc = cah_inst_put_tok(w, tok);
      ign_rc = cah_inst_flush_line(w);
      ign_rc = cah_inst_emit_probe(w, 'B', line_no, "WHEN-OTHER");
      w->in_cond = 0;
      if (dot) {
        ign_rc = cah_inst_put_dot(w);
      }
      (void)ign_rc;
      return CAH_TOOL_OK;
    }
    w->in_cond = 3;
  } else if (w->in_cond == 4) {
    ign_rc = cah_inst_put_tok(w, tok);
    ign_rc = cah_inst_flush_line(w);
    ign_rc = cah_inst_emit_probe(w, 'B', line_no, "SEARCH-AT-END");
    (void)ign_rc;
    w->in_cond = 0;
    return CAH_TOOL_OK;
  } else if (w->in_cond == 5) {
    int eq_u = 0;
    int eq_v = 0;
    ign_rc = cah_str_ieq(tok, "UNTIL", &eq_u);
    ign_rc = cah_str_ieq(tok, "VARYING", &eq_v);
    w->in_cond = (eq_u || eq_v) ? 6 : 0;
  }

  ign_rc = cah_str_ieq(tok, "ELSE", &eq);
  if (eq) {
    if (w->if_depth > 0) {
      w->if_has_else[w->if_depth - 1] = 1;
    }
    ign_rc = cah_inst_flush_line(w);
    ign_rc = cah_inst_put_tok(w, "ELSE");
    ign_rc = cah_inst_flush_line(w);
    ign_rc = cah_inst_emit_probe(w, 'B', line_no, "ELSE");
    (void)ign_rc;
    w->in_cond = 0;
    return CAH_TOOL_OK;
  }

  ign_rc = cah_str_ieq(tok, "END-IF", &eq);
  if (eq) {
    ign_rc = cah_inst_flush_line(w);
    if (w->if_depth > 0) {
      w->if_depth--;
      if (!w->if_has_else[w->if_depth]) {
        ign_rc = cah_inst_put_tok(w, "ELSE");
        ign_rc = cah_inst_flush_line(w);
        ign_rc = cah_inst_emit_probe(w, 'B', w->if_line[w->if_depth],
                                     "IF-IMPLICIT-ELSE");
      }
    }
    ign_rc = cah_inst_put_tok(w, "END-IF");
    if (dot) {
      ign_rc = cah_inst_unwind_ifs_for_dot(w);
      ign_rc = cah_inst_put_dot(w);
      w->in_search = 0;
    } else {
      ign_rc = cah_inst_flush_line(w);
    }
    (void)ign_rc;
    w->in_cond = 0;
    return CAH_TOOL_OK;
  }

  ign_rc = cah_str_ieq(tok, "WHEN", &eq);
  if (eq) {
    ign_rc = cah_inst_flush_line(w);
    ign_rc = cah_inst_put_tok(w, "WHEN");
    (void)ign_rc;
    w->in_cond = 2;
    return CAH_TOOL_OK;
  }

  if (w->in_search) {
    ign_rc = cah_str_ieq(tok, "AT", &eq);
    if (eq) {
      ign_rc = cah_inst_flush_line(w);
      ign_rc = cah_inst_put_tok(w, "AT");
      (void)ign_rc;
      w->in_cond = 4;
      return CAH_TOOL_OK;
    }
  }

  ign_rc = cah_starts_ieq(tok, "END-", &eq);
  if (eq) {
    int eq_es = 0;
    ign_rc = cah_str_ieq(tok, "END-SEARCH", &eq_es);
    if (eq_es) {
      w->in_search = 0;
    }
    ign_rc = cah_inst_flush_line(w);
    ign_rc = cah_inst_put_tok(w, tok);
    if (dot) {
      ign_rc = cah_inst_unwind_ifs_for_dot(w);
      ign_rc = cah_inst_put_dot(w);
      w->in_search = 0;
    } else {
      ign_rc = cah_inst_flush_line(w);
    }
    (void)ign_rc;
    w->in_cond = 0;
    return CAH_TOOL_OK;
  }

  ign_rc = cah_is_stmt_verb(tok, &is_verb);
  if (is_verb) {
    int eq_if = 0;
    int eq_sr = 0;
    int eq_pf = 0;
    if (w->in_cond == 1 || w->in_cond == 3 || w->in_cond == 6) {
      const char *blbl = (w->in_cond == 1)
                             ? "IF-TRUE"
                             : ((w->in_cond == 3) ? "WHEN" : "PERFORM-BODY");
      ign_rc = cah_inst_flush_line(w);
      ign_rc = cah_inst_emit_probe(w, 'B', line_no, blbl);
      w->in_cond = 0;
    }
    ign_rc = cah_inst_flush_line(w);
    if (line_no != w->last_line) {
      ign_rc = cah_inst_emit_probe(w, 'L', line_no, tok);
      w->last_line = line_no;
    }
    ign_rc = cah_str_ieq(tok, "IF", &eq_if);
    ign_rc = cah_str_ieq(tok, "SEARCH", &eq_sr);
    ign_rc = cah_str_ieq(tok, "PERFORM", &eq_pf);
    if (eq_if) {
      if (w->if_depth < CAH_MAX_IF_DEPTH) {
        w->if_has_else[w->if_depth] = 0;
        w->if_line[w->if_depth] = line_no;
        w->if_depth++;
      }
      w->in_cond = 1;
    } else if (eq_sr) {
      w->in_search = 1;
    } else if (eq_pf) {
      w->in_cond = 5;
    }
    ign_rc = cah_inst_put_tok(w, tok);
    if (dot) {
      ign_rc = cah_inst_unwind_ifs_for_dot(w);
      ign_rc = cah_inst_put_dot(w);
      w->in_cond = 0;
      w->in_search = 0;
    }
    (void)ign_rc;
    return CAH_TOOL_OK;
  }

  ign_rc = cah_inst_put_tok(w, tok);
  if (dot) {
    ign_rc = cah_inst_unwind_ifs_for_dot(w);
    ign_rc = cah_inst_put_dot(w);
    w->in_cond = 0;
    w->in_search = 0;
  }
  (void)ign_rc;
  return CAH_TOOL_OK;
}

NO_DISCARD cah_tool_err_t
cah_tool_inst_buf(const char *vpath, unsigned int vpath_len, const char *src,
                  unsigned int src_len, char *out_src, unsigned int out_cap,
                  unsigned int *out_len, unsigned int *io_next_id,
                  char *out_tsv, unsigned int tsv_cap, unsigned int *io_tsv_len,
                  cah_inst_stats_t *io_stats) {
  char path[256];
  cah_inst_writer_t w;
  unsigned int pos = 0u;
  unsigned int line_no = 0u;
  int div = 0;
  int in_proc_hdr = 0;
  int need_unit_probe = 0;
  unsigned int unit_line = 1u;
  char cur_unit[CAH_TOK_LEN];
  char def_syms[16][CAH_TOK_LEN];
  unsigned int def_cnt = 0u;
  int pp_active = 1;
  int pp_in_if = 0;
  int pp_if_took = 0;
  cah_tool_err_t ign_rc = CAH_TOOL_OK;

  if (vpath == NULL || src == NULL || out_src == NULL || out_len == NULL ||
      io_next_id == NULL || out_tsv == NULL || io_tsv_len == NULL ||
      io_stats == NULL || out_cap < 64u || tsv_cap < 64u) {
    return CAH_TOOL_ERR_INVAL;
  }
  if (*io_next_id == 0u) {
    *io_next_id = 1u;
  }
  ign_rc = cah_trim_path(vpath, vpath_len, path);
  memset(&w, 0, sizeof(w));
  w.vpath = path;
  ign_rc = cah_detect_free_fmt(src, src_len, &w.is_free);
  w.out_src = out_src;
  w.out_cap = out_cap;
  w.next_id = io_next_id;
  w.out_tsv = out_tsv;
  w.tsv_cap = tsv_cap;
  w.tsv_len = io_tsv_len;
  w.stats = io_stats;
  out_src[0] = '\0';
  cur_unit[0] = '\0';
  io_stats->files_inst++;

  while (pos < src_len) {
    unsigned int ls = pos;
    unsigned int le = pos;
    unsigned int raw_len;
    const char *code = NULL;
    unsigned int code_len = 0u;
    const char *p;
    char t1[CAH_INST_TOK_LEN];
    char t2[CAH_INST_TOK_LEN];
    int d1 = 0;
    int d2 = 0;
    int eq = 0;

    while (le < src_len && src[le] != '\n') {
      le++;
    }
    pos = (le < src_len) ? (le + 1u) : le;
    line_no++;
    raw_len = le - ls;
    if (raw_len > 0u && src[ls + raw_len - 1u] == '\r') {
      raw_len--;
    }

    if (w.is_free) {
      unsigned int sp = 0u;
      while (sp < raw_len && (src[ls + sp] == ' ' || src[ls + sp] == '\t')) {
        sp++;
      }
      if (sp + 1u < raw_len && src[ls + sp] == '*' &&
          src[ls + sp + 1u] == '>') {
        if (div != 4) {
          ign_rc = cah_inst_raw_line(&w, src + ls, raw_len);
        }
        continue;
      }
      code = src + ls;
      ign_rc = cah_strip_inline_comment(code, raw_len, &code_len);
    } else {
      if (raw_len <= 6u || src[ls + 6u] == '*' || src[ls + 6u] == '/') {
        if (div != 4) {
          ign_rc = cah_inst_raw_line(&w, src + ls, raw_len);
        }
        continue;
      }
      code = src + ls + 6u;
      code_len = (raw_len - 6u > 66u) ? 66u : (raw_len - 6u);
      ign_rc = cah_strip_inline_comment(code, code_len, &code_len);
    }

    p = code;
    ign_rc = cah_next_tok_cap(&p, code + code_len, t1, sizeof(t1));
    if (t1[0] == '\0') {
      if (div != 4) {
        ign_rc = cah_inst_raw_line(&w, src + ls, raw_len);
      }
      continue;
    }

    /* Conditional compilation directives >>DEFINE / >>IF / >>ELSE / >>END-IF */
    if (t1[0] == '>' && t1[1] == '>') {
      int is_def = 0;
      int is_if = 0;
      int is_el = 0;
      int is_ei = 0;
      ign_rc = cah_next_tok_cap(&p, code + code_len, t2, sizeof(t2));
      ign_rc = cah_str_ieq(t1, ">>DEFINE", &is_def);
      ign_rc = cah_str_ieq(t1, ">>IF", &is_if);
      ign_rc = cah_str_ieq(t1, ">>ELSE", &is_el);
      ign_rc = cah_str_ieq(t1, ">>END-IF", &is_ei);
      if (is_def && t2[0] != '\0' && def_cnt < 16u) {
        ign_rc = cah_copy_tok_trunc(def_syms[def_cnt], t2);
        def_cnt++;
      } else if (is_if) {
        unsigned int di;
        int found = 0;
        for (di = 0u; di < def_cnt; di++) {
          ign_rc = cah_str_ieq(t2, def_syms[di], &found);
          if (found) {
            break;
          }
        }
        pp_in_if = 1;
        pp_if_took = found;
        pp_active = found;
      } else if (is_el && pp_in_if) {
        pp_active = pp_if_took ? 0 : 1;
      } else if (is_ei && pp_in_if) {
        pp_in_if = 0;
        pp_active = 1;
      }
      ign_rc = cah_inst_flush_line(&w);
      ign_rc = cah_inst_raw_line(&w, src + ls, raw_len);
      continue;
    }

    if (!pp_active) {
      ign_rc = cah_inst_raw_line(&w, src + ls, raw_len);
      continue;
    }

    ign_rc = cah_next_tok_cap(&p, code + code_len, t2, sizeof(t2));
    ign_rc = cah_strip_dot(t1, &d1);
    ign_rc = cah_strip_dot(t2, &d2);

    if (in_proc_hdr) {
      ign_rc = cah_inst_raw_line(&w, src + ls, raw_len);
      if (memchr(code, '.', (size_t)code_len) != NULL) {
        in_proc_hdr = 0;
        div = 4;
        need_unit_probe = 1;
        w.if_depth = 0;
        w.in_cond = 0;
        w.in_search = 0;
        w.last_line = 0u;
      }
      continue;
    }

    if (div != 4) {
      int eq_id = 0;
      int eq_pr = 0;
      int eq_dv = 0;
      int eq_pg = 0;
      int eq_fn = 0;
      int eq_mt = 0;
      ign_rc = cah_inst_raw_line(&w, src + ls, raw_len);
      ign_rc = cah_str_ieq(t1, "IDENTIFICATION", &eq_id);
      ign_rc = cah_str_ieq(t1, "PROCEDURE", &eq_pr);
      ign_rc = cah_str_ieq(t2, "DIVISION", &eq_dv);
      ign_rc = cah_str_ieq(t1, "PROGRAM-ID", &eq_pg);
      ign_rc = cah_str_ieq(t1, "FUNCTION-ID", &eq_fn);
      ign_rc = cah_str_ieq(t1, "METHOD-ID", &eq_mt);
      if (eq_id) {
        div = 1;
      } else if (div == 1 && (eq_pg || eq_fn || eq_mt)) {
        ign_rc = cah_copy_tok_trunc(cur_unit, t2);
        unit_line = line_no;
        ign_rc = cah_str_ieq(cur_unit, "CAHCOVR", &w.is_covr_unit);
      } else if (eq_pr && eq_dv) {
        if (memchr(code, '.', (size_t)code_len) != NULL) {
          div = 4;
          need_unit_probe = 1;
          w.if_depth = 0;
          w.in_cond = 0;
          w.in_search = 0;
          w.last_line = 0u;
        } else {
          in_proc_hdr = 1;
        }
      }
      continue;
    }

    /* Inside active PROCEDURE DIVISION (div == 4) */
    ign_rc = cah_str_ieq(t1, "END", &eq);
    if (eq) {
      int ep = 0;
      int ef = 0;
      int em = 0;
      ign_rc = cah_str_ieq(t2, "PROGRAM", &ep);
      ign_rc = cah_str_ieq(t2, "FUNCTION", &ef);
      ign_rc = cah_str_ieq(t2, "METHOD", &em);
      if (ep || ef || em) {
        ign_rc = cah_inst_flush_line(&w);
        ign_rc = cah_inst_raw_line(&w, src + ls, raw_len);
        div = 0;
        continue;
      }
    }

    {
      int area_a = 0;
      int is_v = 0;
      int is_e = 0;
      int is_sec = 0;
      ign_rc = cah_is_stmt_verb(t1, &is_v);
      ign_rc = cah_starts_ieq(t1, "END-", &is_e);
      if (!is_v && !is_e) {
        int eq_el = 0;
        int eq_wh = 0;
        ign_rc = cah_str_ieq(t1, "ELSE", &eq_el);
        ign_rc = cah_str_ieq(t1, "WHEN", &eq_wh);
        if (!eq_el && !eq_wh) {
          if (w.is_free) {
            area_a = (code_len > 0u && isalpha((unsigned char)code[0])) ? 1 : 0;
          } else {
            unsigned int k;
            for (k = 1u; k <= 4u && k < code_len; k++) {
              if (code[k] != ' ') {
                area_a = 1;
              }
            }
          }
        }
      }
      ign_rc = cah_str_ieq(t2, "SECTION", &is_sec);
      if (area_a && (d1 || is_sec)) {
        char hdr_line[CAH_INST_TOK_LEN + 32];
        ign_rc = cah_inst_flush_line(&w);
        if (w.is_free) {
          if (is_sec) {
            sprintf(hdr_line, "%s SECTION.", t1);
          } else {
            sprintf(hdr_line, "%s.", t1);
          }
        } else {
          if (is_sec) {
            sprintf(hdr_line, "000000 %s SECTION.", t1);
          } else {
            sprintf(hdr_line, "000000 %s.", t1);
          }
        }
        ign_rc =
            cah_inst_raw_line(&w, hdr_line, (unsigned int)strlen(hdr_line));
        if (need_unit_probe) {
          ign_rc = cah_inst_emit_probe(&w, 'F', unit_line, cur_unit);
          need_unit_probe = 0;
        }
        ign_rc = cah_inst_emit_probe(&w, 'F', line_no, t1);
        w.last_line = 0u;
        continue;
      }
    }

    /* Tokenize active Area B code slice */
    p = code;
    while (p < code + code_len) {
      char rtok[CAH_INST_TOK_LEN];
      ign_rc = cah_next_tok_cap(&p, code + code_len, rtok, sizeof(rtok));
      if (rtok[0] == '\0') {
        break;
      }
      ign_rc = cah_inst_proc_token(&w, rtok, line_no);
    }
  }

  ign_rc = cah_inst_flush_line(&w);
  (void)ign_rc;
  *out_len = w.out_len;
  return w.overflow ? CAH_TOOL_ERR_IO : CAH_TOOL_OK;
}

NO_DISCARD cah_tool_err_t cah_tool_inst_repo(const char *out_dir,
                                             unsigned int out_dir_len,
                                             cah_inst_stats_t *out_stats) {
  const char *mpath = (g_manifest_path[0] != '\0') ? g_manifest_path
                                                   : "config/cobol-sources.lst";
  const char *ppath = NULL;
  char odir[256];
  unsigned int mlen = 0u;
  unsigned int pos = 0u;
  unsigned int next_id = 1u;
  unsigned int tsv_len = 0u;
  cah_tool_err_t rc;
  cah_tool_err_t ign_rc = CAH_TOOL_OK;

  if (out_dir == NULL || out_stats == NULL) {
    return CAH_TOOL_ERR_INVAL;
  }
  ign_rc = cah_trim_path(out_dir, out_dir_len, odir);
  if (odir[0] == '\0') {
    (void)ign_rc;
    return CAH_TOOL_ERR_INVAL;
  }
  memset(out_stats, 0, sizeof(*out_stats));
  g_tsv_buf[0] = '\0';

  rc = cah_read_into_buf(mpath, g_manifest_buf, sizeof(g_manifest_buf), &mlen);
  if (rc != CAH_TOOL_OK) {
    (void)ign_rc;
    return rc;
  }

  while (pos < mlen) {
    unsigned int ls = pos;
    unsigned int le = pos;
    char rel[256];
    char dst_path[544];
    size_t rlen;
    unsigned int flen = 0u;
    unsigned int ilen = 0u;
    unsigned int i;

    while (le < mlen && g_manifest_buf[le] != '\n') {
      le++;
    }
    pos = (le < mlen) ? (le + 1u) : le;
    ign_rc = cah_trim_path(g_manifest_buf + ls, le - ls, rel);
    rlen = strlen(rel);
    if (rlen < 5u || rel[0] == '#' || strcmp(rel + rlen - 4u, ".cbl") != 0) {
      continue;
    }
    if (strncmp(rel, "src/", 4u) != 0 && strncmp(rel, "tools/", 6u) != 0) {
      continue;
    }

    rc = cah_read_into_buf(rel, g_source_buf, sizeof(g_source_buf), &flen);
    if (rc != CAH_TOOL_OK) {
      (void)ign_rc;
      return rc;
    }
    rc = cah_tool_inst_buf(
        rel, (unsigned int)rlen, g_source_buf, flen, g_inst_out_buf,
        (unsigned int)sizeof(g_inst_out_buf), &ilen, &next_id, g_tsv_buf,
        (unsigned int)sizeof(g_tsv_buf), &tsv_len, out_stats);
    if (rc != CAH_TOOL_OK) {
      (void)ign_rc;
      return rc;
    }
    sprintf(dst_path, "%s/%s", odir, rel);
    for (i = (unsigned int)strlen(odir) + 1u; dst_path[i] != '\0'; i++) {
      if (dst_path[i] == '/') {
        dst_path[i] = '_';
      }
    }
    rc = cah_write_buf_file(dst_path, g_inst_out_buf, ilen);
    if (rc != CAH_TOOL_OK) {
      (void)ign_rc;
      return rc;
    }
  }

  ign_rc = cah_resolve_cov_path(g_probes_path, "CAH_COV_PROBES_FILE",
                                "build-cov/cov-probes.tsv", &ppath);
  (void)ign_rc;
  return cah_write_buf_file(ppath, g_tsv_buf, tsv_len);
}

NO_DISCARD cah_tool_err_t cah_tool_check_cov(cah_cov_stats_t *out_stats) {
  const char *ppath = NULL;
  const char *dpath = NULL;
  unsigned char hits[CAH_MAX_PROBES];
  unsigned int tlen = 0u;
  unsigned int pos = 0u;
  FILE *dfp;
  cah_tool_err_t rc;
  cah_tool_err_t ign_rc = CAH_TOOL_OK;

  if (out_stats == NULL) {
    return CAH_TOOL_ERR_INVAL;
  }
  memset(out_stats, 0, sizeof(*out_stats));
  memset(hits, 0, sizeof(hits));

  ign_rc = cah_resolve_cov_path(g_probes_path, "CAH_COV_PROBES_FILE",
                                "build-cov/cov-probes.tsv", &ppath);
  ign_rc = cah_resolve_cov_path(g_cov_data_path, "CAH_COV_DATA_FILE",
                                "build-cov/cov-hits.bin", &dpath);

  rc = cah_read_into_buf(ppath, g_tsv_buf, sizeof(g_tsv_buf), &tlen);
  if (rc != CAH_TOOL_OK) {
    (void)ign_rc;
    return rc;
  }

  dfp = fopen(dpath, "rb");
  if (dfp != NULL) {
    unsigned int pid = 0u;
    while (fread(&pid, sizeof(unsigned int), 1u, dfp) == 1u) {
      if (pid > 0u && pid < CAH_MAX_PROBES) {
        hits[pid] = 1u;
      }
    }
    fclose(dfp);
  }

  while (pos < tlen) {
    unsigned int ls = pos;
    unsigned int le = pos;
    char row[600];
    unsigned int rlen;
    unsigned int pid = 0u;
    char kind = '\0';
    char fpath[256];
    unsigned int lno = 0u;
    char detail[128];

    while (le < tlen && g_tsv_buf[le] != '\n') {
      le++;
    }
    pos = (le < tlen) ? (le + 1u) : le;
    rlen = le - ls;
    if (rlen == 0u || rlen >= sizeof(row)) {
      continue;
    }
    memcpy(row, g_tsv_buf + ls, (size_t)rlen);
    row[rlen] = '\0';
    fpath[0] = '\0';
    detail[0] = '\0';
    if (sscanf(row, "%u\t%c\t%255[^\t]\t%u\t%127[^\r\n]", &pid, &kind, fpath,
               &lno, detail) < 4 ||
        pid == 0u || pid >= CAH_MAX_PROBES) {
      continue;
    }
    if (kind == 'F') {
      out_stats->fn_tot++;
      if (hits[pid]) {
        out_stats->fn_cov++;
      } else {
        out_stats->missed++;
        ign_rc =
            cah_log_violation("COB-COV", fpath, lno, "Missed function", detail);
      }
    } else if (kind == 'L') {
      out_stats->line_tot++;
      if (hits[pid]) {
        out_stats->line_cov++;
      } else {
        out_stats->missed++;
        ign_rc =
            cah_log_violation("COB-COV", fpath, lno, "Missed line", detail);
      }
    } else if (kind == 'B') {
      out_stats->br_tot++;
      if (hits[pid]) {
        out_stats->br_cov++;
      } else {
        out_stats->missed++;
        ign_rc =
            cah_log_violation("COB-COV", fpath, lno, "Missed branch", detail);
      }
    }
  }
  (void)ign_rc;

  if (out_stats->fn_tot == 0u || out_stats->missed > 0u) {
    return CAH_TOOL_ERR_VIOLATION;
  }
  return CAH_TOOL_OK;
}
