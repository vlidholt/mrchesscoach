/// The chess engine: a library of the operating system, or WebAssembly in a
/// browser. Both take and give the same types.
library;

export 'engine_native.dart' if (dart.library.js_interop) 'engine_web.dart';
