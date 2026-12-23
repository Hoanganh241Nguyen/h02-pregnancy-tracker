import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'notification_prefs.dart';
import 'app_lock.dart';

/// What the app may do to get notification permission right now.
enum NotificationPermission {
  /// Permission held and notifications enabled.
  granted,

  /// The system dialog can be shown and has never been refused.
  canAsk,

  /// Refused once: explain first, then the system dialog can show once more.
  askAgain,

  /// The system will not show its dialog: only app settings can help.
  blocked,

  /// No native bridge (web, iOS, tests).
  unsupported,
}

class ReminderBridge {
  static const channel = MethodChannel('com.mitora.mama_journey/reminders');
  static bool get supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// Nonprompting OS status. Null means the native bridge is unavailable.
  static Future<bool?> status() async {
    if (!supported) return null;
    try {
      return await channel.invokeMethod<bool>('status');
    } catch (_) {
      return null;
    }
  }

  /// Nonprompting permission state: whether the system dialog can still be
  /// shown. Falls back to [status] on builds without the native method.
  static Future<NotificationPermission> permissionState() async {
    if (!supported) return NotificationPermission.unsupported;
    try {
      final raw = await channel.invokeMethod<Object?>('permissionState');
      if (raw is Map) {
        switch (raw['state']) {
          case 'granted':
            return NotificationPermission.granted;
          case 'blocked':
            return NotificationPermission.blocked;
          case 'canAsk':
            return raw['rationale'] == true
                ? NotificationPermission.askAgain
                : NotificationPermission.canAsk;
        }
      }
    } catch (_) {}
    final allowed = await status();
    if (allowed == null) return NotificationPermission.unsupported;
    return allowed
        ? NotificationPermission.granted
        : NotificationPermission.canAsk;
  }

  /// Posts one preview notification now. False when blocked or unsupported.
  static Future<bool> test(String message) async {
    if (!supported) return false;
    try {
      return await channel.invokeMethod<bool>('test', {'message': message}) ??
          false;
    } catch (_) {
      return false;
    }
  }

    static Future<bool> openSettings() async {
    if (!supported) return false;
    try {
      return await channel.invokeMethod<bool>('openSettings') ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> setAppointmentGate(bool enabled) async {
    if (!supported) return false;
    try {
      return await channel
              .invokeMethod<bool>('setAppointmentGate', {'enabled': enabled}) ??
          false;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> replaceRecurring(List<RecurringAlert> alerts) async {
    if (!supported) return false;
    try {
      return await channel.invokeMethod<bool>('replaceRecurring', {
            'alerts': alerts.map((v) => v.toJson()).toList(),
          }) ??
          false;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> permission() async {
    if (!supported) return false;
    try {
      return await AppLock.external<bool?>(
              () => channel.invokeMethod<bool>('permission')) ??
          false;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> schedule(String id, DateTime when, bool english) async {
    if (!supported || !when.isAfter(DateTime.now())) return false;
    try {
      return await channel.invokeMethod<bool>('schedule', {
            'id': id,
            'time': when.millisecondsSinceEpoch,
            'english': english
          }) ??
          false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> cancel(String id) async {
    if (!supported) return;
    try {
      await channel.invokeMethod<void>('cancel', {'id': id});
    } catch (_) {}
  }
}
