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
import 'package:mrchesscoach_shared/mrchesscoach_shared.dart' as _ipxd6h6s;
import 'package:serverpod_serialization/serverpod_serialization.dart' as _iss;

/// An opening course with its moves and commentary.
abstract class OpeningCourseInfo
    implements _iss.SerializableModel, _iss.ProtocolSerialization {
  OpeningCourseInfo._({
    required this.id,
    required this.name,
    required this.eco,
    required this.side,
    required this.level,
    required this.tagline,
    required this.summary,
    required this.ideas,
    required this.steps,
    required this.family,
    required this.completed,
  });

  factory OpeningCourseInfo({
    required String id,
    required String name,
    required String eco,
    required _ipxd6h6s.PlayerColor side,
    required String level,
    required String tagline,
    required String summary,
    required List<String> ideas,
    required List<_ipxd6h6s.OpeningStep> steps,
    required String family,
    required bool completed,
  }) = _OpeningCourseInfoImpl;

  factory OpeningCourseInfo.fromJson(Map<String, dynamic> jsonSerialization) {
    return OpeningCourseInfo(
      id: jsonSerialization['id'] as String,
      name: jsonSerialization['name'] as String,
      eco: jsonSerialization['eco'] as String,
      side: _ipxd6h6s.PlayerColor.fromJson(
        (jsonSerialization['side'] as String),
      ),
      level: jsonSerialization['level'] as String,
      tagline: jsonSerialization['tagline'] as String,
      summary: jsonSerialization['summary'] as String,
      ideas: _ipxd6h6s.Protocol().deserialize<List<String>>(
        jsonSerialization['ideas'],
      ),
      steps: _ipxd6h6s.Protocol().deserialize<List<_ipxd6h6s.OpeningStep>>(
        jsonSerialization['steps'],
      ),
      family: jsonSerialization['family'] as String,
      completed: _iss.BoolJsonExtension.fromJson(
        jsonSerialization['completed'],
      ),
    );
  }

  String id;

  String name;

  String eco;

  _ipxd6h6s.PlayerColor side;

  String level;

  String tagline;

  String summary;

  List<String> ideas;

  List<_ipxd6h6s.OpeningStep> steps;

  /// The Lichess opening tag used for trap puzzles.
  String family;

  bool completed;

  /// Returns a shallow copy of this [OpeningCourseInfo]
  /// with some or all fields replaced by the given arguments.
  @_iss.useResult
  OpeningCourseInfo copyWith({
    String? id,
    String? name,
    String? eco,
    _ipxd6h6s.PlayerColor? side,
    String? level,
    String? tagline,
    String? summary,
    List<String>? ideas,
    List<_ipxd6h6s.OpeningStep>? steps,
    String? family,
    bool? completed,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'OpeningCourseInfo',
      'id': id,
      'name': name,
      'eco': eco,
      'side': side.toJson(),
      'level': level,
      'tagline': tagline,
      'summary': summary,
      'ideas': ideas.toJson(),
      'steps': steps.toJson(valueToJson: (v) => v.toJson()),
      'family': family,
      'completed': completed,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'OpeningCourseInfo',
      'id': id,
      'name': name,
      'eco': eco,
      'side': side.toJson(),
      'level': level,
      'tagline': tagline,
      'summary': summary,
      'ideas': ideas.toJson(),
      'steps': steps.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'family': family,
      'completed': completed,
    };
  }

  @override
  String toString() {
    return _iss.SerializationManager.encode(this);
  }
}

class _OpeningCourseInfoImpl extends OpeningCourseInfo {
  _OpeningCourseInfoImpl({
    required String id,
    required String name,
    required String eco,
    required _ipxd6h6s.PlayerColor side,
    required String level,
    required String tagline,
    required String summary,
    required List<String> ideas,
    required List<_ipxd6h6s.OpeningStep> steps,
    required String family,
    required bool completed,
  }) : super._(
         id: id,
         name: name,
         eco: eco,
         side: side,
         level: level,
         tagline: tagline,
         summary: summary,
         ideas: ideas,
         steps: steps,
         family: family,
         completed: completed,
       );

  /// Returns a shallow copy of this [OpeningCourseInfo]
  /// with some or all fields replaced by the given arguments.
  @_iss.useResult
  @override
  OpeningCourseInfo copyWith({
    String? id,
    String? name,
    String? eco,
    _ipxd6h6s.PlayerColor? side,
    String? level,
    String? tagline,
    String? summary,
    List<String>? ideas,
    List<_ipxd6h6s.OpeningStep>? steps,
    String? family,
    bool? completed,
  }) {
    return OpeningCourseInfo(
      id: id ?? this.id,
      name: name ?? this.name,
      eco: eco ?? this.eco,
      side: side ?? this.side,
      level: level ?? this.level,
      tagline: tagline ?? this.tagline,
      summary: summary ?? this.summary,
      ideas: ideas ?? this.ideas.map((e0) => e0).toList(),
      steps: steps ?? this.steps.map((e0) => e0.copyWith()).toList(),
      family: family ?? this.family,
      completed: completed ?? this.completed,
    );
  }
}
