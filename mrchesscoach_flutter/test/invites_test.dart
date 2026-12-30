import 'package:flutter_test/flutter_test.dart';
import 'package:mrchesscoach_flutter/play/invites.dart';

void main() {
  String? codeOf(String link) => Invites.codeOf(Uri.parse(link));

  test('finds the code in the links of the site and of the app', () {
    expect(codeOf('https://mrchesscoach.com/play/abcd2345'), 'ABCD2345');
    expect(codeOf('mrchesscoach://play/abcd2345'), 'ABCD2345');
    expect(codeOf('http://localhost:8082/play/abcd2345?x=1'), 'ABCD2345');
  });

  test('leaves other addresses alone', () {
    expect(codeOf('https://mrchesscoach.com/'), isNull);
    expect(codeOf('https://mrchesscoach.com/play'), isNull);
    expect(codeOf('mrchesscoach://play'), isNull);
  });
}
