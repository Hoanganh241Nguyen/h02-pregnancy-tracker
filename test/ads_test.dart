import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
// ignore: implementation_imports
import 'package:google_mobile_ads/src/ad_instance_manager.dart'
    show AdMessageCodec;
import 'package:flutter_test/flutter_test.dart';
import 'package:mama_journey/ads.dart';
import 'package:mama_journey/firebase_setup.dart';
import 'package:mama_journey/onboarding_ads.dart';

void main() {
  tearDown(() {
    AdsService.available.value = false;
    AdsService.adsRemoved.value = false;
  });

  test('onboarding slots keep their AdMob placement ids', () {
    for (final p in OnboardingNativePlacement.values) {
      expect(AdPlacement.fromOnboarding(p).id, p.id);
    }
    final ids = AdPlacement.values.map((p) => p.id).toSet();
    expect(ids.length, AdPlacement.values.length);
  });

  test('every placement defaults to on and can be switched remotely', () {
    AdsService.registerRemoteDefaults();
    expect(AppFirebase.remoteBool('ads_enabled'), isTrue);
    for (final p in AdPlacement.values) {
      expect(p.remoteKey, 'ads_${p.id}_enabled');
      expect(AppFirebase.remoteBool(p.remoteKey), isTrue);
    }
  });

  test('unit ids and refresh come from Remote Config with safe fallbacks',
      () {
    AdsService.registerRemoteDefaults();
    for (final p in AdPlacement.values) {
      expect(p.unitKey(false), 'ads_${p.id}_unit_android');
      expect(AppFirebase.remoteString(p.unitKey(true)), '');
    }
    expect(AdsService.validUnitId('ca-app-pub-3940256099942544/2247696110'),
        isTrue);
    expect(AdsService.validUnitId('ca-app-pub-3940256099942544~3347511713'),
        isFalse);
    expect(AdsService.validUnitId(''), isFalse);
    expect(AdsService.refreshInterval, const Duration(minutes: 55));
    AppFirebase.remoteDefaults['ads_native_refresh_minutes'] = 5;
    expect(AdsService.refreshInterval, const Duration(minutes: 55));
    AppFirebase.remoteDefaults['ads_native_refresh_minutes'] = 30;
    expect(AdsService.refreshInterval, const Duration(minutes: 30));
    AdsService.registerRemoteDefaults();
  });

  test('ads stay off until the SDK is ready and after ad removal', () {
    AdsService.registerRemoteDefaults();
    expect(AdsService.enabled(AdPlacement.home), isFalse);
    AdsService.available.value = true;
    expect(AdsService.enabled(AdPlacement.home), isTrue);
    AdsService.adsRemoved.value = true;
    expect(AdsService.enabled(AdPlacement.home), isFalse);
  });

  testWidgets('small native leaves no gap or placeholder without an ad',
      (t) async {
    await t.pumpWidget(const MaterialApp(
        home: Scaffold(
            body: Column(children: [
      Text('above'),
      SmallNativeAd(AdPlacement.home),
      Text('below'),
    ]))));
    expect(find.byKey(const ValueKey('native_home')), findsNothing);
    expect(t.getSize(find.byType(SmallNativeAd)), Size.zero);
  });

  testWidgets('hidden tabs do not request ads', (t) async {
    AdsService.registerRemoteDefaults();
    AdsService.available.value = true;
    final calls = <MethodCall>[];
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        MethodChannel('plugins.flutter.io/google_mobile_ads',
            StandardMethodCodec(AdMessageCodec())), (call) async {
      calls.add(call);
      return null;
    });
    await t.pumpWidget(const MaterialApp(
        home: TickerMode(
            enabled: false, child: SmallNativeAd(AdPlacement.tools))));
    await t.pump();
    expect(calls.where((c) => c.method == 'loadNativeAd'), isEmpty);
    await t.pumpWidget(const MaterialApp(
        home: TickerMode(
            enabled: true, child: SmallNativeAd(AdPlacement.tools))));
    await t.pump();
    expect(calls.where((c) => c.method == 'loadNativeAd'), hasLength(1));
    await t.pumpWidget(const SizedBox.shrink());
  });

  test('small template height is the shared slot height', () {
    expect(AdsService.smallNativeHeight, kSmallNativeAdHeight);
    expect(kSmallNativeAdHeight, inInclusiveRange(90, 130));
  });
}
