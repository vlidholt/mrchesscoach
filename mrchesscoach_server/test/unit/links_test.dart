import 'package:mrchesscoach_server/src/play/match_service.dart';
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

void main() {
  final web = ServerConfig(
    port: 8082,
    publicScheme: 'http',
    publicHost: 'localhost',
    publicPort: 8082,
  );

  test('Given the live game when inviting then the link is on its site', () {
    expect(
      MatchService.inviteUrl(web, 'abcd2345', live: true),
      'https://mrchesscoach.com/play/abcd2345',
    );
  });

  test('Given a local server when inviting then the link leads to it', () {
    expect(
      MatchService.inviteUrl(web, 'abcd2345'),
      'http://localhost:8082/play/abcd2345',
    );
  });
}
