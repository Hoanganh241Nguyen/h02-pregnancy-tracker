// A small, reusable 2-D articulated illustration rig for the original clay
// artwork. This is stylized artwork, not fetal monitoring or a simulation of
// the movements a real pregnancy should have.
import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'app_palette.dart';

enum BabyArtStage {
  early,
  first,
  second,
  third;

  static BabyArtStage? forWeek(int week) {
    if (week < 4) return null;
    if (week <= 8) return early;
    if (week <= 12) return first;
    if (week <= 27) return second;
    return third;
  }

  String get asset => MamaPalette.current.motif == PaletteMotif.none
      ? 'assets/images/baby_sizes/stage_$name.webp'
      : 'assets/images/themes/${MamaPalette.current.id}/baby_sizes/stage_$name.webp';
}

/// Only the large weekly hero opts in. The home/insights thumbnails and the
/// size comparison cards continue to use the original static artwork.
class BabyStageMotion extends StatefulWidget {
  const BabyStageMotion({
    super.key,
    required this.stage,
    required this.size,
  });

  final BabyArtStage stage;
  final double size;

  @override
  State<BabyStageMotion> createState() => _BabyStageMotionState();
}

class _BabyStageMotionState extends State<BabyStageMotion>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  static const motionDuration = Duration(milliseconds: 4800);
  static const restDuration = Duration(milliseconds: 1500);
  final _artKey = GlobalKey();
  late final AnimationController _clock;
  Timer? _rest;
  ImageStream? _stream;
  ImageStreamListener? _listener;
  ImageInfo? _image;
  ScrollPosition? _scroll;
  bool _reduceMotion = false;
  bool _tickerEnabled = true;
  bool _foreground = true;
  bool _visible = false;
  bool _visibilityQueued = false;
  late _ArtMesh _mesh;

  @override
  void initState() {
    super.initState();
    _mesh = _ArtMesh(widget.stage);
    _foreground = WidgetsBinding.instance.lifecycleState == null ||
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
    _clock = AnimationController(vsync: this, duration: motionDuration)
      ..addStatusListener(_onStatus);
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    _tickerEnabled = TickerMode.of(context);
    final nextScroll = Scrollable.maybeOf(context)?.position;
    if (_scroll != nextScroll) {
      _scroll?.removeListener(_queueVisibility);
      _scroll = nextScroll;
      _scroll?.addListener(_queueVisibility);
    }
    if (_stream == null) _load();
    if (!_canPlay) _stop();
    _queueVisibility();
  }

  @override
  void didUpdateWidget(covariant BabyStageMotion oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.stage != widget.stage) {
      _stop();
      _mesh = _ArtMesh(widget.stage);
      _load();
    }
    _queueVisibility();
  }

  void _load() {
    if (_listener != null) _stream?.removeListener(_listener!);
    _image?.dispose();
    _image = null;
    _stream = AssetImage(widget.stage.asset)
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
    }, onError: (Object error, StackTrace? stack) {
      // The Image.asset fallback below remains visible if loading fails.
      _stop();
    });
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
    // Periods of rest are deliberate. No frame is scheduled during a rest,
    // background, or off-screen state.
    _rest?.cancel();
    _rest = Timer(restDuration, () {
      _rest = null;
      _start();
    });
  }

  void _start() {
    if (_canPlay && !_clock.isAnimating && _rest == null) {
      _clock.forward(from: 0);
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
      final box = _artKey.currentContext?.findRenderObject();
      bool current = false;
      if (box is RenderBox && box.attached && box.hasSize) {
        final viewport = RenderAbstractViewport.maybeOf(box);
        if (viewport is RenderBox) {
          final viewportBox = viewport as RenderBox;
          if (!viewportBox.hasSize || !viewportBox.attached) return;
          final rect =
              box.localToGlobal(Offset.zero, ancestor: viewportBox) & box.size;
          final visibleRect = rect.intersect(Offset.zero & viewportBox.size);
          current = !visibleRect.isEmpty &&
              visibleRect.height >= box.size.height * .42 &&
              visibleRect.width >= box.size.width * .42;
        } else {
          current = true;
        }
      }
      _visible = current;
      if (_canPlay) {
        _start();
      } else {
        _stop();
      }
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    if (_foreground) {
      _queueVisibility();
    } else {
      _stop();
    }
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
    final image = _image?.image;
    return SizedBox.square(
      key: _artKey,
      dimension: widget.size,
      child: RepaintBoundary(
        child: image == null || _reduceMotion
            ? Image.asset(widget.stage.asset,
                fit: BoxFit.contain, filterQuality: FilterQuality.high)
            : CustomPaint(
                key: const ValueKey('baby-stage-motion-painter'),
                painter:
                    _BabyArtPainter(image: image, mesh: _mesh, clock: _clock),
              ),
      ),
    );
  }
}

/// Each control is registered to the original 336×336 artwork. Transparent
/// edges and the surrounding sac are deliberately outside the controls.
/// Rotation is around a local joint, with a smooth falloff into adjacent art.
class _Pin {
  const _Pin(this.x, this.y, this.rx, this.ry, this.channel,
      {this.dx = 0, this.dy = 0, this.angle = 0, this.px = 0, this.py = 0});
  final double x, y, rx, ry, dx, dy, angle, px, py;
  final int channel;

  double weight(double u, double v) {
    final a = (u - x) / rx;
    final b = (v - y) / ry;
    final distance = math.sqrt(a * a + b * b);
    if (distance >= 1) return 0;
    // Preserve the shape around the pin; feather at the edges to avoid
    // seams, sharp changes, or a rubbery whole-image scale effect.
    if (distance <= .43) return 1;
    final t = (1 - distance) / .57;
    return t * t * (3 - 2 * t);
  }

  Offset displacement(double u, double v) {
    // Exact small-angle rotation at unit influence; vector is cached.
    final a = u - px, b = v - py;
    final c = math.cos(angle), s = math.sin(angle);
    return Offset(dx + a * c - b * s - a, dy + a * s + b * c - b);
  }
}

// Channels: 0 = quiet drift, 1 = head inclination, 2 = gentle hand/upper
// body motion, 3 = curled leg motion. Early abstract stages intentionally
// have no leg/hand gesture. All motions are illustrative, not medical data.
const _rigs = <BabyArtStage, List<_Pin>>{
  BabyArtStage.early: [
    _Pin(175, 181, 74, 80, 0, dx: 2, dy: -2),
    _Pin(190, 163, 62, 62, 1, angle: .035, px: 155, py: 210),
  ],
  BabyArtStage.first: [
    _Pin(186, 166, 80, 104, 0, dx: 1.4, dy: -2),
    _Pin(198, 129, 65, 64, 1, angle: .035, px: 188, py: 184),
    _Pin(161, 195, 39, 36, 2, angle: .048, px: 190, py: 211),
    _Pin(140, 228, 39, 42, 3, angle: .062, px: 190, py: 244),
  ],
  BabyArtStage.second: [
    _Pin(169, 177, 107, 127, 0, dx: 1.5, dy: -2.2),
    _Pin(199, 114, 66, 69, 1, angle: .042, px: 190, py: 178),
    _Pin(157, 184, 50, 42, 2, dx: -1, dy: -1, angle: .09, px: 199, py: 211),
    _Pin(106, 231, 54, 53, 3, dx: -3, dy: 1, angle: .115, px: 164, py: 250),
  ],
  BabyArtStage.third: [
    _Pin(170, 173, 114, 125, 0, dx: 1.3, dy: -1.9),
    _Pin(201, 107, 73, 68, 1, angle: .032, px: 188, py: 166),
    _Pin(145, 176, 53, 35, 2, dx: -1, angle: .062, px: 216, py: 213),
    _Pin(105, 212, 53, 66, 3, dx: -2, angle: .082, px: 174, py: 246),
  ],
};

/// Compact fixed-topology mesh. The rig's weighting is evaluated once, not
/// during every frame. Every vertex outside the body controls is unchanged.
class _ArtMesh {
  _ArtMesh(BabyArtStage stage) {
    const side = cells + 1;
    final pins = _rigs[stage]!;
    uv = Float32List(side * side * 2);
    offsets = List.generate(4, (_) => Float32List(uv.length));
    positions = Float32List(uv.length);
    texture = Float32List(uv.length);
    indices = Uint16List(cells * cells * 6);
    for (int y = 0; y < side; y++) {
      for (int x = 0; x < side; x++) {
        final i = (y * side + x) * 2;
        final u = x / cells * 336;
        final v = y / cells * 336;
        uv[i] = u / 336;
        uv[i + 1] = v / 336;
        for (final pin in pins) {
          final w = pin.weight(u, v);
          if (w == 0) continue;
          final d = pin.displacement(u, v);
          offsets[pin.channel][i] += w * d.dx / 336;
          offsets[pin.channel][i + 1] += w * d.dy / 336;
        }
      }
    }
    var at = 0;
    for (int y = 0; y < cells; y++) {
      for (int x = 0; x < cells; x++) {
        final i = y * side + x;
        indices.setAll(at, [i, i + 1, i + side, i + 1, i + side + 1, i + side]);
        at += 6;
      }
    }
  }

  static const cells = 32;
  late final Float32List uv, positions, texture;
  late final List<Float32List> offsets;
  late final Uint16List indices;

  static double pulse(double t, double start, double end) {
    if (t <= start || t >= end) return 0;
    final a = math.sin(math.pi * (t - start) / (end - start));
    return a * a; // Zero velocity at the start and end.
  }

  ui.Vertices frame(double t, Size size, ui.Image image) {
    final drift = math.sin(math.pi * 2 * t);
    final head = pulse(t, .06, .71) - .45 * pulse(t, .71, .98);
    final hand = pulse(t, .14, .54);
    final leg = pulse(t, .28, .63) + .60 * pulse(t, .66, .94);
    for (var i = 0; i < uv.length; i += 2) {
      final x = uv[i] +
          offsets[0][i] * drift +
          offsets[1][i] * head +
          offsets[2][i] * hand +
          offsets[3][i] * leg;
      final y = uv[i + 1] +
          offsets[0][i + 1] * drift +
          offsets[1][i + 1] * head +
          offsets[2][i + 1] * hand +
          offsets[3][i + 1] * leg;
      positions[i] = x * size.width;
      positions[i + 1] = y * size.height;
      texture[i] = uv[i] * image.width;
      texture[i + 1] = uv[i + 1] * image.height;
    }
    return ui.Vertices.raw(ui.VertexMode.triangles, positions,
        textureCoordinates: texture, indices: indices);
  }
}

class _BabyArtPainter extends CustomPainter {
  _BabyArtPainter({
    required this.image,
    required this.mesh,
    required this.clock,
  }) : super(repaint: clock);

  final ui.Image image;
  final _ArtMesh mesh;
  final Animation<double> clock;

  static final _identity = Float64List.fromList([
    1,
    0,
    0,
    0,
    0,
    1,
    0,
    0,
    0,
    0,
    1,
    0,
    0,
    0,
    0,
    1,
  ]);

  late final _paint = Paint()
    ..filterQuality = FilterQuality.medium
    ..shader = ui.ImageShader(image, TileMode.clamp, TileMode.clamp, _identity,
        filterQuality: FilterQuality.medium);

  @override
  void paint(Canvas canvas, Size size) {
    // The still pose and animated pose use the same sampling path; there is
    // no frame-to-frame raster resampling switch when returning to rest.
    final frame = mesh.frame(clock.value, size, image);
    canvas.drawVertices(frame, BlendMode.modulate, _paint);
    frame.dispose();
  }

  @override
  bool shouldRepaint(covariant _BabyArtPainter oldDelegate) =>
      oldDelegate.image != image ||
      oldDelegate.mesh != mesh ||
      oldDelegate.clock != clock;
}
