import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../onboarding_ads.dart';
import '../state.dart';
import '../clay_motion.dart';
import '../theme.dart';
import 'onboarding.dart';

/// First launch screens are outside the original three-page carousel, so
/// existing intro placements and persisted profile data remain stable.
class FirstRunFlow extends StatefulWidget {
  final MamaState state;
  final OnboardingAdSlots? ads;
  const FirstRunFlow({super.key, required this.state, this.ads});
  @override
  State<FirstRunFlow> createState() => _FirstRunFlowState();
}

class _FirstRunFlowState extends State<FirstRunFlow> {
  bool editLanguage = false;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
      listenable: widget.state, builder: (context, _) => _page(context));

  Widget _page(BuildContext context) {
    final s = widget.state;
    final Widget page;
    if (!s.languageConfirmed || editLanguage) {
      page = LanguageScreen(
        key: const ValueKey('initial-language'),
        state: s,
        firstRun: true,
        ads: widget.ads,
        onBack:
            editLanguage ? () => setState(() => editLanguage = false) : null,
        onConfirmed: () {
          if (mounted) setState(() => editLanguage = false);
        },
      );
    } else if (!s.welcomeSeen) {
      page = WelcomeScreen(
        key: const ValueKey('welcome'),
        state: s,
        ads: widget.ads,
        onBack: () => setState(() => editLanguage = true),
        onStart: () => s.markWelcomeSeen(),
      );
    } else {
      page = OnboardingFlow(
        key: const ValueKey('existing-intro'),
        state: s,
        ads: widget.ads,
      );
    }
    return AnimatedSwitcher(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 240),
      // Keep only the current route interactive. The outgoing visual is
      // excluded during the fade to prevent double taps / double ad access.
      layoutBuilder: (current, previous) => current ?? const SizedBox.shrink(),
      child: page,
    );
  }
}

Future<void> openLanguageScreen(BuildContext context, MamaState state) =>
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (context) => LanguageScreen(
        state: state,
        onConfirmed: () => Navigator.of(context).pop(),
      ),
    ));

class LanguageScreen extends StatefulWidget {
  final MamaState state;
  final bool firstRun;
  final OnboardingAdSlots? ads;
  final VoidCallback? onBack;
  final VoidCallback onConfirmed;
  const LanguageScreen({
    super.key,
    required this.state,
    required this.onConfirmed,
    this.firstRun = false,
    this.ads,
    this.onBack,
  });

  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
  late AppLanguage choice = widget.state.language;
  final _search = TextEditingController();

  /// Device languages first, then the device country's common languages,
  /// then the global order. Fixed while the screen is open so tiles never
  /// jump under the finger.
  late final List<Locale> _device =
      WidgetsBinding.instance.platformDispatcher.locales;
  late final List<AppLanguage> _ordered =
      AppLanguage.ordered(_device, current: widget.state.language);
  late final Set<AppLanguage> _fromDevice =
      AppLanguage.deviceLanguages(_device);
  bool applying = false;
  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  String tr(String vi, String en) => choice.translate(vi, en);

  @override
  Widget build(BuildContext context) {
    final query = _search.text.trim().toLowerCase();
    final all = _ordered.where((l) =>
        l.nativeName.toLowerCase().contains(query) ||
        l.englishName.toLowerCase().contains(query) ||
        l.code.contains(query));
    final close = widget.onBack ??
        (widget.firstRun ? null : () => Navigator.of(context).pop());
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  _BrandHeader(
                      onBack: close, backLabel: tr('Quay lại', 'Back')),
                  Expanded(
                    child: CustomScrollView(
                      key: const ValueKey('language-scroll'),
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      slivers: [
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 8, bottom: 16),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                          tr('Chọn ngôn ngữ',
                                              'Choose your language'),
                                          style: const TextStyle(
                                              fontSize: 29,
                                              fontWeight: FontWeight.w900,
                                              height: 1.1,
                                              letterSpacing: -.65)),
                                      const SizedBox(height: 8),
                                      Text(
                                          tr('Mẹ có thể đổi bất cứ lúc nào trong Cài đặt.',
                                              'You can change it at any time in Settings.'),
                                          style: TextStyle(
                                              color: muted,
                                              height: 1.4,
                                              fontSize: 14)),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Container(
                                  width: 62,
                                  height: 62,
                                  decoration: BoxDecoration(
                                      gradient: heroGradient,
                                      borderRadius: BorderRadius.circular(22),
                                      border: Border.all(
                                          color: Colors.white, width: 1.5)),
                                  child: Icon(MamaIcons.language,
                                      size: 33, color: purple),
                                ),
                              ],
                            ),
                          ),
                        ),
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 13),
                            child: TextField(
                              key: const ValueKey('language-search'),
                              controller: _search,
                              onChanged: (_) => setState(() {}),
                              textInputAction: TextInputAction.search,
                              decoration: InputDecoration(
                                hintText: tr('Tìm ngôn ngữ', 'Search language'),
                                prefixIcon: Icon(MamaIcons.search),
                                suffixIcon: query.isEmpty
                                    ? null
                                    : IconButton(
                                        tooltip:
                                            tr('Xóa tìm kiếm', 'Clear search'),
                                        onPressed: () {
                                          _search.clear();
                                          setState(() {});
                                        },
                                        icon: Icon(MamaIcons.close),
                                      ),
                              ),
                            ),
                          ),
                        ),
                        if (all.isEmpty)
                          SliverToBoxAdapter(
                              child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Text(
                                tr('Không tìm thấy ngôn ngữ',
                                    'No matching languages'),
                                textAlign: TextAlign.center),
                          )),
                        SliverList(
                          delegate: SliverChildListDelegate([
                            for (final lang in all)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 7),
                                child: _LanguageTile(
                                  language: lang,
                                  selected: lang == choice,
                                  deviceLabel: _fromDevice.contains(lang)
                                      ? tr('Ngôn ngữ máy', 'Device language')
                                      : null,
                                  onTap: applying
                                      ? null
                                      : () {
                                          FocusScope.of(context).unfocus();
                                          setState(() => choice = lang);
                                        },
                                ),
                              ),
                          ]),
                        ),
                        if (widget.firstRun && widget.ads != null)
                          SliverToBoxAdapter(
                              child: _NativeSlot(
                                  ads: widget.ads!,
                                  placement:
                                      OnboardingNativePlacement.language)),
                        const SliverToBoxAdapter(child: SizedBox(height: 10)),
                      ],
                    ),
                  ),
                  if (!choice.hasOriginalContent &&
                      MediaQuery.viewInsetsOf(context).bottom == 0)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(6, 8, 6, 0),
                      child: Text(
                        tr('Bản dịch giao diện đang được bổ sung. Một số màn hình và bài viết còn bằng tiếng Anh.',
                            'Interface translation in progress. Some screens and educational articles remain in English.'),
                        key: const ValueKey('language-fallback-notice'),
                        style: TextStyle(
                            color: muted, fontSize: 11.5, height: 1.25),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.only(top: 12, bottom: 12),
                    child: SizedBox(
                      width: double.infinity,
                      child: PrimaryAction(
                        key: const ValueKey('language-confirm'),
                        label: widget.firstRun
                            ? tr('Tiếp tục', 'Continue')
                            : tr('Áp dụng', 'Apply'),
                        icon: MamaIcons.chevronRight,
                        busy: applying,
                        onPressed: applying
                            ? null
                            : () async {
                                FocusScope.of(context).unfocus();
                                setState(() => applying = true);
                                await widget.state.setLanguage(choice);
                                if (!mounted) return;
                                setState(() => applying = false);
                                widget.onConfirmed();
                              },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LanguageTile extends StatelessWidget {
  final AppLanguage language;
  final bool selected;
  final VoidCallback? onTap;
  final String? deviceLabel;
  const _LanguageTile(
      {required this.language,
      required this.selected,
      required this.onTap,
      this.deviceLabel});
  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? rose : surface,
        shape: RoundedRectangleBorder(
          side: BorderSide(
              color: selected ? coral.withValues(alpha: .55) : lilacBorder,
              width: selected ? 1.5 : 1),
          borderRadius: BorderRadius.circular(20),
        ),
        child: InkWell(
          key: ValueKey('language-${language.code}'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    gradient: selected ? pinkGradient : heroGradient,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Text(language.code.toUpperCase(),
                      style: TextStyle(
                          color: selected ? Colors.white : purple,
                          fontSize: 14,
                          fontWeight: FontWeight.w900)),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                          spacing: 7,
                          runSpacing: 3,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(language.nativeName,
                                style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: selected ? coral : ink)),
                            if (deviceLabel != null)
                              Container(
                                key: ValueKey(
                                    'language-device-${language.code}'),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 7, vertical: 2),
                                decoration: BoxDecoration(
                                    color: lavender,
                                    borderRadius: BorderRadius.circular(99)),
                                child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(MamaIcons.device,
                                          size: 11, color: purple),
                                      const SizedBox(width: 3),
                                      Flexible(
                                        child: Text(deviceLabel!,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                                color: purple,
                                                fontSize: 10.5,
                                                fontWeight: FontWeight.w800)),
                                      ),
                                    ]),
                              ),
                          ]),
                      if (language.nativeName != language.englishName)
                        Text(language.englishName,
                            style: TextStyle(
                                color: muted, fontSize: 12, height: 1.3)),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                AnimatedContainer(
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 180),
                  width: 23,
                  height: 23,
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: selected ? coral : Colors.transparent,
                      border: Border.all(
                          color: selected ? coral : const Color(0xFFC7B7D0),
                          width: 1.5)),
                  child: selected
                      ? Icon(MamaIcons.check, size: 16, color: Colors.white)
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class WelcomeScreen extends StatelessWidget {
  final MamaState state;
  final OnboardingAdSlots? ads;
  final VoidCallback onBack;
  final VoidCallback onStart;
  const WelcomeScreen(
      {super.key,
      required this.state,
      this.ads,
      required this.onBack,
      required this.onStart});

  @override
  Widget build(BuildContext context) {
    final s = state;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) onBack();
      },
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    _BrandHeader(
                        onBack: onBack, backLabel: s.t('Quay lại', 'Back')),
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, bounds) => SingleChildScrollView(
                          key: const ValueKey('welcome-scroll'),
                          padding: const EdgeInsets.only(bottom: 14, top: 4),
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                                minHeight: math.max(0, bounds.maxHeight - 18)),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _WelcomeHero(
                                    height: (bounds.maxHeight * .46)
                                        .clamp(180.0, 330.0)),
                                const SizedBox(height: 19),
                                Text(
                                    s.t('Chào mừng mẹ đến với Mamá Journey',
                                        'Welcome to Mamá Journey'),
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                        fontSize: 30,
                                        fontWeight: FontWeight.w900,
                                        height: 1.12,
                                        letterSpacing: -.7)),
                                const SizedBox(height: 9),
                                Text(
                                    s.t('Từng khoảnh khắc nhỏ đều đáng trân trọng.',
                                        'Every little moment matters.'),
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                        color: coral,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 15)),
                                const SizedBox(height: 10),
                                Text(
                                    s.t('Người bạn đồng hành dịu dàng từ những tuần đầu đến ngày bé chào đời.',
                                        "Your gentle companion from the first weeks to your baby's arrival."),
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                        color: muted,
                                        height: 1.48,
                                        fontSize: 15)),
                                const SizedBox(height: 16),
                                // Match the tallest translated label rather
                                // than clipping text or fixing a max height.
                                IntrinsicHeight(
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      _Benefit(
                                          art: Clay.baby,
                                          text: s.t('Theo dõi bé lớn lên',
                                              "Follow baby's growth")),
                                      const SizedBox(width: 7),
                                      _Benefit(
                                          art: Clay.healthCheck,
                                          text: s.t('Chăm sóc mẹ',
                                              'Care for yourself')),
                                      const SizedBox(width: 7),
                                      _Benefit(
                                          art: Clay.photoAlbum,
                                          text: s.t('Lưu kỷ niệm',
                                              'Keep your memories')),
                                    ],
                                  ),
                                ),
                                if (ads != null)
                                  _NativeSlot(
                                      ads: ads!,
                                      placement:
                                          OnboardingNativePlacement.welcome),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 10, bottom: 11),
                      child: Column(
                        children: [
                          SizedBox(
                            width: double.infinity,
                            child: PrimaryAction(
                                key: const ValueKey('welcome-start'),
                                label: s.t('Bắt đầu', 'Get started'),
                                icon: MamaIcons.chevronRight,
                                onPressed: onStart),
                          ),
                          const SizedBox(height: 9),
                          Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(MamaIcons.privacy, size: 14, color: muted),
                                const SizedBox(width: 5),
                                Flexible(
                                    child: Text(
                                        s.t('Dữ liệu được lưu trên thiết bị này.',
                                            'Your data stays on this device.'),
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                            color: muted, fontSize: 11.5))),
                              ]),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BrandHeader extends StatelessWidget {
  final VoidCallback? onBack;
  final String backLabel;
  const _BrandHeader({this.onBack, required this.backLabel});
  @override
  Widget build(BuildContext context) => SizedBox(
        height: 56,
        child: Row(children: [
          if (onBack != null)
            IconButton(
                onPressed: onBack,
                tooltip: backLabel,
                icon: Icon(MamaIcons.back, color: ink)),
          // Keep branding within the available header width when the
          // system uses very large text; the back and heart icons stay fixed.
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text('mamá.',
                    style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -1.6,
                        color: ink)),
              ),
            ),
          ),
          Icon(MamaIcons.heart, size: 22, color: coral),
        ]),
      );
}

class _WelcomeHero extends StatelessWidget {
  final double height;
  const _WelcomeHero({required this.height});
  @override
  Widget build(BuildContext context) => SizedBox(
        height: height,
        width: double.infinity,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: DecoratedBox(
            decoration: BoxDecoration(gradient: heroGradient),
            child: LayoutBuilder(builder: (_, bounds) {
              final size = math.min(bounds.maxWidth * .75, height * .88);
              Widget bubble(Clay art, double angle, int delay) => ClayMotion(
                  art,
                  size: height * .20,
                  rig: ClayRig.float,
                  delay: Duration(milliseconds: delay),
                  frame: (a) => Transform.rotate(
                      angle: angle,
                      child: Container(
                          width: height * .24,
                          height: height * .24,
                          decoration: BoxDecoration(
                              color: surface.withValues(alpha: .86),
                              borderRadius: BorderRadius.circular(18),
                              border:
                                  Border.all(color: Colors.white, width: 1.5),
                              boxShadow: const [
                                BoxShadow(
                                    color: lightShadow,
                                    blurRadius: 12,
                                    offset: Offset(0, 5))
                              ]),
                          child: Center(child: a))));
              return Stack(alignment: Alignment.center, children: [
                Container(
                    width: size * 1.08,
                    height: size * 1.08,
                    decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: .55),
                        border: Border.all(color: Colors.white, width: 2))),
                Positioned(
                    top: height * .11,
                    left: bounds.maxWidth * .11,
                    child: Icon(MamaIcons.heart,
                        color: Color(0x88D33D82), size: 25)),
                Positioned(
                    bottom: height * .13,
                    right: bounds.maxWidth * .12,
                    child: Icon(MamaIcons.heart,
                        color: Color(0x778947D5), size: 19)),
                Center(child: ClayMotion(Clay.mother, size: size)),
                Positioned(
                    left: bounds.maxWidth * .04,
                    bottom: height * .08,
                    child: bubble(Clay.babyBooties, -.09, 0)),
                Positioned(
                    right: bounds.maxWidth * .05,
                    top: height * .08,
                    child: bubble(Clay.ultrasound, .08, 1700)),
              ]);
            }),
          ),
        ),
      );
}

class _Benefit extends StatelessWidget {
  final Clay art;
  final String text;
  const _Benefit({required this.art, required this.text});
  @override
  Widget build(BuildContext context) => Expanded(
          child: Container(
        key: ValueKey('welcome-benefit-${art.name}'),
        constraints: const BoxConstraints(minHeight: 92),
        padding: const EdgeInsets.fromLTRB(6, 8, 6, 10),
        decoration: claySurface(radius: 18),
        child: Column(children: [
          ClayArt(art, size: 41),
          const SizedBox(height: 5),
          Expanded(
            child: Center(
              child: Text(text,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: ink,
                      fontSize: 11,
                      height: 1.22,
                      fontWeight: FontWeight.w700)),
            ),
          ),
        ]),
      ));
}

/// Optional ads use the existing adapter. Real creatives appear only after
/// a provider supplies one; no fake advertisements or forced waiting.
class _NativeSlot extends StatelessWidget {
  final OnboardingAdSlots ads;
  final OnboardingNativePlacement placement;
  const _NativeSlot({required this.ads, required this.placement});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: ads,
        builder: (context, _) {
          final builder = ads.builderFor(placement);
          if (builder == null) return const SizedBox.shrink();
          return Padding(
            padding: const EdgeInsets.only(top: 14, bottom: 8),
            child: SizedBox(
                height: kSmallNativeAdHeight,
                width: double.infinity,
                key: ValueKey(placement.id),
                child: Builder(builder: builder)),
          );
        },
      );
}
