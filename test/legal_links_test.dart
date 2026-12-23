import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mama_journey/screens/paywall.dart';
import 'package:mama_journey/screens/profile.dart';
import 'qa_fixture.dart';

const _channel = MethodChannel('plugins.flutter.io/url_launcher');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadQAFonts);

  final opened = <String>[];
  var succeed = true;
  setUp(() {
    opened.clear();
    succeed = true;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, (call) async {
      if (call.method == 'canLaunch') return true;
      opened.add((call.arguments as Map)['url'] as String);
      return succeed;
    });
  });
  tearDown(() => TestDefaultBinaryMessengerBinding
      .instance.defaultBinaryMessenger
      .setMockMethodCallHandler(_channel, null));

  Future<void> pumpSettings(WidgetTester t) async {
    const size = Size(390, 4000);
    await t.binding.setSurfaceSize(size);
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = size;
    addTearDown(() {
      t.view.resetPhysicalSize();
      t.view.resetDevicePixelRatio();
      return t.binding.setSurfaceSize(null);
    });
    final s = await qaState(english: true, populated: false);
    await t.pumpWidget(
        qaApp(Scaffold(body: SettingsScreen(state: s)), english: true));
    await t.pumpAndSettle();
  }

  Future<void> tap(WidgetTester t, Finder f) async {
    await t.ensureVisible(f);
    await t.pumpAndSettle();
    await t.tap(f);
    await t.pumpAndSettle();
  }

  test('legal pages point at the hosted docs files', () {
    expect(privacyUrl.toString(), '$kLegalBaseUrl/privacy-policy.html');
    expect(termsUrl.toString(), '$kLegalBaseUrl/terms-of-service.html');
    expect(privacyUrl.scheme, 'https');
  });

  testWidgets('settings opens the privacy policy and terms', (t) async {
    await pumpSettings(t);
    await tap(t, find.byKey(const ValueKey('profile-privacy-policy')));
    await tap(t, find.byKey(const ValueKey('profile-terms')));
    expect(opened, [privacyUrl.toString(), termsUrl.toString()]);
    expect(find.text('Privacy policy'), findsOneWidget);
    expect(find.text('Terms of use'), findsOneWidget);
  });

  testWidgets('a link that cannot open says so', (t) async {
    succeed = false;
    await pumpSettings(t);
    await tap(t, find.byKey(const ValueKey('profile-privacy-policy')));
    expect(find.text('Could not open the link.'), findsOneWidget);
  });

  testWidgets('paywall links open the same pages', (t) async {
    final s = await qaState(english: true, populated: false);
    await t.binding.setSurfaceSize(const Size(390, 1700));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(qaApp(PaywallScreen(state: s), english: true));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('paywall-terms')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('paywall-privacy')));
    await t.pumpAndSettle();
    expect(opened, [termsUrl.toString(), privacyUrl.toString()]);
  });
}
