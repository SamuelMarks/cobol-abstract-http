/**
 * @file cah_tool_io.h
 * @brief Strict ISO C89 static analysis, source instrumentation, and coverage
 *        verification engine backing `CAHDOCC`, `CAHTYPC`, `CAHLINT`,
 *        `CAHINST`, `CAHCOVR`, and `CAHCOVC`.
 * @defgroup cah_tool_io COBOL Static Verifier & Coverage Engine
 * @{
 */

#ifndef COBOL_ABSTRACT_HTTP_TOOL_IO_H
#define COBOL_ABSTRACT_HTTP_TOOL_IO_H

#ifdef __cplusplus
extern "C" {
#endif /* __cplusplus */

#ifndef NO_DISCARD
#if defined(__clang__) || (defined(__GNUC__) && __GNUC__ >= 4)
/** @brief Compiler attribute warning when an enum status return is ignored. */
#define NO_DISCARD __attribute__((warn_unused_result))
#else
/** @brief Portable fallback when warn_unused_result is unavailable. */
#define NO_DISCARD
#endif
#endif

/**
 * @brief Unified status enum returned by all `cah_tool_*` and `cah_cov_*`
 *        verifier and coverage helpers.
 */
typedef enum cah_tool_err {
  CAH_TOOL_OK = 0,            /**< Operation succeeded with zero violations */
  CAH_TOOL_ERR_INVAL = -1,    /**< NULL or out-of-bounds parameter */
  CAH_TOOL_ERR_IO = -2,       /**< Manifest, probe, or source file I/O error */
  CAH_TOOL_ERR_VIOLATION = -3 /**< One or more static/coverage violations */
} cah_tool_err_t;

/**
 * @brief Byte-exact 52-byte wire record shared with `CAHDOCC.cbl` (`CAHDOCB`).
 */
typedef struct cah_doc_stats {
  unsigned int file_tot;   /**< Total COBOL files analyzed */
  unsigned int file_cov;   /**< Files with `@file` and `@brief` */
  unsigned int mod_tot;    /**< Total modules/units analyzed */
  unsigned int mod_cov;    /**< Modules/units with `@module` */
  unsigned int cls_tot;    /**< Total CLASS-ID, 01/77 record, and TYPEDEFs */
  unsigned int cls_cov;    /**< Documented CLASS-ID, record, and TYPEDEFs */
  unsigned int fld_tot;    /**< Total 02..49, 66, and 88 fields */
  unsigned int fld_cov;    /**< Documented 02..49, 66, and 88 fields */
  unsigned int fn_tot;     /**< Total subprograms, methods, UDFs, paragraphs */
  unsigned int fn_cov;     /**< Fully documented callable/procedural units */
  unsigned int arg_tot;    /**< Total PROCEDURE DIVISION USING arguments */
  unsigned int arg_cov;    /**< Positional `@param`-matched USING arguments */
  unsigned int violations; /**< Total documentation violations detected */
} cah_doc_stats_t;

/**
 * @brief Byte-exact 16-byte wire record shared with `CAHTYPC.cbl` (`CAHTYPB`).
 */
typedef struct cah_type_stats {
  unsigned int handles_checked;   /**< Public handle records verified */
  unsigned int copybooks_checked; /**< Era-I/Era-II pointerless copybooks */
  unsigned int subprogs_checked;  /**< SDK subprograms/methods verified */
  unsigned int violations;        /**< Total strong-typing violations */
} cah_type_stats_t;

/**
 * @brief Byte-exact 16-byte wire record shared with `CAHLINT.cbl` (`CAHLNTB`).
 */
typedef struct cah_lint_stats {
  unsigned int files_checked; /**< Library files linted */
  unsigned int calls_checked; /**< CALL statements verified */
  unsigned int lines_checked; /**< Fixed/Dual lines checked for <=72 cols */
  unsigned int violations;    /**< Total lint violations */
} cah_lint_stats_t;

/**
 * @brief Byte-exact 16-byte wire record shared with `CAHINST.cbl` (`CAHINSB`).
 */
typedef struct cah_inst_stats {
  unsigned int files_inst;    /**< Total COBOL source files instrumented */
  unsigned int fn_probes;     /**< Emitted callable/paragraph probes */
  unsigned int line_probes;   /**< Emitted executable statement line probes */
  unsigned int branch_probes; /**< Emitted branch arm probes */
} cah_inst_stats_t;

/**
 * @brief Byte-exact 28-byte wire record shared with `CAHCOVC.cbl` (`CAHCOVB`).
 */
typedef struct cah_cov_stats {
  unsigned int fn_tot;   /**< Total function/paragraph probes in manifest */
  unsigned int fn_cov;   /**< Executed function/paragraph probes */
  unsigned int line_tot; /**< Total executable line probes in manifest */
  unsigned int line_cov; /**< Executed line probes */
  unsigned int br_tot;   /**< Total branch arm probes in manifest */
  unsigned int br_cov;   /**< Executed branch arm probes */
  unsigned int missed;   /**< Total uncovered probes across all metrics */
} cah_cov_stats_t;

/**
 * @brief Overrides the manifest path read by `cah_tool_check_*_repo`.
 * @param[in] manifest_path NUL-terminated file path, or NULL/empty for default
 *            `config/cobol-sources.lst`.
 * @return CAH_TOOL_OK or CAH_TOOL_ERR_INVAL if path exceeds 511 bytes.
 */
NO_DISCARD cah_tool_err_t cah_tool_set_manifest(const char *manifest_path);

/**
 * @brief Controls diagnostic stderr logging during verifier checks.
 * @param[in] quiet Non-zero to suppress violation messages (for negative unit
 *            tests); zero for normal CLI diagnostic output.
 * @return CAH_TOOL_OK.
 */
NO_DISCARD cah_tool_err_t cah_tool_set_quiet(int quiet);

/**
 * @brief Verifies 100% COBOL documentation coverage on an in-memory buffer.
 * @param[in] vpath Virtual/relative path string (need not be NUL-terminated).
 * @param[in] vpath_len Active byte length of `vpath`.
 * @param[in] src Source text bytes.
 * @param[in] src_len Active byte length of `src`.
 * @param[in,out] io_stats Accumulator receiving coverage counts and violations.
 * @return CAH_TOOL_OK when zero new violations, else CAH_TOOL_ERR_VIOLATION or
 *         CAH_TOOL_ERR_INVAL.
 */
NO_DISCARD cah_tool_err_t cah_tool_check_doc_buf(const char *vpath,
                                                 unsigned int vpath_len,
                                                 const char *src,
                                                 unsigned int src_len,
                                                 cah_doc_stats_t *io_stats);

/**
 * @brief Runs `cah_tool_check_doc_buf` across every file in the manifest.
 * @param[out] out_stats Receives repository-wide COBOL doc coverage totals.
 * @return CAH_TOOL_OK when 100% covered, CAH_TOOL_ERR_VIOLATION, or
 *         CAH_TOOL_ERR_IO.
 */
NO_DISCARD cah_tool_err_t cah_tool_check_doc_repo(cah_doc_stats_t *out_stats);

/**
 * @brief Verifies strong-typing invariants on an in-memory COBOL buffer.
 * @param[in] vpath Virtual/relative path string.
 * @param[in] vpath_len Active byte length of `vpath`.
 * @param[in] src Source text bytes.
 * @param[in] src_len Active byte length of `src`.
 * @param[in,out] io_stats Accumulator receiving strong-typing counts.
 * @return CAH_TOOL_OK when valid, else CAH_TOOL_ERR_VIOLATION or
 *         CAH_TOOL_ERR_INVAL.
 */
NO_DISCARD cah_tool_err_t cah_tool_check_type_buf(const char *vpath,
                                                  unsigned int vpath_len,
                                                  const char *src,
                                                  unsigned int src_len,
                                                  cah_type_stats_t *io_stats);

/**
 * @brief Runs `cah_tool_check_type_buf` across every file in the manifest.
 * @param[out] out_stats Receives repository-wide strong-typing totals.
 * @return CAH_TOOL_OK when valid, CAH_TOOL_ERR_VIOLATION, or CAH_TOOL_ERR_IO.
 */
NO_DISCARD cah_tool_err_t cah_tool_check_type_repo(cah_type_stats_t *out_stats);

/**
 * @brief Verifies zero-panic, checked-CALL, and 72-column lint invariants on
 *        an in-memory COBOL library buffer.
 * @param[in] vpath Virtual/relative path string.
 * @param[in] vpath_len Active byte length of `vpath`.
 * @param[in] src Source text bytes.
 * @param[in] src_len Active byte length of `src`.
 * @param[in,out] io_stats Accumulator receiving lint counts and violations.
 * @return CAH_TOOL_OK when clean, else CAH_TOOL_ERR_VIOLATION or
 *         CAH_TOOL_ERR_INVAL.
 */
NO_DISCARD cah_tool_err_t cah_tool_check_lint_buf(const char *vpath,
                                                  unsigned int vpath_len,
                                                  const char *src,
                                                  unsigned int src_len,
                                                  cah_lint_stats_t *io_stats);

/**
 * @brief Runs `cah_tool_check_lint_buf` across all library files in manifest.
 * @param[out] out_stats Receives repository-wide lint totals.
 * @return CAH_TOOL_OK when clean, CAH_TOOL_ERR_VIOLATION, or CAH_TOOL_ERR_IO.
 */
NO_DISCARD cah_tool_err_t cah_tool_check_lint_repo(cah_lint_stats_t *out_stats);

/**
 * @brief Configures probe manifest and runtime hit data file paths and clears
 *        the in-process seen-probe bitmap.
 * @param[in] probes_path NUL-terminated TSV path, or NULL/empty for default.
 * @param[in] data_path NUL-terminated binary hit file path, or NULL/empty.
 * @return CAH_TOOL_OK or CAH_TOOL_ERR_INVAL if either path exceeds 511 bytes.
 */
NO_DISCARD cah_tool_err_t cah_cov_set_paths(const char *probes_path,
                                            const char *data_path);

/**
 * @brief Records a runtime coverage hit for a 6-digit probe identifier string
 *        (`"000001"`..`"016383"`), persisting newly-seen IDs immediately.
 * @param[in] id6 6-byte ASCII decimal probe identifier.
 * @return CAH_TOOL_OK, CAH_TOOL_ERR_INVAL, or CAH_TOOL_ERR_IO.
 */
NO_DISCARD cah_tool_err_t cah_cov_hit_str(const char *id6);

/**
 * @brief Instruments an in-memory COBOL source buffer with function, line, and
 *        branch coverage probes calling `CAHCOVR` (or `cah_cov_hit_str`).
 * @param[in] vpath Virtual/relative source file path.
 * @param[in] vpath_len Active byte length of `vpath`.
 * @param[in] src Input COBOL source text bytes.
 * @param[in] src_len Active byte length of `src`.
 * @param[out] out_src Destination buffer receiving instrumented COBOL text.
 * @param[in] out_cap Byte capacity of `out_src`.
 * @param[out] out_len Receives instrumented COBOL byte length.
 * @param[in,out] io_next_id Next 1-based probe ID counter (`>= 1`).
 * @param[in,out] out_tsv Destination buffer receiving appended TSV probe rows.
 * @param[in] tsv_cap Byte capacity of `out_tsv`.
 * @param[in,out] io_tsv_len Active byte length in `out_tsv`.
 * @param[in,out] io_stats Accumulator receiving emitted probe counts.
 * @return CAH_TOOL_OK, CAH_TOOL_ERR_INVAL, or CAH_TOOL_ERR_IO on overflow.
 */
NO_DISCARD cah_tool_err_t cah_tool_inst_buf(
    const char *vpath, unsigned int vpath_len, const char *src,
    unsigned int src_len, char *out_src, unsigned int out_cap,
    unsigned int *out_len, unsigned int *io_next_id, char *out_tsv,
    unsigned int tsv_cap, unsigned int *io_tsv_len, cah_inst_stats_t *io_stats);

/**
 * @brief Instruments every SDK and tool `.cbl` file listed in the active
 *        manifest into `out_dir` and writes the probe manifest TSV.
 * @param[in] out_dir Output root directory (space-padded or NUL-terminated).
 * @param[in] out_dir_len Active/buffer byte length of `out_dir`.
 * @param[out] out_stats Receives repository instrumentation totals.
 * @return CAH_TOOL_OK, CAH_TOOL_ERR_INVAL, or CAH_TOOL_ERR_IO.
 */
NO_DISCARD cah_tool_err_t cah_tool_inst_repo(const char *out_dir,
                                             unsigned int out_dir_len,
                                             cah_inst_stats_t *out_stats);

/**
 * @brief Evaluates 100.00% function, line, and branch coverage from the active
 *        probe manifest TSV and accumulated binary hit file.
 * @param[out] out_stats Receives function, line, branch, and missed counts.
 * @return CAH_TOOL_OK when 100.00% covered, CAH_TOOL_ERR_VIOLATION when any
 *         probe was missed, or CAH_TOOL_ERR_IO / CAH_TOOL_ERR_INVAL.
 */
NO_DISCARD cah_tool_err_t cah_tool_check_cov(cah_cov_stats_t *out_stats);

#ifdef __cplusplus
}
#endif /* __cplusplus */

/** @} */
#endif /* COBOL_ABSTRACT_HTTP_TOOL_IO_H */
