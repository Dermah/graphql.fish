# Firebase Hosting behaviour for graphql.fish, slides.graphql.fish and api.graphql.fish.
# Doubles as the spec for firebase.json.
#
# Run against the local emulator (see tests/README.md):
#   hurl --test --variables-file tests/emulator.env tests/hosting.hurl
# Run against the live domains:
#   hurl --test --variables-file tests/live.env tests/hosting.hurl


# =====================================================================
# main — graphql.fish: the app at /, the slides at /slides/
# =====================================================================

GET {{main_url}}/
HTTP 200
[Asserts]
header "Cache-Control" == "no-cache"
body contains "<title>GraphQL.fish</title>"

GET {{main_url}}/slides/
HTTP 200
[Asserts]
header "Cache-Control" == "no-cache"
body contains "<title>Spectacle Presentation</title>"

# The kill switch must never be cached, or old workers survive longer.
GET {{main_url}}/service-worker.js
HTTP 200
[Asserts]
header "Cache-Control" == "no-cache"
header "Content-Type" contains "javascript"
body contains "registration.unregister()"


# =====================================================================
# slides — slides.graphql.fish: 302 to graphql.fish/slides/<path>, keeping path and query
# =====================================================================

GET {{slides_url}}/
HTTP 302
[Asserts]
header "Location" == "https://graphql.fish/slides/"

GET {{slides_url}}/?utm_source=talk
HTTP 302
[Asserts]
header "Location" == "https://graphql.fish/slides/?utm_source=talk"

GET {{slides_url}}/static/js/main.js
HTTP 302
[Asserts]
header "Location" == "https://graphql.fish/slides/static/js/main.js"

GET {{slides_url}}/deep/path/?a=1&b=2
HTTP 302
[Asserts]
header "Location" == "https://graphql.fish/slides/deep/path/?a=1&b=2"

# =====================================================================
# api — api.graphql.fish: proxied (not redirected) to Cloud Run
# =====================================================================

# Live only: the emulator can't reach the Cloud Run service (emulator.env sets skip_api=true).
POST {{api_url}}/graphql
Content-Type: application/json
[Options]
skip: {{skip_api}}
{"query": "{ allFish { name } }"}
HTTP 200
[Asserts]
jsonpath "$.data.allFish[0].name" == "Goldfish"
