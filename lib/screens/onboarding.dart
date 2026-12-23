import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../onboarding_ads.dart';
import '../state.dart';
import '../clay_motion.dart';
import '../theme.dart';
import 'profile.dart';
import 'first_run.dart';

/// Three skippable, ad-independent intro pages followed by the existing
/// pregnancy dating form. The form is kept mounted after the first visit so
/// going back to an intro does not discard a partly completed profile.
class OnboardingFlow extends StatefulWidget {
  final MamaState state;
  final OnboardingAdSlots? ads;

  const OnboardingFlow({super.key, required this.state, this.ads});

  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<OnboardingFlow> {
  static const profileStep = 3;
  static final _headerButton = TextButton.styleFrom(
    minimumSize: const Size(44, 48),
    padding: const EdgeInsets.symmetric(horizontal: 8),
  );
  late int step;
  int previousIntro = 2;
  late bool profileMounted;
  final ScrollController _introScroll =
      ScrollController(keepScrollOffset: false);

  @override
  void initState() {
    super.initState();
    step = widget.state.onboardingIntroSeen ? profileStep : 0;
    profileMounted = step == profileStep;
  }

  @override
  void dispose() {
    _introScroll.dispose();
    super.dispose();
  }

  void _resetScroll() {
    if (_introScroll.hasClients) _introScroll.jumpTo(0);
  }

  void _next() {
    if (step == profileStep) return;
    if (step == profileStep - 1) {
      _openProfile();
      return;
    }
    _resetScroll();
    setState(() => step++);
  }

  void _openProfile() {
    if (step == profileStep) return;
    _resetScroll();
    setState(() {
      previousIntro = step;
      step = profileStep;
      profileMounted = true;
    });
    unawaited(widget.state.markOnboardingIntroSeen());
  }

  void _back() {
    FocusManager.instance.primaryFocus?.unfocus();
    _resetScroll();
    if (step == profileStep) {
      setState(() => step = previousIntro);
    } else if (step > 0) {
      setState(() => step--);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final ads = widget.ads;
    final profile = step == profileStep;
    return PopScope(
      canPop: step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && step > 0) _back();
      },
      child: IndexedStack(
        index: profile ? 1 : 0,
        sizing: StackFit.expand,
        children: [
          if (profile)
            const SizedBox.shrink()
          else if (ads == null)
            _intro(context, s, null)
          else
            ListenableBuilder(
              listenable: ads,
              builder: (context, _) => _intro(context, s, ads),
            ),
          if (profileMounted)
            TickerMode(
              enabled: profile,
              child: ProfileScreen(
                state: s,
                onboarding: true,
                onIntroBack: _back,
              ),
            )
          else
            const SizedBox.shrink(),
        ],
      ),
    );
  }

  Widget _intro(BuildContext context, MamaState s, OnboardingAdSlots? ads) {
    final data = _pages[step];
    final placement = data.placement;
    final adBuilder = placement == null ? null : ads?.builderFor(placement);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(builder: (context, bounds) {
          final horizontal = bounds.maxWidth < 350 ? 16.0 : 22.0;
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 500),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: horizontal),
                child: Column(
                  children: [
                    SizedBox(
                      height: 58,
                      child: Row(
                        children: [
                          if (step > 0)
                            IconButton(
                              tooltip: s.t('Quay lại', 'Back'),
                              onPressed: _back,
                              icon: Icon(MamaIcons.back, color: ink),
                            ),
                          Expanded(
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text('mamá.',
                                    style: TextStyle(
                                      color: ink,
                                      fontSize: 30,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: -1.5,
                                    )),
                              ),
                            ),
                          ),
                          TextButton(
                            style: _headerButton,
                            onPressed: () => openLanguageScreen(context, s),
                            child: Text(s.language.code.toUpperCase()),
                          ),
                          TextButton(
                            key: const ValueKey('intro-skip'),
                            style: _headerButton,
                            onPressed: _openProfile,
                            child: Text(s.t('Bỏ qua', 'Skip')),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: LayoutBuilder(builder: (context, content) {
                        // The CTA stays at the same screen coordinates even
                        // when a creative arrives; content can scroll on small
                        // phones or large text instead of overlapping the ad.
                        final h = (content.maxHeight -
                                (adBuilder == null ? 180 : 385))
                            .clamp(155.0, adBuilder == null ? 340.0 : 210.0)
                            .toDouble();
                        return SingleChildScrollView(
                          controller: _introScroll,
                          clipBehavior: Clip.hardEdge,
                          padding: const EdgeInsets.only(top: 8, bottom: 24),
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: math.max(0, content.maxHeight - 32),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                AnimatedSwitcher(
                                  duration: reduceMotion
                                      ? Duration.zero
                                      : const Duration(milliseconds: 220),
                                  child: _IntroContent(
                                    key: ValueKey('intro-content-$step'),
                                    data: data,
                                    state: s,
                                    heroHeight: h,
                                    compact: adBuilder != null,
                                  ),
                                ),
                                if (adBuilder != null) ...[
                                  const SizedBox(height: 24),
                                  // The native adapter renders attribution,
                                  // AdChoices and all actual ad assets.
                                  // No fake ad card/loading skeleton in prod.
                                  SizedBox(
                                    key: ValueKey(placement!.id),
                                    width: double.infinity,
                                    height: kSmallNativeAdHeight,
                                    child: Builder(builder: adBuilder),
                                  ),
                                  const SizedBox(height: 8),
                                ],
                              ],
                            ),
                          ),
                        );
                      }),
                    ),
                    // Independent footer: never overlaps ads, and no waiting
                    // or requirement to interact with an advertisement.
                    Padding(
                      padding: const EdgeInsets.only(top: 4, bottom: 14),
                      child: Column(
                        children: [
                          Semantics(
                            label: s.t('Màn giới thiệu ${step + 1} trên 3',
                                'Intro page ${step + 1} of 3'),
                            child: ExcludeSemantics(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: List.generate(
                                  3,
                                  (i) => AnimatedContainer(
                                    duration: reduceMotion
                                        ? Duration.zero
                                        : const Duration(milliseconds: 220),
                                    width: i == step ? 28 : 8,
                                    height: 8,
                                    margin: const EdgeInsets.symmetric(
                                        horizontal: 4),
                                    decoration: BoxDecoration(
                                      color: i == step
                                          ? purple
                                          : const Color(0xFFDCCDEB),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          SizedBox(
                            width: double.infinity,
                            child: PrimaryAction(
                              key: const ValueKey('intro-next'),
                              label: step == 2
                                  ? s.t('Thiết lập thai kỳ', 'Set up pregnancy')
                                  : s.t('Tiếp tục', 'Continue'),
                              onPressed: _next,
                              icon: MamaIcons.chevronRight,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _IntroPage {
  final String titleVi, titleEn, descriptionVi, descriptionEn;
  final Clay center, left, right;
  final Color bg1, bg2;
  final OnboardingNativePlacement? placement;

  const _IntroPage(
    this.titleVi,
    this.titleEn,
    this.descriptionVi,
    this.descriptionEn,
    this.center,
    this.left,
    this.right,
    this.bg1,
    this.bg2, [
    this.placement,
  ]);
}

const _pages = [
  _IntroPage(
    'Cùng mẹ đón bé\nlớn lên mỗi tuần',
    'Watch your baby\ngrow week by week',
    'Khám phá sự phát triển của bé, so sánh kích thước và lưu những cột mốc thai kỳ.',
    'Explore baby’s development, size comparisons and pregnancy milestones.',
    Clay.mother,
    Clay.baby,
    Clay.babyBooties,
    Color(0xFFFFEDF7),
    Color(0xFFE6D3FA),
  ),
  _IntroPage(
    'Chăm sóc mẹ\nmỗi ngày',
    'Care for yourself\nevery day',
    'Ghi nhật ký, theo dõi các số đo và sắp xếp lịch khám. Mọi thứ ở cùng một nơi.',
    'Journal your days, record measurements and organize prenatal appointments.',
    Clay.checklist,
    Clay.calendar,
    Clay.healthReport,
    Color(0xFFF4EDFF),
    Color(0xFFDDC9F5),
    OnboardingNativePlacement.tracking,
  ),
  _IntroPage(
    'Giữ lại những\nkhoảnh khắc yêu thương',
    'Keep the moments\nyou will treasure',
    'Lưu ảnh bụng bầu, ảnh siêu âm và những kỷ niệm dành riêng cho bé.',
    'Save bump photos, ultrasound pictures and memories for your little one.',
    Clay.photoAlbum,
    Clay.photoCamera,
    Clay.ultrasound,
    Color(0xFFFFF0E9),
    Color(0xFFF3D6EC),
    OnboardingNativePlacement.memories,
  ),
];

class _IntroContent extends StatelessWidget {
  final _IntroPage data;
  final MamaState state;
  final double heroHeight;
  final bool compact;

  const _IntroContent({
    super.key,
    required this.data,
    required this.state,
    required this.heroHeight,
    required this.compact,
  });

  @override
  Widget build(BuildContext context) {
    final s = state;
    return Column(
      children: [
        _HeroScene(data: data, height: heroHeight),
        SizedBox(height: compact ? 14 : 24),
        Text(
          s.t(data.titleVi, data.titleEn),
          textAlign: TextAlign.center,
          style: TextStyle(
            color: ink,
            fontWeight: FontWeight.w900,
            height: 1.12,
            letterSpacing: -.7,
            fontSize: compact ? 26 : 31,
          ),
        ),
        const SizedBox(height: 9),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 9),
          child: Text(
            s.t(data.descriptionVi, data.descriptionEn),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              color: muted,
              height: 1.43,
            ),
          ),
        ),
      ],
    );
  }
}

class _HeroScene extends StatelessWidget {
  final _IntroPage data;
  final double height;
  const _HeroScene({required this.data, required this.height});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: LayoutBuilder(builder: (context, bounds) {
        final w = bounds.maxWidth;
        final size = math.min(height * .9, w * .69);
        final small = math.min(height * .30, w * .24);
        Widget floating(Clay art, double angle, int delay) => ClayMotion(art,
            size: small * .86,
            rig: ClayRig.float,
            delay: Duration(milliseconds: delay),
            frame: (a) => Transform.rotate(
                  angle: angle,
                  child: Container(
                    width: small,
                    height: small,
                    decoration: BoxDecoration(
                      color: const Color(0xDCFFFFFF),
                      borderRadius: BorderRadius.circular(small * .28),
                      boxShadow: const [
                        BoxShadow(
                            color: Color(0x195D317C),
                            blurRadius: 10,
                            offset: Offset(0, 5)),
                      ],
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                    child: Center(child: a),
                  ),
                ));
        return ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [data.bg1, data.bg2],
              ),
            ),
            child: Stack(
              fit: StackFit.expand,
              alignment: Alignment.center,
              children: [
                Center(
                  child: Container(
                    width: size * .97,
                    height: size * .97,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0x66FFFFFF),
                      border: Border.all(
                          width: 1.5, color: const Color(0xAFFFFFFF)),
                    ),
                  ),
                ),
                Positioned(
                  left: w * .12,
                  top: height * .16,
                  child: Icon(MamaIcons.heart,
                      size: 24, color: Color(0x77D969AA)),
                ),
                Positioned(
                  right: w * .10,
                  bottom: height * .15,
                  child: Icon(MamaIcons.heart,
                      size: 18, color: Color(0x77A776D0)),
                ),
                Center(child: ClayMotion(data.center, size: size)),
                Positioned(
                  left: w * .055,
                  bottom: height * .07,
                  child: floating(data.left, -.10, 0),
                ),
                Positioned(
                  right: w * .055,
                  top: height * .075,
                  child: floating(data.right, .10, 1700),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}
