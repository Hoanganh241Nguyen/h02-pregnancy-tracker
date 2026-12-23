import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'theme.dart';

/// A discrete time-series with null gaps. No smoothing/interpolation of
/// unrecorded values, no clinical targets or healthy/unhealthy colors.
class MamaTrendChart extends StatefulWidget {
  final List<double?> values;
  final List<String> labels;
  final Color color;
  final String unit;
  final bool zeroBaseline;
  final bool english;
  const MamaTrendChart(
      {super.key,
      required this.values,
      required this.labels,
      required this.color,
      required this.unit,
      this.zeroBaseline = true,
      this.english = false})
      : assert(values.length == labels.length);

  @override
  State<MamaTrendChart> createState() => _MamaTrendChartState();
}

class _MamaTrendChartState extends State<MamaTrendChart> {
  int? current;
  int? get selected {
    if (current != null && current! < widget.values.length) return current;
    final i = widget.values.lastIndexWhere((v) => v != null && v.isFinite);
    return i < 0 ? null : i;
  }

  String format(double? value) => value == null || !value.isFinite
      ? '—'
      : value.toStringAsFixed(value == value.roundToDouble() ? 0 : 1);
  @override
  void didUpdateWidget(covariant MamaTrendChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.values.length != widget.values.length ||
        oldWidget.labels.join('|') != widget.labels.join('|')) current = null;
  }

  @override
  Widget build(BuildContext context) {
    final values = widget.values;
    final present =
        values.whereType<double>().where((v) => v.isFinite).toList();
    if (present.isEmpty) {
      return Padding(
          padding: const EdgeInsets.symmetric(vertical: 18),
          child: Column(children: [
            Icon(MamaIcons.report, size: 34, color: widget.color),
            const SizedBox(height: 8),
            Text(
                widget.english
                    ? 'No recorded values'
                    : 'Chưa có số liệu ghi nhận',
                textAlign: TextAlign.center,
                style:
                    TextStyle(color: muted, fontWeight: FontWeight.w600)),
          ]));
    }
    final i = selected!;
    final min = present.reduce(math.min), max = present.reduce(math.max);
    final pad =
        math.max((max - min).abs() * .25, widget.zeroBaseline ? 1.0 : .2);
    final axis = niceAxis(
        widget.zeroBaseline ? math.min(0.0, min) : min - pad, max + pad);
    // One point cannot show a trend; a zoomed axis around it reads as noise.
    final single = present.length == 1;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
              color: widget.color.withValues(alpha: .09),
              borderRadius: BorderRadius.circular(14)),
          child: Row(children: [
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(widget.labels[i],
                      style: TextStyle(color: muted, fontSize: 12)),
                  Text(
                      '${format(values[i])}${values[i] == null ? '' : ' ${widget.unit}'}',
                      key: const ValueKey('trend-selected-value'),
                      style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w900,
                          color: widget.color)),
                ])),
            Icon(MamaIcons.report, color: widget.color, size: 22),
          ])),
      const SizedBox(height: 10),
      if (single)
        Padding(
          key: const ValueKey('trend-single'),
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(MamaIcons.report, size: 18, color: widget.color),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                  widget.english
                      ? 'Add one more reading to see a trend'
                      : 'Ghi thêm 1 lần nữa để xem xu hướng',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: muted, fontWeight: FontWeight.w600)),
            ),
          ]),
        ),
      if (!single) ...[
        Semantics(
            label: '${widget.english ? 'Recorded trend' : 'Biểu đồ số liệu'}: '
                '${List.generate(values.length, (j) => '${widget.labels[j]}: ${format(values[j])} ${widget.unit}').join('; ')}',
            child: SizedBox(
                height: 150,
                child: LayoutBuilder(builder: (c, box) {
                  const left = 39.0, right = 9.0;
                  final plot = math.max(1.0, box.maxWidth - left - right);
                  void selectAt(double dx) {
                    final n = values.length;
                    if (n == 0) return;
                    final j = n == 1
                        ? 0
                        : (((dx - left) / plot) * (n - 1))
                            .round()
                            .clamp(0, n - 1)
                            .toInt();
                    setState(() => current = j);
                  }

                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapDown: (e) => selectAt(e.localPosition.dx),
                    onHorizontalDragUpdate: (e) => selectAt(e.localPosition.dx),
                    child: CustomPaint(
                      key: const ValueKey('trend-plot'),
                      painter: _TrendPainter(
                          values: values,
                          labels: widget.labels,
                          low: axis.low,
                          high: axis.high,
                          tick: axis.step,
                          color: widget.color,
                          selection: i,
                          scale: MediaQuery.textScalerOf(c).scale(1),
                          textDirection: Directionality.of(c),
                          fontFamily:
                              Theme.of(c).textTheme.bodySmall?.fontFamily),
                      size: Size.infinite,
                    ),
                  );
                }))),
        const SizedBox(height: 5),
        Text(
            widget.english
                ? 'Tap a point to inspect • gaps are unrecorded'
                : 'Chạm biểu đồ để xem • khoảng trống là ngày chưa ghi',
            style: TextStyle(fontSize: 11, color: muted),
            textAlign: TextAlign.center),
      ],
    ]);
  }
}

/// Rounds an axis range out to 1/2/5×10ⁿ steps so labels read 0, 500,
/// 1000 rather than 0, 458, 917.
({double low, double high, double step}) niceAxis(double low, double high) {
  if (!(high > low)) high = low + 1;
  final raw = (high - low) / 3;
  final magnitude =
      math.pow(10, (math.log(raw) / math.ln10).floor()).toDouble();
  final step =
      [1.0, 2.0, 5.0, 10.0].firstWhere((m) => m * magnitude >= raw - 1e-9) *
          magnitude;
  return (
    low: (low / step + 1e-9).floor() * step,
    high: (high / step - 1e-9).ceil() * step,
    step: step,
  );
}

class _TrendPainter extends CustomPainter {
  final List<double?> values;
  final List<String> labels;
  final double low, high, tick, scale;
  final Color color;
  final int selection;
  final TextDirection textDirection;
  final String? fontFamily;
  const _TrendPainter(
      {required this.values,
      required this.labels,
      required this.low,
      required this.high,
      required this.tick,
      required this.color,
      required this.selection,
      required this.scale,
      required this.textDirection,
      this.fontFamily});
  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < 50 || size.height < 50 || values.isEmpty) return;
    final r = Rect.fromLTRB(39, 10, size.width - 9, size.height - 28);
    final n = values.length;
    double x(int i) => n == 1 ? r.center.dx : r.left + r.width * i / (n - 1);
    double y(double v) => r.bottom - (v - low) / (high - low) * r.height;
    void text(String s, Offset p, {bool center = false, double maxWidth = 40}) {
      final tp = TextPainter(
          text: TextSpan(
              text: s,
              style: TextStyle(
                  color: muted,
                  fontFamily: fontFamily,
                  fontSize: (10 * scale).clamp(10.0, 13.0))),
          textDirection: textDirection,
          maxLines: 1,
          ellipsis: '…')
        ..layout(maxWidth: maxWidth);
      final dx = (center ? p.dx - tp.width / 2 : p.dx)
          .clamp(0.0, math.max(0.0, size.width - tp.width));
      tp.paint(canvas, Offset(dx.toDouble(), p.dy - tp.height / 2));
      tp.dispose();
    }

    final ticks = ((high - low) / tick).round();
    final decimals = tick >= 1 ? 0 : (tick >= .1 ? 1 : 2);
    for (int j = 0; j <= ticks; j++) {
      final val = low + tick * j, yy = y(val);
      canvas.drawLine(
          Offset(r.left, yy),
          Offset(r.right, yy),
          Paint()
            ..color = lilacBorder
            ..strokeWidth = 1);
      final label = val.abs() >= 1000
          ? '${(val / 1000).toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '')}k'
          : val.toStringAsFixed(decimals);
      text(label, Offset(0, yy), maxWidth: 36);
    }
    final labelStep = math.max(1, ((n - 1) / 3).ceil());
    for (int i = 0; i < n; i++) {
      if (i % labelStep == 0 || i == n - 1) {
        if (i != n - 1 && n - 1 - i < labelStep * .60) continue;
        text(labels[i], Offset(x(i), r.bottom + 15),
            center: true, maxWidth: 46);
      }
    }
    final activeX = x(selection);
    canvas.drawLine(
        Offset(activeX, r.top),
        Offset(activeX, r.bottom),
        Paint()
          ..color = color.withValues(alpha: .35)
          ..strokeWidth = 1.5);
    // Separate contiguous segments; missing records never become zero or join.
    final segments = <List<Offset>>[];
    var points = <Offset>[];
    for (int i = 0; i < n; i++) {
      final v = values[i];
      if (v == null || !v.isFinite) {
        if (points.isNotEmpty) segments.add(points);
        points = [];
      } else {
        points.add(Offset(x(i), y(v)));
      }
    }
    if (points.isNotEmpty) segments.add(points);
    for (final segment in segments) {
      if (segment.length > 1) {
        final line = Path()..moveTo(segment.first.dx, segment.first.dy);
        for (final p in segment.skip(1)) {
          line.lineTo(p.dx, p.dy);
        }
        final fill = Path.from(line)
          ..lineTo(segment.last.dx, r.bottom)
          ..lineTo(segment.first.dx, r.bottom)
          ..close();
        canvas.drawPath(
            fill,
            Paint()
              ..shader = LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    color.withValues(alpha: .24),
                    color.withValues(alpha: .015)
                  ]).createShader(r));
        canvas.drawPath(
            line,
            Paint()
              ..color = color
              ..strokeWidth = 3
              ..style = PaintingStyle.stroke
              ..strokeCap = StrokeCap.round
              ..strokeJoin = StrokeJoin.round);
      }
      for (final p in segment) {
        final active = (p.dx - activeX).abs() < .5;
        canvas.drawCircle(p, active ? 6 : 3.8, Paint()..color = Colors.white);
        canvas.drawCircle(
            p,
            active ? 6 : 3.8,
            Paint()
              ..color = color
              ..style = PaintingStyle.stroke
              ..strokeWidth = active ? 2.5 : 1.8);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _TrendPainter old) => true;
}
