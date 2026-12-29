import 'package:flutter/material.dart';

import '../theme.dart';
import 'art.dart';
import 'lettering.dart';
import 'motion.dart';

/// One place of the menu.
typedef NavItem = ({String label, String picture});

/// The tab bar at the bottom of a phone. It reaches to the lower edge of the
/// screen and leaves [inset] free for the home indicator.
class BottomTabs extends StatelessWidget {
  const BottomTabs({
    super.key,
    required this.items,
    required this.index,
    required this.onChanged,
    required this.inset,
  });

  final List<NavItem> items;
  final int index;
  final ValueChanged<int> onChanged;
  final double inset;

  static const height = 58.0;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      color: Color(0xF5181510),
      border: Border(top: BorderSide(color: Color(0x1FFFF3DC))),
    ),
    child: Padding(
      padding: EdgeInsets.only(bottom: inset * 0.7),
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

  /// Takes the colour out of the pictures that are not open.
  static const _grey = ColorFilter.matrix(<double>[
    0.36, 0.42, 0.12, 0, 6, //
    0.32, 0.42, 0.12, 0, 4, //
    0.28, 0.38, 0.12, 0, 0, //
    0, 0, 0, 0.75, 0, //
  ]);
  static const _full = ColorFilter.matrix(<double>[
    1, 0, 0, 0, 0, //
    0, 1, 0, 0, 0, //
    0, 0, 1, 0, 0, //
    0, 0, 0, 1, 0, //
  ]);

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
            child: ColorFiltered(
              colorFilter: open ? _full : _grey,
              child: ArtImage(item.picture, height: 28),
            ),
          ),
          const SizedBox(height: 3),
          Label(
            item.label,
            size: 13.5,
            color: open ? Palette.goldBright : Palette.muted,
            weight: open ? FontWeight.w800 : FontWeight.w700,
          ),
        ],
      ),
    ),
  );
}
