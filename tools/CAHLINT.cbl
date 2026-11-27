      *> @file CAHLINT.cbl
      *> @brief Zero-panic, checked-CALL, and 72-column COBOL static
      *>        linter for cobol-abstract-http library code.
      *> @module CAHLINT
      *> @details Provides CLI entry CAHLINT (bin/cah-lint) and
      *>          callable in-memory buffer linter CAHLNTB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHLINT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-RC Return status from C89 lint analyzer.
       01  WS-RC                         PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-STATS 16-byte cah_lint_stats_t wire counters.
       01  WS-STATS.
      *> @field WS-FILES Library files linted.
           05  WS-FILES                  PIC 9(9) COMP-5 VALUE 0.
      *> @field WS-CALLS CALL statements verified.
           05  WS-CALLS                  PIC 9(9) COMP-5 VALUE 0.
      *> @field WS-LINES Fixed/Dual lines checked for <=72 columns.
           05  WS-LINES                  PIC 9(9) COMP-5 VALUE 0.
      *> @field WS-VIOLATIONS Total lint violations detected.
           05  WS-VIOLATIONS             PIC 9(9) COMP-5 VALUE 0.
      *> @subprogram CAHLINT Run zero-panic & 72-col lint across repo.
      *> @return Sets RETURN-CODE = 0 when clean, else RETURN-CODE = 1.
      *> @errors Sets RETURN-CODE = 1 on STOP RUN, unchecked CALL, >72c.
       PROCEDURE DIVISION.
      *> @paragraph MAIN-ENTRY Execute repository lint pass.
       MAIN-ENTRY.
           CALL "cah_tool_check_lint_repo" USING BY REFERENCE WS-STATS
               RETURNING WS-RC
           END-CALL
           DISPLAY "[COB-LINT] files=" WS-FILES " calls=" WS-CALLS
               " fixed_lines=" WS-LINES
           END-DISPLAY
           IF WS-RC = 0 AND WS-VIOLATIONS = 0
               DISPLAY "[COB-LINT] PASS: zero panics & 72-col clean."
               END-DISPLAY
               MOVE 0 TO RETURN-CODE
           ELSE
               DISPLAY "[COB-LINT] FAIL: violations=" WS-VIOLATIONS
               END-DISPLAY
               MOVE 1 TO RETURN-CODE
           END-IF
           GOBACK.
       END PROGRAM CAHLINT.

      *> @module CAHLNTB
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHLNTB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-RC Return status from cah_tool_check_lint_buf.
       01  WS-RC                         PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
      *> @record LS-VPATH Virtual path buffer.
       01  LS-VPATH                      PIC X(256).
      *> @record LS-VPATH-LEN Byte length of LS-VPATH.
       01  LS-VPATH-LEN                  PIC 9(9) COMP-5.
      *> @record LS-SRC COBOL source buffer to lint.
       01  LS-SRC                        PIC X(65536).
      *> @record LS-SRC-LEN Byte length of LS-SRC.
       01  LS-SRC-LEN                    PIC 9(9) COMP-5.
      *> @record LS-STATS 16-byte cah_lint_stats_t accumulator.
       01  LS-STATS                      PIC X(16).
      *> @record LS-OUT-RC Resulting lint status (0=OK, <0=fail).
       01  LS-OUT-RC                     PIC S9(9) COMP-5.
      *> @subprogram CAHLNTB Verify lint rules on in-memory slice.
      *> @param LS-VPATH Virtual file path string.
      *> @param LS-VPATH-LEN Active byte length of LS-VPATH.
      *> @param LS-SRC Source text buffer.
      *> @param LS-SRC-LEN Active byte length of LS-SRC.
      *> @param LS-STATS 16-byte cah_lint_stats_t accumulator.
      *> @param LS-OUT-RC Receives 0 when clean, negative on violation.
      *> @return Populates LS-STATS and LS-OUT-RC.
      *> @errors Sets negative LS-OUT-RC on panic, unchecked CALL, >72c.
       PROCEDURE DIVISION USING LS-VPATH LS-VPATH-LEN LS-SRC LS-SRC-LEN
           LS-STATS LS-OUT-RC.
      *> @paragraph MAIN-ENTRY Invoke cah_tool_check_lint_buf.
       MAIN-ENTRY.
           CALL "cah_tool_check_lint_buf" USING
               BY REFERENCE LS-VPATH
               BY VALUE LS-VPATH-LEN
               BY REFERENCE LS-SRC
               BY VALUE LS-SRC-LEN
               BY REFERENCE LS-STATS
               RETURNING WS-RC
           END-CALL
           MOVE WS-RC TO LS-OUT-RC
           GOBACK.
       END PROGRAM CAHLNTB.
