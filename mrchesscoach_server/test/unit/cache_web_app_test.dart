import 'package:mrchesscoach_server/src/web/cache_web_app.dart';
import 'package:test/test.dart';

void main() {
  int? keeps(String path, {bool isHtml = false}) => cacheControlFor(
    Uri.parse('https://example.com$path'),
    isHtml: isHtml,
  )?.maxAge;

  const year = 365 * 24 * 3600;

  test('what carries a fingerprint stays for good', () {
    expect(keeps('/start.d63b91ec9007f7be.packed'), year);
    expect(keeps('/canvaskit/skwasm.96b1536a0573da0a.wasm.packed'), year);
    expect(
      keeps('/assets/assets/images/ui/logo.webp?v=0123456789abcdef'),
      year,
    );
  });

  test('everything else is asked for every time', () {
    expect(keeps('/assets/assets/images/ui/logo.webp'), isNull);
    expect(keeps('/assets/assets/config.json'), isNull);
    expect(keeps('/manifest.json'), isNull);
  });

  test('a part that an update has replaced does not stick as a page', () {
    expect(keeps('/start.0000000000000000.packed', isHtml: true), isNull);
    expect(keeps('/nothing?v=1', isHtml: true), isNull);
  });

  test('the page is there at once, even if the server sleeps', () {
    final page = cacheControlFor(
      Uri.parse('https://example.com/'),
      isHtml: true,
    )!;
    expect(page.maxAge, 0);
    expect(page.sMaxAge, 300);
    expect(page.staleWhileRevalidate, greaterThan(24 * 3600));
    expect(keeps('/?again=1', isHtml: true), isNull);
  });
}
