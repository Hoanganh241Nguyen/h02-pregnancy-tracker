import 'package:flutter/material.dart';
import '../mama_icons.dart';
import '../notification_permission.dart';
import '../reminders.dart';
import '../state.dart';
import '../theme.dart';
import 'notification_settings.dart';

NotificationPrefs _prefsWith(
  NotificationPrefs p,
  ReminderShortcutKind kind,
  bool v,
) => switch (kind) {
  ReminderShortcutKind.kick => p.copyWith(kick: v),
  ReminderShortcutKind.water => p.copyWith(water: v),
  ReminderShortcutKind.weekly => p.copyWith(weekly: v),
};

/// Turns one reminder on or off right away, asking for notification access
/// first when needed, and confirms with a snackbar that links to Settings.
Future<void> setReminder(
  BuildContext context,
  MamaState s,
  ReminderShortcutKind kind,
  bool v,
) async {
  var granted = true;
  if (v && await ReminderBridge.status() != true && context.mounted) {
    granted = await ensureNotificationPermission(
      context,
      s,
      reason: NotificationReason.general,
    );
  }
  final ok = await s.setNotificationPrefs(
    _prefsWith(s.notificationPrefs, kind, v),
  );
  if (!context.mounted) return;
  final messenger = ScaffoldMessenger.maybeOf(context);
  messenger?.hideCurrentSnackBar();
  messenger?.showSnackBar(
    SnackBar(
      content: Text(
        !ok || s.storageError
            ? s.t('Không thể lưu. Hãy thử lại.', 'Could not save. Try again.')
            : !v
            ? s.t('Đã tắt nhắc nhở.', 'Reminder turned off.')
            : granted
            ? s.t('Đã bật nhắc nhở.', 'Reminder turned on.')
            : s.t(
              'Đã lưu. Hãy bật quyền thông báo để nhận nhắc.',
              'Saved. Turn on notification access to get reminders.',
            ),
      ),
      action: SnackBarAction(
        label: s.t('Tùy chỉnh', 'Customize'),
        onPressed: () => showNotificationSettings(context, s),
      ),
    ),
  );
}

/// After the first kick session or first glass of water, offers the matching
/// reminder once. Never shown again, and skipped if it is already on.
Future<void> offerReminderOnce(
  BuildContext context,
  MamaState s,
  ReminderShortcutKind kind,
) async {
  final p = s.notificationPrefs;
  final on = p.configured &&
      switch (kind) {
        ReminderShortcutKind.kick => p.kick,
        ReminderShortcutKind.water => p.water,
        ReminderShortcutKind.weekly => p.weekly,
      };
  if (on || !await s.takeReminderTip(kind.name) || !context.mounted) return;
  String clock(int m) =>
      '${(m ~/ 60).toString().padLeft(2, '0')}:${(m % 60).toString().padLeft(2, '0')}';
  final (title, body, art) = switch (kind) {
    ReminderShortcutKind.kick => (
      s.t('Nhắc mẹ đếm mỗi ngày nhé?', 'Remind you to count every day?'),
      s.t(
        'Mamá sẽ nhắc mẹ đếm cử động lúc ${clock(p.kickMinute)} mỗi ngày, từ tuần 28.',
        'Mamá will remind you to count movements at ${clock(p.kickMinute)} every day, from week 28.',
      ),
      Clay.kicks,
    ),
    ReminderShortcutKind.water => (
      s.t('Nhắc mẹ uống nước nhé?', 'Remind you to drink water?'),
      s.t(
        'Mamá sẽ nhắc mỗi ${p.waterEvery} giờ, từ ${clock(p.waterStart)} đến ${clock(p.waterEnd)}.',
        'Mamá will remind you every ${p.waterEvery} h, from ${clock(p.waterStart)} to ${clock(p.waterEnd)}.',
      ),
      Clay.water,
    ),
    ReminderShortcutKind.weekly => (
      s.t('Báo mẹ khi sang tuần mới nhé?', 'Tell you when a new week starts?'),
      s.t(
        'Mamá sẽ báo lúc ${clock(p.weeklyMinute)} ngày đầu mỗi tuần.',
        'Mamá will tell you at ${clock(p.weeklyMinute)} on the first day of each week.',
      ),
      Clay.calendar,
    ),
  };
  final yes = await showDialog<bool>(
    context: context,
    builder:
        (c) => Dialog(
          key: ValueKey('reminder-offer-${kind.name}'),
          backgroundColor: surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClayArt(art, size: 84),
                const SizedBox(height: 10),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  body,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: muted, height: 1.4),
                ),
                const SizedBox(height: 6),
                Text(
                  s.t(
                    'Có thể đổi giờ hoặc tắt bất cứ lúc nào.',
                    'You can change the time or turn it off anytime.',
                  ),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: muted, fontSize: 12),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(c, false),
                        child: Text(s.t('Để sau', 'Not now')),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: FilledButton.icon(
                        key: const ValueKey('reminder-offer-yes'),
                        onPressed: () => Navigator.pop(c, true),
                        icon: Icon(MamaIcons.notification, size: 18),
                        label: Text(s.t('Bật nhắc', 'Turn on')),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
  );
  if (yes == true && context.mounted) await setReminder(context, s, kind, true);
}

/// The bell in the Today header, with a dot until the sheet is first opened.
class NotificationBell extends StatelessWidget {
  final MamaState state;
  final VoidCallback onPressed;
  const NotificationBell({
    super.key,
    required this.state,
    required this.onPressed,
  });
  @override
  Widget build(BuildContext context) => Badge(
    key: const ValueKey('notification-bell-dot'),
    isLabelVisible: !state.notificationsSeen,
    smallSize: 10,
    backgroundColor: coral,
    offset: const Offset(-4, 4),
    child: IconButton.filledTonal(
      tooltip: state.t('Thông báo', 'Notifications'),
      onPressed: onPressed,
      icon: Icon(MamaIcons.notification, color: purple),
    ),
  );
}

/// Which optional reminder a [ReminderShortcut] controls.
enum ReminderShortcutKind { kick, water, weekly }

/// A compact "remind me" row shown where a feature lives (kick counter,
/// water card, week page), so the reminder does not hide in Settings.
/// The switch saves at once; tapping the row opens the full settings sheet.
class ReminderShortcut extends StatefulWidget {
  final MamaState state;
  final ReminderShortcutKind kind;
  final bool compact;
  const ReminderShortcut({
    super.key,
    required this.state,
    required this.kind,
    this.compact = false,
  });
  @override
  State<ReminderShortcut> createState() => _ReminderShortcutState();
}

class _ReminderShortcutState extends State<ReminderShortcut> {
  bool busy = false;
  MamaState get s => widget.state;
  NotificationPrefs get p => s.notificationPrefs;

  String _clock(int m) =>
      '${(m ~/ 60).toString().padLeft(2, '0')}:${(m % 60).toString().padLeft(2, '0')}';

  bool get _on => switch (widget.kind) {
    ReminderShortcutKind.kick => p.configured && p.kick,
    ReminderShortcutKind.water => p.configured && p.water,
    ReminderShortcutKind.weekly => p.configured && p.weekly,
  };

  String get _title => switch (widget.kind) {
    ReminderShortcutKind.kick => s.t(
      'Nhắc đếm cử động mỗi ngày',
      'Daily kick count reminder',
    ),
    ReminderShortcutKind.water => s.t('Nhắc uống nước', 'Water reminders'),
    ReminderShortcutKind.weekly => s.t(
      'Báo khi sang tuần mới',
      'Tell me when a new week starts',
    ),
  };

  String get _detail {
    switch (widget.kind) {
      case ReminderShortcutKind.kick:
        return _on
            ? s.t('Lúc ${_clock(p.kickMinute)}', 'At ${_clock(p.kickMinute)}')
            : s.t('Từ tuần 28', 'From week 28');
      case ReminderShortcutKind.water:
        return s.t(
          'Mỗi ${p.waterEvery} giờ, ${_clock(p.waterStart)}–${_clock(p.waterEnd)}',
          'Every ${p.waterEvery} h, ${_clock(p.waterStart)}–${_clock(p.waterEnd)}',
        );
      case ReminderShortcutKind.weekly:
        return s.t(
          'Lúc ${_clock(p.weeklyMinute)}',
          'At ${_clock(p.weeklyMinute)}',
        );
    }
  }

  Future<void> _toggle(bool v) async {
    if (busy) return;
    setState(() => busy = true);
    await setReminder(context, s, widget.kind, v);
    if (mounted) setState(() => busy = false);
  }

  Future<void> _openSettings() async {
    await showNotificationSettings(context, s);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final on = _on;
    final row = Row(
      children: [
        Container(
          width: widget.compact ? 30 : 38,
          height: widget.compact ? 30 : 38,
          decoration: BoxDecoration(
            color: on ? purple : lavender,
            borderRadius: BorderRadius.circular(widget.compact ? 10 : 13),
          ),
          child: Icon(
            on ? MamaIcons.notification : MamaIcons.notificationOff,
            color: on ? Colors.white : purple,
            size: widget.compact ? 17 : 20,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _title,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: widget.compact ? 13 : 14,
                ),
              ),
              Text(
                _detail,
                style: TextStyle(color: muted, fontSize: 12, height: 1.3),
              ),
            ],
          ),
        ),
        Icon(MamaIcons.chevronRight, size: 18, color: muted),
        Semantics(
          label: _title,
          child: Switch(
            key: ValueKey('reminder-shortcut-${widget.kind.name}'),
            value: on,
            activeColor: Colors.white,
            activeTrackColor: purple,
            onChanged: busy ? null : _toggle,
          ),
        ),
      ],
    );
    final body = InkWell(
      key: ValueKey('reminder-shortcut-open-${widget.kind.name}'),
      borderRadius: BorderRadius.circular(16),
      onTap: busy ? null : _openSettings,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: widget.compact ? 0 : 12,
          vertical: widget.compact ? 4 : 8,
        ),
        child: row,
      ),
    );
    if (widget.compact) return body;
    return SoftCard(color: surface, padding: EdgeInsets.zero, child: body);
  }
}
