#!/bin/sh
# The chess engine comes as a loader and one library for every kind of
# processor, and the loader looks for them beside itself. Flutter wraps each of
# them in a framework of its own, so this puts them back together.
set -e
frameworks="$TARGET_BUILD_DIR/$FRAMEWORKS_FOLDER_PATH"
home="$frameworks/stockfish.framework/Versions/A"
[ -d "$home" ] || exit 0
identity="${EXPANDED_CODE_SIGN_IDENTITY:--}"
[ -n "$identity" ] || identity="-"

for framework in "$frameworks"/stockfish_*.framework; do
  [ -d "$framework" ] || continue
  name=$(basename "$framework" .framework)
  cp -f "$framework/Versions/A/$name" "$home/lib$name.dylib"
  rm -rf "$framework"
  codesign --force --sign "$identity" --timestamp=none "$home/lib$name.dylib"
done
codesign --force --sign "$identity" --timestamp=none \
  "$frameworks/stockfish.framework"
