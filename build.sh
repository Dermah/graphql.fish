#!/usr/bin/env bash
# Rebuilds the old static sites from the stock CRA template + patches.
# Usage: ./build.sh [site...]   (default: original slides; both also assemble dist/hosting)
set -euo pipefail
shopt -s nullglob
cd "$(dirname "$0")"
root=$PWD
# webpack 3 hashes with md4, which Node >= 17 only has via the legacy OpenSSL provider.
export NODE_OPTIONS="${NODE_OPTIONS:-} --openssl-legacy-provider"

build() {
  local site=$1 app=$root/$1/app
  # The template comes from the pinned scripts package (react-scripts or spectacle-scripts).
  local pkg ver integrity
  pkg=$(node -p "Object.keys(require('./$site/package.json').dependencies).find(d => /^(react|spectacle)-scripts$/.test(d))")
  ver=$(node -p "require('./$site/package-lock.json').packages['node_modules/$pkg'].version")
  integrity=$(node -p "require('./$site/package-lock.json').packages['node_modules/$pkg'].integrity")

  rm -rf "$app" && mkdir -p "$app"
  local tmp; tmp=$(mktemp -d)
  (cd "$tmp" && npm pack "$pkg@$ver" --silent >/dev/null)
  # Check the tarball against the lock file before using its template.
  [ "sha512-$(openssl dgst -sha512 -binary "$tmp"/*.tgz | base64 -w0)" = "$integrity" ] \
    || { echo "integrity mismatch for $pkg@$ver" >&2; exit 1; }
  tar xzf "$tmp"/*.tgz -C "$tmp"
  cp -r "$tmp/package/template/." "$app/"
  rm -rf "$tmp"
  mv "$app/gitignore" "$app/.gitignore"   # what create-react-app's init did
  cp "$site/package.json" "$site/package-lock.json" "$app/"

  if [ -d "$site/assets" ]; then cp -r "$site/assets" "$app/src/"; fi
  for p in "$site"/patches/*.patch; do patch -s -p1 -d "$app" < "$p"; done

  # npm 5 (2017/18) ignored peer deps; the lock files were made with --legacy-peer-deps too.
  # CI= : react-scripts 1.x fails the build on lint warnings when CI=true (the 2017 code has unused imports).
  (cd "$app" && npm ci --legacy-peer-deps --ignore-scripts --no-audit --no-fund && CI= npm run build)
  rm -rf "dist/$site" && mkdir -p dist && cp -r "$app/build" "dist/$site"
  # Nothing registers the CRA-emitted worker; drop it so only the kill switch is served.
  rm -f "dist/$site/service-worker.js" "dist/$site"/precache-manifest.*.js
  # shortcut: original is deployed at / for now, so it carries /service-worker.js; move this when it moves to /original/.
  if [ "$site" = original ]; then cp service-worker.js "dist/$site/service-worker.js"; fi
}

sites=("$@"); [ $# -gt 0 ] || sites=(original slides)
for s in "${sites[@]}"; do build "$s"; done

# Firebase Hosting public dir (firebase.json): the app at /, slides at /slides/.
if [ -d dist/original ] && [ -d dist/slides ]; then
  rm -rf dist/hosting && cp -r dist/original dist/hosting && cp -r dist/slides dist/hosting/slides
fi
