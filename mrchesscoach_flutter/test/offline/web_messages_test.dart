import 'package:flutter_test/flutter_test.dart';
import 'package:mrchesscoach_client/mrchesscoach_client.dart' show UuidValue;
import 'package:mrchesscoach_flutter/offline/web_messages.dart';
import 'package:mrchesscoach_shared/mrchesscoach_shared.dart';

void main() {
  Map<String, dynamic> send(Map<String, dynamic> args) {
    final (id, what, read) = WebMessages.readRequest(
      WebMessages.request(7, 'call', args),
    );
    expect((id, what), (7, 'call'));
    return read();
  }

  T receive<T>(Object? result) {
    final (id, read) = WebMessages.readAnswer(WebMessages.answer(7, result));
    expect(id, 7);
    return read<T>();
  }

  test('Given the arguments of a call when they reach the worker then they '
      'have kept their types', () {
    final args =
        send({
              'method': 'ask',
              'args': {
                'level': 2,
                'coachEnabled': true,
                'color': PlayerColor.white,
                'recentSan': ['e4', 'e5'],
                'history': [CoachChatTurn(fromCoach: false, text: 'Why?')],
              },
            })['args']
            as Map;
    expect(args['level'], 2);
    expect(args['coachEnabled'], isTrue);
    expect(args['color'], PlayerColor.white);
    expect(List<String>.from(args['recentSan'] as List), ['e4', 'e5']);
    final history = List<CoachChatTurn>.from(args['history'] as List);
    expect(history.single.text, 'Why?');
  });

  test('Given the data of a player when it goes to the worker and back then '
      'nothing is missing', () {
    final data = WebMessages.nothing()
      ..levels = [
        MateLevelResult(
          userId: UuidValue.fromString('00000000-0000-4000-8000-000000000001'),
          mateIn: 2,
          level: 5,
          stars: 3,
        ),
      ];
    expect((send({'data': data})['data'] as PlayerData).levels.single.stars, 3);
    expect(receive<PlayerData>(data).levels.single.level, 5);
  });

  test('Given results of a call when they come back then they fit the '
      'call', () {
    expect(receive<String?>(null), isNull);
    receive<void>(null);
    expect(receive<String>('Hi'), 'Hi');
    expect(
      receive<List<ChessLevel>>([
        ChessLevel(index: 0, name: 'Novice', description: '', rating: 400),
      ]).single.rating,
      400,
    );
  });

  test('Given a call that failed when the answer is read then it throws what '
      'the coach threw', () {
    Matcher fails(Matcher error) => throwsA(error);
    final (_, refused) = WebMessages.readAnswer(
      WebMessages.failure(1, ChessGameException(message: 'Not now')),
    );
    expect(
      () => refused<ChessGame>(),
      fails(isA<ChessGameException>().having((e) => e.message, '', 'Not now')),
    );
    final (_, broken) = WebMessages.readAnswer(
      WebMessages.failure(1, StateError('Oh')),
    );
    expect(() => broken<ChessGame>(), fails(isA<StateError>()));
  });
}
