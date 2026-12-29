import '../game/chess_model.dart';

/// What the player has to do in a [RulesStep].
enum Goal {
  /// Land on every star.
  stars,

  /// Take every black piece.
  takeAll,

  /// Take something without being taken.
  takeSafely,

  /// Attack the king, without being taken.
  check,

  /// Get the own king out of check.
  escape,

  /// End the game.
  mate,

  /// Play one of the moves of [RulesStep.answers].
  move,
}

/// One small task on the board. The player is always White.
class RulesStep {
  const RulesStep({
    required this.fen,
    required this.goal,
    required this.task,
    required this.say,
    required this.done,
    required this.solution,
    this.stars = '',
    this.first,
    this.only,
    this.answers = '',
    this.wrong,
  });

  final String fen;
  final Goal goal;

  /// The task in a few words, always in sight.
  final String task;

  /// What the coach teaches, and says when it is done.
  final String say;
  final String done;

  /// What he says to a move that is not the answer.
  final String? wrong;

  /// Moves that do it, for "Show me".
  final String solution;

  /// Squares with a star.
  final String stars;

  /// A move of the coach before the player's turn.
  final String? first;

  /// The only kind of piece that may move, if others stand on the board.
  final Role? only;

  /// Every right move, if there is more than the [solution].
  final String answers;
}

/// A chapter of the rules: a few tasks about one thing.
class RulesLesson {
  const RulesLesson({
    required this.id,
    required this.title,
    required this.piece,
    required this.steps,
  });

  /// The server keeps the finished lessons under these names.
  final String id;
  final String title;

  /// The piece in the picture.
  final Role piece;
  final List<RulesStep> steps;
}

/// All the rules of chess, for someone who has never played.
const rulesLessons = [
  RulesLesson(
    id: 'rook',
    title: 'The rook',
    piece: Role.rook,
    steps: [
      RulesStep(
        fen: '8/8/8/8/8/8/4R3/8 w',
        goal: Goal.stars,
        stars: 'e7',
        task: 'Take the rook to the star',
        say:
            'This is the rook. It moves in a straight line, as far as it '
            'likes. Tap it, then tap the star.',
        done: 'Straight to the star. You are a natural!',
        solution: 'e2e7',
      ),
      RulesStep(
        fen: '8/8/8/8/8/8/1R6/8 w',
        goal: Goal.stars,
        stars: 'b6 g6',
        task: 'Collect both stars',
        say: 'Sideways is straight, too. Up, down, left, right: all fine.',
        done: 'Very tidy.',
        solution: 'b2b6 b6g6',
      ),
      RulesStep(
        fen: '8/8/8/8/8/P7/8/R7 w',
        goal: Goal.stars,
        stars: 'a6',
        only: Role.rook,
        task: 'Find a way round',
        say: 'A rook cannot jump. Your own pawn is in the way, so go round it.',
        done: 'A little detour never hurt a rook.',
        solution: 'a1b1 b1b6 b6a6',
      ),
    ],
  ),
  RulesLesson(
    id: 'bishop',
    title: 'The bishop',
    piece: Role.bishop,
    steps: [
      RulesStep(
        fen: '8/8/8/8/8/8/8/2B5 w',
        goal: Goal.stars,
        stars: 'f4',
        task: 'Take the bishop to the star',
        say: 'The bishop only moves diagonally, as far as he likes.',
        done: 'Smooth as butter.',
        solution: 'c1f4',
      ),
      RulesStep(
        fen: '8/8/8/8/8/8/1B6/8 w',
        goal: Goal.stars,
        stars: 'e5 h2',
        task: 'Collect both stars',
        say: 'He may turn a corner, but that takes another move.',
        done: 'You see the diagonals already.',
        solution: 'b2e5 e5h2',
      ),
      RulesStep(
        fen: '8/8/8/8/8/8/8/2B2B2 w',
        goal: Goal.stars,
        stars: 'g5 b5',
        task: 'One star for each bishop',
        say:
            'A bishop stays on his colour for life. That is why you get two: '
            'one for the light squares, one for the dark.',
        done: 'Together they see the whole board.',
        solution: 'c1g5 f1b5',
      ),
    ],
  ),
  RulesLesson(
    id: 'queen',
    title: 'The queen',
    piece: Role.queen,
    steps: [
      RulesStep(
        fen: '8/8/8/8/8/8/8/3Q4 w',
        goal: Goal.stars,
        stars: 'd7 h3',
        task: 'Collect both stars',
        say:
            'The queen is the strongest piece. She moves like a rook and a '
            'bishop in one.',
        done: 'Majestic.',
        solution: 'd1d7 d7h3',
      ),
      RulesStep(
        fen: '8/8/8/4p3/3r4/8/8/Q7 w',
        goal: Goal.stars,
        stars: 'h8',
        task: 'Reach the star safely',
        say:
            'Now I have pieces, too. Never stop where I can take you. My rook '
            'watches its row and its column.',
        done: 'Not a scratch on her crown.',
        solution: 'a1a8 a8h8',
      ),
    ],
  ),
  RulesLesson(
    id: 'king',
    title: 'The king',
    piece: Role.king,
    steps: [
      RulesStep(
        fen: '8/8/8/8/8/3K4/8/8 w',
        goal: Goal.stars,
        stars: 'e4 f5',
        task: 'Collect both stars',
        say:
            'The king takes one step at a time, in any direction. He is slow, '
            'but he is the whole game: lose him and you lose.',
        done: 'A king never hurries.',
        solution: 'd3e4 e4f5',
      ),
      RulesStep(
        fen: '8/b7/8/8/8/8/3K4/8 w',
        goal: Goal.stars,
        stars: 'e4',
        task: 'Slip past my bishop',
        say:
            'The king may never step where I could take him. My bishop guards '
            'a long diagonal. Can you cross it?',
        done: 'Right between its fingers!',
        solution: 'd2d3 d3e4',
      ),
    ],
  ),
  RulesLesson(
    id: 'knight',
    title: 'The knight',
    piece: Role.knight,
    steps: [
      RulesStep(
        fen: '8/8/8/8/8/8/8/1N6 w',
        goal: Goal.stars,
        stars: 'c3 d5',
        task: 'Collect both stars',
        say:
            'The knight jumps in the shape of an L: two squares straight, '
            'then one to the side.',
        done: 'Hop, hop. You have it.',
        solution: 'b1c3 c3d5',
      ),
      RulesStep(
        fen: '8/8/8/8/8/8/PPPP4/1N6 w',
        goal: Goal.stars,
        stars: 'c3 e4',
        only: Role.knight,
        task: 'Jump over the pawns',
        say: 'He is the only one who may jump over other pieces. Try it!',
        done: 'Walls mean nothing to a knight.',
        solution: 'b1c3 c3e4',
      ),
      RulesStep(
        fen: '8/8/8/8/3N4/8/8/8 w',
        goal: Goal.stars,
        stars: 'd5',
        task: 'Reach the star next door',
        say:
            'A riddle: the star is right next door, yet the knight needs '
            'three jumps. Take your time.',
        done: 'Splendid! That puzzles grown-ups.',
        solution: 'd4c2 c2e3 e3d5',
      ),
    ],
  ),
  RulesLesson(
    id: 'pawn',
    title: 'The pawn',
    piece: Role.pawn,
    steps: [
      RulesStep(
        fen: '8/8/8/8/8/8/4P3/8 w',
        goal: Goal.stars,
        stars: 'e4 e5',
        task: 'Collect both stars',
        say:
            'Pawns walk forward, one step at a time. Only from their first '
            'square may they take two. They never go back.',
        done: 'Small steps, great courage.',
        solution: 'e2e4 e4e5',
      ),
      RulesStep(
        fen: '8/8/8/3n4/4P3/8/8/8 w',
        goal: Goal.takeAll,
        task: 'Take my knight',
        say:
            'Pawns are odd: they walk straight but take diagonally, one step '
            'forward. Take my knight!',
        done: 'Ouch. My poor knight.',
        solution: 'e4d5',
      ),
      RulesStep(
        fen: '8/8/8/5r2/4n3/3p4/4P3/8 w',
        goal: Goal.takeAll,
        task: 'Take all three pieces',
        say: 'Now one brave pawn against three. Take them all.',
        done: 'What a pawn! I would not want to meet it at night.',
        solution: 'e2d3 d3e4 e4f5',
      ),
    ],
  ),
  RulesLesson(
    id: 'taking',
    title: 'Taking pieces',
    piece: Role.knight,
    steps: [
      RulesStep(
        fen: '8/8/8/8/1R4b1/8/8/8 w',
        goal: Goal.takeAll,
        task: 'Take my bishop',
        say:
            'To take a piece, move onto its square. It leaves the board for '
            'good. You never have to take, but it is often nice.',
        done: 'And off it goes.',
        solution: 'b4g4',
      ),
      RulesStep(
        fen: '3r4/3n4/8/8/3R2b1/8/8/8 w',
        goal: Goal.takeSafely,
        task: 'Take the piece that is not guarded',
        say:
            'Look before you take! One of my two pieces is guarded: if you '
            'take it, I take back.',
        done: 'A free bishop. Well spotted.',
        solution: 'd4g4',
      ),
      RulesStep(
        fen: '8/8/3q4/2p3r1/4N3/8/8/8 w',
        goal: Goal.move,
        task: 'Take the most valuable piece',
        say:
            'Pieces have a worth: pawn 1, knight and bishop 3, rook 5, '
            'queen 9. Take the best one.',
        done: 'My queen! You learn fast.',
        wrong: 'You can do better. Which of my pieces is worth the most?',
        solution: 'e4d6',
      ),
    ],
  ),
  RulesLesson(
    id: 'check',
    title: 'Check!',
    piece: Role.queen,
    steps: [
      RulesStep(
        fen: '4k3/8/8/8/8/8/8/R7 w',
        goal: Goal.check,
        task: 'Attack my king',
        say:
            'When you attack the king, that is check. Give me check with your '
            'rook.',
        done: 'Check! Now I have to do something about it.',
        solution: 'a1e1',
      ),
      RulesStep(
        fen: '6k1/8/8/8/4N3/8/8/8 w',
        goal: Goal.check,
        task: 'Give check with the knight',
        say: 'Any piece can give check. Where must the knight jump?',
        done: 'A knight out of nowhere. Lovely.',
        solution: 'e4f6',
      ),
      RulesStep(
        fen: '4k3/8/8/8/8/8/8/3Q4 w',
        goal: Goal.check,
        task: 'Give check from a safe distance',
        say:
            'Careful: a king can take, too, if you come too close. Give check '
            'from a safe distance.',
        done: 'Close enough to bother me, far enough to be safe.',
        solution: 'd1h5',
      ),
    ],
  ),
  RulesLesson(
    id: 'escape',
    title: 'Out of check',
    piece: Role.king,
    steps: [
      RulesStep(
        fen: '4r3/8/8/8/8/8/8/4K3 w',
        goal: Goal.escape,
        task: 'Step out of check',
        say:
            'Now I give check. You must answer it at once. The first way: '
            'move your king out of the line.',
        done: 'Phew. That was the first way.',
        solution: 'e1d1',
      ),
      RulesStep(
        fen: '6k1/8/8/8/3B4/8/6PP/4r2K w',
        goal: Goal.escape,
        task: 'Block the check',
        say:
            'Here your king has nowhere to go. The second way: put a piece in '
            'between.',
        done: 'A bishop makes a fine shield.',
        solution: 'd4g1',
      ),
      RulesStep(
        fen: '6k1/8/8/B7/8/8/6PP/4r2K w',
        goal: Goal.escape,
        task: 'Take the attacker',
        say: 'The third way is the best one: take the piece that gives check!',
        done: 'Move, block or take. Remember those three.',
        solution: 'a5e1',
      ),
    ],
  ),
  RulesLesson(
    id: 'mate',
    title: 'Checkmate',
    piece: Role.king,
    steps: [
      RulesStep(
        fen: '6k1/5ppp/8/8/8/8/8/4R1K1 w',
        goal: Goal.mate,
        task: 'Checkmate in 1',
        say:
            'Check with no way out is checkmate, and it wins the game. My '
            'king is stuck behind his own pawns...',
        done: 'Checkmate! That is how you win at chess.',
        solution: 'e1e8',
      ),
      RulesStep(
        fen: '4k3/R7/8/8/8/8/8/1R4K1 w',
        goal: Goal.mate,
        task: 'Checkmate in 1',
        say: 'One rook already shuts me in. What can the other one do?',
        done: 'Two rooks, like a pair of scissors.',
        solution: 'b1b8',
      ),
      RulesStep(
        fen: '6k1/1Q6/5K2/8/8/8/8/8 w',
        goal: Goal.mate,
        task: 'Checkmate in 1',
        say:
            'The queen may come very close, if your king guards her. Then I '
            'cannot take her.',
        done: 'Beautiful teamwork. I am out of moves.',
        solution: 'b7g7',
      ),
    ],
  ),
  RulesLesson(
    id: 'castling',
    title: 'Castling',
    piece: Role.rook,
    steps: [
      RulesStep(
        fen: '4k3/8/8/8/8/8/5PPP/4K2R w K -',
        goal: Goal.move,
        task: 'Castle: king two squares right',
        say:
            'Once in a game, king and rook move together. The king goes two '
            'squares towards the rook, and the rook hops over him.',
        done: 'Safe and sound behind his pawns.',
        wrong: 'Close! Move the king two squares to the right.',
        solution: 'e1g1',
      ),
      RulesStep(
        fen: '4k3/8/8/8/8/8/PPP5/R3K3 w Q -',
        goal: Goal.move,
        task: 'Castle to the other side',
        say: 'It works on the left as well: again two squares for the king.',
        done: 'Both sides are good homes for a king.',
        wrong: 'Move the king two squares to the left.',
        solution: 'e1c1',
      ),
      RulesStep(
        fen: '4kr2/8/8/8/8/8/PPP3PP/R3K2R w KQ -',
        goal: Goal.move,
        task: 'Castle where it is allowed',
        say:
            'King and rook must not have moved yet, nothing may stand between '
            'them, and the king may not pass a square I attack.',
        done: 'Right. On the other side my rook was watching.',
        wrong: 'I would like you to castle. Which side is safe?',
        solution: 'e1c1',
      ),
    ],
  ),
  RulesLesson(
    id: 'promotion',
    title: 'A pawn grows up',
    piece: Role.pawn,
    steps: [
      RulesStep(
        fen: '8/4P3/8/8/8/8/8/8 w',
        goal: Goal.move,
        task: 'Reach the last row',
        say:
            'A pawn that reaches the far side turns into another piece. You '
            'choose! Most people take a queen.',
        done: 'From pawn to royalty. What a career!',
        solution: 'e7e8q',
        answers: 'e7e8q e7e8r e7e8b e7e8n',
      ),
      RulesStep(
        fen: '8/2q1P1k1/8/8/8/8/8/8 w',
        goal: Goal.move,
        task: 'Attack king and queen at once',
        say:
            'Sometimes a queen is not the best choice. Which piece would '
            'attack my king and my queen together?',
        done: 'A knight! I must save my king, and you take my queen.',
        wrong: 'Good, but there is better. Think of the one that jumps.',
        solution: 'e7e8n',
      ),
    ],
  ),
  RulesLesson(
    id: 'passing',
    title: 'Taking in passing',
    piece: Role.pawn,
    steps: [
      RulesStep(
        fen: '8/3p4/8/4P3/8/8/8/8 b',
        first: 'd7d5',
        goal: Goal.move,
        task: 'Take my pawn in passing',
        say:
            'The oddest rule of all. If my pawn runs past yours with a double '
            'step, you may take it as if it had made only one.',
        done: 'Only right away, though. One move later it is too late.',
        wrong: 'Move your pawn diagonally, behind mine.',
        solution: 'e5d6',
      ),
    ],
  ),
  RulesLesson(
    id: 'draw',
    title: 'Beware the draw',
    piece: Role.queen,
    steps: [
      RulesStep(
        fen: '7k/8/5K2/8/8/8/8/6Q1 w',
        goal: Goal.mate,
        task: 'Checkmate in 1, not a draw',
        say:
            'If I cannot move but am not in check, it is a draw: stalemate. '
            'What a pity that would be! Give checkmate instead.',
        done:
            'Checkmate, not stalemate. A game is also drawn if the same '
            'position comes up three times.',
        solution: 'g1g7',
      ),
    ],
  ),
  RulesLesson(
    id: 'opening',
    title: 'Your first moves',
    piece: Role.king,
    steps: [
      RulesStep(
        fen: 'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq -',
        goal: Goal.move,
        task: 'Put a pawn in the middle',
        say:
            'This is how every game begins, and White starts. First: put the '
            'pawn before your king or queen in the middle.',
        done: 'That makes room for your pieces.',
        wrong: 'Allowed, but try a big step with a pawn in the middle.',
        solution: 'e2e4',
        answers: 'e2e4 d2d4',
      ),
      RulesStep(
        fen: 'rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPP1PPP/RNBQKBNR w KQkq -',
        goal: Goal.move,
        task: 'Bring out a knight',
        say: 'Second: wake up your knights. They love the middle.',
        done: 'Good horse.',
        wrong: 'Not yet. Jump towards the middle with a knight.',
        solution: 'g1f3',
        answers: 'g1f3 b1c3',
      ),
      RulesStep(
        fen: 'r1bqkbnr/pppp1ppp/2n5/4p3/4P3/5N2/PPPP1PPP/RNBQKB1R w KQkq -',
        goal: Goal.move,
        task: 'Bring out the bishop',
        say: 'Third: the bishop beside your king. A long diagonal suits him.',
        done: 'And now nothing stands between king and rook...',
        wrong: 'The bishop beside your king, please. Give him a long view.',
        solution: 'f1c4',
        answers: 'f1c4 f1b5',
      ),
      RulesStep(
        fen: 'r1bqk1nr/pppp1ppp/2n5/2b1p3/2B1P3/5N2/PPPP1PPP/RNBQK2R w KQkq -',
        goal: Goal.move,
        task: 'Bring your king to safety',
        say: 'Fourth: castle, and your king is safe. You know how.',
        done: 'Perfect. You are ready for a real game!',
        wrong: 'Castle first: the king two squares to the right.',
        solution: 'e1g1',
      ),
    ],
  ),
];
