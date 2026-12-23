import 'package:flutter/material.dart';
import 'reminders.dart';
import 'state.dart';
import 'theme.dart';

/// Which feature needs notifications; picks the explanation copy and art.
enum NotificationReason { appointment, daily, general }

/// Gets notification permission for a feature the user has just asked for.
///
/// * granted → true, nothing shown.
/// * first time → the system dialog directly.
/// * refused once → a short rationale, then the system dialog once more.
/// * blocked (the system will no longer ask) → the app's own dialog with a
///   button that opens the app's notification settings. Returns false: the
///   caller refreshes its status when the app resumes.
///
/// See docs/permission-flow.md.
Future<bool> ensureNotificationPermission(
  BuildContext context,
  MamaState s, {
  NotificationReason reason = NotificationReason.general,
}) async {
  final state = await ReminderBridge.permissionState();
  switch (state) {
    case NotificationPermission.granted:
      return true;
    case NotificationPermission.unsupported:
      return false;
    case NotificationPermission.canAsk:
      return ReminderBridge.permission();
    case NotificationPermission.askAgain:
      if (!context.mounted) return false;
      final go = await showNotificationPermissionDialog(context, s,
          blocked: false, reason: reason);
      if (!go) return false;
      return ReminderBridge.permission();
    case NotificationPermission.blocked:
      if (!context.mounted) return false;
      final open = await showNotificationPermissionDialog(context, s,
          blocked: true, reason: reason);
      if (!open) return false;
      final opened = await ReminderBridge.openSettings();
      if (!opened && context.mounted) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(
            content: Text(s.t('Không mở được cài đặt thiết bị.',
                'Could not open device settings.'))));
      }
      return false;
  }
}

/// Shows the explanation dialog. True only when the primary button was
/// tapped; "Not now", back and the barrier all return false.
Future<bool> showNotificationPermissionDialog(
  BuildContext context,
  MamaState s, {
  required bool blocked,
  NotificationReason reason = NotificationReason.general,
}) async {
  FocusManager.instance.primaryFocus?.unfocus();
  final reduced = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
  ModalRoute<bool>? route;
  final result = await showGeneralDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: MamaPalette.current.ink.withAlpha(0x80),
    transitionDuration:
        reduced ? Duration.zero : const Duration(milliseconds: 240),
    pageBuilder: (c, _, __) {
      route = ModalRoute.of<bool>(c);
      return SafeArea(
          child: NotificationPermissionDialog(
              state: s, blocked: blocked, reason: reason));
    },
    transitionBuilder: (c, animation, _, child) {
      final t = Curves.easeOutCubic.transform(animation.value);
      return FadeTransition(
        opacity: animation,
        child: Transform.translate(
          offset: Offset(0, (1 - t) * 10),
          child: Transform.scale(scale: .94 + .06 * t, child: child),
        ),
      );
    },
  );
  await route?.completed;
  return result == true;
}

class NotificationPermissionDialog extends StatelessWidget {
  final MamaState state;
  final bool blocked;
  final NotificationReason reason;
  const NotificationPermissionDialog(
      {super.key,
      required this.state,
      required this.blocked,
      this.reason = NotificationReason.general});

  Clay get _art => switch (reason) {
        NotificationReason.appointment => Clay.calendar,
        NotificationReason.daily => Clay.mother,
        NotificationReason.general => Clay.calendar,
      };

  @override
  Widget build(BuildContext context) {
    final s = state;
    final palette = MamaPalette.current;
    final title = blocked
        ? s.t('Bật thông báo trong Cài đặt', 'Turn on notifications in Settings')
        : s.t('Cho phép thông báo nhé?', 'Allow notifications?');
    final why = switch (reason) {
      NotificationReason.appointment => s.t(
          'Mẹ sẽ được nhắc trước giờ khám để không lỡ hẹn nào.',
          "We'll remind you before each appointment so you never miss one."),
      NotificationReason.daily => s.t(
          'Lời nhắc nhẹ nhàng mỗi ngày giúp mẹ giữ thói quen ghi chép và chăm sóc bản thân.',
          'A gentle daily nudge helps you keep logging and caring for yourself.'),
      NotificationReason.general => s.t(
          'Thông báo giúp mẹ nhận lời nhắc lịch khám và thói quen đúng giờ.',
          'Notifications let you get appointment and routine reminders on time.'),
    };
    final message = blocked
        ? '$why ${s.t('Thông báo của ứng dụng đang tắt nên điện thoại không thể hỏi lại.', "Notifications are off for this app, so your phone can't ask again.")}'
        : why;
    final benefits = [
      s.t('Nhắc lịch khám thai đúng giờ', 'On-time prenatal appointment reminders'),
      s.t('Nhắc thuốc, vitamin và thói quen hằng ngày',
          'Medication, vitamin and daily routine reminders'),
      s.t('Mẹ có thể tắt bất cứ lúc nào', 'You can turn them off anytime'),
    ];
    final hint = blocked
        ? s.t('Trong Cài đặt: chọn Thông báo, rồi bật Cho phép thông báo.',
            'In Settings: tap Notifications, then turn on Allow notifications.')
        : s.t('Bước tiếp theo, hãy chọn “Cho phép” trên hộp thoại của hệ thống.',
            'Next, tap “Allow” in the system dialog.');
    final primary = blocked
        ? s.t('Mở cài đặt', 'Open settings')
        : s.t('Tiếp tục', 'Continue');
    final later = s.t('Để sau', 'Not now');

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
      elevation: 0,
      backgroundColor: Colors.transparent,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: DecoratedBox(
          key: const ValueKey('notification-permission-dialog'),
          decoration: BoxDecoration(
            gradient: LinearGradient(
                colors: [
                  surface,
                  Color.lerp(surface, palette.heroBottom, .55)!,
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: Colors.white, width: 1.5),
            boxShadow: [
              BoxShadow(
                  color: palette.ink.withAlpha(0x33),
                  blurRadius: 28,
                  offset: const Offset(0, 12))
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: Stack(
                              alignment: Alignment.center,
                              clipBehavior: Clip.none,
                              children: [
                                Container(
                                    width: 94,
                                    height: 94,
                                    decoration: BoxDecoration(
                                        gradient: heroGradient,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                            color: Colors.white, width: 2))),
                                ClayArt(_art, size: 77),
                                Positioned(
                                    right: -3,
                                    bottom: -2,
                                    child: Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                          color: lavender,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                              color: Colors.white, width: 2)),
                                      child: Icon(
                                          blocked
                                              ? MamaIcons.notificationOff
                                              : MamaIcons.notification,
                                          size: 21,
                                          color: purple),
                                    )),
                              ]),
                        ),
                        const SizedBox(height: 15),
                        Text(title,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: ink,
                                fontSize: 23,
                                fontWeight: FontWeight.w900,
                                height: 1.15)),
                        const SizedBox(height: 9),
                        Text(message,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: muted, fontSize: 14, height: 1.45)),
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.fromLTRB(13, 11, 13, 5),
                          decoration: claySurface(color: lavender, radius: 18),
                          child: Column(children: [
                            for (final b in benefits)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 7),
                                child: Row(children: [
                                  Icon(MamaIcons.checkCircle,
                                      color: purple, size: 19),
                                  const SizedBox(width: 9),
                                  Expanded(
                                      child: Text(b,
                                          style: TextStyle(
                                              color: ink,
                                              fontSize: 13,
                                              fontWeight: FontWeight.w700))),
                                ]),
                              ),
                          ]),
                        ),
                        const SizedBox(height: 11),
                        Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(blocked ? MamaIcons.settings : MamaIcons.info,
                                  color: muted, size: 17),
                              const SizedBox(width: 7),
                              Expanded(
                                  child: Text(hint,
                                      key: const ValueKey(
                                          'notification-permission-hint'),
                                      style: TextStyle(
                                          color: muted,
                                          fontSize: 12.5,
                                          height: 1.35))),
                            ]),
                      ]),
                ),
              ),
              const SizedBox(height: 18),
              LayoutBuilder(builder: (context, c) {
                final stack = c.maxWidth < 255 ||
                    MediaQuery.textScalerOf(context).scale(16) > 21;
                final no = OutlinedButton(
                  key: const ValueKey('notification-permission-later'),
                  style: OutlinedButton.styleFrom(
                      foregroundColor: purple,
                      side: BorderSide(color: lilacBorder, width: 1.4),
                      minimumSize: const Size(0, 52),
                      padding: const EdgeInsets.symmetric(
                          vertical: 13, horizontal: 10),
                      backgroundColor: surface.withValues(alpha: .7)),
                  onPressed: () => Navigator.pop(context, false),
                  child: Text(later, textAlign: TextAlign.center),
                );
                final yes = PrimaryAction(
                  key: const ValueKey('notification-permission-primary'),
                  label: primary,
                  icon: blocked ? MamaIcons.settings : MamaIcons.notification,
                  onPressed: () => Navigator.pop(context, true),
                );
                return stack
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [yes, const SizedBox(height: 9), no])
                    : Row(children: [
                        Expanded(child: no),
                        const SizedBox(width: 9),
                        Expanded(flex: 2, child: yes),
                      ]);
              }),
            ]),
          ),
        ),
      ),
    );
  }
}
