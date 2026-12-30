import 'package:serverpod/serverpod.dart';

/// Gives the links of invitations a preview of their own in chats and on social
/// media. The page is the same as everywhere, only its head says other things.
Handler invitationPreview(Handler next) => (request) async {
  final code = invitationIn(request.url);
  if (code == null) return next(request);
  // Some ask for the first part of a page only, as Facebook does. They get all
  // of it, as the parts of the file are not those of the page with other words.
  final result = await next(
    request.copyWith(
      headers: request.headers.transform((h) => h.range = null),
    ),
  );
  if (result is! Response ||
      result.statusCode != 200 ||
      result.body.bodyType?.mimeType != MimeType.html) {
    return result;
  }
  return result.copyWith(
    body: Body.fromString(
      forInvitation(await result.readAsString(), code),
      mimeType: MimeType.html,
    ),
  );
};

/// The code of the invitation that [url] is the link of.
String? invitationIn(Uri url) =>
    RegExp(r'^/play/([A-Za-z0-9-]{1,40})/?$').firstMatch(url.path)?[1];

/// The [page] of the game with the words for the invitation [code]. It does not
/// tell whose it is: anyone who sees the link sees the preview.
String forInvitation(String page, String code) {
  const title = 'You are invited to a game of chess';
  final address = 'https://mrchesscoach.com/play/$code';
  var html = page.replaceFirst(
    RegExp('<title>[^<]*</title>'),
    '<title>$title</title>\n'
    // Each is for one friend only.
    '  <meta name="robots" content="noindex">',
  );
  void say(String property, String content) => html = html.replaceFirst(
    RegExp('<meta (property|name)="$property" content="[^"]*">'),
    '<meta ${property.startsWith('og:') ? 'property' : 'name'}="$property" '
    'content="$content">',
  );
  const words =
      'Your friend is waiting at the board. Take a seat and play, right in '
      'your browser.';
  say('description', words);
  say('og:title', title);
  say('og:description', words);
  say('og:url', address);
  say('og:image', 'https://mrchesscoach.com/share_invite.jpg');
  return html.replaceFirst(
    RegExp('<link rel="canonical" href="[^"]*">'),
    '<link rel="canonical" href="$address">',
  );
}
