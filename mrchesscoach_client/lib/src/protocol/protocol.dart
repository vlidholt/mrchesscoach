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
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _iacc;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _iaic;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'package:serverpod_database/serverpod_database.dart' as _isd;
import 'account/models/account_info.dart' as _i49wz26t;
import 'account/models/sign_in_required_exception.dart' as _i5veipme;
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
import 'sync/models/offline_state.dart' as _itwnqrc1;
export 'account/models/account_info.dart';
export 'account/models/sign_in_required_exception.dart';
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
export 'sync/models/offline_state.dart';
export 'client.dart';

class Protocol extends _isd.DatabaseSerializationManager
    implements _isd.DatabaseProtocolDeserializationProvider {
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
          _isc.getType<_itwnqrc1.OfflineState>,
          _isc.getType<_i49wz26t.AccountInfo?>,
          _isc.getType<_i5veipme.SignInRequiredException?>,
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
          _isc.getType<_itwnqrc1.OfflineState?>,
          _isc.getType<List<String>>,
          _isc.getType<Map<String, String>>,
          _isc.getType<List<_il1iitsv.TempoRating>>,
          _isc.getType<List<_izglttt6.MatchView>>,
          _isc.getType<List<_ipxd6h6s.ChessLevel>>,
          _isc.getType<List<_ipxd6h6s.ChessGame>>,
          _isc.getType<List<_ipxd6h6s.CoachTrophy>>,
          _isc.getType<List<_ipxd6h6s.MoveAnalysis>>,
          _isc.getType<List<String>>,
          _isc.getType<List<_ipxd6h6s.CoachChatTurn>>,
          _isc.getType<List<_ipxd6h6s.OpeningSummary>>,
          _isc.getType<Map<String, String>>,
          _isc.getType<List<_ipxd6h6s.LessonInfo>>,
          _isc.getType<List<_ipxd6h6s.PuzzleTheme>>,
        ],
        modules: const [
          _iaic.Protocol.new,
          _iacc.Protocol.new,
          _ipxd6h6s.Protocol.new,
        ],
        classNames: const [
          'AccountInfo',
          'SignInRequiredException',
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
          'OfflineState',
        ],
      );

  static List<_isd.TableDefinition> get targetTableDefinitions => [
    ..._ownTableDefinitions,
    ..._iaic.Protocol() is _isd.DatabaseSerializationManager
        ? (_iaic.Protocol() as _isd.DatabaseSerializationManager)
              .getOwnTableDefinitions()
        : [],
    ..._iacc.Protocol() is _isd.DatabaseSerializationManager
        ? (_iacc.Protocol() as _isd.DatabaseSerializationManager)
              .getOwnTableDefinitions()
        : [],
  ];

  static List<_isd.TableDefinition> get _ownTableDefinitions => [
    _isd.TableDefinition(
      name: 'offline_state',
      dartName: 'OfflineState',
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
          name: 'player',
          columnType: _isd.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isd.ColumnDefinition(
          name: 'base',
          columnType: _isd.ColumnType.json,
          isNullable: false,
          dartType: 'Map<String,String>',
        ),
      ],
      foreignKeys: [],
      indexes: [],
      managed: true,
    ),
    ..._ipxd6h6s.Protocol() is _isd.DatabaseSerializationManager
        ? (_ipxd6h6s.Protocol() as _isd.DatabaseSerializationManager)
              .getOwnTableDefinitions()
        : [],
  ];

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
    if (t == _itwnqrc1.OfflineState) {
      return _itwnqrc1.OfflineState.fromJson(data) as T;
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
    if (t == _isc.getType<_itwnqrc1.OfflineState?>()) {
      return (data != null ? _itwnqrc1.OfflineState.fromJson(data) : null) as T;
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
    if (t == List<_ipxd6h6s.ChessLevel>) {
      return (data as List)
              .map((e) => deserialize<_ipxd6h6s.ChessLevel>(e))
              .toList()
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
    if (t == List<_ipxd6h6s.MoveAnalysis>) {
      return (data as List)
              .map((e) => deserialize<_ipxd6h6s.MoveAnalysis>(e))
              .toList()
          as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    if (t == List<_ipxd6h6s.CoachChatTurn>) {
      return (data as List)
              .map((e) => deserialize<_ipxd6h6s.CoachChatTurn>(e))
              .toList()
          as T;
    }
    if (t == List<_ipxd6h6s.OpeningSummary>) {
      return (data as List)
              .map((e) => deserialize<_ipxd6h6s.OpeningSummary>(e))
              .toList()
          as T;
    }
    if (t == Map<String, String>) {
      return (data as Map).map(
            (k, v) => MapEntry(deserialize<String>(k), deserialize<String>(v)),
          )
          as T;
    }
    if (t == List<_ipxd6h6s.LessonInfo>) {
      return (data as List)
              .map((e) => deserialize<_ipxd6h6s.LessonInfo>(e))
              .toList()
          as T;
    }
    if (t == List<_ipxd6h6s.PuzzleTheme>) {
      return (data as List)
              .map((e) => deserialize<_ipxd6h6s.PuzzleTheme>(e))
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
      _itwnqrc1.OfflineState => 'OfflineState',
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
      case _itwnqrc1.OfflineState():
        return 'OfflineState';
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
    className = _ipxd6h6s.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'mrchesscoach_shared.$className';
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
    if (dataClassName == 'OfflineState') {
      return deserialize<_itwnqrc1.OfflineState>(data['data']);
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
    if (dataClassName.startsWith('mrchesscoach_shared.')) {
      return _ipxd6h6s.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(20),
      });
    }
    return super.deserializeByClassName(data);
  }

  void _registerHostProtocols() {
    _iaic.Protocol().registerHostProtocol('mrchesscoach', this);
    _iacc.Protocol().registerHostProtocol('mrchesscoach', this);
    _ipxd6h6s.Protocol().registerHostProtocol('mrchesscoach', this);
  }

  @override
  _isd.Table? getTableForType(Type t) {
    {
      var protocol = _iaic.Protocol();
      var table = protocol is _isd.DatabaseSerializationManager
          ? (protocol as _isd.DatabaseSerializationManager).getTableForType(t)
          : null;
      if (table != null) {
        return table;
      }
    }
    {
      var protocol = _iacc.Protocol();
      var table = protocol is _isd.DatabaseSerializationManager
          ? (protocol as _isd.DatabaseSerializationManager).getTableForType(t)
          : null;
      if (table != null) {
        return table;
      }
    }
    {
      var protocol = _ipxd6h6s.Protocol();
      var table = protocol is _isd.DatabaseSerializationManager
          ? (protocol as _isd.DatabaseSerializationManager).getTableForType(t)
          : null;
      if (table != null) {
        return table;
      }
    }
    switch (t) {
      case _itwnqrc1.OfflineState:
        return _itwnqrc1.OfflineState.t;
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
    try {
      return _iaic.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _iacc.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
