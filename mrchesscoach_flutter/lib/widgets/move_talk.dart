import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../audio/sfx.dart';
import '../game/chess_model.dart';
import '../rules/rules.dart';
import 'chess_board.dart';

/// Links the coach's words to the board: a move in a [CoachText] below is
/// shown on the [ChessBoardView] below while the mouse is over it, or after a
/// tap until the next one.
class MoveTalk extends StatefulWidget {
  const MoveTalk({super.key, required this.boards, required this.child});

  /// The positions that the coach may be talking about, the likeliest first.
  final List<RulesPosition> boards;
  final Widget child;

  static MoveTalkState? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_MoveTalkScope>()?.state;

  /// The move to show on the board, which is rebuilt when it changes.
  static TalkedMove? shownOn(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<_MoveTalkScope>()
      ?.notifier
      ?.value;

  @override
  State<MoveTalk> createState() => MoveTalkState();
}

class MoveTalkState extends State<MoveTalk> {
  final _shown = ValueNotifier<TalkedMove?>(null);
  TalkedMove? _pinned;

  List<RulesPosition> get boards => widget.boards;

  void hover(TalkedMove move, bool over) =>
      _shown.value = over ? move : _pinned;

  /// Shows [move] until it is tapped again or the board changes.
  void tap(TalkedMove move) {
    _pinned = _pinned == move ? null : move;
    _shown.value = _pinned;
    if (_pinned != null) Sfx.instance.play('pick');
  }

  /// Shows [move], from a window that covers the board.
  void pin(TalkedMove move) => _shown.value = _pinned = move;

  void clear() => _shown.value = _pinned = null;

  @override
  void didUpdateWidget(MoveTalk old) {
    super.didUpdateWidget(old);
    String key(MoveTalk w) =>
        [for (final b in w.boards) b.board.placementKey].join();
    if (_shown.value != null && key(old) != key(widget)) {
      // The board below is being built right now.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) clear();
      });
    }
  }

  @override
  void dispose() {
    _shown.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      _MoveTalkScope(state: this, notifier: _shown, child: widget.child);
}

class _MoveTalkScope extends InheritedNotifier<ValueNotifier<TalkedMove?>> {
  const _MoveTalkScope({
    required this.state,
    required super.notifier,
    required super.child,
  });

  final MoveTalkState state;
}

/// A move or a square in the coach's words.
@immutable
class TalkedMove {
  const TalkedMove(this.start, this.end, this.to, {this.from, this.name = ''});

  /// Where it is in the text.
  final int start;
  final int end;

  final Square to;

  /// Null for a square, or if no piece could be found that makes the move.
  final Square? from;

  /// As written.
  final String name;

  /// Whether this is only a square and not a move.
  bool get isPlace => from == null && RegExp(r'^[a-h][1-8]$').hasMatch(name);

  bool get isMove => !isPlace;

  static const color = BoardArrow.idea;

  BoardArrow? get arrow =>
      from == null ? null : BoardArrow(from!, to, color: color);

  @override
  bool operator ==(Object other) =>
      other is TalkedMove &&
      other.start == start &&
      other.name == name &&
      other.from == from &&
      other.to == to;

  @override
  int get hashCode => Object.hash(start, name, from, to);
}

final _pattern = RegExp(
  '(?:O-O-O|O-O|0-0-0|0-0'
  '|[KQRBN][a-h]?[1-8]?x?[a-h][1-8]'
  '|[a-h]x[a-h][1-8](?:=?[QRBN])?'
  '|[a-h][1-8](?:=[QRBN])?)[+#]?',
);
final _wordly = RegExp('[A-Za-z0-9]');

/// After these a square is a place and not a pawn move.
final _place = RegExp(
  r'\b(?:on|at|to|from|of|via|into|onto|square|squares|the|around|towards?|'
  r'behind|against|weak|pawn|knight|bishop|rook|queen|king)\s$',
  caseSensitive: false,
);

/// After these it is what the one before it was.
final _also = RegExp(r'(?:\b(?:and|or)|,)\s$', caseSensitive: false);

/// Finds the moves and squares in [text]. Moves are looked up in [boards], and
/// in the line that the text itself tells, move after move.
List<TalkedMove> readMoves(String text, List<RulesPosition> boards) {
  final found = <TalkedMove>[];
  RulesPosition? line;
  for (final match in _pattern.allMatches(text)) {
    final before = text.substring(0, match.start);
    if (before.isNotEmpty && _wordly.hasMatch(before[before.length - 1]) ||
        match.end < text.length && _wordly.hasMatch(text[match.end])) {
      continue;
    }
    final san = match[0]!;
    final bare = san.replaceAll(RegExp(r'[+#=]'), '');
    final square = RegExp(r'^[a-h][1-8]$').hasMatch(bare);
    // "The f7-square", "the c3-d4 chain".
    final joined = before.endsWith('-') || text.startsWith('-', match.end);
    final asPlace =
        square &&
        san == bare &&
        (joined ||
            _place.hasMatch(before) ||
            _also.hasMatch(before) && (found.lastOrNull?.isPlace ?? false));
    Move? move;
    if (!asPlace) {
      final places = [?line, ...boards];
      for (final position in [
        ...places,
        for (final p in places) p.withTurn(p.turn.opposite),
      ]) {
        move = findMove(position, san);
        if (move != null) {
          line = position.play(move);
          break;
        }
      }
    }
    final target =
        move?.to ??
        Square.parse(
          RegExp('[a-h][1-8]').allMatches(bare).lastOrNull?[0] ?? '',
        );
    // Castling that nobody can do is nothing to show.
    if (target == null) continue;
    found.add(
      TalkedMove(match.start, match.end, target, from: move?.from, name: san),
    );
  }
  return found;
}

/// The move that is written as [san] in [position].
Move? findMove(RulesPosition position, String san) {
  final bare = san.replaceAll(RegExp(r'[+#=x]'), '').replaceAll('0', 'O');
  final pieces = position.board.pieces;
  if (bare.startsWith('O-O')) {
    final way = bare == 'O-O' ? 2 : -2;
    return position.moves
        .where(
          (m) =>
              pieces[m.from]!.role == Role.king &&
              m.to.file - m.from.file == way,
        )
        .firstOrNull;
  }
  final parts = RegExp(
    r'^([KQRBN]?)([a-h]?)([1-8]?)([a-h][1-8])([QRBN]?)$',
  ).firstMatch(bare);
  if (parts == null) return null;
  final role = parts[1]!.isEmpty ? Role.pawn : Role.fromLetter(parts[1]!);
  final to = Square.parse(parts[4]!)!;
  final promotion = parts[5]!.isEmpty ? null : Role.fromLetter(parts[5]!);
  return position.moves
      .where(
        (m) =>
            m.to == to &&
            pieces[m.from]!.role == role &&
            (parts[2]!.isEmpty || m.from.fileName == parts[2]) &&
            (parts[3]!.isEmpty || m.from.rankName == parts[3]) &&
            // A pawn that takes is always written with its file.
            (role != Role.pawn ||
                parts[2]!.isNotEmpty ||
                m.from.file == to.file) &&
            (promotion == null || m.promotion == promotion),
      )
      .firstOrNull;
}

/// What the coach says. Moves in it are marked, and shown on the board below
/// the same [MoveTalk] when they are tapped or under the mouse.
class CoachText extends StatelessWidget {
  const CoachText(
    this.text, {
    super.key,
    required this.style,
    this.typed = false,
    this.live = true,
    this.boards,
    this.talk,
    this.onShown,
  });

  final String text;
  final TextStyle style;

  /// Whether it appears as if it were being typed.
  final bool typed;

  /// Whether the moves can be shown. Without a board to see they are only
  /// marked.
  final bool live;

  /// The positions these words are about, if not those of the [MoveTalk].
  final List<RulesPosition>? boards;

  /// For a window on top of the board, which has no [MoveTalk] above it.
  final MoveTalkState? talk;

  /// Called after a tap on a move.
  final VoidCallback? onShown;

  @override
  Widget build(BuildContext context) {
    final talk = live ? this.talk ?? MoveTalk.maybeOf(context) : null;
    final moves = readMoves(text, boards ?? talk?.boards ?? const []);
    if (!typed) return _upTo(text.length, moves, talk);
    return TweenAnimationBuilder<int>(
      key: ValueKey(text),
      tween: IntTween(begin: 0, end: text.length),
      duration: Duration(milliseconds: min(1500, 200 + text.length * 13)),
      builder: (context, n, _) => _upTo(n, moves, talk),
    );
  }

  /// The first [n] letters. The rest is there but cannot be seen, so that
  /// nothing jumps.
  Widget _upTo(int n, List<TalkedMove> moves, MoveTalkState? talk) {
    const hidden = TextStyle(color: Colors.transparent);
    final spans = <InlineSpan>[];
    void words(int from, int to) {
      final middle = n.clamp(from, to);
      if (middle > from)
        spans.add(TextSpan(text: text.substring(from, middle)));
      if (to > middle) {
        spans.add(TextSpan(text: text.substring(middle, to), style: hidden));
      }
    }

    var at = 0;
    for (final move in moves) {
      words(at, move.start);
      // A full stop stays with its move, not alone on the next line.
      at = move.end;
      while (at < text.length && ',.;:!?)'.contains(text[at])) {
        at++;
      }
      final after = text.substring(move.end, at);
      spans.add(
        WidgetSpan(
          alignment: PlaceholderAlignment.baseline,
          baseline: TextBaseline.alphabetic,
          child: Visibility.maintain(
            visible: n >= move.end,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                _MoveChip(move, style: style, talk: talk, onShown: onShown),
                if (after.isNotEmpty) Text(after, style: style),
              ],
            ),
          ),
        ),
      );
    }
    words(at, text.length);
    return Text.rich(TextSpan(children: spans), style: style);
  }
}

class _MoveChip extends StatelessWidget {
  const _MoveChip(
    this.move, {
    required this.style,
    required this.talk,
    required this.onShown,
  });

  final TalkedMove move;
  final TextStyle style;
  final MoveTalkState? talk;
  final VoidCallback? onShown;

  static const _ink = Color(0xFF23527F);

  @override
  Widget build(BuildContext context) {
    final talk = this.talk;
    if (talk == null) return _chip(false);
    return Semantics(
      button: true,
      label: move.isMove ? 'Show ${move.name}' : 'Show the square ${move.name}',
      excludeSemantics: true,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => talk.hover(move, true),
        onExit: (_) => talk.hover(move, false),
        child: RawGestureDetector(
          behavior: HitTestBehavior.opaque,
          gestures: {
            // Bubbles can be tapped, too; this one comes first.
            TapGestureRecognizer:
                GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
                  TapGestureRecognizer.new,
                  (tap) => tap.onTap = () {
                    onShown == null ? talk.tap(move) : talk.pin(move);
                    onShown?.call();
                  },
                ),
          },
          child: ValueListenableBuilder(
            valueListenable: talk._shown,
            builder: (context, shown, _) => _chip(shown == move),
          ),
        ),
      ),
    );
  }

  Widget _chip(bool lit) {
    final words = Text(
      move.name,
      style: style.copyWith(
        color: lit ? Colors.white : _ink,
        fontWeight: move.isMove ? FontWeight.w700 : FontWeight.w600,
        height: 1.15,
      ),
    );
    // A square is less than a move: only a line below it.
    final back = lit
        ? const Color(0xFF3F7DB8)
        : move.isMove
        ? TalkedMove.color.withValues(alpha: 0.26)
        : Colors.transparent;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 140),
      padding: EdgeInsets.symmetric(horizontal: move.isMove ? 5 : 1),
      margin: EdgeInsets.symmetric(
        horizontal: move.isMove ? 1 : 0,
        vertical: 1,
      ),
      decoration: BoxDecoration(
        color: back,
        borderRadius: BorderRadius.circular(move.isMove ? 5 : 2),
        border: Border(
          bottom: BorderSide(
            color: TalkedMove.color.withValues(alpha: lit ? 1 : 0.8),
            width: 1.4,
          ),
        ),
      ),
      child: words,
    );
  }
}
