import 'package:mrchesscoach_server/coach.dart';
import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

/// The names players show, and a simple filter for what they write.
abstract final class PlayerNames {
  static const _maxLength = 18;

  /// Coarse words, matched within words after undoing simple disguises.
  static const _within = [
    'fuck', 'shit', 'cunt', 'nigger', 'nigga', 'faggot', 'whore', 'bitch',
    'asshole', 'motherf', 'wanker', 'retard', 'hitler', 'nazi', 'porn', //
  ];

  /// Short ones, matched only as whole words.
  static const _whole = [
    'ass', 'cock', 'dick', 'fag', 'slut', 'rape', 'rapist', 'kys', 'cum', //
  ];

  static Future<void> set(Session session, UuidValue userId, String raw) async {
    final name = raw.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (name.length < 2 || name.length > _maxLength) {
      throw ChessGameException(
        message: 'A name has 2 to $_maxLength characters.',
      );
    }
    if (!RegExp(r"^[\p{L}\p{N} ._'-]+$", unicode: true).hasMatch(name) ||
        !RegExp(r'\p{L}', unicode: true).hasMatch(name)) {
      throw ChessGameException(message: 'Use letters and numbers.');
    }
    final plain = name.toLowerCase().replaceAll(RegExp('[^a-z]'), '');
    if (masked(name) != name ||
        const {
          'coach',
          'mrchesscoach',
          'mrcoach',
          'chesscoach',
          'admin',
        }.contains(plain)) {
      throw ChessGameException(message: 'Please pick another name.');
    }
    final profile = await of(session, userId);
    if (profile == null) {
      await PlayerProfile.db.insertRow(
        session,
        PlayerProfile(userId: userId, name: name),
      );
    } else {
      await PlayerProfile.db.updateRow(session, profile.copyWith(name: name));
    }
  }

  static Future<PlayerProfile?> of(Session session, UuidValue userId) =>
      PlayerProfile.db.findFirstRow(
        session,
        where: (t) => t.userId.equals(userId),
      );

  /// [text] with coarse words replaced by asterisks. Punctuation around a word
  /// stays.
  static String masked(String text) => text.replaceAllMapped(
    RegExp(r'[^\s.,!?;:](\S*[^\s.,!?;:])?'),
    (match) {
      final word = match[0]!;
      final plain = word
          .toLowerCase()
          .replaceAll('0', 'o')
          .replaceAll('1', 'i')
          .replaceAll('3', 'e')
          .replaceAll('4', 'a')
          .replaceAll('5', 's')
          .replaceAll(r'$', 's')
          .replaceAll('@', 'a')
          .replaceAll(RegExp('[^a-z]'), '');
      final coarse = _within.any(plain.contains) || _whole.contains(plain);
      return coarse ? '*' * word.length : word;
    },
  );
}
