#!/bin/sh
# Everything about the board and the pieces. Needs Blender, cwebp and Python
# with numpy, scipy and Pillow. Sheets to look at land in art/previews/.
set -e
cd "$(dirname "$0")"
A=../../mrchesscoach_flutter/assets
./bl.sh flat.py 128
python3 finish_flat.py
./bl.sh tumble.py 24
python3 finish_tumble.py
./bl.sh board.py 128
cwebp -quiet -q 90 -m 6 -sharp_yuv work/board.png -o $A/images/board.webp
./bl.sh solid.py
./bl.sh scene3d.py 62 64
python3 look.py
