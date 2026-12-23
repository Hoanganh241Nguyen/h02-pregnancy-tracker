import 'dart:async';
import 'dart:io' show Platform;

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'firebase_setup.dart';
import 'onboarding_ads.dart';

/// Every in-content ad placement. All of them use the small native template.
/// Full-screen formats are intentionally not wired yet.
enum AdPlacement {
  language('native_language'),
  welcome('native_welcome'),
  onboardingTracking('native_onboarding_2'),
  onboardingMemories('native_onboarding_3'),
  notificationSettings('native_notification_settings'),
  home('native_home'),
  guideList('native_guide_list'),
  article('native_article'),
  tools('native_tools'),
  calendar('native_calendar');

  final String id;
  const AdPlacement(this.id);

  static AdPlacement fromOnboarding(OnboardingNativePlacement p) => switch (p) {
        OnboardingNativePlacement.language => language,
        OnboardingNativePlacement.welcome => welcome,
        OnboardingNativePlacement.tracking => onboardingTracking,
        OnboardingNativePlacement.memories => onboardingMemories,
        OnboardingNativePlacement.notificationSettings => notificationSettings,
      };

  /// Remote Config switch, e.g. `ads_native_home_enabled`.
  String get remoteKey => 'ads_${id}_enabled';

  /// Remote Config ad unit, e.g. `ads_native_home_unit_android`. Empty means
  /// the built-in unit.
  String unitKey(bool ios) => 'ads_${id}_unit_${ios ? 'ios' : 'android'}';
}

/// AdMob integration (Google test IDs until real ones are configured).
///
/// Privacy: requests carry no keywords, content URLs or user data. Pregnancy,
/// health, photo and profile data must never be added to an [AdRequest].
class AdsService {
  AdsService._();

  /// Google's public test IDs. Replace with the app's AdMob IDs before release
  /// (the App ID also lives in AndroidManifest.xml and Info.plist).
  static const _androidNativeUnit = 'ca-app-pub-3940256099942544/2247696110';
  static const _iosNativeUnit = 'ca-app-pub-3940256099942544/3986624511';

  /// Unit per placement; all share the test unit for now. Give each placement
  /// its own AdMob unit in production so revenue can be compared per screen.
  static String unitId(AdPlacement placement) {
    final ios = Platform.isIOS;
    final remote = AppFirebase.remoteString(placement.unitKey(ios)).trim();
    if (validUnitId(remote)) return remote;
    return ios ? _iosNativeUnit : _androidNativeUnit;
  }

  /// AdMob unit ids look like `ca-app-pub-<publisher>/<unit>`; anything else
  /// from the console is ignored so a typo cannot break ad loading.
  static bool validUnitId(String id) =>
      RegExp(r'^ca-app-pub-\d{16}/\d{10}$').hasMatch(id);

  /// Minutes before the long-lived settings slot asks for a fresh creative.
  static Duration get refreshInterval {
    final m = AppFirebase.remoteInt('ads_native_refresh_minutes');
    return Duration(minutes: m < 15 || m > 60 ? 55 : m);
  }

  /// Height of the small native template inside the app.
  static const double smallNativeHeight = kSmallNativeAdHeight;

  /// True once consent allows requests and the SDK has started.
  static final ValueNotifier<bool> available = ValueNotifier(false);

  /// Set to true by a *verified* Mamá Plus purchase (ad-free benefit).
  static final ValueNotifier<bool> adsRemoved = ValueNotifier(false);

  static bool get active => available.value && !adsRemoved.value;

  static bool enabled(AdPlacement placement) =>
      active &&
      AppFirebase.remoteBool('ads_enabled') &&
      AppFirebase.remoteBool(placement.remoteKey);

  /// Defaults so every placement is on unless Remote Config turns it off.
  static void registerRemoteDefaults() {
    AppFirebase.remoteDefaults['ads_enabled'] = true;
    AppFirebase.remoteDefaults['ads_native_refresh_minutes'] = 55;
    for (final p in AdPlacement.values) {
      AppFirebase.remoteDefaults[p.remoteKey] = true;
      AppFirebase.remoteDefaults[p.unitKey(false)] = '';
      AppFirebase.remoteDefaults[p.unitKey(true)] = '';
    }
  }

  static Future<void> init() async {
    if (kIsWeb || !(Platform.isAndroid || Platform.isIOS)) return;
    try {
      await _gatherConsent();
      if (!await ConsentInformation.instance.canRequestAds()) return;
      await MobileAds.instance.initialize();
      available.value = true;
    } catch (e) {
      debugPrint('[ads] not available: $e');
    }
  }

  /// Google UMP: shows the consent form only where it is required (EEA, UK,
  /// Switzerland). Elsewhere it completes without any UI.
  static Future<void> _gatherConsent() {
    final done = Completer<void>();
    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      () async {
        await ConsentForm.loadAndShowConsentFormIfRequired((error) {
          if (error != null) debugPrint('[ads] consent form: ${error.message}');
        });
        if (!done.isCompleted) done.complete();
      },
      (error) {
        debugPrint('[ads] consent info: ${error.message}');
        if (!done.isCompleted) done.complete();
      },
    );
    return done.future.timeout(const Duration(seconds: 12), onTimeout: () {});
  }

  /// Opens the UMP privacy options form (for a "Privacy choices" setting).
  static Future<bool> privacyOptionsRequired() async =>
      await ConsentInformation.instance.getPrivacyOptionsRequirementStatus() ==
      PrivacyOptionsRequirementStatus.required;

  static void showPrivacyOptions() =>
      ConsentForm.showPrivacyOptionsForm((error) {
        if (error != null) debugPrint('[ads] privacy options: ${error.message}');
      });

  static NativeTemplateStyle _style() {
    const ink = Color(0xFF3A1654);
    const muted = Color(0xFF7A6A88);
    return NativeTemplateStyle(
      templateType: TemplateType.small,
      mainBackgroundColor: const Color(0xFFFFFBFF),
      cornerRadius: 18,
      callToActionTextStyle: NativeTemplateTextStyle(
        textColor: Colors.white,
        backgroundColor: const Color(0xFF7B3FC8),
        style: NativeTemplateFontStyle.bold,
        size: 14,
      ),
      primaryTextStyle: NativeTemplateTextStyle(
          textColor: ink, style: NativeTemplateFontStyle.bold, size: 15),
      secondaryTextStyle: NativeTemplateTextStyle(textColor: muted, size: 13),
      tertiaryTextStyle: NativeTemplateTextStyle(textColor: muted, size: 12),
    );
  }

  /// Loads one small native ad. The caller owns [NativeAd.dispose].
  static NativeAd load(
    AdPlacement placement, {
    required void Function(NativeAd ad) onLoaded,
    void Function()? onFailed,
  }) {
    final ad = NativeAd(
      adUnitId: unitId(placement),
      request: const AdRequest(),
      nativeTemplateStyle: _style(),
      listener: NativeAdListener(
        onAdLoaded: (ad) => onLoaded(ad as NativeAd),
        onAdFailedToLoad: (ad, error) {
          debugPrint('[ads] ${placement.id} no fill: ${error.code}');
          ad.dispose();
          onFailed?.call();
        },
        onPaidEvent: (ad, valueMicros, precision, currency) =>
            _logRevenue(placement, ad, valueMicros, currency),
      ),
    );
    ad.load();
    return ad;
  }

  /// Sends impression revenue to Firebase so each placement can be compared.
  static void _logRevenue(
      AdPlacement placement, Ad ad, double valueMicros, String currency) {
    if (!AppFirebase.ready) return;
    unawaited(FirebaseAnalytics.instance
        .logAdImpression(
          adPlatform: 'admob',
          adSource: ad.responseInfo?.loadedAdapterResponseInfo?.adSourceName,
          adFormat: 'native',
          adUnitName: placement.id,
          value: valueMicros / 1e6,
          currency: currency,
        )
        .catchError((_) {}));
  }

  static final Map<OnboardingNativePlacement, NativeAd> _slotAds = {};
  static Timer? _slotRefresh;

  /// Fills the existing [OnboardingAdSlots] with small native ads. Onboarding
  /// placements are requested only during the first run, so unused requests do
  /// not lower the show rate.
  static void attachSlots(OnboardingAdSlots slots,
      {required bool Function() firstRun}) {
    void fill(OnboardingNativePlacement p) {
      final placement = AdPlacement.fromOnboarding(p);
      if (!enabled(placement)) return;
      load(placement, onLoaded: (ad) {
        _slotAds.remove(p)?.dispose();
        if (!active) {
          ad.dispose();
          return;
        }
        _slotAds[p] = ad;
        slots.setReady(p, (_) => AdWidget(ad: ad));
      });
    }

    void start() {
      if (!active) return;
      for (final p in OnboardingNativePlacement.values) {
        if (p == OnboardingNativePlacement.notificationSettings || firstRun()) {
          fill(p);
        }
      }
      // Native ads expire after about an hour; keep the settings one fresh.
      _slotRefresh?.cancel();
      _slotRefresh = Timer.periodic(refreshInterval,
          (_) => fill(OnboardingNativePlacement.notificationSettings));
    }

    void stop() {
      _slotRefresh?.cancel();
      slots.clearAll();
      for (final ad in _slotAds.values) {
        ad.dispose();
      }
      _slotAds.clear();
    }

    available.addListener(() => active ? start() : stop());
    adsRemoved.addListener(() => active ? start() : stop());
    // A console change can switch a placement off (or on) while open.
    AppFirebase.remoteVersion.addListener(() {
      for (final p in OnboardingNativePlacement.values) {
        if (!enabled(AdPlacement.fromOnboarding(p))) {
          slots.clear(p);
          _slotAds.remove(p)?.dispose();
        }
      }
    });
    if (active) start();
  }

  /// Frees onboarding creatives once the first run is over.
  static void releaseOnboarding(OnboardingAdSlots slots) {
    for (final p in OnboardingNativePlacement.values) {
      if (p == OnboardingNativePlacement.notificationSettings) continue;
      slots.clear(p);
      _slotAds.remove(p)?.dispose();
    }
  }
}

/// A small native ad for in-content placements. Collapses to nothing until an
/// ad has loaded, when ads are off, or on no fill: no placeholder or skeleton.
class SmallNativeAd extends StatefulWidget {
  final AdPlacement placement;
  final EdgeInsetsGeometry padding;
  const SmallNativeAd(this.placement,
      {super.key, this.padding = const EdgeInsets.only(bottom: 15)});

  @override
  State<SmallNativeAd> createState() => _SmallNativeAdState();
}

class _SmallNativeAdState extends State<SmallNativeAd> {
  NativeAd? _ad;
  bool _loaded = false;

  /// False inside hidden tabs (the shell wraps them in a disabled TickerMode).
  /// Ads are requested and shown only where the user can actually see them.
  bool _onScreen = false;

  @override
  void initState() {
    super.initState();
    AdsService.available.addListener(_sync);
    AdsService.adsRemoved.addListener(_sync);
    AppFirebase.remoteVersion.addListener(_sync);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final onScreen = TickerMode.valuesOf(context).enabled;
    if (onScreen == _onScreen && _ad != null) return;
    _onScreen = onScreen;
    _sync();
  }

  void _sync() {
    if (!AdsService.enabled(widget.placement)) {
      _release();
      return;
    }
    if (_ad != null || !_onScreen) return;
    _ad = AdsService.load(widget.placement, onLoaded: (_) {
      if (mounted) setState(() => _loaded = true);
    }, onFailed: () {
      _ad = null;
    });
  }

  void _release() {
    _ad?.dispose();
    _ad = null;
    if (_loaded && mounted) setState(() => _loaded = false);
    _loaded = false;
  }

  @override
  void dispose() {
    AdsService.available.removeListener(_sync);
    AdsService.adsRemoved.removeListener(_sync);
    AppFirebase.remoteVersion.removeListener(_sync);
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ad = _ad;
    if (!_loaded || ad == null || !_onScreen) return const SizedBox.shrink();
    // The template draws the "Ad" attribution and AdChoices itself.
    return Padding(
      padding: widget.padding,
      child: SizedBox(
        key: ValueKey(widget.placement.id),
        height: AdsService.smallNativeHeight,
        width: double.infinity,
        child: AdWidget(ad: ad),
      ),
    );
  }
}
