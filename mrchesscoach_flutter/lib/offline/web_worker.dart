import 'dart:async';
import 'dart:js_interop';

import 'package:mrchesscoach_shared/engine_web.dart';
import 'package:mrchesscoach_shared/mrchesscoach_shared.dart';

import 'local_device.dart';
import 'web_messages.dart';

/// The offline coach of the web app, a program of its own that runs beside the
/// page. It is always WebAssembly, whatever the app itself runs as, because
/// the rules of chess count in 64 bits and JavaScript cannot. `device_web.dart`
/// talks to it; `mrchesscoach_server/tool/pack_web.dart` builds it.
Future<void> main() async {
  // Not every browser lets a worker start another one, so the page starts the
  // engine and sends the line to it.
  Completer<EnginePort>? engine;
  openEngine = () {
    engine = Completer();
    _post('engine'.toJS);
    return engine!.future;
  };
  try {
    final device = await LocalDevice.open('mrchesscoach');
    _onMessage = (_Message message) {
      switch (message.ports.toDart) {
        case [final port, ...]:
          engine?.complete(port);
        case _:
          unawaited(_answer(device, (message.data as JSString).toDart));
      }
    }.toJS;
    _post('ready'.toJS);
  } catch (error, stack) {
    _post('failed: $error\n$stack'.toJS);
  }
}

Future<void> _answer(LocalDevice device, String text) async {
  final (id, what, args) = WebMessages.readRequest(text);
  try {
    final a = args();
    // Another tab may have the same data open.
    final result = await _alone(
      () async =>
          switch (what) {
                'call' => await device.call<Object?>(
                  a['endpoint'] as String,
                  a['method'] as String,
                  Map<String, dynamic>.from(a['args'] as Map),
                ),
                'resumePuzzle' => await device.resumePuzzle(
                  a['puzzle'] as PuzzleInfo,
                  step: a['step'] as int,
                  slips: a['slips'] as int,
                  rated: a['rated'] as bool,
                ),
                'follow' => await device.follow(
                  a['method'] as String,
                  a['game'] as ChessGame,
                ),
                'changes' => await device.changes(),
                'owner' => await device.owner(),
                'replace' => await device.replace(
                  a['player'] as String,
                  a['data'] as PlayerData,
                  games: a['games'] as bool,
                ),
                _ => throw UnsupportedError(what),
              }
              as Object?,
    );
    _post(WebMessages.answer(id, result).toJS);
  } catch (error, stack) {
    if (error is! ChessGameException) {
      // ignore: avoid_print
      print('$what failed: $error\n$stack');
    }
    _post(WebMessages.failure(id, error).toJS);
  }
}

Future<Object?> _alone(Future<Object?> Function() action) async {
  Object? result;
  (Object, StackTrace)? failure;
  await _locks
      .request(
        'mrchesscoach-device',
        ((JSAny? _) => (() async {
          try {
            result = await action();
          } catch (error, stack) {
            failure = (error, stack);
          }
        })().toJS).toJS,
      )
      .toDart;
  if (failure case (final error, final stack)?) {
    Error.throwWithStackTrace(error, stack);
  }
  return result;
}

@JS('onmessage')
external set _onMessage(JSFunction listener);

@JS('postMessage')
external void _post(JSAny? message);

@JS('navigator.locks')
external _Locks get _locks;

extension type _Locks._(JSObject _) implements JSObject {
  external JSPromise<JSAny?> request(String name, JSFunction action);
}

extension type _Message._(JSObject _) implements JSObject {
  external JSAny? get data;
  external JSArray<EnginePort> get ports;
}
