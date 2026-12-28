#!/usr/bin/env bash
# Check the local image against the same committed inputs used by build-image.sh.
set -euo pipefail

root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
image="${1:-signal-echo:local}"
platform="${2:-linux/amd64}"
case "$platform" in
  linux/amd64|linux/arm64) ;;
  *) printf 'Use linux/amd64 or linux/arm64.\n' >&2; exit 2 ;;
esac

revision() {
  if [[ ! -e "$1/.git" ]]; then
    printf 'Missing checkout at %s\n' "$1" >&2
    return 1
  fi
  git -C "$1" rev-parse --verify 'HEAD^{commit}'
}

hub="$(revision "$root")"
contracts="$(revision "$root/libs/signalecho-lib-contracts")"
api="$(revision "$root/microservices/api-signalecho")"
web="$(revision "$root/frontend/signalecho-app")"

# Resolve the tag once. Inspect and run the same immutable local image.
id="$(docker image inspect --format '{{.Id}}' -- "$image")"
[[ "$id" =~ ^sha256:[a-f0-9]{64}$ ]] || exit 1
actual="$(docker image inspect --format '{{.Os}}/{{.Architecture}}
{{.Config.User}}
{{json .Config.Entrypoint}}
{{json .Config.Cmd}}
{{index .Config.Labels "org.opencontainers.image.licenses"}}
{{index .Config.Labels "org.opencontainers.image.revision"}}
{{index .Config.Labels "io.signalecho.source.contracts"}}
{{index .Config.Labels "io.signalecho.source.api"}}
{{index .Config.Labels "io.signalecho.source.web"}}' "$id")"
expected="$(printf '%s\n' "$platform" '1000:1000' \
  '["node","--require=./.pnp.cjs","--loader=./.pnp.loader.mjs"]' \
  '["dist/framework/start.js"]' 'Apache-2.0' "$hub" "$contracts" "$api" "$web")"
if [[ "$actual" != "$expected" ]]; then
  printf 'Image metadata does not match the platform, runtime or checked-out revisions.\n' >&2
  exit 1
fi

docker run --rm --pull=never --platform "$platform" --network none --read-only \
  --cap-drop ALL --security-opt no-new-privileges -i "$id" \
  --input-type=module - < "$root/scripts/check-runtime.mjs"
printf 'Verified %s image %s for hub %s\n' "$platform" "$id" "$hub"
