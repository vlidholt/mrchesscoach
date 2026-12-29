import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:mrchesscoach_client/mrchesscoach_client.dart';
import 'package:mrchesscoach_shared/mrchesscoach_shared.dart';

import '../audio/sfx.dart';
import '../client.dart';
import '../game/chess_model.dart';
import '../theme.dart' show messageOf;

/// The words of the reactions, by their key.
const reactions = {
  'hello': 'Hello',
  'goodLuck': 'Good luck',
  'niceMove': 'Nice move',
  'wow': 'Wow',
  'oops': 'Oops',
  'thinking': 'Let me think',
  'goodGame': 'Good game',
  'thanks': 'Thank you',
};

/// How long the players have, in a few words.
extension TempoWords on Tempo {
  String get label => switch (this) {
    Tempo.blitz => '3 min',
    Tempo.rapid => '10 min',
    Tempo.classical => '30 min',
    Tempo.relaxed => '3 days',
  };

  String get explained => switch (this) {
    Tempo.blitz => '3 minutes each',
    Tempo.rapid => '10 minutes each',
    Tempo.classical => '30 minutes each',
    Tempo.relaxed => '3 days for every move',
  };
}

/// One game against another player, as the server tells it. Own moves are
/// shown at once.
class MatchController extends ChangeNotifier {
  MatchController(this._match) : _at = DateTime.now() {
    _listen();
    _tick = Timer.periodic(const Duration(milliseconds: 200), (_) => _count());
  }

  MatchView _match;
  MatchView get match => _match;

  /// When [match] came in; the clocks run on from there.
  DateTime _at;

  final messages = <MatchMessage>[];

  /// Fires for each new message, but not for those from before.
  final said = StreamController<MatchMessage>.broadcast();

  /// The clocks, in milliseconds, updated a few times a second.
  final clocks = ValueNotifier<({int white, int black})>((white: 0, black: 0));

  /// Why the last action did not work, for a short note.
  final trouble = ValueNotifier<String?>(null);

  StreamSubscription<MatchEvent>? _events;
  late final Timer _tick;
  bool _closed = false;
  bool _caughtUp = false;

  /// An own move that the server has not confirmed yet.
  Move? _pending;
  String? _pendingSan;

  /// False while there is no connection.
  bool connected = true;

  bool get isOver =>
      _match.status != MatchStatus.active &&
      _match.status != MatchStatus.waiting;
  bool get isWaiting => _match.status == MatchStatus.waiting;
  Side get mySide =>
      _match.myColor == PlayerColor.black ? Side.black : Side.white;

  /// Whether the player won, or null without a winner.
  bool? get won => switch (_match.status) {
    MatchStatus.whiteWon => mySide == Side.white,
    MatchStatus.blackWon => mySide == Side.black,
    _ => null,
  };

  late BoardState _position = BoardState.fromFen(_match.fen);
  BoardState get position =>
      _pending == null ? _position : _position.play(_pending!);

  Move? get lastMove =>
      _pending ?? (_match.moves.isEmpty ? null : Move.parse(_match.moves.last));

  List<String> get sanMoves => [..._match.sanMoves, ?_pendingSan];

  bool get isCheck => sanMoves.lastOrNull?.contains(RegExp('[+#]')) ?? false;
  bool get isMate => sanMoves.lastOrNull?.endsWith('#') ?? false;
  bool get myTurn => _pending == null && _match.legalMoves.isNotEmpty;

  Map<Square, Set<Square>> get legalMoves {
    if (!myTurn) return const {};
    final result = <Square, Set<Square>>{};
    for (final uci in _match.legalMoves.keys) {
      if (Move.parse(uci) case final move?) {
        (result[move.from] ??= {}).add(move.to);
      }
    }
    return result;
  }

  BoardState positionAt(int ply) {
    var position = BoardState.initial;
    for (final uci in _match.moves.take(ply + 1)) {
      position = position.play(Move.parse(uci)!);
    }
    return position;
  }

  // ------------------------------------------------------------------ Watching

  void _listen() {
    _events?.cancel();
    _events = client.play
        .watch(_match.id)
        .listen(
          (event) {
            if (_closed) return;
            if (!connected) {
              connected = true;
              notifyListeners();
            }
            if (event.match case final match?) _set(match);
            if (event.message case final message?) _hear(message);
            _caughtUp = true;
          },
          onError: (Object _) => _lost(),
          onDone: _lost,
          cancelOnError: true,
        );
  }

  void _lost() {
    if (_closed) return;
    connected = false;
    notifyListeners();
    Timer(const Duration(seconds: 2), () {
      if (!_closed) _listen();
    });
  }

  void _hear(MatchMessage message) {
    if (messages.any((m) => m.id == message.id)) return;
    messages.add(message);
    // The first round brings what was said before.
    final fresh =
        DateTime.now().toUtc().difference(message.createdAt.toUtc()).abs() <
        const Duration(seconds: 15);
    if (fresh) {
      if (message.mine != true) Sfx.instance.play('popup');
      said.add(message);
    }
    notifyListeners();
  }

  /// Whether the opponent has just turned down a draw.
  bool drawDeclined = false;
  Timer? _declined;

  void _sayDeclined() {
    drawDeclined = true;
    _declined?.cancel();
    _declined = Timer(const Duration(seconds: 4), () {
      drawDeclined = false;
      notifyListeners();
    });
  }

  void _set(MatchView next) {
    // An answer that overtook a newer one.
    if (next.updatedAt.isBefore(_match.updatedAt)) return;
    final before = _match;
    _match = next;
    _at = DateTime.now();
    _position = BoardState.fromFen(next.fen);
    if (next.moves.length > before.moves.length ||
        next.status != before.status) {
      _pending = null;
      _pendingSan = null;
    }
    if (before.status == MatchStatus.waiting &&
        next.status == MatchStatus.active &&
        _caughtUp) {
      Sfx.instance.play('chest');
    }
    if (before.drawOfferedByMe &&
        !next.drawOfferedByMe &&
        next.status == MatchStatus.active &&
        next.moves.length == before.moves.length) {
      _sayDeclined();
    }
    _count();
    notifyListeners();
  }

  void _count() {
    final match = _match;
    var white = match.whiteMs, black = match.blackMs;
    if (match.status == MatchStatus.active && match.clockRunning) {
      final gone = DateTime.now().difference(_at).inMilliseconds;
      if (_position.turn == Side.white && _pending == null) {
        white -= gone;
      } else if (_position.turn == Side.black && _pending == null) {
        black -= gone;
      }
    }
    clocks.value = (
      white: white < 0 ? 0 : white,
      black: black < 0 ? 0 : black,
    );
  }

  // -------------------------------------------------------------------- Acting

  Future<void> play(Move move) async {
    if (!myTurn) return;
    final san = _match.legalMoves[move.uci];
    if (san == null) return;
    _pending = move;
    _pendingSan = san;
    notifyListeners();
    await _act(() => client.play.move(_match.id, move.uci));
    if (_pending != null && !_closed) {
      _pending = null;
      _pendingSan = null;
      notifyListeners();
    }
  }

  Future<void> resign() => _act(() => client.play.resign(_match.id));
  Future<void> offerDraw() => _act(() => client.play.draw(_match.id, true));
  Future<void> declineDraw() => _act(() => client.play.draw(_match.id, false));
  Future<void> rematch() => _act(() => client.play.rematch(_match.id));

  Future<void> _act(Future<MatchView> Function() action) async {
    try {
      final match = await action();
      if (!_closed) _set(match);
    } catch (error) {
      if (!_closed) _tell(error);
    }
  }

  Future<void> react(String key) => _say(client.play.react(_match.id, key));
  Future<void> chat(String text) => _say(client.play.chat(_match.id, text));

  Future<void> _say(Future<MatchMessage> sending) async {
    try {
      final message = await sending;
      if (!_closed) _hear(message);
    } catch (error) {
      if (!_closed) _tell(error);
    }
  }

  void _tell(Object error) {
    trouble.value = null;
    trouble.value = messageOf(error);
  }

  @override
  void dispose() {
    _declined?.cancel();
    _closed = true;
    _tick.cancel();
    unawaited(_events?.cancel());
    unawaited(said.close());
    clocks.dispose();
    trouble.dispose();
    super.dispose();
  }
}
