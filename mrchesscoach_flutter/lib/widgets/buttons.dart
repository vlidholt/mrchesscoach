import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';

import '../audio/sfx.dart';
import '../theme.dart';
import 'art.dart';
import 'lettering.dart';
import 'motion.dart';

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

  void _press(bool down) {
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

/// The stone a [GameButton] is cut from. The emerald one is only for the main
/// action of a screen.
enum ButtonColor {
  play('button_play', TitleLook.onGreen, 77),
  gold('button_gold', TitleLook.ink, 60),
  dark('button_dark', TitleLook.cream, 60),
  navy('button_navy', TitleLook.cream, 60),
  red('button_red', TitleLook.cream, 60);

  const ButtonColor(this.art, this.look, this.designHeight);
  final String art;
  final TitleLook look;
  final double designHeight;
}

/// A cut stone in a golden setting. Without a [width] it is as wide as its
/// label, or as its parent if that is tight.
class GameButton extends StatelessWidget {
  const GameButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.color = ButtonColor.gold,
    this.icon,
    this.picture,
    this.width,
    this.height = 56,
    this.busy = false,
  });

  /// The one big button of a screen: it breathes, and light runs over it.
  const GameButton.play({
    super.key,
    this.label = 'Play',
    required this.onPressed,
    this.width = 260,
    this.height = 78,
    this.icon,
    this.picture,
    this.busy = false,
  }) : color = ButtonColor.play;

  final String label;
  final VoidCallback? onPressed;
  final ButtonColor color;
  final IconData? icon;

  /// The name of a picture in front of the label.
  final String? picture;
  final double? width;
  final double height;
  final bool busy;

  Widget _face(bool pressed, Animation<double>? sweep) {
    final size = height * (color == ButtonColor.play ? 0.46 : 0.4);
    final ink = color.look == TitleLook.ink ? Palette.ink : Palette.paper;
    return Plate(
      'ui/${color.art}${pressed ? '_down' : ''}',
      scale: height / color.designHeight,
      tint: onPressed == null && !busy
          ? Palette.lacquer.withValues(alpha: 0.6)
          : null,
      sweep: sweep,
      margin: height * 0.16,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (busy)
              SizedBox.square(
                dimension: size * 0.8,
                child: CircularProgressIndicator(strokeWidth: 2.5, color: ink),
              )
            else if (picture case final picture?)
              ArtImage(picture, height: size * 1.5)
            else if (icon case final icon?)
              Icon(icon, size: size, color: ink),
            if (busy || icon != null || picture != null)
              SizedBox(width: size * 0.36),
            TitleText(label, size: size, look: color.look, outline: 0.13),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // The plate has no size of its own, so the label is laid out once to
    // find the width.
    final size = height * (color == ButtonColor.play ? 0.46 : 0.4);
    final width =
        this.width ??
        (TextPainter(
              text: TextSpan(
                text: label,
                style: Typo.plain(size, weight: FontWeight.w800),
              ),
              textDirection: TextDirection.ltr,
            )..layout()).width +
            size * 0.3 +
            (picture != null
                ? size * 1.86
                : icon != null || busy
                ? size * 1.36
                : 0) +
            height * 0.95;
    final alive = color == ButtonColor.play && onPressed != null && !busy;
    return PressButton(
      label: label,
      onPressed: busy ? null : onPressed,
      builder: (context, pressed) => ListenableBuilder(
        listenable: Art.arrivals,
        builder: (context, _) => SizedBox(
          width: width,
          height: height,
          child: alive
              ? Breathing(
                  period: const Duration(milliseconds: 2800),
                  builder: (context, t, child) =>
                      Transform.scale(scale: 1 + 0.014 * t, child: child),
                  child: Sweeping(
                    builder: (context, sweep) => _face(pressed, sweep),
                  ),
                )
              : _face(pressed, null),
        ),
      ),
    );
  }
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
    height: compact ? 46 : 56,
  );
}

/// A small square stone with an icon above its label.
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
        height: 62,
        child: Plate(
          'ui/slot_square',
          scale: 0.6,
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

/// A round stone in a golden ring, for closing, going back and settings.
class RoundButton extends StatelessWidget {
  const RoundButton({
    super.key,
    required this.label,
    this.icon,
    this.picture,
    this.text,
    required this.onPressed,
    this.size = 46,
  });

  final String label;
  final IconData? icon;

  /// The name of a picture, in place of an [icon].
  final String? picture;

  /// A letter or two, in place of an [icon].
  final String? text;
  final VoidCallback? onPressed;
  final double size;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: label,
    excludeFromSemantics: true,
    child: PressButton(
      label: label,
      onPressed: onPressed,
      focusRadius: size,
      builder: (context, pressed) => SizedBox(
        width: size,
        height: size * 1.04,
        child: Plate(
          'ui/round_button${pressed ? '_down' : ''}',
          scale: size / 54,
          child: switch ((text, picture)) {
            (final text?, _) => Label(
              text,
              size: size * 0.4,
              weight: FontWeight.w800,
            ),
            (_, final picture?) => ArtImage(picture, height: size * 0.5),
            _ => Icon(icon, size: size * 0.44, color: Palette.ivory),
          },
        ),
      ),
    ),
  );
}

/// The red stone that closes a dialog.
class CloseStone extends StatelessWidget {
  const CloseStone({super.key, this.size = 42, this.onPressed});

  final double size;

  /// By default, closes the dialog it is in.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => PressButton(
    label: 'Close',
    onPressed: onPressed ?? () => Navigator.of(context).maybePop(),
    focusRadius: size,
    builder: (context, pressed) =>
        ArtImage('ui/close${pressed ? '_down' : ''}', width: size),
  );
}

/// A stone that says On or Off.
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
  Widget build(BuildContext context) => PressButton(
    label: label,
    selected: value,
    onPressed: () => onChanged(!value),
    builder: (context, pressed) => SizedBox(
      width: 84,
      height: 46,
      child: Plate(
        'ui/${value ? 'button_gold' : 'button_dark'}${pressed ? '_down' : ''}',
        scale: 46 / 60,
        child: Label(
          value ? 'On' : 'Off',
          size: 18,
          color: value ? Palette.ink : Palette.parchment,
          weight: FontWeight.w800,
        ),
      ),
    ),
  );
}

/// A row of stones of which one is chosen.
class Segments extends StatelessWidget {
  const Segments({
    super.key,
    required this.labels,
    required this.index,
    required this.onChanged,
    this.height = 46,
  });

  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;
  final double height;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final (i, label) in labels.indexed) ...[
        if (i > 0) const SizedBox(width: 6),
        Expanded(
          child: PressButton(
            label: label,
            selected: i == index,
            onPressed: () => onChanged(i),
            builder: (context, pressed) => SizedBox(
              height: height,
              child: Plate(
                'ui/slot_square${i == index ? '_on' : ''}',
                scale: 0.62,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Label(
                    label,
                    size: 17,
                    color: i == index ? Palette.goldLight : Palette.parchment,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    ],
  );
}
