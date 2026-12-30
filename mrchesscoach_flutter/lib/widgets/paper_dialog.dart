import 'package:flutter/material.dart';
import 'package:mrchesscoach_client/mrchesscoach_client.dart';

import '../coach_client.dart';
import '../theme.dart';
import 'fx.dart';
import 'surface.dart';

/// A dialog on ivory paper, with one headline. It only
/// scrolls when a keyboard leaves too little room.
class PaperDialog extends StatelessWidget {
  /// Closes the window of [context] with [result], after waiting for something.
  /// The player may have closed it by then, or something may lie on top of it:
  /// no other page goes away in its place.
  static void close<T>(BuildContext context, [T? result]) {
    if (!context.mounted) return;
    final route = ModalRoute.of(context);
    if (route == null || !route.isActive) return;
    final navigator = Navigator.of(context);
    route.isCurrent
        ? navigator.pop(result)
        : navigator.removeRoute(route, result);
  }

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
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    // On an upright phone it is a sheet that comes from below and can be
    // pulled down again.
    final sheet = size.width < Breakpoints.tablet && size.height > size.width;
    final content = Panel.dialog(
      padding: EdgeInsets.fromLTRB(22, sheet && closable ? 10 : 24, 22, 22),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (sheet && closable)
            Container(
              width: 38,
              height: 5,
              margin: const EdgeInsets.only(bottom: 13),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(3),
                color: const Color(0x332A2219),
              ),
            ),
          Flexible(
            child: SingleChildScrollView(
              child: SizedBox(
                width: double.infinity,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 30),
                      child: Text(
                        title,
                        textAlign: TextAlign.center,
                        style: Typo.title(26, color: Palette.ink),
                      ),
                    ),
                    const SizedBox(height: 12),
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
    );
    final whole = Stack(
      children: [
        content,
        if (closable)
          const Positioned(
            top: 8,
            right: 8,
            child: OnPaper(child: CloseStone()),
          ),
      ],
    );
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      alignment: sheet ? Alignment.bottomCenter : Alignment.center,
      insetPadding: sheet
          ? const EdgeInsets.fromLTRB(8, 40, 8, 8)
          : const EdgeInsets.symmetric(horizontal: 14, vertical: 20),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: sheet ? 480 : width),
        child: !sheet
            ? whole
            : Entrance(
                offset: const Offset(0, 90),
                duration: const Duration(milliseconds: 380),
                child: closable
                    ? Dismissible(
                        key: const ValueKey('sheet'),
                        direction: DismissDirection.down,
                        onDismissed: (_) => Navigator.of(context).pop(),
                        child: whole,
                      )
                    : whole,
              ),
      ),
    );
  }
}

/// Fields and links on paper.
ThemeData paperTheme(BuildContext context) {
  OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: BorderSide(color: color, width: width),
  );
  return ThemeData(
    brightness: Brightness.light,
    fontFamily: Typo.text,
    colorScheme: const ColorScheme.light(
      primary: Color(0xFF7A5A22),
      onPrimary: Palette.paper,
      surface: Palette.paper,
      onSurface: Palette.ink,
      error: Color(0xFFA83A2A),
    ),
    inputDecorationTheme: InputDecorationTheme(
      hintStyle: TextStyle(
        color: Palette.ink.withValues(alpha: 0.42),
        fontWeight: FontWeight.w500,
      ),
      filled: true,
      fillColor: const Color(0xFFF1E6CB),
      enabledBorder: border(const Color(0x332A2219), 1),
      focusedBorder: border(Palette.goldDeep, 2),
      errorBorder: border(const Color(0xFFA83A2A), 1.5),
      focusedErrorBorder: border(const Color(0xFFA83A2A), 2),
    ),
  );
}

/// What to tell the player about [error].
String messageOf(Object error) => switch (error) {
  ChessGameException(:final message) => message,
  _ when isOffline(error) => 'You are offline. Check your connection.',
  _ => 'That did not work. Try again.',
};
