#!/bin/sh
# The icons of the interface. Buttons, cards and panels are drawn by the app.
# Needs Blender, and Python with numpy, scipy and Pillow.
set -e
cd "$(dirname "$0")"
BL=../pieces/bl.sh
$BL checkmate.py 96 && $BL objects.py 96 && python3 flame.py && python3 objects_finish.py     # stars, trophies, emblems, icons; ../previews/emblems.png
