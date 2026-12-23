import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mama_journey/main.dart';
import 'package:mama_journey/state.dart';
import 'package:mama_journey/screens/splash.dart';
import 'package:lottie/lottie.dart';

void main() {
  testWidgets('onboarding to due-date setup and home for a new account',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    SharedPreferences.setMockInitialValues({});
    final state = MamaState(await SharedPreferences.getInstance());
    await tester
        .runAsync(() => AssetLottie(AnimatedSplash.animationAsset).load());
    await tester.pumpWidget(MamaApp(state: state));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(Lottie), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1500));
    expect(find.byType(Lottie), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('language-vi')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('language-confirm')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('welcome-start')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('welcome-start')));
    await tester.pumpAndSettle();
    expect(find.text('Cùng mẹ đón bé\nlớn lên mỗi tuần'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    await tester.tap(find.byKey(const ValueKey('intro-skip')));
    await tester.pumpAndSettle();
    expect(find.text('Ngày dự sinh'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Linh');
    await tester.tap(find.text('Tính hoặc nhập ngày dự sinh'));
    await tester.pumpAndSettle();
    final method = find.byKey(const ValueKey('dating-method-dueDate'));
    await tester.ensureVisible(method);
    await tester.tap(method);
    await tester.pumpAndSettle();
    final reference = find.byKey(const ValueKey('dating-reference'));
    await tester.ensureVisible(reference);
    await tester.tap(reference);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xác nhận ngày'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Áp dụng ngày dự sinh'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Bắt đầu hành trình'), 160,
        scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Bắt đầu hành trình'));
    await tester.pumpAndSettle();
    expect(state.ready, isTrue);
    expect(state.name, 'Linh');
    expect(find.byType(Shell), findsOneWidget);
    expect(MamaState(state.prefs).dueDate, state.dueDate);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
  testWidgets('dashboard and bottom navigation appear with profile', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final state = MamaState(await SharedPreferences.getInstance());
    await state.setProfile(
      'Anna',
      DateTime.now().add(const Duration(days: 140)),
    );
    await tester
        .runAsync(() => AssetLottie(AnimatedSplash.animationAsset).load());
    await tester.pumpWidget(MamaApp(state: state));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(Lottie), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1500));
    expect(find.byType(Lottie), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Chào Anna!'), findsOneWidget);
    expect(find.text('Tuần 20'), findsOneWidget);
    await tester.tap(find.text('Lịch').first);
    await tester.pumpAndSettle();
    expect(find.text('Lịch thai kỳ'), findsOneWidget);
    await tester.tap(find.text('Công cụ').first);
    await tester.pumpAndSettle();
    expect(find.text('Công cụ cho mẹ'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
