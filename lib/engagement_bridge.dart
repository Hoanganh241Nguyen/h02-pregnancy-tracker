import 'package:flutter/services.dart';
import 'daily_engagement.dart';
import 'reminders.dart';

class EngagementBridge {
  static const channel = MethodChannel(
    'com.mitora.mama_journey/engagement_navigation',
  );

  static Future<JourneyDestination?> takeDestination() async {
    if (!ReminderBridge.supported) return null;
    try {
      return journeyDestinationFromId(
        await channel.invokeMethod<String>('takeDestination'),
      );
    } catch (_) {
      return null;
    }
  }

  static void listen(void Function()? onOpen) {
    if (!ReminderBridge.supported) return;
    channel.setMethodCallHandler(
      onOpen == null
          ? null
          : (call) async {
            if (call.method == 'notificationOpened') onOpen();
          },
    );
  }
}
