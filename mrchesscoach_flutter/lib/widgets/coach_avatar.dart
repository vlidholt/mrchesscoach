import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';

import '../theme.dart';
import 'coach_clips.dart';
import 'coach_presence.dart';
import 'fx.dart';
import 'surface.dart';

export 'coach_clips.dart' show CoachClips, CoachMood;

/// Text styles for words written in a speech bubble (dark ink on paper).
abstract final class BubbleText {
  static TextStyle get body => Typo.body(
    14.5,
    color: Palette.ink,
    weight: FontWeight.w500,
  ).copyWith(height: 1.4);

  static TextStyle get small =>
      Typo.body(13, color: Palette.inkMuted, weight: FontWeight.w500);

  static TextStyle get headline =>
      Typo.title(20, color: Palette.ink).copyWith(height: 1.1);

  static TextStyle get move =>
      Typo.mono(14, color: Palette.ink).copyWith(fontWeight: FontWeight.w700);
}

/// The coach in front of a gold medallion, his head rising out of it. A new
/// [mood] comes with a reaction ("!", "…", sparkles).
class CoachAvatar extends StatefulWidget {
  const CoachAvatar({
    super.key,
    this.size = 46,
    this.speaking = false,
    this.mood = CoachMood.neutral,
    this.accent = Palette.gold,
    this.lively = false,
    this.says,
  });

  final double size;

  /// Whether the medallion glows brightly.
  final bool speaking;
  final CoachMood mood;

  /// The colour of the halo, e.g. the verdict colour.
  final Color accent;

  /// Whether he moves, as across the board in a game.
  final bool lively;

  /// He talks for a moment whenever this changes.
  final Object? says;

  @override
  State<CoachAvatar> createState() => _CoachAvatarState();
}

class _CoachAvatarState extends State<CoachAvatar> {
  /// Bumped on every mood change, to replay the reaction.
  int _reaction = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _CoachSpeaksState.register(context, const Offset(0.6, 0.62));
  }

  @override
  void didUpdateWidget(CoachAvatar old) {
    super.didUpdateWidget(old);
    if (old.mood != widget.mood) {
      _reaction++;
      if (widget.mood.isGlad && widget.size >= 40) {
        final c = Offset(widget.size / 2, widget.size / 2);
        context.fx(c, (s, at) {
          s.fx.stars(at, Palette.gold, count: 8, speed: 120, size: 16);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.size;
    final disc = size * 0.88;
    final medallion = AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      width: disc,
      height: disc,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(
          center: Alignment(0, -0.3),
          colors: [Color(0xFFFFF3D6), Color(0xFFE2C48A), Color(0xFF9C7A3C)],
          stops: [0, 0.6, 1],
        ),
        border: Border.all(
          color: Color.lerp(Palette.gold, widget.accent, 0.5)!,
          width: max(1.5, size * 0.03),
        ),
        boxShadow: [
          BoxShadow(
            color: widget.accent.withValues(
              alpha: widget.speaking ? 0.55 : 0.25,
            ),
            blurRadius: widget.speaking ? size * 0.45 : size * 0.22,
            spreadRadius: widget.speaking ? size * 0.02 : 0,
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.5),
            blurRadius: size * 0.2,
            offset: Offset(0, size * 0.08),
          ),
        ],
      ),
    );
    return OneCoach(
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.bottomCenter,
          children: [
            medallion,
            Positioned(
              bottom: 0,
              width: size * 1.1,
              height: size * 1.1,
              child: ClipPath(
                clipper: _OutOfTheDisc(disc, max(1.5, size * 0.03)),
                child: CoachFigure(
                  mood: widget.mood,
                  lively: widget.lively,
                  says: widget.says,
                ),
              ),
            ),
            if (size >= 34)
              Positioned(
                right: -size * 0.12,
                top: -size * 0.12,
                child: IgnorePointer(
                  child: _Reaction(
                    key: ValueKey(_reaction),
                    mood: _reaction == 0 ? null : widget.mood,
                    size: size,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Everything above the middle of the disc, and the inside of its lower half.
class _OutOfTheDisc extends CustomClipper<Path> {
  const _OutOfTheDisc(this.disc, this.rim);

  final double disc;
  final double rim;

  @override
  Path getClip(Size size) {
    final inside = Rect.fromCircle(
      center: Offset(size.width / 2, size.height - disc / 2),
      radius: disc / 2 - rim,
    );
    return Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, inside.center.dy)
      ..lineTo(inside.right, inside.center.dy)
      ..arcTo(inside, 0, pi, false)
      ..lineTo(0, inside.center.dy)
      ..close();
  }

  @override
  bool shouldReclip(_OutOfTheDisc old) => old.disc != disc || old.rim != rim;
}

/// The coach from the chest up in a pool of light, without a frame.
class CoachBust extends StatefulWidget {
  const CoachBust({
    super.key,
    required this.size,
    this.mood = CoachMood.neutral,
    this.accent = Palette.gold,
    this.bright = false,
    this.says,
  });

  final double size;
  final CoachMood mood;
  final Color accent;
  final bool bright;
  final Object? says;

  @override
  State<CoachBust> createState() => _CoachBustState();
}

class _CoachBustState extends State<CoachBust> {
  int _reaction = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _CoachSpeaksState.register(context, const Offset(0.62, 0.53));
  }

  @override
  void didUpdateWidget(CoachBust old) {
    super.didUpdateWidget(old);
    if (old.mood == widget.mood) return;
    _reaction++;
    if (widget.mood.isGlad) {
      context.fx(
        Offset(widget.size * 0.5, widget.size * 0.35),
        (s, at) => s.fx.stars(at, Palette.gold, count: 10, speed: 150),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.size;
    return OneCoach(
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 500),
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment.center,
                    radius: 0.5,
                    colors: [
                      Color.lerp(
                        Palette.goldBright,
                        widget.accent,
                        0.6,
                      )!.withValues(alpha: widget.bright ? 0.5 : 0.3),
                      widget.accent.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: CoachFigure(
                mood: widget.mood,
                lively: true,
                says: widget.says,
              ),
            ),
            Positioned(
              right: size * 0.08,
              top: 0,
              child: IgnorePointer(
                child: _Reaction(
                  key: ValueKey(_reaction),
                  mood: _reaction == 0 ? null : widget.mood,
                  size: min(size, 110),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A glyph that pops out of the coach's head and floats away.
class _Reaction extends StatelessWidget {
  const _Reaction({super.key, required this.mood, required this.size});

  final CoachMood? mood;
  final double size;

  @override
  Widget build(BuildContext context) {
    final (glyph, color) = switch (mood) {
      CoachMood.surprised || CoachMood.wince => ('!', const Color(0xFFE5533D)),
      CoachMood.thoughtful => ('…', const Color(0xFF6FA8DC)),
      // An icon, not '✦': the bundled fonts have no such glyph.
      CoachMood.happy ||
      CoachMood.proud ||
      CoachMood.laughing => ('', Palette.gold),
      _ => (null, Palette.gold),
    };
    if (glyph == null) return const SizedBox.shrink();
    final s = max(16.0, size * 0.36);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 1500),
      builder: (context, t, child) {
        final pop = Curves.elasticOut.transform((t / 0.45).clamp(0, 1));
        final fade = t < 0.7 ? 1.0 : 1 - (t - 0.7) / 0.3;
        return Opacity(
          opacity: fade.clamp(0, 1),
          child: Transform.translate(
            offset: Offset(0, -t * size * 0.25),
            child: Transform.scale(scale: pop, child: child),
          ),
        );
      },
      child: Container(
        width: s,
        height: s,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Palette.paper,
          border: Border.all(color: color, width: 1.5),
          boxShadow: [
            BoxShadow(color: color.withValues(alpha: 0.6), blurRadius: s * 0.6),
          ],
        ),
        child: glyph.isEmpty
            ? Icon(FluentIcons.sparkle_24_filled, size: s * 0.6, color: color)
            : Text(
                glyph,
                style: Typo.body(
                  s * 0.62,
                  color: color,
                  weight: FontWeight.w700,
                ).copyWith(height: 1),
              ),
      ),
    );
  }
}

/// Reveals [text] like it is being typed, once per distinct text.
class TypewriterText extends StatelessWidget {
  const TypewriterText(this.text, {super.key, required this.style});

  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final ms = min(1500, 200 + text.length * 13);
    return TweenAnimationBuilder<int>(
      key: ValueKey(text),
      tween: IntTween(begin: 0, end: text.length),
      duration: Duration(milliseconds: ms),
      builder: (context, n, _) => Text.rich(
        TextSpan(
          children: [
            TextSpan(text: text.substring(0, n)),
            // Reserve the space of the rest so the layout doesn't jump.
            TextSpan(
              text: text.substring(n),
              style: const TextStyle(color: Colors.transparent),
            ),
          ],
        ),
        style: style,
      ),
    );
  }
}

/// Three dots while the coach is thinking.
class CoachThinking extends StatefulWidget {
  const CoachThinking({
    super.key,
    this.label = 'Let me think',
    this.color,
  });

  final String label;

  /// The label colour; defaults to the surrounding text colour, muted.
  final Color? color;

  @override
  State<CoachThinking> createState() => _CoachThinkingState();
}

class _CoachThinkingState extends State<CoachThinking>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color =
        widget.color ??
        (DefaultTextStyle.of(context).style.color ?? Palette.muted).withValues(
          alpha: 0.7,
        );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            widget.label,
            overflow: TextOverflow.ellipsis,
            style: Typo.body(13, color: color, weight: FontWeight.w600),
          ),
        ),
        const SizedBox(width: 6),
        AnimatedBuilder(
          animation: _c,
          builder: (context, _) => Row(
            children: [
              for (var i = 0; i < 3; i++)
                Transform.translate(
                  offset: Offset(
                    0,
                    -3 * max(0, sin((_c.value - i * 0.18) * 2 * pi)),
                  ),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 1.5),
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Palette.goldDeep.withValues(
                        alpha:
                            0.4 +
                            0.6 *
                                (0.5 +
                                    0.5 * sin((_c.value - i * 0.2) * 2 * pi)),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Links the coach to his speech bubbles: every [CoachBubble] below points at
/// the mouth of the [CoachBust] or [CoachAvatar] below.
class CoachSpeaks extends StatefulWidget {
  const CoachSpeaks({super.key, required this.child});

  final Widget child;

  @override
  State<CoachSpeaks> createState() => _CoachSpeaksState();
}

class _CoachSpeaksState extends State<CoachSpeaks> {
  BuildContext? _coach;
  Offset _mouth = Offset.zero;

  /// Remembers who speaks; [mouth] is where in him, from 0 to 1.
  static void register(BuildContext coach, Offset mouth) =>
      coach.dependOnInheritedWidgetOfExactType<_SpeakerScope>()?.state
        ?.._coach = coach
        .._mouth = mouth;

  /// Where his mouth is in [bubble], or null if nobody is there.
  Offset? mouthIn(RenderBox bubble) {
    final coach = _coach;
    if (coach == null || !coach.mounted) return null;
    final box = coach.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    return bubble.globalToLocal(
      box.localToGlobal(
        Offset(box.size.width * _mouth.dx, box.size.height * _mouth.dy),
      ),
    );
  }

  @override
  Widget build(BuildContext context) =>
      _SpeakerScope(state: this, child: widget.child);
}

class _SpeakerScope extends InheritedWidget {
  const _SpeakerScope({required this.state, required super.child});

  final _CoachSpeaksState state;

  @override
  bool updateShouldNotify(_SpeakerScope old) => false;
}

/// A speech bubble: ivory paper with a tail that points at the coach's mouth
/// (see [CoachSpeaks]) and a glow in the colour of what it is about.
class CoachBubble extends StatelessWidget {
  const CoachBubble({
    super.key,
    required this.child,
    this.accent = Palette.gold,
    this.tail = true,
    this.padding = const EdgeInsets.fromLTRB(14, 11, 14, 12),
  });

  final Widget child;
  final Color accent;
  final bool tail;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    // A thin line, coloured only where the message calls for it.
    final line = accent == Palette.gold
        ? const Color(0x33B08D4A)
        : accent.withValues(alpha: 0.8);
    final bubble = Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Palette.paper,
        border: Border.all(color: line, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.14),
            blurRadius: 18,
            spreadRadius: -2,
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: OnPaper(
        child: DefaultTextStyle.merge(style: BubbleText.body, child: child),
      ),
    );
    if (!tail) return bubble;
    return _Tail(
      line: line,
      speaker: context
          .dependOnInheritedWidgetOfExactType<_SpeakerScope>()
          ?.state,
      child: bubble,
    );
  }
}

/// Draws the tail over the edge of a bubble. Where it points is only known
/// while painting, after everything has its place.
class _Tail extends SingleChildRenderObjectWidget {
  const _Tail({required this.line, required this.speaker, super.child});

  final Color line;
  final _CoachSpeaksState? speaker;

  @override
  _RenderTail createRenderObject(BuildContext context) =>
      _RenderTail(line, speaker);

  @override
  void updateRenderObject(BuildContext context, _RenderTail renderObject) =>
      renderObject
        ..line = line
        ..speaker = speaker
        ..markNeedsPaint();
}

class _RenderTail extends RenderProxyBox {
  _RenderTail(this.line, this.speaker);

  Color line;
  _CoachSpeaksState? speaker;

  static const _length = 12.0;
  static const _half = 8.0;

  @override
  void paint(PaintingContext context, Offset offset) {
    super.paint(context, offset);
    final mouth = speaker?.mouthIn(this) ?? const Offset(-60, 20);
    // The edge that faces him, the way out of it, and the way along it.
    final Offset edge, out;
    double along(double v, double length) =>
        length < 44 ? length / 2 : v.clamp(22.0, length - 22.0);
    if (mouth.dx < 0) {
      (edge, out) = (
        Offset(0, along(mouth.dy, size.height)),
        const Offset(-1, 0),
      );
    } else if (mouth.dy > size.height) {
      (edge, out) = (
        Offset(along(mouth.dx, size.width), size.height),
        const Offset(0, 1),
      );
    } else if (mouth.dy < 0) {
      (edge, out) = (
        Offset(along(mouth.dx, size.width), 0),
        const Offset(0, -1),
      );
    } else {
      return;
    }
    final side = Offset(-out.dy, out.dx);
    final way = mouth - edge;
    // It leans towards him, but never lies flat on the edge.
    final ahead = way.dx * out.dx + way.dy * out.dy;
    final lean = (way.dx * side.dx + way.dy * side.dy) / max(ahead, 1);
    final tip = edge + out * _length + side * (lean.clamp(-1.1, 1.1) * _length);
    // From inside the bubble, so that it covers the line there.
    final root = edge - out * 1.3;
    final path = Path()
      ..moveTo(root.dx + side.dx * _half, root.dy + side.dy * _half)
      ..lineTo(tip.dx, tip.dy)
      ..lineTo(root.dx - side.dx * _half, root.dy - side.dy * _half);
    context.canvas
      ..save()
      ..translate(offset.dx, offset.dy)
      ..drawPath(path, Paint()..color = Palette.paper)
      ..drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = 1.2
          ..color = line,
      )
      ..restore();
  }
}

/// One thing the coach says: a bubble in the chat.
class CoachLine {
  const CoachLine({
    required this.id,
    required this.child,
    this.accent = Palette.gold,
  });

  /// Identifies the message; a new id animates a new bubble in.
  final Object id;
  final Widget child;
  final Color accent;
}

/// The coach, as large as there is room for, and what he says beside him.
/// The bubbles scroll when they need more room.
class CoachChat extends StatefulWidget {
  const CoachChat({
    super.key,
    required this.lines,
    this.mood = CoachMood.neutral,
    this.speaking = false,
    this.accent = Palette.gold,
    this.sink = 0,
  });

  final List<CoachLine> lines;
  final CoachMood mood;

  /// Whether the light behind him is bright.
  final bool speaking;
  final Color accent;

  /// How far he goes down behind what is below him, such as the board.
  final double sink;

  @override
  State<CoachChat> createState() => _CoachChatState();
}

class _CoachChatState extends State<CoachChat> {
  final _scroll = ScrollController();

  /// One key per message, to find the newest bubble.
  final _keys = <Object, GlobalKey>{};

  @override
  void didUpdateWidget(CoachChat old) {
    super.didUpdateWidget(old);
    final before = old.lines.map((l) => l.id).join('|');
    final after = widget.lines.map((l) => l.id).join('|');
    if (before != after) {
      final ids = widget.lines.map((l) => l.id).toSet();
      _keys.removeWhere((id, _) => !ids.contains(id));
      _toEnd();
    }
  }

  void _toEnd() {
    // Twice: once the bubble is laid out, and once it has grown in.
    for (final delay in const [Duration.zero, Duration(milliseconds: 420)]) {
      Future<void>.delayed(delay, () {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || !_scroll.hasClients) return;
          final position = _scroll.position;
          var target = position.maxScrollExtent;
          // A bubble taller than the chat is shown from its top, so the
          // start of a long message is not scrolled away.
          final newest = widget.lines.lastOrNull?.id;
          final box =
              _keys[newest]?.currentContext?.findRenderObject() as RenderBox?;
          if (box != null && box.hasSize) {
            final tall = box.size.height > position.viewportDimension - 16;
            if (tall) {
              final viewport = RenderAbstractViewport.of(box);
              target = viewport.getOffsetToReveal(box, 0).offset - 6;
            }
          }
          _scroll.animateTo(
            target.clamp(0.0, position.maxScrollExtent),
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutCubic,
          );
        });
      });
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // His words are larger where the player sits farther from the screen.
    final media = MediaQuery.of(context);
    final large = media.size.shortestSide >= 600;
    final row = LayoutBuilder(
      builder: (context, c) {
        final size = min(
          c.maxHeight.isFinite ? c.maxHeight : 160.0,
          min(c.maxWidth * 0.44, 270.0),
        );
        // Short words are beside his face, long ones take all the height.
        final height = c.maxHeight.isFinite ? c.maxHeight : size;
        final face = height - size * 0.58 + widget.sink;
        final beside = (face / height * 2 - 1).clamp(-1.0, 1.0);
        // In a tall panel he is larger, and speaks above his head, as long as
        // a whole explanation has room there.
        const words = 250.0;
        final above =
            c.maxHeight.isFinite &&
            height > max(words + 200, c.maxWidth * 0.95);
        final bust = above
            ? min(c.maxWidth * 0.92, min(height * 0.58, height - words))
            : size;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: above ? (c.maxWidth - bust) / 2 : -size * 0.1,
              bottom: -widget.sink,
              width: bust,
              height: bust,
              child: CoachBust(
                size: bust,
                mood: widget.mood,
                accent: widget.accent,
                bright: widget.speaking,
                says: widget.lines.lastOrNull?.id,
              ),
            ),
            Padding(
              padding: above
                  ? EdgeInsets.only(bottom: bust * 0.97)
                  : EdgeInsets.only(left: size * 0.79),
              child: Align(
                alignment: above
                    ? Alignment.bottomCenter
                    : Alignment(0, beside),
                child: _words(above: above),
              ),
            ),
          ],
        );
      },
    );
    return MediaQuery(
      data: media.copyWith(
        textScaler: TextScaler.linear(
          media.textScaler.scale(16) / 16 * (large ? 1.18 : 1),
        ),
      ),
      child: CoachSpeaks(child: row),
    );
  }

  Widget _words({bool above = false}) => ShaderMask(
    blendMode: BlendMode.dstIn,
    shaderCallback: (rect) => const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Colors.transparent, Colors.black, Colors.black],
      stops: [0, 0.03, 1],
    ).createShader(rect),
    child: SingleChildScrollView(
      controller: _scroll,
      padding: EdgeInsets.fromLTRB(above ? 8 : 14, 6, above ? 8 : 4, 14),
      child: AnimatedSize(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
        alignment: Alignment.topCenter,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, line) in widget.lines.indexed) ...[
              if (i > 0) const SizedBox(height: 8),
              _BubbleIn(
                // A repeated id (a caller's slip) must not share a
                // global key.
                key: widget.lines.indexWhere((l) => l.id == line.id) == i
                    ? _keys.putIfAbsent(line.id, GlobalKey.new)
                    : ValueKey('$i-${line.id}'),
                child: CoachBubble(
                  accent: line.accent,
                  // What he says now comes from his mouth.
                  tail: i == widget.lines.length - 1,
                  child: line.child,
                ),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

/// Pops a bubble out of the coach's mouth.
class _BubbleIn extends StatelessWidget {
  const _BubbleIn({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 520),
      builder: (context, t, child) {
        final s = Curves.easeOutBack.transform(t);
        return Opacity(
          opacity: Curves.easeOut.transform(t),
          child: Transform.scale(
            scale: 0.7 + 0.3 * s,
            alignment: Alignment.topLeft,
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

/// The coach's avatar with a single speech bubble, for screens other than
/// games.
class CoachSays extends StatelessWidget {
  const CoachSays({
    super.key,
    required this.child,
    this.accent = Palette.gold,
    this.speaking = false,
    this.mood = CoachMood.neutral,
    this.avatarSize = 52,
  });

  final Widget child;
  final Color accent;
  final bool speaking;
  final CoachMood mood;
  final double avatarSize;

  @override
  Widget build(BuildContext context) {
    return CoachSpeaks(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CoachAvatar(
            size: avatarSize,
            speaking: speaking,
            mood: mood,
            accent: accent,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: AnimatedSize(
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 260),
                child: CoachBubble(
                  key: ValueKey(child.key ?? child.hashCode),
                  accent: accent,
                  child: child,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
