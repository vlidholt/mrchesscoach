import 'dart:convert';

import '../context.dart';
import '../generated/protocol.dart';

/// Asks the language model for texts, if there is one.
abstract final class CoachWords {
  /// Calls the model and decodes a JSON object answer. Null on failure.
  static Future<Map<String, dynamic>?> json(
    CoachContext context, {
    required String system,
    required String prompt,
    required Map<String, Object?> schema,
  }) async {
    final text = await _call(
      context,
      (m) => m.generate(system: system, prompt: prompt, jsonSchema: schema),
    );
    if (text == null) return null;
    try {
      final start = text.indexOf('{');
      final end = text.lastIndexOf('}');
      if (start < 0 || end <= start) return null;
      return jsonDecode(text.substring(start, end + 1)) as Map<String, dynamic>;
    } catch (e) {
      context.warn('Coach AI returned invalid JSON: $e');
      return null;
    }
  }

  /// Calls the model for free text. Null on failure.
  static Future<String?> text(
    CoachContext context, {
    required String system,
    required String prompt,
    List<CoachChatTurn> history = const [],
  }) async {
    final result = await _call(
      context,
      (m) => m.generate(system: system, prompt: prompt, history: history),
    );
    final trimmed = result?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }

  static Future<String?> _call(
    CoachContext context,
    Future<String?> Function(CoachLanguageModel model) call,
  ) async {
    final model = context.model;
    if (model == null) return null;
    try {
      return await call(model).timeout(const Duration(seconds: 30));
    } catch (e) {
      context.warn('Coach AI call failed: $e');
      return null;
    }
  }
}
