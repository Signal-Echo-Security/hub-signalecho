#!/usr/bin/env bash
# Run only disposable local containers. No published ports or external database URLs.
set -euo pipefail

root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
infra="$root/terraform/signalecho-terraformer"
grants=intranet/kubernetes/database/postgres-grants.sql
git -C "$infra" cat-file -e "HEAD:$grants"

case "$(docker info --format '{{.Architecture}}')" in
  aarch64|arm64) platform=linux/arm64 ;;
  x86_64|amd64) platform=linux/amd64 ;;
  *) printf 'Use an ARM64 or AMD64 Docker engine.\n' >&2; exit 2 ;;
esac

native_image() {
  local details
  details="$(docker image inspect --format '{{.Os}}/{{.Architecture}} {{.Id}}' -- "$1")" || return 1
  if [[ "${details%% *}" != "$platform" ]]; then
    printf 'Expected a native %s image.\n' "$platform" >&2
    return 1
  fi
  printf '%s' "${details#* }"
}

image="$(native_image "${1:-signal-echo:local}")"
postgres="$(native_image "${2:-postgres:17.12-alpine}")"
database=
web=
cleanup() {
  local container failed=0
  for container in "$web" "$database"; do
    if [[ -n "$container" ]]; then
      docker stop -t 5 "$container" >/dev/null || failed=1
    fi
  done
  return "$failed"
}
trap cleanup EXIT

# Only the server and test clients share this isolated loopback interface.
database="$(POSTGRES_PASSWORD="$(openssl rand -hex 24)" docker run --rm -d --pull=never \
  --network none --tmpfs /var/lib/postgresql/data:rw,nosuid,size=256m \
  -e POSTGRES_PASSWORD -e POSTGRES_DB=signalecho_dev "$postgres")"
for ((i = 0; i < 45; i++)); do
  if docker exec "$database" pg_isready -q -h 127.0.0.1 -U postgres -d signalecho_dev; then
    break
  fi
  sleep 1
done
docker exec "$database" pg_isready -h 127.0.0.1 -U postgres -d signalecho_dev

migration_password="$(openssl rand -hex 24)"
runtime_password="$(openssl rand -hex 24)"
{
  printf "CREATE ROLE signalecho_dev_migration LOGIN PASSWORD '%s';\n" "$migration_password"
  printf "CREATE ROLE signalecho_dev_runtime LOGIN PASSWORD '%s';\n" "$runtime_password"
  git -C "$infra" show "HEAD:$grants"
} | docker exec -i "$database" psql -X -q -v ON_ERROR_STOP=1 -U postgres -d signalecho_dev

isolated=(--rm --pull=never --network "container:$database" --read-only
  --cap-drop ALL --security-opt no-new-privileges)
SIGNAL_ECHO_MIGRATION_DATABASE_URL="postgresql://signalecho_dev_migration:$migration_password@127.0.0.1/signalecho_dev" \
  docker run "${isolated[@]}" --cpus 0.5 --memory 256m \
  -e SIGNAL_ECHO_MIGRATION_DATABASE_URL "$image" dist/framework/migrate.js

export SIGNAL_ECHO_COMMUNITY_DATABASE_URL="postgresql://signalecho_dev_runtime:$runtime_password@127.0.0.1/signalecho_dev"
web="$(docker run "${isolated[@]}" -d --cpus 0.5 --memory 384m \
  -e SIGNAL_ECHO_COMMUNITY_DATABASE_URL "$image")"
started="$(docker inspect --format '{{.State.StartedAt}}' "$web")"
docker run "${isolated[@]}" -i --tmpfs /tmp:rw,noexec,nosuid,size=1m \
  -e SIGNAL_ECHO_COMMUNITY_DATABASE_URL --entrypoint node "$image" \
  --input-type=module - "$started" < "$root/scripts/check-postgres.mjs"
