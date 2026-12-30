import 'package:flutter_test/flutter_test.dart';
import 'package:mrchesscoach_client/mrchesscoach_client.dart';
import 'package:mrchesscoach_flutter/coach_client.dart';

void main() {
  test('Knows a lost connection from a refusal', () {
    expect(isOffline(const ServerpodClientNetworkException('x')), isTrue);
    expect(
      isOffline(ServerpodClientUnknownHttpException('x', 503)),
      isTrue,
    );
    expect(isOffline(ChessGameException(message: 'No')), isFalse);
  });

  test(
    'Without a network it says so, and tells who wanted something',
    () async {
      var missed = 0;
      final client = CoachClient('http://localhost:1/')
        ..unplugged = true
        ..onMissed = () => missed++;
      addTearDown(client.close);
      expect(client.offline.value, isFalse);
      await expectLater(client.game.levels(), throwsA(anything));
      expect(client.offline.value, isTrue);
      expect(missed, 1);
      expect(await client.isReachable(), isFalse);
    },
  );
}
