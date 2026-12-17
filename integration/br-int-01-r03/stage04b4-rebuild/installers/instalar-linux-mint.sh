#!/usr/bin/env bash
set -euo pipefail
pkg="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
name=BREAK_REALITY_STAGE04B4_RECONSTRUCAO_INTEGRAL.rbxlx
expected=3dc96c16ccdc9296e12b8f2ebd2d3e1a0fce8ff291d013671e5ff266e9f225e6
file="$pkg/$name"
[[ "$(sha256sum -- "$file" | cut -d' ' -f1)" == "$expected" ]] || { echo "SHA256 inválido" >&2; exit 1; }
dest="${1:-$HOME/Documents/PLAY VOLTAGE/BREAK REALITY/Stage04B4}"
mkdir -p -- "$dest"
target="$dest/$name"
if [[ -e "$target" ]]; then
  [[ "$(sha256sum -- "$target" | cut -d' ' -f1)" == "$expected" ]] || { echo "Destino já existe e é diferente; preservado." >&2; exit 1; }
else
  (set -o noclobber; cat -- "$file" > "$target")
fi
printf 'Arquivo instalado e verificado: %s\nAbra no Roblox Studio (Vinegar), sem importar recursos adicionais.\n' "$target"
