      *> @file CAHINST.cbl
      *> @brief COBOL function, line, and branch coverage source
      *>        instrumenter for cobol-abstract-http.
      *> @module CAHINST
      *> @details Provides CLI entry CAHINST (bin/cah-inst) and
      *>          callable in-memory buffer instrumenter CAHINSB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHINST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-OUT-DIR Output directory for instrumented sources.
       01  WS-OUT-DIR                    PIC X(256) VALUE SPACES.
      *> @record WS-OUT-LEN Capacity of WS-OUT-DIR (256).
       01  WS-OUT-LEN                    PIC 9(9) COMP-5 VALUE 256.
      *> @record WS-RC Return status from cah_tool_inst_repo.
       01  WS-RC                         PIC S9(9) COMP-5 VALUE 0.
      *> @record WS-STATS 16-byte cah_inst_stats_t wire counters.
       01  WS-STATS.
      *> @field WS-FILES Total COBOL files instrumented.
           05  WS-FILES                  PIC 9(9) COMP-5 VALUE 0.
      *> @field WS-FN-PROBES Emitted function/paragraph probes.
           05  WS-FN-PROBES              PIC 9(9) COMP-5 VALUE 0.
      *> @field WS-LINE-PROBES Emitted executable line probes.
           05  WS-LINE-PROBES            PIC 9(9) COMP-5 VALUE 0.
      *> @field WS-BR-PROBES Emitted branch arm probes.
           05  WS-BR-PROBES              PIC 9(9) COMP-5 VALUE 0.
      *> @subprogram CAHINST Instrument COBOL SDK & tool sources.
      *> @return Sets RETURN-CODE = 0 on success, else RETURN-CODE = 1.
      *> @errors Sets RETURN-CODE = 1 on manifest or output I/O error.
       PROCEDURE DIVISION.
      *> @paragraph MAIN-ENTRY Read CLI/default dir and instrument repo.
       MAIN-ENTRY.
           ACCEPT WS-OUT-DIR FROM COMMAND-LINE
           END-ACCEPT
           IF WS-OUT-DIR = SPACES
               MOVE "build-cov/cobol-inst" TO WS-OUT-DIR
           END-IF
           CALL "cah_tool_inst_repo" USING
               BY REFERENCE WS-OUT-DIR
               BY VALUE WS-OUT-LEN
               BY REFERENCE WS-STATS
               RETURNING WS-RC
           END-CALL
           DISPLAY "[COB-INST] files=" WS-FILES
               " fn_probes=" WS-FN-PROBES
               " line_probes=" WS-LINE-PROBES
               " branch_probes=" WS-BR-PROBES
           END-DISPLAY
           IF WS-RC = 0
               MOVE 0 TO RETURN-CODE
           ELSE
               MOVE 1 TO RETURN-CODE
           END-IF
           GOBACK.
       END PROGRAM CAHINST.

      *> @module CAHINSB
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAHINSB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> @record WS-RC Return status from cah_tool_inst_buf.
       01  WS-RC                         PIC S9(9) COMP-5 VALUE 0.
       LINKAGE SECTION.
      *> @record LS-VPATH Virtual source path string.
       01  LS-VPATH                      PIC X(256).
      *> @record LS-VPATH-LEN Active byte length of LS-VPATH.
       01  LS-VPATH-LEN                  PIC 9(9) COMP-5.
      *> @record LS-SRC Input COBOL source buffer.
       01  LS-SRC                        PIC X(65536).
      *> @record LS-SRC-LEN Active byte length of LS-SRC.
       01  LS-SRC-LEN                    PIC 9(9) COMP-5.
      *> @record LS-OUT-SRC Output instrumented COBOL source buffer.
       01  LS-OUT-SRC                    PIC X(65536).
      *> @record LS-OUT-CAP Byte capacity of LS-OUT-SRC.
       01  LS-OUT-CAP                    PIC 9(9) COMP-5.
      *> @record LS-OUT-LEN Resulting instrumented source byte length.
       01  LS-OUT-LEN                    PIC 9(9) COMP-5.
      *> @record LS-NEXT-ID In/out 1-based probe ID counter.
       01  LS-NEXT-ID                    PIC 9(9) COMP-5.
      *> @record LS-TSV Output TSV probe manifest buffer.
       01  LS-TSV                        PIC X(65536).
      *> @record LS-TSV-CAP Byte capacity of LS-TSV.
       01  LS-TSV-CAP                    PIC 9(9) COMP-5.
      *> @record LS-TSV-LEN In/out active byte length of LS-TSV.
       01  LS-TSV-LEN                    PIC 9(9) COMP-5.
      *> @record LS-STATS 16-byte cah_inst_stats_t accumulator.
       01  LS-STATS                      PIC X(16).
      *> @record LS-OUT-RC Resulting status (0=OK, <0=error).
       01  LS-OUT-RC                     PIC S9(9) COMP-5.
      *> @subprogram CAHINSB Instrument an in-memory COBOL source slice.
      *> @param LS-VPATH Virtual file path string.
      *> @param LS-VPATH-LEN Active byte length of LS-VPATH.
      *> @param LS-SRC Input COBOL source buffer.
      *> @param LS-SRC-LEN Active byte length of LS-SRC.
      *> @param LS-OUT-SRC Output instrumented COBOL buffer.
      *> @param LS-OUT-CAP Capacity of LS-OUT-SRC.
      *> @param LS-OUT-LEN Receives output byte length.
      *> @param LS-NEXT-ID In/out 1-based probe ID counter.
      *> @param LS-TSV Output TSV probe manifest buffer.
      *> @param LS-TSV-CAP Capacity of LS-TSV.
      *> @param LS-TSV-LEN In/out TSV byte length.
      *> @param LS-STATS 16-byte cah_inst_stats_t accumulator.
      *> @param LS-OUT-RC Receives 0 on success, negative on error.
      *> @return Emits instrumented COBOL and TSV probe manifest rows.
      *> @errors Sets negative LS-OUT-RC on invalid args or overflow.
       PROCEDURE DIVISION USING LS-VPATH LS-VPATH-LEN LS-SRC LS-SRC-LEN
           LS-OUT-SRC LS-OUT-CAP LS-OUT-LEN LS-NEXT-ID LS-TSV
           LS-TSV-CAP LS-TSV-LEN LS-STATS LS-OUT-RC.
      *> @paragraph MAIN-ENTRY Invoke cah_tool_inst_buf.
       MAIN-ENTRY.
           CALL "cah_tool_inst_buf" USING
               BY REFERENCE LS-VPATH
               BY VALUE LS-VPATH-LEN
               BY REFERENCE LS-SRC
               BY VALUE LS-SRC-LEN
               BY REFERENCE LS-OUT-SRC
               BY VALUE LS-OUT-CAP
               BY REFERENCE LS-OUT-LEN
               BY REFERENCE LS-NEXT-ID
               BY REFERENCE LS-TSV
               BY VALUE LS-TSV-CAP
               BY REFERENCE LS-TSV-LEN
               BY REFERENCE LS-STATS
               RETURNING WS-RC
           END-CALL
           MOVE WS-RC TO LS-OUT-RC
           GOBACK.
       END PROGRAM CAHINSB.
