import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lottie/lottie.dart';
import '../splash_theme.dart';
import '../theme.dart';

/// Original, all-vector brand animation. The launcher illustration appears
/// only as a stationary icon at the end; no raster poses are animated.
class AnimatedSplash extends StatefulWidget {
  static const animationAsset = 'assets/animations/mama_brand_intro.json';
  static const duration = Duration(milliseconds: 3300);
  final AnimationController controller;

  /// Shown at the bottom while ads are on; null hides it (premium users).
  final String? adsNote;
  const AnimatedSplash({super.key, required this.controller, this.adsNote});

  @override
  State<AnimatedSplash> createState() => _AnimatedSplashState();
}

class _AnimatedSplashState extends State<AnimatedSplash> {
  bool started = false;
  bool reduceMotion = false;
  bool fallback = false;
  LottieComposition? composition;
  final SplashTheme look = SplashTheme.of(MamaPalette.current);

  // Exactly 2.4s of vector animation, in a 3.3s launch timeline.
  late final Animation<double> logoTimeline = widget.controller.drive(
    CurveTween(curve: const Interval(0, 2400 / 3300)),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (started) return;
    started = true;
    reduceMotion = MediaQuery.disableAnimationsOf(context);
    precacheImage(AssetImage(look.iconAsset), context);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _load();
    });
  }

  Future<void> _load() async {
    if (!reduceMotion) {
      try {
        final loaded = await () async {
          if (MamaPalette.current.id == MamaPalette.lavenderDream.id) {
            return AssetLottie(AnimatedSplash.animationAsset).load();
          }
          final raw =
              await rootBundle.loadString(AnimatedSplash.animationAsset);
          final themed = themedLottieJson(raw, MamaPalette.current);
          return LottieComposition.fromBytes(
              Uint8List.fromList(utf8.encode(themed)));
        }()
            .timeout(const Duration(milliseconds: 800));
        if (!mounted) return;
        setState(() => composition = loaded);
      } catch (_) {
        // An asset failure still permits a quick launch with a static icon.
      }
    }
    if (!mounted) return;
    if (reduceMotion || composition == null) {
      setState(() => fallback = true);
      widget.controller.value = .92;
      widget.controller.animateTo(
        1,
        duration: const Duration(milliseconds: 250),
        curve: Curves.linear,
      );
    } else {
      widget.controller.forward();
    }
  }

  double phase(double t, double begin, double end) =>
      Curves.easeInOutCubic.transform(
        ((t - begin) / (end - begin)).clamp(0, 1).toDouble(),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0, -.28),
            radius: 1.1,
            colors: look.background,
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, bounds) {
              final dimension = (bounds.maxWidth * .86)
                  .clamp(160.0, 320.0)
                  .clamp(0.0, (bounds.maxHeight * .66).clamp(0.0, 320.0));
              final iconDimension = dimension * .48;
              return AnimatedBuilder(
                animation: widget.controller,
                builder: (context, _) {
                  final t = widget.controller.value;
                  final isStatic = reduceMotion || fallback;
                  // Only opacity changes at the transition. The app icon
                  // never rotates, scales, shifts or deforms.
                  final iconReveal = isStatic ? 1.0 : phase(t, .71, .84);
                  final wordReveal = isStatic ? 1.0 : phase(t, .10, .32);
                  final note = widget.adsNote;
                  return Stack(children: [
                    if (note != null)
                      Positioned(
                        left: 24,
                        right: 24,
                        bottom: 18,
                        child: Opacity(
                          opacity: wordReveal,
                          child: Text(
                            note,
                            key: const ValueKey('splash-ads-note'),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: muted.withValues(alpha: .85),
                                fontSize: 11.5,
                                height: 1.3),
                          ),
                        ),
                      ),
                    Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: dimension,
                            height: dimension,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                if (composition != null &&
                                    !reduceMotion &&
                                    iconReveal < 1)
                                  Opacity(
                                    opacity: 1 - iconReveal,
                                    child: Lottie(
                                      key: const ValueKey('mama-brand-vector'),
                                      composition: composition!,
                                      controller: logoTimeline,
                                      frameRate: FrameRate.max,
                                      repeat: false,
                                      fit: BoxFit.contain,
                                      width: dimension,
                                      height: dimension,
                                    ),
                                  ),
                                if (iconReveal > 0)
                                  Opacity(
                                    opacity: iconReveal,
                                    child: Container(
                                      key: const ValueKey('mama-static-icon'),
                                      width: iconDimension,
                                      height: iconDimension,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(
                                            iconDimension * .24),
                                        boxShadow: [
                                          BoxShadow(
                                            color: look.shadow,
                                            blurRadius: 22,
                                            offset: Offset(0, 8),
                                          ),
                                        ],
                                      ),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(
                                            iconDimension * .24),
                                        child: Image.asset(
                                          look.iconAsset,
                                          fit: BoxFit.cover,
                                          excludeFromSemantics: true,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          Opacity(
                            opacity: wordReveal,
                            child: Column(
                              children: [
                                Text(
                                  'mamá.',
                                  style: TextStyle(
                                    fontSize: 36,
                                    height: 1.07,
                                    letterSpacing: -2,
                                    fontWeight: FontWeight.w900,
                                    color: ink,
                                  ),
                                ),
                                SizedBox(height: 10),
                                Text(
                                  'Journey',
                                  style: TextStyle(
                                    color: purple,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 2.5,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ]);
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
