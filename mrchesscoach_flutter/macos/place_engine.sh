#!/bin/sh
# The chess engine comes as a loader and one library for every kind of
# processor, and the loader looks for them beside itself. Flutter wraps each of
# them in a framework of its own, so this puts them back together.
set -e
frameworks="$TARGET_BUILD_DIR/$FRAMEWORKS_FOLDER_PATH"

# Without offline play (`playsOffline` in lib/offline/device.dart) the engine
# has no place in the app. Flutter passes its defines on in base64.
offline=
for define in $(echo "$DART_DEFINES" | tr ',' ' '); do
  [ "$(echo "$define" | base64 --decode)" = "OFFLINE=true" ] && offline=1
done
if [ -z "$offline" ]; then
  rm -rf "$frameworks"/stockfish.framework "$frameworks"/stockfish_*.framework
  exit 0
fi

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
