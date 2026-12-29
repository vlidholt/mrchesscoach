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
import 'dart:async' as _ida;
import 'package:http/http.dart' as _i85jenna;
import 'package:mrchesscoach_client/src/protocol/account/models/account_info.dart'
    as _ibhv09bx;
import 'package:mrchesscoach_client/src/protocol/play/models/invite_info.dart'
    as _i8a3bh0o;
import 'package:mrchesscoach_client/src/protocol/play/models/match_event.dart'
    as _inv5xmea;
import 'package:mrchesscoach_client/src/protocol/play/models/match_message.dart'
    as _i5sa0svk;
import 'package:mrchesscoach_client/src/protocol/play/models/match_view.dart'
    as _ioxd5980;
import 'package:mrchesscoach_client/src/protocol/play/models/play_home.dart'
    as _ik8vnlll;
import 'package:mrchesscoach_client/src/protocol/play/models/tempo.dart'
    as _iy0hhawo;
import 'package:mrchesscoach_shared/mrchesscoach_shared.dart' as _ipxd6h6s;
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _iacc;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _iaic;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'package:serverpod_database/serverpod_database.dart' as _isd;
import 'protocol.dart' as _il2as5qe;
import 'package:mrchesscoach_client/migrations/migration_registry.dart';

/// Who is playing, and what happens to a guest's progress at the sign-in.
/// {@category Endpoint}
class EndpointAccount extends _isc.EndpointRef {
  EndpointAccount(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'account';

  _ida.Future<_ibhv09bx.AccountInfo> me() =>
      caller.callServerEndpoint<_ibhv09bx.AccountInfo>(
        'account',
        'me',
        {},
      );

  /// A one-time secret that a guest asks for before signing in. After the
  /// sign-in, [claimGuest] moves the guest's progress to the account.
  _ida.Future<String?> guestTicket() => caller.callServerEndpoint<String?>(
    'account',
    'guestTicket',
    {},
  );

  _ida.Future<bool> claimGuest(String ticket) =>
      caller.callServerEndpoint<bool>(
        'account',
        'claimGuest',
        {'ticket': ticket},
      );

  /// Sets the name that other players see.
  _ida.Future<_ibhv09bx.AccountInfo> setName(String name) =>
      caller.callServerEndpoint<_ibhv09bx.AccountInfo>(
        'account',
        'setName',
        {'name': name},
      );

  /// Deletes the account with everything in it.
  _ida.Future<void> delete() => caller.callServerEndpoint<void>(
    'account',
    'delete',
    {},
  );
}

/// Lets the app start without a sign-in: a guest gets a user of their own.
/// {@category Endpoint}
class EndpointAnonymousIdp extends _iaic.EndpointAnonymousIdpBase {
  EndpointAnonymousIdp(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'anonymousIdp';

  /// Creates a new anonymous account and returns its session.
  ///
  /// Invokes the [AnonymousIdp.beforeAnonymousAccount] callback if configured,
  /// which may prevent account creation if the endpoint is protected.
  @override
  _ida.Future<_iacc.AuthSuccess> login({String? token}) =>
      caller.callServerEndpoint<_iacc.AuthSuccess>(
        'anonymousIdp',
        'login',
        {'token': token},
      );
}

/// By extending [EmailOtpIdpBaseEndpoint], the email identity provider
/// endpoints, including the passwordless sign-in with one-time passwords, are
/// made available on the server and enable the corresponding sign-in widget
/// on the client.
///
/// Extend [EmailIdpBaseEndpoint] instead for the password based sign-in only.
/// {@category Endpoint}
class EndpointEmailIdp extends _iaic.EndpointEmailOtpIdpBase {
  EndpointEmailIdp(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'emailIdp';

  /// Starts a passwordless login by sending a one-time password to [email].
  ///
  /// The code is sent whether or not an account is registered for the email.
  /// If none is, verifying the code lets the user create a new account.
  ///
  /// Always returns a login request ID, which must be passed to
  /// [verifyOtpLoginCode] together with the one-time password.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.policyViolation] if the email is
  ///   not valid.
  /// - [EmailAccountRequestExceptionReason.tooManyAttempts] if too many
  ///   one-time passwords have been requested for the email.
  @override
  _ida.Future<_isc.UuidValue> startOtpLogin({required String email}) =>
      caller.callServerEndpoint<_isc.UuidValue>(
        'emailIdp',
        'startOtpLogin',
        {'email': email},
      );

  /// Verifies a one-time password and returns a token to complete the login.
  ///
  /// If [EmailAccountOtpVerificationResult.accountExists] is `true`, pass the
  /// token to [finishOtpLogin] to sign in. Otherwise, have the user accept the
  /// terms (and optionally set a password if
  /// [EmailAccountOtpVerificationResult.allowPassword] is `true`) and pass it
  /// to [finishOtpRegistration] to create the account.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the login request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.tooManyAttempts] if the user has
  ///   made too many attempts to verify the code.
  /// - [EmailAccountRequestExceptionReason.invalid] if no request exists for
  ///   the given [otpLoginRequestId] or [verificationCode] is invalid.
  @override
  _ida.Future<_iaic.EmailAccountOtpVerificationResult> verifyOtpLoginCode({
    required _isc.UuidValue otpLoginRequestId,
    required String verificationCode,
  }) => caller.callServerEndpoint<_iaic.EmailAccountOtpVerificationResult>(
    'emailIdp',
    'verifyOtpLoginCode',
    {
      'otpLoginRequestId': otpLoginRequestId,
      'verificationCode': verificationCode,
    },
  );

  /// Completes a passwordless login for an existing account and returns a new
  /// session.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the login request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.invalid] if the [otpLoginToken] is
  ///   invalid or no account exists for the email.
  ///
  /// Throws an [AuthUserBlockedException] if the auth user is blocked.
  @override
  _ida.Future<_iacc.AuthSuccess> finishOtpLogin({
    required String otpLoginToken,
  }) => caller.callServerEndpoint<_iacc.AuthSuccess>(
    'emailIdp',
    'finishOtpLogin',
    {'otpLoginToken': otpLoginToken},
  );

  /// Completes a passwordless login for an email without an account, by
  /// creating a new auth user with a profile and attaching the verified email
  /// to it.
  ///
  /// Must only be called after the user accepted the terms. The [password] is
  /// optional, and may only be set if
  /// [EmailAccountOtpVerificationResult.allowPassword] was `true`.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the login request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.policyViolation] if a password is
  ///   given but not allowed, or it does not comply with the password policy.
  /// - [EmailAccountRequestExceptionReason.invalid] if the [otpLoginToken] is
  ///   invalid or an account already exists for the email.
  ///
  /// Returns a session for the newly created user.
  @override
  _ida.Future<_iacc.AuthSuccess> finishOtpRegistration({
    required String otpLoginToken,
    String? password,
  }) => caller.callServerEndpoint<_iacc.AuthSuccess>(
    'emailIdp',
    'finishOtpRegistration',
    {
      'otpLoginToken': otpLoginToken,
      'password': password,
    },
  );

  /// Logs in the user and returns a new session.
  ///
  /// Throws an [EmailAccountLoginException] in case of errors, with reason:
  /// - [EmailAccountLoginExceptionReason.invalidCredentials] if the email or
  ///   password is incorrect.
  /// - [EmailAccountLoginExceptionReason.tooManyAttempts] if there have been
  ///   too many failed login attempts.
  ///
  /// Throws an [AuthUserBlockedException] if the auth user is blocked.
  @override
  _ida.Future<_iacc.AuthSuccess> login({
    required String email,
    required String password,
  }) => caller.callServerEndpoint<_iacc.AuthSuccess>(
    'emailIdp',
    'login',
    {
      'email': email,
      'password': password,
    },
  );

  /// Starts the registration for a new user account with an email-based login
  /// associated to it.
  ///
  /// Upon successful completion of this method, an email will have been
  /// sent to [email] with a verification link, which the user must open to
  /// complete the registration.
  ///
  /// Returns an account request ID, which can be used to complete the
  /// registration. If the email is already registered, the returned ID will not
  /// be valid.
  ///
  /// Throws an [EmailAccountRequestException] with reason
  /// [EmailAccountRequestExceptionReason.tooManyAttempts] if too many
  /// registrations have been started for [email] within the configured
  /// timeframe.
  @override
  _ida.Future<_isc.UuidValue> startRegistration({required String email}) =>
      caller.callServerEndpoint<_isc.UuidValue>(
        'emailIdp',
        'startRegistration',
        {'email': email},
      );

  /// Verifies an account request code and returns a token
  /// that can be used to complete the account creation.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the account request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.policyViolation] if the password
  ///   does not comply with the password policy.
  /// - [EmailAccountRequestExceptionReason.invalid] if no request exists
  ///   for the given [accountRequestId] or [verificationCode] is invalid.
  @override
  _ida.Future<String> verifyRegistrationCode({
    required _isc.UuidValue accountRequestId,
    required String verificationCode,
  }) => caller.callServerEndpoint<String>(
    'emailIdp',
    'verifyRegistrationCode',
    {
      'accountRequestId': accountRequestId,
      'verificationCode': verificationCode,
    },
  );

  /// Completes a new account registration, creating a new auth user with a
  /// profile and attaching the given email account to it.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the account request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.policyViolation] if the password
  ///   does not comply with the password policy.
  /// - [EmailAccountRequestExceptionReason.invalid] if the [registrationToken]
  ///   is invalid.
  ///
  /// Throws an [AuthUserBlockedException] if the auth user is blocked.
  ///
  /// Returns a session for the newly created user.
  @override
  _ida.Future<_iacc.AuthSuccess> finishRegistration({
    required String registrationToken,
    required String password,
  }) => caller.callServerEndpoint<_iacc.AuthSuccess>(
    'emailIdp',
    'finishRegistration',
    {
      'registrationToken': registrationToken,
      'password': password,
    },
  );

  /// Requests a password reset for [email].
  ///
  /// If the email address is registered, an email with reset instructions will
  /// be send out. If the email is unknown, this method will have no effect.
  ///
  /// Always returns a password reset request ID, which can be used to complete
  /// the reset. If the email is not registered, the returned ID will not be
  /// valid.
  ///
  /// Throws an [EmailAccountPasswordResetException] in case of errors, with reason:
  /// - [EmailAccountPasswordResetExceptionReason.tooManyAttempts] if the user has
  ///   made too many attempts trying to request a password reset.
  ///
  @override
  _ida.Future<_isc.UuidValue> startPasswordReset({required String email}) =>
      caller.callServerEndpoint<_isc.UuidValue>(
        'emailIdp',
        'startPasswordReset',
        {'email': email},
      );

  /// Verifies a password reset code and returns a finishPasswordResetToken
  /// that can be used to finish the password reset.
  ///
  /// Throws an [EmailAccountPasswordResetException] in case of errors, with reason:
  /// - [EmailAccountPasswordResetExceptionReason.expired] if the password reset
  ///   request has already expired.
  /// - [EmailAccountPasswordResetExceptionReason.tooManyAttempts] if the user has
  ///   made too many attempts trying to verify the password reset.
  /// - [EmailAccountPasswordResetExceptionReason.invalid] if no request exists
  ///   for the given [passwordResetRequestId] or [verificationCode] is invalid.
  ///
  /// If multiple steps are required to complete the password reset, this endpoint
  /// should be overridden to return credentials for the next step instead
  /// of the credentials for setting the password.
  @override
  _ida.Future<String> verifyPasswordResetCode({
    required _isc.UuidValue passwordResetRequestId,
    required String verificationCode,
  }) => caller.callServerEndpoint<String>(
    'emailIdp',
    'verifyPasswordResetCode',
    {
      'passwordResetRequestId': passwordResetRequestId,
      'verificationCode': verificationCode,
    },
  );

  /// Completes a password reset request by setting a new password.
  ///
  /// The [verificationCode] returned from [verifyPasswordResetCode] is used to
  /// validate the password reset request.
  ///
  /// Throws an [EmailAccountPasswordResetException] in case of errors, with reason:
  /// - [EmailAccountPasswordResetExceptionReason.expired] if the password reset
  ///   request has already expired.
  /// - [EmailAccountPasswordResetExceptionReason.policyViolation] if the new
  ///   password does not comply with the password policy.
  /// - [EmailAccountPasswordResetExceptionReason.invalid] if no request exists
  ///   for the given [passwordResetRequestId] or [verificationCode] is invalid.
  ///
  /// Throws an [AuthUserBlockedException] if the auth user is blocked.
  @override
  _ida.Future<void> finishPasswordReset({
    required String finishPasswordResetToken,
    required String newPassword,
  }) => caller.callServerEndpoint<void>(
    'emailIdp',
    'finishPasswordReset',
    {
      'finishPasswordResetToken': finishPasswordResetToken,
      'newPassword': newPassword,
    },
  );

  @override
  _ida.Future<bool> hasAccount() => caller.callServerEndpoint<bool>(
    'emailIdp',
    'hasAccount',
    {},
  );
}

/// By extending [RefreshJwtTokensEndpoint], the JWT token refresh endpoint
/// is made available on the server and enables automatic token refresh on the client.
/// {@category Endpoint}
class EndpointJwtRefresh extends _iacc.EndpointRefreshJwtTokens {
  EndpointJwtRefresh(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'jwtRefresh';

  /// Creates a new token pair for the given [refreshToken].
  ///
  /// If [refreshToken] is omitted, cookie-mode web clients fall back to the
  /// configured HttpOnly refresh cookie. When neither source is present this
  /// throws [RefreshTokenNotFoundException], the same public "no usable refresh
  /// credential" exception used for unknown refresh tokens.
  ///
  /// Can throw the following exceptions:
  /// -[RefreshTokenMalformedException]: refresh token is malformed and could
  ///   not be parsed. Not expected to happen for tokens issued by the server.
  /// -[RefreshTokenNotFoundException]: refresh token is unknown to the server.
  ///   Either the token was deleted or generated by a different server.
  /// -[RefreshTokenExpiredException]: refresh token has expired. Will happen
  ///   only if it has not been used within configured `refreshTokenLifetime`.
  /// -[RefreshTokenInvalidSecretException]: refresh token is incorrect, meaning
  ///   it does not refer to the current secret refresh token. This indicates
  ///   either a malfunctioning client or a malicious attempt by someone who has
  ///   obtained the refresh token. In this case the underlying refresh token
  ///   will be deleted, and access to it will expire fully when the last access
  ///   token is elapsed.
  ///
  /// This endpoint is unauthenticated, meaning the client won't include any
  /// authentication information with the call.
  @override
  _ida.Future<_iacc.AuthSuccess> refreshAccessToken({String? refreshToken}) =>
      caller.callServerEndpoint<_iacc.AuthSuccess>(
        'jwtRefresh',
        'refreshAccessToken',
        {'refreshToken': refreshToken},
        authenticated: false,
      );
}

/// Plays chess against the coach. Every game belongs to the signed-in user,
/// and the server is the authority on the rules.
///
/// With the coach on, every move gets a verdict, and after a mistake the
/// game pauses until the player retries or plays on.
/// {@category Endpoint}
class EndpointGame extends _isc.EndpointRef {
  EndpointGame(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'game';

  /// The difficulty levels, weakest first.
  _ida.Future<List<_ipxd6h6s.ChessLevel>> levels() =>
      caller.callServerEndpoint<List<_ipxd6h6s.ChessLevel>>(
        'game',
        'levels',
        {},
      );

  /// Starts a new game. If [color] is null the side is picked at random.
  ///
  /// Any unfinished game is marked as abandoned. When the player is Black,
  /// the coach has already made his first move in the returned game.
  _ida.Future<_ipxd6h6s.ChessGame> startGame(
    int level,
    _ipxd6h6s.PlayerColor? color,
    bool coachEnabled,
  ) => caller.callServerEndpoint<_ipxd6h6s.ChessGame>(
    'game',
    'startGame',
    {
      'level': level,
      'color': color,
      'coachEnabled': coachEnabled,
    },
  );

  /// The user's unfinished game, if any.
  _ida.Future<_ipxd6h6s.ChessGame?> activeGame() =>
      caller.callServerEndpoint<_ipxd6h6s.ChessGame?>(
        'game',
        'activeGame',
        {},
      );

  /// The user's finished games, most recent first.
  _ida.Future<List<_ipxd6h6s.ChessGame>> finishedGames() =>
      caller.callServerEndpoint<List<_ipxd6h6s.ChessGame>>(
        'game',
        'finishedGames',
        {},
      );

  /// The strengths of the coach the player has beaten without help or undo.
  _ida.Future<List<_ipxd6h6s.CoachTrophy>> trophies() =>
      caller.callServerEndpoint<List<_ipxd6h6s.CoachTrophy>>(
        'game',
        'trophies',
        {},
      );

  /// The player looks at the best move after a mistake.
  _ida.Future<void> showBest(int gameId) => caller.callServerEndpoint<void>(
    'game',
    'showBest',
    {'gameId': gameId},
  );

  /// One of the user's games.
  _ida.Future<_ipxd6h6s.ChessGame> getGame(int gameId) =>
      caller.callServerEndpoint<_ipxd6h6s.ChessGame>(
        'game',
        'getGame',
        {'gameId': gameId},
      );

  /// Plays the player's [uci] move. With the coach on and a mistake played,
  /// the game pauses (`awaitingDecision`); otherwise the coach replies.
  _ida.Future<_ipxd6h6s.ChessGame> move(
    int gameId,
    String uci,
  ) => caller.callServerEndpoint<_ipxd6h6s.ChessGame>(
    'game',
    'move',
    {
      'gameId': gameId,
      'uci': uci,
    },
  );

  /// Takes back the move the coach paused on, so the player can try again.
  _ida.Future<_ipxd6h6s.ChessGame> retry(int gameId) =>
      caller.callServerEndpoint<_ipxd6h6s.ChessGame>(
        'game',
        'retry',
        {'gameId': gameId},
      );

  /// Keeps the move the coach paused on and lets him reply.
  _ida.Future<_ipxd6h6s.ChessGame> playOn(int gameId) =>
      caller.callServerEndpoint<_ipxd6h6s.ChessGame>(
        'game',
        'playOn',
        {'gameId': gameId},
      );

  /// Takes back the player's last move (and the coach's reply to it).
  ///
  /// Also reopens a game that ended on the board, but not a resigned one.
  _ida.Future<_ipxd6h6s.ChessGame> undo(int gameId) =>
      caller.callServerEndpoint<_ipxd6h6s.ChessGame>(
        'game',
        'undo',
        {'gameId': gameId},
      );

  /// Resigns the game.
  _ida.Future<_ipxd6h6s.ChessGame> resign(int gameId) =>
      caller.callServerEndpoint<_ipxd6h6s.ChessGame>(
        'game',
        'resign',
        {'gameId': gameId},
      );
}

/// The AI coach: explanations, hints, threats, questions and reviews.
/// {@category Endpoint}
class EndpointCoach extends _isc.EndpointRef {
  EndpointCoach(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'coach';

  /// The coach's explanation of the move at [ply] of a game. Cached.
  _ida.Future<_ipxd6h6s.MoveAnalysis> explainMove(
    int gameId,
    int ply,
  ) => caller.callServerEndpoint<_ipxd6h6s.MoveAnalysis>(
    'coach',
    'explainMove',
    {
      'gameId': gameId,
      'ply': ply,
    },
  );

  /// The verdicts recorded so far for a game, in move order.
  _ida.Future<List<_ipxd6h6s.MoveAnalysis>> moveVerdicts(int gameId) =>
      caller.callServerEndpoint<List<_ipxd6h6s.MoveAnalysis>>(
        'coach',
        'moveVerdicts',
        {'gameId': gameId},
      );

  /// A hint for the player's move: 1 = the idea, 2 = the piece, 3 = the move.
  _ida.Future<_ipxd6h6s.CoachHint> hint(
    int gameId,
    int level,
  ) => caller.callServerEndpoint<_ipxd6h6s.CoachHint>(
    'coach',
    'hint',
    {
      'gameId': gameId,
      'level': level,
    },
  );

  /// What the opponent threatens: their best move if they could move again.
  _ida.Future<_ipxd6h6s.ThreatInsight> threat(int gameId) =>
      caller.callServerEndpoint<_ipxd6h6s.ThreatInsight>(
        'coach',
        'threat',
        {'gameId': gameId},
      );

  /// Answers a question about the position [fen]. About a game against
  /// another player, the coach says nothing.
  _ida.Future<String> ask(
    String fen,
    List<String> recentSan,
    String question,
    List<_ipxd6h6s.CoachChatTurn> history,
    _ipxd6h6s.PlayerColor? studentColor,
  ) => caller.callServerEndpoint<String>(
    'coach',
    'ask',
    {
      'fen': fen,
      'recentSan': recentSan,
      'question': question,
      'history': history,
      'studentColor': studentColor,
    },
  );

  /// A full review of a game. Missing verdicts are filled in first, so this
  /// can take a few seconds for older games.
  _ida.Future<_ipxd6h6s.GameReview> review(int gameId) =>
      caller.callServerEndpoint<_ipxd6h6s.GameReview>(
        'coach',
        'review',
        {'gameId': gameId},
      );
}

/// Openings, lessons, puzzles and the mistake trainer.
/// {@category Endpoint}
class EndpointLearn extends _isc.EndpointRef {
  EndpointLearn(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'learn';

  /// The opening courses.
  _ida.Future<List<_ipxd6h6s.OpeningSummary>> openings() =>
      caller.callServerEndpoint<List<_ipxd6h6s.OpeningSummary>>(
        'learn',
        'openings',
        {},
      );

  /// One opening course with its moves and commentary.
  _ida.Future<_ipxd6h6s.OpeningCourseInfo> opening(String id) =>
      caller.callServerEndpoint<_ipxd6h6s.OpeningCourseInfo>(
        'learn',
        'opening',
        {'id': id},
      );

  /// Marks an opening's drill as completed.
  _ida.Future<void> completeOpening(String id) =>
      caller.callServerEndpoint<void>(
        'learn',
        'completeOpening',
        {'id': id},
      );

  /// Which of the rules lessons the player has finished.
  _ida.Future<List<String>> rulesDone() =>
      caller.callServerEndpoint<List<String>>(
        'learn',
        'rulesDone',
        {},
      );

  /// Marks a rules lesson as finished.
  _ida.Future<void> completeRules(String id) => caller.callServerEndpoint<void>(
    'learn',
    'completeRules',
    {'id': id},
  );

  /// The legal moves in [fen], UCI to SAN (the app has no move generator).
  _ida.Future<Map<String, String>> legalMoves(String fen) =>
      caller.callServerEndpoint<Map<String, String>>(
        'learn',
        'legalMoves',
        {'fen': fen},
      );

  /// Starts a coached game from the end of an opening's main line.
  _ida.Future<_ipxd6h6s.ChessGame> startOpeningGame(
    String id,
    int level,
  ) => caller.callServerEndpoint<_ipxd6h6s.ChessGame>(
    'learn',
    'startOpeningGame',
    {
      'id': id,
      'level': level,
    },
  );

  /// The endgame and middlegame lessons.
  _ida.Future<List<_ipxd6h6s.LessonInfo>> lessons() =>
      caller.callServerEndpoint<List<_ipxd6h6s.LessonInfo>>(
        'learn',
        'lessons',
        {},
      );

  /// Starts a lesson: a game from the lesson's position against
  /// the coach at full strength.
  _ida.Future<_ipxd6h6s.ChessGame> startLesson(String id) =>
      caller.callServerEndpoint<_ipxd6h6s.ChessGame>(
        'learn',
        'startLesson',
        {'id': id},
      );

  /// The puzzle sets, with the player's results on each.
  _ida.Future<List<_ipxd6h6s.PuzzleTheme>> puzzleSets() =>
      caller.callServerEndpoint<List<_ipxd6h6s.PuzzleTheme>>(
        'learn',
        'puzzleSets',
        {},
      );

  /// The next puzzle from [setKey], matched to the player's rating.
  _ida.Future<_ipxd6h6s.PuzzleInfo> nextPuzzle(String setKey) =>
      caller.callServerEndpoint<_ipxd6h6s.PuzzleInfo>(
        'learn',
        'nextPuzzle',
        {'setKey': setKey},
      );

  /// What the puzzle menu shows.
  _ida.Future<_ipxd6h6s.PuzzleHome> puzzleHome() =>
      caller.callServerEndpoint<_ipxd6h6s.PuzzleHome>(
        'learn',
        'puzzleHome',
        {},
      );

  /// A level on the ladder of checkmates in [mateIn]. Open are the first level
  /// of every chapter, solved ones, and those that follow a solved one.
  _ida.Future<_ipxd6h6s.PuzzleInfo> mateLevel(
    int mateIn,
    int level,
  ) => caller.callServerEndpoint<_ipxd6h6s.PuzzleInfo>(
    'learn',
    'mateLevel',
    {
      'mateIn': mateIn,
      'level': level,
    },
  );

  /// The puzzle of the day, the same for everyone.
  _ida.Future<_ipxd6h6s.PuzzleInfo> dailyPuzzle() =>
      caller.callServerEndpoint<_ipxd6h6s.PuzzleInfo>(
        'learn',
        'dailyPuzzle',
        {},
      );

  /// Helps with the current puzzle: first the piece to move, then the move.
  _ida.Future<_ipxd6h6s.PuzzleHint> puzzleHint(
    String puzzleId,
    bool wholeMove,
  ) => caller.callServerEndpoint<_ipxd6h6s.PuzzleHint>(
    'learn',
    'puzzleHint',
    {
      'puzzleId': puzzleId,
      'wholeMove': wholeMove,
    },
  );

  /// Checks the solver's move in the current puzzle.
  _ida.Future<_ipxd6h6s.PuzzleMoveResult> puzzleMove(
    String puzzleId,
    String uci,
  ) => caller.callServerEndpoint<_ipxd6h6s.PuzzleMoveResult>(
    'learn',
    'puzzleMove',
    {
      'puzzleId': puzzleId,
      'uci': uci,
    },
  );

  /// The coach explains why the last wrong move in the puzzle fails.
  _ida.Future<String> explainPuzzle(String puzzleId) =>
      caller.callServerEndpoint<String>(
        'learn',
        'explainPuzzle',
        {'puzzleId': puzzleId},
      );

  /// The next position from the player's games where they went wrong.
  _ida.Future<_ipxd6h6s.MistakeDrill?> nextMistake() =>
      caller.callServerEndpoint<_ipxd6h6s.MistakeDrill?>(
        'learn',
        'nextMistake',
        {},
      );

  /// Checks a move in a mistake drill. Any move about as good as the
  /// engine's best counts.
  _ida.Future<_ipxd6h6s.MistakeDrillResult> mistakeMove(
    int analysisId,
    String uci,
  ) => caller.callServerEndpoint<_ipxd6h6s.MistakeDrillResult>(
    'learn',
    'mistakeMove',
    {
      'analysisId': analysisId,
      'uci': uci,
    },
  );
}

/// The player's progress and the coach's suggestions.
/// {@category Endpoint}
class EndpointProgress extends _isc.EndpointRef {
  EndpointProgress(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'progress';

  _ida.Future<_ipxd6h6s.PlayerProgress> progress() =>
      caller.callServerEndpoint<_ipxd6h6s.PlayerProgress>(
        'progress',
        'progress',
        {},
      );
}

/// Games against other players. Needs an account; only [inviteInfo] also
/// answers guests, so that a friend sees who is asking before signing in.
/// {@category Endpoint}
class EndpointPlay extends _isc.EndpointRef {
  EndpointPlay(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'play';

  _ida.Future<_i8a3bh0o.InviteInfo?> inviteInfo(String code) =>
      caller.callServerEndpoint<_i8a3bh0o.InviteInfo?>(
        'play',
        'inviteInfo',
        {'code': code},
      );

  /// Creates an invitation. Without a [color] it is drawn.
  _ida.Future<_ioxd5980.MatchView> invite(
    _iy0hhawo.Tempo tempo,
    bool rated,
    _ipxd6h6s.PlayerColor? color,
  ) => caller.callServerEndpoint<_ioxd5980.MatchView>(
    'play',
    'invite',
    {
      'tempo': tempo,
      'rated': rated,
      'color': color,
    },
  );

  _ida.Future<_ioxd5980.MatchView> acceptInvite(String code) =>
      caller.callServerEndpoint<_ioxd5980.MatchView>(
        'play',
        'acceptInvite',
        {'code': code},
      );

  /// Looks for an opponent of similar strength. Call it every two seconds
  /// until it returns the id of a game.
  _ida.Future<int?> seek(_iy0hhawo.Tempo tempo) =>
      caller.callServerEndpoint<int?>(
        'play',
        'seek',
        {'tempo': tempo},
      );

  _ida.Future<void> cancelSeek() => caller.callServerEndpoint<void>(
    'play',
    'cancelSeek',
    {},
  );

  _ida.Future<_ioxd5980.MatchView> move(
    int matchId,
    String uci,
  ) => caller.callServerEndpoint<_ioxd5980.MatchView>(
    'play',
    'move',
    {
      'matchId': matchId,
      'uci': uci,
    },
  );

  /// Resigns, or withdraws an invitation nobody has accepted.
  _ida.Future<_ioxd5980.MatchView> resign(int matchId) =>
      caller.callServerEndpoint<_ioxd5980.MatchView>(
        'play',
        'resign',
        {'matchId': matchId},
      );

  /// Offers a draw or accepts one; with [accept] false, declines it.
  _ida.Future<_ioxd5980.MatchView> draw(
    int matchId,
    bool accept,
  ) => caller.callServerEndpoint<_ioxd5980.MatchView>(
    'play',
    'draw',
    {
      'matchId': matchId,
      'accept': accept,
    },
  );

  _ida.Future<_ioxd5980.MatchView> rematch(int matchId) =>
      caller.callServerEndpoint<_ioxd5980.MatchView>(
        'play',
        'rematch',
        {'matchId': matchId},
      );

  _ida.Future<_i5sa0svk.MatchMessage> react(
    int matchId,
    String reaction,
  ) => caller.callServerEndpoint<_i5sa0svk.MatchMessage>(
    'play',
    'react',
    {
      'matchId': matchId,
      'reaction': reaction,
    },
  );

  _ida.Future<_i5sa0svk.MatchMessage> chat(
    int matchId,
    String text,
  ) => caller.callServerEndpoint<_i5sa0svk.MatchMessage>(
    'play',
    'chat',
    {
      'matchId': matchId,
      'text': text,
    },
  );

  /// Reports the opponent, and blocks them.
  _ida.Future<void> report(
    int matchId,
    String reason,
  ) => caller.callServerEndpoint<void>(
    'play',
    'report',
    {
      'matchId': matchId,
      'reason': reason,
    },
  );

  _ida.Future<void> block(int matchId) => caller.callServerEndpoint<void>(
    'play',
    'block',
    {'matchId': matchId},
  );

  _ida.Future<_ik8vnlll.PlayHome> home() =>
      caller.callServerEndpoint<_ik8vnlll.PlayHome>(
        'play',
        'home',
        {},
      );

  /// The game as it is now, and everything that happens in it.
  _ida.Stream<_inv5xmea.MatchEvent> watch(int matchId) =>
      caller.callStreamingServerEndpoint<
        _ida.Stream<_inv5xmea.MatchEvent>,
        _inv5xmea.MatchEvent
      >(
        'play',
        'watch',
        {'matchId': matchId},
        {},
      );

  /// The player's games, again whenever one of them changes.
  _ida.Stream<_ik8vnlll.PlayHome> watchHome() =>
      caller.callStreamingServerEndpoint<
        _ida.Stream<_ik8vnlll.PlayHome>,
        _ik8vnlll.PlayHome
      >(
        'play',
        'watchHome',
        {},
        {},
      );
}

/// Lets a device play on without the server, and takes back what was done.
/// {@category Endpoint}
class EndpointSync extends _isc.EndpointRef {
  EndpointSync(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'sync';

  /// Everything a device needs to go on alone. The [games] are most of it, and
  /// a device that follows them has them already.
  _ida.Future<_ipxd6h6s.PlayerData> download(bool games) =>
      caller.callServerEndpoint<_ipxd6h6s.PlayerData>(
        'sync',
        'download',
        {'games': games},
      );

  /// Takes over what was done offline and returns everything as it is now.
  _ida.Future<_ipxd6h6s.PlayerData> upload(_ipxd6h6s.PlayerData changes) =>
      caller.callServerEndpoint<_ipxd6h6s.PlayerData>(
        'sync',
        'upload',
        {'changes': changes},
      );
}

class Modules {
  Modules(Client client) : _client = client;

  final Client _client;

  late final _iaic.Caller serverpod_auth_idp = _iaic.Caller(_client);

  late final _iacc.Caller serverpod_auth_core = _iacc.Caller(_client);
}

class Client extends _isc.ServerpodClientShared {
  Client(
    String host, {
    dynamic securityContext,
    Duration? streamingConnectionTimeout,
    Duration? connectionTimeout,
    Function(
      _isc.MethodCallContext,
      Object,
      StackTrace,
    )?
    onFailedCall,
    Function(_isc.MethodCallContext)? onSucceededCall,
    bool? disconnectStreamsOnLostInternetConnection,
    _i85jenna.Client? httpClientOverride,
  }) : super(
         host,
         _il2as5qe.Protocol(),
         securityContext: securityContext,
         streamingConnectionTimeout: streamingConnectionTimeout,
         connectionTimeout: connectionTimeout,
         onFailedCall: onFailedCall,
         onSucceededCall: onSucceededCall,
         disconnectStreamsOnLostInternetConnection:
             disconnectStreamsOnLostInternetConnection,
         httpClientOverride: httpClientOverride,
       );

  late final EndpointAccount account = EndpointAccount(this);

  late final EndpointAnonymousIdp anonymousIdp = EndpointAnonymousIdp(this);

  late final EndpointEmailIdp emailIdp = EndpointEmailIdp(this);

  late final EndpointJwtRefresh jwtRefresh = EndpointJwtRefresh(this);

  late final EndpointGame game = EndpointGame(this);

  late final EndpointCoach coach = EndpointCoach(this);

  late final EndpointLearn learn = EndpointLearn(this);

  late final EndpointProgress progress = EndpointProgress(this);

  late final EndpointPlay play = EndpointPlay(this);

  late final EndpointSync sync = EndpointSync(this);

  late final Modules modules = Modules(this);

  @override
  Map<String, _isc.EndpointRef> get endpointRefLookup => {
    'account': account,
    'anonymousIdp': anonymousIdp,
    'emailIdp': emailIdp,
    'jwtRefresh': jwtRefresh,
    'game': game,
    'coach': coach,
    'learn': learn,
    'progress': progress,
    'play': play,
    'sync': sync,
  };

  @override
  Map<String, _isc.ModuleEndpointCaller> get moduleLookup => {
    'serverpod_auth_idp': modules.serverpod_auth_idp,
    'serverpod_auth_core': modules.serverpod_auth_core,
  };

  /// Creates a new client-side database session for the given path.
  ///
  /// The [path] is the file path to the SQLite database file. Since SQLite uses
  /// WAL mode, note that `[path]-shm` and `[path]-wal` files might also exist
  /// transiently for the database while the session is open.
  ///
  /// If [runMigrations] is true, pending migrations will be applied when
  /// opening the database. Be careful when setting this to false, as it might
  /// lead to inconsistencies between the models and the database.
  ///
  /// If [isDebugMode] is true, the database integrity will be verified after
  /// the migrations are applied to provide feedback of possible issues. On a
  /// Flutter application, this should be set to [kDebugMode].
  _ida.Future<_isd.ClientDatabaseSession> createSession(
    String path, {
    bool runMigrations = true,
    bool isDebugMode = false,
  }) async {
    return await _isd.ClientDatabaseSession.open(
      path,
      _il2as5qe.Protocol(),
      clientMigrations: MigrationRegistry.migrations,
      runMigrations: runMigrations,
      isDebugMode: isDebugMode,
    );
  }
}
