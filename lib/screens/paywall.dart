import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../legal_links.dart';
import '../premium.dart';
import '../state.dart';
import '../theme.dart';
export '../legal_links.dart' show kLegalBaseUrl, termsUrl, privacyUrl;

/// Entry card on the Settings tab. Colours come from the active palette.
class PremiumEntry extends StatelessWidget {
  final MamaState state;
  final PremiumStore? store;
  const PremiumEntry({super.key, required this.state, this.store});
  @override
  Widget build(BuildContext context) {
    final s = state;
    final shape = BorderRadius.circular(24);
    return Container(
      decoration: claySurface(gradient: buttonGradient, radius: 24),
      child: Material(
        color: Colors.transparent,
        borderRadius: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => Navigator.of(context).push(MaterialPageRoute(
            fullscreenDialog: true,
            builder: (_) => PaywallScreen(state: s, store: store),
          )),
          child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 13, 12),
              child: Row(children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: claySurface(
                      color: MamaPalette.current.lavender, radius: 17),
                  child:
                      const Center(child: ClayArt(Clay.babyBooties, size: 44)),
                ),
                const SizedBox(width: 12),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      const Text('mamá. plus',
                          style: TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              letterSpacing: -.7)),
                      const SizedBox(height: 2),
                      Text(
                          s.t('Không quảng cáo · 5 giao diện · Album không giới hạn',
                              'No ads · 5 themes · Unlimited album'),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              color: Colors.white.withAlpha(230),
                              fontSize: 12.5,
                              height: 1.25)),
                    ])),
                const SizedBox(width: 6),
                Icon(MamaIcons.chevronRight, color: Colors.white),
              ])),
        ),
      ),
    );
  }
}

class PaywallScreen extends StatefulWidget {
  final MamaState state;

  /// Null in production until a verified store integration is supplied.
  final PremiumStore? store;
  const PaywallScreen({super.key, required this.state, this.store});
  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends State<PaywallScreen>
    with SingleTickerProviderStateMixin {
  PremiumPeriod selected = PremiumPeriod.yearly;
  Map<PremiumPeriod, PremiumOffer> offers = {};
  bool loading = false, busy = false;
  late final AnimationController _intro = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 950));
  MamaState get s => widget.state;
  PremiumOffer? get offer => offers[selected];
  bool get configured => widget.store != null;

  @override
  void initState() {
    super.initState();
    if (configured) _load();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_intro.isAnimating || _intro.isCompleted) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _intro.value = 1;
    } else {
      _intro.forward();
    }
  }

  @override
  void dispose() {
    _intro.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => loading = true);
    try {
      final result = await widget.store!.loadOffers();
      if (!mounted) return;
      setState(() {
        offers = {
          for (final o in result)
            if (o.productId.trim().isNotEmpty &&
                o.formattedPrice.trim().isNotEmpty &&
                o.billingSummary.trim().isNotEmpty)
              o.period: o,
        };
        if (!offers.containsKey(selected) && offers.isNotEmpty) {
          selected = offers.keys.first;
        }
      });
    } catch (_) {
      if (mounted) setState(() => offers = {});
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  /// Shown instead of any purchase while no store is connected.
  void _comingSoon() => _snack(s.t(
      'Mamá Plus sắp ra mắt. Hiện chưa thể mua và không có khoản phí nào.',
      'Mamá Plus is coming soon. Nothing can be bought yet and you will not be charged.'));

  Future<void> _perform({required bool restore}) async {
    final store = widget.store;
    final current = offer;
    if (store == null) {
      if (restore) {
        _snack(s.t(
            'Chưa có giao dịch nào để khôi phục: cửa hàng chưa được kết nối.',
            'Nothing to restore yet: the store is not connected.'));
      } else {
        _comingSoon();
      }
      return;
    }
    if (busy || loading || (!restore && current == null)) return;
    setState(() => busy = true);
    PremiumResult result;
    try {
      result = restore ? await store.restore() : await store.purchase(current!);
    } catch (_) {
      result = PremiumResult.unavailable;
    }
    if (!mounted) return;
    setState(() => busy = false);
    _snack(switch (result) {
      PremiumResult.verified => s.t(
          'Cửa hàng đã xác minh giao dịch.', 'Purchase verified by the store.'),
      PremiumResult.cancelled =>
        s.t('Đã hủy. Không thay đổi gói.', 'Cancelled. No plan changes.'),
      PremiumResult.pending => s.t(
          'Giao dịch đang chờ xác nhận.', 'Purchase is pending confirmation.'),
      PremiumResult.unavailable =>
        s.t('Chưa thể kết nối cửa hàng.', 'Store unavailable.'),
    });
  }

  Future<void> _open(Uri url) => openLegalPage(context, s, url);

  /// Staggered fade-and-rise for section [i].
  Widget _reveal(int i, Widget child) {
    final start = (i * .09).clamp(0.0, .6);
    final curve = CurvedAnimation(
        parent: _intro,
        curve: Interval(start, start + .4, curve: Curves.easeOutCubic));
    return FadeTransition(
      opacity: curve,
      child: SlideTransition(
          position: Tween(begin: const Offset(0, .06), end: Offset.zero)
              .animate(curve),
          child: child),
    );
  }

  @override
  Widget build(BuildContext context) {
    final canBuy = configured && offer != null && !busy && !loading;
    final saving = yearlySavingPercent(
        offers[PremiumPeriod.monthly], offers[PremiumPeriod.yearly]);
    return Scaffold(
      backgroundColor: cream,
      body: PaletteMotifBackground(
        child: SafeArea(
            child: Center(
                child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(children: [
            Padding(
                padding: const EdgeInsets.fromLTRB(12, 6, 10, 0),
                child: Row(children: [
                  Container(
                    decoration: claySurface(radius: 22),
                    child: IconButton(
                      key: const ValueKey('paywall-close'),
                      tooltip: s.t('Đóng', 'Close'),
                      onPressed: () => Navigator.maybePop(context),
                      icon: Icon(MamaIcons.close, color: ink),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: TextButton.icon(
                        key: const ValueKey('paywall-restore'),
                        onPressed: busy || loading
                            ? null
                            : () => _perform(restore: true),
                        icon: Icon(MamaIcons.history, size: 18, color: purple),
                        label: Text(s.t('Khôi phục', 'Restore purchases'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                color: purple, fontWeight: FontWeight.w800)),
                      ),
                    ),
                  ),
                ])),
            Expanded(
                child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(18, 8, 18, 14),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _reveal(0, _Hero(s: s, comingSoon: !configured)),
                          const SizedBox(height: 18),
                          _reveal(1, _Benefits(s)),
                          const SizedBox(height: 12),
                          _reveal(2, _FreeSafetyNote(s)),
                          const SizedBox(height: 20),
                          _reveal(
                              3,
                              Text(s.t('Chọn gói của mẹ', 'Choose your plan'),
                                  style: TextStyle(
                                      color: ink,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 19,
                                      letterSpacing: -.4))),
                          const SizedBox(height: 12),
                          _reveal(
                              4,
                              Column(children: [
                                _PlanCard(
                                  period: PremiumPeriod.yearly,
                                  s: s,
                                  offer: offers[PremiumPeriod.yearly],
                                  monthly: offers[PremiumPeriod.monthly],
                                  saving: saving,
                                  comingSoon: !configured,
                                  active: selected == PremiumPeriod.yearly,
                                  onTap: busy ? null : _select,
                                ),
                                const SizedBox(height: 10),
                                _PlanCard(
                                  period: PremiumPeriod.monthly,
                                  s: s,
                                  offer: offers[PremiumPeriod.monthly],
                                  comingSoon: !configured,
                                  active: selected == PremiumPeriod.monthly,
                                  onTap: busy ? null : _select,
                                ),
                                const SizedBox(height: 10),
                                _PlanCard(
                                  period: PremiumPeriod.lifetime,
                                  s: s,
                                  offer: offers[PremiumPeriod.lifetime],
                                  comingSoon: !configured,
                                  active: selected == PremiumPeriod.lifetime,
                                  onTap: busy ? null : _select,
                                ),
                              ])),
                          const SizedBox(height: 12),
                          _reveal(
                              5,
                              _TrialNote(
                                  s: s,
                                  offer: offers[selected],
                                  period: selected,
                                  configured: configured)),
                          if (configured && !loading && offers.isEmpty) ...[
                            const SizedBox(height: 6),
                            TextButton(
                                onPressed: busy ? null : _load,
                                child: Text(s.t('Tải lại gói đăng ký',
                                    'Reload subscriptions'))),
                          ],
                        ]))),
            _footer(canBuy),
          ]),
        ))),
      ),
    );
  }

  void _select(PremiumPeriod period) => setState(() => selected = period);

  Widget _footer(bool canBuy) {
    final small = TextStyle(color: muted, fontSize: 11.5, height: 1.35);
    final legal = TextStyle(
        color: purple,
        fontSize: 12,
        fontWeight: FontWeight.w700,
        decoration: TextDecoration.underline,
        decorationColor: purple.withAlpha(110));
    final label = loading
        ? s.t('Đang tải gói…', 'Loading plans…')
        : busy
            ? s.t('Đang xử lý…', 'Please wait…')
            : !configured
                ? s.t('Sắp ra mắt', 'Coming soon')
                : canBuy
                    ? s.t('Tiếp tục với Mamá Plus', 'Continue with Mamá Plus')
                    : s.t('Chưa mở đăng ký', 'Subscriptions unavailable');
    return Container(
      decoration: BoxDecoration(
        color: surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        border: Border(top: BorderSide(color: lilacBorder)),
        boxShadow: [
          BoxShadow(
              color: MamaPalette.current.primary.withAlpha(0x14),
              blurRadius: 16,
              offset: const Offset(0, -4)),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 4),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        if (offer != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(offer!.billingSummary,
                key: const ValueKey('billing-summary'),
                textAlign: TextAlign.center,
                style: small),
          ),
        if (!configured)
          Padding(
            key: const ValueKey('paywall-coming-soon'),
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 1),
                    child: Icon(MamaIcons.info, size: 15, color: muted),
                  ),
                  const SizedBox(width: 5),
                  Flexible(
                    child: Text(
                        s.t('Chưa kết nối cửa hàng · Không phát sinh thanh toán',
                            'Store not connected · No payment will be taken'),
                        textAlign: TextAlign.center,
                        style: small),
                  ),
                ]),
          ),
        // A disabled action still explains itself when tapped.
        GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: configured ? null : _comingSoon,
          child: PrimaryAction(
            key: const ValueKey('paywall-cta'),
            label: label,
            onPressed: canBuy ? () => _perform(restore: false) : null,
            busy: busy,
            icon: configured ? MamaIcons.heart : MamaIcons.clock,
          ),
        ),
        const SizedBox(height: 6),
        Text(
            s.t('Gia hạn tự động, hủy bất cứ lúc nào trong Google Play › Thanh toán và gói đăng ký.',
                'Renews automatically. Cancel any time in Google Play › Payments & subscriptions.'),
            textAlign: TextAlign.center,
            style: small),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            TextButton(
              key: const ValueKey('paywall-terms'),
              onPressed: () => _open(termsUrl),
              style: TextButton.styleFrom(
                  minimumSize: const Size(0, 34),
                  padding: const EdgeInsets.symmetric(horizontal: 8)),
              child: Text(s.t('Điều khoản', 'Terms'), style: legal),
            ),
            Text('·', style: small),
            TextButton(
              key: const ValueKey('paywall-privacy'),
              onPressed: () => _open(privacyUrl),
              style: TextButton.styleFrom(
                  minimumSize: const Size(0, 34),
                  padding: const EdgeInsets.symmetric(horizontal: 8)),
              child: Text(s.t('Quyền riêng tư', 'Privacy'), style: legal),
            ),
            Text('·', style: small),
            TextButton(
              key: const ValueKey('paywall-continue-free'),
              onPressed: () => Navigator.maybePop(context),
              style: TextButton.styleFrom(
                  minimumSize: const Size(0, 34),
                  padding: const EdgeInsets.symmetric(horizontal: 8)),
              child: Text(s.t('Tiếp tục dùng miễn phí', 'Continue for free'),
                  style: TextStyle(
                      color: purple,
                      fontSize: 12,
                      fontWeight: FontWeight.w800)),
            ),
          ],
        ),
      ]),
    );
  }
}

class _Hero extends StatelessWidget {
  final MamaState s;
  final bool comingSoon;
  const _Hero({required this.s, required this.comingSoon});
  @override
  Widget build(BuildContext context) {
    final p = MamaPalette.current;
    final narrow = MediaQuery.sizeOf(context).width < 340 ||
        MediaQuery.textScalerOf(context).scale(16) > 20;
    final stage = SizedBox(
      height: narrow ? 170 : 196,
      child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            ClaySpotlight(Clay.mother,
                size: narrow ? 160 : 186,
                animate: true,
                semanticLabel: s.t('Mẹ bầu', 'Mother')),
            Positioned(
                left: narrow ? 0 : 18,
                top: 18,
                child: const _Orbit(Clay.ultrasound, size: 50, tilt: -.12)),
            Positioned(
                right: narrow ? 0 : 16,
                top: 6,
                child: const _Orbit(Clay.healthReport, size: 46, tilt: .1)),
            Positioned(
                right: narrow ? 6 : 30,
                bottom: 8,
                child: const _Orbit(Clay.babyBooties, size: 42, tilt: -.06)),
            Positioned(
                left: narrow ? 10 : 34,
                bottom: 18,
                child: Icon(MamaIcons.heart, size: 18, color: p.accent)),
          ]),
    );
    return Container(
      decoration: claySurface(gradient: heroGradient, radius: 32),
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 20),
      child: Column(children: [
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Flexible(
            child: Text('mamá.',
                style: TextStyle(
                    color: ink,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -1)),
          ),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
                gradient: buttonGradient,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                      color: p.primary.withAlpha(0x40),
                      blurRadius: 8,
                      offset: const Offset(0, 3))
                ]),
            child: const Text('PLUS',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.6)),
          ),
        ]),
        const SizedBox(height: 6),
        stage,
        const SizedBox(height: 8),
        Text(
            s.t('Yêu thương trọn vẹn từng khoảnh khắc',
                'Cherish every little moment'),
            textAlign: TextAlign.center,
            style: TextStyle(
                color: ink,
                fontSize: 24,
                height: 1.15,
                fontWeight: FontWeight.w900,
                letterSpacing: -.6)),
        const SizedBox(height: 8),
        Text(
            s.t('Không quảng cáo, thêm giao diện, lưu giữ kỷ niệm không giới hạn và báo cáo đẹp để mang theo khi đi khám.',
                'No ads, more themes, unlimited memories and polished reports to bring to your check-ups.'),
            textAlign: TextAlign.center,
            style: TextStyle(color: muted, fontSize: 13.5, height: 1.4)),
        if (comingSoon) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: surface.withAlpha(200),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: p.primary.withAlpha(60)),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(MamaIcons.clock, size: 15, color: purple),
              const SizedBox(width: 6),
              Flexible(
                child: Text(s.t('Sắp ra mắt', 'Coming soon'),
                    style: TextStyle(
                        color: purple,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800)),
              ),
            ]),
          ),
        ],
      ]),
    );
  }
}

/// A small floating clay token around the hero illustration.
class _Orbit extends StatelessWidget {
  final Clay art;
  final double size, tilt;
  const _Orbit(this.art, {required this.size, required this.tilt});
  @override
  Widget build(BuildContext context) => Transform.rotate(
        angle: tilt,
        child: Container(
          width: size,
          height: size,
          decoration: claySurface(color: surface, radius: size * .34),
          child: Center(child: ClayArt(art, size: size * .86)),
        ),
      );
}

class _Benefits extends StatelessWidget {
  final MamaState s;
  const _Benefits(this.s);
  @override
  Widget build(BuildContext context) {
    final items = <(Widget, String, String)>[
      (
        const ClayArt(Clay.sleep, size: 40),
        s.t('Không quảng cáo', 'No ads, ever'),
        s.t('Không gián đoạn khi mẹ đang ghi chép',
            'Nothing in the way while you log'),
      ),
      (
        const _ThemeSwatches(),
        s.t('4 giao diện cao cấp', '4 premium themes'),
        MamaPalette.all
            .where((p) => p.id != MamaPalette.lavenderDream.id)
            .map((p) => s.english ? p.nameEn : p.nameVi)
            .join(' · '),
      ),
      (
        const ClayArt(Clay.photoAlbum, size: 40),
        s.t('Album không giới hạn', 'Unlimited album'),
        s.t('Lưu trọn hành trình, vượt mốc 300 ảnh',
            'Keep every photo, beyond the 300-photo limit'),
      ),
      (
        const ClayArt(Clay.healthReport, size: 40),
        s.t('Báo cáo nâng cao', 'Advanced reports'),
        s.t('Xu hướng cả thai kỳ và bản PDF mang đi khám',
            'Whole-pregnancy trends and a PDF for check-ups'),
      ),
      (
        const ClayArt(Clay.medicalRecords, size: 40),
        s.t('Riêng tư tuyệt đối', 'Extra privacy'),
        s.t('Khóa ứng dụng và sao lưu có mật khẩu',
            'App lock and password-protected backups'),
      ),
    ];
    return Container(
      decoration: claySurface(radius: 26),
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 6),
      child: Column(children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) Divider(height: 1, color: lilacBorder),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(children: [
              Container(
                width: 48,
                height: 48,
                decoration:
                    claySurface(color: lavender, radius: 16, lifted: false),
                child: Center(child: items[i].$1),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(items[i].$2,
                          style: TextStyle(
                              color: ink,
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              height: 1.2)),
                      const SizedBox(height: 2),
                      Text(items[i].$3,
                          style: TextStyle(
                              color: muted, fontSize: 12, height: 1.3)),
                    ]),
              ),
              const SizedBox(width: 8),
              Icon(MamaIcons.checkCircle, color: purple, size: 21),
            ]),
          ),
        ],
      ]),
    );
  }
}

/// Four dots, each painted with another palette's own button colours.
class _ThemeSwatches extends StatelessWidget {
  const _ThemeSwatches();
  @override
  Widget build(BuildContext context) {
    final others = MamaPalette.all
        .where((p) => p.id != MamaPalette.lavenderDream.id)
        .take(4)
        .toList();
    return SizedBox.square(
      dimension: 36,
      child: Wrap(spacing: 4, runSpacing: 4, children: [
        for (final p in others)
          Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                  colors: [p.primaryTop, p.primaryBottom],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight),
              border: Border.all(color: Colors.white, width: 1.5),
            ),
          ),
      ]),
    );
  }
}

/// Reassures that nothing safety-related is ever behind the paywall.
class _FreeSafetyNote extends StatelessWidget {
  final MamaState s;
  const _FreeSafetyNote(this.s);
  @override
  Widget build(BuildContext context) => Container(
        key: const ValueKey('paywall-safety-free'),
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        decoration: BoxDecoration(
          color: mint,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white, width: 1.2),
        ),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(MamaIcons.shield, color: purple, size: 20),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
                s.t('Đếm cú đạp, bấm giờ cơn gò, huyết áp, dấu hiệu cảnh báo và bài viết sức khỏe luôn miễn phí.',
                    'Kick counter, contraction timer, blood pressure, warning signs and health articles are always free.'),
                style: TextStyle(color: ink, fontSize: 12.5, height: 1.35)),
          ),
        ]),
      );
}

class _PlanCard extends StatelessWidget {
  final PremiumPeriod period;
  final MamaState s;
  final PremiumOffer? offer, monthly;
  final int? saving;
  final bool comingSoon, active;
  final ValueChanged<PremiumPeriod>? onTap;
  const _PlanCard({
    required this.period,
    required this.s,
    required this.offer,
    required this.comingSoon,
    required this.active,
    required this.onTap,
    this.monthly,
    this.saving,
  });

  String get _name => switch (period) {
        PremiumPeriod.yearly => s.t('Gói theo năm', 'Yearly'),
        PremiumPeriod.monthly => s.t('Gói theo tháng', 'Monthly'),
        PremiumPeriod.lifetime => s.t('Trọn đời', 'Lifetime'),
      };

  String get _detail => switch (period) {
        PremiumPeriod.yearly => (offer?.freeTrialDays ?? 0) > 0
            ? s.t('${offer!.freeTrialDays} ngày dùng thử miễn phí',
                '${offer!.freeTrialDays}-day free trial')
            : s.t('12 tháng, trả một lần mỗi năm', '12 months, billed yearly'),
        PremiumPeriod.monthly =>
          s.t('Linh hoạt, hủy bất cứ lúc nào', 'Flexible, cancel any time'),
        PremiumPeriod.lifetime =>
          s.t('Trả một lần, dùng mãi mãi', 'Pay once, keep it forever'),
      };

  /// e.g. "33.250 ₫/tháng" for the yearly plan, from store micros only.
  String? get _perMonth {
    final micros = offer?.priceAmountMicros, code = offer?.currencyCode;
    if (period != PremiumPeriod.yearly || micros == null || code == null) {
      return null;
    }
    try {
      final f = NumberFormat.simpleCurrency(
          name: code, locale: s.english ? 'en' : 'vi');
      return s.t('${f.format(micros / 12 / 1e6)}/tháng',
          '${f.format(micros / 12 / 1e6)}/month');
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = MamaPalette.current;
    final yearly = period == PremiumPeriod.yearly;
    final still = MediaQuery.disableAnimationsOf(context);
    final price = offer?.formattedPrice ??
        (comingSoon
            ? s.t('Sắp có', 'Soon')
            : s.t('Chưa có giá', 'Unavailable'));
    final badge = yearly
        ? (saving != null
            ? s.t('Tiết kiệm $saving%', 'Save $saving%')
            : s.t('Phổ biến nhất', 'Most popular'))
        : null;
    final perMonth = _perMonth;
    final card = AnimatedContainer(
      duration: still ? Duration.zero : const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      padding: EdgeInsets.fromLTRB(14, yearly ? 18 : 14, 14, 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: active
            ? LinearGradient(
                colors: [surface, Color.lerp(surface, p.lavender, .85)!],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight)
            : null,
        color: active ? null : surface,
        border: Border.all(
            color: active ? p.primary : p.border, width: active ? 2 : 1.2),
        boxShadow: [
          BoxShadow(
              color: p.primary.withAlpha(active ? 0x2A : 0x10),
              blurRadius: active ? 16 : 8,
              offset: const Offset(0, 5)),
        ],
      ),
      child: Row(children: [
        AnimatedContainer(
          duration: still ? Duration.zero : const Duration(milliseconds: 220),
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: active ? buttonGradient : null,
            border: active ? null : Border.all(color: p.muted, width: 1.6),
          ),
          child: active
              ? Icon(MamaIcons.check, color: Colors.white, size: 15)
              : null,
        ),
        const SizedBox(width: 12),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(_name,
                style: TextStyle(
                    color: ink, fontWeight: FontWeight.w900, fontSize: 16)),
            const SizedBox(height: 2),
            Text(_detail,
                style: TextStyle(color: muted, fontSize: 12, height: 1.25)),
          ]),
        ),
        const SizedBox(width: 8),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 132),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(price,
                      textAlign: TextAlign.end,
                      style: TextStyle(
                          color: active ? purple : ink,
                          fontWeight: FontWeight.w900,
                          fontSize: offer == null ? 14 : 18)),
                ),
                if (perMonth != null)
                  Text(perMonth,
                      textAlign: TextAlign.end,
                      style: TextStyle(color: muted, fontSize: 11.5)),
              ]),
        ),
      ]),
    );
    return Semantics(
      selected: active,
      button: true,
      label: _name,
      child: Stack(clipBehavior: Clip.none, children: [
        Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(22),
          child: InkWell(
            key: ValueKey('paywall-${period.name}'),
            borderRadius: BorderRadius.circular(22),
            onTap: onTap == null ? null : () => onTap!(period),
            child: AnimatedScale(
              scale: active || still ? 1 : .985,
              duration:
                  still ? Duration.zero : const Duration(milliseconds: 220),
              child: card,
            ),
          ),
        ),
        if (badge != null)
          Positioned(
            top: -11,
            right: 16,
            child: Container(
              key: const ValueKey('paywall-badge'),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                gradient: buttonGradient,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white, width: 1.5),
                boxShadow: [
                  BoxShadow(
                      color: p.primary.withAlpha(0x33),
                      blurRadius: 6,
                      offset: const Offset(0, 2)),
                ],
              ),
              child: Text(badge,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w900,
                      letterSpacing: .2)),
            ),
          ),
      ]),
    );
  }
}

class _TrialNote extends StatelessWidget {
  final MamaState s;
  final PremiumOffer? offer;
  final PremiumPeriod period;
  final bool configured;
  const _TrialNote(
      {required this.s,
      required this.offer,
      required this.period,
      required this.configured});
  @override
  Widget build(BuildContext context) {
    final days = offer?.freeTrialDays ?? 0;
    final text = !configured
        ? s.t(
            'Gói năm dự kiến có 7 ngày dùng thử miễn phí. Google Play sẽ nhắc trước khi tính phí.',
            'The yearly plan is planned to include a 7-day free trial. Google Play reminds you before any charge.')
        : period == PremiumPeriod.lifetime
            ? s.t('Thanh toán một lần, không gia hạn.',
                'One-time payment, no renewal.')
            : days > 0
                ? s.t(
                    'Miễn phí $days ngày đầu, hủy trước khi hết hạn dùng thử để không bị tính phí.',
                    'Free for $days days. Cancel before the trial ends and you will not be charged.')
                : s.t('Không có dùng thử cho gói này.',
                    'No free trial for this plan.');
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.only(top: 1),
        child: Icon(MamaIcons.info, size: 16, color: muted),
      ),
      const SizedBox(width: 7),
      Expanded(
        child: Text(text,
            key: const ValueKey('paywall-trial-note'),
            style: TextStyle(color: muted, fontSize: 12, height: 1.4)),
      ),
    ]);
  }
}
