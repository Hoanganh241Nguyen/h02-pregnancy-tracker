import 'package:flutter/material.dart';
import 'baby_size.dart';
import 'baby_stage_motion.dart';
import 'state.dart';
import 'theme.dart';

class SizeArtwork extends StatelessWidget {
  final String asset;
  final double size;
  const SizeArtwork(this.asset, {super.key, this.size = 140});
  @override
  Widget build(BuildContext context) => SizedBox.square(
        dimension: size,
        child: Image.asset(asset,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.high,
            errorBuilder: (_, __, ___) =>
                ClayArt(Clay.babyBooties, size: size * .8)),
      );
}

class BabyStageArt extends StatelessWidget {
  final int week;
  final double size;
  final bool animate;
  const BabyStageArt(this.week,
      {super.key, this.size = 140, this.animate = false});
  @override
  Widget build(BuildContext context) {
    final stage = BabyArtStage.forWeek(week);
    if (stage == null) return ClayArt(Clay.earlyPregnancy, size: size);
    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (bounds) => const RadialGradient(
              colors: [Colors.white, Colors.white, Colors.transparent],
              stops: [0, .76, 1],
              radius: .52)
          .createShader(bounds),
      child: animate
          ? BabyStageMotion(stage: stage, size: size)
          : SizeArtwork(stage.asset, size: size),
    );
  }
}

/// A small, immediately useful weekly size card. Images are visual analogies,
/// not on-screen scale measurements and not estimates of this user's fetus.
class BabySizeCard extends StatelessWidget {
  final MamaState state;
  final int week;
  final VoidCallback? onTap;
  final bool compact;
  const BabySizeCard(
      {super.key,
      required this.state,
      required this.week,
      this.onTap,
      this.compact = false});

  @override
  Widget build(BuildContext context) {
    final s = state;
    final value = babySizes[week];
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 420);
    final title = value == null
        ? (week < 4
            ? s.t('Những tuần đầu tiên', 'The earliest weeks')
            : s.t('Hành trình sắp gặp bé', 'Ready to meet baby'))
        : s.t(value.vi, value.en);
    return SoftCard(
        color: compact ? rose : lavender,
        onTap: onTap,
        padding: EdgeInsets.all(compact ? 12 : 16),
        child: LayoutBuilder(builder: (c, b) {
          final small = b.maxWidth < 260;
          final double artSize =
              compact ? (small ? 76 : 92) : (small ? 112 : 136);
          final art = AnimatedSwitcher(
              duration: duration,
              // The new week's fruit drops in and lands with a bounce; the
              // old one shrinks away. Paint-only, so the card never shifts.
              transitionBuilder: (child, animation) => FadeTransition(
                  opacity: CurvedAnimation(
                      parent: animation, curve: const Interval(0, .5)),
                  child: SlideTransition(
                      position:
                          Tween(begin: const Offset(0, -.18), end: Offset.zero)
                              .animate(CurvedAnimation(
                                  parent: animation, curve: Curves.bounceOut)),
                      child: ScaleTransition(
                          scale: Tween(begin: .78, end: 1.0).animate(
                              CurvedAnimation(
                                  parent: animation,
                                  curve: Curves.easeOutBack)),
                          child: child))),
              child: value == null
                  ? BabyStageArt(week,
                      key: ValueKey('stage-$week'), size: artSize)
                  : SizeArtwork(value.asset,
                      key: ValueKey(value.imageKey), size: artSize));
          final description =
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(s.t('Kích thước của bé', 'Baby size'),
                style: TextStyle(
                    color: purple, fontWeight: FontWeight.w800, fontSize: 12)),
            const SizedBox(height: 4),
            Text(title,
                style: TextStyle(
                    fontSize: compact ? 19 : 25,
                    fontWeight: FontWeight.w900,
                    height: 1.13)),
            if (value != null && value.comparesWeight) ...[
              const SizedBox(height: 5),
              Text('≈ ${value.weight(s.english)}',
                  key: const ValueKey('baby-size-weight'),
                  style: TextStyle(
                      color: purple,
                      fontSize: compact ? 20 : 30,
                      fontWeight: FontWeight.w900)),
              Text(s.t('Cân nặng ước tính', 'Estimated weight'),
                  style: TextStyle(color: muted, fontSize: 11)),
              Text(
                  '${s.t('Dài', 'Length')} ≈ ${value.length(s.english)} · ${s.t('đầu đến gót', 'head to heel')}',
                  style: TextStyle(color: muted, fontSize: 11)),
            ] else if (value?.lengthCm != null) ...[
              const SizedBox(height: 5),
              Text('≈ ${value!.length(s.english)}',
                  style: TextStyle(
                      color: purple,
                      fontSize: compact ? 20 : 30,
                      fontWeight: FontWeight.w900)),
              Text(
                  value.headToHeel
                      ? s.t('Đầu đến gót chân', 'Head to heel')
                      : s.t('Chiều dài đầu–mông*', 'Crown to rump*'),
                  style: TextStyle(color: muted, fontSize: 11)),
            ] else ...[
              const SizedBox(height: 5),
              Text(
                  week < 4
                      ? s.t('Chưa có số đo tham khảo.',
                          'No reference length yet.')
                      : s.t('Kích thước thực tế khác nhau ở mỗi bé.',
                          'Actual sizes vary.'),
                  style: TextStyle(color: muted, fontSize: 12)),
            ]
          ]);
          return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(children: [
                  Expanded(child: description),
                  const SizedBox(width: 8),
                  art,
                  if (onTap != null)
                    Icon(MamaIcons.chevronRight, color: purple, size: 18),
                ]),
                if (!compact) ...[
                  const SizedBox(height: 12),
                  Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 11, vertical: 9),
                      decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: .72),
                          borderRadius: BorderRadius.circular(14)),
                      child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(MamaIcons.info, size: 17, color: purple),
                            const SizedBox(width: 7),
                            Expanded(
                                child: Text(
                                    s.t('So sánh tham khảo, không phải số đo của bé. *Đến tuần 19 so theo chiều dài đầu–mông; từ tuần 20 so theo cân nặng ước tính, vì không loại quả nào dài như bé.',
                                        'Illustrative comparison, not your baby’s measurement. *Until week 19 it compares crown-to-rump length; from week 20 it compares estimated weight, as no fruit is as long as your baby.'),
                                    style: TextStyle(
                                        color: muted,
                                        fontSize: 11,
                                        height: 1.35))),
                          ])),
                ]
              ]);
        }));
  }
}
