import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

/// The invitation whose link opened the app: `https://mrchesscoach.com/play/CODE`
/// on the web and where the system hands such links to the app, and
/// `mrchesscoach://play/CODE` everywhere else.
class Invites extends ChangeNotifier {
  Invites._();
  static final instance = Invites._();

  String? _code;
  StreamSubscription<Uri>? _links;

  void start() {
    if (kIsWeb) {
      _follow(Uri.base);
      return;
    }
    try {
      _links = AppLinks().uriLinkStream.listen(
        _follow,
        onError: (Object error) => debugPrint('No links: $error'),
      );
    } catch (error) {
      debugPrint('No links: $error');
    }
  }

  void _follow(Uri link) {
    if (codeOf(link) case final code?) {
      _code = code;
      notifyListeners();
    }
  }

  /// The code in [link], if it is an invitation.
  static String? codeOf(Uri link) {
    final parts = [
      if (link.scheme == 'mrchesscoach') link.host,
      ...link.pathSegments,
    ].where((part) => part.isNotEmpty).toList();
    final at = parts.indexOf('play');
    return at >= 0 && at + 1 < parts.length
        ? parts[at + 1].toUpperCase()
        : null;
  }

  /// Whether this is a browser on a device that there is an app for.
  static bool get appCanOpen =>
      kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.macOS ||
          defaultTargetPlatform == TargetPlatform.iOS);

  /// Goes on with the invitation [code] in the app, if it is installed.
  static Future<void> openInApp(String code) => launchUrl(
    Uri.parse('mrchesscoach://play/$code'),
    webOnlyWindowName: '_self',
  );

  /// Hands the invitation over, once.
  String? take() {
    final code = _code;
    _code = null;
    return code;
  }

  @override
  void dispose() {
    unawaited(_links?.cancel());
    super.dispose();
  }
}
