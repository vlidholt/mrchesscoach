import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme.dart';
import 'lettering.dart';

/// All images of the interface, decoded ahead of time so nothing pops in late.
///
/// Names are paths below `assets/images/` without the ending, such as
/// `ui/pill`. Large ones that few screens need come with [prepare]. If one is
/// asked for earlier, it is not drawn until it is there, which [arrivals]
/// tells. Anything missing is never drawn.
abstract final class Art {
  static const _root = 'assets/images/';
  static const _folders = ['ui/', 'fx/'];

  /// Only of use on some screens.
  static bool _isExtra(String name) => name.startsWith('ui/trophy_');

  static final _images = <String, ui.Image>{};
  static final _coming = <String, Future<void>>{};

  /// Everything there is and could be read so far.
  static final _known = <String>{};
  static final _arrivals = _Arrivals();

  /// Notifies whenever another image is there.
  static Listenable get arrivals => _arrivals;
  static final _slices = <String, _Slice>{};
  static final _shadows = <(String, double), _Shadow>{};

  /// Decodes what any screen may show, or [all] there is.
  static Future<void> load({bool all = false}) async {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    _known.addAll([
      for (final key in manifest.listAssets())
        if (key.endsWith('.webp') &&
            _folders.any((folder) => key.startsWith('$_root$folder')))
          key.substring(_root.length, key.length - '.webp'.length),
    ]);
    await Future.wait([
      _loadSlices(),
      for (final name in _known)
        if (all || !_isExtra(name)) _decode(name),
    ]);
  }

  /// Decodes only [names], for the loading screen.
  static Future<void> loadFirst(List<String> names) =>
      Future.wait([_loadSlices(), prepare(names)]);

  /// Decodes [names] ahead of time.
  static Future<void> prepare(Iterable<String> names) =>
      Future.wait(names.map(_decode));

  static Future<void> _loadSlices() async {
    if (_slices.isNotEmpty) return;
    final slices =
        jsonDecode(
              await rootBundle.loadString(
                '${_root}ui/slices.json',
                cache: false,
              ),
            )
            as Map<String, dynamic>;
    slices.forEach((name, json) {
      _slices['ui/$name'] = _Slice.fromJson(json as Map<String, dynamic>);
    });
  }

  static Future<void> _decode(String name) async {
    if (_images.containsKey(name)) return;
    await (_coming[name] ??= _read(name));
  }

  static Future<void> _read(String name) async {
    try {
      final buffer = await rootBundle.loadBuffer('$_root$name.webp');
      final codec = await ui.instantiateImageCodecFromBuffer(buffer);
      _images[name] = (await codec.getNextFrame()).image;
      codec.dispose();
      _arrivals.tell();
    } catch (error) {
      // One bad picture must not keep anyone from playing. Asking for it in
      // every frame would not make it better.
      _known.remove(name);
      debugPrint('Could not read $name: $error');
    } finally {
      unawaited(_coming.remove(name));
    }
  }

  static bool exists(String name) => _known.contains(name);

  static ui.Image? image(String name) {
    final image = _images[name];
    if (image == null && _known.contains(name)) unawaited(_decode(name));
    return image;
  }

  /// The size of the solid part of a plate or button as it was designed, in
  /// design points, or null before it is loaded.
  static Size? designSize(String name) {
    final image = _images[name];
    final slice = _slices[name];
    if (image == null || slice == null) return null;
    return Size(
          image.width - slice.pad.horizontal,
          image.height - slice.pad.vertical,
        ) /
        slice.density;
  }

  /// How far the middle of the face of [name] is from the middle of its solid
  /// part, relative to the width of that.
  static Offset faceShift(String name) {
    final slice = _slices[name];
    final width = designSize(name)?.width;
    if (slice == null || width == null) return Offset.zero;
    final rim = slice.rim;
    return Offset(rim.left - rim.right, rim.top - rim.bottom) /
        (2 * slice.density * width);
  }

  /// The shadow that [name] casts from [height] design points above the scene,
  /// if one design point is [density] pixels of the image. Made once and kept,
  /// since blurring anew in every frame is slow.
  static _Shadow? _shadowOf(String name, double height, double density) {
    final image = _images[name];
    if (image == null || height <= 0) return null;
    // Rounded, so that similar sizes share one.
    final reach = (height * density / _Shadow.shrink * 2).round() / 2;
    return _shadows[(name, reach)] ??= _Shadow.of(image, reach);
  }
}

class _Arrivals extends ChangeNotifier {
  void tell() => notifyListeners();
}

/// The blurred outline of an image, in the light of the whole game: from the
/// upper left, so it falls down and a little to the right.
class _Shadow {
  _Shadow._(this.image, this.margin);

  /// Pixels of the original for each pixel of the shadow.
  static const shrink = 3.0;

  factory _Shadow.of(ui.Image source, double reach) {
    final margin = (reach * 3.4).ceilToDouble() + 1;
    final size = Size(source.width / shrink, source.height / shrink);
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    void layer(double blur, Offset offset, Color color) {
      canvas
        ..saveLayer(
          null,
          Paint()
            ..imageFilter = ui.ImageFilter.blur(
              sigmaX: blur,
              sigmaY: blur,
              tileMode: TileMode.decal,
            )
            ..colorFilter = ColorFilter.mode(color, BlendMode.srcIn),
        )
        ..drawImageRect(
          source,
          Offset.zero & Size(source.width.toDouble(), source.height.toDouble()),
          offset.translate(margin, margin) & size,
          Paint()..filterQuality = FilterQuality.medium,
        )
        ..restore();
    }

    // A wide soft one for the distance, a tight dark one for the contact.
    layer(
      reach * 0.95,
      Offset(0.42, 1) * reach,
      Palette.ink.withValues(alpha: 0.56),
    );
    layer(
      reach * 0.3,
      Offset(0.16, 0.4) * reach,
      Palette.ink.withValues(alpha: 0.5),
    );
    final picture = recorder.endRecording();
    final image = picture.toImageSync(
      (size.width + margin * 2).ceil(),
      (size.height + margin * 2).ceil(),
    );
    picture.dispose();
    return _Shadow._(image, margin);
  }

  final ui.Image image;

  /// Pixels around the original for the blur.
  final double margin;
}

/// A band of light that has crossed [area] once [t] goes from 0 to 1. Draw it
/// in a layer with only the shiny thing, and it stays on that.
void _paintSweep(Canvas canvas, Rect area, double t) {
  final wide = area.height * 0.9;
  final x = area.left - wide * 2 + (area.width + wide * 3) * t;
  final band = Rect.fromLTWH(x, area.top, wide, area.height);
  canvas
    ..save()
    ..clipRect(area)
    ..translate(0, area.center.dy)
    ..skew(-0.35, 0)
    ..translate(0, -area.center.dy)
    ..drawRect(
      band,
      Paint()
        ..blendMode = BlendMode.srcATop
        ..shader = LinearGradient(
          colors: [
            for (final light in const [0.0, 0.55, 0.15, 0.4, 0.0])
              Palette.paper.withValues(alpha: light),
          ],
          stops: const [0, 0.42, 0.62, 0.72, 1],
        ).createShader(band),
    )
    ..restore();
}

/// A stretchable image: corners keep their shape, the middle stretches.
class _Slice {
  _Slice.fromJson(Map<String, dynamic> json)
    : height = (json['h'] as num).toDouble(),
      center = Rect.fromLTRB(
        (json['l'] as num).toDouble(),
        (json['t'] as num).toDouble(),
        (json['w'] as num).toDouble() - (json['r'] as num),
        (json['h'] as num).toDouble() - (json['b'] as num),
      ),
      density = (json['scale'] as num).toDouble(),
      minimum = switch (json['min']) {
        [final num w, final num h] => Size(w.toDouble(), h.toDouble()),
        _ => Size.zero,
      },
      pad = _insets(json['pad']) ?? EdgeInsets.zero,
      face = _insets(json['face']) ?? _insets(json['pad']) ?? EdgeInsets.zero;

  static EdgeInsets? _insets(Object? json) => switch (json) {
    [final num l, final num t, final num r, final num b] => EdgeInsets.fromLTRB(
      l.toDouble(),
      t.toDouble(),
      r.toDouble(),
      b.toDouble(),
    ),
    _ => null,
  };

  final double height;
  final Rect center;

  /// Pixels per design point.
  final double density;

  /// The smallest size in design points; below it the corners shrink.
  final Size minimum;

  /// Pixels of baked shadow or glow around the solid part.
  final EdgeInsets pad;

  /// Pixels from the edge of the picture to its flat face, where texts and
  /// icons go.
  final EdgeInsets face;

  /// Whether the picture brings its own shadow.
  bool get grounded => pad != EdgeInsets.zero;

  /// Ribbons stretch sideways only.
  bool get fixedHeight => center.top == 0 && center.bottom == height;

  /// Leaves something of the middle, which shows as a seam when it is less
  /// than a pixel wide.
  static const _slack = 1.05;

  /// Logical pixels for each pixel of the image when drawn at [size], if one
  /// design point is [scale] logical pixels.
  double pixel(Size size, double scale) {
    if (fixedHeight) return size.height / (height - pad.vertical);
    // Corners shrink together when there is too little room for them.
    final fit = math.min(
      size.width / math.max(1, minimum.width * scale * _slack),
      size.height / math.max(1, minimum.height * scale * _slack),
    );
    return scale * math.min(1, fit) / density;
  }

  /// Pixels between the edge of the solid part and the face.
  EdgeInsets get rim => EdgeInsets.fromLTRB(
    face.left - pad.left,
    face.top - pad.top,
    face.right - pad.right,
    face.bottom - pad.bottom,
  );
}

/// An image from [Art] at its design size, or the given [width] or [height] in
/// design points. Sizes are those of the solid part; a baked shadow reaches
/// beyond.
class ArtImage extends StatelessWidget {
  const ArtImage(
    this.name, {
    super.key,
    this.width,
    this.height,
    this.color,
    this.blend = BlendMode.srcIn,
    this.shadow = 0,
    this.sweep,
    this.effect,
  });

  /// The picture [name], or [child] if there is none.
  static Widget orElse(
    String name, {
    double? width,
    double? height,
    required Widget child,
  }) => Art.exists(name)
      ? ArtImage(name, width: width, height: height)
      : SizedBox(
          width: width,
          height: height,
          child: Center(child: child),
        );

  final String name;
  final double? width;
  final double? height;
  final Color? color;
  final BlendMode blend;

  /// How far above the scene it seems to float, in design points. Ignored if
  /// the picture has a shadow of its own.
  final double shadow;

  /// Sends light across while it runs from 0 to 1.
  final Animation<double>? sweep;

  /// Draws the picture in its own way.
  final ArtEffect? effect;

  @override
  Widget build(BuildContext context) {
    final scale = UiScale.of(context);
    final slice = Art._slices[name];
    final image = Art.image(name);
    if (image == null) {
      return ListenableBuilder(
        listenable: Art.arrivals,
        builder: (context, _) => Art.image(name) == null
            ? SizedBox(
                width: (width ?? height ?? 0) * scale,
                height: (height ?? width ?? 0) * scale,
              )
            : build(context),
      );
    }
    final pad = slice?.pad ?? EdgeInsets.zero;
    final density = slice?.density ?? 3;
    final natural = Size(
      (image.width - pad.horizontal) / density,
      (image.height - pad.vertical) / density,
    );
    final design = switch ((width, height)) {
      (null, null) => natural,
      (final w?, null) => Size(w, w / natural.aspectRatio),
      (null, final h?) => Size(h * natural.aspectRatio, h),
      (final w?, final h?) => applyBoxFit(
        BoxFit.contain,
        natural,
        Size(w, h),
      ).destination,
    };
    return SizedBox(
      width: (width ?? design.width) * scale,
      height: (height ?? design.height) * scale,
      child: Center(
        child: CustomPaint(
          size: design * scale,
          painter: _ImagePainter(
            image: image,
            pad: pad,
            shadow: slice?.grounded ?? false
                ? null
                : Art._shadowOf(name, shadow, image.width / design.width),
            filter: color == null ? null : ColorFilter.mode(color!, blend),
            sweep: sweep,
            effect: effect,
          ),
        ),
      ),
    );
  }
}

/// Brings an [ArtImage] to life. It is drawn again whenever this notifies.
abstract interface class ArtEffect implements Listenable {
  /// Draws all of [image], with the empty rim around it, into [target].
  void paint(Canvas canvas, Rect target, ui.Image image);
}

class _ImagePainter extends CustomPainter {
  _ImagePainter({
    required this.image,
    required this.pad,
    required this.shadow,
    required this.filter,
    required this.sweep,
    required this.effect,
  }) : super(repaint: Listenable.merge([sweep, effect]));

  final ui.Image image;
  final EdgeInsets pad;
  final _Shadow? shadow;
  final ColorFilter? filter;
  final Animation<double>? sweep;
  final ArtEffect? effect;

  static Rect _whole(ui.Image image) =>
      Offset.zero & Size(image.width.toDouble(), image.height.toDouble());

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..filterQuality = FilterQuality.medium;
    final target = (pad * (size.width / (image.width - pad.horizontal)))
        .inflateRect(Offset.zero & size);
    if (shadow case final shadow?) {
      final pixel = size.width / image.width * _Shadow.shrink;
      final all = _whole(shadow.image);
      canvas.drawImageRect(
        shadow.image,
        all,
        Offset(-shadow.margin, -shadow.margin) * pixel & all.size * pixel,
        paint,
      );
    }
    paint.colorFilter = filter;
    final t = sweep?.value ?? 0;
    final shining = t > 0 && t < 1;
    if (shining) canvas.saveLayer(target, Paint());
    if (effect case final effect?) {
      effect.paint(canvas, target, image);
    } else {
      canvas.drawImageRect(image, _whole(image), target, paint);
    }
    if (shining) {
      _paintSweep(canvas, target, t);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ImagePainter old) =>
      old.image != image ||
      old.shadow != shadow ||
      old.filter != filter ||
      old.sweep != sweep ||
      old.effect != effect;
}

/// A stretchable panel, button or ribbon from `slices.json`.
class NineSlice extends StatelessWidget {
  const NineSlice(
    this.name, {
    super.key,
    this.child,
    this.padding = EdgeInsets.zero,
    this.scale = 1,
    this.shadow = 0,
    this.tint,
    this.sweep,
  });

  final String name;
  final Widget? child;

  /// Space around [child], in design points.
  final EdgeInsets padding;

  /// Makes rims and corners thicker or thinner than designed.
  final double scale;

  /// How far above the scene it seems to float, in design points. Ignored if
  /// the picture has a shadow of its own.
  final double shadow;

  /// Mixed into the image, for dimmed states.
  final Color? tint;

  /// Sends light across while it runs from 0 to 1.
  final Animation<double>? sweep;

  @override
  Widget build(BuildContext context) {
    final unit = UiScale.of(context);
    final slice = Art._slices[name];
    return CustomPaint(
      painter: _SlicePainter(
        image: Art.image(name),
        slice: slice,
        scale: unit * scale,
        shadow: slice == null || slice.grounded
            ? null
            : Art._shadowOf(name, shadow / scale, slice.density),
        tint: tint,
        sweep: sweep,
      ),
      child: Padding(padding: padding * unit, child: child),
    );
  }
}

/// A [NineSlice] with something centred on its face, which is the part inside
/// the rims. Give it a size.
class Plate extends StatelessWidget {
  const Plate(
    this.name, {
    super.key,
    required this.child,
    this.margin = 0,
    this.alignment = 0,
    this.scale = 1,
    this.shadow = 0,
    this.tint,
    this.sweep,
  });

  final String name;
  final Widget child;

  /// Free space left and right on the face, in design points.
  final double margin;

  /// Where [child] sits between the left (-1) and right (1) of the face.
  final double alignment;

  final double scale;
  final double shadow;
  final Color? tint;
  final Animation<double>? sweep;

  @override
  Widget build(BuildContext context) {
    final unit = UiScale.of(context);
    return NineSlice(
      name,
      scale: scale,
      shadow: shadow,
      tint: tint,
      sweep: sweep,
      child: CustomSingleChildLayout(
        delegate: _FaceLayout(
          slice: Art._slices[name],
          scale: unit * scale,
          margin: margin * unit,
          alignment: alignment,
        ),
        child: child,
      ),
    );
  }
}

class _FaceLayout extends SingleChildLayoutDelegate {
  const _FaceLayout({
    required this.slice,
    required this.scale,
    required this.margin,
    required this.alignment,
  });

  final _Slice? slice;
  final double scale;
  final double margin;
  final double alignment;

  Rect _face(Size size) {
    final rim = switch (slice) {
      null => EdgeInsets.zero,
      final slice => slice.rim * slice.pixel(size, scale),
    };
    return (rim + EdgeInsets.symmetric(horizontal: margin)).deflateRect(
      Offset.zero & size,
    );
  }

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints.loose(_face(constraints.biggest).size);

  @override
  Offset getPositionForChild(Size size, Size childSize) =>
      Alignment(alignment, 0).inscribe(childSize, _face(size)).topLeft;

  @override
  bool shouldRelayout(_FaceLayout old) =>
      old.slice != slice ||
      old.scale != scale ||
      old.margin != margin ||
      old.alignment != alignment;
}

class _SlicePainter extends CustomPainter {
  _SlicePainter({
    required this.image,
    required this.slice,
    required this.scale,
    required this.shadow,
    required this.tint,
    required this.sweep,
  }) : super(repaint: sweep);

  final ui.Image? image;
  final _Slice? slice;
  final double scale;
  final _Shadow? shadow;
  final Color? tint;
  final Animation<double>? sweep;

  @override
  void paint(Canvas canvas, Size size) {
    final image = this.image;
    final slice = this.slice;
    if (image == null || slice == null) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(12)),
        Paint()..color = Palette.lacquer,
      );
      return;
    }
    final pixel = slice.pixel(size, scale);
    final target = slice.pad.inflateRect(
      Offset.zero & Size(size.width / pixel, size.height / pixel),
    );
    final paint = Paint()..filterQuality = FilterQuality.medium;
    if (tint case final tint?) {
      paint.colorFilter = ColorFilter.mode(tint, BlendMode.srcATop);
    }
    canvas
      ..save()
      ..scale(pixel);
    if (shadow case final shadow?) {
      const shrink = _Shadow.shrink;
      final center = slice.center;
      canvas
        ..save()
        ..scale(shrink)
        ..drawImageNine(
          shadow.image,
          Rect.fromLTRB(
            center.left / shrink,
            center.top / shrink,
            center.right / shrink,
            center.bottom / shrink,
          ).translate(shadow.margin, shadow.margin),
          Rect.fromLTRB(
            target.left / shrink,
            target.top / shrink,
            target.right / shrink,
            target.bottom / shrink,
          ).inflate(shadow.margin),
          Paint()..filterQuality = FilterQuality.medium,
        )
        ..restore();
    }
    final t = sweep?.value ?? 0;
    final shining = t > 0 && t < 1;
    if (shining) canvas.saveLayer(target, Paint());
    canvas.drawImageNine(image, slice.center, target, paint);
    if (shining) {
      _paintSweep(canvas, target, t);
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SlicePainter old) =>
      old.image != image ||
      old.scale != scale ||
      old.shadow != shadow ||
      old.tint != tint ||
      old.sweep != sweep;
}
