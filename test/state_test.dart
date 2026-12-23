import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mama_journey/state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('gestational age, trimester and progress by due date', () {
    final due = DateTime(2027, 5, 12);
    final p = PregnancyProgress(due, DateTime(2026, 12, 23));
    expect(p.remaining, 140);
    expect(p.week, 20);
    expect(p.day, 0);
    expect(p.trimester, 2);
    expect(p.fraction, .5);
    expect(PregnancyProgress(due, due).week, 40);
    expect(PregnancyProgress(due, DateTime(2027, 5, 19)).week, 41);
    expect(PregnancyProgress(due, DateTime(2027, 5, 19)).fraction, 1);
  });
  test('calendar day difference ignores DST and time of day', () {
    expect(daysBetween(DateTime(2027, 3, 13, 23), DateTime(2027, 3, 14, 1)), 1);
    expect(dayKey(DateTime(2027, 1, 2)), '2027-01-02');
  });
  test('profile, language and diary restore; edit and delete', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final s = MamaState(prefs);
    final d = DateTime(2027, 5, 12);
    await s.setProfile('Anna', d);
    await s.setEnglish(true);
    await s.upsertLog(
      LogEntry(id: 'a', type: 'diary', title: 'First entry', note: '', date: d),
    );
    await s.upsertLog(
      LogEntry(id: 'a', type: 'note', title: 'Edited', note: 'Test', date: d),
    );
    final restored = MamaState(prefs);
    expect(restored.name, 'Anna');
    expect(restored.english, true);
    expect(restored.dueDate, d);
    expect(restored.logsOn(d).single.title, 'Edited');
    await restored.removeLog('a');
    expect(MamaState(prefs).logs, isEmpty);
  });
  test(
    'kick counter persists active session, supports undo and saves history',
    () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final s = MamaState(prefs);
      await s.setKickGoal(12);
      await s.addKick();
      await s.addKick();
      final restored = MamaState(prefs);
      expect(restored.currentKicks.length, 2);
      expect(restored.kickStart, isNotNull);
      await restored.undoKick();
      await restored.finishKicks();
      expect(restored.kickHistory.single.kicks.length, 1);
      expect(restored.currentKicks, isEmpty);
      expect(MamaState(prefs).kickGoal, 12);
    },
  );
  test(
    'contraction survives restoring state and records elapsed time',
    () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final s = MamaState(prefs);
      await s.toggleContraction();
      final restored = MamaState(prefs);
      expect(restored.contractionStart, isNotNull);
      await restored.toggleContraction();
      expect(restored.contractions.length, 1);
      expect(restored.contractionStart, isNull);
      expect(restored.contractions.single.duration.isNegative, false);
    },
  );
  test('bag edits and reset persist', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final s = MamaState(prefs);
    await s.toggleBag('b1');
    await s.addBag('Custom', 'baby');
    expect(MamaState(prefs).bag.first.done, true);
    expect(s.bag.last.vi, 'Custom');
    await s.removeBag(s.bag.last.id);
    expect(s.bag.length, starterBag.length);
    await s.reset();
    expect(MamaState(prefs).bag.first.done, false);
  });
}
