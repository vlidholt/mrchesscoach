import 'dart:math';

import 'package:flutter/material.dart';
import 'package:mrchesscoach_client/mrchesscoach_client.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';

import '../account.dart';
import '../client.dart';
import '../theme.dart';
import '../widgets/coach_panel.dart';
import '../widgets/move_badge.dart';
import '../widgets/connection.dart';
import '../widgets/save_progress.dart';
import 'progress_top.dart';

/// The body of the "Progress" tab in the lobby (no Scaffold of its own; it is
/// placed inside the lobby's Scaffold/AmbientBackground under a tab header).
///
/// Only shows how things went: the trophies, the headline numbers, the latest
/// games, the puzzle rating, the accuracy and the quality of the moves. Loads its data itself and refreshes on pull or on the refresh button.
class ProgressView extends StatefulWidget {
  const ProgressView({
    super.key,
    required this.levels,
    required this.trophies,
    required this.dayStreak,
    this.recentGames,
  });

  final List<ChessLevel> levels;

  /// The indices of the levels whose trophy was won.
  final Set<int> trophies;

  /// Days in a row with a game or a puzzle.
  final int dayStreak;

  /// The latest finished games, shown under the headline numbers.
  final Widget? recentGames;

  @override
  State<ProgressView> createState() => _ProgressViewState();
}

/// Accuracy below this is "shaky", at or above [_accuracyGreat] "excellent".
const _accuracyGood = 70.0;
const _accuracyGreat = 85.0;

class _ProgressViewState extends State<ProgressView> with BackOnline {
  PlayerProgress? _progress;
  List<TempoRating>? _ratings;
  bool _loading = true;
  bool _refreshing = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void backOnline() {
    if (_error != null) _load();
  }

  Future<void> _load() async {
    if (_refreshing) return;
    if (_progress != null) {
      setState(() => _refreshing = true);
    } else if (!_loading || _error != null) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final progress = await client.progress.progress();
      if (!Account.instance.isGuest) {
        _ratings = (await client.play.home()).ratings;
      }
      if (!mounted) return;
      setState(() {
        _progress = progress;
        _loading = false;
        _refreshing = false;
        _error = null;
      });
    } catch (_) {
      if (!mounted) return;
      final hadData = _progress != null;
      setState(() {
        _loading = false;
        _refreshing = false;
        if (!hadData) _error = 'Could not load your progress.';
      });
      if (hadData && !client.offline.value) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not refresh. Try again.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(
        child: CoachThinking(label: 'Looking through your games'),
      );
    }
    final progress = _progress;
    if (progress == null) {
      return _ErrorState(
        message: _error ?? 'Could not load your progress.',
        onRetry: _load,
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 1000;
        return RefreshIndicator(
          color: Palette.gold,
          backgroundColor: Palette.smoke,
          onRefresh: _load,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: wide
                ? const EdgeInsets.fromLTRB(48, 12, 48, 48)
                : const EdgeInsets.fromLTRB(16, 4, 16, 32),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: wide ? 1280 : 720),
                child: _dashboard(progress, wide: wide),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _dashboard(PlayerProgress p, {required bool wide}) {
    const gap = SizedBox(height: 20);
    final columns = wide ? 2 : 1;
    final charts = [
      _AccuracyPanel(values: p.recentAccuracy, average: p.averageAccuracy),
      _MoveQualityPanel(totals: p.classTotals),
      if (p.puzzleRatingHistory.length > 1)
        _RatingPanel(history: p.puzzleRatingHistory, rating: p.puzzleRating),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (p.gamesPlayed + p.puzzlesSolved + p.lessonsCompleted > 0 ||
            p.openingsCompleted > 0 ||
            widget.dayStreak > 0)
          const SaveInvitation(
            text:
                'Your progress is tied to this device. Sign in to keep it '
                'safe.',
            padding: EdgeInsets.only(bottom: 20),
          ),
        _Entrance(
          index: 0,
          child: TrophyShelf(levels: widget.levels, won: widget.trophies),
        ),
        gap,
        _Entrance(
          index: 2,
          child: NumberStones(
            progress: p,
            dayStreak: widget.dayStreak,
            ratings: _ratings,
          ),
        ),
        gap,
        if (widget.recentGames case final games?) ...[
          _Entrance(index: 3, child: games),
          gap,
        ],
        for (var i = 0; i < charts.length; i += columns) ...[
          if (i > 0) gap,
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var j = i; j < min(i + columns, charts.length); j++) ...[
                if (j > i) const SizedBox(width: 20),
                Expanded(
                  child: _Entrance(index: 4 + j, child: charts[j]),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Charts
// ---------------------------------------------------------------------------

class _RatingPanel extends StatelessWidget {
  const _RatingPanel({required this.history, required this.rating});

  final List<int> history;
  final int rating;

  @override
  Widget build(BuildContext context) {
    return Panel(
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SectionHeader(
            title: 'Puzzle rating',
            trailing: Text(
              '$rating',
              style: Typo.plain(24, color: Palette.goldLight),
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 170,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 1300),
              curve: Curves.easeInOutCubic,
              builder: (context, t, _) => CustomPaint(
                size: Size.infinite,
                painter: _RatingChartPainter(
                  values: history,
                  progress: t,
                  maxStyle: Typo.mono(11, color: Palette.gold),
                  minStyle: Typo.mono(11, color: Palette.muted),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Last ${history.length} rated puzzles',
                  style: Typo.body(12, color: Palette.muted),
                ),
              ),
              Text(
                'Now $rating',
                style: Typo.mono(12, color: Palette.parchment),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RatingChartPainter extends CustomPainter {
  _RatingChartPainter({
    required this.values,
    required this.progress,
    required this.maxStyle,
    required this.minStyle,
  });

  final List<int> values;
  final double progress;
  final TextStyle maxStyle;
  final TextStyle minStyle;

  static const _gutter = 46.0;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2 || size.width <= _gutter) return;
    final chart = Rect.fromLTRB(4, 12, size.width - _gutter, size.height - 12);

    final hi = values.reduce(max);
    final lo = values.reduce(min);
    var top = hi.toDouble();
    var bottom = lo.toDouble();
    if (top - bottom < 20) {
      final mid = (top + bottom) / 2;
      top = mid + 10;
      bottom = mid - 10;
    }
    final pad = (top - bottom) * 0.1;
    top += pad;
    bottom -= pad;

    double y(num v) =>
        chart.bottom - (v - bottom) / (top - bottom) * chart.height;
    Offset point(int i) => Offset(
      chart.left + chart.width * i / (values.length - 1),
      y(values[i]),
    );
    final points = [for (var i = 0; i < values.length; i++) point(i)];

    // Guides at the best and lowest rating, labelled in the right gutter.
    final guide = Paint()
      ..color = Palette.goldDeep.withValues(alpha: 0.35)
      ..strokeWidth = 0.8;
    for (final (value, style) in [
      (hi, maxStyle),
      if (lo != hi) (lo, minStyle),
    ]) {
      final gy = y(value);
      _dashedLine(canvas, gy, chart.left, chart.right, guide);
      final tp = TextPainter(
        text: TextSpan(text: '$value', style: style),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(chart.right + 8, gy - tp.height / 2));
      tp.dispose();
    }

    // A smooth line with horizontal tangents, so it never overshoots.
    final line = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i++) {
      final a = points[i - 1];
      final b = points[i];
      final cx = (a.dx + b.dx) / 2;
      line.cubicTo(cx, a.dy, cx, b.dy, b.dx, b.dy);
    }
    final fill = Path.from(line)
      ..lineTo(points.last.dx, chart.bottom)
      ..lineTo(points.first.dx, chart.bottom)
      ..close();

    canvas.save();
    canvas.clipRect(
      Rect.fromLTRB(0, 0, chart.left + chart.width * progress + 6, size.height),
    );
    canvas.drawPath(
      fill,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Palette.gold.withValues(alpha: 0.34),
            Palette.gold.withValues(alpha: 0.0),
          ],
        ).createShader(chart),
    );
    canvas.drawPath(
      line,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..shader = const LinearGradient(
          colors: [Palette.goldDeep, Palette.gold, Color(0xFFF1D79B)],
        ).createShader(chart),
    );

    // Mark the peak and the low point.
    final hiIndex = values.indexOf(hi);
    final loIndex = values.indexOf(lo);
    for (final i in {hiIndex, loIndex}) {
      if (i == values.length - 1) continue;
      canvas.drawCircle(points[i], 3.4, Paint()..color = Palette.ebony);
      canvas.drawCircle(
        points[i],
        3.4,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = i == hiIndex ? Palette.gold : Palette.muted,
      );
    }
    canvas.restore();

    // The current rating: a lit dot that appears as the line arrives.
    final dot = ((progress - 0.85) / 0.15).clamp(0.0, 1.0);
    if (dot > 0) {
      final last = points.last;
      canvas.drawCircle(
        last,
        10 * dot,
        Paint()
          ..color = Palette.gold.withValues(alpha: 0.35 * dot)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );
      canvas.drawCircle(
        last,
        4.2 * dot,
        Paint()..color = Palette.ivory.withValues(alpha: dot),
      );
      canvas.drawCircle(
        last,
        4.2 * dot,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..color = Palette.gold.withValues(alpha: dot),
      );
    }
  }

  @override
  bool shouldRepaint(_RatingChartPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.values != values;
}

class _AccuracyPanel extends StatelessWidget {
  const _AccuracyPanel({required this.values, required this.average});

  final List<double> values;
  final double? average;

  static const _maxBars = 24;
  static const _height = 160.0;

  @override
  Widget build(BuildContext context) {
    final shown = values.length > _maxBars
        ? values.sublist(values.length - _maxBars)
        : values;
    final offset = values.length - shown.length;
    final latest = shown.isEmpty ? null : shown.last;
    return Panel(
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SectionHeader(
            title: 'Game accuracy',
            trailing: latest == null
                ? null
                : Text(
                    '${latest.round()}%',
                    style: Typo.plain(24, color: _accuracyColor(latest)),
                  ),
          ),
          const SizedBox(height: 18),
          if (shown.isEmpty)
            const _EmptyChart(
              icon: FluentIcons.data_bar_vertical_24_filled,
              text: 'Finish a game with the coach to see your accuracy',
            )
          else ...[
            SizedBox(
              height: _height,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _AccuracyGuidesPainter(
                        style: Typo.mono(10, color: Palette.muted),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(
                      right: _AccuracyGuidesPainter.gutter,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final (i, v) in shown.indexed)
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: shown.length > 16 ? 1.5 : 3,
                              ),
                              child: _AccuracyBar(
                                value: v,
                                index: i,
                                label: 'Game ${offset + i + 1}',
                              ),
                            ),
                          ),
                        // Few games: keep bars slim rather than stretched.
                        if (shown.length < 8) Spacer(flex: 8 - shown.length),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 14,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const _LegendDot(color: Palette.win, label: '85+ excellent'),
                const _LegendDot(color: Palette.gold, label: '70–85 solid'),
                _LegendDot(
                  color: MoveClass.mistake.color,
                  label: 'under 70 shaky',
                ),
                if (average != null)
                  Text(
                    'Average ${average!.toStringAsFixed(1)}%',
                    style: Typo.mono(12, color: Palette.parchment),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _AccuracyBar extends StatefulWidget {
  const _AccuracyBar({
    required this.value,
    required this.index,
    required this.label,
  });

  final double value;
  final int index;
  final String label;

  @override
  State<_AccuracyBar> createState() => _AccuracyBarState();
}

class _AccuracyBarState extends State<_AccuracyBar> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final v = widget.value.clamp(0.0, 100.0);
    final color = _accuracyColor(v);
    return Tooltip(
      message: '${widget.label} · ${v.toStringAsFixed(1)}%',
      child: MouseRegion(
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: v / 100),
          duration: Duration(
            milliseconds: min(1500, 650 + widget.index * 40),
          ),
          curve: Curves.easeOutCubic,
          builder: (context, f, _) => Align(
            alignment: Alignment.bottomCenter,
            child: FractionallySizedBox(
              heightFactor: max(f, 0.015),
              widthFactor: 1,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(5),
                    bottom: Radius.circular(2),
                  ),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      color.withValues(alpha: _hover ? 1 : 0.9),
                      color.withValues(alpha: _hover ? 0.7 : 0.4),
                    ],
                  ),
                  boxShadow: [
                    if (_hover)
                      BoxShadow(
                        color: color.withValues(alpha: 0.45),
                        blurRadius: 14,
                        spreadRadius: -2,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Faint reference lines at 70 % and 85 % behind the accuracy bars.
class _AccuracyGuidesPainter extends CustomPainter {
  _AccuracyGuidesPainter({required this.style});

  final TextStyle style;

  static const gutter = 34.0;

  @override
  void paint(Canvas canvas, Size size) {
    final right = size.width - gutter;
    final base = Paint()
      ..color = Palette.goldDeep.withValues(alpha: 0.35)
      ..strokeWidth = 0.8;
    canvas.drawLine(
      Offset(0, size.height - 0.4),
      Offset(right, size.height - 0.4),
      base,
    );
    for (final (level, color) in [
      (100.0, Palette.muted),
      (_accuracyGreat, Palette.win),
      (_accuracyGood, Palette.gold),
    ]) {
      final y = size.height * (1 - level / 100);
      _dashedLine(
        canvas,
        y,
        0,
        right,
        Paint()
          ..color = color.withValues(alpha: 0.28)
          ..strokeWidth = 0.8,
      );
      final tp = TextPainter(
        text: TextSpan(
          text: level.round().toString(),
          style: style.copyWith(color: color.withValues(alpha: 0.85)),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        Offset(
          right + 8,
          (y - tp.height / 2).clamp(0, size.height - tp.height),
        ),
      );
      tp.dispose();
    }
  }

  @override
  bool shouldRepaint(_AccuracyGuidesPainter oldDelegate) =>
      oldDelegate.style != style;
}

// ---------------------------------------------------------------------------
// Strengths and weaknesses
// ---------------------------------------------------------------------------

class _MoveQualityPanel extends StatelessWidget {
  const _MoveQualityPanel({required this.totals});

  final Map<String, int> totals;

  @override
  Widget build(BuildContext context) {
    final entries = [
      for (final mc in MoveClass.values)
        if ((totals[mc.name] ?? 0) > 0) (mc, totals[mc.name]!),
    ];
    final total = entries.fold(0, (sum, e) => sum + e.$2);
    final good = entries
        .where((e) => !e.$1.isError)
        .fold(0, (sum, e) => sum + e.$2);
    return Panel(
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _SectionHeader(
            title: 'Move quality',
          ),
          const SizedBox(height: 16),
          if (entries.isEmpty)
            const _EmptyNote(
              icon: FluentIcons.star_24_filled,
              text:
                  'Finish a game with the coach and your move verdicts will '
                  'show up here.',
            )
          else ...[
            // The whole distribution at a glance.
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 1100),
              curve: Curves.easeOutCubic,
              builder: (context, t, child) => ClipRect(
                child: Align(
                  alignment: Alignment.centerLeft,
                  widthFactor: t,
                  child: child,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(5),
                child: SizedBox(
                  height: 10,
                  child: Row(
                    children: [
                      for (final (mc, count) in entries)
                        Expanded(
                          flex: count,
                          child: Tooltip(
                            message: '${mc.label}: ${_percent(count, total)}',
                            child: ColoredBox(color: mc.color),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: _percent(good, total),
                    style: Typo.body(
                      14,
                      color: Palette.gold,
                      weight: FontWeight.w700,
                    ),
                  ),
                  TextSpan(
                    text: ' of your $total moves were good or better.',
                    style: Typo.body(14),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = (constraints.maxWidth / 112).floor().clamp(
                  2,
                  5,
                );
                return _Grid(
                  columns: columns,
                  gap: 10,
                  fillLastRow: false,
                  children: [
                    for (final (mc, count) in entries)
                      _MoveClassTile(
                        classification: mc,
                        count: count,
                        share: _percent(count, total),
                      ),
                  ],
                );
              },
            ),
          ],
        ],
      ),
    );
  }

  static String _percent(int part, int total) =>
      total == 0 ? '0%' : '${(part / total * 100).round()}%';
}

class _MoveClassTile extends StatefulWidget {
  const _MoveClassTile({
    required this.classification,
    required this.count,
    required this.share,
  });

  final MoveClass classification;
  final int count;
  final String share;

  @override
  State<_MoveClassTile> createState() => _MoveClassTileState();
}

class _MoveClassTileState extends State<_MoveClassTile> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final mc = widget.classification;
    return Tooltip(
      message: '${mc.label}: ${widget.share} of your moves',
      child: MouseRegion(
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          transform: Matrix4.translationValues(0, _hover ? -2 : 0, 0),
          padding: const EdgeInsets.fromLTRB(8, 12, 8, 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: mc.color.withValues(alpha: _hover ? 0.13 : 0.06),
            border: Border.all(
              color: mc.color.withValues(alpha: _hover ? 0.85 : 0.32),
              width: 0.8,
            ),
            boxShadow: [
              if (_hover)
                BoxShadow(
                  color: mc.color.withValues(alpha: 0.25),
                  blurRadius: 16,
                  spreadRadius: -4,
                ),
            ],
          ),
          child: Column(
            children: [
              AnimatedScale(
                scale: _hover ? 1.1 : 1,
                duration: const Duration(milliseconds: 200),
                child: MoveBadge(mc, size: 30),
              ),
              const SizedBox(height: 8),
              _CountUp(
                widget.count.toDouble(),
                style: Typo.title(24, color: Palette.ivory),
              ),
              const SizedBox(height: 2),
              Text(
                mc.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: Typo.body(11, color: mc.color, weight: FontWeight.w700),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Learning log
// ---------------------------------------------------------------------------

// ---------------------------------------------------------------------------
// Shared pieces
// ---------------------------------------------------------------------------

/// Fades and lifts [child] in, a little after the items before it.
class _Entrance extends StatelessWidget {
  const _Entrance({required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final delay = min(index, 10) * 80;
    final total = 480 + delay;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: total),
      curve: Interval(delay / total, 1, curve: Curves.easeOutCubic),
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, 18 * (1 - t)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

/// Rows of equally wide, equally tall cells.
class _Grid extends StatelessWidget {
  const _Grid({
    required this.columns,
    required this.children,
    this.gap = 12,
    this.fillLastRow = true,
  });

  final int columns;
  final List<Widget> children;
  final double gap;

  /// Whether a short last row stretches to the full width.
  final bool fillLastRow;

  @override
  Widget build(BuildContext context) {
    final cols = max(1, columns);
    final rows = <Widget>[];
    for (var start = 0; start < children.length; start += cols) {
      final row = children.sublist(start, min(start + cols, children.length));
      final slots = fillLastRow ? row.length : cols;
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var j = 0; j < slots; j++) ...[
                if (j > 0) SizedBox(width: gap),
                Expanded(child: j < row.length ? row[j] : const SizedBox()),
              ],
            ],
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, row) in rows.indexed) ...[
          if (i > 0) SizedBox(height: gap),
          row,
        ],
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    this.trailing,
  });

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(title, style: Typo.title(24, color: Palette.gold)),
        ),
        if (trailing != null) ...[const SizedBox(width: 12), trailing!],
      ],
    );
  }
}

/// A number that counts up to [value] when it appears or changes.
class _CountUp extends StatelessWidget {
  const _CountUp(this.value, {required this.style});

  final double value;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value),
      duration: const Duration(milliseconds: 1100),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) => Text(v.toStringAsFixed(0), style: style),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(2),
            color: color,
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: Typo.body(12, color: Palette.muted)),
      ],
    );
  }
}

/// The placeholder where a chart will be once there is data.
class _EmptyChart extends StatelessWidget {
  const _EmptyChart({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 170,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Colors.white.withValues(alpha: 0.02),
        border: Border.all(
          color: Palette.goldDeep.withValues(alpha: 0.22),
          width: 0.8,
        ),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 32, color: Palette.goldDeep),
            const SizedBox(height: 10),
            Text(
              text,
              textAlign: TextAlign.center,
              style: Typo.display(21, color: Palette.muted),
            ),
          ],
        ),
      ),
    );
  }
}

/// A friendly line for a section without data yet.
class _EmptyNote extends StatelessWidget {
  const _EmptyNote({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(icon, size: 22, color: Palette.goldDeep),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(text, style: Typo.display(20, color: Palette.muted)),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              FluentIcons.cloud_off_24_filled,
              size: 40,
              color: Palette.goldDeep,
            ),
            const SizedBox(height: 14),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Typo.display(30),
            ),
            const SizedBox(height: 8),
            Text(
              'Check your connection and try again.',
              textAlign: TextAlign.center,
              style: Typo.body(14, color: Palette.muted),
            ),
            const SizedBox(height: 20),
            GoldButton(
              label: 'Try again',
              icon: FluentIcons.arrow_clockwise_24_filled,
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

Color _accuracyColor(double accuracy) => accuracy >= _accuracyGreat
    ? Palette.win
    : accuracy >= _accuracyGood
    ? Palette.gold
    : accuracy >= 55
    ? MoveClass.mistake.color
    : Palette.loss;

void _dashedLine(Canvas canvas, double y, double x0, double x1, Paint paint) {
  const dash = 4.0;
  const space = 4.0;
  for (var x = x0; x < x1; x += dash + space) {
    canvas.drawLine(Offset(x, y), Offset(min(x + dash, x1), y), paint);
  }
}
