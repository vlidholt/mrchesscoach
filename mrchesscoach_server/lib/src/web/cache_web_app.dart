import 'package:serverpod/serverpod.dart';

/// Tells browsers and the network in front of the server how long to keep the
/// web app.
Handler cacheWebApp(Handler next) => (request) async {
  final result = await next(request);
  if (result is! Response) return result;
  if (result.statusCode != 200 && result.statusCode != 304) return result;
  final cacheControl = cacheControlFor(
    request.url,
    isHtml: result.body.bodyType?.mimeType == MimeType.html,
  );
  if (cacheControl == null) return result;
  return result.copyWith(
    headers: result.headers.transform((h) => h.cacheControl = cacheControl),
  );
};

/// How long the answer to [url] may be kept, or null for the usual rules, which
/// ask the server every time.
///
/// What `tool/pack_web.dart` gave a fingerprint can stay for good: another
/// version has another address. The page itself may be up to five minutes old,
/// and after that is shown once more while a new one is fetched. So the loading
/// screen appears at once even if the server is asleep, as it is after a while
/// without visitors. The page copes with parts that an update has replaced.
CacheControlHeader? cacheControlFor(Uri url, {required bool isHtml}) {
  if (url.path == '/' || url.path == '/index.html') {
    // With a query, someone wants a new one.
    if (url.hasQuery) return null;
    return CacheControlHeader(
      publicCache: true,
      maxAge: 0,
      sMaxAge: 300,
      staleWhileRevalidate: 7 * 24 * 3600,
    );
  }
  final hasFingerprint =
      url.queryParameters.containsKey('v') ||
      RegExp(r'\.[0-9a-f]{16}\.').hasMatch(url.path);
  // The page is also the answer to everything that does not exist.
  if (!hasFingerprint || isHtml) return null;
  return CacheControlHeader(
    publicCache: true,
    maxAge: 365 * 24 * 3600,
    immutable: true,
  );
}
