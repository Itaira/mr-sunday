#!/bin/sh
# Run the headless smoke test with a hard timeout. Prints FAIL lines, script errors and the tally.
GODOT=/Applications/Godot.app/Contents/MacOS/Godot
cd "$(dirname "$0")/.."
/Applications/Godot.app/Contents/MacOS/Godot --headless --path . --import > /dev/null 2>&1
perl -e 'alarm shift; exec @ARGV' "${SMOKE_TIMEOUT:-150}" "$GODOT" --headless --path . res://tests/smoke.tscn > build/smoke.log 2>&1
code=$?
grep -E "FAIL|LOAD FAIL|errors=|SCRIPT ERROR|Parse Error|ERROR:|Invalid|Cannot|not found|WARNING: .*(shader|material)" build/smoke.log | grep -v "Godot Engine" | head -40
if [ $code -eq 142 ] || [ $code -eq 14 ]; then echo "TIMEOUT: the test never quit (parse error?)"; grep -B2 -A6 "SCRIPT ERROR\|Parse Error" build/smoke.log | head -40; fi
exit $code
