import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';

import '../audio/sfx.dart';
import '../theme.dart';
import 'lettering.dart';
import 'motion.dart';
import 'surface.dart';

/// Anything that can be pressed: it sinks under the finger, springs back and
/// answers with a click. It takes up at least [target] in both directions.
class PressButton extends StatefulWidget {
  const PressButton({
    super.key,
    required this.label,
    required this.onPressed,
    required this.builder,
    this.sound = 'button',
    this.selected,
    this.focusRadius = 14,
  });

  /// What a screen reader says.
  final String label;
  final VoidCallback? onPressed;
  final Widget Function(BuildContext context, bool pressed) builder;
  final String? sound;

  /// The state of a toggle, or null for plain buttons.
  final bool? selected;
  final double focusRadius;

  /// The smallest size that fingers hit reliably.
  static const target = 44.0;

  @override
  State<PressButton> createState() => _PressButtonState();
}

class _PressButtonState extends State<PressButton>
    with SingleTickerProviderStateMixin {
  late final _scale = AnimationController(
    vsync: this,
    lowerBound: 0.8,
    upperBound: 1.2,
    value: 1,
  );
  bool _down = false;
  bool _focused = false;
  bool _hovered = false;

  bool _gone = false;

  @override
  void activate() {
    super.activate();
    _gone = false;
  }

  @override
  void deactivate() {
    _gone = true;
    super.deactivate();
  }

  void _press(bool down) {
    // A button that goes away under the finger is cancelled as it is disposed.
    if (_gone) return;
    if (_down == down || widget.onPressed == null) return;
    setState(() => _down = down);
    if (calm(context)) return;
    if (down) {
      Sfx.instance.tap();
      _scale.animateTo(0.95, duration: const Duration(milliseconds: 70));
    } else {
      _scale.animateWith(
        SpringSimulation(
          const SpringDescription(mass: 1, stiffness: 520, damping: 16),
          _scale.value,
          1,
          0,
        ),
      );
    }
  }

  void _fire() {
    if (widget.sound case final sound?) Sfx.instance.play(sound);
    widget.onPressed?.call();
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent ||
        widget.onPressed == null ||
        (event.logicalKey != LogicalKeyboardKey.enter &&
            event.logicalKey != LogicalKeyboardKey.space)) {
      return KeyEventResult.ignored;
    }
    _fire();
    return KeyEventResult.handled;
  }

  @override
  void dispose() {
    _scale.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    return Semantics(
      button: true,
      container: true,
      enabled: enabled,
      toggled: widget.selected,
      label: widget.label,
      excludeSemantics: true,
      onTap: widget.onPressed,
      child: Focus(
        canRequestFocus: enabled,
        onKeyEvent: _key,
        onFocusChange: (focused) => setState(
          () => _focused =
              focused &&
              FocusManager.instance.highlightMode ==
                  FocusHighlightMode.traditional,
        ),
        child: MouseRegion(
          cursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (_) => _press(true),
            onTapUp: (_) => _press(false),
            onTapCancel: () => _press(false),
            onTap: enabled ? _fire : null,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minWidth: PressButton.target,
                minHeight: PressButton.target,
              ),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: ScaleTransition(
                  scale: _scale,
                  child: DecoratedBox(
                    position: DecorationPosition.foreground,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(widget.focusRadius),
                      border: _focused
                          ? Border.all(color: Palette.goldLight, width: 2)
                          : null,
                    ),
                    child: ColorFiltered(
                      colorFilter: _hovered && enabled && !_down
                          ? const ColorFilter.matrix(<double>[
                              1.09, 0, 0, 0, 4, //
                              0, 1.09, 0, 0, 4, //
                              0, 0, 1.09, 0, 4, //
                              0, 0, 0, 1, 0, //
                            ])
                          : const ColorFilter.matrix(<double>[
                              1, 0, 0, 0, 0, //
                              0, 1, 0, 0, 0, //
                              0, 0, 1, 0, 0, //
                              0, 0, 0, 1, 0, //
                            ]),
                      child: widget.builder(context, _down),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// How much a [GameButton] asks for attention. The emerald one is only for the
/// main action of a screen.
enum ButtonColor {
  play(Color(0xFF2FA56E), Color(0xFF1E8454), Palette.paper),
  gold(Color(0xFFE8C684), Color(0xFFD9B167), Palette.ink),

  /// The quiet one, dark in the dark room and pale on paper.
  dark(Color(0xFF39322A), Color(0xFF332D25), Palette.ivory),
  red(Color(0xFFC4503F), Color(0xFFAE4031), Palette.paper);

  const ButtonColor(this.light, this.fill, this.ink);
  final Color light;
  final Color fill;
  final Color ink;
}

/// A button with a label. Without a [width] it is as wide as that, or as its
/// parent if that is tight.
class GameButton extends StatelessWidget {
  const GameButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.color = ButtonColor.gold,
    this.icon,
    this.width,
    this.height = 50,
    this.busy = false,
  });

  /// The one big button of a screen: it breathes, and light runs over it.
  const GameButton.play({
    super.key,
    this.label = 'Play',
    required this.onPressed,
    this.width = 260,
    this.height = 62,
    this.icon,
    this.busy = false,
  }) : color = ButtonColor.play;

  final String label;
  final VoidCallback? onPressed;
  final ButtonColor color;
  final IconData? icon;

  final double? width;
  final double height;
  final bool busy;

  /// From this height on a button is a raised key: a light upper edge, and a
  /// lip below that it sinks onto.
  static const _raised = 48.0;

  /// From this size on the label is set in the lettering of the titles.
  static const _lettered = 22.0;

  Widget _face(BuildContext context, bool pressed, Animation<double>? sweep) {
    final (light, fill, ink) = color == ButtonColor.dark && OnPaper.of(context)
        ? (const Color(0xFFF3E9D3), const Color(0xFFE8DABB), Palette.ink)
        : (color.light, color.fill, color.ink);
    final size = height * (color == ButtonColor.play ? 0.38 : 0.36);
    final shape = softShape((height * 0.34).clamp(12, 22));
    final off = onPressed == null && !busy;
    final raised = height >= _raised;
    final lip = raised ? (height * 0.075).clamp(3.5, 6.0) : 0.0;
    final sunk = pressed ? lip * 0.7 : 0.0;
    final under = switch (color) {
      // Light on light: a warm edge, not a grey one.
      ButtonColor.dark when OnPaper.of(context) => const Color(0xFFBDA67E),
      ButtonColor.dark => Color.lerp(fill, Colors.black, 0.62)!,
      _ => Color.lerp(fill, Colors.black, 0.42)!,
    };
    final lettered = size >= _lettered;
    Color shade(Color c) => pressed ? Color.lerp(c, Colors.black, 0.1)! : c;
    final face = CustomPaint(
      painter: _FacePainter(
        shape: shape,
        light: shade(light),
        fill: shade(fill),
        raised: raised,
        pressed: pressed,
      ),
      foregroundPainter: sweep == null ? null : _SweepPainter(sweep, shape),
      child: Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: height * 0.24),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (busy)
                  SizedBox.square(
                    dimension: size * 0.8,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: ink,
                    ),
                  )
                else if (icon case final icon?)
                  Icon(icon, size: size * 1.05, color: ink),
                if (busy || icon != null) SizedBox(width: size * 0.4),
                if (lettered)
                  TitleText(label, size: size * 1.12, color: ink)
                else
                  Label(
                    label,
                    size: size,
                    color: ink,
                    weight: FontWeight.w700,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    return Opacity(
      opacity: off ? 0.45 : 1,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          shape: shape,
          shadows: [
            if (color == ButtonColor.play && !off && !pressed)
              const BoxShadow(
                color: Color(0x4D1E8454),
                blurRadius: 22,
                offset: Offset(0, 8),
              ),
          ],
        ),
        child: CustomPaint(
          painter: raised ? _LipPainter(shape, under, lip) : null,
          child: Padding(
            padding: EdgeInsets.only(top: sunk, bottom: lip - sunk),
            child: face,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final alive = color == ButtonColor.play && onPressed != null && !busy;
    final button = PressButton(
      label: label,
      onPressed: busy ? null : onPressed,
      builder: (context, pressed) => SizedBox(
        width: width,
        height: height,
        child: alive
            ? Breathing(
                period: const Duration(milliseconds: 2800),
                builder: (context, t, child) =>
                    Transform.scale(scale: 1 + 0.01 * t, child: child),
                child: Sweeping(
                  builder: (context, sweep) => _face(context, pressed, sweep),
                ),
              )
            : _face(context, pressed, null),
      ),
    );
    return width == null ? IntrinsicWidth(child: button) : button;
  }
}

/// The side of a raised button, seen below its face. It starts under the face,
/// so that it cannot shine through along the upper edge.
class _LipPainter extends CustomPainter {
  const _LipPainter(this.shape, this.color, this.lip);

  final ShapeBorder shape;
  final Color color;
  final double lip;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
    shape.getOuterPath(Rect.fromLTRB(0, lip, size.width, size.height)),
    Paint()..color = color,
  );

  @override
  bool shouldRepaint(_LipPainter old) =>
      old.shape != shape || old.color != color || old.lip != lip;
}

/// The top of a button. A raised one catches the light along its upper edge
/// and a little of it below.
class _FacePainter extends CustomPainter {
  const _FacePainter({
    required this.shape,
    required this.light,
    required this.fill,
    required this.raised,
    required this.pressed,
  });

  final ShapeBorder shape;
  final Color light;
  final Color fill;
  final bool raised;
  final bool pressed;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final path = shape.getOuterPath(rect);
    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [light, fill],
        ).createShader(rect),
    );
    if (!raised) return;
    final wide = (size.height * 0.055).clamp(2.0, 3.5);
    canvas
      ..save()
      ..clipPath(path)
      // Only the inner half of the stroke is left by the clip.
      ..drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = wide * 2
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, wide * 0.35)
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.white.withValues(alpha: pressed ? 0.16 : 0.34),
              Colors.white.withValues(alpha: 0.05),
              Colors.white.withValues(alpha: 0.0),
              Colors.white.withValues(alpha: pressed ? 0.05 : 0.12),
            ],
            stops: const [0, 0.35, 0.65, 1],
          ).createShader(rect),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_FacePainter old) =>
      old.light != light ||
      old.fill != fill ||
      old.pressed != pressed ||
      old.raised != raised ||
      old.shape != shape;
}

/// A band of light that crosses a button.
class _SweepPainter extends CustomPainter {
  _SweepPainter(this.sweep, this.shape) : super(repaint: sweep);

  final Animation<double> sweep;
  final ShapeBorder shape;

  @override
  void paint(Canvas canvas, Size size) {
    final t = sweep.value;
    if (t <= 0 || t >= 1) return;
    final wide = size.height * 1.4;
    final x = -wide * 2 + (size.width + wide * 3) * t;
    canvas
      ..clipPath(shape.getOuterPath(Offset.zero & size))
      ..translate(0, size.height / 2)
      ..skew(-0.35, 0)
      ..translate(0, -size.height / 2);
    final band = Rect.fromLTWH(x, 0, wide, size.height);
    canvas.drawRect(
      band,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0x00FFFFFF), Color(0x38FFFFFF), Color(0x00FFFFFF)],
        ).createShader(band),
    );
  }

  @override
  bool shouldRepaint(_SweepPainter old) =>
      old.sweep != sweep || old.shape != shape;
}

/// The main action inside a panel.
class GoldButton extends StatelessWidget {
  const GoldButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.busy = false,
    this.compact = false,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool busy;
  final bool compact;

  @override
  Widget build(BuildContext context) => GameButton(
    label: label,
    icon: icon,
    onPressed: onPressed,
    busy: busy,
    height: compact ? 44 : 50,
  );
}

/// A small card with an icon above its label.
class GhostButton extends StatelessWidget {
  const GhostButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.busy = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final color = onPressed != null || busy ? Palette.ivory : Palette.muted;
    final button = PressButton(
      label: label,
      onPressed: busy ? null : onPressed,
      builder: (context, pressed) => SizedBox(
        width: 74,
        height: 58,
        child: Surface(
          pressed: pressed,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                busy
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Palette.gold,
                        ),
                      )
                    : Icon(icon, size: 21, color: color),
                const SizedBox(height: 3),
                Text(
                  label,
                  style: Typo.body(12, color: color, weight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return tooltip == null ? button : Tooltip(message: tooltip!, child: button);
  }
}

/// A round button with an icon, for going back, settings and the like.
class RoundButton extends StatelessWidget {
  const RoundButton({
    super.key,
    required this.label,
    this.icon,
    this.text,
    required this.onPressed,
    this.size = 44,
  });

  final String label;
  final IconData? icon;

  /// A letter or two, in place of an [icon].
  final String? text;
  final VoidCallback? onPressed;
  final double size;

  @override
  Widget build(BuildContext context) {
    final paper = OnPaper.of(context);
    final ink = paper ? Palette.ink : Palette.ivory;
    return Tooltip(
      message: label,
      excludeFromSemantics: true,
      child: PressButton(
        label: label,
        onPressed: onPressed,
        focusRadius: size,
        builder: (context, pressed) => AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: ink.withValues(alpha: pressed ? 0.2 : 0.09),
          ),
          child: switch (text) {
            final text? => Label(
              text,
              size: size * 0.4,
              color: ink,
              weight: FontWeight.w700,
            ),
            _ => Icon(
              icon,
              size: size * 0.5,
              color: ink.withValues(alpha: onPressed == null ? 0.4 : 1),
            ),
          },
        ),
      ),
    );
  }
}

/// Closes a dialog.
class CloseStone extends StatelessWidget {
  const CloseStone({super.key, this.size = 32, this.onPressed});

  final double size;

  /// By default, closes the dialog it is in.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => RoundButton(
    label: 'Close',
    icon: FluentIcons.dismiss_24_filled,
    size: size,
    onPressed: onPressed ?? () => Navigator.of(context).maybePop(),
  );
}

/// A switch.
class OnOff extends StatelessWidget {
  const OnOff({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final paper = OnPaper.of(context);
    return PressButton(
      label: label,
      selected: value,
      onPressed: () => onChanged(!value),
      builder: (context, pressed) => AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        width: 54,
        height: 32,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: value
              ? ButtonColor.play.fill
              : (paper ? const Color(0x332A2219) : const Color(0x33FFF3DC)),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutBack,
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: const DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Palette.paper,
              boxShadow: [
                BoxShadow(
                  color: Color(0x40000000),
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: SizedBox.square(dimension: 26),
          ),
        ),
      ),
    );
  }
}

/// A segmented control: one of a few, and a thumb that slides to it.
class Segments extends StatelessWidget {
  const Segments({
    super.key,
    required this.labels,
    required this.index,
    required this.onChanged,
    this.height = 44,
  });

  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;
  final double height;

  @override
  Widget build(BuildContext context) {
    final paper = OnPaper.of(context);
    final last = labels.length - 1;
    // Many names on a phone are all smaller, not only the longest.
    final narrow = MediaQuery.sizeOf(context).width < 480;
    final size = labels.length > 4 && narrow ? 13.6 : 16.0;
    return Container(
      height: height,
      padding: const EdgeInsets.all(3),
      decoration: ShapeDecoration(
        color: paper ? const Color(0x142A2219) : const Color(0x14FFF3DC),
        shape: softShape(14),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedAlign(
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            alignment: Alignment(last == 0 ? 0 : 2 * index / last - 1, 0),
            child: FractionallySizedBox(
              widthFactor: 1 / labels.length,
              heightFactor: 1,
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  color: paper ? Palette.paper : const Color(0xFF51442F),
                  shape: softShape(11),
                  shadows: const [
                    BoxShadow(
                      color: Color(0x33000000),
                      blurRadius: 6,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Row(
            children: [
              for (final (i, label) in labels.indexed)
                Expanded(
                  child: PressButton(
                    label: label,
                    selected: i == index,
                    onPressed: () => onChanged(i),
                    builder: (context, pressed) => Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 1),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Label(
                            label,
                            size: size,
                            weight: i == index
                                ? FontWeight.w700
                                : FontWeight.w700,
                            color: paper
                                ? (i == index ? Palette.ink : Palette.inkMuted)
                                : (i == index
                                      ? Palette.ivory
                                      : Palette.parchment),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
