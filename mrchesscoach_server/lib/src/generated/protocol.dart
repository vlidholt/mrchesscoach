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
import 'package:serverpod/protocol.dart' as _isp;
import 'package:serverpod/serverpod.dart' as _is;
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart'
    as _iacs;
import 'package:serverpod_auth_idp_server/serverpod_auth_idp_server.dart'
    as _iais;
import 'account/models/account_info.dart' as _i49wz26t;
import 'account/models/guest_ticket.dart' as _ikvh0mhq;
import 'account/models/sign_in_required_exception.dart' as _i5veipme;
import 'play/models/invite_info.dart' as _i9gwolfg;
import 'play/models/match_end_reason.dart' as _isl3nmmw;
import 'play/models/match_event.dart' as _i9g0czx0;
import 'play/models/match_message.dart' as _ik7o30vo;
import 'play/models/match_ping.dart' as _iai5lxns;
import 'play/models/match_seek.dart' as _ibb18etl;
import 'play/models/match_status.dart' as _imbndp4i;
import 'play/models/match_view.dart' as _izglttt6;
import 'play/models/play_home.dart' as _igqmjg2z;
import 'play/models/player_block.dart' as _ihb8za81;
import 'play/models/player_card.dart' as _iykt25zs;
import 'play/models/player_match.dart' as _ixip28ke;
import 'play/models/player_profile.dart' as _itea2iw9;
import 'play/models/player_rating.dart' as _ilm268az;
import 'play/models/player_report.dart' as _i10hex9w;
import 'play/models/tempo.dart' as _ioypg19z;
import 'play/models/tempo_rating.dart' as _il1iitsv;
import 'sync/models/offline_state.dart' as _itwnqrc1;
export 'account/models/account_info.dart';
export 'account/models/guest_ticket.dart';
export 'account/models/sign_in_required_exception.dart';
export 'play/models/invite_info.dart';
export 'play/models/match_end_reason.dart';
export 'play/models/match_event.dart';
export 'play/models/match_message.dart';
export 'play/models/match_ping.dart';
export 'play/models/match_seek.dart';
export 'play/models/match_status.dart';
export 'play/models/match_view.dart';
export 'play/models/play_home.dart';
export 'play/models/player_block.dart';
export 'play/models/player_card.dart';
export 'play/models/player_match.dart';
export 'play/models/player_profile.dart';
export 'play/models/player_rating.dart';
export 'play/models/player_report.dart';
export 'play/models/tempo.dart';
export 'play/models/tempo_rating.dart';
export 'sync/models/offline_state.dart';

class Protocol extends _is.DatabaseSerializationManager
    implements _is.DatabaseProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._().._registerHostProtocols();

  @override
  _is.ProtocolDeserialization get deserializationMetadata =>
      _is.ProtocolDeserialization.cached(
        this,
        types: const [
          _is.getType<_i49wz26t.AccountInfo>,
          _is.getType<_ikvh0mhq.GuestTicket>,
          _is.getType<_i5veipme.SignInRequiredException>,
          _is.getType<_i9gwolfg.InviteInfo>,
          _is.getType<_isl3nmmw.MatchEndReason>,
          _is.getType<_i9g0czx0.MatchEvent>,
          _is.getType<_ik7o30vo.MatchMessage>,
          _is.getType<_iai5lxns.MatchPing>,
          _is.getType<_ibb18etl.MatchSeek>,
          _is.getType<_imbndp4i.MatchStatus>,
          _is.getType<_izglttt6.MatchView>,
          _is.getType<_igqmjg2z.PlayHome>,
          _is.getType<_ihb8za81.PlayerBlock>,
          _is.getType<_iykt25zs.PlayerCard>,
          _is.getType<_ixip28ke.PlayerMatch>,
          _is.getType<_itea2iw9.PlayerProfile>,
          _is.getType<_ilm268az.PlayerRating>,
          _is.getType<_i10hex9w.PlayerReport>,
          _is.getType<_ioypg19z.Tempo>,
          _is.getType<_il1iitsv.TempoRating>,
          _is.getType<_itwnqrc1.OfflineState>,
          _is.getType<_i49wz26t.AccountInfo?>,
          _is.getType<_ikvh0mhq.GuestTicket?>,
          _is.getType<_i5veipme.SignInRequiredException?>,
          _is.getType<_i9gwolfg.InviteInfo?>,
          _is.getType<_isl3nmmw.MatchEndReason?>,
          _is.getType<_i9g0czx0.MatchEvent?>,
          _is.getType<_ik7o30vo.MatchMessage?>,
          _is.getType<_iai5lxns.MatchPing?>,
          _is.getType<_ibb18etl.MatchSeek?>,
          _is.getType<_imbndp4i.MatchStatus?>,
          _is.getType<_izglttt6.MatchView?>,
          _is.getType<_igqmjg2z.PlayHome?>,
          _is.getType<_ihb8za81.PlayerBlock?>,
          _is.getType<_iykt25zs.PlayerCard?>,
          _is.getType<_ixip28ke.PlayerMatch?>,
          _is.getType<_itea2iw9.PlayerProfile?>,
          _is.getType<_ilm268az.PlayerRating?>,
          _is.getType<_i10hex9w.PlayerReport?>,
          _is.getType<_ioypg19z.Tempo?>,
          _is.getType<_il1iitsv.TempoRating?>,
          _is.getType<_itwnqrc1.OfflineState?>,
          _is.getType<List<String>>,
          _is.getType<Map<String, String>>,
          _is.getType<List<_il1iitsv.TempoRating>>,
          _is.getType<List<_izglttt6.MatchView>>,
          _is.getType<List<_ipxd6h6s.ChessLevel>>,
          _is.getType<List<_ipxd6h6s.ChessGame>>,
          _is.getType<List<_ipxd6h6s.CoachTrophy>>,
          _is.getType<List<_ipxd6h6s.MoveAnalysis>>,
          _is.getType<List<String>>,
          _is.getType<List<_ipxd6h6s.CoachChatTurn>>,
          _is.getType<List<_ipxd6h6s.OpeningSummary>>,
          _is.getType<Map<String, String>>,
          _is.getType<List<_ipxd6h6s.LessonInfo>>,
          _is.getType<List<_ipxd6h6s.PuzzleTheme>>,
        ],
        modules: const [
          _iais.Protocol.new,
          _iacs.Protocol.new,
          _ipxd6h6s.Protocol.new,
          _isp.Protocol.new,
        ],
        classNames: const [
          'AccountInfo',
          'GuestTicket',
          'SignInRequiredException',
          'InviteInfo',
          'MatchEndReason',
          'MatchEvent',
          'MatchMessage',
          'MatchPing',
          'MatchSeek',
          'MatchStatus',
          'MatchView',
          'PlayHome',
          'PlayerBlock',
          'PlayerCard',
          'PlayerMatch',
          'PlayerProfile',
          'PlayerRating',
          'PlayerReport',
          'Tempo',
          'TempoRating',
          'OfflineState',
        ],
      );

  static List<_isp.TableDefinition> get targetTableDefinitions => [
    ..._ownTableDefinitions,
    ..._iais.Protocol().getOwnTableDefinitions(),
    ..._iacs.Protocol().getOwnTableDefinitions(),
    ..._isp.Protocol.targetTableDefinitions,
  ];

  static List<_isp.TableDefinition> get _ownTableDefinitions => [
    _isp.TableDefinition(
      name: 'guest_ticket',
      dartName: 'GuestTicket',
      schema: 'public',
      module: 'mrchesscoach',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'secretHash',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'guestId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'guest_ticket_secret_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'secretHash',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'guest_ticket_guest_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'guestId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'match_message',
      dartName: 'MatchMessage',
      schema: 'public',
      module: 'mrchesscoach',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'matchId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'senderId',
          columnType: _isp.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
        _isp.ColumnDefinition(
          name: 'reaction',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'text',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'match_message_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'matchId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'match_seek',
      dartName: 'MatchSeek',
      schema: 'public',
      module: 'mrchesscoach',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'userId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'tempo',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:Tempo',
        ),
        _isp.ColumnDefinition(
          name: 'rating',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'since',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
        _isp.ColumnDefinition(
          name: 'seenAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
        _isp.ColumnDefinition(
          name: 'matchId',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'match_seek_user_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'userId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'match_seek_tempo_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'tempo',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'matchId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'player_block',
      dartName: 'PlayerBlock',
      schema: 'public',
      module: 'mrchesscoach',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'userId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'blockedId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'player_block_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'userId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'blockedId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'player_match',
      dartName: 'PlayerMatch',
      schema: 'public',
      module: 'mrchesscoach',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'whiteId',
          columnType: _isp.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
        _isp.ColumnDefinition(
          name: 'blackId',
          columnType: _isp.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
        _isp.ColumnDefinition(
          name: 'hostId',
          columnType: _isp.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
        _isp.ColumnDefinition(
          name: 'inviteCode',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'tempo',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:Tempo',
        ),
        _isp.ColumnDefinition(
          name: 'rated',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
        ),
        _isp.ColumnDefinition(
          name: 'status',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:MatchStatus',
        ),
        _isp.ColumnDefinition(
          name: 'endReason',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'protocol:MatchEndReason?',
        ),
        _isp.ColumnDefinition(
          name: 'moves',
          columnType: _isp.ColumnType.json,
          isNullable: false,
          dartType: 'List<String>',
        ),
        _isp.ColumnDefinition(
          name: 'sanMoves',
          columnType: _isp.ColumnType.json,
          isNullable: false,
          dartType: 'List<String>',
        ),
        _isp.ColumnDefinition(
          name: 'fen',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'whiteMs',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'blackMs',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'turnStartedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'drawOfferBy',
          columnType: _isp.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
        _isp.ColumnDefinition(
          name: 'rematchOfferBy',
          columnType: _isp.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
        _isp.ColumnDefinition(
          name: 'rematchId',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'whiteRatingBefore',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'blackRatingBefore',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'whiteRatingAfter',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'blackRatingAfter',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
        _isp.ColumnDefinition(
          name: 'updatedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'player_match_white_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'whiteId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'status',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'player_match_black_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'blackId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'status',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'player_match_invite_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'inviteCode',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'player_profile',
      dartName: 'PlayerProfile',
      schema: 'public',
      module: 'mrchesscoach',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'userId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'name',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'seenAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'player_profile_user_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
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
    _isp.TableDefinition(
      name: 'player_rating',
      dartName: 'PlayerRating',
      schema: 'public',
      module: 'mrchesscoach',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'userId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'tempo',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:Tempo',
        ),
        _isp.ColumnDefinition(
          name: 'rating',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
          columnDefault: '1200.0',
        ),
        _isp.ColumnDefinition(
          name: 'deviation',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
          columnDefault: '350.0',
        ),
        _isp.ColumnDefinition(
          name: 'volatility',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
          columnDefault: '0.06',
        ),
        _isp.ColumnDefinition(
          name: 'wins',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'draws',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'losses',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'updatedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'player_rating_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'userId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'tempo',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'player_report',
      dartName: 'PlayerReport',
      schema: 'public',
      module: 'mrchesscoach',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'reporterId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'reportedId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'matchId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'reason',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'messages',
          columnType: _isp.ColumnType.json,
          isNullable: false,
          dartType: 'List<String>',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'player_report_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'reportedId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    ..._ipxd6h6s.Protocol() is _is.DatabaseSerializationManager
        ? (_ipxd6h6s.Protocol() as _is.DatabaseSerializationManager)
              .getOwnTableDefinitions()
        : [],
  ];

  static String? getClassNameFromObjectJson(dynamic data) =>
      _is.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _is.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _is.DeserializationClassNameNotFoundException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
    }

    if (t == _i49wz26t.AccountInfo) {
      return _i49wz26t.AccountInfo.fromJson(data) as T;
    }
    if (t == _ikvh0mhq.GuestTicket) {
      return _ikvh0mhq.GuestTicket.fromJson(data) as T;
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
    if (t == _iai5lxns.MatchPing) {
      return _iai5lxns.MatchPing.fromJson(data) as T;
    }
    if (t == _ibb18etl.MatchSeek) {
      return _ibb18etl.MatchSeek.fromJson(data) as T;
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
    if (t == _ihb8za81.PlayerBlock) {
      return _ihb8za81.PlayerBlock.fromJson(data) as T;
    }
    if (t == _iykt25zs.PlayerCard) {
      return _iykt25zs.PlayerCard.fromJson(data) as T;
    }
    if (t == _ixip28ke.PlayerMatch) {
      return _ixip28ke.PlayerMatch.fromJson(data) as T;
    }
    if (t == _itea2iw9.PlayerProfile) {
      return _itea2iw9.PlayerProfile.fromJson(data) as T;
    }
    if (t == _ilm268az.PlayerRating) {
      return _ilm268az.PlayerRating.fromJson(data) as T;
    }
    if (t == _i10hex9w.PlayerReport) {
      return _i10hex9w.PlayerReport.fromJson(data) as T;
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
    if (t == _is.getType<_i49wz26t.AccountInfo?>()) {
      return (data != null ? _i49wz26t.AccountInfo.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ikvh0mhq.GuestTicket?>()) {
      return (data != null ? _ikvh0mhq.GuestTicket.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i5veipme.SignInRequiredException?>()) {
      return (data != null
              ? _i5veipme.SignInRequiredException.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_i9gwolfg.InviteInfo?>()) {
      return (data != null ? _i9gwolfg.InviteInfo.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_isl3nmmw.MatchEndReason?>()) {
      return (data != null ? _isl3nmmw.MatchEndReason.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i9g0czx0.MatchEvent?>()) {
      return (data != null ? _i9g0czx0.MatchEvent.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ik7o30vo.MatchMessage?>()) {
      return (data != null ? _ik7o30vo.MatchMessage.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iai5lxns.MatchPing?>()) {
      return (data != null ? _iai5lxns.MatchPing.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ibb18etl.MatchSeek?>()) {
      return (data != null ? _ibb18etl.MatchSeek.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_imbndp4i.MatchStatus?>()) {
      return (data != null ? _imbndp4i.MatchStatus.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_izglttt6.MatchView?>()) {
      return (data != null ? _izglttt6.MatchView.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_igqmjg2z.PlayHome?>()) {
      return (data != null ? _igqmjg2z.PlayHome.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ihb8za81.PlayerBlock?>()) {
      return (data != null ? _ihb8za81.PlayerBlock.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iykt25zs.PlayerCard?>()) {
      return (data != null ? _iykt25zs.PlayerCard.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ixip28ke.PlayerMatch?>()) {
      return (data != null ? _ixip28ke.PlayerMatch.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_itea2iw9.PlayerProfile?>()) {
      return (data != null ? _itea2iw9.PlayerProfile.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ilm268az.PlayerRating?>()) {
      return (data != null ? _ilm268az.PlayerRating.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i10hex9w.PlayerReport?>()) {
      return (data != null ? _i10hex9w.PlayerReport.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ioypg19z.Tempo?>()) {
      return (data != null ? _ioypg19z.Tempo.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_il1iitsv.TempoRating?>()) {
      return (data != null ? _il1iitsv.TempoRating.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_itwnqrc1.OfflineState?>()) {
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
      } on _is.DeserializationTypeNotFoundException catch (_) {}
    }

    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _i49wz26t.AccountInfo => 'AccountInfo',
      _ikvh0mhq.GuestTicket => 'GuestTicket',
      _i5veipme.SignInRequiredException => 'SignInRequiredException',
      _i9gwolfg.InviteInfo => 'InviteInfo',
      _isl3nmmw.MatchEndReason => 'MatchEndReason',
      _i9g0czx0.MatchEvent => 'MatchEvent',
      _ik7o30vo.MatchMessage => 'MatchMessage',
      _iai5lxns.MatchPing => 'MatchPing',
      _ibb18etl.MatchSeek => 'MatchSeek',
      _imbndp4i.MatchStatus => 'MatchStatus',
      _izglttt6.MatchView => 'MatchView',
      _igqmjg2z.PlayHome => 'PlayHome',
      _ihb8za81.PlayerBlock => 'PlayerBlock',
      _iykt25zs.PlayerCard => 'PlayerCard',
      _ixip28ke.PlayerMatch => 'PlayerMatch',
      _itea2iw9.PlayerProfile => 'PlayerProfile',
      _ilm268az.PlayerRating => 'PlayerRating',
      _i10hex9w.PlayerReport => 'PlayerReport',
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
      case _ikvh0mhq.GuestTicket():
        return 'GuestTicket';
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
      case _iai5lxns.MatchPing():
        return 'MatchPing';
      case _ibb18etl.MatchSeek():
        return 'MatchSeek';
      case _imbndp4i.MatchStatus():
        return 'MatchStatus';
      case _izglttt6.MatchView():
        return 'MatchView';
      case _igqmjg2z.PlayHome():
        return 'PlayHome';
      case _ihb8za81.PlayerBlock():
        return 'PlayerBlock';
      case _iykt25zs.PlayerCard():
        return 'PlayerCard';
      case _ixip28ke.PlayerMatch():
        return 'PlayerMatch';
      case _itea2iw9.PlayerProfile():
        return 'PlayerProfile';
      case _ilm268az.PlayerRating():
        return 'PlayerRating';
      case _i10hex9w.PlayerReport():
        return 'PlayerReport';
      case _ioypg19z.Tempo():
        return 'Tempo';
      case _il1iitsv.TempoRating():
        return 'TempoRating';
      case _itwnqrc1.OfflineState():
        return 'OfflineState';
    }
    className = _iais.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_idp.$className';
    }
    className = _iacs.Protocol().getClassNameForObject(data);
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
    className = _isp.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.') ? className : 'serverpod.$className';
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
    if (dataClassName == 'GuestTicket') {
      return deserialize<_ikvh0mhq.GuestTicket>(data['data']);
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
    if (dataClassName == 'MatchPing') {
      return deserialize<_iai5lxns.MatchPing>(data['data']);
    }
    if (dataClassName == 'MatchSeek') {
      return deserialize<_ibb18etl.MatchSeek>(data['data']);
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
    if (dataClassName == 'PlayerBlock') {
      return deserialize<_ihb8za81.PlayerBlock>(data['data']);
    }
    if (dataClassName == 'PlayerCard') {
      return deserialize<_iykt25zs.PlayerCard>(data['data']);
    }
    if (dataClassName == 'PlayerMatch') {
      return deserialize<_ixip28ke.PlayerMatch>(data['data']);
    }
    if (dataClassName == 'PlayerProfile') {
      return deserialize<_itea2iw9.PlayerProfile>(data['data']);
    }
    if (dataClassName == 'PlayerRating') {
      return deserialize<_ilm268az.PlayerRating>(data['data']);
    }
    if (dataClassName == 'PlayerReport') {
      return deserialize<_i10hex9w.PlayerReport>(data['data']);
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
      return _iais.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(19),
      });
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      return _iacs.Protocol().deserializeByClassName({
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
    if (dataClassName.startsWith('serverpod.')) {
      return _isp.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(10),
      });
    }
    return super.deserializeByClassName(data);
  }

  void _registerHostProtocols() {
    _iais.Protocol().registerHostProtocol('mrchesscoach', this);
    _iacs.Protocol().registerHostProtocol('mrchesscoach', this);
    _ipxd6h6s.Protocol().registerHostProtocol('mrchesscoach', this);
  }

  @override
  _is.Table? getTableForType(Type t) {
    {
      var table = _iais.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    {
      var table = _iacs.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    {
      var protocol = _ipxd6h6s.Protocol();
      var table = protocol is _is.DatabaseSerializationManager
          ? (protocol as _is.DatabaseSerializationManager).getTableForType(t)
          : null;
      if (table != null) {
        return table;
      }
    }
    {
      var table = _isp.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    switch (t) {
      case _ikvh0mhq.GuestTicket:
        return _ikvh0mhq.GuestTicket.t;
      case _ik7o30vo.MatchMessage:
        return _ik7o30vo.MatchMessage.t;
      case _ibb18etl.MatchSeek:
        return _ibb18etl.MatchSeek.t;
      case _ihb8za81.PlayerBlock:
        return _ihb8za81.PlayerBlock.t;
      case _ixip28ke.PlayerMatch:
        return _ixip28ke.PlayerMatch.t;
      case _itea2iw9.PlayerProfile:
        return _itea2iw9.PlayerProfile.t;
      case _ilm268az.PlayerRating:
        return _ilm268az.PlayerRating.t;
      case _i10hex9w.PlayerReport:
        return _i10hex9w.PlayerReport.t;
    }
    return null;
  }

  @override
  List<_isp.TableDefinition> getTargetTableDefinitions() =>
      targetTableDefinitions;

  @override
  List<_isp.TableDefinition> getOwnTableDefinitions() => _ownTableDefinitions;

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
      return _iais.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _iacs.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
