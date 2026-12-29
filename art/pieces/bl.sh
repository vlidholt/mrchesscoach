#!/bin/sh
# Runs a script in headless Blender: ./bl.sh flat.py 96
s=$1; shift
exec nice -n 10 "${BLENDER:-/Applications/Blender.app/Contents/MacOS/Blender}" -b --python-exit-code 1 -P "$s" -- "$@"
