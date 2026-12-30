import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:mrchesscoach_client/mrchesscoach_client.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

/// Whether [error] means that the server could not be reached.
bool isOffline(Object error) =>
    error is ServerpodClientNetworkException ||
    error is TimeoutException ||
    // Somebody answers, but not the server.
    error is ServerpodClientUnknownHttpException &&
        const {502, 503, 504}.contains(error.statusCode);

/// Talks to the server, and knows whether it can be reached. The game only
/// works online, see `widgets/connection.dart` for what the player sees.
class CoachClient extends Client {
  CoachClient(super.host, {super.connectionTimeout});

  /// Whether the server is out of reach. It is asked again every few seconds
  /// until it answers.
  ValueListenable<bool> get offline => _offline;
  final _offline = ValueNotifier(false);
  Timer? _again;

  /// Called whenever something could not be done for want of a connection.
  VoidCallback? onMissed;

  /// Pretends that there is no connection, to try it out.
  bool unplugged = false;

  Future<T> _call<T>(
    String endpoint,
    String method,
    Map<String, dynamic> args,
    bool authenticated,
  ) => unplugged
      ? throw const ServerpodClientNetworkException('Unplugged')
      : super.callServerEndpoint<T>(
          endpoint,
          method,
          args,
          authenticated: authenticated,
        );

  @override
  Future<T> callServerEndpoint<T>(
    String endpoint,
    String method,
    Map<String, dynamic> args, {
    bool authenticated = true,
  }) async {
    try {
      final result = await _call<T>(endpoint, method, args, authenticated);
      _set(false);
      return result;
    } catch (error) {
      // One slow answer does not mean that the connection is gone.
      if (isOffline(error) && !await isReachable()) onMissed?.call();
      rethrow;
    }
  }

  Future<bool>? _looking;

  /// Finds out whether the server answers.
  Future<bool> isReachable() =>
      _looking ??= _look().whenComplete(() => _looking = null);

  Future<bool> _look() async {
    try {
      // Without the sign-in this is refused, which is an answer too.
      await _call<AccountInfo>(
        'account',
        'me',
        {},
        false,
      ).timeout(const Duration(seconds: 5));
      _set(false);
    } catch (error) {
      _set(isOffline(error));
    }
    return !_offline.value;
  }

  void _set(bool offline) {
    if (offline == _offline.value) return;
    _again?.cancel();
    if (offline) {
      _again = Timer.periodic(
        const Duration(seconds: 5),
        (_) => unawaited(isReachable()),
      );
    }
    _offline.value = offline;
  }

  /// Looks when the device says that its network has come or gone. Moving from
  /// one network to another takes a moment.
  void networkChanged(bool connected) => Timer(
    connected ? Duration.zero : const Duration(seconds: 2),
    () => unawaited(isReachable()),
  );
}
