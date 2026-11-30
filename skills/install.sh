#!/usr/bin/env bash
# Cai bo skill trong thu muc skills/ vao Antigravity.
# Chay tu repo root: bash skills/install.sh
# Copy moi thu muc co SKILL.md vao ~/.gemini/config/skills/<ten-skill>.
set -euo pipefail

SRC="$(cd "$(dirname "$0")" && pwd)"
DEST="${HOME}/.gemini/config/skills"
mkdir -p "$DEST"

count=0
for d in "$SRC"/*/; do
  [ -f "$d/SKILL.md" ] || continue
  name="$(basename "$d")"
  rm -rf "$DEST/$name"
  cp -r "$d" "$DEST/$name"
  echo "OK $name"
  count=$((count + 1))
done

echo "Xong: $count skill -> $DEST"
echo "Mo lai Antigravity de nap skill."
