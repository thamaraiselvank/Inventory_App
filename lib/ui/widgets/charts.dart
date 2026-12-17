import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';

/// One value on a chart, with its axis label and tooltip text.
class ChartPoint {
  const ChartPoint({
    required this.label,
    required this.value,
    required this.tooltip,
  });

  /// Short x-axis label, e.g. "12 Dec".
  final String label;
  final int value;

  /// Shown when the point is tapped, e.g. "12 Dec · ₹1,250".
  final String tooltip;
}

/// Single-series bar chart. Tap a bar to see its value.
///
/// Marks follow the app's chart rules: thin bars with 4px rounded tops
/// anchored to the baseline, a 2px gap between bars, a recessive grid,
/// text in text colours (never the bar colour), no number on every bar.
class SimpleBarChart extends StatefulWidget {
  const SimpleBarChart({
    super.key,
    required this.points,
    required this.formatValue,
    this.height = 180,
  });

  final List<ChartPoint> points;

  /// Formats axis values, e.g. money.
  final String Function(int) formatValue;
  final double height;

  @override
  State<SimpleBarChart> createState() => _SimpleBarChartState();
}

class _SimpleBarChartState extends State<SimpleBarChart> {
  int? _selected;

  @override
  void didUpdateWidget(SimpleBarChart old) {
    super.didUpdateWidget(old);
    if (old.points.length != widget.points.length) _selected = null;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final pts = widget.points;
    return _ChartFrame(
      height: widget.height,
      tooltip: _selected == null ? null : pts[_selected!].tooltip,
      builder: (size) {
        final layout = _BarLayout(pts.length, size);
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (d) => setState(() {
            final i = layout.indexAt(d.localPosition.dx);
            _selected = (i == _selected) ? null : i;
          }),
          onHorizontalDragUpdate: (d) =>
              setState(() => _selected = layout.indexAt(d.localPosition.dx)),
          child: CustomPaint(
            size: size,
            painter: _BarPainter(
              points: pts,
              selected: _selected,
              layout: layout,
              barColor: scheme.primary,
              dimColor: scheme.primary.withValues(alpha: 0.45),
              gridColor: scheme.outlineVariant.withValues(alpha: 0.6),
              baselineColor: scheme.outline,
              labelStyle: text.labelSmall!.copyWith(
                color: scheme.onSurfaceVariant,
              ),
              formatValue: widget.formatValue,
            ),
          ),
        );
      },
    );
  }
}

/// Single-series line chart with point markers. Tap near a point to see it.
class SimpleLineChart extends StatefulWidget {
  const SimpleLineChart({
    super.key,
    required this.points,
    required this.formatValue,
    this.height = 160,
  });

  final List<ChartPoint> points;
  final String Function(int) formatValue;
  final double height;

  @override
  State<SimpleLineChart> createState() => _SimpleLineChartState();
}

class _SimpleLineChartState extends State<SimpleLineChart> {
  int? _selected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final pts = widget.points;
    return _ChartFrame(
      height: widget.height,
      tooltip: _selected == null ? null : pts[_selected!].tooltip,
      builder: (size) {
        final layout = _LineLayout(pts, size);
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (d) =>
              setState(() => _selected = layout.nearest(d.localPosition.dx)),
          onHorizontalDragUpdate: (d) =>
              setState(() => _selected = layout.nearest(d.localPosition.dx)),
          child: CustomPaint(
            size: size,
            painter: _LinePainter(
              points: pts,
              selected: _selected,
              layout: layout,
              lineColor: scheme.primary,
              surface: Theme.of(context).cardTheme.color ?? scheme.surface,
              gridColor: scheme.outlineVariant.withValues(alpha: 0.6),
              crosshairColor: scheme.outline,
              labelStyle: text.labelSmall!.copyWith(
                color: scheme.onSurfaceVariant,
              ),
              formatValue: widget.formatValue,
            ),
          ),
        );
      },
    );
  }
}

/// Tooltip line above a fixed-height plot area.
class _ChartFrame extends StatelessWidget {
  const _ChartFrame({
    required this.height,
    required this.tooltip,
    required this.builder,
  });

  final double height;
  final String? tooltip;
  final Widget Function(Size size) builder;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 22,
          child: Text(
            tooltip ?? context.l10n.tapChartHint,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: tooltip == null
                ? text.bodySmall?.copyWith(color: scheme.onSurfaceVariant)
                : text.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: height,
          width: double.infinity,
          child: LayoutBuilder(
            builder: (context, c) => builder(Size(c.maxWidth, c.maxHeight)),
          ),
        ),
      ],
    );
  }
}

// Plot geometry shared by both charts.
const double _leftAxis = 44; // room for y labels
const double _bottomAxis = 20; // room for x labels
const double _top = 6;

/// "Nice" axis maximum at least [v] (1, 1.5, 2, 2.5, 3, 4, 5, 6, 8 or 10
/// x a power of ten) so the tallest bar uses most of the height. All steps
/// are even, so the halfway gridline is a round number too.
int _niceMax(int v) {
  if (v <= 0) return 1;
  final exp = math.pow(10, (math.log(v) / math.ln10).floor()).toInt();
  if (exp < 10) return v + v % 2;
  for (final m in [10, 15, 20, 25, 30, 40, 50, 60, 80, 100]) {
    if (m * exp ~/ 10 >= v) return m * exp ~/ 10;
  }
  return 10 * exp;
}

void _drawGrid(
  Canvas canvas,
  Size size,
  int maxValue,
  Color gridColor,
  TextStyle labelStyle,
  String Function(int) format, {
  int minValue = 0,
}) {
  final plotH = size.height - _bottomAxis - _top;
  final grid = Paint()
    ..color = gridColor
    ..strokeWidth = 1;
  for (var i = 1; i <= 2; i++) {
    final v = minValue + (maxValue - minValue) * i ~/ 2;
    final y = _top + plotH - plotH * i / 2;
    canvas.drawLine(Offset(_leftAxis, y), Offset(size.width, y), grid);
    _text(
      canvas,
      format(v),
      Offset(_leftAxis - 6, y),
      labelStyle,
      align: TextAlign.right,
    );
  }
}

void _text(
  Canvas canvas,
  String s,
  Offset anchor,
  TextStyle style, {
  TextAlign align = TextAlign.center,
}) {
  final tp = TextPainter(
    text: TextSpan(text: s, style: style),
    textDirection: TextDirection.ltr,
    maxLines: 1,
  )..layout();
  final dx = switch (align) {
    TextAlign.right => anchor.dx - tp.width,
    TextAlign.left => anchor.dx,
    _ => anchor.dx - tp.width / 2,
  };
  tp.paint(canvas, Offset(dx, anchor.dy - tp.height / 2));
}

/// Which x labels to draw so they never collide: first, last, and a few
/// evenly spaced ones between.
List<int> _labelIndexes(int n, double width) {
  if (n == 0) return const [];
  final maxLabels = math.max(2, (width / 64).floor());
  if (n <= maxLabels) return List.generate(n, (i) => i);
  final step = (n - 1) / (maxLabels - 1);
  return {for (var k = 0; k < maxLabels; k++) (k * step).round()}.toList();
}

class _BarLayout {
  _BarLayout(this.n, this.size);

  final int n;
  final Size size;

  double get plotW => size.width - _leftAxis;
  double get slot => n == 0 ? 0 : plotW / n;

  /// Bars stay thin: at most 60% of the slot and 28px wide, minus the gap.
  double get barW => math.max(1, math.min(slot * 0.6, 28) - 2);

  double centerX(int i) => _leftAxis + slot * (i + 0.5);

  int? indexAt(double dx) {
    if (n == 0 || dx < _leftAxis) return null;
    return ((dx - _leftAxis) / slot).floor().clamp(0, n - 1);
  }
}

class _BarPainter extends CustomPainter {
  _BarPainter({
    required this.points,
    required this.selected,
    required this.layout,
    required this.barColor,
    required this.dimColor,
    required this.gridColor,
    required this.baselineColor,
    required this.labelStyle,
    required this.formatValue,
  });

  final List<ChartPoint> points;
  final int? selected;
  final _BarLayout layout;
  final Color barColor;
  final Color dimColor;
  final Color gridColor;
  final Color baselineColor;
  final TextStyle labelStyle;
  final String Function(int) formatValue;

  @override
  void paint(Canvas canvas, Size size) {
    final maxV = _niceMax(points.fold(0, (m, p) => math.max(m, p.value)));
    final plotH = size.height - _bottomAxis - _top;
    final baseY = _top + plotH;
    _drawGrid(canvas, size, maxV, gridColor, labelStyle, formatValue);

    for (var i = 0; i < points.length; i++) {
      final v = points[i].value;
      if (v <= 0) continue;
      final h = math.max(2.0, plotH * v / maxV);
      final cx = layout.centerX(i);
      final rect = Rect.fromLTWH(
        cx - layout.barW / 2,
        baseY - h,
        layout.barW,
        h,
      );
      final r = Radius.circular(math.min(4, layout.barW / 2));
      final paint = Paint()
        ..color = (selected == null || selected == i) ? barColor : dimColor;
      canvas.drawRRect(
        RRect.fromRectAndCorners(rect, topLeft: r, topRight: r),
        paint,
      );
    }

    canvas.drawLine(
      Offset(_leftAxis, baseY),
      Offset(size.width, baseY),
      Paint()
        ..color = baselineColor
        ..strokeWidth = 1,
    );
    _text(
      canvas,
      formatValue(0),
      Offset(_leftAxis - 6, baseY),
      labelStyle,
      align: TextAlign.right,
    );
    for (final i in _labelIndexes(points.length, layout.plotW)) {
      _text(
        canvas,
        points[i].label,
        Offset(layout.centerX(i), baseY + _bottomAxis / 2 + 2),
        labelStyle,
      );
    }
  }

  @override
  bool shouldRepaint(_BarPainter old) =>
      old.points != points ||
      old.selected != selected ||
      old.barColor != barColor;
}

class _LineLayout {
  _LineLayout(this.points, this.size) {
    final values = points.map((p) => p.value);
    final lo = values.isEmpty ? 0 : values.reduce(math.min);
    final hi = values.isEmpty ? 1 : values.reduce(math.max);
    // Prices: zoom to the range but keep some headroom; never invert.
    final pad = math.max(1, ((hi - lo) * 0.25).round());
    minV = math.max(0, lo - pad);
    maxV = math.max(minV + 1, hi + pad);
  }

  final List<ChartPoint> points;
  final Size size;
  late final int minV;
  late final int maxV;

  double get plotW => size.width - _leftAxis - 12;
  double get plotH => size.height - _bottomAxis - _top;

  double x(int i) => points.length == 1
      ? _leftAxis + plotW / 2
      : _leftAxis + plotW * i / (points.length - 1);

  double y(int v) => _top + plotH - plotH * (v - minV) / (maxV - minV);

  int? nearest(double dx) {
    if (points.isEmpty) return null;
    var best = 0;
    for (var i = 1; i < points.length; i++) {
      if ((x(i) - dx).abs() < (x(best) - dx).abs()) best = i;
    }
    return best;
  }
}

class _LinePainter extends CustomPainter {
  _LinePainter({
    required this.points,
    required this.selected,
    required this.layout,
    required this.lineColor,
    required this.surface,
    required this.gridColor,
    required this.crosshairColor,
    required this.labelStyle,
    required this.formatValue,
  });

  final List<ChartPoint> points;
  final int? selected;
  final _LineLayout layout;
  final Color lineColor;
  final Color surface;
  final Color gridColor;
  final Color crosshairColor;
  final TextStyle labelStyle;
  final String Function(int) formatValue;

  @override
  void paint(Canvas canvas, Size size) {
    final l = layout;
    _drawGrid(
      canvas,
      size,
      l.maxV,
      gridColor,
      labelStyle,
      formatValue,
      minValue: l.minV,
    );
    final baseY = _top + l.plotH;
    _text(
      canvas,
      formatValue(l.minV),
      Offset(_leftAxis - 6, baseY),
      labelStyle,
      align: TextAlign.right,
    );

    if (selected != null) {
      canvas.drawLine(
        Offset(l.x(selected!), _top),
        Offset(l.x(selected!), baseY),
        Paint()
          ..color = crosshairColor
          ..strokeWidth = 1,
      );
    }

    final path = Path();
    for (var i = 0; i < points.length; i++) {
      final o = Offset(l.x(i), l.y(points[i].value));
      i == 0 ? path.moveTo(o.dx, o.dy) : path.lineTo(o.dx, o.dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = lineColor
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );

    // 8px markers with a 2px surface ring so overlapping marks stay distinct.
    for (var i = 0; i < points.length; i++) {
      final o = Offset(l.x(i), l.y(points[i].value));
      final r = i == selected ? 6.0 : 4.0;
      canvas.drawCircle(o, r + 2, Paint()..color = surface);
      canvas.drawCircle(o, r, Paint()..color = lineColor);
    }

    for (final i in _labelIndexes(points.length, l.plotW)) {
      _text(
        canvas,
        points[i].label,
        Offset(l.x(i), baseY + _bottomAxis / 2 + 2),
        labelStyle,
      );
    }
  }

  @override
  bool shouldRepaint(_LinePainter old) =>
      old.points != points ||
      old.selected != selected ||
      old.lineColor != lineColor;
}
