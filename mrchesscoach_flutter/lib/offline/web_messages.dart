import 'dart:convert';

import 'package:mrchesscoach_client/mrchesscoach_client.dart';
import 'package:mrchesscoach_shared/mrchesscoach_shared.dart' show PlayerData;

/// What the page and the worker of the web app say to each other: text, with
/// the same objects in it that go to and from the server.
abstract final class WebMessages {
  static final _protocol = Protocol();

  /// Arguments keep their types, since the worker does not know the methods.
  static String request(int id, String what, Map<String, dynamic> args) =>
      jsonEncode({
        'id': id,
        'what': what,
        'args': {
          for (final MapEntry(:key, :value) in args.entries)
            if (value != null) key: _protocol.dynamicFieldToJson(value),
        },
      });

  /// The number of the request, what it asks for, and the way to its
  /// arguments, which throws if they make no sense here.
  static (int, String, Map<String, dynamic> Function()) readRequest(
    String text,
  ) {
    final json = jsonDecode(text) as Map<String, dynamic>;
    return (
      json['id'] as int,
      json['what'] as String,
      () => {
        for (final MapEntry(:key, :value)
            in (json['args'] as Map<String, dynamic>).entries)
          key: _protocol.deserializeDynamicFieldValue(value),
      },
    );
  }

  static String answer(int id, Object? result) =>
      SerializationManager.encode({'id': id, 'result': result});

  static String failure(int id, Object error) => jsonEncode({
    'id': id,
    'error': error is SerializableModel
        ? _protocol.dynamicFieldToJson(error)
        : '$error',
  });

  /// The number of the request, and the way to its result, which throws what
  /// went wrong in the worker.
  static (int, T Function<T>()) readAnswer(String text) {
    final json = jsonDecode(text) as Map<String, dynamic>;
    return (
      json['id'] as int,
      <T>() => switch (json['error']) {
        null => switch (json['result']) {
          null => null as T,
          final result => _protocol.deserialize<T>(result),
        },
        final String error => throw StateError(error),
        final error =>
          throw _protocol.deserializeDynamicFieldValue(error) as Object,
      },
    );
  }

  static PlayerData nothing() => PlayerData(
    games: [],
    analyses: [],
    trophies: [],
    lessons: [],
    levels: [],
    days: [],
    attempts: [],
  );
}
