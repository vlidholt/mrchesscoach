import 'package:serverpod/serverpod.dart';

class AppConfigWidget extends JsonWidget {
  final String apiUrl;

  AppConfigWidget({
    required this.apiUrl,
  }) : super(object: {'apiUrl': apiUrl});
}

class AppConfigRoute extends WidgetRoute {
  @override
  Future<WebWidget> build(Session session, Request request) async {
    final config = session.serverpod.config.apiServer;
    return AppConfigWidget(
      apiUrl: Uri(
        scheme: config.publicScheme,
        host: config.publicHost,
        // Without a port of its own, as when another project holds it, the
        // server only knows it once it runs.
        port: config.publicPort == 0
            ? session.serverpod.server.port
            : config.publicPort,
      ).toString(),
    );
  }
}
