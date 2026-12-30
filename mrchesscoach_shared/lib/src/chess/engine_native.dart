import 'dart:io';
import 'dart:math';

import 'package:stockfish_dart/stockfish_dart.dart';

export 'package:stockfish_dart/stockfish_dart.dart'
    show
        CentipawnScore,
        MateScore,
        Position,
        SearchInfo,
        SearchLimits,
        Side,
        Stockfish,
        StockfishOptions,
        StrengthLimit,
        UciMove;

/// Starts the one engine that a process can have.
Future<Stockfish> startEngine() => Stockfish.start(
  options: StockfishOptions(
    threads: max(1, min(4, Platform.numberOfProcessors ~/ 2)),
    hashMb: 64,
  ),
);
