import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// The coach's facial expression.
enum CoachMood {
  neutral,
  happy,
  laughing,
  thoughtful,
  surprised,
  proud,
  wince;

  bool get isGlad => this == happy || this == laughing || this == proud;
}

/// Frames that follow each other on a sheet.
class _Part {
  const _Part(this.sheet, this.start, this.count);

  _Part.fromJson(this.sheet, Map<String, dynamic> json)
    : start = json['start'] as int,
      count = json['count'] as int;

  final String sheet;
  final int start;
  final int count;
}

class _Expression {
  _Expression.fromJson(Map<String, dynamic> json)
    : still = json['still'] as int,
      enter = _Part.fromJson(json['sheet'] as String, _map(json['in'])),
      loop = _Part.fromJson(json['sheet'] as String, _map(json['loop'])),
      leave = _Part.fromJson(json['sheet'] as String, _map(json['out']));

  static Map<String, dynamic> _map(Object? json) =>
      json! as Map<String, dynamic>;

  final int still;
  final _Part enter, loop, leave;
}

/// The coach's filmed moods: sheets of frames, rendered in Blender by the
/// scripts in `art/coach/`. A decoded sheet is large, so only those in use and
/// the last few others stay in memory.
abstract final class CoachClips {
  static const _folder = 'assets/images/coach/';
  static const _spare = 3;

  static late final int _fps, _cell, _columns;
  static late final _Part _idle, _blink, _talk;
  static late final int _blinkAt;
  static final _expressions = <CoachMood, _Expression>{};

  static final _sheets = <String, ui.Image>{};
  static final _loading = <String, Future<void>>{};
  static final _users = <String, int>{};

  /// Loads what he does most of the time.
  static Future<void> load() => _start ??= _begin();
  static Future<void>? _start;

  static Future<void> _begin() async {
    final json =
        jsonDecode(await rootBundle.loadString('${_folder}coach.json'))
            as Map<String, dynamic>;
    Map<String, dynamic> map(Object? json) => json! as Map<String, dynamic>;
    _fps = json['fps'] as int;
    _cell = json['cell'] as int;
    _columns = json['columns'] as int;
    final neutral = map(json['neutral']), talk = map(json['talk']);
    final sheet = neutral['sheet'] as String;
    _idle = _Part.fromJson(sheet, map(neutral['loop']));
    _blink = _Part.fromJson(sheet, map(neutral['blink']));
    _blinkAt = map(neutral['blink'])['at'] as int;
    _talk = _Part.fromJson(talk['sheet'] as String, map(talk['loop']));
    for (final entry in map(json['expressions']).entries) {
      _expressions[CoachMood.values.byName(entry.key)] = _Expression.fromJson(
        map(entry.value),
      );
    }
    _hold(sheet);
    await _load(sheet);
  }

  static Future<void> _load(String sheet) => _loading[sheet] ??= () async {
    try {
      final buffer = await rootBundle.loadBuffer('$_folder$sheet');
      final codec = await ui.instantiateImageCodecFromBuffer(buffer);
      _sheets[sheet] = (await codec.getNextFrame()).image;
      codec.dispose();
      _tidy();
    } finally {
      unawaited(_loading.remove(sheet));
    }
  }();

  static void _hold(String sheet) => _users[sheet] = (_users[sheet] ?? 0) + 1;

  static void _release(String sheet) {
    _users[sheet] = _users[sheet]! - 1;
    _tidy();
  }

  static void _tidy() {
    final idle = [
      for (final sheet in _sheets.keys)
        if ((_users[sheet] ?? 0) == 0) sheet,
    ];
    for (final sheet in idle.take(max(0, idle.length - _spare))) {
      _sheets.remove(sheet)!.dispose();
    }
  }
}

/// The coach from the chest up. He breathes and blinks, talks for a moment
/// whenever [says] changes, and goes from one [mood] to the next. When he is
/// not [lively] he keeps the pose of his mood.
class CoachFigure extends StatefulWidget {
  const CoachFigure({
    super.key,
    this.mood = CoachMood.neutral,
    this.says,
    this.lively = false,
  });

  final CoachMood mood;
  final Object? says;
  final bool lively;

  @override
  State<CoachFigure> createState() => _CoachFigureState();
}

enum _Act { idle, talk, enter, loop, leave }

class _CoachFigureState extends State<CoachFigure>
    with SingleTickerProviderStateMixin {
  static const _fade = 0.14;

  late final Ticker _ticker = createTicker(_tick);
  final _random = Random();
  final _picture = ValueNotifier<_Picture?>(null);

  /// The sheets this figure may show soon.
  final _held = <String>{};

  _Act _act = _Act.idle;
  CoachMood _shown = CoachMood.neutral;
  Duration _now = Duration.zero;
  double _since = 0;
  bool _blinks = false;
  bool _wantsToTalk = false;

  /// What fades away under the new part, and since when.
  (String, int)? _before;
  double _changed = -1;

  double get _time => _now.inMicroseconds / 1e6;

  bool get _moves => widget.lively && !MediaQuery.of(context).disableAnimations;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _prepare();
  }

  @override
  void didUpdateWidget(CoachFigure old) {
    super.didUpdateWidget(old);
    if (old.says != widget.says && widget.says != null) _wantsToTalk = true;
    if (old.mood != widget.mood || old.lively != widget.lively) _prepare();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _picture.dispose();
    _held.forEach(CoachClips._release);
    super.dispose();
  }

  /// Fetches the sheets for the mood and starts or stops the film.
  Future<void> _prepare() async {
    await CoachClips.load();
    if (!mounted) return;
    final wanted = {
      CoachClips._idle.sheet,
      if (widget.lively) CoachClips._talk.sheet,
      ?CoachClips._expressions[widget.mood]?.loop.sheet,
      ?CoachClips._expressions[_shown]?.loop.sheet,
    };
    wanted.difference(_held).forEach(CoachClips._hold);
    _held.difference(wanted).forEach(CoachClips._release);
    _held
      ..clear()
      ..addAll(wanted);
    if (_moves) {
      if (!_ticker.isActive) {
        // The film starts over with every ticker, and he with it.
        _since = 0;
        _now = Duration.zero;
        _before = null;
        _act = _Act.idle;
        _shown = CoachMood.neutral;
        unawaited(_ticker.start());
      }
      _paint();
    } else {
      _ticker.stop();
    }
    await Future.wait([
      for (final sheet in wanted)
        if (!CoachClips._sheets.containsKey(sheet)) CoachClips._load(sheet),
    ]);
    if (mounted && !_ticker.isActive) _paintStill();
  }

  void _paintStill() {
    final expression = CoachClips._expressions[widget.mood];
    final sheet = expression?.loop.sheet ?? CoachClips._idle.sheet;
    if (!CoachClips._sheets.containsKey(sheet)) return;
    _picture.value = _Picture(sheet, expression?.still ?? 0);
  }

  _Part get _part {
    final expression = CoachClips._expressions[_shown];
    return switch (_act) {
      _Act.idle => CoachClips._idle,
      _Act.talk => CoachClips._talk,
      _Act.enter => expression!.enter,
      _Act.loop => expression!.loop,
      _Act.leave => expression!.leave,
    };
  }

  bool _has(_Part? part) =>
      part != null && CoachClips._sheets.containsKey(part.sheet);

  /// Goes on with [act]; with [cut] in the middle of the one before, whose
  /// last frame then fades away.
  void _go(_Act act, {bool cut = false}) {
    if (cut) {
      _before = (_part.sheet, _frame);
      _changed = _time;
    }
    _act = act;
    _since = _time;
    _blinks = act == _Act.idle && _random.nextDouble() < 0.7;
  }

  int get _step => ((_time - _since) * CoachClips._fps).floor();

  int get _frame {
    final part = _part;
    final step = min(_step, part.count - 1);
    if (_act == _Act.idle && _blinks) {
      final blink = step - CoachClips._blinkAt;
      if (blink >= 0 && blink < CoachClips._blink.count) {
        return CoachClips._blink.start + blink;
      }
    }
    return part.start + step;
  }

  void _tick(Duration now) {
    _now = now;
    final target = widget.mood;
    final settled = _act == _Act.idle || _act == _Act.talk;
    final feeling = settled || _act == _Act.leave ? CoachMood.neutral : _shown;
    if (target != feeling) {
      final expression = CoachClips._expressions[target];
      if (expression == null) {
        _go(_Act.leave, cut: true);
      } else if (_has(expression.loop)) {
        final cut = !settled || _step > 1;
        if (cut) {
          _before = (_part.sheet, _frame);
          _changed = _time;
        }
        _shown = target;
        _go(_Act.enter);
        _wantsToTalk = false;
      }
    } else if (_wantsToTalk && _act == _Act.idle && _has(CoachClips._talk)) {
      _wantsToTalk = false;
      _go(_Act.talk, cut: true);
    } else if (_step >= _part.count) {
      switch (_act) {
        case _Act.enter:
          _go(_Act.loop);
        case _Act.loop:
          _go(_Act.loop);
        case _Act.idle || _Act.talk || _Act.leave:
          _go(_Act.idle);
      }
    }
    _paint();
  }

  void _paint() {
    final part = _part;
    if (!_has(part)) return;
    final fading = _before != null ? (_time - _changed) / _fade : 1.0;
    if (fading >= 1) _before = null;
    _picture.value = _Picture(
      part.sheet,
      _frame,
      before: _before,
      // In steps, so that he is not painted more often than he moves.
      fade: _before == null ? 1 : (fading * 6).round() / 6,
    );
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      painter: _FigurePainter(_picture),
      size: Size.infinite,
    ),
  );
}

/// One frame, perhaps fading in over another.
class _Picture {
  const _Picture(this.sheet, this.frame, {this.before, this.fade = 1});

  final String sheet;
  final int frame;
  final (String, int)? before;
  final double fade;

  @override
  bool operator ==(Object other) =>
      other is _Picture &&
      other.sheet == sheet &&
      other.frame == frame &&
      other.before == before &&
      other.fade == fade;

  @override
  int get hashCode => Object.hash(sheet, frame, before, fade);
}

class _FigurePainter extends CustomPainter {
  _FigurePainter(this.picture) : super(repaint: picture);

  final ValueNotifier<_Picture?> picture;

  static void _draw(Canvas canvas, Rect to, (String, int) at, double opacity) {
    final sheet = CoachClips._sheets[at.$1];
    if (sheet == null) return;
    final cell = CoachClips._cell.toDouble();
    final column = at.$2 % CoachClips._columns;
    final row = at.$2 ~/ CoachClips._columns;
    // Drawn small, a pixel also takes in some of the frame above, where his
    // shoulders are. There is nothing at the top of this one to miss.
    final scale = to.height / cell;
    final top = max(0.5, 2 / scale);
    canvas.drawImageRect(
      sheet,
      Rect.fromLTRB(
        column * cell + 0.5,
        row * cell + top,
        (column + 1) * cell - 0.5,
        (row + 1) * cell - 0.5,
      ),
      Rect.fromLTRB(to.left, to.top + top * scale, to.right, to.bottom),
      Paint()
        ..filterQuality = FilterQuality.medium
        ..color = Color.fromRGBO(0, 0, 0, opacity),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final now = picture.value;
    if (now == null) return;
    final to = Offset.zero & size;
    // The old frame stays whole below the new one, or he would turn glassy.
    if (now.before case final before?) _draw(canvas, to, before, 1);
    _draw(canvas, to, (now.sheet, now.frame), now.fade);
  }

  @override
  bool shouldRepaint(_FigurePainter old) => old.picture != picture;
}
