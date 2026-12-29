#!/bin/sh
# The logo from logo.svg, and its light trails. Python needs numpy, scipy,
# Pillow, scikit-image and resvg_py; PY picks another interpreter.
set -e
cd "$(dirname "$0")"
${PY:-python3} make_logo.py
${PY:-python3} logo_trace.py
${PY:-python3} preview.py              # ../previews/logo.png
