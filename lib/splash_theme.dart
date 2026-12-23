import 'dart:convert';

import 'package:flutter/material.dart';

import 'app_palette.dart';

/// Splash colours and art for the selected palette. The lavender palette
/// keeps the original brand splash untouched.
class SplashTheme {
  final List<Color> background;
  final String iconAsset;
  final Color shadow;
  const SplashTheme(this.background, this.iconAsset, this.shadow);

  static SplashTheme of(MamaPalette p) {
    if (p.id == MamaPalette.lavenderDream.id) {
      return const SplashTheme(
          [Color(0xFFFFFAFD), Color(0xFFF5E8FF), Color(0xFFE5D1F8)],
          'assets/images/splash_icon.webp',
          Color(0x2867388F));
    }
    return SplashTheme(
      [
        Color.lerp(Colors.white, p.cream, .55)!,
        Color.lerp(p.cream, p.heroBottom, .55)!,
        p.heroBottom,
      ],
      'assets/images/themes/${p.id}/splash_icon.webp',
      p.primary.withValues(alpha: .16),
    );
  }
}

/// Moves the brand animation's purple..pink colours onto the palette's
/// primary..accent hues, so the Lottie intro matches the theme. Whites and
/// other hues are left alone; lightness is kept.
String themedLottieJson(String source, MamaPalette p) {
  if (p.id == MamaPalette.lavenderDream.id) return source;
  final data = jsonDecode(source);
  final ref = MamaPalette.lavenderDream;
  final from1 = HSVColor.fromColor(ref.primaryTop);
  final from2 = HSVColor.fromColor(ref.accent);
  final to1 = HSVColor.fromColor(p.primaryTop);
  final to2 = HSVColor.fromColor(p.accent);

  List<double> shift(double r, double g, double b) {
    final c = HSVColor.fromColor(Color.from(alpha: 1, red: r, green: g, blue: b));
    final h = c.hue;
    // Eligible band: purple (≈250) to pink (≈350), faded at the edges.
    double edge(double x, double a, double b) =>
        ((x - a) / (b - a)).clamp(0.0, 1.0);
    final w = edge(h, 235, 255) * (1 - edge(h, 352, 359)) * edge(c.saturation, .03, .1);
    if (w == 0) return [r, g, b];
    final t = ((h - from1.hue) / (from2.hue - from1.hue)).clamp(0.0, 1.0);
    double lerpHue(double a, double b, double t) {
      final d = ((b - a + 540) % 360) - 180;
      return (a + d * t) % 360;
    }

    final target = lerpHue(to1.hue, to2.hue, t);
    final satScale = (to1.saturation / from1.saturation) * (1 - t) +
        (to2.saturation / from2.saturation) * t;
    final nh = lerpHue(h, target, w);
    final ns = (c.saturation * (1 - w + w * satScale)).clamp(0.0, 1.0);
    final out = HSVColor.fromAHSV(1, nh, ns, c.value).toColor();
    return [out.r, out.g, out.b];
  }

  void walk(Object? o) {
    if (o is Map) {
      final ty = o['ty'];
      if ((ty == 'fl' || ty == 'st') && o['c'] is Map) {
        final k = (o['c'] as Map)['k'];
        if (k is List && k.length >= 3 && k.every((v) => v is num)) {
          final s = shift((k[0] as num).toDouble(), (k[1] as num).toDouble(),
              (k[2] as num).toDouble());
          k[0] = s[0];
          k[1] = s[1];
          k[2] = s[2];
        }
      }
      if ((ty == 'gf' || ty == 'gs') && o['g'] is Map) {
        final g = o['g'] as Map;
        final n = (g['p'] as num).toInt();
        final k = (g['k'] as Map)['k'];
        if (k is List && k.every((v) => v is num)) {
          for (var i = 0; i < n && i * 4 + 3 < k.length; i++) {
            final s = shift((k[i * 4 + 1] as num).toDouble(),
                (k[i * 4 + 2] as num).toDouble(), (k[i * 4 + 3] as num).toDouble());
            k[i * 4 + 1] = s[0];
            k[i * 4 + 2] = s[1];
            k[i * 4 + 3] = s[2];
          }
        }
      }
      o.values.forEach(walk);
    } else if (o is List) {
      o.forEach(walk);
    }
  }

  walk(data);
  return jsonEncode(data);
}
