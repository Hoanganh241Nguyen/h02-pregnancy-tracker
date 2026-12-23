// One-shot motion that answers a user action: a pop, hop, tick or shake on
// the touched illustration, a small heart burst for milestones, and a staged
// entrance for grids. Each plays once per trigger, then stays still, and is
// skipped entirely when the platform asks to reduce motion.
import 'dart:math' as math;

import 'package:flutter/material.dart';

enum PopStyle {
  /// Grows and settles, for a selection.
  pop,

  /// Jumps and lands with a soft squash, for "one more".
  hop,

  /// Small clock-like wiggle, for a running timer.
  tick,

  /// Side-to-side shake, for a rejected entry.
  shake,
}

typedef TriggerTest = bool Function(Object? previous, Object? current);

/// Plays only when an int trigger goes up (undo stays still).
bool triggerIncreased(Object? previous, Object? current) =>
    previous is num && current is num && current > previous;

/// Plays when the trigger becomes a non-null value.
bool triggerSet(Object? previous, Object? current) => current != null;

abstract class _TriggeredState<T extends StatefulWidget> extends State<T>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller =
      AnimationController(vsync: this, duration: duration);

  Duration get duration;
  Object? triggerOf(T widget);
  TriggerTest? testOf(T widget);

  @override
  void didUpdateWidget(covariant T old) {
    super.didUpdateWidget(old);
    final before = triggerOf(old), now = triggerOf(widget);
    if (before == now) return;
    if (!(testOf(widget)?.call(before, now) ?? true)) return;
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) return;
    controller.forward(from: 0);
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
}

/// Animates [child] once each time [trigger] changes (and [when] agrees).
class ClayPop extends StatefulWidget {
  const ClayPop({
    super.key,
    required this.trigger,
    required this.child,
    this.style = PopStyle.pop,
    this.when,
  });

  final Object? trigger;
  final Widget child;
  final PopStyle style;
  final TriggerTest? when;

  static Duration durationOf(PopStyle style) => switch (style) {
        PopStyle.pop => const Duration(milliseconds: 420),
        PopStyle.hop => const Duration(milliseconds: 560),
        PopStyle.tick => const Duration(milliseconds: 380),
        PopStyle.shake => const Duration(milliseconds: 460),
      };

  @override
  State<ClayPop> createState() => _ClayPopState();
}

class _ClayPopState extends _TriggeredState<ClayPop> {
  @override
  Duration get duration => ClayPop.durationOf(widget.style);
  @override
  Object? triggerOf(ClayPop w) => w.trigger;
  @override
  TriggerTest? testOf(ClayPop w) => w.when;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: controller,
        child: widget.child,
        builder: (context, child) {
          final t = controller.value;
          if (t == 0 || t == 1) return child!;
          return _transform(widget.style, t, child!);
        },
      );

  static Widget _transform(PopStyle style, double t, Widget child) {
    switch (style) {
      case PopStyle.pop:
        // Up to +18%, a small dip below rest, then still.
        final s = t < .55
            ? 1 + .18 * math.sin(math.pi * t / .55)
            : 1 - .05 * math.sin(math.pi * (t - .55) / .45);
        return Transform.scale(scale: s, child: child);
      case PopStyle.hop:
        // Rise for 60% of the time, then a soft squash on landing.
        final air = t < .6 ? 4 * (t / .6) * (1 - t / .6) : 0.0;
        final land = t >= .6 ? math.sin(math.pi * (t - .6) / .4) : 0.0;
        return FractionalTranslation(
          translation: Offset(0, -.22 * air),
          child: Transform(
            alignment: Alignment.bottomCenter,
            transform: Matrix4.diagonal3Values(
                1 + .08 * land - .03 * air, 1 - .1 * land + .05 * air, 1),
            child: child,
          ),
        );
      case PopStyle.tick:
        return Transform.rotate(
            angle: .07 * math.sin(2 * math.pi * 2 * t) * (1 - t), child: child);
      case PopStyle.shake:
        return Transform.translate(
            offset: Offset(11 * math.sin(2 * math.pi * 4 * t) * (1 - t), 0),
            child: child);
    }
  }
}

/// Small hearts that rise out of [child] once each time [trigger] changes.
class HeartBurst extends StatefulWidget {
  const HeartBurst({
    super.key,
    required this.trigger,
    required this.child,
    this.when,
    this.count = 3,
    this.spread = 1,
  });

  final Object? trigger;
  final Widget child;
  final TriggerTest? when;

  /// Number of hearts; a milestone uses more and a wider [spread].
  final int count;
  final double spread;

  @override
  State<HeartBurst> createState() => _HeartBurstState();
}

class _HeartBurstState extends _TriggeredState<HeartBurst> {
  static const _colors = [Color(0xFFE5679F), Color(0xFFA776D0), coralHeart];
  static const coralHeart = Color(0xFFF08AA8);

  @override
  Duration get duration =>
      Duration(milliseconds: widget.count > 4 ? 1300 : 900);
  @override
  Object? triggerOf(HeartBurst w) => w.trigger;
  @override
  TriggerTest? testOf(HeartBurst w) => w.when;

  @override
  Widget build(BuildContext context) => Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          widget.child,
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: controller,
                builder: (context, _) {
                  final t = controller.value;
                  if (t == 0 || t == 1) return const SizedBox.shrink();
                  return Stack(
                      key: const ValueKey('heart-burst'),
                      clipBehavior: Clip.none,
                      alignment: Alignment.center,
                      children: [
                        for (var i = 0; i < widget.count; i++) _heart(i, t),
                      ]);
                },
              ),
            ),
          ),
        ],
      );

  Widget _heart(int i, double t) {
    final n = widget.count;
    // Fan out above the art, each heart slightly later than the last.
    final start = i / n * .25;
    final p = ((t - start) / (1 - start)).clamp(0.0, 1.0);
    final angle = -math.pi / 2 + (i - (n - 1) / 2) * (.55 / math.max(1, n / 3));
    final reach = 48.0 * widget.spread * Curves.easeOutCubic.transform(p);
    final fade = p < .2 ? p / .2 : 1 - Curves.easeIn.transform((p - .2) / .8);
    return Transform.translate(
      offset: Offset(math.cos(angle) * reach, math.sin(angle) * reach - 10 * p),
      child: Opacity(
        opacity: fade.clamp(0.0, 1.0),
        child: Transform.scale(
          scale: .6 + .5 * math.sin(math.pi * p),
          child: Icon(Icons.favorite_rounded,
              size: 18, color: _colors[i % _colors.length]),
        ),
      ),
    );
  }
}

/// Fades and lifts a grid item into place, staggered by [index], each time
/// its screen becomes active (first build, or its tab's TickerMode turning
/// back on). Rebuilds in between keep it in place.
class StaggeredEntrance extends StatefulWidget {
  const StaggeredEntrance(
      {super.key, required this.index, required this.child});

  final int index;
  final Widget child;

  static const step = Duration(milliseconds: 45);
  static const each = Duration(milliseconds: 320);
  static const maxStagger = 10;

  @override
  State<StaggeredEntrance> createState() => _StaggeredEntranceState();
}

class _StaggeredEntranceState extends State<StaggeredEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _value;
  bool? _active;

  @override
  void initState() {
    super.initState();
    final delay = StaggeredEntrance.step *
        math.min(widget.index, StaggeredEntrance.maxStagger);
    final total = delay + StaggeredEntrance.each;
    _controller = AnimationController(vsync: this, duration: total, value: 1);
    _value = CurvedAnimation(
        parent: _controller,
        curve: Interval(delay.inMicroseconds / total.inMicroseconds, 1,
            curve: Curves.easeOutCubic));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final active = TickerMode.valuesOf(context).enabled;
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (active && _active != true && !still) {
      _controller.forward(from: 0);
    } else if (!active || still) {
      _controller.value = 1;
    }
    _active = active;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _value,
        child: widget.child,
        builder: (context, child) {
          final v = _value.value;
          if (v == 1) return child!;
          return Opacity(
              opacity: v,
              child: Transform.translate(
                  offset: Offset(0, 16 * (1 - v)), child: child));
        },
      );
}
