#!/bin/sh
# Screenshots of every spot (or the targets given): build/shots/<scene>_<spot>.png
cd "$(dirname "$0")/.."
/Applications/Godot.app/Contents/MacOS/Godot --path . res://tools/shots.tscn -- "$@" 2>&1 | grep -E "^shot|^skip|ERROR|SCRIPT ERROR" | grep -v "implicit_initializer"
