#!/usr/bin/env bash

set -euo pipefail

docs_command=${1:-serve}
if [[ $# -gt 0 ]]; then
  shift
fi

case "$docs_command" in
  serve|build) ;;
  *)
    echo "Usage: scripts/docs.sh [serve|build] [mkdocs options]" >&2
    exit 2
    ;;
esac

repository_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$repository_root"
venv="${SIGNAL_ECHO_DOCS_VENV:-$repository_root/.venv-docs}"
requirements="$repository_root/requirements-docs.txt"
installed_requirements="$venv/.installed-requirements.txt"

if [[ ! -x "$venv/bin/python" ]]; then
  if command -v python3.12 >/dev/null 2>&1; then
    python3.12 -m venv "$venv"
  elif command -v python3 >/dev/null 2>&1 &&
      python3 -c 'import sys; sys.exit(sys.version_info < (3, 12))'; then
    python3 -m venv "$venv"
  else
    echo "Python 3.12 or newer is required to build the documentation." >&2
    exit 1
  fi
fi

if ! cmp -s "$requirements" "$installed_requirements"; then
  "$venv/bin/python" -m pip install -r "$requirements"
  cp "$requirements" "$installed_requirements"
fi

exec "$venv/bin/python" -m mkdocs "$docs_command" "$@"
