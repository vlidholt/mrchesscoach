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
import 'package:mrchesscoach_server/src/generated/play/models/tempo.dart'
    as _i4ql52o8;
import 'package:mrchesscoach_shared/mrchesscoach_shared.dart' as _ipxd6h6s;
import 'package:serverpod/serverpod.dart' as _is;
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart'
    as _iacs;
import 'package:serverpod_auth_idp_server/serverpod_auth_idp_server.dart'
    as _iais;
import '../account/account_endpoint.dart' as _it9bm8zx;
import '../auth/anonymous_idp_endpoint.dart' as _in0zita6;
import '../auth/email_idp_endpoint.dart' as _iuc1hd5t;
import '../auth/jwt_refresh_endpoint.dart' as _inwq3ztq;
import '../chess/game_endpoint.dart' as _ixk7u8pp;
import '../coach/coach_endpoint.dart' as _i3gqcq2l;
import '../coach/learn_endpoint.dart' as _inqw29ed;
import '../coach/progress_endpoint.dart' as _if24kgls;
import '../play/play_endpoint.dart' as _ii1g43bc;
import '../sync/sync_endpoint.dart' as _imb49tzk;

class Endpoints extends _is.EndpointDispatch {
  @override
  void initializeEndpoints(_is.Server server) {
    initializeOwnEndpoints(server);
    modules['serverpod_auth_idp'] = _iais.Endpoints()
      ..initializeOwnEndpoints(server);
    modules['serverpod_auth_core'] = _iacs.Endpoints()
      ..initializeOwnEndpoints(server);
  }

  @override
  void initializeOwnEndpoints(_is.Server server) {
    var endpoints = <String, _is.Endpoint>{
      'account': _it9bm8zx.AccountEndpoint()
        ..initialize(
          server,
          'account',
          null,
        ),
      'anonymousIdp': _in0zita6.AnonymousIdpEndpoint()
        ..initialize(
          server,
          'anonymousIdp',
          null,
        ),
      'emailIdp': _iuc1hd5t.EmailIdpEndpoint()
        ..initialize(
          server,
          'emailIdp',
          null,
        ),
      'jwtRefresh': _inwq3ztq.JwtRefreshEndpoint()
        ..initialize(
          server,
          'jwtRefresh',
          null,
        ),
      'game': _ixk7u8pp.GameEndpoint()
        ..initialize(
          server,
          'game',
          null,
        ),
      'coach': _i3gqcq2l.CoachEndpoint()
        ..initialize(
          server,
          'coach',
          null,
        ),
      'learn': _inqw29ed.LearnEndpoint()
        ..initialize(
          server,
          'learn',
          null,
        ),
      'progress': _if24kgls.ProgressEndpoint()
        ..initialize(
          server,
          'progress',
          null,
        ),
      'play': _ii1g43bc.PlayEndpoint()
        ..initialize(
          server,
          'play',
          null,
        ),
      'sync': _imb49tzk.SyncEndpoint()
        ..initialize(
          server,
          'sync',
          null,
        ),
    };
    connectors['account'] = _is.EndpointConnector(
      name: 'account',
      endpoint: endpoints['account']!,
      methodConnectors: {
        'me': _is.MethodConnector(
          name: 'me',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['account'] as _it9bm8zx.AccountEndpoint).me(
                session,
              ),
        ),
        'guestTicket': _is.MethodConnector(
          name: 'guestTicket',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['account'] as _it9bm8zx.AccountEndpoint)
                  .guestTicket(session),
        ),
        'claimGuest': _is.MethodConnector(
          name: 'claimGuest',
          params: {
            'ticket': _is.ParameterDescription(
              name: 'ticket',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['account'] as _it9bm8zx.AccountEndpoint)
                  .claimGuest(
                    session,
                    params['ticket'],
                  ),
        ),
        'setName': _is.MethodConnector(
          name: 'setName',
          params: {
            'name': _is.ParameterDescription(
              name: 'name',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['account'] as _it9bm8zx.AccountEndpoint).setName(
                    session,
                    params['name'],
                  ),
        ),
        'delete': _is.MethodConnector(
          name: 'delete',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['account'] as _it9bm8zx.AccountEndpoint)
                  .delete(session),
        ),
      },
    );
    connectors['anonymousIdp'] = _is.EndpointConnector(
      name: 'anonymousIdp',
      endpoint: endpoints['anonymousIdp']!,
      methodConnectors: {
        'login': _is.MethodConnector(
          name: 'login',
          params: {
            'token': _is.ParameterDescription(
              name: 'token',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['anonymousIdp'] as _in0zita6.AnonymousIdpEndpoint)
                      .login(
                        session,
                        token: params['token'],
                      ),
        ),
      },
    );
    connectors['emailIdp'] = _is.EndpointConnector(
      name: 'emailIdp',
      endpoint: endpoints['emailIdp']!,
      methodConnectors: {
        'startOtpLogin': _is.MethodConnector(
          name: 'startOtpLogin',
          params: {
            'email': _is.ParameterDescription(
              name: 'email',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .startOtpLogin(
                    session,
                    email: params['email'],
                  ),
        ),
        'verifyOtpLoginCode': _is.MethodConnector(
          name: 'verifyOtpLoginCode',
          params: {
            'otpLoginRequestId': _is.ParameterDescription(
              name: 'otpLoginRequestId',
              type: _is.getType<_is.UuidValue>(),
              nullable: false,
            ),
            'verificationCode': _is.ParameterDescription(
              name: 'verificationCode',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .verifyOtpLoginCode(
                    session,
                    otpLoginRequestId: params['otpLoginRequestId'],
                    verificationCode: params['verificationCode'],
                  ),
        ),
        'finishOtpLogin': _is.MethodConnector(
          name: 'finishOtpLogin',
          params: {
            'otpLoginToken': _is.ParameterDescription(
              name: 'otpLoginToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .finishOtpLogin(
                    session,
                    otpLoginToken: params['otpLoginToken'],
                  ),
        ),
        'finishOtpRegistration': _is.MethodConnector(
          name: 'finishOtpRegistration',
          params: {
            'otpLoginToken': _is.ParameterDescription(
              name: 'otpLoginToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'password': _is.ParameterDescription(
              name: 'password',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .finishOtpRegistration(
                    session,
                    otpLoginToken: params['otpLoginToken'],
                    password: params['password'],
                  ),
        ),
        'login': _is.MethodConnector(
          name: 'login',
          params: {
            'email': _is.ParameterDescription(
              name: 'email',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'password': _is.ParameterDescription(
              name: 'password',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint).login(
                    session,
                    email: params['email'],
                    password: params['password'],
                  ),
        ),
        'startRegistration': _is.MethodConnector(
          name: 'startRegistration',
          params: {
            'email': _is.ParameterDescription(
              name: 'email',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .startRegistration(
                    session,
                    email: params['email'],
                  ),
        ),
        'verifyRegistrationCode': _is.MethodConnector(
          name: 'verifyRegistrationCode',
          params: {
            'accountRequestId': _is.ParameterDescription(
              name: 'accountRequestId',
              type: _is.getType<_is.UuidValue>(),
              nullable: false,
            ),
            'verificationCode': _is.ParameterDescription(
              name: 'verificationCode',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .verifyRegistrationCode(
                    session,
                    accountRequestId: params['accountRequestId'],
                    verificationCode: params['verificationCode'],
                  ),
        ),
        'finishRegistration': _is.MethodConnector(
          name: 'finishRegistration',
          params: {
            'registrationToken': _is.ParameterDescription(
              name: 'registrationToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'password': _is.ParameterDescription(
              name: 'password',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .finishRegistration(
                    session,
                    registrationToken: params['registrationToken'],
                    password: params['password'],
                  ),
        ),
        'startPasswordReset': _is.MethodConnector(
          name: 'startPasswordReset',
          params: {
            'email': _is.ParameterDescription(
              name: 'email',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .startPasswordReset(
                    session,
                    email: params['email'],
                  ),
        ),
        'verifyPasswordResetCode': _is.MethodConnector(
          name: 'verifyPasswordResetCode',
          params: {
            'passwordResetRequestId': _is.ParameterDescription(
              name: 'passwordResetRequestId',
              type: _is.getType<_is.UuidValue>(),
              nullable: false,
            ),
            'verificationCode': _is.ParameterDescription(
              name: 'verificationCode',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .verifyPasswordResetCode(
                    session,
                    passwordResetRequestId: params['passwordResetRequestId'],
                    verificationCode: params['verificationCode'],
                  ),
        ),
        'finishPasswordReset': _is.MethodConnector(
          name: 'finishPasswordReset',
          params: {
            'finishPasswordResetToken': _is.ParameterDescription(
              name: 'finishPasswordResetToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'newPassword': _is.ParameterDescription(
              name: 'newPassword',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .finishPasswordReset(
                    session,
                    finishPasswordResetToken:
                        params['finishPasswordResetToken'],
                    newPassword: params['newPassword'],
                  ),
        ),
        'hasAccount': _is.MethodConnector(
          name: 'hasAccount',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .hasAccount(session),
        ),
      },
    );
    connectors['jwtRefresh'] = _is.EndpointConnector(
      name: 'jwtRefresh',
      endpoint: endpoints['jwtRefresh']!,
      methodConnectors: {
        'refreshAccessToken': _is.MethodConnector(
          name: 'refreshAccessToken',
          params: {
            'refreshToken': _is.ParameterDescription(
              name: 'refreshToken',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['jwtRefresh'] as _inwq3ztq.JwtRefreshEndpoint)
                      .refreshAccessToken(
                        session,
                        refreshToken: params['refreshToken'],
                      ),
        ),
      },
    );
    connectors['game'] = _is.EndpointConnector(
      name: 'game',
      endpoint: endpoints['game']!,
      methodConnectors: {
        'levels': _is.MethodConnector(
          name: 'levels',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['game'] as _ixk7u8pp.GameEndpoint).levels(session),
        ),
        'startGame': _is.MethodConnector(
          name: 'startGame',
          params: {
            'level': _is.ParameterDescription(
              name: 'level',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'color': _is.ParameterDescription(
              name: 'color',
              type: _is.getType<_ipxd6h6s.PlayerColor?>(),
              nullable: true,
            ),
            'coachEnabled': _is.ParameterDescription(
              name: 'coachEnabled',
              type: _is.getType<bool>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['game'] as _ixk7u8pp.GameEndpoint).startGame(
                    session,
                    params['level'],
                    params['color'],
                    params['coachEnabled'],
                  ),
        ),
        'activeGame': _is.MethodConnector(
          name: 'activeGame',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['game'] as _ixk7u8pp.GameEndpoint)
                  .activeGame(session),
        ),
        'finishedGames': _is.MethodConnector(
          name: 'finishedGames',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['game'] as _ixk7u8pp.GameEndpoint)
                  .finishedGames(session),
        ),
        'trophies': _is.MethodConnector(
          name: 'trophies',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['game'] as _ixk7u8pp.GameEndpoint).trophies(
                session,
              ),
        ),
        'showBest': _is.MethodConnector(
          name: 'showBest',
          params: {
            'gameId': _is.ParameterDescription(
              name: 'gameId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['game'] as _ixk7u8pp.GameEndpoint).showBest(
                session,
                params['gameId'],
              ),
        ),
        'getGame': _is.MethodConnector(
          name: 'getGame',
          params: {
            'gameId': _is.ParameterDescription(
              name: 'gameId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['game'] as _ixk7u8pp.GameEndpoint).getGame(
                session,
                params['gameId'],
              ),
        ),
        'move': _is.MethodConnector(
          name: 'move',
          params: {
            'gameId': _is.ParameterDescription(
              name: 'gameId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'uci': _is.ParameterDescription(
              name: 'uci',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['game'] as _ixk7u8pp.GameEndpoint).move(
                session,
                params['gameId'],
                params['uci'],
              ),
        ),
        'retry': _is.MethodConnector(
          name: 'retry',
          params: {
            'gameId': _is.ParameterDescription(
              name: 'gameId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['game'] as _ixk7u8pp.GameEndpoint).retry(
                session,
                params['gameId'],
              ),
        ),
        'playOn': _is.MethodConnector(
          name: 'playOn',
          params: {
            'gameId': _is.ParameterDescription(
              name: 'gameId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['game'] as _ixk7u8pp.GameEndpoint).playOn(
                session,
                params['gameId'],
              ),
        ),
        'undo': _is.MethodConnector(
          name: 'undo',
          params: {
            'gameId': _is.ParameterDescription(
              name: 'gameId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['game'] as _ixk7u8pp.GameEndpoint).undo(
                session,
                params['gameId'],
              ),
        ),
        'resign': _is.MethodConnector(
          name: 'resign',
          params: {
            'gameId': _is.ParameterDescription(
              name: 'gameId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['game'] as _ixk7u8pp.GameEndpoint).resign(
                session,
                params['gameId'],
              ),
        ),
      },
    );
    connectors['coach'] = _is.EndpointConnector(
      name: 'coach',
      endpoint: endpoints['coach']!,
      methodConnectors: {
        'explainMove': _is.MethodConnector(
          name: 'explainMove',
          params: {
            'gameId': _is.ParameterDescription(
              name: 'gameId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'ply': _is.ParameterDescription(
              name: 'ply',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['coach'] as _i3gqcq2l.CoachEndpoint).explainMove(
                    session,
                    params['gameId'],
                    params['ply'],
                  ),
        ),
        'moveVerdicts': _is.MethodConnector(
          name: 'moveVerdicts',
          params: {
            'gameId': _is.ParameterDescription(
              name: 'gameId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['coach'] as _i3gqcq2l.CoachEndpoint).moveVerdicts(
                    session,
                    params['gameId'],
                  ),
        ),
        'hint': _is.MethodConnector(
          name: 'hint',
          params: {
            'gameId': _is.ParameterDescription(
              name: 'gameId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'level': _is.ParameterDescription(
              name: 'level',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['coach'] as _i3gqcq2l.CoachEndpoint).hint(
                session,
                params['gameId'],
                params['level'],
              ),
        ),
        'threat': _is.MethodConnector(
          name: 'threat',
          params: {
            'gameId': _is.ParameterDescription(
              name: 'gameId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['coach'] as _i3gqcq2l.CoachEndpoint).threat(
                session,
                params['gameId'],
              ),
        ),
        'ask': _is.MethodConnector(
          name: 'ask',
          params: {
            'fen': _is.ParameterDescription(
              name: 'fen',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'recentSan': _is.ParameterDescription(
              name: 'recentSan',
              type: _is.getType<List<String>>(),
              nullable: false,
            ),
            'question': _is.ParameterDescription(
              name: 'question',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'history': _is.ParameterDescription(
              name: 'history',
              type: _is.getType<List<_ipxd6h6s.CoachChatTurn>>(),
              nullable: false,
            ),
            'studentColor': _is.ParameterDescription(
              name: 'studentColor',
              type: _is.getType<_ipxd6h6s.PlayerColor?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['coach'] as _i3gqcq2l.CoachEndpoint).ask(
                session,
                params['fen'],
                params['recentSan'],
                params['question'],
                params['history'],
                params['studentColor'],
              ),
        ),
        'review': _is.MethodConnector(
          name: 'review',
          params: {
            'gameId': _is.ParameterDescription(
              name: 'gameId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['coach'] as _i3gqcq2l.CoachEndpoint).review(
                session,
                params['gameId'],
              ),
        ),
      },
    );
    connectors['learn'] = _is.EndpointConnector(
      name: 'learn',
      endpoint: endpoints['learn']!,
      methodConnectors: {
        'openings': _is.MethodConnector(
          name: 'openings',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['learn'] as _inqw29ed.LearnEndpoint)
                  .openings(session),
        ),
        'opening': _is.MethodConnector(
          name: 'opening',
          params: {
            'id': _is.ParameterDescription(
              name: 'id',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['learn'] as _inqw29ed.LearnEndpoint).opening(
                    session,
                    params['id'],
                  ),
        ),
        'completeOpening': _is.MethodConnector(
          name: 'completeOpening',
          params: {
            'id': _is.ParameterDescription(
              name: 'id',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['learn'] as _inqw29ed.LearnEndpoint)
                  .completeOpening(
                    session,
                    params['id'],
                  ),
        ),
        'rulesDone': _is.MethodConnector(
          name: 'rulesDone',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['learn'] as _inqw29ed.LearnEndpoint)
                  .rulesDone(session),
        ),
        'completeRules': _is.MethodConnector(
          name: 'completeRules',
          params: {
            'id': _is.ParameterDescription(
              name: 'id',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['learn'] as _inqw29ed.LearnEndpoint).completeRules(
                    session,
                    params['id'],
                  ),
        ),
        'legalMoves': _is.MethodConnector(
          name: 'legalMoves',
          params: {
            'fen': _is.ParameterDescription(
              name: 'fen',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['learn'] as _inqw29ed.LearnEndpoint).legalMoves(
                    session,
                    params['fen'],
                  ),
        ),
        'startOpeningGame': _is.MethodConnector(
          name: 'startOpeningGame',
          params: {
            'id': _is.ParameterDescription(
              name: 'id',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'level': _is.ParameterDescription(
              name: 'level',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['learn'] as _inqw29ed.LearnEndpoint)
                  .startOpeningGame(
                    session,
                    params['id'],
                    params['level'],
                  ),
        ),
        'lessons': _is.MethodConnector(
          name: 'lessons',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['learn'] as _inqw29ed.LearnEndpoint)
                  .lessons(session),
        ),
        'startLesson': _is.MethodConnector(
          name: 'startLesson',
          params: {
            'id': _is.ParameterDescription(
              name: 'id',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['learn'] as _inqw29ed.LearnEndpoint).startLesson(
                    session,
                    params['id'],
                  ),
        ),
        'puzzleSets': _is.MethodConnector(
          name: 'puzzleSets',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['learn'] as _inqw29ed.LearnEndpoint)
                  .puzzleSets(session),
        ),
        'nextPuzzle': _is.MethodConnector(
          name: 'nextPuzzle',
          params: {
            'setKey': _is.ParameterDescription(
              name: 'setKey',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['learn'] as _inqw29ed.LearnEndpoint).nextPuzzle(
                    session,
                    params['setKey'],
                  ),
        ),
        'puzzleHome': _is.MethodConnector(
          name: 'puzzleHome',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['learn'] as _inqw29ed.LearnEndpoint)
                  .puzzleHome(session),
        ),
        'mateLevel': _is.MethodConnector(
          name: 'mateLevel',
          params: {
            'mateIn': _is.ParameterDescription(
              name: 'mateIn',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'level': _is.ParameterDescription(
              name: 'level',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['learn'] as _inqw29ed.LearnEndpoint).mateLevel(
                    session,
                    params['mateIn'],
                    params['level'],
                  ),
        ),
        'dailyPuzzle': _is.MethodConnector(
          name: 'dailyPuzzle',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['learn'] as _inqw29ed.LearnEndpoint)
                  .dailyPuzzle(session),
        ),
        'puzzleHint': _is.MethodConnector(
          name: 'puzzleHint',
          params: {
            'puzzleId': _is.ParameterDescription(
              name: 'puzzleId',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'wholeMove': _is.ParameterDescription(
              name: 'wholeMove',
              type: _is.getType<bool>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['learn'] as _inqw29ed.LearnEndpoint).puzzleHint(
                    session,
                    params['puzzleId'],
                    params['wholeMove'],
                  ),
        ),
        'puzzleMove': _is.MethodConnector(
          name: 'puzzleMove',
          params: {
            'puzzleId': _is.ParameterDescription(
              name: 'puzzleId',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'uci': _is.ParameterDescription(
              name: 'uci',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['learn'] as _inqw29ed.LearnEndpoint).puzzleMove(
                    session,
                    params['puzzleId'],
                    params['uci'],
                  ),
        ),
        'explainPuzzle': _is.MethodConnector(
          name: 'explainPuzzle',
          params: {
            'puzzleId': _is.ParameterDescription(
              name: 'puzzleId',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['learn'] as _inqw29ed.LearnEndpoint).explainPuzzle(
                    session,
                    params['puzzleId'],
                  ),
        ),
        'nextMistake': _is.MethodConnector(
          name: 'nextMistake',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['learn'] as _inqw29ed.LearnEndpoint)
                  .nextMistake(session),
        ),
        'mistakeMove': _is.MethodConnector(
          name: 'mistakeMove',
          params: {
            'analysisId': _is.ParameterDescription(
              name: 'analysisId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'uci': _is.ParameterDescription(
              name: 'uci',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['learn'] as _inqw29ed.LearnEndpoint).mistakeMove(
                    session,
                    params['analysisId'],
                    params['uci'],
                  ),
        ),
      },
    );
    connectors['progress'] = _is.EndpointConnector(
      name: 'progress',
      endpoint: endpoints['progress']!,
      methodConnectors: {
        'progress': _is.MethodConnector(
          name: 'progress',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['progress'] as _if24kgls.ProgressEndpoint)
                  .progress(session),
        ),
      },
    );
    connectors['play'] = _is.EndpointConnector(
      name: 'play',
      endpoint: endpoints['play']!,
      methodConnectors: {
        'inviteInfo': _is.MethodConnector(
          name: 'inviteInfo',
          params: {
            'code': _is.ParameterDescription(
              name: 'code',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['play'] as _ii1g43bc.PlayEndpoint).inviteInfo(
                    session,
                    params['code'],
                  ),
        ),
        'invite': _is.MethodConnector(
          name: 'invite',
          params: {
            'tempo': _is.ParameterDescription(
              name: 'tempo',
              type: _is.getType<_i4ql52o8.Tempo>(),
              nullable: false,
            ),
            'rated': _is.ParameterDescription(
              name: 'rated',
              type: _is.getType<bool>(),
              nullable: false,
            ),
            'color': _is.ParameterDescription(
              name: 'color',
              type: _is.getType<_ipxd6h6s.PlayerColor?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['play'] as _ii1g43bc.PlayEndpoint).invite(
                session,
                params['tempo'],
                params['rated'],
                params['color'],
              ),
        ),
        'acceptInvite': _is.MethodConnector(
          name: 'acceptInvite',
          params: {
            'code': _is.ParameterDescription(
              name: 'code',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['play'] as _ii1g43bc.PlayEndpoint).acceptInvite(
                    session,
                    params['code'],
                  ),
        ),
        'seek': _is.MethodConnector(
          name: 'seek',
          params: {
            'tempo': _is.ParameterDescription(
              name: 'tempo',
              type: _is.getType<_i4ql52o8.Tempo>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['play'] as _ii1g43bc.PlayEndpoint).seek(
                session,
                params['tempo'],
              ),
        ),
        'cancelSeek': _is.MethodConnector(
          name: 'cancelSeek',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['play'] as _ii1g43bc.PlayEndpoint)
                  .cancelSeek(session),
        ),
        'move': _is.MethodConnector(
          name: 'move',
          params: {
            'matchId': _is.ParameterDescription(
              name: 'matchId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'uci': _is.ParameterDescription(
              name: 'uci',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['play'] as _ii1g43bc.PlayEndpoint).move(
                session,
                params['matchId'],
                params['uci'],
              ),
        ),
        'resign': _is.MethodConnector(
          name: 'resign',
          params: {
            'matchId': _is.ParameterDescription(
              name: 'matchId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['play'] as _ii1g43bc.PlayEndpoint).resign(
                session,
                params['matchId'],
              ),
        ),
        'draw': _is.MethodConnector(
          name: 'draw',
          params: {
            'matchId': _is.ParameterDescription(
              name: 'matchId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'accept': _is.ParameterDescription(
              name: 'accept',
              type: _is.getType<bool>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['play'] as _ii1g43bc.PlayEndpoint).draw(
                session,
                params['matchId'],
                params['accept'],
              ),
        ),
        'rematch': _is.MethodConnector(
          name: 'rematch',
          params: {
            'matchId': _is.ParameterDescription(
              name: 'matchId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['play'] as _ii1g43bc.PlayEndpoint).rematch(
                session,
                params['matchId'],
              ),
        ),
        'react': _is.MethodConnector(
          name: 'react',
          params: {
            'matchId': _is.ParameterDescription(
              name: 'matchId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'reaction': _is.ParameterDescription(
              name: 'reaction',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['play'] as _ii1g43bc.PlayEndpoint).react(
                session,
                params['matchId'],
                params['reaction'],
              ),
        ),
        'chat': _is.MethodConnector(
          name: 'chat',
          params: {
            'matchId': _is.ParameterDescription(
              name: 'matchId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'text': _is.ParameterDescription(
              name: 'text',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['play'] as _ii1g43bc.PlayEndpoint).chat(
                session,
                params['matchId'],
                params['text'],
              ),
        ),
        'report': _is.MethodConnector(
          name: 'report',
          params: {
            'matchId': _is.ParameterDescription(
              name: 'matchId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'reason': _is.ParameterDescription(
              name: 'reason',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['play'] as _ii1g43bc.PlayEndpoint).report(
                session,
                params['matchId'],
                params['reason'],
              ),
        ),
        'block': _is.MethodConnector(
          name: 'block',
          params: {
            'matchId': _is.ParameterDescription(
              name: 'matchId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['play'] as _ii1g43bc.PlayEndpoint).block(
                session,
                params['matchId'],
              ),
        ),
        'home': _is.MethodConnector(
          name: 'home',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['play'] as _ii1g43bc.PlayEndpoint).home(session),
        ),
        'watch': _is.MethodStreamConnector(
          name: 'watch',
          params: {
            'matchId': _is.ParameterDescription(
              name: 'matchId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          streamParams: {},
          returnType: _is.MethodStreamReturnType.streamType,
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
                Map<String, Stream> streamParams,
              ) => (endpoints['play'] as _ii1g43bc.PlayEndpoint).watch(
                session,
                params['matchId'],
              ),
        ),
        'watchHome': _is.MethodStreamConnector(
          name: 'watchHome',
          params: {},
          streamParams: {},
          returnType: _is.MethodStreamReturnType.streamType,
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
                Map<String, Stream> streamParams,
              ) => (endpoints['play'] as _ii1g43bc.PlayEndpoint).watchHome(
                session,
              ),
        ),
      },
    );
    connectors['sync'] = _is.EndpointConnector(
      name: 'sync',
      endpoint: endpoints['sync']!,
      methodConnectors: {
        'download': _is.MethodConnector(
          name: 'download',
          params: {
            'games': _is.ParameterDescription(
              name: 'games',
              type: _is.getType<bool>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['sync'] as _imb49tzk.SyncEndpoint).download(
                session,
                params['games'],
              ),
        ),
        'upload': _is.MethodConnector(
          name: 'upload',
          params: {
            'changes': _is.ParameterDescription(
              name: 'changes',
              type: _is.getType<_ipxd6h6s.PlayerData>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['sync'] as _imb49tzk.SyncEndpoint).upload(
                session,
                params['changes'],
              ),
        ),
      },
    );
  }
}
