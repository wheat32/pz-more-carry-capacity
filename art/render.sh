#!/usr/bin/env bash
# Renders the mod's images from art/icon.svg. Needs rsvg-convert (librsvg).
#   preview.png  512x512  Steam Workshop thumbnail (the uploader wants a square 256 or 512 PNG under 1,024,000 bytes)
#   poster.png   256x256  mod.info poster, shown at 200x200 in the Mods menu
#   icon.png      64x64   mod.info icon, shown at button height in the mod list
set -euo pipefail
cd "$(dirname "$0")/.."

svg=art/icon.svg
mod=Contents/mods/MoreCarryCapacity/42

rsvg-convert -w 512 -h 512 "$svg" -o preview.png
rsvg-convert -w 256 -h 256 "$svg" -o "$mod/poster.png"
rsvg-convert -w 64 -h 64 "$svg" -o "$mod/icon.png"

size=$(stat -c %s preview.png)
if [ "$size" -gt 1024000 ]; then
	echo "preview.png is $size bytes; the Workshop uploader allows at most 1024000" >&2
	exit 1
fi
echo "Rendered preview.png ($size bytes), $mod/poster.png and $mod/icon.png"
