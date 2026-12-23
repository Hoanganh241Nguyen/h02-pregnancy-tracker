import 'dart:math' as math;
import 'package:flutter/material.dart';

/// A quiet, one-shot celebration for the estimated due-date milestone.
///
/// Only the decorative hero layer repaints. No timers, audio, added assets,
/// package dependencies, input interception, or health/birth state updates.
class DueDateFireworks extends StatefulWidget {
  static const duration = Duration(milliseconds: 3800);
  const DueDateFireworks({super.key});

  @override
  State<DueDateFireworks> createState() => _DueDateFireworksState();
}

class _DueDateFireworksState extends State<DueDateFireworks>
    with SingleTickerProviderStateMixin {
  late final AnimationController _motion = AnimationController(
    vsync: this,
    duration: DueDateFireworks.duration,
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion) {
      // Reduced-motion mode uses the same calm static artwork as the end.
      _motion.stop();
      _motion.value = 1;
      _started = true;
    } else if (!_started) {
      _started = true;
      _motion.forward();
    }
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: IgnorePointer(
          child: RepaintBoundary(
            key: const ValueKey('due-date-fireworks-layer'),
            child: CustomPaint(
              key: const ValueKey('due-date-fireworks-paint'),
              painter: DueDateFireworksPainter(_motion),
              child: const SizedBox.expand(),
            ),
          ),
        ),
      );
}

/// Fixed seeds and relative positions keep the particles deterministic and
/// visually consistent on phones of all widths. The central mom art sits
/// above this canvas; text and action buttons are outside it.
class DueDateFireworksPainter extends CustomPainter {
  final Animation<double> progress;
  DueDateFireworksPainter(this.progress) : super(repaint: progress);

  static const _palette = [
    Color(0xFF955BCF), // lavender
    Color(0xFFE16D9D), // rose
    Color(0xFFF3B54D), // honey gold
    Color(0xFFB08CE6), // lilac
    Color(0xFFEF8AB3), // soft pink
  ];

  // (launch time, fraction x, fraction y, outer radius, starting color).
  static const _bursts = [
    (0.14, .17, .31, 49.0, 0),
    (0.38, .83, .26, 49.0, 1),
    (0.96, .35, .20, 35.0, 2),
    (1.30, .86, .50, 40.0, 3),
    (1.68, .14, .52, 42.0, 1),
    (2.04, .74, .19, 34.0, 2),
  ];
  static const _rise = .42;
  static const _burstLife = 1.27;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final scale = math.min(size.width / 320, size.height / 190);
    final elapsed = progress.value.clamp(0.0, 1.0) * 3.8;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    _restingStars(canvas, size, scale);

    if (progress.value < 1) {
      for (var i = 0; i < _bursts.length; i++) {
        final burst = _bursts[i];
        final local = elapsed - burst.$1;
        if (local < 0 || local > _rise + _burstLife) continue;
        final target = Offset(size.width * burst.$2, size.height * burst.$3);
        final color = _palette[burst.$5];
        if (local < _rise) {
          _rocket(canvas, size, target, local / _rise, scale, color, i);
        } else {
          _explosion(
            canvas,
            target,
            (local - _rise) / _burstLife,
            burst.$4 * scale,
            scale,
            burst.$5,
            i,
          );
        }
      }
    }
    canvas.restore();
  }

  void _restingStars(Canvas canvas, Size size, double scale) {
    final paint = Paint();
    for (var i = 0; i < 19; i++) {
      final angle = i * 2.399963;
      final r = (44 + i % 4 * 13) * scale;
      final point = Offset(
        size.width / 2 + math.cos(angle) * r * 1.62,
        size.height / 2 + math.sin(angle) * r,
      );
      paint.color = _palette[i % _palette.length].withValues(alpha: .24);
      if (i % 3 == 0) {
        _diamond(canvas, point, 4.6 * scale, paint);
      } else {
        canvas.drawCircle(point, 2.2 * scale, paint);
      }
    }
  }

  void _rocket(
    Canvas canvas,
    Size size,
    Offset target,
    double t,
    double scale,
    Color color,
    int index,
  ) {
    final side = index.isEven ? -1.0 : 1.0;
    final start = Offset(
      (target.dx + side * 15 * scale).clamp(0.0, size.width),
      size.height * .94,
    );
    Offset position(double v) {
      final eased = Curves.easeOutCubic.transform(v.clamp(0.0, 1.0));
      final base = Offset.lerp(start, target, eased)!;
      return base + Offset(side * math.sin(v * math.pi) * 8 * scale, 0);
    }

    final paint = Paint()..strokeCap = StrokeCap.round;
    final head = position(t);
    for (var j = 7; j >= 1; j--) {
      final a = position(t - j * .026);
      final b = position(t - (j - 1) * .026);
      paint
        ..color = color.withValues(alpha: (1 - j / 8) * .75)
        ..strokeWidth = (1 + 1.5 * (1 - j / 8)) * scale;
      canvas.drawLine(a, b, paint);
    }
    paint.color = color.withValues(alpha: .22);
    canvas.drawCircle(head, 4.8 * scale, paint);
    paint.color = color;
    _diamond(canvas, head, 3.2 * scale, paint);
  }

  void _explosion(
    Canvas canvas,
    Offset center,
    double t,
    double radius,
    double scale,
    int colorIndex,
    int seed,
  ) {
    final paint = Paint()..strokeCap = StrokeCap.round;
    final fade = (1 - t).clamp(0.0, 1.0);
    final spread = Curves.easeOutCubic.transform(t);
    for (var i = 0; i < 26; i++) {
      final inner = i >= 18;
      final count = inner ? 8 : 18;
      final angle = (i % (inner ? 8 : 18)) * math.pi * 2 / count +
          seed * .35 +
          (inner ? .19 : 0);
      final jitter = .83 + ((i * 17 + seed * 13) % 11) / 50;
      final dist = radius * jitter * (inner ? .54 : 1.0);
      final dir = Offset(math.cos(angle), math.sin(angle));
      Offset point(double v) {
        final q = v.clamp(0.0, 1.0);
        final expansion = Curves.easeOutCubic.transform(q);
        return center +
            dir * (dist * expansion) +
            Offset(0, 25 * scale * q * q);
      }

      final tip = point(t);
      // Each ray has a bright head and a soft comet trail, with staggered
      // colors. A small gravity drop makes the fireworks visibly fall.
      final tail = point(t - (.13 + (i % 3) * .026));
      final color = _palette[(colorIndex +
              (i % 5 == 0
                  ? 2
                  : i % 3 == 0
                      ? 1
                      : 0)) %
          _palette.length];
      final alpha = math.pow(fade, .68).toDouble() * (inner ? .80 : .98);
      paint
        ..color = color.withValues(alpha: alpha * .46)
        ..strokeWidth = (inner ? 2.0 : 3.1) * scale;
      canvas.drawLine(tail, tip, paint);
      paint
        ..color = color.withValues(alpha: alpha)
        ..strokeWidth = (inner ? .8 : 1.3) * scale;
      canvas.drawLine(Offset.lerp(tail, tip, .40)!, tip, paint);
      if (i % 5 == 0) {
        _diamond(
          canvas,
          tip,
          (inner ? 2.0 : 3.5) * scale * (.65 + .35 * fade),
          paint,
        );
      } else {
        canvas.drawCircle(tip, (inner ? 1.3 : 1.9) * scale, paint);
      }
      // A smaller secondary fleck following from the same burst.
      if (!inner && i % 3 == 0 && spread > .3) {
        paint.color = color.withValues(alpha: alpha * .56);
        final fleck = center +
            dir * (dist * spread * .72) +
            Offset(
              -dir.dy * 5 * scale,
              dir.dx * 5 * scale + 19 * scale * t * t,
            );
        canvas.drawCircle(fleck, 1.1 * scale, paint);
      }
    }
    // Small luminous center; no white screen flashes.
    if (t < .23) {
      paint.color = _palette[colorIndex].withValues(alpha: .45 * (1 - t / .23));
      _diamond(canvas, center, 5.2 * scale * (1 - t), paint);
    }
  }

  void _diamond(Canvas canvas, Offset p, double r, Paint paint) {
    final path = Path()
      ..moveTo(p.dx, p.dy - r)
      ..quadraticBezierTo(p.dx + r * .28, p.dy - r * .28, p.dx + r, p.dy)
      ..quadraticBezierTo(p.dx + r * .28, p.dy + r * .28, p.dx, p.dy + r)
      ..quadraticBezierTo(p.dx - r * .28, p.dy + r * .28, p.dx - r, p.dy)
      ..quadraticBezierTo(p.dx - r * .28, p.dy - r * .28, p.dx, p.dy - r)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant DueDateFireworksPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
