import 'package:serverpod/serverpod.dart';

/// Tells Apple's devices that the links of invitations belong to the app, so
/// they open there where it is installed. Apple reads it when the app is
/// installed, and only takes it as JSON.
class AppLinksRoute extends WidgetRoute {
  static const address = '/.well-known/apple-app-site-association';

  /// The team and the bundle id of the apps for the iPhone and the Mac.
  static const app = '95FQ9YK474.com.viktorious.mrchesscoach';

  @override
  Future<WebWidget> build(Session session, Request request) async => JsonWidget(
    object: {
      'applinks': {
        'details': [
          {
            'appIDs': [app],
            'components': [
              {'/': '/play/*', 'comment': 'Invitations'},
            ],
          },
        ],
      },
    },
  );
}
