#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-or-later
# Copyright (C) 2026 Kyle
# Includes canonical item map/material values derived from the Neverball project.
set -euo pipefail

NBD="${NBD:-/run/media/kyle/SD64/neverball}"
SRC="${SRC:-/tmp/neverball-src}"
BASE="${BASE:-}"
STAGE="${STAGE:-/tmp/nb_item_only_stage}"
LOG="/tmp/nb_fix_visuals_$(date +%Y%m%d_%H%M%S).log"

exec > >(tee -a "$LOG") 2>&1
echo "LOG=$LOG"

test -d "$NBD" || { echo "Missing NBD: $NBD"; exit 1; }
test -f "$SRC/mapc" || { echo "Missing mapc: $SRC/mapc"; exit 1; }
command -v podman >/dev/null || { echo "Missing required command: podman"; exit 1; }
command -v rsync >/dev/null || { echo "Missing required command: rsync"; exit 1; }

if [ -n "$BASE" ]; then
  test -d "$BASE" || { echo "Configured BASE does not exist: $BASE"; exit 1; }
else
  for candidate in \
    "$NBD/data.bad_render_backup_"* \
    "$NBD/backup_20260301_202151_datafill/data.before" \
    "$NBD/data"; do
    [ -d "$candidate" ] || continue
    if [ -f "$candidate/item/coin/coin.map" ] && \
       [ -f "$candidate/item/grow/grow.map" ] && \
       [ -f "$candidate/item/shrink/shrink.map" ]; then
      BASE="$candidate"
      break
    fi
  done
fi

[ -n "$BASE" ] || { echo "No valid BASE found with item map files"; exit 1; }
echo "Using BASE=$BASE"

rm -rf "$STAGE"
mkdir -p "$STAGE"
cp -a "$BASE/." "$STAGE/"
test -f "$STAGE/item/coin/coin.map" || { echo "BASE copy missing coin.map"; exit 1; }
test -f "$STAGE/item/grow/grow.map" || { echo "BASE copy missing grow.map"; exit 1; }
test -f "$STAGE/item/shrink/shrink.map" || { echo "BASE copy missing shrink.map"; exit 1; }

# Enforce canonical coin map definitions (some prior experiments rewired coins to grow).
mkdir -p "$STAGE/item/coin"
cat > "$STAGE/item/coin/coin.map" <<'EOF'
{
"classname" "worldspawn"
"material" "item/coin/coin"
"model" "item/coin/coin.obj"
"target" "rot0"
}
{
"classname" "path_corner"
"targetname" "rot0"
"angle" "0"
"target" "rot120"
"speed" "0.333"
"smooth" "0"
}
{
"classname" "path_corner"
"targetname" "rot120"
"angle" "120"
"target" "rot240"
"speed" "0.333"
"smooth" "0"
}
{
"classname" "path_corner"
"targetname" "rot240"
"angle" "240"
"target" "rot0"
"speed" "0.333"
"smooth" "0"
}
EOF
cat > "$STAGE/item/coin/coin5.map" <<'EOF'
{
"classname" "worldspawn"
"material" "item/coin/coin5"
"model" "item/coin/coin.obj"
"target" "rot0"
}
{
"classname" "path_corner"
"targetname" "rot0"
"angle" "0"
"target" "rot120"
"speed" "0.333"
"smooth" "0"
}
{
"classname" "path_corner"
"targetname" "rot120"
"angle" "120"
"target" "rot240"
"speed" "0.333"
"smooth" "0"
}
{
"classname" "path_corner"
"targetname" "rot240"
"angle" "240"
"target" "rot0"
"speed" "0.333"
"smooth" "0"
}
EOF
cat > "$STAGE/item/coin/coin10.map" <<'EOF'
{
"classname" "worldspawn"
"material" "item/coin/coin10"
"model" "item/coin/coin.obj"
"target" "rot0"
}
{
"classname" "path_corner"
"targetname" "rot0"
"angle" "0"
"target" "rot120"
"speed" "0.333"
"smooth" "0"
}
{
"classname" "path_corner"
"targetname" "rot120"
"angle" "120"
"target" "rot240"
"speed" "0.333"
"smooth" "0"
}
{
"classname" "path_corner"
"targetname" "rot240"
"angle" "240"
"target" "rot0"
"speed" "0.333"
"smooth" "0"
}
EOF

cat > "$STAGE/item/coin/coin" <<'EOF'
diffuse   1.0 1.0 0.2 1.0
ambient   0.2 0.2 0.0 1.0
specular  1.0 1.0 1.0 1.0
emissive  0.0 0.0 0.0 1.0
shininess 25.0
flags
angle     45.0
EOF
cat > "$STAGE/item/coin/coin5" <<'EOF'
diffuse   1.0 0.2 0.2 1.0
ambient   0.2 0.0 0.0 1.0
specular  1.0 1.0 1.0 1.0
emissive  0.0 0.0 0.0 1.0
shininess 25.0
flags
angle     45.0
EOF
cat > "$STAGE/item/coin/coin10" <<'EOF'
diffuse   0.2 0.2 1.0 1.0
ambient   0.0 0.0 0.2 1.0
specular  1.0 1.0 1.0 1.0
emissive  0.0 0.0 0.0 1.0
shininess 25.0
flags
angle     45.0
EOF

podman run --rm \
  -e DEBIAN_FRONTEND=noninteractive \
  -v "$SRC:/src:Z" \
  -v "$STAGE:/work:Z" \
  -w /work \
  docker.io/library/debian:bookworm \
  bash -lc '
    set -euo pipefail
    apt-get update
    apt-get install -y --no-install-recommends libjpeg62-turbo libpng16-16 libphysfs1 ca-certificates
    /src/mapc item/coin/coin.map /work
    /src/mapc item/coin/coin5.map /work
    /src/mapc item/coin/coin10.map /work
    /src/mapc item/grow/grow.map /work
    /src/mapc item/shrink/shrink.map /work
  '

cp -a "$NBD/data" "$NBD/data.bad_render_backup_$(date +%Y%m%d_%H%M%S)" || true
rsync -a --delete "$STAGE/" "$NBD/data/"
sync

ls -l "$NBD/data/item/coin/"*.sol "$NBD/data/item/grow/grow.sol" "$NBD/data/item/shrink/shrink.sol"
echo "DONE"
