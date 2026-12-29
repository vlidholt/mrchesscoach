import 'package:flutter/material.dart';

import '../theme.dart';
import 'lettering.dart';
import 'motion.dart';

/// One place of the menu, with its icon in outline and, for the open one,
/// filled.
typedef NavItem = ({String label, IconData icon, IconData open});

/// The tab bar at the bottom of a phone. It reaches to the lower edge of the
/// screen and leaves [inset] free for the home indicator.
class BottomTabs extends StatelessWidget {
  const BottomTabs({
    super.key,
    required this.items,
    required this.index,
    required this.onChanged,
    required this.inset,
    this.raised = false,
  });

  final List<NavItem> items;
  final int index;
  final ValueChanged<int> onChanged;
  final double inset;

  /// Whether a page goes on behind the bar, which then casts a shadow on it.
  final bool raised;

  static const height = 58.0;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: const Duration(milliseconds: 220),
    decoration: BoxDecoration(
      color: const Color(0xFF181510),
      border: const Border(top: BorderSide(color: Color(0x1FFFF3DC))),
      boxShadow: [
        BoxShadow(
          color: Color.fromRGBO(0, 0, 0, raised ? 0.6 : 0),
          blurRadius: 22,
          offset: const Offset(0, -5),
        ),
      ],
    ),
    child: Padding(
      // As far from the home indicator as from the upper edge.
      padding: EdgeInsets.only(bottom: inset * 0.5),
      child: SizedBox(
        height: height,
        child: Row(
          children: [
            for (final (i, item) in items.indexed)
              Expanded(
                child: _Tab(
                  item: item,
                  open: i == index,
                  onPressed: () => onChanged(i),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

/// The same places on a wide screen: a rail at the left edge, with room for
/// [footer] at its lower end.
class SideRail extends StatelessWidget {
  const SideRail({
    super.key,
    required this.items,
    required this.index,
    required this.onChanged,
    required this.footer,
    required this.inset,
  });

  final List<NavItem> items;
  final int index;
  final ValueChanged<int> onChanged;
  final Widget footer;

  /// Free space at the left for a camera.
  final double inset;

  static const width = 84.0;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      color: Color(0xF5181510),
      border: Border(right: BorderSide(color: Color(0x1FFFF3DC))),
    ),
    child: SafeArea(
      left: false,
      right: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(inset, 6, 0, 6),
        child: SizedBox(
          width: width,
          child: LayoutBuilder(
            builder: (context, c) {
              final tab = (c.maxHeight * 0.155).clamp(50.0, 76.0);
              return Column(
                children: [
                  if (c.maxHeight > 520) const SizedBox(height: 14),
                  for (final (i, item) in items.indexed)
                    SizedBox(
                      height: tab,
                      width: width,
                      child: _Tab(
                        item: item,
                        open: i == index,
                        onPressed: () => onChanged(i),
                      ),
                    ),
                  const Spacer(),
                  footer,
                ],
              );
            },
          ),
        ),
      ),
    ),
  );
}

class _Tab extends StatelessWidget {
  const _Tab({required this.item, required this.open, required this.onPressed});

  final NavItem item;
  final bool open;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => PressButton(
    label: item.label,
    selected: open,
    onPressed: onPressed,
    builder: (context, pressed) => SizedBox.expand(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Bump(
            trigger: open,
            child: Icon(
              open ? item.open : item.icon,
              size: 25,
              color: open ? Palette.goldBright : Palette.muted,
            ),
          ),
          const SizedBox(height: 3),
          Label(
            item.label,
            size: 13,
            color: open ? Palette.goldBright : Palette.muted,
            weight: open ? FontWeight.w700 : FontWeight.w500,
          ),
        ],
      ),
    ),
  );
}
