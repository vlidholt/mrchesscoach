#!/bin/sh
# The logo, its aura and its light trails. Python needs numpy, scipy, Pillow,
# fontTools, scikit-image and shapely; PY picks another interpreter.
set -e
cd "$(dirname "$0")"
${PY:-python3} make_logo.py 4
${PY:-python3} logo_trace.py
${PY:-python3} preview.py              # ../previews/logo.png
