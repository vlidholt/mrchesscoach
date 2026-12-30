import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mrchesscoach_flutter/widgets/art.dart';
import 'package:mrchesscoach_flutter/widgets/logo_reveal.dart';
import 'package:mrchesscoach_flutter/widgets/logo_stage.dart';

void main() {
  final whole = GlobalKey();

  /// A small lobby: a page with the logo, one with PUZZLES, one without.
  Widget lobby(int page) => MaterialApp(
    home: RepaintBoundary(
      key: whole,
      child: LogoStage(
        shows: page < 2,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 260),
          child: KeyedSubtree(
            key: ValueKey(page),
            child: Stack(
              children: [
                if (page == 0)
                  const Positioned(
                    left: 100,
                    top: 100,
                    child: LogoSlot(width: 300),
                  ),
                if (page == 1)
                  const Positioned(
                    left: 40,
                    top: 20,
                    child: LogoSlot(width: 150, puzzles: true),
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  /// Around everything that is painted.
  Future<Rect> painted(WidgetTester tester) async {
    final boundary =
        whole.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    return (await tester.runAsync(() async {
      final image = await boundary.toImage();
      final data = (await image.toByteData(
        format: ui.ImageByteFormat.rawRgba,
      ))!;
      var all = Rect.zero;
      for (var y = 0; y < image.height; y += 2) {
        for (var x = 0; x < image.width; x += 2) {
          if (data.getUint8((y * image.width + x) * 4 + 3) < 128) continue;
          final here = Rect.fromLTWH(x.toDouble(), y.toDouble(), 2, 2);
          all = all.isEmpty ? here : all.expandToInclude(here);
        }
      }
      image.dispose();
      return all;
    }))!;
  }

  testWidgets('one logo glides from page to page, whole all the way', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await LogoReveal.load();
      await Art.prepare(['ui/puzzles_tag']);
    });
    await tester.pumpWidget(lobby(0));
    await tester.pump(const Duration(seconds: 1));
    final play = await painted(tester);
    expect(play.left, closeTo(100, 12));
    expect(play.width, closeTo(300, 20));

    // It does not start over, and is there in every frame.
    await tester.pumpWidget(lobby(1));
    await tester.pump();
    expect((await painted(tester)).left, closeTo(play.left, 4));
    var width = play.width;
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 60));
      final now = await painted(tester);
      expect(now.width, inInclusiveRange(130, width + 4));
      // The logo with or without PUZZLES, never a piece of it.
      expect(
        now.height / now.width,
        inInclusiveRange(
          LogoReveal.shape - 0.06,
          LogoSlot.puzzlesShape + 0.06,
        ),
      );
      width = now.width;
    }
    await tester.pump(const Duration(seconds: 1));
    final puzzles = await painted(tester);
    expect(puzzles.left, closeTo(40, 8));
    expect(puzzles.width, closeTo(150, 12));

    // It goes for a page without one, and comes back.
    await tester.pumpWidget(lobby(2));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(await painted(tester), Rect.zero);
    await tester.pumpWidget(lobby(1));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect((await painted(tester)).width, closeTo(puzzles.width, 4));
    await tester.pumpWidget(const SizedBox());
  });
}
