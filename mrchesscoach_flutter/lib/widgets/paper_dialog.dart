import 'package:flutter/material.dart';
import 'package:mrchesscoach_client/mrchesscoach_client.dart';

import '../theme.dart';

/// A dialog on ivory paper in a walnut frame, with one headline. It only
/// scrolls when a keyboard leaves too little room.
class PaperDialog extends StatelessWidget {
  const PaperDialog({
    super.key,
    required this.title,
    required this.child,
    this.width = 400,
    this.closable = true,
    this.footer,
  });

  final String title;
  final Widget child;
  final double width;
  final bool closable;

  /// Stays below what scrolls.
  final Widget? footer;

  @override
  Widget build(BuildContext context) => Dialog(
    backgroundColor: Colors.transparent,
    elevation: 0,
    insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 20),
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: width),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Panel.dialog(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: SingleChildScrollView(
                    child: SizedBox(
                      width: double.infinity,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 26),
                            child: Text(
                              title,
                              textAlign: TextAlign.center,
                              style: Typo.title(28, color: Palette.ink),
                            ),
                          ),
                          const SizedBox(height: 10),
                          child,
                        ],
                      ),
                    ),
                  ),
                ),
                if (footer case final footer?) ...[
                  const SizedBox(height: 12),
                  footer,
                ],
              ],
            ),
          ),
          if (closable)
            const Positioned(top: -8, right: -8, child: CloseStone()),
        ],
      ),
    ),
  );
}

/// Fields and links on paper.
ThemeData paperTheme(BuildContext context) {
  OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(10),
    borderSide: BorderSide(color: color, width: width),
  );
  return ThemeData(
    brightness: Brightness.light,
    fontFamily: Typo.family,
    colorScheme: const ColorScheme.light(
      primary: Color(0xFF7A5A22),
      onPrimary: Palette.paper,
      surface: Palette.paper,
      onSurface: Palette.ink,
      error: Color(0xFFA83A2A),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFFF1E6CB),
      enabledBorder: border(Palette.goldDeep, 1),
      focusedBorder: border(Palette.goldDeep, 2),
      errorBorder: border(const Color(0xFFA83A2A), 1.5),
      focusedErrorBorder: border(const Color(0xFFA83A2A), 2),
    ),
  );
}

/// What to tell the player about [error].
String messageOf(Object error) => switch (error) {
  ChessGameException(:final message) => message,
  _ => 'I cannot reach the club right now.',
};
