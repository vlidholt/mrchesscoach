import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'chess_board.dart';
import 'opposite.dart';
import 'puzzle_hero.dart';

/// Sees to it that every picture of the game is there before it starts.
abstract final class Pictures {
  static const _folder = 'assets/images/';

  /// In a browser the pictures come over the network, like the game itself.
  /// This waits for all of them, so that none turns up late; the page keeps
  /// them (see `web/index.html`). An installed app has them already.
  static Future<void> fetch(ValueChanged<double> progress) async {
    if (!kIsWeb) return;
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final all = [
      for (final path in manifest.listAssets())
        if (path.startsWith(_folder)) path,
    ];
    var done = 0;
    await Future.wait([
      for (final path in all)
        () async {
          try {
            await rootBundle.load(path);
          } catch (error) {
            // It is asked for again where it is needed.
            debugPrint('Could not fetch $path: $error');
          }
          progress(++done / all.length);
        }(),
    ]);
  }

  /// Decodes the first page. Only this is waited for: decoded, the pictures are
  /// large, and all of them at once would hold up the start for seconds.
  static Future<void> prepareHome(BuildContext context) =>
      _decode(context, [...Opposite.pictures, ...Library.pictures]);

  /// Decodes what is likely next, while the first page shows.
  static Future<void> prepareRest(BuildContext context) =>
      _decode(context, [...PuzzleHero.pictures, ...allBoardAssets]);

  static Future<void> _decode(
    BuildContext context,
    Iterable<String> paths,
  ) => Future.wait([
    for (final path in paths)
      precacheImage(
        AssetImage(path),
        context,
        onError: (error, _) => debugPrint('Could not read $path: $error'),
      ),
  ]);
}
