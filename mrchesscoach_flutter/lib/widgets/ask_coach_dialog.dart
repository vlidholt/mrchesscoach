import 'dart:math';

import 'package:flutter/material.dart';
import 'package:mrchesscoach_client/mrchesscoach_client.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';

import '../client.dart';
import '../theme.dart';
import 'surface.dart';
import 'coach_panel.dart';
import 'lettering.dart';
import 'move_talk.dart';

/// Conversations with the coach, kept per position source (e.g. a game) for
/// as long as the app runs.
final _conversations = <String, List<CoachChatTurn>>{};

/// Opens the "Ask the coach" dialog for the position [fen].
Future<void> showAskCoach(
  BuildContext context, {
  required String conversationKey,
  required String fen,
  MoveTalkState? talk,
  List<String> recentSan = const [],
  PlayerColor? studentColor,
  List<String> suggestions = const [
    'What is my plan here?',
    'Is my king safe?',
    'What is my opponent up to?',
    'Which piece should I improve?',
  ],
}) => showDialog<void>(
  context: context,
  barrierColor: Palette.veil,
  builder: (context) => _AskCoachDialog(
    conversation: _conversations.putIfAbsent(conversationKey, () => []),
    fen: fen,
    talk: talk,
    recentSan: recentSan,
    studentColor: studentColor,
    suggestions: suggestions,
  ),
);

class _AskCoachDialog extends StatefulWidget {
  const _AskCoachDialog({
    required this.conversation,
    required this.fen,
    required this.talk,
    required this.recentSan,
    required this.studentColor,
    required this.suggestions,
  });

  final List<CoachChatTurn> conversation;
  final String fen;

  /// Shows the moves that are tapped on the board below this window.
  final MoveTalkState? talk;
  final List<String> recentSan;
  final PlayerColor? studentColor;
  final List<String> suggestions;

  @override
  State<_AskCoachDialog> createState() => _AskCoachDialogState();
}

class _AskCoachDialogState extends State<_AskCoachDialog> {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  bool _waiting = false;

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _send(String question) async {
    final q = question.trim();
    if (q.isEmpty || _waiting) return;
    final history = List<CoachChatTurn>.of(widget.conversation);
    setState(() {
      widget.conversation.add(CoachChatTurn(fromCoach: false, text: q));
      _waiting = true;
      _input.clear();
    });
    _scrollToEnd();
    String answer;
    try {
      answer = await client.coach.ask(
        widget.fen,
        widget.recentSan,
        q,
        history,
        widget.studentColor,
      );
    } on ChessGameException catch (e) {
      answer = e.message;
    } catch (_) {
      answer = 'I lost my connection for a moment. Ask me again?';
    }
    if (!mounted) return;
    setState(() {
      widget.conversation.add(CoachChatTurn(fromCoach: true, text: answer));
      _waiting = false;
    });
    _scrollToEnd();
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final turns = widget.conversation;
    final size = MediaQuery.sizeOf(context);
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.all(12),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 520,
          maxHeight: min(size.height * 0.9, 720),
        ),
        child: CoachSpeaks(
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Panel(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        CoachAvatar(
                          size: size.height < 480 ? 48 : 84,
                          lively: true,
                          mood: _waiting
                              ? CoachMood.thoughtful
                              : CoachMood.neutral,
                          says: turns.length,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text('Ask me anything', style: Typo.title(25)),
                        ),
                        const SizedBox(width: 34),
                      ],
                    ),
                    Flexible(
                      child: ListView(
                        controller: _scroll,
                        shrinkWrap: true,
                        padding: const EdgeInsets.fromLTRB(6, 14, 6, 8),
                        children: [
                          for (final t in turns)
                            _ChatBubble(
                              turn: t,
                              fen: widget.fen,
                              talk: widget.talk,
                            ),
                          if (_waiting)
                            const Padding(
                              padding: EdgeInsets.only(top: 4, bottom: 8),
                              child: CoachThinking(label: 'Let me look'),
                            ),
                        ],
                      ),
                    ),
                    for (var i = 0; i < widget.suggestions.length; i += 2)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Row(
                          children: [
                            for (final (k, s)
                                in widget.suggestions
                                    .skip(i)
                                    .take(2)
                                    .indexed) ...[
                              if (k > 0) const SizedBox(width: 6),
                              Expanded(
                                child: PressButton(
                                  label: s,
                                  onPressed: _waiting ? null : () => _send(s),
                                  builder: (context, pressed) => SizedBox(
                                    height: 42,
                                    child: Surface(
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Label(
                                          s,
                                          size: 15.5,
                                          color: Palette.parchment,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Theme(
                            data: paperTheme(context),
                            child: TextField(
                              controller: _input,
                              autofocus: true,
                              minLines: 1,
                              maxLines: 3,
                              maxLength: 300,
                              textInputAction: TextInputAction.send,
                              onSubmitted: _send,
                              style: Typo.body(16, color: Palette.ink),
                              decoration: const InputDecoration(
                                hintText: 'Your question',
                                counterText: '',
                                isDense: true,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        RoundButton(
                          label: 'Send',
                          icon: FluentIcons.send_24_filled,
                          size: 46,
                          onPressed: _waiting ? null : () => _send(_input.text),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Positioned(top: 8, right: 8, child: CloseStone()),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  const _ChatBubble({
    required this.turn,
    required this.fen,
    required this.talk,
  });

  final CoachChatTurn turn;
  final String fen;
  final MoveTalkState? talk;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(
      bottom: 10,
      left: turn.fromCoach ? 0 : 60,
      right: turn.fromCoach ? 30 : 0,
    ),
    child: turn.fromCoach
        ? CoachBubble(
            child: CoachText(
              turn.text,
              style: BubbleText.body,
              typed: true,
              boards: [.fromFen(fen)],
              talk: talk,
              onShown: () => Navigator.of(context).pop(),
            ),
          )
        : Align(
            alignment: Alignment.centerRight,
            child: Container(
              padding: const EdgeInsets.fromLTRB(14, 9, 14, 10),
              decoration: BoxDecoration(
                color: const Color(0xFF6B4132),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Palette.goldDeep),
              ),
              child: Text(
                turn.text,
                style: Typo.body(15, color: Palette.paper),
              ),
            ),
          ),
  );
}
