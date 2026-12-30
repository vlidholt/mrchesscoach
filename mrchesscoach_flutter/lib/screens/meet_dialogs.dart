import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:mrchesscoach_client/mrchesscoach_client.dart';

import '../audio/sfx.dart';
import '../account.dart';
import '../client.dart';
import '../play/invites.dart';
import '../play/match_controller.dart';
import '../play/match_screen.dart';
import '../theme.dart';
import '../widgets/surface.dart';
import '../widgets/art.dart';
import '../widgets/fx.dart';
import '../widgets/lettering.dart';
import '../widgets/opposite.dart';
import 'sign_in_dialog.dart';

/// How a quick match ended before it began, if it did.
enum QuickMatchEnd { played, coach, friend }

Future<void> openMatch(BuildContext context, MatchView match) =>
    BoardFlight.ready && !MediaQuery.disableAnimationsOf(context)
    ? Navigator.of(
        context,
      ).push(TableRoute<void>(builder: (_) => MatchScreen(match: match)))
    : pushFx<void>(context, (_) => MatchScreen(match: match));

/// Invites a friend and waits with them, or takes up an invitation by its
/// code. Returns false if the player changed their mind.
Future<bool> playFriend(BuildContext context) async {
  if (!await readyToMeet(context) || !context.mounted) return false;
  final match = await showDialog<MatchView>(
    context: context,
    barrierColor: Palette.veil,
    builder: (_) => const _FriendDialog(),
  );
  if (match == null || !context.mounted) return false;
  await openMatch(context, match);
  return true;
}

/// Finds an opponent of about the same strength.
Future<QuickMatchEnd?> quickMatch(BuildContext context) async {
  if (!await readyToMeet(context) || !context.mounted) return null;
  final result = await showDialog<Object>(
    context: context,
    barrierColor: Palette.veil,
    barrierDismissible: false,
    builder: (_) => const _QuickMatchDialog(),
  );
  if (result is QuickMatchEnd) return result;
  if (result is! int || !context.mounted) return null;
  try {
    final home = await client.play.home();
    final match = home.running.firstWhere((m) => m.id == result);
    if (!context.mounted) return null;
    await openMatch(context, match);
    return QuickMatchEnd.played;
  } catch (error) {
    if (context.mounted) _tell(context, error);
    return null;
  }
}

/// Asks whether to take up the invitation [code], and starts the game.
Future<void> takeInvite(BuildContext context, String code) async {
  final InviteInfo? info;
  MatchView? mine;
  try {
    info = await client.play.inviteInfo(code);
    if (info != null && Account.instance.canMeet) {
      // One's own invitation, or a game one is in already.
      if (info.taken) {
        try {
          mine = await client.play.acceptInvite(code);
        } on ChessGameException {
          // Somebody else was faster.
        }
      } else {
        final home = await client.play.home();
        mine = home.running
            .where((m) => m.inviteCode?.toUpperCase() == code)
            .firstOrNull;
      }
    }
  } catch (error) {
    if (context.mounted) _tell(context, error);
    return;
  }
  if (!context.mounted) return;
  if (mine != null) return openMatch(context, mine);
  if (info == null || info.taken) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          info == null
              ? 'I do not know this invitation.'
              : 'This game has already begun.',
        ),
      ),
    );
    return;
  }
  final match = await showDialog<MatchView>(
    context: context,
    barrierColor: Palette.veil,
    builder: (_) => _InviteDialog(info: info!, code: code),
  );
  if (match != null && context.mounted) await openMatch(context, match);
}

void _tell(BuildContext context, Object error) => ScaffoldMessenger.of(
  context,
).showSnackBar(SnackBar(content: Text(messageOf(error))));

/// The four paces as stones.
class TempoPicker extends StatelessWidget {
  const TempoPicker({super.key, required this.tempo, required this.onChanged});

  final Tempo tempo;
  final ValueChanged<Tempo> onChanged;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Row(
        children: [
          for (final item in Tempo.values) ...[
            if (item.index > 0) const SizedBox(width: 6),
            Expanded(
              child: PressButton(
                label: item.explained,
                selected: item == tempo,
                onPressed: () => onChanged(item),
                builder: (context, pressed) => SizedBox(
                  height: 74,
                  child: Surface(
                    chosen: item == tempo,

                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Label(
                          item.label.split(' ').first,
                          size: 27,
                          weight: FontWeight.w700,
                        ),
                        const SizedBox(height: 7),
                        Label(
                          item.label.split(' ').last,
                          size: 14,
                          color: Palette.inkMuted,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
      const SizedBox(height: 8),
      Text(tempo.explained, style: Typo.body(14, color: Palette.inkMuted)),
    ],
  );
}

class _FriendDialog extends StatefulWidget {
  const _FriendDialog();

  @override
  State<_FriendDialog> createState() => _FriendDialogState();
}

class _FriendDialogState extends State<_FriendDialog> {
  static Tempo _tempo = Tempo.rapid;
  static bool _rated = false;

  final _code = TextEditingController();
  bool _busy = false;
  bool _hasCode = false;
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _run(Future<MatchView> Function() start) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final match = await start();
      // Closed in the meantime: the game is among the running ones.
      if (mounted) PaperDialog.close(context, match);
    } catch (error) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = messageOf(error);
        });
      }
    }
  }

  Future<MatchView> _join() async {
    if (_entered.isEmpty) {
      throw ChessGameException(message: 'Enter the code of your friend.');
    }
    final match = await client.play.acceptInvite(_entered);
    // Nobody has taken it up, so it is their own.
    if (match.status == MatchStatus.waiting) {
      throw ChessGameException(
        message: 'This is your own invitation. Send it to a friend.',
      );
    }
    return match;
  }

  /// The code itself, or the last part of a pasted link.
  String get _entered =>
      _code.text.trim().split('/').last.replaceAll(' ', '').toUpperCase();

  @override
  Widget build(BuildContext context) => PaperDialog(
    title: _hasCode ? 'Your invitation' : 'Play a friend',
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_hasCode)
          Theme(
            data: paperTheme(context),
            child: TextField(
              controller: _code,
              autofocus: true,
              textAlign: TextAlign.center,
              style: Typo.plain(22, color: Palette.ink),
              autocorrect: false,
              enableSuggestions: false,
              textCapitalization: TextCapitalization.characters,
              textInputAction: TextInputAction.go,
              onSubmitted: (_) => _run(_join),
              decoration: const InputDecoration(hintText: 'Code or link'),
            ),
          )
        else ...[
          TempoPicker(
            tempo: _tempo,
            onChanged: (tempo) => setState(() => _tempo = tempo),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Counts for your rating',
                  style: Typo.plain(18, color: Palette.ink),
                ),
              ),
              OnOff(
                label: 'Counts for your rating',
                value: _rated,
                onChanged: (on) => setState(() => _rated = on),
              ),
            ],
          ),
        ],
        if (_error case final error?) ...[
          const SizedBox(height: 10),
          Text(
            error,
            textAlign: TextAlign.center,
            style: Typo.body(14, color: const Color(0xFFB23A2C)),
          ),
        ],
        const SizedBox(height: 16),
        GameButton.play(
          label: _hasCode ? 'Join' : 'Invite',
          width: 230,
          height: 66,
          busy: _busy,
          onPressed: () => _run(
            _hasCode ? _join : () => client.play.invite(_tempo, _rated, null),
          ),
        ),
        const SizedBox(height: 4),
        TextButton(
          onPressed: _busy
              ? null
              : () => setState(() {
                  _hasCode = !_hasCode;
                  _error = null;
                }),
          child: Text(
            _hasCode ? 'Invite someone' : 'I have a code',
            style: Typo.body(
              14,
              color: Palette.inkMuted,
            ).copyWith(decoration: TextDecoration.underline),
          ),
        ),
      ],
    ),
  );
}

class _QuickMatchDialog extends StatefulWidget {
  const _QuickMatchDialog();

  @override
  State<_QuickMatchDialog> createState() => _QuickMatchDialogState();
}

class _QuickMatchDialogState extends State<_QuickMatchDialog> {
  static Tempo _tempo = Tempo.rapid;

  /// After this long, the coach offers himself.
  static const _patience = Duration(seconds: 30);

  bool _seeking = false;
  bool _long = false;
  bool _found = false;
  String? _error;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    if (_seeking && !_found) unawaited(_cancel());
    super.dispose();
  }

  static Future<void> _cancel() async {
    try {
      await client.play.cancelSeek();
    } catch (_) {
      // The search ends by itself when nobody asks any more.
    }
  }

  Future<void> _seek() async {
    setState(() {
      _seeking = true;
      _long = false;
      _error = null;
    });
    _timer = Timer(_patience, () {
      if (mounted) setState(() => _long = true);
    });
    while (mounted && _seeking) {
      try {
        final id = await client.play.seek(_tempo);
        if (!mounted) return;
        if (id != null) {
          _found = true;
          Sfx.instance.play('chest');
          PaperDialog.close(context, id);
          return;
        }
      } catch (error) {
        if (!mounted) return;
        _timer?.cancel();
        setState(() {
          _seeking = false;
          _error = messageOf(error);
        });
        return;
      }
      await Future<void>.delayed(const Duration(seconds: 2));
    }
  }

  @override
  Widget build(BuildContext context) => PaperDialog(
    title: _seeking ? 'Finding an opponent' : 'Quick match',
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!_seeking) ...[
          TempoPicker(
            tempo: _tempo,
            onChanged: (tempo) => setState(() => _tempo = tempo),
          ),
          if (_error case final error?)
            Text(
              error,
              textAlign: TextAlign.center,
              style: Typo.body(14, color: const Color(0xFFB23A2C)),
            ),
          const SizedBox(height: 14),
          GameButton.play(
            label: 'Find opponent',
            width: 260,
            height: 66,
            onPressed: _seek,
          ),
        ] else ...[
          Text(
            _tempo.explained,
            style: Typo.body(14, color: Palette.inkMuted),
          ),
          const SizedBox(height: 8),
          const SizedBox(height: 120, child: SeekingKnights()),
          const SizedBox(height: 10),
          AnimatedSize(
            duration: const Duration(milliseconds: 300),
            child: _long
                ? Column(
                    children: [
                      Text(
                        'Nobody is free right now. I keep looking.',
                        textAlign: TextAlign.center,
                        style: Typo.body(15, color: Palette.ink),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: GameButton(
                              label: 'Play the coach',
                              onPressed: () => Navigator.of(
                                context,
                              ).pop(QuickMatchEnd.coach),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: GameButton(
                              label: 'Invite a friend',
                              color: ButtonColor.dark,
                              onPressed: () => Navigator.of(
                                context,
                              ).pop(QuickMatchEnd.friend),
                            ),
                          ),
                        ],
                      ),
                    ],
                  )
                : GameButton(
                    label: 'Stop looking',
                    color: ButtonColor.dark,
                    height: 50,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
          ),
        ],
      ],
    ),
  );
}

/// Two knights that circle each other while the search goes on.
class SeekingKnights extends StatefulWidget {
  const SeekingKnights({super.key});

  @override
  State<SeekingKnights> createState() => _SeekingKnightsState();
}

class _SeekingKnightsState extends State<SeekingKnights>
    with SingleTickerProviderStateMixin {
  late final _turn = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  )..repeat();

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: const Size(260, 120),
    painter: _KnightsPainter(_turn),
    child: AnimatedBuilder(
      animation: _turn,
      builder: (context, _) => Flow(
        delegate: _Orbit(_turn),
        children: [
          for (final white in const [true, false])
            Image.asset(
              'assets/images/pieces/${white ? 'w' : 'b'}n.webp',
              width: 74,
            ),
        ],
      ),
    ),
  );
}

class _Orbit extends FlowDelegate {
  _Orbit(this.turn) : super(repaint: turn);

  final Animation<double> turn;

  @override
  BoxConstraints getConstraintsForChild(int i, BoxConstraints constraints) =>
      const BoxConstraints.tightFor(width: 74, height: 74);

  @override
  void paintChildren(FlowPaintingContext context) {
    // The one that is further away goes first.
    final order = [0, 1]
      ..sort(
        (a, b) => KnightWay.depth(
          a,
          turn.value,
        ).compareTo(KnightWay.depth(b, turn.value)),
      );
    for (final i in order) {
      final at = KnightWay.at(i, turn.value, context.size);
      final scale = 0.8 + 0.22 * KnightWay.depth(i, turn.value);
      context.paintChild(
        i,
        transform: Matrix4.translationValues(at.dx, at.dy, 0)
          ..scaleByDouble(scale, scale, 1, 1)
          ..translateByDouble(-37, -60, 0, 1),
      );
    }
  }

  @override
  bool shouldRepaint(_Orbit old) => false;
}

/// The round way of the knights in [SeekingKnights].
abstract final class KnightWay {
  static double _angle(int i, double t) => (t + i * 0.5) * 2 * pi;

  static Offset at(int i, double t, Size size) => Offset(
    size.width / 2 + cos(_angle(i, t)) * size.width * 0.3,
    size.height * 0.66 + sin(_angle(i, t)) * size.height * 0.16,
  );

  /// 0 at the back, 1 in front.
  static double depth(int i, double t) => sin(_angle(i, t)) * 0.5 + 0.5;
}

/// Golden trails behind the knights.
class _KnightsPainter extends CustomPainter {
  _KnightsPainter(this.turn) : super(repaint: turn);

  final Animation<double> turn;

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < 2; i++) {
      for (var k = 0; k < 26; k++) {
        final near = 1 - k / 26;
        final a = KnightWay.at(i, turn.value - k * 0.012, size);
        final b = KnightWay.at(i, turn.value - (k + 1) * 0.012, size);
        canvas.drawLine(
          a,
          b,
          Paint()
            ..strokeWidth = 7 * near
            ..strokeCap = StrokeCap.round
            ..color = Color.lerp(
              Palette.gold,
              Palette.goldDeep,
              k / 26,
            )!.withValues(alpha: 0.75 * near * near),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_KnightsPainter old) => false;
}

/// A friend's invitation.
class _InviteDialog extends StatefulWidget {
  const _InviteDialog({required this.info, required this.code});

  final InviteInfo info;
  final String code;

  @override
  State<_InviteDialog> createState() => _InviteDialogState();
}

class _InviteDialogState extends State<_InviteDialog> {
  bool _busy = false;
  String? _error;

  Future<void> _play() async {
    if (_busy) return;
    if (!await readyToMeet(context) || !mounted) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final match = await client.play.acceptInvite(widget.code);
      if (mounted) PaperDialog.close(context, match);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = messageOf(error);
      });
    }
  }

  @override
  Widget build(BuildContext context) => PaperDialog(
    title: '${widget.info.hostName} wants to play',
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const ArtImage('ui/play_friend', height: 110),
        const SizedBox(height: 8),
        Text(
          '${widget.info.tempo.explained}${widget.info.rated ? ', rated' : ''}',
          style: Typo.body(16, color: Palette.ink),
        ),
        if (_error case final error?) ...[
          const SizedBox(height: 10),
          Text(
            error,
            textAlign: TextAlign.center,
            style: Typo.body(14, color: const Color(0xFFB23A2C)),
          ),
        ],
        const SizedBox(height: 18),
        GameButton.play(width: 230, height: 68, busy: _busy, onPressed: _play),
        if (Invites.appCanOpen)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: TextButton(
              onPressed: _busy
                  ? null
                  : () => unawaited(Invites.openInApp(widget.code)),
              child: Text(
                'Open in the app',
                style: Typo.body(
                  14,
                  color: Palette.inkMuted,
                ).copyWith(decoration: TextDecoration.underline),
              ),
            ),
          ),
      ],
    ),
  );
}
