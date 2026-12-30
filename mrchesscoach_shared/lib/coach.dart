/// The coach himself: the rules, his play, his verdicts, the puzzles, the
/// lessons and the player's statistics. The rules count in 64 bits, so in a
/// browser this has to run as WebAssembly, never as JavaScript.
library;

export 'mrchesscoach_shared.dart';
export 'src/chess/chess_engine.dart';
export 'src/chess/chess_rules.dart';
export 'src/chess/games.dart';
export 'src/chess/levels.dart';
export 'src/coach/coach.dart';
export 'src/coach/coach_writer.dart';
export 'src/coach/content/catalog.dart';
export 'src/coach/content/content_types.dart';
export 'src/coach/content/lessons.dart';
export 'src/coach/content/openings.dart';
export 'src/coach/game_coach.dart';
export 'src/coach/learn.dart';
export 'src/coach/move_classifier.dart';
export 'src/coach/opening_book.dart';
export 'src/coach/position_facts.dart';
export 'src/coach/progress.dart';
export 'src/coach/puzzles.dart';
export 'src/coach/stats_service.dart';
export 'src/context.dart';
export 'src/sync/sync.dart';
