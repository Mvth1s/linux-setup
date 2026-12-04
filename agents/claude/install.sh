#!/usr/bin/env bash
# Lie la config Claude Code versionnee dans linux-setup vers ~/.claude
# Usage : bash agents/claude/install.sh
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEST="$HOME/.claude"
STAMP="$(date +%Y%m%d-%H%M%S)"

mkdir -p "$DEST/hooks"

for f in CLAUDE.md settings.json hooks/git-guard.py; do
  target="$DEST/$f"
  if [[ -e "$target" && ! -L "$target" ]]; then
    mv "$target" "$target.bak-$STAMP"
    echo "Sauvegarde : $target.bak-$STAMP"
  fi
  ln -sfn "$SRC/$f" "$target"
  echo "Lien : $target -> $SRC/$f"
done

command -v python3 >/dev/null || echo "Attention : python3 absent, le hook git-guard ne marchera pas"
command -v claude >/dev/null || echo "Attention : Claude Code n'est pas installe sur cette machine"
