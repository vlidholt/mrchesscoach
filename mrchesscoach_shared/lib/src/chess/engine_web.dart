// The parts of the package that do without dart:ffi, which browsers lack.
// ignore_for_file: implementation_imports
import 'dart:async';
import 'dart:js_interop';

import 'package:stockfish_dart/src/model/position.dart';
import 'package:stockfish_dart/src/model/search_info.dart';
import 'package:stockfish_dart/src/model/search_limits.dart';
import 'package:stockfish_dart/src/options/stockfish_options.dart';
import 'package:stockfish_dart/src/session/engine_session.dart';
import 'package:stockfish_dart/src/transport/engine_transport.dart';

export 'package:stockfish_dart/src/model/position.dart' show Position, Side;
export 'package:stockfish_dart/src/model/score.dart'
    show CentipawnScore, MateScore;
export 'package:stockfish_dart/src/model/search_info.dart' show SearchInfo;
export 'package:stockfish_dart/src/model/search_limits.dart' show SearchLimits;
export 'package:stockfish_dart/src/model/uci_move.dart' show UciMove;
export 'package:stockfish_dart/src/options/stockfish_options.dart'
    show StockfishOptions, StrengthLimit;

/// Makes a line to an engine that runs in a worker of its own. Whoever starts
/// the coach in a browser sets this.
late Future<EnginePort> Function() openEngine;

Future<Stockfish> startEngine() async {
  final session = EngineSession(
    _PortTransport(),
    // Its program may still have to come over the network.
    handshakeTimeout: const Duration(seconds: 30),
  );
  await session.start();
  final engine = Stockfish._(session);
  // Phones have little memory to spare.
  await engine.setOptions(const StockfishOptions(hashMb: 32));
  return engine;
}

/// What the coach needs of the class of this name in `stockfish_dart`.
class Stockfish {
  Stockfish._(this._session);

  final EngineSession _session;

  Future<void> setOptions(StockfishOptions options) =>
      _session.enqueue(() async {
        for (final MapEntry(:key, :value) in options.toUciMap().entries) {
          if (_session.appliedOptions[key] == value) continue;
          await _session.applyOption(key, value);
        }
      });

  Future<SearchResult> bestMove(
    Position position, {
    required SearchLimits limits,
  }) => _session.search(position: position, limits: limits).result;

  Future<void> dispose() => _session.dispose();
}

/// Talks to the engine by messages, one for each line.
class _PortTransport extends EngineTransport {
  final _events = StreamController<TransportEvent>.broadcast();
  EnginePort? _port;

  @override
  Stream<TransportEvent> get events => _events.stream;

  @override
  String get description => 'the engine';

  @override
  Future<void> start() async {
    _port = await openEngine()
      ..onmessage = (_Event event) {
        final text = (event.data as JSString).toDart;
        for (final line in text.split('\n')) {
          _events.add(OutputLine(line.trimRight()));
        }
      }.toJS;
  }

  @override
  void send(String line) => _port?.postMessage(line.toJS);

  @override
  Future<void> stop({Duration timeout = const Duration(seconds: 5)}) async {
    // The engine's worker ends with this word.
    _port
      ?..postMessage('quit'.toJS)
      ..close();
    _port = null;
    _events.add(const ExitedEvent(0));
  }
}

/// A `MessagePort`.
extension type EnginePort._(JSObject _) implements JSObject {
  external set onmessage(JSFunction listener);
  external void postMessage(JSAny? message);
  external void close();
}

extension type _Event._(JSObject _) implements JSObject {
  external JSAny? get data;
}
