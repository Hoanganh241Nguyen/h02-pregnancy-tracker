import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mama_journey/app_lock.dart';
import 'package:mama_journey/backup.dart';
import 'package:mama_journey/sha256.dart';
import 'package:mama_journey/state.dart';
import 'package:mama_journey/screens/security.dart';
import 'package:mama_journey/theme.dart';

String hex(List<int> b) =>
    b.map((v) => v.toRadixString(16).padLeft(2, '0')).join();

Future<MamaState> stateWith(Directory photos) async {
  SharedPreferences.setMockInitialValues({});
  return MamaState(await SharedPreferences.getInstance(),
      photoStore: PhotoStore(directoryOverride: () async => photos));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('sha256', () {
    test('matches FIPS 180-4 test vectors', () {
      expect(hex(sha256(utf8.encode(''))),
          'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855');
      expect(hex(sha256(utf8.encode('abc'))),
          'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad');
      expect(
          hex(sha256(utf8.encode(
              'abcdbcdecdefdefgefghfghighijhijkijkljklmklmnlmnomnopnopq'))),
          '248d6a61d20638b8e5c026930c3e6039a33ce45964ff2167f6ecedd419db06c1');
    });
  });

  group('AppLock', () {
    late SharedPreferences prefs;
    late DateTime now;
    AppLock make() => AppLock(prefs, clock: () => now);

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
      now = DateTime(2026, 12, 22, 9);
    });

    test('is off by default and stores no PIN in plain text', () async {
      final lock = make();
      expect(lock.enabled, isFalse);
      expect(lock.locked, isFalse);
      await lock.setPin('2580');
      expect(prefs.getString(AppLock.storageKey), isNot(contains('2580')));
      final reopened = make();
      expect(reopened.enabled, isTrue);
      expect(reopened.locked, isTrue, reason: 'cold start is locked');
      expect(await reopened.unlock('2580'), PinCheck.ok);
      expect(reopened.locked, isFalse);
    });

    test('rejects invalid PINs', () async {
      final lock = make();
      expect(() => lock.setPin('12'), throwsArgumentError);
      expect(() => lock.setPin('12a4'), throwsArgumentError);
    });

    test('wrong PINs lead to a timed lockout that survives restart', () async {
      final lock = make();
      await lock.setPin('1111');
      for (var i = 1; i < AppLock.freeAttempts; i++) {
        expect(await lock.unlock('0000'), PinCheck.wrong);
      }
      expect(await lock.unlock('0000'), PinCheck.lockedOut);
      expect(await lock.unlock('1111'), PinCheck.lockedOut,
          reason: 'even the right PIN waits during lockout');
      final reopened = make();
      expect(reopened.lockoutRemaining, greaterThan(Duration.zero));
      now = now.add(AppLock.lockoutDuration);
      expect(await reopened.unlock('1111'), PinCheck.ok);
      expect(reopened.failedAttempts, 0);
    });

    test('relocks after the auto-lock delay, not during system pickers',
        () async {
      final lock = make();
      await lock.setPin('1234');
      await lock.unlock('1234');
      await lock.setAutoLock(60);

      lock.didChangeAppLifecycleState(AppLifecycleState.paused);
      expect(lock.obscured, isTrue);
      now = now.add(const Duration(seconds: 30));
      lock.didChangeAppLifecycleState(AppLifecycleState.resumed);
      expect(lock.locked, isFalse);
      expect(lock.obscured, isFalse);

      lock.didChangeAppLifecycleState(AppLifecycleState.paused);
      now = now.add(const Duration(seconds: 61));
      lock.didChangeAppLifecycleState(AppLifecycleState.resumed);
      expect(lock.locked, isTrue);
      await lock.unlock('1234');

      AppLock.current = lock;
      await AppLock.external(() async {
        lock.didChangeAppLifecycleState(AppLifecycleState.paused);
        now = now.add(const Duration(minutes: 10));
        lock.didChangeAppLifecycleState(AppLifecycleState.resumed);
      });
      expect(lock.locked, isFalse);
      AppLock.current = null;
    });

    test('disable clears the PIN and biometric choice', () async {
      final lock = make();
      await lock.setPin('1234');
      await lock.setBiometric(true);
      await lock.disable();
      final reopened = make();
      expect(reopened.enabled, isFalse);
      expect(reopened.biometric, isFalse);
      expect(reopened.locked, isFalse);
    });

    test('biometric unlock only when enabled and available', () async {
      var prompts = 0;
      final lock = AppLock(prefs,
          clock: () => now,
          biometricAvailableOverride: () async => true,
          authenticateOverride: () async {
            prompts++;
            return true;
          });
      await lock.setPin('1234');
      lock.locked = true;
      await lock.refreshBiometricAvailability();
      const args = (title: 't', subtitle: 's', cancel: 'c');
      expect(
          await lock.unlockWithBiometric(
              title: args.title, subtitle: args.subtitle, cancel: args.cancel),
          isFalse);
      expect(prompts, 0);
      await lock.setBiometric(true);
      expect(
          await lock.unlockWithBiometric(
              title: args.title, subtitle: args.subtitle, cancel: args.cancel),
          isTrue);
      expect(lock.locked, isFalse);
    });
  });

  group('Backup', () {
    late Directory root;
    setUp(() async => root = await Directory.systemTemp.createTemp('mama_bk'));
    tearDown(() async => root.delete(recursive: true));

    test('round trip restores journal data and photos', () async {
      final photos = Directory('${root.path}/mama_photos')..createSync();
      final work = Directory('${root.path}/work')..createSync();
      final s = await stateWith(photos);
      final due = DateTime(2027, 7, 8);
      await s.setProfile('Lan', due);
      await s.upsertLog(LogEntry(
          id: 'a1',
          type: 'diary',
          title: 'Siêu âm lần đầu',
          note: 'Bé khỏe',
          date: DateTime(2026, 12, 20)));
      File('${photos.path}/p1.jpg').writeAsBytesSync([0xff, 0xd8, 1, 2, 3]);
      expect(
          await s.putPhoto(MemoryPhoto(
              id: 'ph1',
              fileName: 'p1.jpg',
              category: 'bump',
              note: 'Tuần 11',
              date: DateTime(2026, 12, 21),
              week: 11)),
          isTrue);

      final service = BackupService(s, workDirOverride: () async => work);
      final file =
          await service.writeBackupFile(work, now: DateTime(2026, 12, 22));
      expect(file.lengthSync(), greaterThan(0));
      // Gzip magic: the file is compressed, not readable JSON.
      expect(file.readAsBytesSync().take(2).toList(), [0x1f, 0x8b]);

      // Wipe everything, then restore.
      await s.reset();
      expect(s.ready, isFalse);
      expect(photos.existsSync() && photos.listSync().isNotEmpty, isFalse);

      final parsed = await service.read(file);
      expect(parsed.name, 'Lan');
      expect(parsed.photoCount, 1);
      expect(parsed.dueDate, due);
      expect(await service.apply(parsed), isTrue);

      expect(s.name, 'Lan');
      expect(s.dueDate, due);
      expect(s.logs.single.title, 'Siêu âm lần đầu');
      expect(s.photos.single.note, 'Tuần 11');
      expect(File('${photos.path}/p1.jpg').readAsBytesSync(),
          [0xff, 0xd8, 1, 2, 3]);
      expect(Directory('${photos.path}_incoming').existsSync(), isFalse);

      // And the restored state is what is persisted.
      final reopened = MamaState(s.prefs,
          photoStore: PhotoStore(directoryOverride: () async => photos));
      expect(reopened.name, 'Lan');
      expect(reopened.photos, hasLength(1));
    });

    test('restore replaces current data instead of merging', () async {
      final photos = Directory('${root.path}/mama_photos')..createSync();
      final work = Directory('${root.path}/work')..createSync();
      final s = await stateWith(photos);
      await s.setProfile('Old', DateTime(2027, 1, 1));
      final service = BackupService(s);
      final file = await service.writeBackupFile(work);
      await s.setProfile('New', DateTime(2027, 3, 3));
      File('${photos.path}/extra.jpg').writeAsBytesSync([1]);
      await s.upsertLog(LogEntry(
          id: 'x',
          type: 'note',
          title: 'Added later',
          note: '',
          date: DateTime(2027, 1, 1)));
      expect(await service.apply(await service.read(file)), isTrue);
      expect(s.name, 'Old');
      expect(s.logs, isEmpty);
      expect(File('${photos.path}/extra.jpg').existsSync(), isFalse);
    });

    test('rejects files that are not backups and keeps current data', () async {
      final photos = Directory('${root.path}/mama_photos')..createSync();
      final s = await stateWith(photos);
      await s.setProfile('Keep', DateTime(2027, 2, 2));
      final service = BackupService(s);

      final text = File('${root.path}/note.txt')..writeAsStringSync('hello');
      await expectLater(
          service.read(text),
          throwsA(isA<BackupException>()
              .having((e) => e.error, 'error', BackupError.invalidFile)));

      final wrongFormat = File('${root.path}/other.gz')
        ..writeAsBytesSync(gzip.encode(utf8.encode('{"format":"x"}\n')));
      await expectLater(
          service.read(wrongFormat), throwsA(isA<BackupException>()));

      final newer = File('${root.path}/newer.gz')
        ..writeAsBytesSync(gzip.encode(utf8.encode('${jsonEncode({
              'format': BackupService.format,
              'version': 99,
              'data': {}
            })}\n')));
      await expectLater(
          service.read(newer),
          throwsA(isA<BackupException>()
              .having((e) => e.error, 'error', BackupError.newerVersion)));

      final noProfile = File('${root.path}/empty.gz')
        ..writeAsBytesSync(gzip.encode(utf8.encode('${jsonEncode({
              'format': BackupService.format,
              'version': 1,
              'data': {'name': 'X'}
            })}\n')));
      await expectLater(
          service.read(noProfile), throwsA(isA<BackupException>()));

      expect(s.name, 'Keep');
      expect(Directory('${photos.path}_incoming').existsSync(), isFalse);
    });

    test('malformed data in a backup leaves existing data intact', () async {
      final photos = Directory('${root.path}/mama_photos')..createSync();
      final s = await stateWith(photos);
      await s.setProfile('Keep', DateTime(2027, 2, 2));
      final ok = await s.restoreBackup({
        'dueDate': '2027-01-01T00:00:00.000',
        'logs': 'not a list',
      }, null);
      expect(ok, isFalse);
      expect(s.name, 'Keep');
      expect(MamaState(s.prefs).name, 'Keep');
    });

    test('backup file names are dated', () {
      expect(BackupService.fileNameFor(DateTime(2026, 3, 4)),
          'mama-journey-2026-03-04.mamabackup');
    });
  });

  group('Lock screen', () {
    Future<(MamaState, AppLock)> setup() async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final s = MamaState(prefs);
      await s.setProfile('Lan', DateTime(2027, 7, 8));
      final lock = AppLock(prefs);
      await lock.setPin('2468');
      lock.locked = true;
      return (s, lock);
    }

    Widget host(MamaState s, AppLock lock) => MaterialApp(
          theme: mamaTheme(),
          builder: (c, child) =>
              AppLockGate(lock: lock, state: s, child: child),
          home: const Scaffold(body: Text('secret journal')),
        );

    Future<void> enter(WidgetTester t, String pin) async {
      for (final d in pin.split('')) {
        await t.tap(find.byKey(ValueKey('pin-key-$d')));
        await t.pump();
      }
      await t.pumpAndSettle();
    }

    testWidgets('covers the app until the right PIN is entered', (t) async {
      await t.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => t.binding.setSurfaceSize(null));
      final (s, lock) = await setup();
      await t.pumpWidget(host(s, lock));
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('lock-screen')), findsOneWidget);
      expect(find.text('secret journal').hitTestable(), findsNothing);

      await enter(t, '1357');
      expect(find.byKey(const ValueKey('lock-screen')), findsOneWidget);
      expect(find.textContaining('Sai mã PIN'), findsOneWidget);

      await enter(t, '2468');
      expect(find.byKey(const ValueKey('lock-screen')), findsNothing);
      expect(find.text('secret journal').hitTestable(), findsOneWidget);
    });

    testWidgets('forgot PIN erases data and turns the lock off', (t) async {
      await t.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => t.binding.setSurfaceSize(null));
      final (s, lock) = await setup();
      await t.pumpWidget(host(s, lock));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('lock-forgot')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('lock-erase')));
      await t.pumpAndSettle();
      expect(lock.enabled, isFalse);
      expect(s.ready, isFalse);
      expect(find.byKey(const ValueKey('lock-screen')), findsNothing);
    });
  });

  test('new strings are translated for every non-original language', () {
    for (final l in AppLanguage.values.where((l) => !l.hasOriginalContent)) {
      for (final en in [
        'App lock',
        'Back up data',
        'Restore from a backup',
        'Enter your PIN to unlock',
        'Wrong PIN. 3 attempts left.',
        'Too many attempts. Try again in 12 seconds.',
        'Backup from 22/12/2026. Current data will be replaced. This cannot be undone.',
      ]) {
        expect(l.translate('vi', en), isNot(en), reason: '${l.code}: $en');
      }
    }
  });
}
