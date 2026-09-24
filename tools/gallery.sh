#!/bin/sh
# Every Workshop model on a turntable: build/gallery/<slot>.png. Or `export` → build/models/*.glb.
#   tools/gallery.sh                 all of them
#   tools/gallery.sh cabin guide     just these
#   tools/gallery.sh night cabin     lit by the island's night
# GODOT overrides the binary; on a machine with no display, run it under xvfb-run.
GODOT=${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}
cd "$(dirname "$0")/.."
"$GODOT" --path . res://tools/gallery.tscn -- "$@" 2>&1 | grep -E "^gallery|^export|ERROR|SCRIPT ERROR" | grep -v "implicit_initializer"
