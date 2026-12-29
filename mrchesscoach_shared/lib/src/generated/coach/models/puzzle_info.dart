/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:mrchesscoach_shared/mrchesscoach_shared.dart' as _ipxd6h6s;
import 'package:serverpod_serialization/serverpod_serialization.dart' as _iss;

/// A puzzle as sent to the app. The solution stays on the server.
abstract class PuzzleInfo
    implements _iss.SerializableModel, _iss.ProtocolSerialization {
  PuzzleInfo._({
    required this.id,
    required this.fen,
    required this.setupMove,
    required this.rating,
    required this.themes,
    required this.solutionMoves,
    required this.legalMoves,
    required this.playerRating,
    this.setName,
    this.mateIn,
    this.level,
    bool? daily,
  }) : daily = daily ?? false;

  factory PuzzleInfo({
    required String id,
    required String fen,
    required String setupMove,
    required int rating,
    required List<String> themes,
    required int solutionMoves,
    required Map<String, String> legalMoves,
    required int playerRating,
    String? setName,
    int? mateIn,
    int? level,
    bool? daily,
  }) = _PuzzleInfoImpl;

  factory PuzzleInfo.fromJson(Map<String, dynamic> jsonSerialization) {
    return PuzzleInfo(
      id: jsonSerialization['id'] as String,
      fen: jsonSerialization['fen'] as String,
      setupMove: jsonSerialization['setupMove'] as String,
      rating: jsonSerialization['rating'] as int,
      themes: _ipxd6h6s.Protocol().deserialize<List<String>>(
        jsonSerialization['themes'],
      ),
      solutionMoves: jsonSerialization['solutionMoves'] as int,
      legalMoves: _ipxd6h6s.Protocol().deserialize<Map<String, String>>(
        jsonSerialization['legalMoves'],
      ),
      playerRating: jsonSerialization['playerRating'] as int,
      setName: jsonSerialization['setName'] as String?,
      mateIn: jsonSerialization['mateIn'] as int?,
      level: jsonSerialization['level'] as int?,
      daily: jsonSerialization['daily'] == null
          ? null
          : _iss.BoolJsonExtension.fromJson(jsonSerialization['daily']),
    );
  }

  String id;

  /// The position before the opponent's setup move.
  String fen;

  /// The opponent's move that sets up the puzzle (UCI).
  String setupMove;

  int rating;

  List<String> themes;

  /// Number of moves the solver has to find.
  int solutionMoves;

  /// Legal moves after the setup move, UCI to SAN.
  Map<String, String> legalMoves;

  /// The player's puzzle rating when the puzzle was served.
  int playerRating;

  /// A friendly name for the set the puzzle came from, e.g. "Forks".
  String? setName;

  /// Moves to checkmate if that is the goal, null for other tactics.
  int? mateIn;

  /// The level on the ladder of [mateIn], if it was played from there.
  int? level;

  /// The puzzle of the day.
  bool daily;

  /// Returns a shallow copy of this [PuzzleInfo]
  /// with some or all fields replaced by the given arguments.
  @_iss.useResult
  PuzzleInfo copyWith({
    String? id,
    String? fen,
    String? setupMove,
    int? rating,
    List<String>? themes,
    int? solutionMoves,
    Map<String, String>? legalMoves,
    int? playerRating,
    String? setName,
    int? mateIn,
    int? level,
    bool? daily,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PuzzleInfo',
      'id': id,
      'fen': fen,
      'setupMove': setupMove,
      'rating': rating,
      'themes': themes.toJson(),
      'solutionMoves': solutionMoves,
      'legalMoves': legalMoves.toJson(),
      'playerRating': playerRating,
      if (setName != null) 'setName': setName,
      if (mateIn != null) 'mateIn': mateIn,
      if (level != null) 'level': level,
      'daily': daily,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PuzzleInfo',
      'id': id,
      'fen': fen,
      'setupMove': setupMove,
      'rating': rating,
      'themes': themes.toJson(),
      'solutionMoves': solutionMoves,
      'legalMoves': legalMoves.toJson(),
      'playerRating': playerRating,
      if (setName != null) 'setName': setName,
      if (mateIn != null) 'mateIn': mateIn,
      if (level != null) 'level': level,
      'daily': daily,
    };
  }

  @override
  String toString() {
    return _iss.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _PuzzleInfoImpl extends PuzzleInfo {
  _PuzzleInfoImpl({
    required String id,
    required String fen,
    required String setupMove,
    required int rating,
    required List<String> themes,
    required int solutionMoves,
    required Map<String, String> legalMoves,
    required int playerRating,
    String? setName,
    int? mateIn,
    int? level,
    bool? daily,
  }) : super._(
         id: id,
         fen: fen,
         setupMove: setupMove,
         rating: rating,
         themes: themes,
         solutionMoves: solutionMoves,
         legalMoves: legalMoves,
         playerRating: playerRating,
         setName: setName,
         mateIn: mateIn,
         level: level,
         daily: daily,
       );

  /// Returns a shallow copy of this [PuzzleInfo]
  /// with some or all fields replaced by the given arguments.
  @_iss.useResult
  @override
  PuzzleInfo copyWith({
    String? id,
    String? fen,
    String? setupMove,
    int? rating,
    List<String>? themes,
    int? solutionMoves,
    Map<String, String>? legalMoves,
    int? playerRating,
    Object? setName = _Undefined,
    Object? mateIn = _Undefined,
    Object? level = _Undefined,
    bool? daily,
  }) {
    return PuzzleInfo(
      id: id ?? this.id,
      fen: fen ?? this.fen,
      setupMove: setupMove ?? this.setupMove,
      rating: rating ?? this.rating,
      themes: themes ?? this.themes.map((e0) => e0).toList(),
      solutionMoves: solutionMoves ?? this.solutionMoves,
      legalMoves:
          legalMoves ??
          this.legalMoves.map(
            (
              key0,
              value0,
            ) => MapEntry(
              key0,
              value0,
            ),
          ),
      playerRating: playerRating ?? this.playerRating,
      setName: setName is String? ? setName : this.setName,
      mateIn: mateIn is int? ? mateIn : this.mateIn,
      level: level is int? ? level : this.level,
      daily: daily ?? this.daily,
    );
  }
}
