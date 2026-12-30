import 'package:dartchess/dartchess.dart';

import '../chess/chess_rules.dart';
import '../context.dart';
import '../generated/protocol.dart';
import 'coach_words.dart';
import 'move_classifier.dart';
import 'plain_words.dart';
import 'position_facts.dart';

/// Themes the coach tags explanations with. The progress screen counts them
/// to find the player's weak spots.
const coachMotifs = {
  'hangingPiece': 'Loose pieces',
  'fork': 'Forks',
  'pin': 'Pins',
  'skewer': 'Skewers',
  'discoveredAttack': 'Discovered attacks',
  'backRank': 'Back-rank weakness',
  'mateThreat': 'Mating attacks',
  'kingSafety': 'King safety',
  'trappedPiece': 'Trapped pieces',
  'overloadedPiece': 'Overloaded defenders',
  'missedCapture': 'Missed captures',
  'development': 'Development',
  'centerControl': 'The centre',
  'pawnStructure': 'Pawn structure',
  'pieceActivity': 'Piece activity',
  'endgameTechnique': 'Endgame technique',
  'trade': 'Trades',
  'other': 'Other',
};

/// How the coach should pitch its explanations.
String audienceFor(int rating) {
  if (rating < 900) {
    return 'a beginner (about $rating). Use plain words, name pieces and '
        'squares, avoid jargon, and explain one idea at a time';
  }
  if (rating < 1500) {
    return 'a club player (about $rating). Name tactics and plans '
        'by their usual names and keep it practical';
  }
  return 'a strong player (about $rating). Be precise and concise, and '
      'mention the concrete line';
}

String _system(String audience) =>
    '''
You are "Coach", the friendly, sharp chess coach in the app Mr. Chess Coach.
You talk directly to your student ("you"). The student is $audience.

Rules you always follow:
- Use ONLY the facts in the brief: the engine lines, evaluations, piece lists and computed facts. Never invent moves, pieces, squares or tactics that are not supported by the brief.
- Write moves in SAN exactly as they appear in the brief.
- Be concrete: name the piece, the square and the idea. Prefer one sharp point over several vague ones.
- Plain sentences only: no headings, no lists unless asked, no emojis.
- Be brief. Your words appear in a small speech bubble on a phone, so every word must earn its place. Short sentences, no filler, no repeating what the student can see.
- Be encouraging but honest. A blunder is a blunder; say what it allows.
- In games you are also the student's opponent: the opponent's moves are YOUR moves. Talk about them in the first person ("I played...", "my knight"), with a little warmth and humour.
- The analysis in the brief is your own judgement. Never mention Stockfish, engines, computers, AI or evaluations in numbers.''';

/// The facts about one move that every prompt shares.
class _MoveBrief {
  _MoveBrief(this.analysis) : before = positionFromFen(analysis.fenBefore) {
    final move = Move.parse(analysis.uci);
    after = move != null && before.isLegal(move) ? before.play(move) : before;
    mover = before.turn;
  }

  final MoveAnalysis analysis;
  final Position before;
  late final Position after;
  late final Side mover;

  String describe({required bool byStudent}) {
    final a = analysis;
    final who = byStudent
        ? 'The student'
        : 'You, the coach (as the student\'s opponent),';
    final buffer = StringBuffer()
      ..writeln('Position before the move (${sideName(mover)} to move):')
      ..writeln(pieceList(before))
      ..writeln('FEN: ${a.fenBefore}')
      ..writeln('Game phase: ${gamePhase(before, a.ply)}.')
      ..writeln()
      ..writeln(
        '$who, playing ${sideName(mover)}, played ${a.san}. '
        'Verdict: ${classPhrase(a.classification)}.',
      )
      ..writeln(
        '${sideName(mover)}\'s winning chances: ${a.winBefore.round()}% with '
        'best play, ${a.winAfter.round()}% after ${a.san}.',
      );
    if (a.bestSan != null && a.bestSan != a.san) {
      buffer.writeln(
        'The best move was ${a.bestSan}. Best line: '
        '${numberedLine(before, a.bestLine)}.',
      );
    } else if (a.bestLine.isNotEmpty) {
      buffer.writeln(
        '${a.san} is the best move. Main line: '
        '${numberedLine(before, a.bestLine)}.',
      );
    }
    if (a.replyLine.isNotEmpty) {
      buffer.writeln(
        'Best continuation after ${a.san}: '
        '${numberedLine(after, a.replyLine)}.',
      );
    }
    final looseAfter = loosePieces(after, mover);
    final looseBefore = loosePieces(before, mover);
    final newlyLoose = looseAfter.where((p) => !looseBefore.contains(p));
    if (newlyLoose.isNotEmpty) {
      buffer.writeln(
        'After ${a.san}, these ${sideName(mover)} pieces can be won: '
        '${newlyLoose.join(', ')}.',
      );
    }
    final targets = loosePieces(before, mover.opposite);
    if (targets.isNotEmpty) {
      buffer.writeln(
        'Before the move, these ${sideName(mover.opposite)} pieces were '
        'loose: ${targets.join(', ')}.',
      );
    }
    if (after.isCheck) buffer.writeln('${a.san} gives check.');
    return buffer.toString();
  }
}

const _explainSchema = {
  'type': 'object',
  'properties': {
    'headline': {
      'type': 'string',
      'description': 'At most 6 words, e.g. "Hangs the bishop on c4".',
    },
    'explanation': {
      'type': 'string',
      'description': '1-2 short sentences, at most 30 words.',
    },
    'lesson': {
      'type': 'string',
      'description': 'One general takeaway, at most 12 words.',
    },
    'motif': {
      'type': 'string',
      'enum': [
        'hangingPiece',
        'fork',
        'pin',
        'skewer',
        'discoveredAttack',
        'backRank',
        'mateThreat',
        'kingSafety',
        'trappedPiece',
        'overloadedPiece',
        'missedCapture',
        'development',
        'centerControl',
        'pawnStructure',
        'pieceActivity',
        'endgameTechnique',
        'trade',
        'other',
      ],
    },
  },
  'required': ['headline', 'explanation', 'lesson', 'motif'],
};

/// Writes the coach's texts. Every method falls back to a template when the
/// language model is unavailable.
class CoachWriter {
  CoachWriter(this.context, {required this.rating, this.allowModel = true});

  final CoachContext context;
  final int rating;

  /// Whether the language model may be called; templates are used if not.
  final bool allowModel;

  Future<Map<String, dynamic>?> _json({
    required String system,
    required String prompt,
    required Map<String, Object?> schema,
  }) async => allowModel
      ? CoachWords.json(context, system: system, prompt: prompt, schema: schema)
      : null;

  Future<String?> _text({
    required String system,
    required String prompt,
    List<CoachChatTurn> history = const [],
  }) async => allowModel
      ? CoachWords.text(
          context,
          system: system,
          prompt: prompt,
          history: history,
        )
      : null;

  String get _systemPrompt => _system(audienceFor(rating));

  /// Fills in headline, explanation, lesson and motif for [analysis].
  Future<MoveAnalysis> explainMove(MoveAnalysis analysis) async {
    final brief = _MoveBrief(analysis);
    final good =
        !keyClasses.contains(analysis.classification) ||
        analysis.classification == MoveClass.brilliant ||
        analysis.classification == MoveClass.great;
    final task = analysis.byPlayer
        ? (good
              ? 'Explain why ${analysis.san} is ${classPhrase(analysis.classification)}: what it achieves and what idea it follows.'
              : 'Explain why ${analysis.san} is ${classPhrase(analysis.classification)}: what concretely goes wrong (use the continuation), and what the better move ${analysis.bestSan ?? ''} would have achieved.')
        : 'Explain your own move ${analysis.san} (${classPhrase(analysis.classification)}) to the student, in the first person: what you are up to, and if it was a slip, hint how the student can punish it (use the continuation).';
    final json = await _json(
      system: _systemPrompt,
      prompt: '${brief.describe(byStudent: analysis.byPlayer)}\nTask: $task',
      schema: _explainSchema,
    );
    if (json != null) {
      return analysis.copyWith(
        headline: _clip(json['headline'] as String?, 60),
        explanation: _clip(json['explanation'] as String?, 300),
        lesson: _clip(json['lesson'] as String?, 120),
        motif: coachMotifs.containsKey(json['motif']) ? json['motif'] : 'other',
      );
    }
    final plain = PlainWords(analysis, brief.before, brief.after);
    return analysis.copyWith(
      headline: plain.headline(),
      explanation: plain.explanation(),
      lesson: _fallbackLesson(analysis),
      motif: _fallbackMotif(brief),
    );
  }

  /// A nudge for the hint ladder. [level] 1 gives the idea, 2 names the
  /// piece, 3 names the move.
  Future<CoachHint> hint({
    required Position position,
    required String bestUci,
    required List<String> bestLine,
    required int level,
  }) async {
    final move = Move.parse(bestUci) as NormalMove;
    final san = position.makeSan(move).$2;
    final square = move.from.name;
    final piece = pieceOn(position, square);
    final brief = StringBuffer()
      ..writeln('Position (${sideName(position.turn)} to move, the student):')
      ..writeln(pieceList(position))
      ..writeln(
        'Best move (SECRET): $san. Best line: ${numberedLine(position, bestLine)}.',
      )
      ..writeln(
        materialStory(
          position,
          uciLineFromSan(position, bestLine),
          position.turn,
        ),
      );
    final targets = loosePieces(position, position.turn.opposite);
    if (targets.isNotEmpty) {
      brief.writeln('Loose opponent pieces: ${targets.join(', ')}.');
    }
    final task = switch (level) {
      1 =>
        'Give a hint of one short sentence (at most 20 words) that points the student towards the idea behind the best move WITHOUT naming the move, the moving piece or its destination square. Mention the target, weakness or theme instead.',
      2 =>
        'In one short sentence (at most 20 words), tell the student that $piece is the piece to move and hint at what it should aim for, without giving the destination square.',
      _ =>
        'In one short sentence (at most 22 words), explain why $san is the best move here.',
    };
    final json = await _json(
      system: _systemPrompt,
      prompt: '$brief\nTask: $task',
      schema: const {
        'type': 'object',
        'properties': {
          'text': {'type': 'string'},
        },
        'required': ['text'],
      },
    );
    var text = _clip(json?['text'] as String?, 220);
    if (text != null && level == 1 && text.contains(san.replaceAll('+', ''))) {
      text = null; // Gave the move away; use the template instead.
    }
    text ??= switch (level) {
      1 => _fallbackIdea(position, san, targets),
      2 => 'Look at $piece. That is the piece to move.',
      _ => 'Play $san. I think it is the strongest move here.',
    };
    return CoachHint(
      level: level,
      text: text,
      square: level >= 2 ? square : null,
      uci: level >= 3 ? bestUci : null,
      san: level >= 3 ? san : null,
    );
  }

  /// Explains the opponent's [threatSan], found by letting them move twice.
  Future<String> threat({
    required Position position,
    required Position nullMovePosition,
    required String threatSan,
    required List<String> threatLine,
    required double gain,
    String? defenceSan,
  }) async {
    final opponent = position.turn.opposite;
    final brief = StringBuffer()
      ..writeln('Position (${sideName(position.turn)} to move, the student):')
      ..writeln(pieceList(position))
      ..writeln(
        'If it were ${sideName(opponent)}\'s move, they would play $threatSan '
        '(line: ${numberedLine(nullMovePosition, threatLine)}), improving '
        'their winning chances by about ${gain.round()} points.',
      )
      ..writeln(
        materialStory(
          nullMovePosition,
          uciLineFromSan(nullMovePosition, threatLine),
          opponent,
        ),
      );
    if (defenceSan != null) {
      brief.writeln(
        'The best reply for the student now: $defenceSan.',
      );
    }
    final text = await _text(
      system: _systemPrompt,
      prompt:
          '$brief\nTask: You play ${sideName(opponent)}. In at most two short sentences (at most 30 words), tell the student in the first person what you are threatening with $threatSan and what they should keep in mind to deal with it. Do not reveal the recommended move.',
    );
    return text ??
        PlainWords.threat(
          nullMovePosition,
          threatLine.isEmpty ? [threatSan] : threatLine,
        );
  }

  /// Answers a question about [position].
  Future<String> answer({
    required Position position,
    required List<String> recentSan,
    required List<({String san, int? cp, int? mate, List<String> line})> lines,
    required String question,
    required List<CoachChatTurn> history,
    Side? studentSide,
  }) async {
    final brief = StringBuffer()
      ..writeln('Current position (${sideName(position.turn)} to move):')
      ..writeln(pieceList(position))
      ..writeln('FEN: ${position.fen}')
      ..writeln('Game phase: ${gamePhase(position, recentSan.length)}.');
    if (studentSide != null) {
      brief.writeln('The student plays ${sideName(studentSide)}.');
    }
    if (recentSan.isNotEmpty) {
      brief.writeln(
        'Most recent moves: ${recentSan.skip(recentSan.length > 12 ? recentSan.length - 12 : 0).join(' ')}.',
      );
    }
    for (final (i, l) in lines.indexed) {
      final eval = l.mate != null
          ? 'mate in ${l.mate!.abs()} for ${l.mate! > 0 ? 'White' : 'Black'}'
          : '${((l.cp ?? 0) / 100).toStringAsFixed(1)} pawns (White\'s view)';
      brief.writeln(
        'Candidate line ${i + 1}: ${numberedLine(position, l.line)} — $eval.',
      );
    }
    final looseWhite = loosePieces(position, Side.white);
    final looseBlack = loosePieces(position, Side.black);
    if (looseWhite.isNotEmpty) {
      brief.writeln('Loose White pieces: ${looseWhite.join(', ')}.');
    }
    if (looseBlack.isNotEmpty) {
      brief.writeln('Loose Black pieces: ${looseBlack.join(', ')}.');
    }
    final text = await _text(
      system:
          '$_systemPrompt\n- Answer the student\'s question about the position in at most 70 words. If the question is not about chess, steer back to the game kindly.\n\nBrief:\n$brief',
      prompt: question,
      history: history,
    );
    final student = studentSide ?? position.turn;
    return text ??
        PlainWords.answer(question, position, student, [
          for (final l in lines) l.line,
        ]) ??
        _plainAnswer(position, lines, student);
  }

  /// What can be said about [position] without a language model.
  static String _plainAnswer(
    Position position,
    List<({String san, int? cp, int? mate, List<String> line})> lines,
    Side student,
  ) {
    final best = lines.firstOrNull;
    if (best == null) return 'This one is over: there is nothing left to play.';
    final mover = position.turn;
    final said = StringBuffer(
      mover == student ? 'I would play ${best.san}' : 'I like ${best.san} here',
    );
    if (best.line.length > 1) {
      final next = playLine(position, uciLineFromSan(position, [best.san]));
      final rest = numberedLine(next, best.line.skip(1).take(2).toList());
      said.write(', and then $rest');
    }
    said.write('. ');
    final cp = best.cp ?? 0;
    final ahead = sideName((best.mate ?? cp) >= 0 ? Side.white : Side.black);
    said.write(switch (cp.abs()) {
      _ when best.mate != null =>
        '$ahead has a checkmate in ${best.mate!.abs()}!',
      < 60 => 'The game is about even.',
      < 150 => '$ahead stands a little better.',
      < 400 => '$ahead is clearly better.',
      _ => '$ahead is winning.',
    });
    final loose = loosePieces(position, student);
    if (best.mate == null && loose.isNotEmpty) {
      said.write(' Keep an eye on your ${loose.first}.');
    }
    return said.toString();
  }

  /// What can be said about a finished game without a language model.
  static String plainSummary({
    required List<MoveAnalysis> moves,
    required GameStatus status,
    required double playerAccuracy,
    String? openingName,
  }) {
    final mine = moves.where((m) => m.byPlayer && !m.retracted).toList();
    int count(Set<MoveClass> classes) =>
        mine.where((m) => classes.contains(m.classification)).length;
    String moveOf(MoveAnalysis m) => '${m.ply ~/ 2 + 1}. ${m.san}';
    final slips = count(const {
      MoveClass.mistake,
      MoveClass.miss,
      MoveClass.blunder,
    });
    final worst = mine
        .where((m) => keyClasses.contains(m.classification))
        .where((m) => m.winBefore > m.winAfter && m.bestSan != null)
        .fold<MoveAnalysis?>(
          null,
          (a, b) =>
              a == null || b.winBefore - b.winAfter > a.winBefore - a.winAfter
              ? b
              : a,
        );
    final finest = mine
        .where(
          (m) => const {
            MoveClass.brilliant,
            MoveClass.great,
          }.contains(m.classification),
        )
        .firstOrNull;
    return [
      [
        switch (status) {
          GameStatus.playerWon => 'You beat me, well played!',
          GameStatus.computerWon => 'This one is mine.',
          _ => 'We share the point.',
        },
        if (openingName != null) 'We played the $openingName.',
        'You found the right idea ${playerAccuracy.round()}% of the time'
            '${slips == 0 ? ' and never slipped badly.' : '.'}',
        if (worst != null && slips > 0) 'The game turned on ${moveOf(worst)}.',
      ].join(' '),
      if (worst != null)
        '• Look at ${moveOf(worst)} again: ${worst.bestSan} was stronger.',
      if (finest != null) '• Remember ${moveOf(finest)}: that was a fine move.',
      if (slips > 0)
        '• Before you move, check what I attack and what I leave open.'
      else
        '• Keep taking your time: it shows in your moves.',
    ].join('\n');
  }

  /// A short written review of a finished game.
  Future<String?> summarize({
    required List<MoveAnalysis> moves,
    required Side studentSide,
    required String result,
    required double playerAccuracy,
    required double opponentAccuracy,
    String? openingName,
  }) async {
    final lines = <String>[];
    for (final m in moves) {
      final moveNo = '${m.ply ~/ 2 + 1}${m.ply.isEven ? '.' : '...'}';
      final tag = keyClasses.contains(m.classification)
          ? ' (${m.classification.name}; best was ${m.bestSan})'
          : '';
      lines.add('$moveNo ${m.san}$tag');
    }
    final brief =
        '''
The student played ${sideName(studentSide)}. Result: $result.
Opening: ${openingName ?? 'unknown'}.
Accuracy: student ${playerAccuracy.round()}%, you (the coach, as the opponent) ${opponentAccuracy.round()}%.
Moves (key moments tagged with the engine verdict and best move):
${lines.join(' ')}''';
    final json = await _json(
      system: _systemPrompt,
      prompt:
          '$brief\n\nTask: Write a short game summary (at most 70 words) describing how the game went and its turning point, then exactly three concrete lessons for the student (each at most 16 words).',
      schema: const {
        'type': 'object',
        'properties': {
          'summary': {'type': 'string'},
          'lessons': {
            'type': 'array',
            'items': {'type': 'string'},
          },
        },
        'required': ['summary', 'lessons'],
      },
    );
    if (json == null) return null;
    final lessons = (json['lessons'] as List? ?? []).cast<String>().take(3);
    return [
      json['summary'] as String? ?? '',
      for (final l in lessons) '• $l',
    ].join('\n');
  }

  /// Explains why [wrongSan] fails in a puzzle and what the solution does.
  Future<String> puzzleMiss({
    required Position position,
    required String wrongSan,
    required List<String> refutation,
    required String solutionSan,
    required List<String> solutionLine,
    required List<String> themes,
  }) async {
    final after = playLine(position, uciLineFromSan(position, [wrongSan]));
    final brief = StringBuffer()
      ..writeln(
        'Puzzle position (${sideName(position.turn)} to move, the student):',
      )
      ..writeln(pieceList(position))
      ..writeln('Puzzle themes: ${themes.join(', ')}.')
      ..writeln('The student tried $wrongSan.')
      ..writeln(
        refutation.isEmpty
            ? ''
            : 'Best answer to $wrongSan: ${numberedLine(after, refutation)}.',
      )
      ..writeln(
        'The solution is $solutionSan: ${numberedLine(position, solutionLine)}.',
      );
    final text = await _text(
      system: _systemPrompt,
      prompt:
          '$brief\nTask: In at most two short sentences (at most 35 words), explain why $wrongSan does not work and what idea the solution $solutionSan uses.',
    );
    return text ??
        '$wrongSan doesn\'t work here. The key move is $solutionSan: '
            '${numberedLine(position, solutionLine)}.';
  }

  // ---------------------------------------------------------------------------
  // Templates

  /// Trims [s] to at most [max] characters, preferably at the end of a
  /// sentence so that a long answer still reads as finished.
  static String? _clip(String? s, int max) {
    if (s == null) return null;
    final t = s.trim();
    if (t.isEmpty) return null;
    if (t.length <= max) return t;
    final head = t.substring(0, max);
    final end = head.lastIndexOf(RegExp(r'[.!?](\s|$)'));
    if (end >= max ~/ 2) return head.substring(0, end + 1);
    return '${t.substring(0, max - 1).trimRight()}…';
  }

  static String _fallbackLesson(MoveAnalysis a) => switch (a.classification) {
    MoveClass.blunder || MoveClass.mistake =>
      'Before every move, check what your opponent can capture or attack.',
    MoveClass.miss => 'When your opponent errs, look for forcing moves first.',
    MoveClass.brilliant ||
    MoveClass.great => 'Look for forcing moves even when they cost material.',
    _ => 'Keep developing pieces towards the centre.',
  };

  static String _fallbackMotif(_MoveBrief brief) {
    final a = brief.analysis;
    if (loosePieces(brief.after, brief.mover).length >
        loosePieces(brief.before, brief.mover).length) {
      return 'hangingPiece';
    }
    if (loosePieces(brief.before, brief.mover.opposite).isNotEmpty &&
        (a.bestSan?.contains('x') ?? false)) {
      return 'missedCapture';
    }
    return 'other';
  }

  static String _fallbackIdea(Position p, String san, List<String> targets) {
    if (san.contains('#')) {
      return 'There is a checkmate on the board. Look at every check.';
    }
    if (san.contains('+')) {
      return 'Look at forcing moves. A check is the key here.';
    }
    if (san.contains('x') && targets.isNotEmpty) {
      return 'Something is undefended: ${targets.first} looks vulnerable.';
    }
    if (san.contains('x')) {
      return 'There is material to win. Look at the captures.';
    }
    if (san.startsWith('O-O')) {
      return 'Is your king comfortable where it is? Bring it to safety.';
    }
    final move = p.parseSan(san);
    if (move is! NormalMove) return 'Find a move that creates a threat.';
    final role = p.board.pieceAt(move.from)?.role;
    final after = p.play(move);
    // Something worth more than the piece that attacks it can be chased.
    final chased = [
      for (final square in attacks(
        after.board.pieceAt(move.to)!,
        move.to,
        after.board.occupied,
      ).squares)
        if (after.board.pieceAt(square) case final piece?
            when piece.color != p.turn &&
                piece.role != Role.king &&
                (pieceValues[piece.role] ?? 0) > (pieceValues[role] ?? 0))
          '${roleName(piece.role)} on ${square.name}',
    ];
    if (chased.isNotEmpty) {
      return 'The ${chased.first} can be chased. What could attack it?';
    }
    final home = move.from.rank == (p.turn == Side.white ? 0 : 7);
    return switch (role) {
      Role.knight || Role.bishop when home =>
        'One of your pieces is still asleep at home. Wake it up!',
      Role.knight ||
      Role.bishop => 'One of your light pieces could find a better square.',
      Role.rook => 'One of your rooks could do more. Where would it be busy?',
      Role.queen => 'Your queen could do more from another square.',
      Role.king => 'Your king has a job to do here.',
      _ => 'Think about your pawns. One small step can change a lot.',
    };
  }
}

/// Converts a SAN line back to UCI (for material counting).
List<String> uciLineFromSan(Position start, List<String> sanLine) {
  final uci = <String>[];
  var position = start;
  for (final san in sanLine) {
    final move = position.parseSan(san);
    if (move == null) break;
    uci.add(move.uci);
    position = position.play(move);
  }
  return uci;
}
