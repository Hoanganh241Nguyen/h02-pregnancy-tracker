// Gentle ambient motion for the large clay illustrations.
//
// The artwork is a single raster per illustration, so parts are moved by
// deforming a small mesh (the same technique as BabyStageMotion) plus an
// optional whole-image sway. Motion is decorative only: it pauses off-screen,
// in the background, under TickerMode(false), and when the platform asks to
// reduce motion, and every cycle ends at the exact still pose.
import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';

import 'theme.dart';

/// Smooth bump between [start] and [end] with zero velocity at both ends.
double motionPulse(double t, double start, double end) {
  if (t <= start || t >= end) return 0;
  final a = math.sin(math.pi * (t - start) / (end - start));
  return a * a;
}

/// One deformable region. Coordinates are in a 418-unit square that maps to
/// the artwork's full size, whatever its pixel size.
class MotionPin {
  const MotionPin(this.x, this.y, this.rx, this.ry, this.channel,
      {this.dx = 0,
      this.dy = 0,
      this.angle = 0,
      this.scale = 0,
      double? px,
      double? py})
      : px = px ?? x,
        py = py ?? y;
  final double x, y, rx, ry, dx, dy, angle, scale, px, py;
  final int channel;

  double weight(double u, double v) {
    final a = (u - x) / rx;
    final b = (v - y) / ry;
    final distance = math.sqrt(a * a + b * b);
    if (distance >= 1) return 0;
    if (distance <= .43) return 1;
    final t = (1 - distance) / .57;
    return t * t * (3 - 2 * t);
  }

  Offset displacement(double u, double v) {
    final a = u - px, b = v - py;
    final c = math.cos(angle), s = math.sin(angle);
    return Offset(
        dx + a * c - b * s - a + a * scale, dy + a * s + b * c - b + b * scale);
  }
}

typedef MotionSignal = double Function(double t);

/// A motion recipe for one illustration.
class ClayRig {
  const ClayRig({
    required this.cycle,
    this.repeats = 1,
    this.gap = Duration.zero,
    this.pins = const [],
    this.signals = const [],
    this.sway = 0,
    this.bob = 0,
    this.swayPivot = Alignment.bottomCenter,
  });

  /// One movement, played [repeats] times per shared beat with [gap]
  /// between plays.
  final Duration cycle, gap;
  final int repeats;
  final List<MotionPin> pins;

  /// signals[i] drives every pin on channel i.
  final List<MotionSignal> signals;

  /// Whole-image rotation amplitude in radians, and lift as a fraction of
  /// the size. Both return to zero at the end of every cycle.
  final double sway, bob;
  final Alignment swayPivot;

  bool get hasMesh => pins.isNotEmpty;

  /// Time from the first play's start to the last play's end.
  Duration get span => cycle * repeats + gap * (repeats - 1);

  /// Every illustration starts on a shared beat so that a scene with several
  /// moving pieces still has a common still moment at the end of each beat.
  static const beat = Duration(milliseconds: 6000);
  static const stillWindow = Duration(milliseconds: 600);

  double swayAt(double t) =>
      sway == 0 ? 0 : sway * math.sin(2 * math.pi * t) * motionPulse(t, 0, 1);
  double bobAt(double t) => bob == 0 ? 0 : bob * motionPulse(t, 0, 1);

  // ---- Recipes -----------------------------------------------------------

  /// Pregnant mother: slow breath through chest and bump, a slight head
  /// tilt, the upper hand stroking the bump, two heart beats and a leaf sway.
  static final mother = ClayRig(
    cycle: const Duration(milliseconds: 4600),
    pins: const [
      // 0 breath
      MotionPin(300, 335, 95, 78, 0, scale: .018, dy: -1.2),
      MotionPin(268, 248, 72, 44, 0, dy: -1.8),
      // 1 head
      MotionPin(242, 128, 98, 96, 1, angle: .028, px: 258, py: 222),
      // 2 hand on bump
      MotionPin(330, 290, 44, 28, 2, dx: 3),
      // 3 hearts
      MotionPin(352, 128, 44, 42, 3, scale: .075, dy: -2.5),
      MotionPin(340, 196, 26, 24, 3, scale: .085, dy: -1.6),
      // 4 leaves
      MotionPin(72, 300, 74, 104, 4, angle: -.03, px: 165, py: 385),
    ],
    signals: [
      (t) => motionPulse(t, 0, 1),
      (t) => motionPulse(t, .12, .62) - .35 * motionPulse(t, .62, .95),
      (t) => math.sin(2 * math.pi * (t - .2) / .6) * motionPulse(t, .2, .8),
      (t) => motionPulse(t, .18, .32) + .7 * motionPulse(t, .36, .5),
      (t) => motionPulse(t, .05, .95),
    ],
  );

  /// Mother holding her newborn: a slow lullaby rock, a nuzzle towards the
  /// baby and a soft breath.
  static final skinContact = ClayRig(
    cycle: const Duration(milliseconds: 4200),
    sway: .03,
    pins: const [
      // 0 breath
      MotionPin(215, 330, 120, 72, 0, scale: .012, dy: -1),
      // 1 nuzzle
      MotionPin(185, 140, 104, 92, 1, angle: .03, px: 205, py: 232),
      MotionPin(252, 242, 58, 48, 1, dx: -1.4, dy: -1),
    ],
    signals: [
      (t) => motionPulse(t, 0, 1),
      (t) => motionPulse(t, .25, .8),
    ],
  );

  /// Hands holding a heart: a two-beat heartbeat with the rays flaring.
  static final heartInHands = ClayRig(
    cycle: const Duration(milliseconds: 1500),
    repeats: 2,
    gap: const Duration(milliseconds: 1300),
    pins: const [
      MotionPin(208, 185, 108, 104, 0, scale: .045, py: 200),
      MotionPin(210, 58, 78, 40, 0, scale: .12, dy: -4, py: 95),
    ],
    signals: [
      (t) => motionPulse(t, .02, .42) + .65 * motionPulse(t, .48, .9),
    ],
  );

  /// Any illustration without its own rig: a soft lift and settle.
  static const gentle = ClayRig(
    cycle: Duration(milliseconds: 3600),
    bob: .022,
  );

  /// Small floating cards around a hero illustration.
  static const float = ClayRig(
    cycle: Duration(milliseconds: 3400),
    bob: .07,
    sway: .045,
    swayPivot: Alignment.center,
  );

  static ClayRig forArt(Clay art) => switch (art) {
        Clay.mother => mother,
        Clay.skinContact => skinContact,
        Clay.postpartumMood => heartInHands,
        _ => gentle,
      };
}

/// A clay illustration with gentle looping motion. Falls back to the plain
/// static artwork whenever motion should not run.
class ClayMotion extends StatefulWidget {
  const ClayMotion(
    this.art, {
    super.key,
    required this.size,
    this.rig,
    this.delay = Duration.zero,
    this.semanticLabel,
    this.frame,
  });

  final Clay art;
  final double size;
  final ClayRig? rig;

  /// Optional surround (e.g. a floating card) that moves with the art.
  final Widget Function(Widget art)? frame;

  /// Start offset inside each shared beat, so neighbours do not move in
  /// unison. delay + rig.span must fit in beat - stillWindow.
  final Duration delay;
  final String? semanticLabel;

  /// Restarts the shared beat grid on the next play (tests only).
  @visibleForTesting
  static void debugResetBeat() => _ClayMotionState._origin = null;

  @override
  State<ClayMotion> createState() => _ClayMotionState();
}

class _ClayMotionState extends State<ClayMotion>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  final _key = GlobalKey();
  late AnimationController _clock;
  late ClayRig _rig;
  _Mesh? _mesh;
  Timer? _rest;
  ImageStream? _stream;
  String? _path;
  ImageStreamListener? _listener;
  ImageInfo? _image;
  ScrollPosition? _scroll;
  bool _reduceMotion = false,
      _tickerEnabled = true,
      _foreground = true,
      _visible = false,
      _visibilityQueued = false;
  int _playsLeft = 0;

  /// Shared origin of the beat grid, in frame time.
  static Duration? _origin;

  @override
  void initState() {
    super.initState();
    _rig = widget.rig ?? ClayRig.forArt(widget.art);
    _mesh = _rig.hasMesh ? _Mesh(_rig) : null;
    _foreground = WidgetsBinding.instance.lifecycleState == null ||
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
    _clock = AnimationController(vsync: this, duration: _rig.cycle)
      ..addStatusListener(_onStatus);
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    _tickerEnabled = TickerMode.valuesOf(context).enabled;
    final next = Scrollable.maybeOf(context)?.position;
    if (_scroll != next) {
      _scroll?.removeListener(_queueVisibility);
      _scroll = next;
      _scroll?.addListener(_queueVisibility);
    }
    if (_stream == null) _load();
    if (!_canPlay) _stop();
    _queueVisibility();
  }

  @override
  void didUpdateWidget(covariant ClayMotion old) {
    super.didUpdateWidget(old);
    final rig = widget.rig ?? ClayRig.forArt(widget.art);
    if (old.art != widget.art || !identical(rig, _rig)) {
      _stop();
      _rig = rig;
      _mesh = _rig.hasMesh ? _Mesh(_rig) : null;
      _clock.duration = _rig.cycle;
      if (old.art != widget.art) _load();
    } else if (_path != widget.art.assetPath) {
      _load();
    }
    _queueVisibility();
  }

  void _load() {
    if (_listener != null) _stream?.removeListener(_listener!);
    _image?.dispose();
    _image = null;
    _path = widget.art.assetPath;
    _stream = AssetImage(_path!)
        .resolve(createLocalImageConfiguration(context));
    _listener = ImageStreamListener((image, _) {
      if (!mounted) {
        image.dispose();
        return;
      }
      setState(() {
        _image?.dispose();
        _image = image;
      });
      _queueVisibility();
    }, onError: (Object _, StackTrace? __) => _stop());
    _stream!.addListener(_listener!);
  }

  bool get _canPlay =>
      mounted &&
      !_reduceMotion &&
      _tickerEnabled &&
      _foreground &&
      _visible &&
      _image != null;

  void _onStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed || !_canPlay) return;
    if (--_playsLeft > 0) {
      _schedule(_rig.gap);
    } else {
      _schedule(_untilNextBeat());
    }
  }

  Duration _phase() {
    final now = SchedulerBinding.instance.currentSystemFrameTimeStamp;
    final origin = _origin ??= now;
    final elapsed = (now - origin).inMicroseconds;
    final beat = ClayRig.beat.inMicroseconds;
    return Duration(microseconds: elapsed < 0 ? 0 : elapsed % beat);
  }

  Duration _untilNextBeat() {
    _playsLeft = _rig.repeats;
    return ClayRig.beat - _phase() + widget.delay;
  }

  void _schedule(Duration wait) {
    _rest?.cancel();
    if (wait <= Duration.zero) {
      _rest = null;
      _clock.forward(from: 0);
      return;
    }
    _rest = Timer(wait, () {
      _rest = null;
      if (_canPlay) _clock.forward(from: 0);
    });
  }

  void _start() {
    if (!_canPlay || _clock.isAnimating || _rest != null) return;
    // Join the current beat only if this play still ends before the shared
    // still window; otherwise wait for the next beat.
    final phase = _phase();
    final begin = phase > widget.delay ? phase : widget.delay;
    if (begin + _rig.span <= ClayRig.beat - ClayRig.stillWindow) {
      _playsLeft = _rig.repeats;
      _schedule(widget.delay - phase);
    } else {
      _schedule(_untilNextBeat());
    }
  }

  void _stop() {
    _rest?.cancel();
    _rest = null;
    _clock.stop();
    if (_clock.value != 0) _clock.value = 0;
  }

  void _queueVisibility() {
    if (_visibilityQueued || !mounted) return;
    _visibilityQueued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _visibilityQueued = false;
      if (!mounted) return;
      final box = _key.currentContext?.findRenderObject();
      var current = false;
      if (box is RenderBox && box.attached && box.hasSize) {
        final viewport = RenderAbstractViewport.maybeOf(box);
        if (viewport is RenderBox) {
          final vb = viewport as RenderBox;
          if (!vb.hasSize || !vb.attached) return;
          final rect = box.localToGlobal(Offset.zero, ancestor: vb) & box.size;
          final seen = rect.intersect(Offset.zero & vb.size);
          current = !seen.isEmpty &&
              seen.height >= box.size.height * .42 &&
              seen.width >= box.size.width * .42;
        } else {
          current = true;
        }
      }
      _visible = current;
      _canPlay ? _start() : _stop();
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    _foreground ? _queueVisibility() : _stop();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scroll?.removeListener(_queueVisibility);
    if (_listener != null) _stream?.removeListener(_listener!);
    _rest?.cancel();
    _clock.removeStatusListener(_onStatus);
    _clock.dispose();
    _image?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_path != null && _path != widget.art.assetPath) {
      // The theme changed: reload the recoloured art for the mesh.
      _path = widget.art.assetPath;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _load();
      });
    }
    final image = _image?.image;
    Widget wrap(Widget art) => widget.frame?.call(art) ?? art;
    final still = ClayArt(widget.art,
        size: widget.size, semanticLabel: widget.semanticLabel);
    if (image == null || _reduceMotion) {
      return KeyedSubtree(key: _key, child: wrap(still));
    }
    final mesh = _mesh;
    final body = SizedBox.square(
      dimension: widget.size,
      child: mesh == null
          ? Image.asset(widget.art.assetPath,
              fit: BoxFit.contain, filterQuality: FilterQuality.high)
          : CustomPaint(
              key: const ValueKey('clay-motion-painter'),
              painter: _MeshPainter(image: image, mesh: mesh, clock: _clock),
            ),
    );
    return Semantics(
      image: widget.semanticLabel != null,
      label: widget.semanticLabel,
      child: RepaintBoundary(
        key: _key,
        child: AnimatedBuilder(
          animation: _clock,
          child: wrap(ExcludeSemantics(child: body)),
          builder: (context, child) {
            final t = _clock.value;
            final lift = _rig.bobAt(t) * widget.size;
            final angle = _rig.swayAt(t);
            if (lift == 0 && angle == 0) return child!;
            return Transform.translate(
              offset: Offset(0, -lift),
              child: Transform.rotate(
                  angle: angle, alignment: _rig.swayPivot, child: child),
            );
          },
        ),
      ),
    );
  }
}

/// Fixed-topology mesh; pin weights are computed once per rig.
class _Mesh {
  _Mesh(this.rig) {
    const side = cells + 1;
    final channels = rig.signals.length;
    uv = Float32List(side * side * 2);
    offsets = List.generate(channels, (_) => Float32List(uv.length));
    positions = Float32List(uv.length);
    texture = Float32List(uv.length);
    indices = Uint16List(cells * cells * 6);
    for (var y = 0; y < side; y++) {
      for (var x = 0; x < side; x++) {
        final i = (y * side + x) * 2;
        final u = x / cells * 418;
        final v = y / cells * 418;
        uv[i] = u / 418;
        uv[i + 1] = v / 418;
        for (final pin in rig.pins) {
          if (pin.channel >= channels) continue;
          final w = pin.weight(u, v);
          if (w == 0) continue;
          final d = pin.displacement(u, v);
          offsets[pin.channel][i] += w * d.dx / 418;
          offsets[pin.channel][i + 1] += w * d.dy / 418;
        }
      }
    }
    var at = 0;
    for (var y = 0; y < cells; y++) {
      for (var x = 0; x < cells; x++) {
        final i = y * side + x;
        indices.setAll(at, [i, i + 1, i + side, i + 1, i + side + 1, i + side]);
        at += 6;
      }
    }
  }

  static const cells = 32;
  final ClayRig rig;
  late final Float32List uv, positions, texture;
  late final List<Float32List> offsets;
  late final Uint16List indices;

  ui.Vertices frame(double t, Size size, ui.Image image) {
    final weights = [for (final s in rig.signals) s(t)];
    for (var i = 0; i < uv.length; i += 2) {
      var x = uv[i], y = uv[i + 1];
      for (var c = 0; c < weights.length; c++) {
        final w = weights[c];
        if (w == 0) continue;
        x += offsets[c][i] * w;
        y += offsets[c][i + 1] * w;
      }
      positions[i] = x * size.width;
      positions[i + 1] = y * size.height;
      texture[i] = uv[i] * image.width;
      texture[i + 1] = uv[i + 1] * image.height;
    }
    return ui.Vertices.raw(ui.VertexMode.triangles, positions,
        textureCoordinates: texture, indices: indices);
  }
}

class _MeshPainter extends CustomPainter {
  _MeshPainter({required this.image, required this.mesh, required this.clock})
      : super(repaint: clock);

  final ui.Image image;
  final _Mesh mesh;
  final Animation<double> clock;

  static final _identity =
      Float64List.fromList([1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1]);

  late final _paint = Paint()
    ..filterQuality = FilterQuality.medium
    ..shader = ui.ImageShader(image, TileMode.clamp, TileMode.clamp, _identity,
        filterQuality: FilterQuality.medium);

  @override
  void paint(Canvas canvas, Size size) {
    final frame = mesh.frame(clock.value, size, image);
    canvas.drawVertices(frame, BlendMode.modulate, _paint);
    frame.dispose();
  }

  @override
  bool shouldRepaint(covariant _MeshPainter old) =>
      old.image != image || old.mesh != mesh || old.clock != clock;
}
