#!/bin/sh
# Makes what web/index.html shows before Flutter runs: a small logo and the
# letters of Alegreya that a sentence needs. tool/pack_web.dart puts them into
# the page itself, so keep them small.
# Needs cwebp and Python with fontTools and brotli.
set -e
cd "$(dirname "$0")/../../mrchesscoach_flutter"
mkdir -p web/loading
cwebp -quiet -q 82 -alpha_q 90 -m 6 -resize 720 0 assets/images/ui/logo.webp -o web/loading/logo.webp
pyftsubset assets/fonts/Alegreya-Bold.ttf --unicodes="U+0020-007E,U+2019,U+2026" \
  --layout-features=kern,liga,lnum --no-hinting --flavor=woff2 --output-file=web/loading/alegreya.woff2
