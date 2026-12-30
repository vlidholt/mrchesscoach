import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:mrchesscoach_client/mrchesscoach_client.dart';
import 'package:mrchesscoach_shared/mrchesscoach_shared.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import 'device.dart';

/// Whether [error] means that the server could not be reached.
bool isOffline(Object error) =>
    error is ServerpodClientNetworkException ||
    error is TimeoutException ||
    // Somebody answers, but not the server.
    error is ServerpodClientUnknownHttpException &&
        const {502, 503, 504}.contains(error.statusCode);

/// Talks to the server, and to the [device] while there is no connection. Who
/// calls does not notice: a move that finds the server gone is played here.
class CoachClient extends Client {
  CoachClient(super.host, {super.connectionTimeout});

  /// Set once at the start. Null where the game needs the server.
  Device? device;

  /// Whether the device has taken over. It stays that way until [reconnect],
  /// so that a game goes on where it is.
  ValueListenable<bool> get offline => _offline;
  final _offline = ValueNotifier(false);

  /// Pretends that there is no connection, to try it out.
  bool unplugged = false;

  /// Calls that change nothing worth keeping a copy of.
  static const _reads = {
    'levels', 'activeGame', 'finishedGames', 'trophies', 'getGame', //
    'moveVerdicts', 'threat', 'openings', 'opening', 'rulesDone', //
    'legalMoves', 'lessons', 'puzzleSets', 'nextPuzzle', 'puzzleHome', //
    'mateLevel', 'dailyPuzzle', 'puzzleHint', 'nextMistake', 'progress', //
    'explainPuzzle', 'ask',
  };

  /// Counts what has been done, to notice when a copy is out of date.
  int _done = 0;
  Timer? _copying;

  /// The puzzle being solved on the server, to go on with it here.
  PuzzleInfo? _puzzle;
  int _step = 1, _slips = 0;
  bool _rated = false;

  /// Whether the device could take over now.
  bool get canGoOffline => device?.available ?? false;

  /// The device takes over, if it can. Returns whether it did.
  bool goOffline() {
    if (!canGoOffline) return false;
    _offline.value = true;
    return true;
  }

  @override
  Future<T> callServerEndpoint<T>(
    String endpoint,
    String method,
    Map<String, dynamic> args, {
    bool authenticated = true,
  }) async {
    final device = this.device;
    Future<T> server() => unplugged
        ? throw const ServerpodClientNetworkException('Unplugged')
        : super.callServerEndpoint<T>(
            endpoint,
            method,
            args,
            authenticated: authenticated,
          );
    if (device == null || !Device.endpoints.contains(endpoint)) return server();
    if (!_offline.value) {
      try {
        final result = await server();
        _note(method, args, result);
        return result;
      } catch (error) {
        if (!isOffline(error) || !goOffline()) rethrow;
        if (_puzzle case final puzzle?) {
          await device.resumePuzzle(
            puzzle,
            step: _step,
            slips: _slips,
            rated: _rated,
          );
        }
      }
    }
    if (!_reads.contains(method)) _done++;
    try {
      return await device.call<T>(endpoint, method, args);
    } on ChessGameException {
      rethrow;
    } catch (error, stack) {
      debugPrint('$endpoint.$method failed on the device: $error\n$stack');
      rethrow;
    }
  }

  /// Keeps the copy on the device close to what the server has.
  void _note(String method, Map<String, dynamic> args, Object? result) {
    switch (result) {
      case ChessGame() when !_reads.contains(method):
        unawaited(
          device!.follow(method, result).catchError((Object error) {
            debugPrint('Could not copy the game: $error');
          }),
        );
        if (result.status == GameStatus.active) return;
      case PuzzleInfo():
        _puzzle = result;
        _step = 1;
        _slips = 0;
        _rated = false;
      case PuzzleHint():
        _slips += args['wholeMove'] == true ? 2 : 1;
      case PuzzleMoveResult(solved: true):
        _puzzle = null;
      case PuzzleMoveResult(correct: true):
        _step += 2;
      case PuzzleMoveResult():
        _slips++;
        _rated = true;
      case _:
    }
    if (_reads.contains(method)) return;
    _done++;
    _copying?.cancel();
    _copying = Timer(const Duration(seconds: 3), copy);
  }

  /// Copies the progress from the server, and all [games] if so asked.
  Future<void> copy({bool games = false}) async {
    final device = this.device;
    final player = _player;
    if (device == null || player == null || _offline.value) return;
    try {
      final all = games || await device.owner() != player;
      final before = _done;
      final data = await sync.download(all);
      if (_offline.value || player != _player) return;
      if (before != _done) {
        // Something was done meanwhile, and the copy is old.
        _copying?.cancel();
        _copying = Timer(const Duration(seconds: 3), () => copy(games: all));
        return;
      }
      await device.replace(player, data, games: all);
    } catch (error) {
      debugPrint('Could not copy the progress: $error');
    }
  }

  String? get _player => auth.authInfo?.authUserId.uuid;

  Future<bool>? _reconnecting;

  /// Sends what was done offline to the server and plays there again. Returns
  /// whether it does. A game that is open cannot change places, so [free]
  /// tells whether there is none.
  Future<bool> reconnect({bool Function()? free}) =>
      _reconnecting ??= _reconnect(
        free ?? () => true,
      ).whenComplete(() => _reconnecting = null);

  Future<bool> _reconnect(bool Function() free) async {
    final device = this.device;
    if (device == null || !_offline.value) return true;
    try {
      final player = _player;
      if (player == null) return false;
      final owner = await device.owner();
      final before = _done;
      // Somebody else's progress is not to be mixed in.
      final data = owner == null || owner == player
          ? await sync.upload(await device.changes())
          : await sync.download(true);
      if (before != _done || !free()) return false;
      await device.replace(player, data);
      _puzzle = null;
      _offline.value = false;
      return true;
    } catch (error) {
      if (!isOffline(error)) debugPrint('Could not reconnect: $error');
      return false;
    }
  }
}
