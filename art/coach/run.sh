#!/bin/sh
/Applications/Blender.app/Contents/MacOS/Blender -b -P "$(dirname "$0")/coach.py" -- "$@" 2>&1 | grep -E "Error|error|line |rror:" | grep -v "Line " | head -20
