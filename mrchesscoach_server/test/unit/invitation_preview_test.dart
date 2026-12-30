import 'dart:io';

import 'package:mrchesscoach_server/src/web/invitation_preview.dart';
import 'package:test/test.dart';

void main() {
  final page = File(
    '../mrchesscoach_flutter/web/index.html',
  ).readAsStringSync();

  /// What a chat reads for [property], which must be there once.
  String said(String html, String property) => RegExp(
    '<meta (?:property|name)="$property" content="([^"]*)">',
  ).allMatches(html).single[1]!;

  test('Given the page when it is shared then it has a preview', () {
    expect(said(page, 'og:title'), isNotEmpty);
    expect(said(page, 'og:url'), 'https://mrchesscoach.com/');
    expect(said(page, 'description').length, inInclusiveRange(70, 160));
    final picture = Uri.parse(said(page, 'og:image'));
    expect(picture.host, 'mrchesscoach.com');
    expect(
      File('../mrchesscoach_flutter/web${picture.path}').existsSync(),
      isTrue,
    );
  });

  test('Given an invitation when it is shared then the preview says so', () {
    final html = forInvitation(page, 'abcd2345');
    for (final property in ['description', 'og:title', 'og:description']) {
      expect(said(html, property), isNot(said(page, property)));
    }
    expect(said(html, 'og:title'), contains('invited'));
    expect(said(html, 'og:url'), 'https://mrchesscoach.com/play/abcd2345');
    expect(said(html, 'robots'), 'noindex');
    final picture = Uri.parse(said(html, 'og:image'));
    expect(picture.path, '/share_invite.jpg');
    expect(
      File('../mrchesscoach_flutter/web${picture.path}').existsSync(),
      isTrue,
    );
    // The game itself is the same.
    expect(
      html.substring(html.indexOf('<style>')),
      page.substring(page.indexOf('<style>')),
    );
  });

  test('Given other addresses when asked for a code then there is none', () {
    expect(invitationIn(Uri.parse('https://a.com/play/abcd2345')), 'abcd2345');
    expect(invitationIn(Uri.parse('https://a.com/')), isNull);
    expect(invitationIn(Uri.parse('https://a.com/play/')), isNull);
    expect(invitationIn(Uri.parse('https://a.com/play/a%22%3E%3Cb')), isNull);
  });
}
