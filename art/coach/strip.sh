#!/bin/sh
# strip.sh pngdir clip out [every]: the frames of a clip side by side.
cd "$1" && magick montage $(ls $2_*.png | awk "NR%${4:-1}==0") -background '#2A261F' -tile 10x -geometry 190x190+1+1 "$3"
