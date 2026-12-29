{{flutter_js}}
{{flutter_build_config}}
// WebAssembly makes the game three times as smooth in Safari. Later versions
// of Flutter use it there by themselves. A start that failed once goes the
// old way.
_flutter.loader.load({
  config: { wasmAllowList: { webkit: !again.tried } },
}).catch(again);
