export 'device_calls.dart';
export 'device_native.dart' if (dart.library.js_interop) 'device_web.dart';

/// Whether this build can play without a network. The rules and the engine that
/// it takes are under the GPL, so builds that we give away leave both out unless
/// they ask for it with `--dart-define=OFFLINE=true`. The Mac app's build phase
/// (`macos/place_engine.sh`) and `tool/pack_web.dart` of the server go by the
/// same switch.
const playsOffline = bool.fromEnvironment('OFFLINE');
