#!/usr/bin/env bash
set -euo pipefail
here="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
if ! command -v python3 >/dev/null; then echo "Python 3 necessário; nenhuma instalação automática." >&2; exit 1; fi
exec python3 "$here/tools/update_local_stage04b3.py" "$@"
