import 'dart:convert';
import 'dart:math';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'sha256.dart';

enum PinCheck { ok, wrong, lockedOut }

/// Optional PIN / biometric lock for the whole app.
///
/// Settings live in their own preferences key, separate from journal data, so
/// a backup never carries the PIN and restoring one never changes the lock.
class AppLock extends ChangeNotifier with WidgetsBindingObserver {
  static const storageKey = 'mama_journey.lock';
  static const channel = MethodChannel('com.mitora.mama_journey/security');
  static const pinLength = 4;
  static const freeAttempts = 5;
  static const lockoutDuration = Duration(seconds: 30);
  static const autoLockChoices = [0, 60, 300];
  static const _iterations = 4000;

  /// The app-wide instance, set in main(). Null in tests that do not use it.
  static AppLock? current;
  static int _externalDepth = 0;

  /// Runs [task], which opens a system screen (photo or file picker,
  /// biometric prompt, settings), without locking when the app returns.
  static Future<T> external<T>(Future<T> Function() task) async {
    _externalDepth++;
    try {
      return await task();
    } finally {
      _externalDepth--;
      current?._backgroundAt = null;
    }
  }

  final SharedPreferences prefs;
  final DateTime Function() clock;
  final Future<bool> Function()? biometricAvailableOverride;
  final Future<bool> Function()? authenticateOverride;

  bool enabled = false;
  bool biometric = false;
  int autoLockSeconds = 0;
  int failedAttempts = 0;
  DateTime? lockoutUntil;
  String? _hash, _salt;

  /// True while the lock screen must cover the app.
  bool locked = false;

  /// True while the app is in the background, to hide content in recents.
  bool obscured = false;
  bool biometricAvailable = false;
  DateTime? _backgroundAt;

  AppLock(this.prefs,
      {DateTime Function()? clock,
      this.biometricAvailableOverride,
      this.authenticateOverride})
      : clock = clock ?? DateTime.now {
    _load();
    locked = enabled;
  }

  void _load() {
    final raw = prefs.getString(storageKey);
    if (raw == null) return;
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      _hash = j['hash'] as String?;
      _salt = j['salt'] as String?;
      enabled = j['enabled'] == true && _hash != null && _salt != null;
      biometric = enabled && j['biometric'] == true;
      final auto = j['autoLock'] as int? ?? 0;
      autoLockSeconds = autoLockChoices.contains(auto) ? auto : 0;
      failedAttempts = (j['failed'] as int? ?? 0).clamp(0, 1000).toInt();
      lockoutUntil = DateTime.tryParse(j['lockoutUntil'] as String? ?? '');
    } catch (_) {
      // A damaged lock record must not open the app without a PIN, so keep
      // whatever was read; an unreadable record leaves the lock off.
    }
  }

  Future<void> _save() async {
    await prefs.setString(
        storageKey,
        jsonEncode({
          'enabled': enabled,
          'hash': _hash,
          'salt': _salt,
          'biometric': biometric,
          'autoLock': autoLockSeconds,
          'failed': failedAttempts,
          'lockoutUntil': lockoutUntil?.toIso8601String(),
        }));
    notifyListeners();
  }

  static bool validPin(String pin) =>
      RegExp('^[0-9]{$pinLength}\$').hasMatch(pin);

  static String _digest(String pin, String salt) {
    var d = sha256(utf8.encode('mama-lock:$salt:$pin'));
    final pinBytes = utf8.encode(pin);
    for (var i = 0; i < _iterations; i++) {
      d = sha256([...d, ...pinBytes]);
    }
    return base64Encode(d);
  }

  static String _newSalt() {
    final r = Random.secure();
    return base64Encode(List<int>.generate(16, (_) => r.nextInt(256)));
  }

  /// Turns the lock on with [pin], or changes the PIN when already on.
  Future<void> setPin(String pin) async {
    if (!validPin(pin)) throw ArgumentError('PIN must be $pinLength digits');
    _salt = _newSalt();
    _hash = _digest(pin, _salt!);
    enabled = true;
    failedAttempts = 0;
    lockoutUntil = null;
    await _save();
  }

  Future<void> disable() async {
    enabled = false;
    biometric = false;
    locked = false;
    _hash = null;
    _salt = null;
    failedAttempts = 0;
    lockoutUntil = null;
    await _save();
  }

  Future<void> setBiometric(bool value) async {
    biometric = enabled && value;
    await _save();
  }

  Future<void> setAutoLock(int seconds) async {
    autoLockSeconds = autoLockChoices.contains(seconds) ? seconds : 0;
    await _save();
  }

  Duration get lockoutRemaining {
    final until = lockoutUntil;
    if (until == null) return Duration.zero;
    final left = until.difference(clock());
    return left.isNegative ? Duration.zero : left;
  }

  /// Checks [pin] without unlocking, e.g. before changing settings.
  Future<PinCheck> check(String pin) async {
    if (!enabled) return PinCheck.ok;
    if (lockoutRemaining > Duration.zero) return PinCheck.lockedOut;
    if (_salt != null && _digest(pin, _salt!) == _hash) {
      failedAttempts = 0;
      lockoutUntil = null;
      await _save();
      return PinCheck.ok;
    }
    failedAttempts++;
    if (failedAttempts >= freeAttempts)
      lockoutUntil = clock().add(lockoutDuration);
    await _save();
    return lockoutUntil != null && lockoutRemaining > Duration.zero
        ? PinCheck.lockedOut
        : PinCheck.wrong;
  }

  Future<PinCheck> unlock(String pin) async {
    final result = await check(pin);
    if (result == PinCheck.ok) {
      locked = false;
      notifyListeners();
    }
    return result;
  }

  Future<void> refreshBiometricAvailability() async {
    bool available;
    try {
      available = biometricAvailableOverride != null
          ? await biometricAvailableOverride!()
          : await channel.invokeMethod<bool>('biometricAvailable') ?? false;
    } catch (_) {
      available = false;
    }
    if (available != biometricAvailable) {
      biometricAvailable = available;
      notifyListeners();
    }
  }

  /// Shows the system biometric prompt. Returns true only on success.
  Future<bool> authenticate(
      {required String title,
      required String subtitle,
      required String cancel}) async {
    try {
      return await external(() async => authenticateOverride != null
          ? await authenticateOverride!()
          : await channel.invokeMethod<bool>('authenticate', {
                'title': title,
                'subtitle': subtitle,
                'cancel': cancel,
              }) ??
              false);
    } catch (_) {
      return false;
    }
  }

  Future<bool> unlockWithBiometric(
      {required String title,
      required String subtitle,
      required String cancel}) async {
    if (!enabled || !biometric || !biometricAvailable) return false;
    final ok =
        await authenticate(title: title, subtitle: subtitle, cancel: cancel);
    if (ok) {
      failedAttempts = 0;
      lockoutUntil = null;
      locked = false;
      await _save();
    }
    return ok;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!enabled) return;
    switch (state) {
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
        if (_externalDepth > 0) return;
        _backgroundAt ??= clock();
        if (!obscured) {
          obscured = true;
          notifyListeners();
        }
      case AppLifecycleState.resumed:
        final since = _backgroundAt;
        _backgroundAt = null;
        final relock = since != null &&
            clock().difference(since).inSeconds >= autoLockSeconds;
        if (obscured || relock) {
          obscured = false;
          if (relock) locked = true;
          notifyListeners();
        }
      default:
        break;
    }
  }
}
