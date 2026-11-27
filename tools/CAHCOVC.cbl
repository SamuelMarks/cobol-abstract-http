      *> @file CAHCOVC.cbl
      *> @brief 100.00% COBOL function, line, and branch coverage gate
      *>        verifier for cobol-abstract-http.
      *> @module CAHCOVC
      *> @details Provides CLI entry CAHCOVC (bin/cah-cov-check) and
      *>          callable coverage verifier CAHCOVB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHCOVC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-RC Return status from cah_tool_check_cov.
       01  WS-RC                         PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-STATS 28-byte cah_cov_stats_t wire counters.
       01  WS-STATS.
      *> @field WS-FN-TOT Total function probes.
           05  WS-FN-TOT                 PIC 9(9) COMP-5 VALUE 0.
      *> @field WS-FN-COV Covered function probes.
           05  WS-FN-COV                 PIC 9(9) COMP-5 VALUE 0.
      *> @field WS-LINE-TOT Total executable line probes.
           05  WS-LINE-TOT               PIC 9(9) COMP-5 VALUE 0.
      *> @field WS-LINE-COV Covered executable line probes.
           05  WS-LINE-COV               PIC 9(9) COMP-5 VALUE 0.
      *> @field WS-BR-TOT Total branch arm probes.
           05  WS-BR-TOT                 PIC 9(9) COMP-5 VALUE 0.
      *> @field WS-BR-COV Covered branch arm probes.
           05  WS-BR-COV                 PIC 9(9) COMP-5 VALUE 0.
      *> @field WS-MISSED Total uncovered probes.
           05  WS-MISSED                 PIC 9(9) COMP-5 VALUE 0.
      *> @subprogram CAHCOVC Verify 100.00% COBOL test coverage.
      *> @return Sets RETURN-CODE = 0 on 100.00%, else RETURN-CODE = 1.
      *> @errors Sets RETURN-CODE = 1 if any probe is missed or I/O err.
       PROCEDURE DIVISION.
      *> @paragraph MAIN-ENTRY Evaluate probe manifest and hit data.
       MAIN-ENTRY.
           CALL "cah_tool_check_cov" USING BY REFERENCE WS-STATS
               RETURNING WS-RC
           END-CALL
           DISPLAY "[COB-COV] function: " WS-FN-COV "/" WS-FN-TOT
           END-DISPLAY
           DISPLAY "[COB-COV] line    : " WS-LINE-COV "/" WS-LINE-TOT
           END-DISPLAY
           DISPLAY "[COB-COV] branch  : " WS-BR-COV "/" WS-BR-TOT
           END-DISPLAY
           IF WS-RC = 0 AND WS-MISSED = 0
               DISPLAY "[COB-COV] PASS: 100.00% COBOL test coverage."
               END-DISPLAY
               MOVE 0 TO RETURN-CODE
           ELSE
               DISPLAY "[COB-COV] FAIL: missed=" WS-MISSED
               END-DISPLAY
               MOVE 1 TO RETURN-CODE
           END-IF
           GOBACK.
       END PROGRAM CAHCOVC.

      *> @module CAHCOVB
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHCOVB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-RC Return status from cah_tool_check_cov.
       01  WS-RC                         PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
      *> @record LS-STATS 28-byte cah_cov_stats_t output record.
       01  LS-STATS                      PIC X(28).
      *> @record LS-OUT-RC Resulting status (0=100%, <0=missed/error).
       01  LS-OUT-RC                     PIC S9(9) COMP-5.
      *> @subprogram CAHCOVB Verify 100.00% coverage into LS-STATS.
      *> @param LS-STATS 28-byte cah_cov_stats_t output record.
      *> @param LS-OUT-RC Receives 0 when 100% covered, else negative.
      *> @return Populates LS-STATS and LS-OUT-RC.
      *> @errors Sets negative LS-OUT-RC when any probe is uncovered.
       PROCEDURE DIVISION USING LS-STATS LS-OUT-RC.
      *> @paragraph MAIN-ENTRY Invoke cah_tool_check_cov.
       MAIN-ENTRY.
           CALL "cah_tool_check_cov" USING BY REFERENCE LS-STATS
               RETURNING WS-RC
           END-CALL
           MOVE WS-RC TO LS-OUT-RC
           GOBACK.
       END PROGRAM CAHCOVB.
