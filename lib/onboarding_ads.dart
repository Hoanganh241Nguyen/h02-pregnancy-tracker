import 'package:flutter/material.dart';

/// Height of the small native ad template used by every slot.
const double kSmallNativeAdHeight = 116;

/// Stable IDs for an optional AdMob/MAX adapter. No SDK or ad requests here.
enum OnboardingNativePlacement {
  language('native_language'),
  welcome('native_welcome'),
  tracking('native_onboarding_2'),
  memories('native_onboarding_3'),
  notificationSettings('native_notification_settings');

  final String id;
  const OnboardingNativePlacement(this.id);
}

/// The caller owns the SDK, consent, ad requests and native-ad disposal.
/// Register a builder ONLY after a real native ad is loaded. Remove/clear it on
/// no fill, expiry, or consent withdrawal. Never pass health/profile data.
/// Only the visible intro page invokes its builder; the widget supplied by
/// the adapter must render the actual ad attribution and AdChoices.
class OnboardingAdSlots extends ChangeNotifier {
  final Map<OnboardingNativePlacement, WidgetBuilder> _loaded = {};

  WidgetBuilder? builderFor(OnboardingNativePlacement placement) =>
      _loaded[placement];

  void setReady(OnboardingNativePlacement placement, WidgetBuilder builder) {
    _loaded[placement] = builder;
    notifyListeners();
  }

  void clear(OnboardingNativePlacement placement) {
    if (_loaded.remove(placement) != null) notifyListeners();
  }

  void clearAll() {
    if (_loaded.isEmpty) return;
    _loaded.clear();
    notifyListeners();
  }
}
