import 'package:flutter/material.dart';
import '../state.dart';
import '../theme.dart';
import '../sheets.dart';
import '../date_pickers.dart';
import '../reminders.dart';
import '../notification_permission.dart';
import '../onboarding_ads.dart';

Future<void> showNotificationSettings(
  BuildContext context,
  MamaState state, {
  OnboardingAdSlots? ads,
  bool suggestDaily = false,
}) async {
  state.markNotificationsSeen();
  await showMamaSheet<void>(
    context,
    dismissible: false,
    draggable: false,
    builder:
        (_) => NotificationSettingsSheet(
          state: state,
          ads: ads,
          suggestDaily: suggestDaily,
        ),
  );
}

class NotificationSettingsSheet extends StatefulWidget {
  final MamaState state;
  final OnboardingAdSlots? ads;
  final bool suggestDaily;
  const NotificationSettingsSheet({
    super.key,
    required this.state,
    this.ads,
    this.suggestDaily = false,
  });
  @override
  State<NotificationSettingsSheet> createState() =>
      _NotificationSettingsSheetState();
}

class _NotificationSettingsSheetState extends State<NotificationSettingsSheet>
    with WidgetsBindingObserver {
  late NotificationPrefs draft =
      widget.suggestDaily
          ? widget.state.notificationPrefs.copyWith(daily: true)
          : widget.state.notificationPrefs;
  bool? allowed;
  bool loading = true, saving = false;
  MamaState get s => widget.state;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refreshStatus();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refreshStatus();
  }

  Future<void> _refreshStatus() async {
    final result = await ReminderBridge.status();
    if (mounted)
      setState(() {
        allowed = result;
        loading = false;
      });
  }

  Future<void> _save() async {
    if (saving) return;
    setState(() => saving = true);
    final wanted = draft.anyOn;
    // Only request the OS permission after the user explicitly saves. The
    // status may still be loading (null): the flow checks it itself.
    if (wanted && allowed != true) {
      await ensureNotificationPermission(
        context,
        s,
        reason:
            draft.daily ? NotificationReason.daily : NotificationReason.general,
      );
    }
    if (!mounted) return;
    final current = await ReminderBridge.status();
    final ok = await s.setNotificationPrefs(draft);
    if (!mounted) return;
    setState(() {
      saving = false;
      allowed = current;
      loading = false;
    });
    if (s.storageError) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            s.t(
              'Không thể lưu dữ liệu. Hãy thử lại.',
              'Could not save data. Try again.',
            ),
          ),
        ),
      );
      return;
    }
    if ((wanted && current != true) || !ok) {
      // Desired toggles are persisted, but do not claim that OS delivery works.
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            s.t(
              'Đã lưu lựa chọn. Kiểm tra quyền thông báo của thiết bị.',
              'Preferences saved. Check device notification access.',
            ),
          ),
        ),
      );
    }
    Navigator.pop(context);
  }

  String _clock(int minute) =>
      '${(minute ~/ 60).toString().padLeft(2, '0')}:${(minute % 60).toString().padLeft(2, '0')}';

  Widget _time(
    String key,
    String label,
    int minute,
    ValueChanged<int> picked, {
    IconData? icon,
  }) => SheetPicker(
    key: ValueKey('notification-time-$key'),
    label: label,
    value: _clock(minute),
    icon: icon ?? MamaIcons.clock,
    onTap: () async {
      if (saving) return;
      final time = await showMamaTimePicker(
        context: context,
        initialTime: TimeOfDay(hour: minute ~/ 60, minute: minute % 60),
        english: s.english,
      );
      if (time != null && mounted) picked(time.hour * 60 + time.minute);
    },
  );

  Widget _hint(String text) => Padding(
    padding: const EdgeInsets.only(top: 7),
    child: Text(
      text,
      style: TextStyle(color: muted, fontSize: 12, height: 1.35),
    ),
  );

  Widget _section(String title) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
    child: Text(
      title,
      style: TextStyle(
        color: purple,
        fontWeight: FontWeight.w900,
        fontSize: 15,
      ),
    ),
  );

  void _edit(NotificationPrefs Function(NotificationPrefs) change) {
    if (saving) return;
    setState(() => draft = change(draft));
  }

  Future<void> _sendTest() async {
    final ok = await ReminderBridge.test(
      s.t(
        'Đây là thông báo thử. Mẹ sẽ nhận nhắc nhở như thế này.',
        'This is a test notification. Your reminders will look like this.',
      ),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? s.t('Đã gửi thông báo thử.', 'Test notification sent.')
              : s.t(
                'Không gửi được. Hãy bật quyền thông báo.',
                'Could not send. Turn on notification access.',
              ),
        ),
      ),
    );
  }

  Future<void> _openDeviceSettings() async {
    final opened = await ReminderBridge.openSettings();
    if (!opened && mounted)
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            s.t(
              'Không mở được cài đặt thiết bị.',
              'Could not open device settings.',
            ),
          ),
        ),
      );
  }

  Widget _status() {
    if (loading) return const SizedBox.shrink();
    if (allowed == true) {
      return SoftCard(
        key: const ValueKey('notification-status-on'),
        color: mint,
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(MamaIcons.checkCircle, color: purple, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    s.t(
                      'Thông báo đang được cho phép trên thiết bị.',
                      'Notifications are allowed on this device.',
                    ),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            Wrap(
              spacing: 4,
              children: [
                TextButton.icon(
                  key: const ValueKey('notification-test'),
                  onPressed: saving ? null : _sendTest,
                  icon: Icon(MamaIcons.notification, size: 18),
                  label: Text(s.t('Gửi thử', 'Send a test')),
                ),
                TextButton.icon(
                  key: const ValueKey('notification-sound'),
                  onPressed: saving ? null : _openDeviceSettings,
                  icon: Icon(MamaIcons.sliders, size: 18),
                  label: Text(s.t('Âm thanh & kiểu', 'Sound & style')),
                ),
              ],
            ),
          ],
        ),
      );
    }
    return SoftCard(
      color: peach,
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(MamaIcons.notificationOff, color: purple, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  allowed == null
                      ? s.t(
                        'Thiết bị chưa hỗ trợ gửi thông báo.',
                        'Notification delivery is unavailable on this device.',
                      )
                      : s.t(
                        'Thông báo đang bị chặn trên thiết bị.',
                        'Notifications are blocked on this device.',
                      ),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          if (allowed == false)
            TextButton(
              key: const ValueKey('notification-system-settings'),
              onPressed: saving ? null : _openDeviceSettings,
              child: Text(s.t('Mở cài đặt thiết bị', 'Open device settings')),
            ),
        ],
      ),
    );
  }

  Widget _waterExtra() {
    final times = draft.waterMinutes;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: _time(
                  'water-start',
                  s.t('Từ', 'From'),
                  draft.waterStart,
                  (m) => _edit((d) => d.copyWith(waterStart: m)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _time(
                  'water-end',
                  s.t('Đến', 'Until'),
                  draft.waterEnd,
                  (m) => _edit((d) => d.copyWith(waterEnd: m)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            s.t('Nhắc mỗi', 'Remind every'),
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              for (final h in NotificationPrefs.waterIntervals)
                ChoiceChip(
                  key: ValueKey('notification-water-$h'),
                  label: Text(s.t('$h giờ', '$h h')),
                  selected: draft.waterEvery == h,
                  selectedColor: rose,
                  showCheckmark: false,
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: draft.waterEvery == h ? coral : purple,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(
                      color:
                          draft.waterEvery == h
                              ? coral.withValues(alpha: .5)
                              : lilacBorder,
                    ),
                  ),
                  onSelected: (_) => _edit((d) => d.copyWith(waterEvery: h)),
                ),
            ],
          ),
          _hint(
            draft.waterEnd <= draft.waterStart
                ? s.t(
                  'Giờ kết thúc cần sau giờ bắt đầu. Hiện chỉ nhắc 1 lần lúc ${_clock(draft.waterStart)}.',
                  'End time must be after start time. For now, one reminder at ${_clock(draft.waterStart)}.',
                )
                : s.t(
                  '${times.length} lần mỗi ngày: ${times.map(_clock).join(', ')}',
                  '${times.length} times a day: ${times.map(_clock).join(', ')}',
                ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ads = widget.ads;
    final postpartum = s.isPostpartum;
    DateTime? week28;
    if (!postpartum && s.dueDate != null) {
      week28 = dayOnly(
        s.dueDate!,
      ).subtract(const Duration(days: 280 - 28 * 7));
    }
    final kickLater = week28 != null && week28.isAfter(dayOnly(DateTime.now()));
    return MamaSheet(
      title: s.t('Thông báo', 'Notifications'),
      subtitle: s.t('Cài đặt nhắc nhở của mẹ', 'Manage your alerts'),
      art: Clay.calendar,
      headerIllustration: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          gradient: pinkGradient,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Icon(MamaIcons.notification, color: Colors.white, size: 31),
      ),
      action: s.t('Lưu cài đặt', 'Save settings'),
      busy: saving,
      onSubmit: loading || saving ? null : _save,
      animateContentSize: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _status(),
          const SizedBox(height: 6),
          _section(s.t('Mỗi ngày', 'Every day')),
          _NotificationToggle(
            icon: MamaIcons.diary,
            color: rose,
            title: s.t('Lời nhắc mỗi ngày', 'Daily prompt'),
            detail:
                postpartum
                    ? s.t(
                      'Một lời nhắc nhẹ về nhật ký mẹ và bé mỗi ngày.',
                      'One gentle daily prompt for your mom and baby journal.',
                    )
                    : s.t(
                      'Một lời nhắc nhẹ về nhật ký, kiến thức và hành trình của bé mỗi ngày.',
                      'One gentle daily prompt for your journal, articles and baby journey.',
                    ),
            value: draft.daily,
            id: 'daily',
            changed:
                saving ? null : (v) => _edit((d) => d.copyWith(daily: v)),
            extra:
                draft.daily
                    ? Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _time(
                            'daily',
                            s.t('Giờ thông báo', 'Notification time'),
                            draft.dailyMinute,
                            (m) => _edit((d) => d.copyWith(dailyMinute: m)),
                          ),
                          _hint(
                            s.t(
                              'Theo giờ thiết bị. Bỏ qua nếu mẹ đã mở app hôm nay.',
                              'Local device time. Skipped if you already opened the app today.',
                            ),
                          ),
                        ],
                      ),
                    )
                    : null,
          ),
          const SizedBox(height: 12),
          _NotificationToggle(
            icon: MamaIcons.water,
            color: mint,
            title: s.t('Uống nước', 'Drink water'),
            detail: s.t(
              'Nhắc uống nước đều đặn trong ngày.',
              'Gentle reminders to stay hydrated through the day.',
            ),
            value: draft.water,
            id: 'water',
            changed:
                saving ? null : (v) => _edit((d) => d.copyWith(water: v)),
            extra: draft.water ? _waterExtra() : null,
          ),
          const SizedBox(height: 6),
          _section(
            postpartum
                ? s.t('Hành trình của bé', 'Baby journey')
                : s.t('Thai kỳ', 'Pregnancy'),
          ),
          _NotificationToggle(
            icon: MamaIcons.calendar,
            color: lavender,
            title: s.t('Tuần mới', 'New week'),
            detail:
                postpartum
                    ? s.t(
                      'Báo khi bé tròn thêm mỗi tuần tuổi.',
                      'A note each time your baby turns another week old.',
                    )
                    : s.t(
                      'Báo khi bước sang tuần thai mới và bé có gì thay đổi.',
                      'A note when a new pregnancy week begins and what has changed.',
                    ),
            value: draft.weekly,
            id: 'weekly',
            changed:
                saving ? null : (v) => _edit((d) => d.copyWith(weekly: v)),
            extra:
                draft.weekly
                    ? Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: _time(
                        'weekly',
                        s.t('Giờ thông báo', 'Notification time'),
                        draft.weeklyMinute,
                        (m) => _edit((d) => d.copyWith(weeklyMinute: m)),
                      ),
                    )
                    : null,
          ),
          if (!postpartum) ...[
            const SizedBox(height: 12),
            _NotificationToggle(
              icon: MamaIcons.footprints,
              color: peach,
              title: s.t('Đếm cử động thai', 'Kick count'),
              detail: s.t(
                'Nhắc mỗi ngày dành thời gian cảm nhận cử động của bé.',
                'A daily reminder to take time to notice your baby\'s movements.',
              ),
              value: draft.kick,
              id: 'kick',
              changed:
                  saving ? null : (v) => _edit((d) => d.copyWith(kick: v)),
              extra:
                  draft.kick
                      ? Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _time(
                              'kick',
                              s.t('Giờ nhắc', 'Reminder time'),
                              draft.kickMinute,
                              (m) => _edit((d) => d.copyWith(kickMinute: m)),
                            ),
                            if (kickLater)
                              _hint(
                                s.t(
                                  'Bắt đầu nhắc từ tuần 28 (${fmtDate(week28)}).',
                                  'Starts from week 28 (${fmtDate(week28)}).',
                                ),
                              ),
                          ],
                        ),
                      )
                      : null,
            ),
          ],
          const SizedBox(height: 6),
          _section(s.t('Lịch hẹn & chăm sóc', 'Visits & care')),
          _NotificationToggle(
            icon: MamaIcons.calendarCheck,
            color: lavender,
            title: s.t('Lịch khám', 'Appointments'),
            detail: s.t(
              'Nhắc trước mỗi lịch khám theo mốc mẹ đã chọn.',
              'Before each visit, at the time you chose.',
            ),
            value: draft.reminders,
            id: 'reminders',
            changed:
                saving
                    ? null
                    : (v) => _edit((d) => d.copyWith(reminders: v)),
          ),
          const SizedBox(height: 12),
          _NotificationToggle(
            icon: MamaIcons.medication,
            color: rose,
            title: s.t('Lịch chăm sóc', 'Care routines'),
            detail: s.t(
              'Vitamin, thuốc và thói quen mẹ đã đặt trong Lịch chăm sóc.',
              'Vitamins, medication and habits you set in My routines.',
            ),
            value: draft.routines,
            id: 'routines',
            changed:
                saving
                    ? null
                    : (v) => _edit((d) => d.copyWith(routines: v)),
          ),
          const SizedBox(height: 12),
          if (ads != null)
            AnimatedBuilder(
              animation: ads,
              builder: (c, _) {
                final builder = ads.builderFor(
                  OnboardingNativePlacement.notificationSettings,
                );
                if (builder == null) return const SizedBox.shrink();
                // The SDK adapter supplies actual attribution and AdChoices.
                // Fixed to the slot height and separate from the preferences action.
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: SizedBox(
                    key: const ValueKey('notification-native-slot'),
                    height: kSmallNativeAdHeight,
                    child: builder(c),
                  ),
                );
              },
            ),
          Text(
            s.t(
              'Thông báo có thể bị trễ tùy cài đặt của thiết bị.',
              'Alerts may be delayed by device settings.',
            ),
            textAlign: TextAlign.center,
            style: TextStyle(color: muted, fontSize: 12, height: 1.4),
          ),
        ],
      ),
    );
  }
}

class _NotificationToggle extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title, detail, id;
  final bool value;
  final ValueChanged<bool>? changed;
  final Widget? extra;
  const _NotificationToggle({
    required this.icon,
    required this.color,
    required this.title,
    required this.detail,
    required this.id,
    required this.value,
    required this.changed,
    this.extra,
  });
  @override
  Widget build(BuildContext context) => SoftCard(
    color: surface,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 43,
              height: 43,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(icon, color: purple, size: 23),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 17,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      detail,
                      style: TextStyle(
                        color: muted,
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 5),
            Semantics(
              label: title,
              child: Switch(
                key: ValueKey('notification-$id'),
                value: value,
                activeColor: Colors.white,
                activeTrackColor: purple,
                onChanged: changed,
              ),
            ),
          ],
        ),
        if (extra != null) extra!,
      ],
    ),
  );
}
