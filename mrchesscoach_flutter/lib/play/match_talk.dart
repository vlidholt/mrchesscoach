import 'dart:async';

import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:mrchesscoach_client/mrchesscoach_client.dart';

import '../client.dart';
import '../screens/game_screen.dart' show ConfirmDialog;
import '../theme.dart';
import '../widgets/art.dart';
import '../widgets/lettering.dart';
import '../widgets/motion.dart';
import 'match_controller.dart';

/// What was said, ready-made words, and a text field between friends.
class TalkPanel extends StatefulWidget {
  const TalkPanel({
    super.key,
    required this.controller,
    this.onPaper = false,
    this.onSaid,
  });

  final MatchController controller;
  final bool onPaper;
  final VoidCallback? onSaid;

  @override
  State<TalkPanel> createState() => _TalkPanelState();
}

class _TalkPanelState extends State<TalkPanel> {
  final _text = TextEditingController();
  final _scroll = ScrollController();

  @override
  void dispose() {
    _text.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _send() {
    final text = _text.text.trim();
    if (text.isEmpty) return;
    _text.clear();
    unawaited(widget.controller.chat(text));
    widget.onSaid?.call();
  }

  Future<void> _report() async {
    final match = widget.controller.match;
    final name = match.opponent?.name ?? 'this player';
    final messenger = ScaffoldMessenger.of(context);
    final sure = await showDialog<bool>(
      context: context,
      barrierColor: Palette.veil,
      builder: (_) => ConfirmDialog(
        title: 'Report $name?',
        body: 'We look at what was said. You will not meet $name again.',
        confirm: 'Report',
        keep: 'Cancel',
      ),
    );
    if (sure != true) return;
    try {
      await client.play.report(match.id, 'Reported from the game');
      messenger.showSnackBar(
        const SnackBar(content: Text('Thank you. We will look at it.')),
      );
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(messageOf(error))));
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.controller,
    builder: (context, _) {
      final match = widget.controller.match;
      final messages = widget.controller.messages;
      final ready = match.opponent != null;
      return Column(
        children: [
          Expanded(
            child: messages.isEmpty
                ? Center(
                    child: Text(
                      ready ? 'Say hello' : '',
                      style: Typo.body(
                        15,
                        color: widget.onPaper
                            ? Palette.inkMuted
                            : Palette.muted,
                      ),
                    ),
                  )
                : ListView.builder(
                    controller: _scroll,
                    reverse: true,
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    itemCount: messages.length,
                    itemBuilder: (context, i) =>
                        _Line(messages[messages.length - 1 - i]),
                  ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            alignment: WrapAlignment.center,
            children: [
              for (final MapEntry(:key, value: words) in reactions.entries)
                PressButton(
                  label: words,
                  onPressed: ready
                      ? () {
                          unawaited(widget.controller.react(key));
                          widget.onSaid?.call();
                        }
                      : null,
                  builder: (context, pressed) => SizedBox(
                    width: 26 + words.length * 7.6,
                    height: 34,
                    child: Plate('ui/pill', child: Label(words, size: 15)),
                  ),
                ),
            ],
          ),
          if (match.chatAllowed) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Theme(
                    data: paperTheme(context),
                    child: TextField(
                      controller: _text,
                      maxLength: 300,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      style: Typo.body(15, color: Palette.ink),
                      decoration: const InputDecoration(
                        hintText: 'Write something',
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
                  size: 44,
                  onPressed: _send,
                ),
              ],
            ),
          ],
          if (messages.any((m) => m.mine != true && m.text != null))
            TextButton(
              onPressed: _report,
              child: Text(
                'Report',
                style: Typo.body(
                  13,
                  color: widget.onPaper ? Palette.inkMuted : Palette.muted,
                ).copyWith(decoration: TextDecoration.underline),
              ),
            ),
        ],
      );
    },
  );
}

String wordsOf(MatchMessage message) =>
    message.text ?? reactions[message.reaction] ?? '';

class _Line extends StatelessWidget {
  const _Line(this.message);

  final MatchMessage message;

  @override
  Widget build(BuildContext context) {
    final mine = message.mine == true;
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Padding(
        padding: EdgeInsets.fromLTRB(mine ? 40 : 0, 3, mine ? 0 : 40, 3),
        child: Bubble(text: wordsOf(message), mine: mine),
      ),
    );
  }
}

/// Ivory for the other player, gold for one's own words.
class Bubble extends StatelessWidget {
  const Bubble({super.key, required this.text, required this.mine});

  final String text;
  final bool mine;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: mine
            ? const [Color(0xFFF6DFA6), Color(0xFFE3BF77)]
            : const [Palette.paper, Palette.paperShade],
      ),
      borderRadius: BorderRadius.only(
        topLeft: const Radius.circular(12),
        topRight: const Radius.circular(12),
        bottomLeft: Radius.circular(mine ? 12 : 3),
        bottomRight: Radius.circular(mine ? 3 : 12),
      ),
      border: Border.all(color: Palette.goldDeep, width: 1.2),
      boxShadow: const [
        BoxShadow(
          color: Color(0x66000000),
          blurRadius: 8,
          offset: Offset(0, 3),
        ),
      ],
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      child: Text(text, style: Typo.body(14.5, color: Palette.ink)),
    ),
  );
}

/// Shows the latest words for a few seconds.
class SaidBubble extends StatefulWidget {
  const SaidBubble({super.key, required this.said, required this.size});

  final Stream<MatchMessage> said;
  final double size;

  @override
  State<SaidBubble> createState() => _SaidBubbleState();
}

class _SaidBubbleState extends State<SaidBubble> {
  StreamSubscription<MatchMessage>? _subscription;
  Timer? _timer;
  MatchMessage? _message;

  @override
  void initState() {
    super.initState();
    _subscription = widget.said.listen((message) {
      if (!mounted) return;
      setState(() => _message = message);
      _timer?.cancel();
      _timer = Timer(
        Duration(milliseconds: 3200 + wordsOf(message).length * 45),
        () {
          if (mounted) setState(() => _message = null);
        },
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    unawaited(_subscription?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      child: _message == null
          ? const SizedBox.shrink()
          : PopIn(
              key: ValueKey(_message!.id),
              from: 0.5,
              duration: const Duration(milliseconds: 450),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 260),
                child: Bubble(
                  text: wordsOf(_message!),
                  mine: _message!.mine == true,
                ),
              ),
            ),
    ),
  );
}

/// [TalkPanel] on phones.
class TalkDialog extends StatelessWidget {
  const TalkDialog({super.key, required this.controller});

  final MatchController controller;

  @override
  Widget build(BuildContext context) {
    final room =
        MediaQuery.sizeOf(context).height -
        MediaQuery.viewInsetsOf(context).bottom;
    return PaperDialog(
      title: controller.match.opponent?.name ?? 'Your friend',
      child: SizedBox(
        height: (room - 190).clamp(210.0, 420.0),
        child: TalkPanel(
          controller: controller,
          onPaper: true,
          onSaid: () => Navigator.of(context).pop(),
        ),
      ),
    );
  }
}
