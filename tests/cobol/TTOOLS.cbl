      *> @file TTOOLS.cbl
      *> @brief Positive and negative unit test suite for all 6 COBOL
      *>        static analysis & coverage tools (CAHDOCC, CAHTYPC,
      *>        CAHLINT, CAHINST, CAHCOVR, and CAHCOVC).
      *> @module TTOOLS
      *> @details Exercises 100% of functions, lines, and branches in
      *>          tools/CAHDOCC.cbl, CAHTYPC.cbl, CAHLINT.cbl,
      *>          CAHINST.cbl, CAHCOVR.cbl, and CAHCOVC.cbl.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TTOOLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-RC C/COBOL tool return status.
           01  WS-RC                     PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-OUT-RC Callable verifier output return code.
           01  WS-OUT-RC                 PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-VPATH-LEN Virtual path byte length.
           01  WS-VPATH-LEN              PIC 9(9) COMP-5 VALUE 0.
      *> @record WS-SRC-LEN Source text byte length.
           01  WS-SRC-LEN                PIC 9(9) COMP-5 VALUE 0.
      *> @record WS-OUT-CAP Output source capacity (65536).
           01  WS-OUT-CAP                PIC 9(9) COMP-5 VALUE 65536.
      *> @record WS-OUT-LEN Instrumented source output length.
           01  WS-OUT-LEN                PIC 9(9) COMP-5 VALUE 0.
      *> @record WS-NEXT-ID Probe ID counter.
           01  WS-NEXT-ID                PIC 9(9) COMP-5 VALUE 1.
      *> @record WS-TSV-CAP TSV capacity (65536).
           01  WS-TSV-CAP                PIC 9(9) COMP-5 VALUE 65536.
      *> @record WS-TSV-LEN TSV active length.
           01  WS-TSV-LEN                PIC 9(9) COMP-5 VALUE 0.
      *> @record WS-FAILS Accumulated failure count.
           01  WS-FAILS                  PIC 9(9) COMP-5 VALUE 0.
      *> @record WS-EMPTY Null-terminated empty C string.
       01  WS-EMPTY                      PIC X(2) VALUE LOW-VALUES.
      *> @record WS-DEF-DIR1 Temp coverage dir for CBL_CREATE_DIR.
       01  WS-DEF-DIR1                   PIC X(16)
           VALUE "build-cov" & X"00".
      *> @record WS-BAD-MAN Null-terminated missing manifest path.
       01  WS-BAD-MAN                    PIC X(48)
           VALUE "build-cov/cah_missing_manifest_999.lst" & X"00".
      *> @record WS-TINY-MAN Null-terminated tiny manifest path.
       01  WS-TINY-MAN                   PIC X(48)
           VALUE "build-cov/cah_ttools_tiny.lst" & X"00".
      *> @record WS-TINY-PRB Null-terminated temp probes TSV path.
       01  WS-TINY-PRB                   PIC X(48)
           VALUE "build-cov/cah_ttools_probes.tsv" & X"00".
      *> @record WS-TINY-DAT Null-terminated temp hits data path.
       01  WS-TINY-DAT                   PIC X(48)
           VALUE "build-cov/cah_ttools_hits.bin" & X"00".
      *> @record WS-VPATH Virtual path buffer for in-memory checks.
       01  WS-VPATH                      PIC X(256) VALUE SPACES.
      *> @record WS-SRC Source text buffer (65536 bytes).
       01  WS-SRC                        PIC X(65536) VALUE SPACES.
      *> @record WS-OUT-SRC Instrumented output buffer (65536 bytes).
       01  WS-OUT-SRC                    PIC X(65536) VALUE SPACES.
      *> @record WS-TSV Probe TSV buffer (65536 bytes).
       01  WS-TSV                        PIC X(65536) VALUE SPACES.
      *> @record WS-DOC-STATS 52-byte cah_doc_stats_t buffer.
       01  WS-DOC-STATS                  PIC X(52) VALUE LOW-VALUES.
      *> @record WS-TYP-STATS 16-byte cah_type_stats_t buffer.
       01  WS-TYP-STATS                  PIC X(16) VALUE LOW-VALUES.
      *> @record WS-LNT-STATS 16-byte cah_lint_stats_t buffer.
       01  WS-LNT-STATS                  PIC X(16) VALUE LOW-VALUES.
      *> @record WS-INS-STATS 16-byte cah_inst_stats_t buffer.
       01  WS-INS-STATS                  PIC X(16) VALUE LOW-VALUES.
      *> @record WS-COV-STATS 28-byte cah_cov_stats_t buffer.
       01  WS-COV-STATS                  PIC X(28) VALUE LOW-VALUES.
      *> @record WS-PID6 6-digit probe ID string for CAHCOVR.
       01  WS-PID6                       PIC X(6) VALUE "000001".
      *> @subprogram TTOOLS Execute positive & negative tool tests.
      *> @return Returns 0 when all tool assertions pass, else 1.
      *> @errors Sets RETURN-CODE = 1 if any verifier check fails.
       PROCEDURE DIVISION.
      *> @paragraph MAIN-ENTRY Run CLI pass/fail and buffer verifiers.
       MAIN-ENTRY.
           CALL "cah_tool_set_quiet" USING BY VALUE 1 RETURNING WS-RC
           END-CALL

           PERFORM TEST-CLI-PASS-PATHS
           PERFORM TEST-CLI-FAIL-PATHS
           PERFORM TEST-BUFFER-SUBPROGRAMS
           PERFORM TEST-COV-TOOL-CYCLE

           CALL "cah_tool_set_manifest" USING BY REFERENCE WS-EMPTY
               RETURNING WS-RC
           END-CALL
           CALL "cah_cov_set_paths" USING BY VALUE 0
               BY VALUE 0 RETURNING WS-RC
           END-CALL
           CALL "cah_tool_set_quiet" USING BY VALUE 0 RETURNING WS-RC
           END-CALL

           IF WS-FAILS > 0
               DISPLAY "[TTOOLS] FAILED FAILS=" WS-FAILS
               END-DISPLAY
               MOVE 1 TO RETURN-CODE
           ELSE
               DISPLAY "[TTOOLS] PASS: all 6 COBOL tools 100% verified."
               END-DISPLAY
               MOVE 0 TO RETURN-CODE
           END-IF
           GOBACK.

      *> @paragraph TEST-CLI-PASS-PATHS Verify 0 exit on clean repo.
       TEST-CLI-PASS-PATHS.
           CALL "cah_tool_set_manifest" USING BY REFERENCE WS-EMPTY
               RETURNING WS-RC
           END-CALL
           CALL "CAHDOCC"
           END-CALL
           IF RETURN-CODE NOT = 0
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF
           CALL "CAHTYPC"
           END-CALL
           IF RETURN-CODE NOT = 0
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF
           CALL "CAHLINT"
           END-CALL
           IF RETURN-CODE NOT = 0
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF.

      *> @paragraph TEST-CLI-FAIL-PATHS Verify 1 exit on bad manifest.
       TEST-CLI-FAIL-PATHS.
           CALL "cah_tool_set_manifest" USING BY REFERENCE WS-BAD-MAN
               RETURNING WS-RC
           END-CALL
           CALL "CAHDOCC"
           END-CALL
           IF RETURN-CODE NOT = 1
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF
           CALL "CAHTYPC"
           END-CALL
           IF RETURN-CODE NOT = 1
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF
           CALL "CAHLINT"
           END-CALL
           IF RETURN-CODE NOT = 1
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF
           CALL "CAHINST"
           END-CALL
           IF RETURN-CODE NOT = 1
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF.

      *> @paragraph TEST-BUFFER-SUBPROGRAMS Exercise *B entry points.
       TEST-BUFFER-SUBPROGRAMS.
           MOVE "src/bad.cbl" TO WS-VPATH
           MOVE 11 TO WS-VPATH-LEN
           MOVE "       IDENTIFICATION DIVISION." & X"0A"
               & "       PROGRAM-ID. BADP." & X"0A"
               & "       PROCEDURE DIVISION." & X"0A"
               & "       MAIN-P." & X"0A"
               & "           STOP RUN." & X"0A"
               & "       END PROGRAM BADP." & X"0A"
               TO WS-SRC
           MOVE 162 TO WS-SRC-LEN
           MOVE LOW-VALUES TO WS-DOC-STATS
           CALL "CAHDOCB" USING WS-VPATH WS-VPATH-LEN WS-SRC
               WS-SRC-LEN WS-DOC-STATS WS-OUT-RC
           END-CALL
           IF WS-OUT-RC >= 0
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF

           MOVE LOW-VALUES TO WS-TYP-STATS
           CALL "CAHTYPB" USING WS-VPATH WS-VPATH-LEN WS-SRC
               WS-SRC-LEN WS-TYP-STATS WS-OUT-RC
           END-CALL
           IF WS-OUT-RC >= 0
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF

           MOVE LOW-VALUES TO WS-LNT-STATS
           CALL "CAHLNTB" USING WS-VPATH WS-VPATH-LEN WS-SRC
               WS-SRC-LEN WS-LNT-STATS WS-OUT-RC
           END-CALL
           IF WS-OUT-RC >= 0
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF

           MOVE LOW-VALUES TO WS-INS-STATS
           MOVE 1 TO WS-NEXT-ID
           MOVE 0 TO WS-TSV-LEN
           CALL "CAHINSB" USING WS-VPATH WS-VPATH-LEN WS-SRC
               WS-SRC-LEN WS-OUT-SRC WS-OUT-CAP WS-OUT-LEN WS-NEXT-ID
               WS-TSV WS-TSV-CAP WS-TSV-LEN WS-INS-STATS WS-OUT-RC
           END-CALL
           IF WS-OUT-RC NOT = 0 OR WS-OUT-LEN = 0 OR WS-TSV-LEN = 0
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF.

      *> @paragraph TEST-COV-TOOL-CYCLE Test CAHINST, CAHCOVR, CAHCOVC.
       TEST-COV-TOOL-CYCLE.
           CALL "CBL_CREATE_DIR" USING WS-DEF-DIR1 RETURNING WS-RC
           END-CALL
           CALL "remove" USING BY REFERENCE WS-TINY-DAT RETURNING WS-RC
           END-CALL
           CALL "cah_test_write_tiny_manifest" USING
               BY REFERENCE WS-TINY-MAN RETURNING WS-RC
           END-CALL
           CALL "cah_tool_set_manifest" USING BY REFERENCE WS-TINY-MAN
               RETURNING WS-RC
           END-CALL
           CALL "cah_cov_set_paths" USING BY REFERENCE WS-TINY-PRB
               BY REFERENCE WS-TINY-DAT RETURNING WS-RC
           END-CALL

           CALL "CAHINST"
           END-CALL
           IF RETURN-CODE NOT = 0
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF

           CALL "CAHCOVC"
           END-CALL
           IF RETURN-CODE NOT = 1
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF

           MOVE "000001" TO WS-PID6
           CALL "CAHCOVR" USING WS-PID6
           END-CALL
           MOVE "000002" TO WS-PID6
           CALL "CAHCOVR" USING WS-PID6
           END-CALL
           MOVE "000003" TO WS-PID6
           CALL "CAHCOVR" USING WS-PID6
           END-CALL
           MOVE "000004" TO WS-PID6
           CALL "CAHCOVR" USING WS-PID6
           END-CALL

           CALL "CAHCOVB" USING WS-COV-STATS WS-OUT-RC
           END-CALL
           IF WS-OUT-RC NOT = 0
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF
           CALL "CAHCOVC"
           END-CALL
           IF RETURN-CODE NOT = 0
               ADD 1 TO WS-FAILS
               END-ADD
           END-IF
           CALL "remove" USING BY REFERENCE WS-TINY-MAN RETURNING WS-RC
           END-CALL
           CALL "remove" USING BY REFERENCE WS-TINY-PRB RETURNING WS-RC
           END-CALL
           CALL "remove" USING BY REFERENCE WS-TINY-DAT RETURNING WS-RC
           END-CALL.
       END PROGRAM TTOOLS.
