import 'dart:async';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_scene/gpu.dart' show SamplerAddressMode;
import 'package:flutter_scene/scene.dart';
import 'package:vector_math/vector_math.dart';

import '../game/chess_model.dart';
import 'geometry.dart';
import 'marks.dart';

/// The shapes, materials and pictures of the 3D board, loaded once.
class BoardModels {
  BoardModels._(this._board, this._pieces, this._marks);

  final List<(Geometry, Material)> _board;
  final Map<Role, List<Geometry>> _pieces;
  final Map<Mark, Texture2D> _marks;

  static Future<BoardModels>? _loading;

  /// Set as soon as [load] is through.
  static BoardModels? ready;

  /// Loads the board. Fails where the device cannot draw in 3D.
  static Future<BoardModels> load() => _loading ??= _load();

  static Future<BoardModels> _load() async {
    await Scene.initializeStaticResources();
    final board = await _parts('board');
    final pieces = <Role, List<Geometry>>{};
    final marks = <Mark, Texture2D>{};
    await Future.wait([
      for (final role in Role.values)
        _parts(
          role.name,
        ).then(
          (parts) => pieces[role] = [for (final (shape, _) in parts) shape],
        ),
      for (final mark in Mark.values)
        _picture(
          Mark.spread,
          Mark.spread,
          (canvas) => paintMark(canvas, mark),
        ).then((texture) => marks[mark] = texture),
    ]);
    return ready = BoardModels._(board, pieces, marks);
  }

  static Future<List<(Geometry, Material)>> _parts(String name) async {
    final scene = await loadScene('assets/models/$name.glb');
    return [
      for (final node in scene.meshNodes)
        for (final primitive in node.mesh!.primitives)
          (primitive.geometry, primitive.material),
    ];
  }

  /// A picture of [width] by [height] squares, painted around its middle.
  static Future<Texture2D> _picture(
    double width,
    double height,
    void Function(ui.Canvas canvas) paint,
  ) async {
    const density = 192.0;
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder)
      ..scale(density)
      ..translate(width / 2, height / 2);
    paint(canvas);
    final picture = recorder.endRecording();
    final image = await picture.toImage(
      (width * density).round(),
      (height * density).round(),
    );
    picture.dispose();
    final texture = await Texture2D.fromImage(
      image,
      sampling: const TextureSampling(
        addressMode: SamplerAddressMode.clampToEdge,
      ),
    );
    image.dispose();
    return texture;
  }

  static final _ivory = PhysicallyBasedMaterial()
    ..baseColorFactor = Vector4(0.98, 0.86, 0.66, 1)
    ..metallicFactor = 0
    ..roughnessFactor = 0.36;

  static final _ebony = PhysicallyBasedMaterial()
    ..baseColorFactor = Vector4(0.048, 0.042, 0.044, 1)
    ..metallicFactor = 0
    ..roughnessFactor = 0.27;

  static Material _bodyOf(Side side) => side == Side.white ? _ivory : _ebony;

  Node _piece(Piece piece) => Node(
    mesh: Mesh.primitives(
      primitives: [
        for (final shape in _pieces[piece.role]!)
          MeshPrimitive(shape, _bodyOf(piece.color)),
      ],
    ),
  );
}

/// A flat piece of [width] by [depth], lying on its back.
Geometry _sheet(double width, double depth) => MeshGeometry.fromArrays(
  positions: Float32List.fromList([
    -width / 2, 0, -depth / 2, width / 2, 0, -depth / 2, //
    -width / 2, 0, depth / 2, width / 2, 0, depth / 2, //
  ]),
  normals: Float32List.fromList([0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 1, 0]),
  texCoords: Float32List.fromList([0, 0, 1, 0, 0, 1, 1, 1]),
  indices: const [0, 2, 1, 1, 2, 3],
);

/// A crooked splinter, one wide.
final Geometry _chip = () {
  final corners = [
    Vector3(0, 0.62, 0.05),
    Vector3(0.5, 0, 0.1),
    Vector3(-0.05, 0.04, 0.44),
    Vector3(-0.42, -0.06, -0.08),
    Vector3(0.08, 0, -0.38),
    Vector3(0.05, -0.5, 0),
  ];
  const faces = [
    (0, 2, 1), (0, 3, 2), (0, 4, 3), (0, 1, 4), //
    (5, 1, 2), (5, 2, 3), (5, 3, 4), (5, 4, 1), //
  ];
  final positions = <double>[], normals = <double>[];
  for (final (a, b, c) in faces) {
    final n = (corners[b] - corners[a]).cross(corners[c] - corners[a])
      ..normalize();
    for (final i in [a, b, c]) {
      positions.addAll(corners[i].storage);
      normals.addAll(n.storage);
    }
  }
  return MeshGeometry.fromArrays(
    positions: Float32List.fromList(positions),
    normals: Float32List.fromList(normals),
    indices: [for (var i = 0; i < positions.length ~/ 3; i++) i],
  );
}();

/// Looks at the board through the window of a [SpatialGeometry], so that the
/// interface and the board agree to the pixel.
class BoardCamera extends PerspectiveCamera {
  BoardCamera()
    : super(
        position: SpatialGeometry.eye,
        target: SpatialGeometry.eye + SpatialGeometry.forward,
        up: SpatialGeometry.up,
      );

  SpatialGeometry? geometry;

  @override
  CameraProjection get projection {
    final g = geometry;
    if (g == null) return super.projection;
    return OffAxisProjection(
      tanLeft: g.tanLeft,
      tanRight: g.tanRight,
      tanDown: g.tanDown,
      tanUp: g.tanUp,
      near: 8,
      far: 40,
    );
  }
}

class _Actor {
  _Actor(this.piece, this.node, Vector3 at)
    : from = at.clone(),
      to = at.clone(),
      at = at.clone();

  Piece piece;
  final Node node;

  /// The way it goes, and how far along it is.
  Vector3 from;
  Vector3 to;
  final Vector3 at;
  double way = 1;
  double pace = 1;
  double hop = 0;

  /// Where a hand holds it.
  Vector3? held;
  double lift = 0;

  /// 0 upright, 1 lying down.
  double fallen = 0;
  bool falls = false;

  /// Counts down after landing.
  double squash = 0;
}

class _Splinter {
  _Splinter(this.node, this.at, this.speed, this.axis, this.spin, this.size);
  final Node node;
  final Vector3 at, speed, axis;
  final double spin, size;
  double age = 0;
}

/// The scene of one 3D board: what stands where, and how it moves.
class BoardStage {
  BoardStage(this._models) {
    for (final (shape, material) in _models._board) {
      // Wood that stays behind the pieces, white ones above all.
      if (material is PhysicallyBasedMaterial) {
        material.baseColorFactor = switch (material.name) {
          'light' => Vector4(0.66, 0.60, 0.53, 1),
          'dark' => Vector4(0.62, 0.55, 0.52, 1),
          'frame' => Vector4(0.72, 0.68, 0.68, 1),
          _ => Vector4.all(1),
        };
        if (material.name == 'frame') material.roughnessFactor = 0.5;
      }
      _root.add(
        Node(mesh: Mesh(shape, material))..shadowStatic = true,
      );
    }
    // Moonlight from behind draws the edges of the dark pieces.
    for (final x in [-7.0, 6.0]) {
      scene.add(
        Node(localTransform: Matrix4.translationValues(x, 5.5, -9))
          ..addComponent(
            PointLightComponent(
              PointLight(
                color: Vector3(0.62, 0.78, 1),
                intensity: 210,
                range: 40,
              ),
            ),
          ),
      );
    }
    scene
      ..add(_root)
      ..directionalLight = DirectionalLight(
        direction: Vector3(0.46, -1, 0.30),
        color: Vector3(1.0, 0.95, 0.86),
        intensity: 3.6,
        castsShadow: true,
        shadowCascadeCount: 1,
        shadowMaxDistance: 32,
        shadowMapResolution: 2048,
        shadowSoftness: 0.07,
        shadowStrength: 0.82,
        shadowFilter: DirectionalShadowFilter.fixedPcf,
      )
      ..environmentIntensity = 0.95
      ..features = _features
      ..antiAliasingMode = AntiAliasingMode.auto;
    scene.postProcess
      ..colorGrading.enabled = true
      ..colorGrading.saturation = 1.08
      ..colorGrading.contrast = 1.06;
  }

  /// What the light does, so that fast builds carry shaders for just that.
  static final _features = SceneFeatures.define(const {
    SceneFeature.shadows,
    SceneFeature.punctualLights,
  });

  final BoardModels _models;
  final scene = Scene();
  final camera = BoardCamera();
  final _root = Node();
  final _actors = <int, _Actor>{};
  final _splinters = <_Splinter>[];
  final _random = Random();
  double _time = 0;

  SpatialGeometry get _geometry => camera.geometry!;

  void dispose() => scene.dispose();

  // ---------------------------------------------------------------- Pieces

  /// Shows [pieces], by their number. Those that were elsewhere go there, or
  /// are there at once if [jump] has them. [taken] go when they are hit.
  void place(
    Map<int, (Piece, Square)> pieces, {
    Set<int> jump = const {},
    bool turned = false,
    double seconds = 0.3,
  }) {
    for (final id in _actors.keys.toList()) {
      if (!pieces.containsKey(id)) _root.remove(_actors.remove(id)!.node);
    }
    for (final MapEntry(key: id, value: (piece, square)) in pieces.entries) {
      final to = _geometry.worldOf(square);
      var actor = _actors[id];
      if (actor != null && actor.piece != piece) {
        // A pawn became a queen.
        _root.remove(actor.node);
        final next = _Actor(piece, _models._piece(piece), actor.at);
        actor = _actors[id] = next;
        _root.add(next.node);
      } else if (actor == null) {
        actor = _actors[id] = _Actor(piece, _models._piece(piece), to);
        _root.add(actor.node);
      }
      if (actor.to != to) {
        if (turned || jump.contains(id)) {
          actor
            ..from = to.clone()
            ..to = to
            ..way = 1
            ..squash = turned ? 0 : 1;
          actor.at.setFrom(to);
        } else {
          final far = (to - actor.at).length;
          actor
            ..from = actor.at.clone()
            ..to = to
            ..way = 0
            ..pace = 1 / seconds
            ..hop = piece.role == Role.knight ? 1.15 : min(0.16, far * 0.08);
        }
      }
      _pose(actor);
    }
  }

  /// Holds a piece at [at], or puts it down again.
  void hold(int? id, Vector3? at) {
    for (final MapEntry(:key, value: actor) in _actors.entries) {
      actor.held = key == id ? at : null;
      _pose(actor);
    }
  }

  /// The piece that is picked: it hovers.
  int? picked;

  /// Lays the piece [id] down, as a king that has lost.
  void topple(int? id) {
    for (final MapEntry(:key, value: actor) in _actors.entries) {
      actor.falls = key == id;
    }
  }

  void _pose(_Actor a) {
    final arc = 4 * a.way * (1 - a.way);
    final along = Curve.ease(a.way);
    final p = a.held ?? (a.from + (a.to - a.from) * along);
    a.at.setFrom(p);
    final squash = 0.09 * a.squash * sin(a.squash * pi);
    final hover = a.lift * (0.16 + 0.02 * sin(_time * 4));
    // It tips over the edge of its foot.
    final tilt = a.fallen * pi / 2;
    final foot = SpatialGeometry.heights[a.piece.role]! * 0.2;
    a.node.localTransform = Matrix4.compose(
      Vector3(
        p.x + sin(tilt) * foot * 0.6,
        p.y + (a.held == null ? arc * a.hop + hover : 0) + sin(tilt) * 0.3,
        p.z,
      ),
      Quaternion.axisAngle(Vector3(0, 0, 1), -tilt) *
          Quaternion.axisAngle(Vector3(0, 1, 0), a.fallen * 0.5),
      Vector3(1 + squash, 1 - squash * 1.4, 1 + squash),
    );
  }

  /// Bursts a captured piece to splinters.
  void shatter(Square square, Side side, {Offset3 push = const (0, 0)}) {
    final at = _geometry.worldOf(square);
    for (var i = 0; i < 18; i++) {
      final angle = _random.nextDouble() * 2 * pi;
      final out = 0.8 + _random.nextDouble() * 2.0;
      final size = 0.10 + _random.nextDouble() * 0.15;
      final node = Node(
        mesh: Mesh(_chip, BoardModels._bodyOf(side)),
      );
      _root.add(node);
      _splinters.add(
        _Splinter(
          node,
          at + Vector3(0, 0.15 + _random.nextDouble() * 0.6, 0),
          Vector3(
            cos(angle) * out + push.$1 * 1.6,
            1.8 + _random.nextDouble() * 2.6,
            sin(angle) * out + push.$2 * 1.6,
          ),
          Vector3(
            _random.nextDouble() - 0.5,
            _random.nextDouble() - 0.5,
            _random.nextDouble() - 0.5,
          )..normalize(),
          6 + _random.nextDouble() * 12,
          size,
        ),
      );
    }
  }

  // ----------------------------------------------------------------- Marks

  final _marks = <(Mark, Square), (Node, double)>{};
  static final _markSheet = _sheet(Mark.spread, Mark.spread);
  late final _markPaint = {
    for (final MapEntry(key: mark, value: picture) in _models._marks.entries)
      mark: UnlitMaterial(colorTexture: picture)
        ..alphaMode = AlphaMode.blend
        ..depthLayer = 1 + mark.index,
  };

  void mark(Set<(Mark, Square)> marks) {
    for (final gone in _marks.keys.toSet().difference(marks)) {
      _root.remove(_marks.remove(gone)!.$1);
    }
    for (final mark in marks) {
      final (kind, square) = mark;
      final known = _marks[mark];
      final node =
          known?.$1 ??
          (Node(mesh: Mesh(_markSheet, _markPaint[kind]!))
            ..shadowCastingMode = ShadowCastingMode.off);
      if (known == null) {
        _marks[mark] = (node, _time);
        _root.add(node);
      }
      _poseMark(kind, square, node, _marks[mark]!.$2);
    }
  }

  void _poseMark(Mark kind, Square square, Node node, double since) {
    final w = _geometry.worldOf(square);
    final scale = switch (kind) {
      Mark.free || Mark.capture => Curve.back(
        ((_time - since) / 0.18).clamp(0, 1),
      ),
      Mark.idea => 0.94 + 0.06 * sin(_time * 5),
      _ => 1.0,
    };
    node.localTransform = Matrix4.compose(
      Vector3(w.x, 0.006 + kind.index * 0.0012, w.z),
      Quaternion.identity(),
      Vector3(scale, 1, scale),
    );
  }

  final _arrows = <String, Node>{};
  final _painting = <String>{};

  /// Lays arrows on the board, by their name.
  void point(Map<String, (Square, Square, ui.Color)> arrows) {
    for (final name in _arrows.keys.toList()) {
      if (!arrows.containsKey(name)) _root.remove(_arrows.remove(name)!);
    }
    _painting.retainAll(arrows.keys);
    for (final MapEntry(key: name, value: (from, to, color))
        in arrows.entries) {
      final known = _arrows[name];
      if (known != null) {
        _poseArrow(known, from, to);
      } else if (_painting.add(name)) {
        unawaited(_paintArrow(name, from, to, color));
      }
    }
  }

  Future<void> _paintArrow(
    String name,
    Square from,
    Square to,
    ui.Color color,
  ) async {
    final length = (_geometry.worldOf(to) - _geometry.worldOf(from)).length;
    final picture = await BoardModels._picture(
      length + 1,
      1,
      (canvas) => paintArrow(canvas..translate(-length / 2, 0), length, color),
    );
    if (!_painting.remove(name)) return;
    final node = Node(
      mesh: Mesh(
        _sheet(length + 1, 1),
        UnlitMaterial(colorTexture: picture)
          ..alphaMode = AlphaMode.blend
          ..depthLayer = 10,
      ),
    )..shadowCastingMode = ShadowCastingMode.off;
    _poseArrow(node, from, to);
    _arrows[name] = node;
    _root.add(node);
  }

  void _poseArrow(Node node, Square from, Square to) {
    final a = _geometry.worldOf(from), b = _geometry.worldOf(to);
    node.localTransform = Matrix4.compose(
      (a + b) / 2 + Vector3(0, 0.03, 0),
      Quaternion.axisAngle(Vector3(0, 1, 0), -atan2(b.z - a.z, b.x - a.x)),
      Vector3.all(1),
    );
  }

  // ------------------------------------------------------------------ Time

  /// Moves everything on by [dt] seconds. Returns whether something still
  /// moves.
  bool tick(double dt) {
    _time += dt;
    var busy = _splinters.isNotEmpty;
    for (final MapEntry(key: id, value: a) in _actors.entries) {
      var moves = false;
      if (a.way < 1) {
        moves = true;
        a.way = min(1, a.way + dt * a.pace);
        if (a.way == 1) a.squash = 1;
      } else if (a.squash > 0) {
        moves = true;
        a.squash = max(0, a.squash - dt * 5);
      }
      final lift = id == picked && a.held == null ? 1.0 : 0.0;
      if (a.lift != lift || lift == 1) {
        moves = true;
        a.lift += (lift - a.lift) * min(1, dt * 16);
        if ((a.lift - lift).abs() < 0.01) a.lift = lift;
      }
      final fallen = a.falls ? 1.0 : 0.0;
      if (a.fallen != fallen && a.way == 1) {
        moves = true;
        // Falls slowly at first, as such things do.
        a.fallen = a.falls ? min(1, a.fallen + dt * (0.5 + a.fallen * 5)) : 0;
      }
      if (moves) {
        busy = true;
        _pose(a);
      }
    }
    for (final MapEntry(key: (kind, square), value: (node, since))
        in _marks.entries) {
      final appears =
          _time - since < 0.25 && (kind == Mark.free || kind == Mark.capture);
      if (!appears && kind != Mark.idea) continue;
      busy = true;
      _poseMark(kind, square, node, since);
    }
    _splinters.removeWhere((s) {
      s.age += dt;
      s.speed.y -= 13 * dt;
      s.at.addScaled(s.speed, dt);
      if (s.at.y < 0.05 && s.speed.y < 0 && s.at.x.abs() < 4.5) {
        s.at.y = 0.05;
        s.speed
          ..y *= -0.35
          ..x *= 0.6
          ..z *= 0.6;
      }
      final size = s.size * (1 - ((s.age - 0.5) / 0.45).clamp(0, 1));
      if (size <= 0) {
        _root.remove(s.node);
        return true;
      }
      s.node.localTransform = Matrix4.compose(
        s.at,
        Quaternion.axisAngle(s.axis, s.spin * min(s.age, 0.7)),
        Vector3.all(size),
      );
      return false;
    });
    return busy;
  }
}

/// A direction on the board, to the right and towards the player.
typedef Offset3 = (double, double);

abstract final class Curve {
  static double ease(double t) => t * t * (3 - 2 * t);
  static double back(double t) {
    final u = t - 1;
    return 1 + 2.7 * u * u * u + 1.7 * u * u;
  }
}
