# Usage & End-to-End COBOL Recipes

Every recipe below uses the canonical `cobol-abstract-http.cpy` umbrella copybook and checks `CAH-OK` on `01 CAH-ERROR` after each call.

---

## 1. Synchronous & Raw-Socket REST (`GET` / `POST`, Headers, Cookies & Save-to-File)

```cobol
       COPY "cobol-abstract-http.cpy".
       01  WS-URL       PIC X(128) VALUE "http://127.0.0.1:8080/echo".
       01  WS-KEY       PIC X(32)  VALUE "Accept".
       01  WS-VAL       PIC X(32)  VALUE "application/json".
       01  WS-BODY      PIC X(256) VALUE '{"hello":"cobol"}'.
       01  WS-OUT       PIC X(1024) VALUE SPACES.
       01  WS-STATUS    PIC 9(9) COMP-5 VALUE 0.
       01  WS-VAL-DESC.
           05  WS-VD-TAG   PIC X(8) VALUE "CAHBUF01".
           05  WS-VD-LEN   PIC 9(9) COMP-5 VALUE 0.
           05  WS-VD-CAP   PIC 9(9) COMP-5 VALUE 32.
           05  WS-VD-ENC   PIC 9(4) COMP-5 VALUE 0.
           05  WS-VD-FLG   PIC 9(4) COMP-5 VALUE 0.
           05  WS-VD-RSV   PIC 9(9) COMP-5 VALUE 0.
      * ... inside PROCEDURE DIVISION:
           CALL "CAHINIT" USING CAH-ERROR END-CALL
           CALL "CAHCFGC" USING CAH-CONFIG-HDL CAH-ERROR END-CALL
           CALL "CAHJARC" USING CAH-JAR-HDL CAH-ERROR END-CALL
           CALL "CAHCLIC" USING CAH-CONFIG-HDL CAH-CLIENT-HDL CAH-ERROR END-CALL

           MOVE 0 TO CAH-BUF-LEN
           MOVE 128 TO CAH-BUF-CAP
           CALL "CAHCLIG" USING CAH-CLIENT-HDL CAH-BUF-DESC WS-URL
               CAH-JAR-HDL CAH-ERROR END-CALL

           CALL "CAHREQC" USING CAH-REQ-HDL CAH-ERROR END-CALL
           CALL "CAHREQM" USING CAH-REQ-HDL BY CONTENT 1 CAH-ERROR END-CALL
           CALL "CAHREQU" USING CAH-REQ-HDL CAH-BUF-DESC WS-URL CAH-ERROR END-CALL

           MOVE 6 TO CAH-BUF-LEN
           MOVE 32 TO CAH-BUF-CAP
           CALL "CAHREQH" USING CAH-REQ-HDL CAH-BUF-DESC WS-KEY
               WS-VAL-DESC WS-VAL CAH-ERROR END-CALL

           MOVE 17 TO CAH-BUF-LEN
           MOVE 256 TO CAH-BUF-CAP
           CALL "CAHREQB" USING CAH-REQ-HDL CAH-BUF-DESC WS-BODY CAH-ERROR END-CALL

      * Use CAHSEND for configured backend, or CAHRAWS for direct raw sockets:
           CALL "CAHSEND" USING CAH-CLIENT-HDL CAH-REQ-HDL CAH-RES-HDL
               CAH-ERROR END-CALL
           CALL "CAHRESS" USING CAH-RES-HDL WS-STATUS CAH-ERROR END-CALL

           MOVE 0 TO CAH-BUF-LEN
           MOVE 1024 TO CAH-BUF-CAP
           CALL "CAHRESB" USING CAH-RES-HDL CAH-BUF-DESC WS-OUT CAH-ERROR END-CALL

      * Optional: stream response payload directly to disk:
      *    CALL "CAHRESF" USING CAH-RES-HDL CAH-BUF-DESC WS-PATH CAH-ERROR END-CALL

           CALL "CAHRESD" USING CAH-RES-HDL CAH-ERROR END-CALL
           CALL "CAHREQD" USING CAH-REQ-HDL CAH-ERROR END-CALL
           CALL "CAHCLID" USING CAH-CLIENT-HDL CAH-ERROR END-CALL
           CALL "CAHJARD" USING CAH-JAR-HDL CAH-ERROR END-CALL
           CALL "CAHCFGD" USING CAH-CONFIG-HDL CAH-ERROR END-CALL
           CALL "CAHCLEAN" USING CAH-ERROR END-CALL
```

---

## 2. Streaming Upload/Download Callbacks & Cooperative Cancel Token

Attach `PROGRAM-POINTER` (`CAHREQS`) or subprogram-name (`CAHREQN`) hooks for chunked download (`hook = 1`), chunked upload (`hook = 2`), or transfer progress (`hook = 3`), and cancel mid-flight via `CAHREQT`:

```cobol
      * Hook 1 = on_chunk, Hook 2 = read_chunk, Hook 3 = on_progress
           SET WS-CHUNK-PTR TO ENTRY "MYCHUNKSUB"
           CALL "CAHREQS" USING CAH-REQ-HDL BY CONTENT 1 WS-CHUNK-PTR
               CAH-ERROR END-CALL

      * Cooperative cancellation flag (set WS-CANCEL = 1 from callback/thread):
           MOVE 0 TO WS-CANCEL
           CALL "CAHREQT" USING CAH-REQ-HDL WS-CANCEL CAH-ERROR END-CALL
```

---

## 3. Multipart (`multipart/form-data`) Upload

```cobol
      * Add binary or text part with field name, filename, MIME type, and payload:
           CALL "CAHPRTA" USING CAH-REQ-HDL
               WS-NAME-DESC WS-NAME
               WS-FILE-DESC WS-FILENAME
               WS-MIME-DESC WS-MIME
               WS-DATA-DESC WS-DATA
               CAH-ERROR END-CALL
      * Attach optional per-part custom header on most recently added part:
           CALL "CAHPRTH" USING CAH-REQ-HDL
               WS-HKEY-DESC WS-HKEY WS-HVAL-DESC WS-HVAL CAH-ERROR END-CALL
      * Flatten multipart body + Content-Type boundary header onto CAH-REQ-HDL:
           CALL "CAHPRTF" USING CAH-REQ-HDL CAH-ERROR END-CALL
```

---

## 4. Basic/Bearer Authentication & OAuth 2.0 Flows (`CAHAUTH`)

- **Basic & Bearer Headers**:
  - `CALL "CAHAUBAS" USING CAH-REQ-HDL WS-USER-DESC WS-USER WS-PASS-DESC WS-PASS CAH-ERROR`
  - `CALL "CAHAUBEA" USING CAH-REQ-HDL WS-TOK-DESC WS-TOK CAH-ERROR`
- **PKCE Verifier & S256 Challenge (RFC 7636)**:
  - `CALL "CAHOAPKC" USING WS-VER-DESC WS-VERIFIER WS-CHAL-DESC WS-CHALLENGE CAH-ERROR`
- **Authorization URL & Localhost Redirect Listener**:
  - `CALL "CAHOAAUT" USING WS-FLAT-DESCS WS-FLAT-BUF CAH-ERROR` (builds RFC 6749 authorization URL)
  - `CALL "CAHOALIS" USING WS-PORT WS-FLAT-DESCS WS-FLAT-BUF CAH-ERROR` (listens on `127.0.0.1:WS-PORT`, serves HTML response, captures `code` and `state`)
- **Token Grants & Lifecycle**:
  - `CAHOAEXG` (Authorization Code exchange), `CAHOACLI` (Client Credentials), `CAHOAREF` (Refresh Token), `CAHOAPWD` (Resource Owner Password), `CAHOADEV` & `CAHOADPL` (Device Authorization + Polling), `CAHOATEX` (RFC 8693 Token Exchange), `CAHOAINT` (RFC 7662 Introspection), `CAHOAREV` (RFC 7009 Revocation), and `CAHOAJWT` (RFC 7523 JWT Bearer).

---

## 5. RFC 6455 WebSockets (`CAHWS`)

Supports both synchronous pull-queue polling (compatible with every COBOL dialect) and asynchronous event-loop callbacks:

```cobol
      * Initialize WebSocket session on CAH-REQ-HDL (ws:// or wss:// URL):
           MOVE 1 TO WS-MAX-MB
           CALL "CAHWSIN" USING CAH-WS-HDL CAH-CLIENT-HDL CAH-REQ-HDL
               WS-MAX-MB WS-SUBPROTO-DESC WS-SUBPROTO CAH-ERROR END-CALL
           CALL "CAHWSTL" USING CAH-WS-HDL CAH-ERROR END-CALL

      * Queue masked TEXT frame (opcode = 1) and run 1 frame of sync read loop:
           CALL "CAHWSSD" USING CAH-WS-HDL BY CONTENT 1
               WS-MSG-DESC WS-MSG CAH-ERROR END-CALL
           CALL "CAHWSSL" USING CAH-WS-HDL CAH-CLIENT-HDL CAH-REQ-HDL
               BY CONTENT 1 CAH-ERROR END-CALL

      * Poll decoded frame from thread-safe ring buffer:
           CALL "CAHWSPL" USING CAH-WS-HDL WS-OUT-DESC WS-OUT
               CAH-EVENT CAH-ERROR END-CALL
           CALL "CAHWSFR" USING CAH-WS-HDL CAH-ERROR END-CALL
```

For non-blocking event-loop mode, call `CAHWSAC` (async connect), `CAHWSSA` (async send), `CAHWSAR` (async register), and `CAHWSCL` (graceful close frame).

---

## 6. W3C Server-Sent Events (`CAHSSE`)

```cobol
      * Pass Last-Event-ID in WS-LAST-ID-DESC/WS-LAST-ID for seamless resume:
           CALL "CAHSSEIN" USING CAH-SSE-HDL CAH-CLIENT-HDL CAH-REQ-HDL
               BY CONTENT 100 WS-LAST-ID-DESC WS-LAST-ID CAH-ERROR END-CALL
           CALL "CAHSSESL" USING CAH-SSE-HDL CAH-CLIENT-HDL CAH-REQ-HDL
               BY CONTENT 1 CAH-ERROR END-CALL
           CALL "CAHSSEPL" USING CAH-SSE-HDL WS-OUT-DESC WS-OUT
               CAH-EVENT CAH-ERROR END-CALL
           CALL "CAHSSEFR" USING CAH-SSE-HDL CAH-ERROR END-CALL
```

---

## 7. Multi-Request Batching & `HttpFuture` (`CAHMULT`)

```cobol
           CALL "CAHMULC" USING CAH-MULTI-HDL CAH-ERROR END-CALL
           CALL "CAHMULA" USING CAH-MULTI-HDL CAH-REQ-HDL CAH-FUTURE-HDL
               CAH-ERROR END-CALL
           CALL "CAHMULS" USING CAH-CLIENT-HDL CAH-MULTI-HDL CAH-ERROR END-CALL
           CALL "CAHFUTW" USING CAH-FUTURE-HDL BY CONTENT 5000 CAH-ERROR END-CALL
           CALL "CAHFUTR" USING CAH-FUTURE-HDL CAH-RES-HDL CAH-ERROR END-CALL
           CALL "CAHFUTD" USING CAH-FUTURE-HDL CAH-ERROR END-CALL
           CALL "CAHMULD" USING CAH-MULTI-HDL CAH-ERROR END-CALL
```

---

## 8. Event Loop, Thread Pool, Coroutines, Actors & Child Process IPC

- **Event Loop (`CAHLOOP`)**: `CAHLPC` (create), `CAHLPBK` (query backend: `kqueue`/`epoll`/`select`), `CAHLPTM` (one-shot timer), `CAHLPWK` (cross-thread wakeup), `CAHLPRN` (run tick), `CAHLPST` (stop), `CAHLPD` (destroy).
- **Thread Pool & Sync (`CAHTHRD`)**: `CAHTPC` / `CAHTPSB` / `CAHTPWT` / `CAHTPD` (worker pool), `CAHMTXC` / `CAHMTXL` / `CAHMTXU` / `CAHMTXD` (mutex), `CAHCNDC` / `CAHCNDS` / `CAHCNDB` / `CAHCNDW` / `CAHCNDD` (condition variable), `CAHTLSC` / `CAHTLSS` / `CAHTLSG` / `CAHTLSD` (thread-local storage).
- **Stackful Coroutines (`CAHCORO`)**: `CAHCORC` (init stackful coroutine), `CAHCORR` (resume), `CAHCORY` (cooperative yield), `CAHCORD` (done check), `CAHCORF` (free).
- **Message Bus & Actors (`CAHACT`)**: `CAHBUSC` (create bus), `CAHACTC` (spawn named actor), `CAHACTS` (send typed message payload), `CAHBUSD` (dispatch bus queue), `CAHACTN` (get actor name), `CAHACTF` / `CAHBUSF` (free).
- **Child Process & IPC (`CAHPROC`)**: `CAHPIPC` / `CAHPIPW` / `CAHPIPR` / `CAHPIPF` (anonymous IPC pipes), `CAHIPCS` / `CAHIPCD` (binary `HttpRequest` wire serialization), `CAHIPRS` / `CAHIPRD` (binary `HttpResponse` wire serialization), `CAHPRCS` / `CAHPRCW` (fork/spawn worker + wait), and `CAHCMP` (`c-multiplatform` version/modality integration).
