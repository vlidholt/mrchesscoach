import 'package:flutter/material.dart';

import '../theme.dart';
import 'art.dart';
import 'motion.dart';
import 'surface.dart';

/// How a game ended: over the whole screen, on ivory paper, with light behind
/// it if there is something to celebrate.
class ResultCard extends StatelessWidget {
  const ResultCard({
    super.key,
    required this.title,
    required this.reason,
    required this.onClose,
    required this.children,
    this.celebrate = false,
    this.medal,
    this.medalLabel,
  });

  final String title;
  final String reason;

  /// Puts the card away to see the board.
  final VoidCallback onClose;
  final List<Widget> children;
  final bool celebrate;

  /// The picture of a trophy that was won.
  final String? medal;
  final String? medalLabel;

  @override
  Widget build(BuildContext context) {
    final low = MediaQuery.sizeOf(context).height < 560;
    final medal = this.medal;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onClose,
      child: CustomPaint(
        painter: const _Veil(),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: low && medal != null ? 560 : 380,
              ),
              child: PopIn(
                from: 0.7,
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.topCenter,
                  children: [
                    if (celebrate)
                      const Positioned(top: -120, child: Rays(size: 400)),
                    Panel.dialog(
                      child: SizedBox(
                        width: double.infinity,
                        child: _content(low),
                      ),
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: OnPaper(child: CloseStone(onPressed: onClose)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _content(bool low) {
    final trophy = medal == null
        ? null
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: low ? 150 : 172,
                child: Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [
                    const ArtImage('ui/glow_soft', height: 190),
                    PopIn(
                      from: 0.2,
                      delay: const Duration(milliseconds: 450),
                      child: ArtImage(medal!, height: low ? 146 : 168),
                    ),
                  ],
                ),
              ),
              if (medalLabel case final label?)
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: Typo.plain(18, color: Palette.ink),
                ),
            ],
          );
    final words = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(title, style: Typo.title(40, color: Palette.ink)),
        ),
        if (reason.isNotEmpty)
          Text(
            reason,
            textAlign: TextAlign.center,
            style: Typo.body(15, color: Palette.inkMuted),
          ),
        if (trophy != null && !low) ...[const SizedBox(height: 6), trophy],
        const SizedBox(height: 18),
        ...children,
      ],
    );
    return trophy != null && low
        ? Row(
            children: [
              Expanded(flex: 4, child: trophy),
              const SizedBox(width: 12),
              Expanded(flex: 6, child: words),
            ],
          )
        : words;
  }
}

/// Darkens everything behind the card, also the edges of the screen that the
/// page itself keeps clear.
class _Veil extends CustomPainter {
  const _Veil();

  @override
  void paint(Canvas canvas, Size size) => canvas.drawRect(
    (Offset.zero & size).inflate(200),
    Paint()..color = Palette.veil,
  );

  @override
  bool shouldRepaint(_Veil old) => false;
}
