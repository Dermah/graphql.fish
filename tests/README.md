# Hosting tests

[`hosting.hurl`](hosting.hurl) checks what `firebase.json` promises: the main site serves `/`, `/slides/` and the service-worker kill switch with `Cache-Control: no-cache`; slides.graphql.fish 302s to `https://graphql.fish/slides/<path>` with the path and query kept; api.graphql.fish proxies `POST /graphql` to Cloud Run. Needs [Hurl](https://hurl.dev).

The base URLs are variables. `emulator.env` and `live.env` set them.

## Against the emulator

```bash
./build.sh
(cd deploy && npm ci --ignore-scripts --no-audit --no-fund && npm rebuild re2)
deploy/node_modules/.bin/firebase emulators:start --only hosting --project dermah-graphql-fish
# in another terminal:
hurl --test --variables-file tests/emulator.env tests/hosting.hurl
```

- `npm rebuild re2` builds the optional RE2 module. Without it the emulator uses JavaScript regexes, which reject the `(?P<path>…)` group in the slides redirect, and the emulator fails on the first request.
- The emulator gives the main site port 5000 and the others the next free ports (5005 and 5006 here). It prints them on start. If yours differ, pass `--variable slides_url=http://127.0.0.1:<port>`.
- The API test is skipped (`skip_api=true`): the emulator can't reach the Cloud Run service without logging in to Firebase.

## Against the live sites

```bash
hurl --test --variables-file tests/live.env tests/hosting.hurl
```

Until the domains point at Firebase, only the API test passes (AWS also serves it). To test a site before its domain points at it, use its Firebase URL:

```bash
hurl --test --variables-file tests/live.env \
  --variable main_url=https://dermah-graphql-fish.web.app \
  --variable slides_url=https://slides-graphql-fish.web.app \
  --variable api_url=https://api-graphql-fish.web.app \
  tests/hosting.hurl
```
