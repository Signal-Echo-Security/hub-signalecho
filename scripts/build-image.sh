#!/usr/bin/env bash
set -euo pipefail

root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
image="${1:-signal-echo:local}"
platform="${2:-linux/amd64}"
case "$platform" in
  linux/amd64|linux/arm64) ;;
  *) printf 'Use linux/amd64 or linux/arm64.\n' >&2; exit 2 ;;
esac
context="$(mktemp -d)"
trap 'rm -rf -- "$context"' EXIT

hub_revision="$(git -C "$root" rev-parse HEAD)"
git -C "$root" archive "$hub_revision" Dockerfile .dockerignore LICENSE | tar -xf - -C "$context"

export_component() {
  local path="$1"
  local revision
  if [[ ! -e "$root/$path/.git" ]]; then
    printf 'Clone the component repository at %s before building.\n' "$path" >&2
    return 1
  fi
  revision="$(git -C "$root/$path" rev-parse HEAD)" || return 1
  git -C "$root/$path" archive --prefix="$path/" "$revision" | tar -xf - -C "$context" || return 1
  printf '%s\n' "$revision"
}

contracts_revision="$(export_component libs/signalecho-lib-contracts)"
api_revision="$(export_component microservices/api-signalecho)"
web_revision="$(export_component frontend/signalecho-app)"

docker build --platform "$platform" --tag "$image" \
  --label "org.opencontainers.image.revision=$hub_revision" \
  --label "io.signalecho.source.contracts=$contracts_revision" \
  --label "io.signalecho.source.api=$api_revision" \
  --label "io.signalecho.source.web=$web_revision" \
  "$context"
