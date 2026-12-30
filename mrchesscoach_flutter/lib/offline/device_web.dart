import 'dart:async';
import 'dart:js_interop';

import 'package:flutter/foundation.dart';
import 'package:mrchesscoach_client/mrchesscoach_client.dart';
import 'package:mrchesscoach_shared/mrchesscoach_shared.dart';

import 'device_calls.dart';
import 'web_messages.dart';

/// The offline coach runs in a worker, see `web_worker.dart`.
Future<Device?> openDevice() async => WebDevice();

class WebDevice implements Device {
  /// Set once this browser has all that it takes to play offline.
  static const _ready = 'offlineReady';

  /// Set while there is something here that the server does not know.
  static const _changed = 'offlineChanges';

  Future<_Worker>? _worker;
  final _waiting = <int, Completer<T Function<T>()>>{};
  int _last = 0;

  @override
  bool get available => _storage?.getItem(_ready) != null;

  /// Starts the worker. What the player does not wait for leaves the network
  /// to the pictures first.
  Future<_Worker> _start({required bool now}) async {
    if (_worker == null && !now) {
      try {
        await _offlineParts?.toDart;
      } catch (error) {
        debugPrint('The parts for offline play did not load: $error');
      }
    }
    return _worker ??= _open().onError<Object>((error, stack) {
      debugPrint('Cannot play offline: $error');
      _worker = null;
      _storage?.removeItem(_ready);
      throw const ServerpodClientNetworkException('Cannot play offline');
    });
  }

  Future<_Worker> _open() {
    final opened = Completer<_Worker>();
    final worker = _Worker('offline/worker.js', _WorkerOptions(type: 'module'));
    void fail(String why) {
      if (!opened.isCompleted) return opened.completeError(StateError(why));
      debugPrint('The offline coach stopped: $why');
    }

    worker
      ..onerror = (_Event event) {
        fail(event.message ?? 'It did not load');
      }.toJS
      ..onmessage = (_Event event) {
        final text = (event.data as JSString).toDart;
        if (text == 'engine') {
          _startEngine(worker);
        } else if (opened.isCompleted) {
          final (id, result) = WebMessages.readAnswer(text);
          _waiting.remove(id)?.complete(result);
        } else if (text == 'ready') {
          _storage?.setItem(_ready, '1');
          opened.complete(worker);
        } else {
          fail(text);
        }
      }.toJS;
    return opened.future.timeout(
      const Duration(seconds: 60),
      onTimeout: () {
        worker.terminate();
        throw TimeoutException('The offline coach did not start');
      },
    );
  }

  /// Gives the offline coach a line to his engine.
  static void _startEngine(_Worker coach) {
    final line = _MessageChannel();
    _Worker(
      // Behind the mark: where its program is.
      'offline/engine.js#stockfish-19-lite-single.wasm',
      _WorkerOptions(type: 'classic'),
    ).postMessage(null, [line.port1].toJS);
    coach.postMessage(null, [line.port2].toJS);
  }

  Future<T> _ask<T>(
    String what,
    Map<String, dynamic> args, {
    bool now = false,
  }) async {
    final worker = await _start(now: now);
    final id = ++_last;
    final answer = _waiting[id] = Completer();
    worker.postMessage(WebMessages.request(id, what, args).toJS);
    return (await answer.future)<T>();
  }

  @override
  Future<T> call<T>(String endpoint, String method, Map<String, dynamic> args) {
    _storage?.setItem(_changed, '1');
    return _ask<T>('call', {
      'endpoint': endpoint,
      'method': method,
      'args': {
        for (final MapEntry(:key, :value) in args.entries) key: ?value,
      },
    }, now: true);
  }

  @override
  Future<void> resumePuzzle(
    PuzzleInfo puzzle, {
    required int step,
    required int slips,
    required bool rated,
  }) => _ask<void>('resumePuzzle', {
    'puzzle': puzzle,
    'step': step,
    'slips': slips,
    'rated': rated,
  }, now: true);

  @override
  Future<void> follow(String method, ChessGame game) =>
      _ask<void>('follow', {'method': method, 'game': game});

  /// Asked at every start, which should not wait for the worker in vain.
  @override
  Future<PlayerData> changes() async => _storage?.getItem(_changed) == null
      ? WebMessages.nothing()
      : await _ask<PlayerData>('changes', {}, now: true);

  @override
  Future<String?> owner() => _ask<String?>('owner', {});

  @override
  Future<void> replace(
    String player,
    PlayerData data, {
    bool games = true,
  }) async {
    await _ask<void>('replace', {
      'player': player,
      'data': data,
      'games': games,
    });
    _storage?.removeItem(_changed);
  }

  @override
  Future<void> close() async => (await _worker)?.terminate();
}

/// Null where the browser forbids it.
_Storage? get _storage {
  try {
    return _localStorage;
  } catch (_) {
    return null;
  }
}

@JS('localStorage')
external _Storage? get _localStorage;

extension type _Storage._(JSObject _) implements JSObject {
  external String? getItem(String key);
  external void setItem(String key, String value);
  external void removeItem(String key);
}

/// Done when `index.html` has stored all parts of the game in the browser.
@JS('offlineParts')
external JSPromise<JSAny?>? get _offlineParts;

@JS('Worker')
extension type _Worker._(JSObject _) implements JSObject {
  external _Worker(String url, _WorkerOptions options);
  external set onmessage(JSFunction listener);
  external set onerror(JSFunction listener);
  external void postMessage(JSAny? message, [JSArray<JSObject> transfer]);
  external void terminate();
}

@JS('MessageChannel')
extension type _MessageChannel._(JSObject _) implements JSObject {
  external _MessageChannel();
  external JSObject get port1;
  external JSObject get port2;
}

extension type _WorkerOptions._(JSObject _) implements JSObject {
  external factory _WorkerOptions({String type});
}

extension type _Event._(JSObject _) implements JSObject {
  external JSAny? get data;
  external String? get message;
}
