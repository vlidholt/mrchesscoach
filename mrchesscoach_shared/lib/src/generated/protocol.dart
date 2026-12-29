/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: dead_code, unnecessary_type_check

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:mrchesscoach_shared/mrchesscoach_shared.dart' as _ipxd6h6s;
import 'package:serverpod_database/serverpod_database.dart' as _isd;
import 'package:serverpod_serialization/serverpod_serialization.dart' as _iss;
import 'chess/models/chess_game.dart' as _i12dxgql;
import 'chess/models/chess_game_exception.dart' as _iyb3pwfo;
import 'chess/models/chess_level.dart' as _iv62pu31;
import 'chess/models/coach_trophy.dart' as _iwfh3mco;
import 'chess/models/game_end_reason.dart' as _iiyw6cwk;
import 'chess/models/game_status.dart' as _iu58arqx;
import 'chess/models/player_color.dart' as _i43bi8bp;
import 'coach/models/coach_chat_turn.dart' as _iefime6r;
import 'coach/models/coach_hint.dart' as _i62wcpvj;
import 'coach/models/coach_recommendation.dart' as _i07e05jx;
import 'coach/models/daily_result.dart' as _i7d1mmud;
import 'coach/models/game_review.dart' as _iq7ezsqy;
import 'coach/models/game_summary.dart' as _iw7xoepe;
import 'coach/models/lesson_info.dart' as _i9cvgeji;
import 'coach/models/lesson_progress.dart' as _iv2n46oe;
import 'coach/models/mate_ladder.dart' as _ieoopjt8;
import 'coach/models/mate_level_result.dart' as _i4fcdyba;
import 'coach/models/mistake_drill.dart' as _ivloy9zq;
import 'coach/models/mistake_drill_result.dart' as _itry22ja;
import 'coach/models/move_analysis.dart' as _i54knsp5;
import 'coach/models/move_class.dart' as _ixbtpo4c;
import 'coach/models/opening_course_info.dart' as _iwec8a2i;
import 'coach/models/opening_step.dart' as _ini0nuhb;
import 'coach/models/opening_summary.dart' as _icil087y;
import 'coach/models/player_progress.dart' as _i2ix780o;
import 'coach/models/player_stats.dart' as _ifxq8anc;
import 'coach/models/puzzle_attempt.dart' as _i1k6u0te;
import 'coach/models/puzzle_hint.dart' as _ism7wbwz;
import 'coach/models/puzzle_home.dart' as _ip9tnwjn;
import 'coach/models/puzzle_info.dart' as _iomh00t2;
import 'coach/models/puzzle_move_result.dart' as _i6m2zlnv;
import 'coach/models/puzzle_theme.dart' as _ioaslfri;
import 'coach/models/theme_stat.dart' as _ialbwhzf;
import 'coach/models/threat_insight.dart' as _iomnox31;
import 'sync/models/player_data.dart' as _imxihikg;
export 'chess/models/chess_game.dart';
export 'chess/models/chess_game_exception.dart';
export 'chess/models/chess_level.dart';
export 'chess/models/coach_trophy.dart';
export 'chess/models/game_end_reason.dart';
export 'chess/models/game_status.dart';
export 'chess/models/player_color.dart';
export 'coach/models/coach_chat_turn.dart';
export 'coach/models/coach_hint.dart';
export 'coach/models/coach_recommendation.dart';
export 'coach/models/daily_result.dart';
export 'coach/models/game_review.dart';
export 'coach/models/game_summary.dart';
export 'coach/models/lesson_info.dart';
export 'coach/models/lesson_progress.dart';
export 'coach/models/mate_ladder.dart';
export 'coach/models/mate_level_result.dart';
export 'coach/models/mistake_drill.dart';
export 'coach/models/mistake_drill_result.dart';
export 'coach/models/move_analysis.dart';
export 'coach/models/move_class.dart';
export 'coach/models/opening_course_info.dart';
export 'coach/models/opening_step.dart';
export 'coach/models/opening_summary.dart';
export 'coach/models/player_progress.dart';
export 'coach/models/player_stats.dart';
export 'coach/models/puzzle_attempt.dart';
export 'coach/models/puzzle_hint.dart';
export 'coach/models/puzzle_home.dart';
export 'coach/models/puzzle_info.dart';
export 'coach/models/puzzle_move_result.dart';
export 'coach/models/puzzle_theme.dart';
export 'coach/models/theme_stat.dart';
export 'coach/models/threat_insight.dart';
export 'sync/models/player_data.dart';

class Protocol extends _isd.DatabaseSerializationManager
    implements _isd.DatabaseProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._();

  final Set<_iss.SerializationManager> _hostProtocols = {};

  @override
  _iss.ProtocolDeserialization get deserializationMetadata =>
      _iss.ProtocolDeserialization.cached(
        this,
        types: const [
          _iss.getType<_i12dxgql.ChessGame>,
          _iss.getType<_iyb3pwfo.ChessGameException>,
          _iss.getType<_iv62pu31.ChessLevel>,
          _iss.getType<_iwfh3mco.CoachTrophy>,
          _iss.getType<_iiyw6cwk.GameEndReason>,
          _iss.getType<_iu58arqx.GameStatus>,
          _iss.getType<_i43bi8bp.PlayerColor>,
          _iss.getType<_iefime6r.CoachChatTurn>,
          _iss.getType<_i62wcpvj.CoachHint>,
          _iss.getType<_i07e05jx.CoachRecommendation>,
          _iss.getType<_i7d1mmud.DailyResult>,
          _iss.getType<_iq7ezsqy.GameReview>,
          _iss.getType<_iw7xoepe.GameSummary>,
          _iss.getType<_i9cvgeji.LessonInfo>,
          _iss.getType<_iv2n46oe.LessonProgress>,
          _iss.getType<_ieoopjt8.MateLadder>,
          _iss.getType<_i4fcdyba.MateLevelResult>,
          _iss.getType<_ivloy9zq.MistakeDrill>,
          _iss.getType<_itry22ja.MistakeDrillResult>,
          _iss.getType<_i54knsp5.MoveAnalysis>,
          _iss.getType<_ixbtpo4c.MoveClass>,
          _iss.getType<_iwec8a2i.OpeningCourseInfo>,
          _iss.getType<_ini0nuhb.OpeningStep>,
          _iss.getType<_icil087y.OpeningSummary>,
          _iss.getType<_i2ix780o.PlayerProgress>,
          _iss.getType<_ifxq8anc.PlayerStats>,
          _iss.getType<_i1k6u0te.PuzzleAttempt>,
          _iss.getType<_ism7wbwz.PuzzleHint>,
          _iss.getType<_ip9tnwjn.PuzzleHome>,
          _iss.getType<_iomh00t2.PuzzleInfo>,
          _iss.getType<_i6m2zlnv.PuzzleMoveResult>,
          _iss.getType<_ioaslfri.PuzzleTheme>,
          _iss.getType<_ialbwhzf.ThemeStat>,
          _iss.getType<_iomnox31.ThreatInsight>,
          _iss.getType<_imxihikg.PlayerData>,
          _iss.getType<_i12dxgql.ChessGame?>,
          _iss.getType<_iyb3pwfo.ChessGameException?>,
          _iss.getType<_iv62pu31.ChessLevel?>,
          _iss.getType<_iwfh3mco.CoachTrophy?>,
          _iss.getType<_iiyw6cwk.GameEndReason?>,
          _iss.getType<_iu58arqx.GameStatus?>,
          _iss.getType<_i43bi8bp.PlayerColor?>,
          _iss.getType<_iefime6r.CoachChatTurn?>,
          _iss.getType<_i62wcpvj.CoachHint?>,
          _iss.getType<_i07e05jx.CoachRecommendation?>,
          _iss.getType<_i7d1mmud.DailyResult?>,
          _iss.getType<_iq7ezsqy.GameReview?>,
          _iss.getType<_iw7xoepe.GameSummary?>,
          _iss.getType<_i9cvgeji.LessonInfo?>,
          _iss.getType<_iv2n46oe.LessonProgress?>,
          _iss.getType<_ieoopjt8.MateLadder?>,
          _iss.getType<_i4fcdyba.MateLevelResult?>,
          _iss.getType<_ivloy9zq.MistakeDrill?>,
          _iss.getType<_itry22ja.MistakeDrillResult?>,
          _iss.getType<_i54knsp5.MoveAnalysis?>,
          _iss.getType<_ixbtpo4c.MoveClass?>,
          _iss.getType<_iwec8a2i.OpeningCourseInfo?>,
          _iss.getType<_ini0nuhb.OpeningStep?>,
          _iss.getType<_icil087y.OpeningSummary?>,
          _iss.getType<_i2ix780o.PlayerProgress?>,
          _iss.getType<_ifxq8anc.PlayerStats?>,
          _iss.getType<_i1k6u0te.PuzzleAttempt?>,
          _iss.getType<_ism7wbwz.PuzzleHint?>,
          _iss.getType<_ip9tnwjn.PuzzleHome?>,
          _iss.getType<_iomh00t2.PuzzleInfo?>,
          _iss.getType<_i6m2zlnv.PuzzleMoveResult?>,
          _iss.getType<_ioaslfri.PuzzleTheme?>,
          _iss.getType<_ialbwhzf.ThemeStat?>,
          _iss.getType<_iomnox31.ThreatInsight?>,
          _iss.getType<_imxihikg.PlayerData?>,
          _iss.getType<List<String>>,
          _iss.getType<Map<String, String>>,
          _iss.getType<Map<String, String>?>,
          _iss.getType<List<_ipxd6h6s.MoveAnalysis>>,
          _iss.getType<List<int>>,
          _iss.getType<Map<String, int>>,
          _iss.getType<List<double>>,
          _iss.getType<List<_ipxd6h6s.OpeningStep>>,
          _iss.getType<List<_ipxd6h6s.ThemeStat>>,
          _iss.getType<List<_ipxd6h6s.CoachRecommendation>>,
          _iss.getType<List<_ipxd6h6s.MateLadder>>,
          _iss.getType<List<String>?>,
          _iss.getType<List<_ipxd6h6s.ChessGame>>,
          _iss.getType<List<_ipxd6h6s.CoachTrophy>>,
          _iss.getType<List<_ipxd6h6s.LessonProgress>>,
          _iss.getType<List<_ipxd6h6s.MateLevelResult>>,
          _iss.getType<List<_ipxd6h6s.DailyResult>>,
          _iss.getType<List<_ipxd6h6s.PuzzleAttempt>>,
        ],
        modules: const [],
        classNames: const [
          'ChessGame',
          'ChessGameException',
          'ChessLevel',
          'CoachTrophy',
          'GameEndReason',
          'GameStatus',
          'PlayerColor',
          'CoachChatTurn',
          'CoachHint',
          'CoachRecommendation',
          'DailyResult',
          'GameReview',
          'GameSummary',
          'LessonInfo',
          'LessonProgress',
          'MateLadder',
          'MateLevelResult',
          'MistakeDrill',
          'MistakeDrillResult',
          'MoveAnalysis',
          'MoveClass',
          'OpeningCourseInfo',
          'OpeningStep',
          'OpeningSummary',
          'PlayerProgress',
          'PlayerStats',
          'PuzzleAttempt',
          'PuzzleHint',
          'PuzzleHome',
          'PuzzleInfo',
          'PuzzleMoveResult',
          'PuzzleTheme',
          'ThemeStat',
          'ThreatInsight',
          'PlayerData',
        ],
      );

  static List<_isd.TableDefinition> get targetTableDefinitions =>
      _ownTableDefinitions;

  static List<_isd.TableDefinition> get _ownTableDefinitions => [
    _isd.TableDefinition(
      name: 'chess_game',
      dartName: 'ChessGame',
      schema: 'public',
      module: 'mrchesscoach',
      columns: [
        _isd.ColumnDefinition(
          name: 'id',
          columnType: _isd.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isd.ColumnDefinition(
          name: 'userId',
          columnType: _isd.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
        _isd.ColumnDefinition(
          name: 'level',
          columnType: _isd.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isd.ColumnDefinition(
          name: 'playerColor',
          columnType: _isd.ColumnType.text,
          isNullable: false,
          dartType: 'mrchesscoach_shared:PlayerColor',
        ),
        _isd.ColumnDefinition(
          name: 'moves',
          columnType: _isd.ColumnType.json,
          isNullable: false,
          dartType: 'List<String>',
        ),
        _isd.ColumnDefinition(
          name: 'sanMoves',
          columnType: _isd.ColumnType.json,
          isNullable: false,
          dartType: 'List<String>',
        ),
        _isd.ColumnDefinition(
          name: 'fen',
          columnType: _isd.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isd.ColumnDefinition(
          name: 'status',
          columnType: _isd.ColumnType.text,
          isNullable: false,
          dartType: 'mrchesscoach_shared:GameStatus',
        ),
        _isd.ColumnDefinition(
          name: 'endReason',
          columnType: _isd.ColumnType.text,
          isNullable: true,
          dartType: 'mrchesscoach_shared:GameEndReason?',
        ),
        _isd.ColumnDefinition(
          name: 'evalCp',
          columnType: _isd.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isd.ColumnDefinition(
          name: 'evalMate',
          columnType: _isd.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isd.ColumnDefinition(
          name: 'hintsUsed',
          columnType: _isd.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _isd.ColumnDefinition(
          name: 'takebacks',
          columnType: _isd.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _isd.ColumnDefinition(
          name: 'coachEnabled',
          columnType: _isd.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'true',
        ),
        _isd.ColumnDefinition(
          name: 'startFen',
          columnType: _isd.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isd.ColumnDefinition(
          name: 'lessonId',
          columnType: _isd.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isd.ColumnDefinition(
          name: 'awaitingDecision',
          columnType: _isd.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
        _isd.ColumnDefinition(
          name: 'retries',
          columnType: _isd.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _isd.ColumnDefinition(
          name: 'helpUsed',
          columnType: _isd.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
        _isd.ColumnDefinition(
          name: 'analysisCache',
          columnType: _isd.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isd.ColumnDefinition(
          name: 'createdAt',
          columnType: _isd.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
        _isd.ColumnDefinition(
          name: 'updatedAt',
          columnType: _isd.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isd.IndexDefinition(
          indexName: 'chess_game_user_idx',
          tableSpace: null,
          elements: [
            _isd.IndexElementDefinition(
              type: _isd.IndexElementDefinitionType.column,
              definition: 'userId',
            ),
            _isd.IndexElementDefinition(
              type: _isd.IndexElementDefinitionType.column,
              definition: 'status',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isd.TableDefinition(
      name: 'coach_trophy',
      dartName: 'CoachTrophy',
      schema: 'public',
      module: 'mrchesscoach',
      columns: [
        _isd.ColumnDefinition(
          name: 'id',
          columnType: _isd.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isd.ColumnDefinition(
          name: 'userId',
          columnType: _isd.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
        _isd.ColumnDefinition(
          name: 'level',
          columnType: _isd.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isd.ColumnDefinition(
          name: 'gameId',
          columnType: _isd.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isd.ColumnDefinition(
          name: 'moves',
          columnType: _isd.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isd.ColumnDefinition(
          name: 'wonAt',
          columnType: _isd.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isd.IndexDefinition(
          indexName: 'coach_trophy_idx',
          tableSpace: null,
          elements: [
            _isd.IndexElementDefinition(
              type: _isd.IndexElementDefinitionType.column,
              definition: 'userId',
            ),
            _isd.IndexElementDefinition(
              type: _isd.IndexElementDefinitionType.column,
              definition: 'level',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isd.TableDefinition(
      name: 'daily_result',
      dartName: 'DailyResult',
      schema: 'public',
      module: 'mrchesscoach',
      columns: [
        _isd.ColumnDefinition(
          name: 'id',
          columnType: _isd.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isd.ColumnDefinition(
          name: 'userId',
          columnType: _isd.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isd.ColumnDefinition(
          name: 'day',
          columnType: _isd.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isd.ColumnDefinition(
          name: 'stars',
          columnType: _isd.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isd.IndexDefinition(
          indexName: 'daily_result_idx',
          tableSpace: null,
          elements: [
            _isd.IndexElementDefinition(
              type: _isd.IndexElementDefinitionType.column,
              definition: 'userId',
            ),
            _isd.IndexElementDefinition(
              type: _isd.IndexElementDefinitionType.column,
              definition: 'day',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isd.TableDefinition(
      name: 'game_summary',
      dartName: 'GameSummary',
      schema: 'public',
      module: 'mrchesscoach',
      columns: [
        _isd.ColumnDefinition(
          name: 'id',
          columnType: _isd.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isd.ColumnDefinition(
          name: 'gameId',
          columnType: _isd.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isd.ColumnDefinition(
          name: 'summary',
          columnType: _isd.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isd.ColumnDefinition(
          name: 'plies',
          columnType: _isd.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isd.ColumnDefinition(
          name: 'createdAt',
          columnType: _isd.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isd.IndexDefinition(
          indexName: 'game_summary_game_idx',
          tableSpace: null,
          elements: [
            _isd.IndexElementDefinition(
              type: _isd.IndexElementDefinitionType.column,
              definition: 'gameId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isd.TableDefinition(
      name: 'lesson_progress',
      dartName: 'LessonProgress',
      schema: 'public',
      module: 'mrchesscoach',
      columns: [
        _isd.ColumnDefinition(
          name: 'id',
          columnType: _isd.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isd.ColumnDefinition(
          name: 'userId',
          columnType: _isd.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isd.ColumnDefinition(
          name: 'lessonId',
          columnType: _isd.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isd.ColumnDefinition(
          name: 'kind',
          columnType: _isd.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isd.ColumnDefinition(
          name: 'completed',
          columnType: _isd.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
        _isd.ColumnDefinition(
          name: 'attempts',
          columnType: _isd.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _isd.ColumnDefinition(
          name: 'updatedAt',
          columnType: _isd.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isd.IndexDefinition(
          indexName: 'lesson_progress_idx',
          tableSpace: null,
          elements: [
            _isd.IndexElementDefinition(
              type: _isd.IndexElementDefinitionType.column,
              definition: 'userId',
            ),
            _isd.IndexElementDefinition(
              type: _isd.IndexElementDefinitionType.column,
              definition: 'lessonId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isd.TableDefinition(
      name: 'mate_level_result',
      dartName: 'MateLevelResult',
      schema: 'public',
      module: 'mrchesscoach',
      columns: [
        _isd.ColumnDefinition(
          name: 'id',
          columnType: _isd.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isd.ColumnDefinition(
          name: 'userId',
          columnType: _isd.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isd.ColumnDefinition(
          name: 'mateIn',
          columnType: _isd.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isd.ColumnDefinition(
          name: 'level',
          columnType: _isd.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isd.ColumnDefinition(
          name: 'stars',
          columnType: _isd.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isd.ColumnDefinition(
          name: 'updatedAt',
          columnType: _isd.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isd.IndexDefinition(
          indexName: 'mate_level_result_idx',
          tableSpace: null,
          elements: [
            _isd.IndexElementDefinition(
              type: _isd.IndexElementDefinitionType.column,
              definition: 'userId',
            ),
            _isd.IndexElementDefinition(
              type: _isd.IndexElementDefinitionType.column,
              definition: 'mateIn',
            ),
            _isd.IndexElementDefinition(
              type: _isd.IndexElementDefinitionType.column,
              definition: 'level',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isd.TableDefinition(
      name: 'move_analysis',
      dartName: 'MoveAnalysis',
      schema: 'public',
      module: 'mrchesscoach',
      columns: [
        _isd.ColumnDefinition(
          name: 'id',
          columnType: _isd.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isd.ColumnDefinition(
          name: 'gameId',
          columnType: _isd.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isd.ColumnDefinition(
          name: 'userId',
          columnType: _isd.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
        _isd.ColumnDefinition(
          name: 'ply',
          columnType: _isd.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isd.ColumnDefinition(
          name: 'uci',
          columnType: _isd.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isd.ColumnDefinition(
          name: 'san',
          columnType: _isd.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isd.ColumnDefinition(
          name: 'byPlayer',
          columnType: _isd.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
        ),
        _isd.ColumnDefinition(
          name: 'classification',
          columnType: _isd.ColumnType.text,
          isNullable: false,
          dartType: 'mrchesscoach_shared:MoveClass',
        ),
        _isd.ColumnDefinition(
          name: 'winBefore',
          columnType: _isd.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isd.ColumnDefinition(
          name: 'winAfter',
          columnType: _isd.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isd.ColumnDefinition(
          name: 'accuracy',
          columnType: _isd.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isd.ColumnDefinition(
          name: 'evalCp',
          columnType: _isd.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isd.ColumnDefinition(
          name: 'evalMate',
          columnType: _isd.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isd.ColumnDefinition(
          name: 'bestUci',
          columnType: _isd.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isd.ColumnDefinition(
          name: 'bestSan',
          columnType: _isd.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isd.ColumnDefinition(
          name: 'bestLine',
          columnType: _isd.ColumnType.json,
          isNullable: false,
          dartType: 'List<String>',
        ),
        _isd.ColumnDefinition(
          name: 'replyLine',
          columnType: _isd.ColumnType.json,
          isNullable: false,
          dartType: 'List<String>',
        ),
        _isd.ColumnDefinition(
          name: 'replyUci',
          columnType: _isd.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isd.ColumnDefinition(
          name: 'fenBefore',
          columnType: _isd.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isd.ColumnDefinition(
          name: 'headline',
          columnType: _isd.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isd.ColumnDefinition(
          name: 'explanation',
          columnType: _isd.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isd.ColumnDefinition(
          name: 'lesson',
          columnType: _isd.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isd.ColumnDefinition(
          name: 'motif',
          columnType: _isd.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isd.ColumnDefinition(
          name: 'retracted',
          columnType: _isd.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
        _isd.ColumnDefinition(
          name: 'drillAttempts',
          columnType: _isd.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _isd.ColumnDefinition(
          name: 'drillSuccesses',
          columnType: _isd.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _isd.ColumnDefinition(
          name: 'createdAt',
          columnType: _isd.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isd.IndexDefinition(
          indexName: 'move_analysis_game_idx',
          tableSpace: null,
          elements: [
            _isd.IndexElementDefinition(
              type: _isd.IndexElementDefinitionType.column,
              definition: 'gameId',
            ),
            _isd.IndexElementDefinition(
              type: _isd.IndexElementDefinitionType.column,
              definition: 'ply',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _isd.IndexDefinition(
          indexName: 'move_analysis_user_idx',
          tableSpace: null,
          elements: [
            _isd.IndexElementDefinition(
              type: _isd.IndexElementDefinitionType.column,
              definition: 'userId',
            ),
            _isd.IndexElementDefinition(
              type: _isd.IndexElementDefinitionType.column,
              definition: 'classification',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isd.TableDefinition(
      name: 'player_stats',
      dartName: 'PlayerStats',
      schema: 'public',
      module: 'mrchesscoach',
      columns: [
        _isd.ColumnDefinition(
          name: 'id',
          columnType: _isd.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isd.ColumnDefinition(
          name: 'userId',
          columnType: _isd.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isd.ColumnDefinition(
          name: 'puzzleRating',
          columnType: _isd.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '1200',
        ),
        _isd.ColumnDefinition(
          name: 'puzzleStreak',
          columnType: _isd.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _isd.ColumnDefinition(
          name: 'bestPuzzleStreak',
          columnType: _isd.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _isd.ColumnDefinition(
          name: 'puzzlesSolved',
          columnType: _isd.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _isd.ColumnDefinition(
          name: 'puzzlesFailed',
          columnType: _isd.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _isd.ColumnDefinition(
          name: 'lastActiveDay',
          columnType: _isd.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isd.ColumnDefinition(
          name: 'dayStreak',
          columnType: _isd.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isd.IndexDefinition(
          indexName: 'player_stats_user_idx',
          tableSpace: null,
          elements: [
            _isd.IndexElementDefinition(
              type: _isd.IndexElementDefinitionType.column,
              definition: 'userId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isd.TableDefinition(
      name: 'puzzle_attempt',
      dartName: 'PuzzleAttempt',
      schema: 'public',
      module: 'mrchesscoach',
      columns: [
        _isd.ColumnDefinition(
          name: 'id',
          columnType: _isd.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isd.ColumnDefinition(
          name: 'userId',
          columnType: _isd.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isd.ColumnDefinition(
          name: 'puzzleId',
          columnType: _isd.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isd.ColumnDefinition(
          name: 'solved',
          columnType: _isd.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
        ),
        _isd.ColumnDefinition(
          name: 'puzzleRating',
          columnType: _isd.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isd.ColumnDefinition(
          name: 'ratingAfter',
          columnType: _isd.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isd.ColumnDefinition(
          name: 'themes',
          columnType: _isd.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isd.ColumnDefinition(
          name: 'createdAt',
          columnType: _isd.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isd.IndexDefinition(
          indexName: 'puzzle_attempt_user_idx',
          tableSpace: null,
          elements: [
            _isd.IndexElementDefinition(
              type: _isd.IndexElementDefinitionType.column,
              definition: 'userId',
            ),
            _isd.IndexElementDefinition(
              type: _isd.IndexElementDefinitionType.column,
              definition: 'createdAt',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
  ];

  void registerHostProtocol(
    String projectName,
    _iss.SerializationManager protocol,
  ) {
    _hostProtocols.add(protocol);
  }

  static String? getClassNameFromObjectJson(dynamic data) =>
      _iss.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _iss.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _iss.DeserializationClassNameNotFoundException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
    }

    if (t == _i12dxgql.ChessGame) {
      return _i12dxgql.ChessGame.fromJson(data) as T;
    }
    if (t == _iyb3pwfo.ChessGameException) {
      return _iyb3pwfo.ChessGameException.fromJson(data) as T;
    }
    if (t == _iv62pu31.ChessLevel) {
      return _iv62pu31.ChessLevel.fromJson(data) as T;
    }
    if (t == _iwfh3mco.CoachTrophy) {
      return _iwfh3mco.CoachTrophy.fromJson(data) as T;
    }
    if (t == _iiyw6cwk.GameEndReason) {
      return _iiyw6cwk.GameEndReason.fromJson(data) as T;
    }
    if (t == _iu58arqx.GameStatus) {
      return _iu58arqx.GameStatus.fromJson(data) as T;
    }
    if (t == _i43bi8bp.PlayerColor) {
      return _i43bi8bp.PlayerColor.fromJson(data) as T;
    }
    if (t == _iefime6r.CoachChatTurn) {
      return _iefime6r.CoachChatTurn.fromJson(data) as T;
    }
    if (t == _i62wcpvj.CoachHint) {
      return _i62wcpvj.CoachHint.fromJson(data) as T;
    }
    if (t == _i07e05jx.CoachRecommendation) {
      return _i07e05jx.CoachRecommendation.fromJson(data) as T;
    }
    if (t == _i7d1mmud.DailyResult) {
      return _i7d1mmud.DailyResult.fromJson(data) as T;
    }
    if (t == _iq7ezsqy.GameReview) {
      return _iq7ezsqy.GameReview.fromJson(data) as T;
    }
    if (t == _iw7xoepe.GameSummary) {
      return _iw7xoepe.GameSummary.fromJson(data) as T;
    }
    if (t == _i9cvgeji.LessonInfo) {
      return _i9cvgeji.LessonInfo.fromJson(data) as T;
    }
    if (t == _iv2n46oe.LessonProgress) {
      return _iv2n46oe.LessonProgress.fromJson(data) as T;
    }
    if (t == _ieoopjt8.MateLadder) {
      return _ieoopjt8.MateLadder.fromJson(data) as T;
    }
    if (t == _i4fcdyba.MateLevelResult) {
      return _i4fcdyba.MateLevelResult.fromJson(data) as T;
    }
    if (t == _ivloy9zq.MistakeDrill) {
      return _ivloy9zq.MistakeDrill.fromJson(data) as T;
    }
    if (t == _itry22ja.MistakeDrillResult) {
      return _itry22ja.MistakeDrillResult.fromJson(data) as T;
    }
    if (t == _i54knsp5.MoveAnalysis) {
      return _i54knsp5.MoveAnalysis.fromJson(data) as T;
    }
    if (t == _ixbtpo4c.MoveClass) {
      return _ixbtpo4c.MoveClass.fromJson(data) as T;
    }
    if (t == _iwec8a2i.OpeningCourseInfo) {
      return _iwec8a2i.OpeningCourseInfo.fromJson(data) as T;
    }
    if (t == _ini0nuhb.OpeningStep) {
      return _ini0nuhb.OpeningStep.fromJson(data) as T;
    }
    if (t == _icil087y.OpeningSummary) {
      return _icil087y.OpeningSummary.fromJson(data) as T;
    }
    if (t == _i2ix780o.PlayerProgress) {
      return _i2ix780o.PlayerProgress.fromJson(data) as T;
    }
    if (t == _ifxq8anc.PlayerStats) {
      return _ifxq8anc.PlayerStats.fromJson(data) as T;
    }
    if (t == _i1k6u0te.PuzzleAttempt) {
      return _i1k6u0te.PuzzleAttempt.fromJson(data) as T;
    }
    if (t == _ism7wbwz.PuzzleHint) {
      return _ism7wbwz.PuzzleHint.fromJson(data) as T;
    }
    if (t == _ip9tnwjn.PuzzleHome) {
      return _ip9tnwjn.PuzzleHome.fromJson(data) as T;
    }
    if (t == _iomh00t2.PuzzleInfo) {
      return _iomh00t2.PuzzleInfo.fromJson(data) as T;
    }
    if (t == _i6m2zlnv.PuzzleMoveResult) {
      return _i6m2zlnv.PuzzleMoveResult.fromJson(data) as T;
    }
    if (t == _ioaslfri.PuzzleTheme) {
      return _ioaslfri.PuzzleTheme.fromJson(data) as T;
    }
    if (t == _ialbwhzf.ThemeStat) {
      return _ialbwhzf.ThemeStat.fromJson(data) as T;
    }
    if (t == _iomnox31.ThreatInsight) {
      return _iomnox31.ThreatInsight.fromJson(data) as T;
    }
    if (t == _imxihikg.PlayerData) {
      return _imxihikg.PlayerData.fromJson(data) as T;
    }
    if (t == _iss.getType<_i12dxgql.ChessGame?>()) {
      return (data != null ? _i12dxgql.ChessGame.fromJson(data) : null) as T;
    }
    if (t == _iss.getType<_iyb3pwfo.ChessGameException?>()) {
      return (data != null ? _iyb3pwfo.ChessGameException.fromJson(data) : null)
          as T;
    }
    if (t == _iss.getType<_iv62pu31.ChessLevel?>()) {
      return (data != null ? _iv62pu31.ChessLevel.fromJson(data) : null) as T;
    }
    if (t == _iss.getType<_iwfh3mco.CoachTrophy?>()) {
      return (data != null ? _iwfh3mco.CoachTrophy.fromJson(data) : null) as T;
    }
    if (t == _iss.getType<_iiyw6cwk.GameEndReason?>()) {
      return (data != null ? _iiyw6cwk.GameEndReason.fromJson(data) : null)
          as T;
    }
    if (t == _iss.getType<_iu58arqx.GameStatus?>()) {
      return (data != null ? _iu58arqx.GameStatus.fromJson(data) : null) as T;
    }
    if (t == _iss.getType<_i43bi8bp.PlayerColor?>()) {
      return (data != null ? _i43bi8bp.PlayerColor.fromJson(data) : null) as T;
    }
    if (t == _iss.getType<_iefime6r.CoachChatTurn?>()) {
      return (data != null ? _iefime6r.CoachChatTurn.fromJson(data) : null)
          as T;
    }
    if (t == _iss.getType<_i62wcpvj.CoachHint?>()) {
      return (data != null ? _i62wcpvj.CoachHint.fromJson(data) : null) as T;
    }
    if (t == _iss.getType<_i07e05jx.CoachRecommendation?>()) {
      return (data != null
              ? _i07e05jx.CoachRecommendation.fromJson(data)
              : null)
          as T;
    }
    if (t == _iss.getType<_i7d1mmud.DailyResult?>()) {
      return (data != null ? _i7d1mmud.DailyResult.fromJson(data) : null) as T;
    }
    if (t == _iss.getType<_iq7ezsqy.GameReview?>()) {
      return (data != null ? _iq7ezsqy.GameReview.fromJson(data) : null) as T;
    }
    if (t == _iss.getType<_iw7xoepe.GameSummary?>()) {
      return (data != null ? _iw7xoepe.GameSummary.fromJson(data) : null) as T;
    }
    if (t == _iss.getType<_i9cvgeji.LessonInfo?>()) {
      return (data != null ? _i9cvgeji.LessonInfo.fromJson(data) : null) as T;
    }
    if (t == _iss.getType<_iv2n46oe.LessonProgress?>()) {
      return (data != null ? _iv2n46oe.LessonProgress.fromJson(data) : null)
          as T;
    }
    if (t == _iss.getType<_ieoopjt8.MateLadder?>()) {
      return (data != null ? _ieoopjt8.MateLadder.fromJson(data) : null) as T;
    }
    if (t == _iss.getType<_i4fcdyba.MateLevelResult?>()) {
      return (data != null ? _i4fcdyba.MateLevelResult.fromJson(data) : null)
          as T;
    }
    if (t == _iss.getType<_ivloy9zq.MistakeDrill?>()) {
      return (data != null ? _ivloy9zq.MistakeDrill.fromJson(data) : null) as T;
    }
    if (t == _iss.getType<_itry22ja.MistakeDrillResult?>()) {
      return (data != null ? _itry22ja.MistakeDrillResult.fromJson(data) : null)
          as T;
    }
    if (t == _iss.getType<_i54knsp5.MoveAnalysis?>()) {
      return (data != null ? _i54knsp5.MoveAnalysis.fromJson(data) : null) as T;
    }
    if (t == _iss.getType<_ixbtpo4c.MoveClass?>()) {
      return (data != null ? _ixbtpo4c.MoveClass.fromJson(data) : null) as T;
    }
    if (t == _iss.getType<_iwec8a2i.OpeningCourseInfo?>()) {
      return (data != null ? _iwec8a2i.OpeningCourseInfo.fromJson(data) : null)
          as T;
    }
    if (t == _iss.getType<_ini0nuhb.OpeningStep?>()) {
      return (data != null ? _ini0nuhb.OpeningStep.fromJson(data) : null) as T;
    }
    if (t == _iss.getType<_icil087y.OpeningSummary?>()) {
      return (data != null ? _icil087y.OpeningSummary.fromJson(data) : null)
          as T;
    }
    if (t == _iss.getType<_i2ix780o.PlayerProgress?>()) {
      return (data != null ? _i2ix780o.PlayerProgress.fromJson(data) : null)
          as T;
    }
    if (t == _iss.getType<_ifxq8anc.PlayerStats?>()) {
      return (data != null ? _ifxq8anc.PlayerStats.fromJson(data) : null) as T;
    }
    if (t == _iss.getType<_i1k6u0te.PuzzleAttempt?>()) {
      return (data != null ? _i1k6u0te.PuzzleAttempt.fromJson(data) : null)
          as T;
    }
    if (t == _iss.getType<_ism7wbwz.PuzzleHint?>()) {
      return (data != null ? _ism7wbwz.PuzzleHint.fromJson(data) : null) as T;
    }
    if (t == _iss.getType<_ip9tnwjn.PuzzleHome?>()) {
      return (data != null ? _ip9tnwjn.PuzzleHome.fromJson(data) : null) as T;
    }
    if (t == _iss.getType<_iomh00t2.PuzzleInfo?>()) {
      return (data != null ? _iomh00t2.PuzzleInfo.fromJson(data) : null) as T;
    }
    if (t == _iss.getType<_i6m2zlnv.PuzzleMoveResult?>()) {
      return (data != null ? _i6m2zlnv.PuzzleMoveResult.fromJson(data) : null)
          as T;
    }
    if (t == _iss.getType<_ioaslfri.PuzzleTheme?>()) {
      return (data != null ? _ioaslfri.PuzzleTheme.fromJson(data) : null) as T;
    }
    if (t == _iss.getType<_ialbwhzf.ThemeStat?>()) {
      return (data != null ? _ialbwhzf.ThemeStat.fromJson(data) : null) as T;
    }
    if (t == _iss.getType<_iomnox31.ThreatInsight?>()) {
      return (data != null ? _iomnox31.ThreatInsight.fromJson(data) : null)
          as T;
    }
    if (t == _iss.getType<_imxihikg.PlayerData?>()) {
      return (data != null ? _imxihikg.PlayerData.fromJson(data) : null) as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    if (t == Map<String, String>) {
      return (data as Map).map(
            (k, v) => MapEntry(deserialize<String>(k), deserialize<String>(v)),
          )
          as T;
    }
    if (t == _iss.getType<Map<String, String>?>()) {
      return (data != null
              ? (data as Map).map(
                  (k, v) =>
                      MapEntry(deserialize<String>(k), deserialize<String>(v)),
                )
              : null)
          as T;
    }
    if (t == List<_ipxd6h6s.MoveAnalysis>) {
      return (data as List)
              .map((e) => deserialize<_ipxd6h6s.MoveAnalysis>(e))
              .toList()
          as T;
    }
    if (t == List<int>) {
      return (data as List).map((e) => deserialize<int>(e)).toList() as T;
    }
    if (t == Map<String, int>) {
      return (data as Map).map(
            (k, v) => MapEntry(deserialize<String>(k), deserialize<int>(v)),
          )
          as T;
    }
    if (t == List<double>) {
      return (data as List).map((e) => deserialize<double>(e)).toList() as T;
    }
    if (t == List<_ipxd6h6s.OpeningStep>) {
      return (data as List)
              .map((e) => deserialize<_ipxd6h6s.OpeningStep>(e))
              .toList()
          as T;
    }
    if (t == List<_ipxd6h6s.ThemeStat>) {
      return (data as List)
              .map((e) => deserialize<_ipxd6h6s.ThemeStat>(e))
              .toList()
          as T;
    }
    if (t == List<_ipxd6h6s.CoachRecommendation>) {
      return (data as List)
              .map((e) => deserialize<_ipxd6h6s.CoachRecommendation>(e))
              .toList()
          as T;
    }
    if (t == List<_ipxd6h6s.MateLadder>) {
      return (data as List)
              .map((e) => deserialize<_ipxd6h6s.MateLadder>(e))
              .toList()
          as T;
    }
    if (t == _iss.getType<List<String>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<String>(e)).toList()
              : null)
          as T;
    }
    if (t == List<_ipxd6h6s.ChessGame>) {
      return (data as List)
              .map((e) => deserialize<_ipxd6h6s.ChessGame>(e))
              .toList()
          as T;
    }
    if (t == List<_ipxd6h6s.CoachTrophy>) {
      return (data as List)
              .map((e) => deserialize<_ipxd6h6s.CoachTrophy>(e))
              .toList()
          as T;
    }
    if (t == List<_ipxd6h6s.LessonProgress>) {
      return (data as List)
              .map((e) => deserialize<_ipxd6h6s.LessonProgress>(e))
              .toList()
          as T;
    }
    if (t == List<_ipxd6h6s.MateLevelResult>) {
      return (data as List)
              .map((e) => deserialize<_ipxd6h6s.MateLevelResult>(e))
              .toList()
          as T;
    }
    if (t == List<_ipxd6h6s.DailyResult>) {
      return (data as List)
              .map((e) => deserialize<_ipxd6h6s.DailyResult>(e))
              .toList()
          as T;
    }
    if (t == List<_ipxd6h6s.PuzzleAttempt>) {
      return (data as List)
              .map((e) => deserialize<_ipxd6h6s.PuzzleAttempt>(e))
              .toList()
          as T;
    }
    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _i12dxgql.ChessGame => 'ChessGame',
      _iyb3pwfo.ChessGameException => 'ChessGameException',
      _iv62pu31.ChessLevel => 'ChessLevel',
      _iwfh3mco.CoachTrophy => 'CoachTrophy',
      _iiyw6cwk.GameEndReason => 'GameEndReason',
      _iu58arqx.GameStatus => 'GameStatus',
      _i43bi8bp.PlayerColor => 'PlayerColor',
      _iefime6r.CoachChatTurn => 'CoachChatTurn',
      _i62wcpvj.CoachHint => 'CoachHint',
      _i07e05jx.CoachRecommendation => 'CoachRecommendation',
      _i7d1mmud.DailyResult => 'DailyResult',
      _iq7ezsqy.GameReview => 'GameReview',
      _iw7xoepe.GameSummary => 'GameSummary',
      _i9cvgeji.LessonInfo => 'LessonInfo',
      _iv2n46oe.LessonProgress => 'LessonProgress',
      _ieoopjt8.MateLadder => 'MateLadder',
      _i4fcdyba.MateLevelResult => 'MateLevelResult',
      _ivloy9zq.MistakeDrill => 'MistakeDrill',
      _itry22ja.MistakeDrillResult => 'MistakeDrillResult',
      _i54knsp5.MoveAnalysis => 'MoveAnalysis',
      _ixbtpo4c.MoveClass => 'MoveClass',
      _iwec8a2i.OpeningCourseInfo => 'OpeningCourseInfo',
      _ini0nuhb.OpeningStep => 'OpeningStep',
      _icil087y.OpeningSummary => 'OpeningSummary',
      _i2ix780o.PlayerProgress => 'PlayerProgress',
      _ifxq8anc.PlayerStats => 'PlayerStats',
      _i1k6u0te.PuzzleAttempt => 'PuzzleAttempt',
      _ism7wbwz.PuzzleHint => 'PuzzleHint',
      _ip9tnwjn.PuzzleHome => 'PuzzleHome',
      _iomh00t2.PuzzleInfo => 'PuzzleInfo',
      _i6m2zlnv.PuzzleMoveResult => 'PuzzleMoveResult',
      _ioaslfri.PuzzleTheme => 'PuzzleTheme',
      _ialbwhzf.ThemeStat => 'ThemeStat',
      _iomnox31.ThreatInsight => 'ThreatInsight',
      _imxihikg.PlayerData => 'PlayerData',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst(
        'mrchesscoach.',
        '',
      );
    }

    switch (data) {
      case _i12dxgql.ChessGame():
        return 'ChessGame';
      case _iyb3pwfo.ChessGameException():
        return 'ChessGameException';
      case _iv62pu31.ChessLevel():
        return 'ChessLevel';
      case _iwfh3mco.CoachTrophy():
        return 'CoachTrophy';
      case _iiyw6cwk.GameEndReason():
        return 'GameEndReason';
      case _iu58arqx.GameStatus():
        return 'GameStatus';
      case _i43bi8bp.PlayerColor():
        return 'PlayerColor';
      case _iefime6r.CoachChatTurn():
        return 'CoachChatTurn';
      case _i62wcpvj.CoachHint():
        return 'CoachHint';
      case _i07e05jx.CoachRecommendation():
        return 'CoachRecommendation';
      case _i7d1mmud.DailyResult():
        return 'DailyResult';
      case _iq7ezsqy.GameReview():
        return 'GameReview';
      case _iw7xoepe.GameSummary():
        return 'GameSummary';
      case _i9cvgeji.LessonInfo():
        return 'LessonInfo';
      case _iv2n46oe.LessonProgress():
        return 'LessonProgress';
      case _ieoopjt8.MateLadder():
        return 'MateLadder';
      case _i4fcdyba.MateLevelResult():
        return 'MateLevelResult';
      case _ivloy9zq.MistakeDrill():
        return 'MistakeDrill';
      case _itry22ja.MistakeDrillResult():
        return 'MistakeDrillResult';
      case _i54knsp5.MoveAnalysis():
        return 'MoveAnalysis';
      case _ixbtpo4c.MoveClass():
        return 'MoveClass';
      case _iwec8a2i.OpeningCourseInfo():
        return 'OpeningCourseInfo';
      case _ini0nuhb.OpeningStep():
        return 'OpeningStep';
      case _icil087y.OpeningSummary():
        return 'OpeningSummary';
      case _i2ix780o.PlayerProgress():
        return 'PlayerProgress';
      case _ifxq8anc.PlayerStats():
        return 'PlayerStats';
      case _i1k6u0te.PuzzleAttempt():
        return 'PuzzleAttempt';
      case _ism7wbwz.PuzzleHint():
        return 'PuzzleHint';
      case _ip9tnwjn.PuzzleHome():
        return 'PuzzleHome';
      case _iomh00t2.PuzzleInfo():
        return 'PuzzleInfo';
      case _i6m2zlnv.PuzzleMoveResult():
        return 'PuzzleMoveResult';
      case _ioaslfri.PuzzleTheme():
        return 'PuzzleTheme';
      case _ialbwhzf.ThemeStat():
        return 'ThemeStat';
      case _iomnox31.ThreatInsight():
        return 'ThreatInsight';
      case _imxihikg.PlayerData():
        return 'PlayerData';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'ChessGame') {
      return deserialize<_i12dxgql.ChessGame>(data['data']);
    }
    if (dataClassName == 'ChessGameException') {
      return deserialize<_iyb3pwfo.ChessGameException>(data['data']);
    }
    if (dataClassName == 'ChessLevel') {
      return deserialize<_iv62pu31.ChessLevel>(data['data']);
    }
    if (dataClassName == 'CoachTrophy') {
      return deserialize<_iwfh3mco.CoachTrophy>(data['data']);
    }
    if (dataClassName == 'GameEndReason') {
      return deserialize<_iiyw6cwk.GameEndReason>(data['data']);
    }
    if (dataClassName == 'GameStatus') {
      return deserialize<_iu58arqx.GameStatus>(data['data']);
    }
    if (dataClassName == 'PlayerColor') {
      return deserialize<_i43bi8bp.PlayerColor>(data['data']);
    }
    if (dataClassName == 'CoachChatTurn') {
      return deserialize<_iefime6r.CoachChatTurn>(data['data']);
    }
    if (dataClassName == 'CoachHint') {
      return deserialize<_i62wcpvj.CoachHint>(data['data']);
    }
    if (dataClassName == 'CoachRecommendation') {
      return deserialize<_i07e05jx.CoachRecommendation>(data['data']);
    }
    if (dataClassName == 'DailyResult') {
      return deserialize<_i7d1mmud.DailyResult>(data['data']);
    }
    if (dataClassName == 'GameReview') {
      return deserialize<_iq7ezsqy.GameReview>(data['data']);
    }
    if (dataClassName == 'GameSummary') {
      return deserialize<_iw7xoepe.GameSummary>(data['data']);
    }
    if (dataClassName == 'LessonInfo') {
      return deserialize<_i9cvgeji.LessonInfo>(data['data']);
    }
    if (dataClassName == 'LessonProgress') {
      return deserialize<_iv2n46oe.LessonProgress>(data['data']);
    }
    if (dataClassName == 'MateLadder') {
      return deserialize<_ieoopjt8.MateLadder>(data['data']);
    }
    if (dataClassName == 'MateLevelResult') {
      return deserialize<_i4fcdyba.MateLevelResult>(data['data']);
    }
    if (dataClassName == 'MistakeDrill') {
      return deserialize<_ivloy9zq.MistakeDrill>(data['data']);
    }
    if (dataClassName == 'MistakeDrillResult') {
      return deserialize<_itry22ja.MistakeDrillResult>(data['data']);
    }
    if (dataClassName == 'MoveAnalysis') {
      return deserialize<_i54knsp5.MoveAnalysis>(data['data']);
    }
    if (dataClassName == 'MoveClass') {
      return deserialize<_ixbtpo4c.MoveClass>(data['data']);
    }
    if (dataClassName == 'OpeningCourseInfo') {
      return deserialize<_iwec8a2i.OpeningCourseInfo>(data['data']);
    }
    if (dataClassName == 'OpeningStep') {
      return deserialize<_ini0nuhb.OpeningStep>(data['data']);
    }
    if (dataClassName == 'OpeningSummary') {
      return deserialize<_icil087y.OpeningSummary>(data['data']);
    }
    if (dataClassName == 'PlayerProgress') {
      return deserialize<_i2ix780o.PlayerProgress>(data['data']);
    }
    if (dataClassName == 'PlayerStats') {
      return deserialize<_ifxq8anc.PlayerStats>(data['data']);
    }
    if (dataClassName == 'PuzzleAttempt') {
      return deserialize<_i1k6u0te.PuzzleAttempt>(data['data']);
    }
    if (dataClassName == 'PuzzleHint') {
      return deserialize<_ism7wbwz.PuzzleHint>(data['data']);
    }
    if (dataClassName == 'PuzzleHome') {
      return deserialize<_ip9tnwjn.PuzzleHome>(data['data']);
    }
    if (dataClassName == 'PuzzleInfo') {
      return deserialize<_iomh00t2.PuzzleInfo>(data['data']);
    }
    if (dataClassName == 'PuzzleMoveResult') {
      return deserialize<_i6m2zlnv.PuzzleMoveResult>(data['data']);
    }
    if (dataClassName == 'PuzzleTheme') {
      return deserialize<_ioaslfri.PuzzleTheme>(data['data']);
    }
    if (dataClassName == 'ThemeStat') {
      return deserialize<_ialbwhzf.ThemeStat>(data['data']);
    }
    if (dataClassName == 'ThreatInsight') {
      return deserialize<_iomnox31.ThreatInsight>(data['data']);
    }
    if (dataClassName == 'PlayerData') {
      return deserialize<_imxihikg.PlayerData>(data['data']);
    }
    return super.deserializeByClassName(data);
  }

  @override
  Object? dynamicFieldToJson(
    Object? object, {
    bool forProtocol = false,
  }) {
    if ((object is List || object is Set || object is Map) ||
        getClassNameForObject(object) != null) {
      return super.dynamicFieldToJson(object, forProtocol: forProtocol);
    }
    for (final protocol in _hostProtocols) {
      final className = protocol.getClassNameForObject(object);
      if (className == null) continue;
      final host = protocol.getModuleName();
      final wrapped = {
        'className': className.contains('.') ? className : '$host.$className',
        'data': object,
      };
      return forProtocol
          ? _iss.SerializationManager.toEncodableForProtocol(wrapped)
          : _iss.SerializationManager.toEncodable(wrapped);
    }
    return super.dynamicFieldToJson(object, forProtocol: forProtocol);
  }

  @override
  dynamic deserializeDynamicFieldValue(Object? value) {
    if (value == null) return null;
    if (value is! Map<String, dynamic> || value['className'] is! String) {
      throw FormatException(
        'Dynamic fields are encoded as a Map with className and data, but got '
        '${value.runtimeType} instead.',
      );
    }
    final className = value['className'] as String;
    for (final protocol in _hostProtocols) {
      final host = protocol.getModuleName();
      final hostPrefix = '$host.';
      if (className.startsWith(hostPrefix)) {
        final strippedClassName = className.substring(hostPrefix.length);
        if (strippedClassName.contains('.')) {
          throw FormatException(
            'Dynamic field className must not use multiple prefixes: $className',
          );
        }
        final hostData = Map<String, dynamic>.from(value);
        hostData['className'] = strippedClassName;
        return protocol.deserializeByClassName(hostData);
      }
    }
    if (className.contains('.')) {
      for (final protocol in _hostProtocols) {
        try {
          return protocol.deserializeByClassName(value);
        } on _iss.DeserializationClassNameNotFoundException catch (_) {}
      }
    }
    return deserializeByClassName(value);
  }

  @override
  _isd.Table? getTableForType(Type t) {
    switch (t) {
      case _i12dxgql.ChessGame:
        return _i12dxgql.ChessGame.t;
      case _iwfh3mco.CoachTrophy:
        return _iwfh3mco.CoachTrophy.t;
      case _i7d1mmud.DailyResult:
        return _i7d1mmud.DailyResult.t;
      case _iw7xoepe.GameSummary:
        return _iw7xoepe.GameSummary.t;
      case _iv2n46oe.LessonProgress:
        return _iv2n46oe.LessonProgress.t;
      case _i4fcdyba.MateLevelResult:
        return _i4fcdyba.MateLevelResult.t;
      case _i54knsp5.MoveAnalysis:
        return _i54knsp5.MoveAnalysis.t;
      case _ifxq8anc.PlayerStats:
        return _ifxq8anc.PlayerStats.t;
      case _i1k6u0te.PuzzleAttempt:
        return _i1k6u0te.PuzzleAttempt.t;
    }
    return null;
  }

  @override
  List<_isd.TableDefinition> getTargetTableDefinitions() =>
      targetTableDefinitions;

  @override
  List<_isd.TableDefinition> getOwnTableDefinitions() => _ownTableDefinitions;

  @override
  String getModuleName() => 'mrchesscoach';

  /// Maps any `Record`s known to this [Protocol] to their JSON representation
  ///
  /// Throws in case the record type is not known.
  ///
  /// This method will return `null` (only) for `null` inputs.
  Map<String, dynamic>? mapRecordToJson(Record? record) {
    if (record == null) {
      return null;
    }
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
