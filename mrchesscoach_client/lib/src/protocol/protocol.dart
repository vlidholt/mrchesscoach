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
import 'package:mrchesscoach_client/src/protocol/chess/models/chess_game.dart'
    as _i0ghl5l0;
import 'package:mrchesscoach_client/src/protocol/chess/models/chess_level.dart'
    as _iy8melaj;
import 'package:mrchesscoach_client/src/protocol/chess/models/coach_trophy.dart'
    as _iu01xabs;
import 'package:mrchesscoach_client/src/protocol/coach/models/coach_chat_turn.dart'
    as _iblxx7xb;
import 'package:mrchesscoach_client/src/protocol/coach/models/lesson_info.dart'
    as _ivg9h4pb;
import 'package:mrchesscoach_client/src/protocol/coach/models/move_analysis.dart'
    as _ipaj7svr;
import 'package:mrchesscoach_client/src/protocol/coach/models/opening_summary.dart'
    as _igop3rv4;
import 'package:mrchesscoach_client/src/protocol/coach/models/puzzle_theme.dart'
    as _ifkuowcx;
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _iacc;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _iaic;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'account/models/account_info.dart' as _i49wz26t;
import 'account/models/sign_in_required_exception.dart' as _i5veipme;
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
import 'coach/models/game_review.dart' as _iq7ezsqy;
import 'coach/models/lesson_info.dart' as _i9cvgeji;
import 'coach/models/mate_ladder.dart' as _ieoopjt8;
import 'coach/models/mistake_drill.dart' as _ivloy9zq;
import 'coach/models/mistake_drill_result.dart' as _itry22ja;
import 'coach/models/move_analysis.dart' as _i54knsp5;
import 'coach/models/move_class.dart' as _ixbtpo4c;
import 'coach/models/opening_course_info.dart' as _iwec8a2i;
import 'coach/models/opening_step.dart' as _ini0nuhb;
import 'coach/models/opening_summary.dart' as _icil087y;
import 'coach/models/player_progress.dart' as _i2ix780o;
import 'coach/models/puzzle_hint.dart' as _ism7wbwz;
import 'coach/models/puzzle_home.dart' as _ip9tnwjn;
import 'coach/models/puzzle_info.dart' as _iomh00t2;
import 'coach/models/puzzle_move_result.dart' as _i6m2zlnv;
import 'coach/models/puzzle_theme.dart' as _ioaslfri;
import 'coach/models/theme_stat.dart' as _ialbwhzf;
import 'coach/models/threat_insight.dart' as _iomnox31;
import 'play/models/invite_info.dart' as _i9gwolfg;
import 'play/models/match_end_reason.dart' as _isl3nmmw;
import 'play/models/match_event.dart' as _i9g0czx0;
import 'play/models/match_message.dart' as _ik7o30vo;
import 'play/models/match_status.dart' as _imbndp4i;
import 'play/models/match_view.dart' as _izglttt6;
import 'play/models/play_home.dart' as _igqmjg2z;
import 'play/models/player_card.dart' as _iykt25zs;
import 'play/models/tempo.dart' as _ioypg19z;
import 'play/models/tempo_rating.dart' as _il1iitsv;
export 'account/models/account_info.dart';
export 'account/models/sign_in_required_exception.dart';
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
export 'coach/models/game_review.dart';
export 'coach/models/lesson_info.dart';
export 'coach/models/mate_ladder.dart';
export 'coach/models/mistake_drill.dart';
export 'coach/models/mistake_drill_result.dart';
export 'coach/models/move_analysis.dart';
export 'coach/models/move_class.dart';
export 'coach/models/opening_course_info.dart';
export 'coach/models/opening_step.dart';
export 'coach/models/opening_summary.dart';
export 'coach/models/player_progress.dart';
export 'coach/models/puzzle_hint.dart';
export 'coach/models/puzzle_home.dart';
export 'coach/models/puzzle_info.dart';
export 'coach/models/puzzle_move_result.dart';
export 'coach/models/puzzle_theme.dart';
export 'coach/models/theme_stat.dart';
export 'coach/models/threat_insight.dart';
export 'play/models/invite_info.dart';
export 'play/models/match_end_reason.dart';
export 'play/models/match_event.dart';
export 'play/models/match_message.dart';
export 'play/models/match_status.dart';
export 'play/models/match_view.dart';
export 'play/models/play_home.dart';
export 'play/models/player_card.dart';
export 'play/models/tempo.dart';
export 'play/models/tempo_rating.dart';
export 'client.dart';

class Protocol extends _isc.SerializationManager
    implements _isc.ProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._().._registerHostProtocols();

  @override
  _isc.ProtocolDeserialization get deserializationMetadata =>
      _isc.ProtocolDeserialization.cached(
        this,
        types: const [
          _isc.getType<_i49wz26t.AccountInfo>,
          _isc.getType<_i5veipme.SignInRequiredException>,
          _isc.getType<_i12dxgql.ChessGame>,
          _isc.getType<_iyb3pwfo.ChessGameException>,
          _isc.getType<_iv62pu31.ChessLevel>,
          _isc.getType<_iwfh3mco.CoachTrophy>,
          _isc.getType<_iiyw6cwk.GameEndReason>,
          _isc.getType<_iu58arqx.GameStatus>,
          _isc.getType<_i43bi8bp.PlayerColor>,
          _isc.getType<_iefime6r.CoachChatTurn>,
          _isc.getType<_i62wcpvj.CoachHint>,
          _isc.getType<_i07e05jx.CoachRecommendation>,
          _isc.getType<_iq7ezsqy.GameReview>,
          _isc.getType<_i9cvgeji.LessonInfo>,
          _isc.getType<_ieoopjt8.MateLadder>,
          _isc.getType<_ivloy9zq.MistakeDrill>,
          _isc.getType<_itry22ja.MistakeDrillResult>,
          _isc.getType<_i54knsp5.MoveAnalysis>,
          _isc.getType<_ixbtpo4c.MoveClass>,
          _isc.getType<_iwec8a2i.OpeningCourseInfo>,
          _isc.getType<_ini0nuhb.OpeningStep>,
          _isc.getType<_icil087y.OpeningSummary>,
          _isc.getType<_i2ix780o.PlayerProgress>,
          _isc.getType<_ism7wbwz.PuzzleHint>,
          _isc.getType<_ip9tnwjn.PuzzleHome>,
          _isc.getType<_iomh00t2.PuzzleInfo>,
          _isc.getType<_i6m2zlnv.PuzzleMoveResult>,
          _isc.getType<_ioaslfri.PuzzleTheme>,
          _isc.getType<_ialbwhzf.ThemeStat>,
          _isc.getType<_iomnox31.ThreatInsight>,
          _isc.getType<_i9gwolfg.InviteInfo>,
          _isc.getType<_isl3nmmw.MatchEndReason>,
          _isc.getType<_i9g0czx0.MatchEvent>,
          _isc.getType<_ik7o30vo.MatchMessage>,
          _isc.getType<_imbndp4i.MatchStatus>,
          _isc.getType<_izglttt6.MatchView>,
          _isc.getType<_igqmjg2z.PlayHome>,
          _isc.getType<_iykt25zs.PlayerCard>,
          _isc.getType<_ioypg19z.Tempo>,
          _isc.getType<_il1iitsv.TempoRating>,
          _isc.getType<_i49wz26t.AccountInfo?>,
          _isc.getType<_i5veipme.SignInRequiredException?>,
          _isc.getType<_i12dxgql.ChessGame?>,
          _isc.getType<_iyb3pwfo.ChessGameException?>,
          _isc.getType<_iv62pu31.ChessLevel?>,
          _isc.getType<_iwfh3mco.CoachTrophy?>,
          _isc.getType<_iiyw6cwk.GameEndReason?>,
          _isc.getType<_iu58arqx.GameStatus?>,
          _isc.getType<_i43bi8bp.PlayerColor?>,
          _isc.getType<_iefime6r.CoachChatTurn?>,
          _isc.getType<_i62wcpvj.CoachHint?>,
          _isc.getType<_i07e05jx.CoachRecommendation?>,
          _isc.getType<_iq7ezsqy.GameReview?>,
          _isc.getType<_i9cvgeji.LessonInfo?>,
          _isc.getType<_ieoopjt8.MateLadder?>,
          _isc.getType<_ivloy9zq.MistakeDrill?>,
          _isc.getType<_itry22ja.MistakeDrillResult?>,
          _isc.getType<_i54knsp5.MoveAnalysis?>,
          _isc.getType<_ixbtpo4c.MoveClass?>,
          _isc.getType<_iwec8a2i.OpeningCourseInfo?>,
          _isc.getType<_ini0nuhb.OpeningStep?>,
          _isc.getType<_icil087y.OpeningSummary?>,
          _isc.getType<_i2ix780o.PlayerProgress?>,
          _isc.getType<_ism7wbwz.PuzzleHint?>,
          _isc.getType<_ip9tnwjn.PuzzleHome?>,
          _isc.getType<_iomh00t2.PuzzleInfo?>,
          _isc.getType<_i6m2zlnv.PuzzleMoveResult?>,
          _isc.getType<_ioaslfri.PuzzleTheme?>,
          _isc.getType<_ialbwhzf.ThemeStat?>,
          _isc.getType<_iomnox31.ThreatInsight?>,
          _isc.getType<_i9gwolfg.InviteInfo?>,
          _isc.getType<_isl3nmmw.MatchEndReason?>,
          _isc.getType<_i9g0czx0.MatchEvent?>,
          _isc.getType<_ik7o30vo.MatchMessage?>,
          _isc.getType<_imbndp4i.MatchStatus?>,
          _isc.getType<_izglttt6.MatchView?>,
          _isc.getType<_igqmjg2z.PlayHome?>,
          _isc.getType<_iykt25zs.PlayerCard?>,
          _isc.getType<_ioypg19z.Tempo?>,
          _isc.getType<_il1iitsv.TempoRating?>,
          _isc.getType<List<String>>,
          _isc.getType<Map<String, String>>,
          _isc.getType<Map<String, String>?>,
          _isc.getType<List<_i54knsp5.MoveAnalysis>>,
          _isc.getType<List<int>>,
          _isc.getType<Map<String, int>>,
          _isc.getType<List<double>>,
          _isc.getType<List<_ini0nuhb.OpeningStep>>,
          _isc.getType<List<_ialbwhzf.ThemeStat>>,
          _isc.getType<List<_i07e05jx.CoachRecommendation>>,
          _isc.getType<List<_ieoopjt8.MateLadder>>,
          _isc.getType<List<String>?>,
          _isc.getType<List<_il1iitsv.TempoRating>>,
          _isc.getType<List<_izglttt6.MatchView>>,
          _isc.getType<List<_iy8melaj.ChessLevel>>,
          _isc.getType<List<_i0ghl5l0.ChessGame>>,
          _isc.getType<List<_iu01xabs.CoachTrophy>>,
          _isc.getType<List<_ipaj7svr.MoveAnalysis>>,
          _isc.getType<List<String>>,
          _isc.getType<List<_iblxx7xb.CoachChatTurn>>,
          _isc.getType<List<_igop3rv4.OpeningSummary>>,
          _isc.getType<Map<String, String>>,
          _isc.getType<List<_ivg9h4pb.LessonInfo>>,
          _isc.getType<List<_ifkuowcx.PuzzleTheme>>,
        ],
        modules: const [
          _iaic.Protocol.new,
          _iacc.Protocol.new,
        ],
        classNames: const [
          'AccountInfo',
          'SignInRequiredException',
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
          'GameReview',
          'LessonInfo',
          'MateLadder',
          'MistakeDrill',
          'MistakeDrillResult',
          'MoveAnalysis',
          'MoveClass',
          'OpeningCourseInfo',
          'OpeningStep',
          'OpeningSummary',
          'PlayerProgress',
          'PuzzleHint',
          'PuzzleHome',
          'PuzzleInfo',
          'PuzzleMoveResult',
          'PuzzleTheme',
          'ThemeStat',
          'ThreatInsight',
          'InviteInfo',
          'MatchEndReason',
          'MatchEvent',
          'MatchMessage',
          'MatchStatus',
          'MatchView',
          'PlayHome',
          'PlayerCard',
          'Tempo',
          'TempoRating',
        ],
      );

  static String? getClassNameFromObjectJson(dynamic data) =>
      _isc.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _isc.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _isc.DeserializationClassNameNotFoundException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
    }

    if (t == _i49wz26t.AccountInfo) {
      return _i49wz26t.AccountInfo.fromJson(data) as T;
    }
    if (t == _i5veipme.SignInRequiredException) {
      return _i5veipme.SignInRequiredException.fromJson(data) as T;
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
    if (t == _iq7ezsqy.GameReview) {
      return _iq7ezsqy.GameReview.fromJson(data) as T;
    }
    if (t == _i9cvgeji.LessonInfo) {
      return _i9cvgeji.LessonInfo.fromJson(data) as T;
    }
    if (t == _ieoopjt8.MateLadder) {
      return _ieoopjt8.MateLadder.fromJson(data) as T;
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
    if (t == _i9gwolfg.InviteInfo) {
      return _i9gwolfg.InviteInfo.fromJson(data) as T;
    }
    if (t == _isl3nmmw.MatchEndReason) {
      return _isl3nmmw.MatchEndReason.fromJson(data) as T;
    }
    if (t == _i9g0czx0.MatchEvent) {
      return _i9g0czx0.MatchEvent.fromJson(data) as T;
    }
    if (t == _ik7o30vo.MatchMessage) {
      return _ik7o30vo.MatchMessage.fromJson(data) as T;
    }
    if (t == _imbndp4i.MatchStatus) {
      return _imbndp4i.MatchStatus.fromJson(data) as T;
    }
    if (t == _izglttt6.MatchView) {
      return _izglttt6.MatchView.fromJson(data) as T;
    }
    if (t == _igqmjg2z.PlayHome) {
      return _igqmjg2z.PlayHome.fromJson(data) as T;
    }
    if (t == _iykt25zs.PlayerCard) {
      return _iykt25zs.PlayerCard.fromJson(data) as T;
    }
    if (t == _ioypg19z.Tempo) {
      return _ioypg19z.Tempo.fromJson(data) as T;
    }
    if (t == _il1iitsv.TempoRating) {
      return _il1iitsv.TempoRating.fromJson(data) as T;
    }
    if (t == _isc.getType<_i49wz26t.AccountInfo?>()) {
      return (data != null ? _i49wz26t.AccountInfo.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i5veipme.SignInRequiredException?>()) {
      return (data != null
              ? _i5veipme.SignInRequiredException.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_i12dxgql.ChessGame?>()) {
      return (data != null ? _i12dxgql.ChessGame.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iyb3pwfo.ChessGameException?>()) {
      return (data != null ? _iyb3pwfo.ChessGameException.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iv62pu31.ChessLevel?>()) {
      return (data != null ? _iv62pu31.ChessLevel.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iwfh3mco.CoachTrophy?>()) {
      return (data != null ? _iwfh3mco.CoachTrophy.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iiyw6cwk.GameEndReason?>()) {
      return (data != null ? _iiyw6cwk.GameEndReason.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iu58arqx.GameStatus?>()) {
      return (data != null ? _iu58arqx.GameStatus.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i43bi8bp.PlayerColor?>()) {
      return (data != null ? _i43bi8bp.PlayerColor.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iefime6r.CoachChatTurn?>()) {
      return (data != null ? _iefime6r.CoachChatTurn.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i62wcpvj.CoachHint?>()) {
      return (data != null ? _i62wcpvj.CoachHint.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i07e05jx.CoachRecommendation?>()) {
      return (data != null
              ? _i07e05jx.CoachRecommendation.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_iq7ezsqy.GameReview?>()) {
      return (data != null ? _iq7ezsqy.GameReview.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i9cvgeji.LessonInfo?>()) {
      return (data != null ? _i9cvgeji.LessonInfo.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ieoopjt8.MateLadder?>()) {
      return (data != null ? _ieoopjt8.MateLadder.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ivloy9zq.MistakeDrill?>()) {
      return (data != null ? _ivloy9zq.MistakeDrill.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_itry22ja.MistakeDrillResult?>()) {
      return (data != null ? _itry22ja.MistakeDrillResult.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i54knsp5.MoveAnalysis?>()) {
      return (data != null ? _i54knsp5.MoveAnalysis.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ixbtpo4c.MoveClass?>()) {
      return (data != null ? _ixbtpo4c.MoveClass.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iwec8a2i.OpeningCourseInfo?>()) {
      return (data != null ? _iwec8a2i.OpeningCourseInfo.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ini0nuhb.OpeningStep?>()) {
      return (data != null ? _ini0nuhb.OpeningStep.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_icil087y.OpeningSummary?>()) {
      return (data != null ? _icil087y.OpeningSummary.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i2ix780o.PlayerProgress?>()) {
      return (data != null ? _i2ix780o.PlayerProgress.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ism7wbwz.PuzzleHint?>()) {
      return (data != null ? _ism7wbwz.PuzzleHint.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ip9tnwjn.PuzzleHome?>()) {
      return (data != null ? _ip9tnwjn.PuzzleHome.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iomh00t2.PuzzleInfo?>()) {
      return (data != null ? _iomh00t2.PuzzleInfo.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i6m2zlnv.PuzzleMoveResult?>()) {
      return (data != null ? _i6m2zlnv.PuzzleMoveResult.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ioaslfri.PuzzleTheme?>()) {
      return (data != null ? _ioaslfri.PuzzleTheme.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ialbwhzf.ThemeStat?>()) {
      return (data != null ? _ialbwhzf.ThemeStat.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iomnox31.ThreatInsight?>()) {
      return (data != null ? _iomnox31.ThreatInsight.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i9gwolfg.InviteInfo?>()) {
      return (data != null ? _i9gwolfg.InviteInfo.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_isl3nmmw.MatchEndReason?>()) {
      return (data != null ? _isl3nmmw.MatchEndReason.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i9g0czx0.MatchEvent?>()) {
      return (data != null ? _i9g0czx0.MatchEvent.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ik7o30vo.MatchMessage?>()) {
      return (data != null ? _ik7o30vo.MatchMessage.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_imbndp4i.MatchStatus?>()) {
      return (data != null ? _imbndp4i.MatchStatus.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_izglttt6.MatchView?>()) {
      return (data != null ? _izglttt6.MatchView.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_igqmjg2z.PlayHome?>()) {
      return (data != null ? _igqmjg2z.PlayHome.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iykt25zs.PlayerCard?>()) {
      return (data != null ? _iykt25zs.PlayerCard.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ioypg19z.Tempo?>()) {
      return (data != null ? _ioypg19z.Tempo.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_il1iitsv.TempoRating?>()) {
      return (data != null ? _il1iitsv.TempoRating.fromJson(data) : null) as T;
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
    if (t == _isc.getType<Map<String, String>?>()) {
      return (data != null
              ? (data as Map).map(
                  (k, v) =>
                      MapEntry(deserialize<String>(k), deserialize<String>(v)),
                )
              : null)
          as T;
    }
    if (t == List<_i54knsp5.MoveAnalysis>) {
      return (data as List)
              .map((e) => deserialize<_i54knsp5.MoveAnalysis>(e))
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
    if (t == List<_ini0nuhb.OpeningStep>) {
      return (data as List)
              .map((e) => deserialize<_ini0nuhb.OpeningStep>(e))
              .toList()
          as T;
    }
    if (t == List<_ialbwhzf.ThemeStat>) {
      return (data as List)
              .map((e) => deserialize<_ialbwhzf.ThemeStat>(e))
              .toList()
          as T;
    }
    if (t == List<_i07e05jx.CoachRecommendation>) {
      return (data as List)
              .map((e) => deserialize<_i07e05jx.CoachRecommendation>(e))
              .toList()
          as T;
    }
    if (t == List<_ieoopjt8.MateLadder>) {
      return (data as List)
              .map((e) => deserialize<_ieoopjt8.MateLadder>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<List<String>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<String>(e)).toList()
              : null)
          as T;
    }
    if (t == List<_il1iitsv.TempoRating>) {
      return (data as List)
              .map((e) => deserialize<_il1iitsv.TempoRating>(e))
              .toList()
          as T;
    }
    if (t == List<_izglttt6.MatchView>) {
      return (data as List)
              .map((e) => deserialize<_izglttt6.MatchView>(e))
              .toList()
          as T;
    }
    if (t == List<_iy8melaj.ChessLevel>) {
      return (data as List)
              .map((e) => deserialize<_iy8melaj.ChessLevel>(e))
              .toList()
          as T;
    }
    if (t == List<_i0ghl5l0.ChessGame>) {
      return (data as List)
              .map((e) => deserialize<_i0ghl5l0.ChessGame>(e))
              .toList()
          as T;
    }
    if (t == List<_iu01xabs.CoachTrophy>) {
      return (data as List)
              .map((e) => deserialize<_iu01xabs.CoachTrophy>(e))
              .toList()
          as T;
    }
    if (t == List<_ipaj7svr.MoveAnalysis>) {
      return (data as List)
              .map((e) => deserialize<_ipaj7svr.MoveAnalysis>(e))
              .toList()
          as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    if (t == List<_iblxx7xb.CoachChatTurn>) {
      return (data as List)
              .map((e) => deserialize<_iblxx7xb.CoachChatTurn>(e))
              .toList()
          as T;
    }
    if (t == List<_igop3rv4.OpeningSummary>) {
      return (data as List)
              .map((e) => deserialize<_igop3rv4.OpeningSummary>(e))
              .toList()
          as T;
    }
    if (t == Map<String, String>) {
      return (data as Map).map(
            (k, v) => MapEntry(deserialize<String>(k), deserialize<String>(v)),
          )
          as T;
    }
    if (t == List<_ivg9h4pb.LessonInfo>) {
      return (data as List)
              .map((e) => deserialize<_ivg9h4pb.LessonInfo>(e))
              .toList()
          as T;
    }
    if (t == List<_ifkuowcx.PuzzleTheme>) {
      return (data as List)
              .map((e) => deserialize<_ifkuowcx.PuzzleTheme>(e))
              .toList()
          as T;
    }
    final modules = deserializationMetadata.modulesForDeserialization(
      t,
      className: rawDataClassName,
    );
    for (final module in modules) {
      try {
        return module.deserialize<T>(data, t);
      } on _isc.DeserializationTypeNotFoundException catch (_) {}
    }

    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _i49wz26t.AccountInfo => 'AccountInfo',
      _i5veipme.SignInRequiredException => 'SignInRequiredException',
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
      _iq7ezsqy.GameReview => 'GameReview',
      _i9cvgeji.LessonInfo => 'LessonInfo',
      _ieoopjt8.MateLadder => 'MateLadder',
      _ivloy9zq.MistakeDrill => 'MistakeDrill',
      _itry22ja.MistakeDrillResult => 'MistakeDrillResult',
      _i54knsp5.MoveAnalysis => 'MoveAnalysis',
      _ixbtpo4c.MoveClass => 'MoveClass',
      _iwec8a2i.OpeningCourseInfo => 'OpeningCourseInfo',
      _ini0nuhb.OpeningStep => 'OpeningStep',
      _icil087y.OpeningSummary => 'OpeningSummary',
      _i2ix780o.PlayerProgress => 'PlayerProgress',
      _ism7wbwz.PuzzleHint => 'PuzzleHint',
      _ip9tnwjn.PuzzleHome => 'PuzzleHome',
      _iomh00t2.PuzzleInfo => 'PuzzleInfo',
      _i6m2zlnv.PuzzleMoveResult => 'PuzzleMoveResult',
      _ioaslfri.PuzzleTheme => 'PuzzleTheme',
      _ialbwhzf.ThemeStat => 'ThemeStat',
      _iomnox31.ThreatInsight => 'ThreatInsight',
      _i9gwolfg.InviteInfo => 'InviteInfo',
      _isl3nmmw.MatchEndReason => 'MatchEndReason',
      _i9g0czx0.MatchEvent => 'MatchEvent',
      _ik7o30vo.MatchMessage => 'MatchMessage',
      _imbndp4i.MatchStatus => 'MatchStatus',
      _izglttt6.MatchView => 'MatchView',
      _igqmjg2z.PlayHome => 'PlayHome',
      _iykt25zs.PlayerCard => 'PlayerCard',
      _ioypg19z.Tempo => 'Tempo',
      _il1iitsv.TempoRating => 'TempoRating',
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
      case _i49wz26t.AccountInfo():
        return 'AccountInfo';
      case _i5veipme.SignInRequiredException():
        return 'SignInRequiredException';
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
      case _iq7ezsqy.GameReview():
        return 'GameReview';
      case _i9cvgeji.LessonInfo():
        return 'LessonInfo';
      case _ieoopjt8.MateLadder():
        return 'MateLadder';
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
      case _i9gwolfg.InviteInfo():
        return 'InviteInfo';
      case _isl3nmmw.MatchEndReason():
        return 'MatchEndReason';
      case _i9g0czx0.MatchEvent():
        return 'MatchEvent';
      case _ik7o30vo.MatchMessage():
        return 'MatchMessage';
      case _imbndp4i.MatchStatus():
        return 'MatchStatus';
      case _izglttt6.MatchView():
        return 'MatchView';
      case _igqmjg2z.PlayHome():
        return 'PlayHome';
      case _iykt25zs.PlayerCard():
        return 'PlayerCard';
      case _ioypg19z.Tempo():
        return 'Tempo';
      case _il1iitsv.TempoRating():
        return 'TempoRating';
    }
    className = _iaic.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_idp.$className';
    }
    className = _iacc.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_core.$className';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'AccountInfo') {
      return deserialize<_i49wz26t.AccountInfo>(data['data']);
    }
    if (dataClassName == 'SignInRequiredException') {
      return deserialize<_i5veipme.SignInRequiredException>(data['data']);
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
    if (dataClassName == 'GameReview') {
      return deserialize<_iq7ezsqy.GameReview>(data['data']);
    }
    if (dataClassName == 'LessonInfo') {
      return deserialize<_i9cvgeji.LessonInfo>(data['data']);
    }
    if (dataClassName == 'MateLadder') {
      return deserialize<_ieoopjt8.MateLadder>(data['data']);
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
    if (dataClassName == 'InviteInfo') {
      return deserialize<_i9gwolfg.InviteInfo>(data['data']);
    }
    if (dataClassName == 'MatchEndReason') {
      return deserialize<_isl3nmmw.MatchEndReason>(data['data']);
    }
    if (dataClassName == 'MatchEvent') {
      return deserialize<_i9g0czx0.MatchEvent>(data['data']);
    }
    if (dataClassName == 'MatchMessage') {
      return deserialize<_ik7o30vo.MatchMessage>(data['data']);
    }
    if (dataClassName == 'MatchStatus') {
      return deserialize<_imbndp4i.MatchStatus>(data['data']);
    }
    if (dataClassName == 'MatchView') {
      return deserialize<_izglttt6.MatchView>(data['data']);
    }
    if (dataClassName == 'PlayHome') {
      return deserialize<_igqmjg2z.PlayHome>(data['data']);
    }
    if (dataClassName == 'PlayerCard') {
      return deserialize<_iykt25zs.PlayerCard>(data['data']);
    }
    if (dataClassName == 'Tempo') {
      return deserialize<_ioypg19z.Tempo>(data['data']);
    }
    if (dataClassName == 'TempoRating') {
      return deserialize<_il1iitsv.TempoRating>(data['data']);
    }
    if (dataClassName.startsWith('serverpod_auth_idp.')) {
      return _iaic.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(19),
      });
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      return _iacc.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(20),
      });
    }
    return super.deserializeByClassName(data);
  }

  void _registerHostProtocols() {
    _iaic.Protocol().registerHostProtocol('mrchesscoach', this);
    _iacc.Protocol().registerHostProtocol('mrchesscoach', this);
  }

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
    try {
      return _iaic.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _iacc.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
