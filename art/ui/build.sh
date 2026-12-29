#!/bin/sh
# The interface. Needs Blender, and Python with numpy, scipy and Pillow.
set -e
cd "$(dirname "$0")"
BL=../pieces/bl.sh
python3 family.py                      # buttons, plates, panels, slots, bars
$BL panel_wood.py 128 && python3 panel_compose.py
$BL ribbon.py 96 ribbon && python3 ribbon_compose.py
$BL objects.py 96 && python3 objects_finish.py     # stars, trophies, emblems, icons; ../previews/emblems.png
python3 stretch.py                     # ../previews/interface.png, beside Blocks & Spells
