import 'dart:math';

import 'package:flutter/material.dart';
import 'package:mrchesscoach_client/mrchesscoach_client.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';

import '../game/chess_model.dart';
import '../game/game_controller.dart';
import '../rules/rules.dart';
import '../theme.dart';
import 'chess_board.dart';
import 'coach_avatar.dart';
import 'fx.dart';
import 'move_badge.dart';
import 'move_talk.dart';

export 'coach_avatar.dart';

/// The coach's expression for the state of a game.
CoachMood gameMood(GameController c) {
  if (c.isOver) {
    return switch (c.game.status) {
      GameStatus.playerWon => CoachMood.laughing,
      GameStatus.computerWon => CoachMood.happy,
      _ => CoachMood.neutral,
    };
  }
  final feedback = c.playerFeedback;
  if (c.pending == PendingAction.hint || c.pending == PendingAction.threat) {
    return CoachMood.thoughtful;
  }
  if (c.awaitingDecision && feedback != null) {
    return switch (feedback.classification) {
      MoveClass.blunder => CoachMood.wince,
      MoveClass.miss => CoachMood.surprised,
      _ => CoachMood.thoughtful,
    };
  }
  if (c.threat case final t?) {
    return t.hasThreat ? CoachMood.surprised : CoachMood.happy;
  }
  if (c.hint != null) return CoachMood.thoughtful;
  if (c.bestMoveArrow != null) return CoachMood.happy;
  if (c.thinking) return CoachMood.thoughtful;
  if (feedback == null) return CoachMood.happy;
  return switch (feedback.classification) {
    MoveClass.brilliant => CoachMood.surprised,
    MoveClass.great => CoachMood.proud,
    MoveClass.best || MoveClass.excellent => CoachMood.happy,
    MoveClass.good || MoveClass.book => CoachMood.neutral,
    _ => CoachMood.thoughtful,
  };
}

/// The colour the coach's halo and bubbles glow in.
Color gameAccent(GameController c) {
  if (c.awaitingDecision && c.playerFeedback != null) {
    return c.playerFeedback!.classification.color;
  }
  if (c.threat case final t?) {
    return t.hasThreat ? BoardArrow.threat : Palette.win;
  }
  if (c.hint != null) return BoardArrow.idea;
  if (c.bestMoveArrow != null) return BoardArrow.best;
  return c.playerFeedback?.classification.color ?? Palette.gold;
}

/// The coach's avatar and speech bubbles during a game.
class GameCoachChat extends StatelessWidget {
  const GameCoachChat({
    super.key,
    required this.controller,
    this.lessonTips = const [],
    this.sink = 0,
  });

  final GameController controller;
  final List<String> lessonTips;

  /// See [CoachChat.sink].
  final double sink;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return CoachChat(
      lines: _lines(c),
      mood: gameMood(c),
      accent: gameAccent(c),
      sink: sink,
      speaking:
          c.awaitingDecision ||
          c.hint != null ||
          c.threat != null ||
          c.isExplainingAny,
    );
  }

  List<CoachLine> _lines(GameController c) {
    final feedback = c.playerFeedback;

    if (c.awaitingDecision && feedback != null) {
      return [
        CoachLine(
          id: 'pause-${feedback.id}-${feedback.explanation != null}',
          accent: feedback.classification.color,
          child: _Verdict(controller: c, analysis: feedback),
        ),
      ];
    }

    final lines = <CoachLine>[];
    if (!c.coachOn && !c.isOver) {
      lines.add(
        const CoachLine(
          id: 'off',
          child: Text(
            'No help this time: just you and me. We\'ll go through the game '
            'together afterwards.',
          ),
        ),
      );
    } else if (feedback == null &&
        !c.isOver &&
        lessonTips.isEmpty &&
        c.verdicts.values.any((v) => v.byPlayer)) {
      // After a retry or a takeback: not the greeting again.
      if (c.bestMoveArrow == null) {
        lines.add(
          CoachLine(
            id: 'again-${c.sanMoves.length}',
            child: CoachText(
              'Your move again. Take a fresh look at the position.',
              style: BubbleText.body,
              typed: true,
            ),
          ),
        );
      }
    } else if (feedback == null && !c.isOver) {
      lines.add(
        CoachLine(
          id: 'intro',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CoachText(
                lessonTips.isNotEmpty
                    ? lessonTips.first
                    : 'Let\'s play! I\'ll grade your moves and stop you '
                          'before a blunder.',
                style: BubbleText.body,
                typed: true,
              ),
              for (final tip in lessonTips.skip(1))
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text('• $tip', style: BubbleText.small),
                ),
            ],
          ),
        ),
      );
    } else if (feedback != null && c.coachOn) {
      lines.add(
        CoachLine(
          id: 'move-${feedback.id}-${feedback.explanation != null}',
          accent: feedback.classification.color,
          child: _Verdict(controller: c, analysis: feedback),
        ),
      );
    }

    if (c.pending == PendingAction.hint || c.pending == PendingAction.threat) {
      lines.add(
        CoachLine(
          id: 'thinking-${c.pending}',
          child: CoachThinking(
            label: c.pending == PendingAction.hint
                ? 'Let me find you a hint'
                : 'Let me see what I\'m up to',
          ),
        ),
      );
    } else if (c.threat case final t?) {
      final color = t.hasThreat ? BoardArrow.threat : Palette.win;
      lines.add(
        CoachLine(
          id: 'threat-${t.san}-${t.text.hashCode}',
          accent: color,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Chip(
                label: t.hasThreat
                    ? 'My threat: ${t.san ?? 'check'}'
                    : 'No threat',
                color: color,
              ),
              const SizedBox(height: 6),
              CoachText(
                t.text,
                style: BubbleText.body,
                typed: true,
              ),
            ],
          ),
        ),
      );
    } else if (c.hint case final h?) {
      lines.add(
        CoachLine(
          id: 'hint-${h.level}',
          accent: BoardArrow.idea,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _Chip(label: 'Hint ${h.level} of 3', color: BoardArrow.idea),
                  const SizedBox(width: 8),
                  for (var i = 1; i <= 3; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.only(right: 3),
                      width: 14,
                      height: 4,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(2),
                        color: i <= h.level
                            ? BoardArrow.idea
                            : Palette.ink.withValues(alpha: 0.12),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              CoachText(
                h.text,
                style: BubbleText.body,
                typed: true,
              ),
            ],
          ),
        ),
      );
    } else if (c.bestMoveArrow != null) {
      lines.add(
        CoachLine(
          id: 'best-${c.bestMoveArrow}',
          accent: BoardArrow.best,
          child: Text(
            'The green arrow is what I would play. Go for it, or find another '
            'good move.',
            style: BubbleText.body,
          ),
        ),
      );
    }

    if (c.isOver) {
      final (text, accent) = switch (c.game.status) {
        GameStatus.playerWon => (
          'Well played! You got me this time.',
          Palette.win,
        ),
        GameStatus.computerWon => (
          'Good game! Shall we look at it together?',
          Palette.gold,
        ),
        GameStatus.draw => ('A draw. Well fought!', Palette.draw),
        _ => ('Let\'s play again soon.', Palette.gold),
      };
      lines.add(
        CoachLine(
          id: 'over-${c.game.status}',
          accent: accent,
          child: CoachText(
            text,
            style: BubbleText.body,
            typed: true,
          ),
        ),
      );
    }
    return lines;
  }
}

/// A verdict on the player's move, with the coach's explanation.
class _Verdict extends StatelessWidget {
  const _Verdict({
    required this.controller,
    required this.analysis,
  });

  final GameController controller;
  final MoveAnalysis analysis;

  @override
  Widget build(BuildContext context) {
    final a = analysis;
    final loading = controller.isExplaining(a);
    final small = MediaQuery.sizeOf(context).height < 700;
    // The words are about the position before the move, and what follows.
    final before = RulesPosition.fromFen(a.fenBefore);
    final boards = [
      before,
      if (Move.parse(a.uci) case final move?) before.play(move),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            MoveBadge(a.classification, size: 22),
            const SizedBox(width: 7),
            Flexible(
              child: Text(
                a.classification.label,
                style: Typo.body(
                  13.5,
                  color: Color.lerp(a.classification.color, Palette.ink, 0.3)!,
                  weight: FontWeight.w700,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 6),
            CoachText(a.san, boards: boards, style: BubbleText.move),
          ],
        ),
        const SizedBox(height: 5),
        // On a small phone the explanation says it all.
        if (a.headline != null && !(small && a.explanation != null))
          CoachText(a.headline!, boards: boards, style: BubbleText.headline)
        else if (!loading && a.explanation == null)
          CoachText(_quickLine(a), boards: boards, style: BubbleText.body),
        if (a.explanation != null) ...[
          const SizedBox(height: 4),
          CoachText(
            a.explanation!,
            boards: boards,
            style: BubbleText.body,
            typed: true,
          ),
        ],
        if (loading)
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: CoachThinking(label: 'Let me explain'),
          )
        else if (a.explanation == null)
          _WhyLink(onTap: () => controller.explain(a.ply)),
      ],
    );
  }

  static String _quickLine(MoveAnalysis a) => switch (a.classification) {
    MoveClass.brilliant => 'Wow. I did not see that coming!',
    MoveClass.great => 'The only good move, and you found it.',
    MoveClass.best => 'Exactly what I would have played.',
    MoveClass.excellent => 'Excellent. Everything under control.',
    MoveClass.good =>
      'A solid move.${a.bestSan != null && a.bestSan != a.san ? ' ${a.bestSan} was a touch stronger.' : ''}',
    MoveClass.book => 'Straight out of the opening books.',
    MoveClass.inaccuracy => 'A little imprecise.',
    MoveClass.mistake => 'Careful, that one lets me back in.',
    MoveClass.miss => 'You had a chance there!',
    MoveClass.blunder => 'Ouch. That gives a lot away.',
  };
}

class _WhyLink extends StatelessWidget {
  const _WhyLink({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Pressable(
        onTap: onTap,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              FluentIcons.question_circle_24_filled,
              size: 15,
              color: Palette.goldDeep,
            ),
            const SizedBox(width: 4),
            Text(
              'Why?',
              style: Typo.body(
                13,
                color: Palette.goldDeep,
                weight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// After a mistake: try again, see the best move, or play on. Replaces the
/// action bar while the game is paused.
class PauseBar extends StatelessWidget {
  const PauseBar({super.key, required this.controller, this.height = 62});

  final GameController controller;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final busy = c.pending != null;
    final button = min(height, 58.0);
    return SizedBox(
      height: height,
      child: Row(
        children: [
          Expanded(
            flex: 11,
            child: GameButton(
              label: 'Try again',
              height: button,
              busy: c.pending == PendingAction.retry,
              onPressed: busy ? null : () => c.retry(),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            flex: 11,
            child: GameButton(
              label: 'Show best',
              color: ButtonColor.dark,
              height: button,
              onPressed: busy ? null : () => c.retry(showBest: true),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            flex: 9,
            child: GameButton(
              label: 'Play on',
              color: ButtonColor.dark,
              height: button,
              busy: c.pending == PendingAction.playOn,
              onPressed: busy ? null : c.playOn,
            ),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        color: color.withValues(alpha: 0.15),
        border: Border.all(color: color.withValues(alpha: 0.7), width: 0.8),
      ),
      child: Text(
        label,
        style: Typo.label(
          color: Color.lerp(color, Palette.ink, 0.35)!,
          size: 10,
        ),
      ),
    );
  }
}
