import 'appearance.dart';
import 'package:flutter/material.dart';
import '../state.dart';
import '../theme.dart';
import '../mama_dialogs.dart';
import 'pregnancy_dating_sheet.dart';
import 'medical_disclaimer.dart';
import 'first_run.dart';
import 'paywall.dart';
import 'notification_settings.dart';
import 'postpartum.dart';
import '../onboarding_ads.dart';
import '../app_lock.dart';
import '../backup.dart';
import '../legal_links.dart';
import 'security.dart';

class ProfileScreen extends StatefulWidget {
  final MamaState state;
  final bool onboarding;
  final VoidCallback? onIntroBack;
  const ProfileScreen({
    super.key,
    required this.state,
    this.onboarding = false,
    this.onIntroBack,
  });
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final TextEditingController name;
  PregnancyDating? dating;
  bool saving = false;
  bool choosingDating = false;
  @override
  void initState() {
    super.initState();
    name = TextEditingController(text: widget.state.name);
    dating = widget.state.pregnancyDating;
  }

  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    return Scaffold(
      appBar: widget.onboarding
          ? null
          : MamaAppBar(
              title: Text(s.t('Thông tin của mẹ', 'Pregnancy profile')),
            ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 22, 24, 30),
          children: [
            if (widget.onboarding && widget.onIntroBack != null) ...[
              Row(
                children: [
                  IconButton(
                    tooltip: s.t('Quay lại', 'Back'),
                    onPressed: widget.onIntroBack,
                    icon: Icon(MamaIcons.back, color: ink),
                  ),
                  const Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'mamá.',
                          style: TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -1.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => openLanguageScreen(context, s),
                    icon: Icon(MamaIcons.language, size: 18),
                    label: Text(s.language.code.toUpperCase()),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  const ClayArt(Clay.mother, size: 86),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.t('Thiết lập thai kỳ', 'Set up pregnancy'),
                          style: const TextStyle(
                            fontSize: 27,
                            height: 1.14,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -.5,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          s.t(
                            'Tạo hồ sơ riêng của mẹ.',
                            'Create your private profile.',
                          ),
                          style: TextStyle(color: muted, fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),
            ] else if (widget.onboarding) ...[
              Row(
                children: [
                  const Text(
                    'mamá.',
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 32,
                      letterSpacing: -1.8,
                    ),
                  ),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: () => openLanguageScreen(context, s),
                    icon: Icon(MamaIcons.language, size: 18),
                    label: Text(s.language.code.toUpperCase()),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                height: 208,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30),
                  gradient: heroGradient,
                ),
                child: Center(
                  child: ClayArt(
                    Clay.mother,
                    size: 198,
                    semanticLabel: s.t(
                      'Minh họa mẹ bầu',
                      'Pregnant mother illustration',
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 25),
              Text(
                s.t(
                  'Hành trình của mẹ\nbắt đầu từ đây.',
                  'Your motherhood\njourney starts here.',
                ),
                style: const TextStyle(
                  fontSize: 31,
                  fontWeight: FontWeight.w900,
                  height: 1.14,
                  letterSpacing: -.8,
                ),
              ),
              const SizedBox(height: 9),
              Text(
                s.t(
                  'Tạo hồ sơ riêng để theo dõi hành trình thai kỳ.',
                  'Create your private profile to follow your pregnancy journey.',
                ),
                style: TextStyle(color: muted, fontSize: 15),
              ),
              const SizedBox(height: 24),
            ],
            Text(
              s.t('Tên của mẹ (không bắt buộc)', 'Your name (optional)'),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: name,
              textCapitalization: TextCapitalization.words,
              maxLength: 40,
              decoration: InputDecoration(
                hintText: s.t('Ví dụ: Linh', 'e.g. Anna'),
                prefixIcon: Icon(MamaIcons.profile),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              s.t('Ngày dự sinh', 'Estimated due date'),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            SoftCard(
              onTap: () async {
                if (choosingDating) return;
                choosingDating = true;
                try {
                  final selected = await showPregnancyDatingSheet(
                    context,
                    s,
                    initial: dating,
                  );
                  if (selected != null && mounted) {
                    setState(() => dating = selected);
                  }
                } finally {
                  choosingDating = false;
                }
              },
              child: Row(
                children: [
                  const ClayArt(Clay.dueDate, size: 54),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          dating == null
                              ? s.t(
                                  'Tính hoặc nhập ngày dự sinh',
                                  'Calculate or enter due date',
                                )
                              : fmtDate(dating!.dueDate),
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 17,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          dating == null
                              ? s.t(
                                  'Kỳ kinh cuối · Tuổi thai · Thụ thai',
                                  'Last period · Gestational age · Conception',
                                )
                              : s.t(
                                  'Theo: ${dating!.method.label(s)}',
                                  'Based on: ${dating!.method.label(s)}',
                                ),
                          style: TextStyle(color: muted, fontSize: 12),
                        ),
                        if (dating != null) ...[
                          const SizedBox(height: 4),
                          Builder(
                            builder: (context) {
                              final p = PregnancyProgress(
                                dating!.dueDate,
                                DateTime.now(),
                              );
                              return Text(
                                s.t(
                                  '${p.week} tuần ${p.day} ngày',
                                  '${p.week} weeks ${p.day} days',
                                ),
                                style: TextStyle(
                                  color: purple,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12,
                                ),
                              );
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                  Icon(MamaIcons.chevronRight, color: purple),
                ],
              ),
            ),
            const SizedBox(height: 9),
            Text(
              s.t(
                'Ngày dự sinh chỉ là ước tính. Có thể cập nhật theo kết quả khám thai.',
                'Your due date is an estimate. Update it using your maternity care team’s guidance.',
              ),
              style: TextStyle(color: muted, fontSize: 13),
            ),
            const SizedBox(height: 18),
            if (widget.onboarding) ...[
              MedicalNotice(state: s),
              const SizedBox(height: 18),
            ],
            PrimaryAction(
              onPressed: dating == null || saving
                  ? null
                  : () async {
                      setState(() => saving = true);
                      await s.setDatingProfile(name.text, dating!);
                      if (!context.mounted) return;
                      if (!widget.onboarding) {
                        Navigator.pop(context);
                      } else {
                        setState(() => saving = false);
                      }
                    },
              label: widget.onboarding
                  ? s.t('Bắt đầu hành trình', 'Start my journey')
                  : s.t('Lưu thay đổi', 'Save changes'),
            ),
            const SizedBox(height: 12),
            if (widget.onboarding)
              Text(
                s.t(
                  'Dữ liệu được lưu trên thiết bị này.',
                  'Your data stays on this device.',
                ),
                textAlign: TextAlign.center,
                style: TextStyle(color: muted, fontSize: 12),
              ),
            if (widget.onboarding && BackupService.supported) ...[
              const SizedBox(height: 4),
              Center(
                child: TextButton.icon(
                  key: const ValueKey('onboarding-restore'),
                  onPressed: saving
                      ? null
                      : () => startRestore(
                            context,
                            s,
                            confirmReplace: false,
                          ),
                  icon: Icon(MamaIcons.history, size: 18),
                  label: Text(
                    s.t(
                      'Đã có bản sao lưu? Khôi phục',
                      'Have a backup? Restore it',
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class SettingsScreen extends StatelessWidget {
  final MamaState state;
  final OnboardingAdSlots? notificationAds;
  const SettingsScreen({super.key, required this.state, this.notificationAds});
  @override
  Widget build(BuildContext context) {
    final s = state;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        Text(
          s.t('Cá nhân', 'My profile'),
          style: const TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 30,
            letterSpacing: -1,
          ),
        ),
        const SizedBox(height: 22),
        SoftCard(
          color: rose,
          onTap: () => s.isPostpartum
              ? showBirthConfirmation(context, s)
              : Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ProfileScreen(state: s),
                  ),
                ),
          child: Row(
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  color: Colors.white,
                ),
                child: Center(
                  child: ClayArt(
                    s.isPostpartum ? Clay.skinContact : Clay.mother,
                    size: 64,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.name.isEmpty ? s.t('Mẹ yêu', 'Mama') : s.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 23,
                      ),
                    ),
                    Text(
                      s.isPostpartum
                          ? s.t('Hành trình sau sinh', 'Postpartum journey')
                          : s.t(
                              'Tuần ${s.progress.week} · ${s.progress.day} ngày',
                              'Week ${s.progress.week} · ${s.progress.day} days',
                            ),
                      style: TextStyle(color: muted),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      s.isPostpartum
                          ? '${s.t('Ngày sinh', 'Born')}: ${fmtDate(s.babyProfile!.birthday)}'
                          : s.t(
                              'Dự sinh: ${fmtDate(s.dueDate!)}',
                              'Due: ${fmtDate(s.dueDate!)}',
                            ),
                      style: TextStyle(
                        color: purple,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(MamaIcons.chevronRight, color: purple),
            ],
          ),
        ),
        const SizedBox(height: 20),
        if (s.isPostpartum) ...[
          PeriodCompanionCard(state: s),
          const SizedBox(height: 12),
          SoftCard(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(MamaIcons.calendar, color: purple),
                  title: Text(s.t('Hồ sơ của bé', 'Baby profile')),
                  onTap: () => showBirthConfirmation(context, s),
                  trailing: Icon(MamaIcons.chevronRight),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(MamaIcons.diary, color: purple),
                  title: Text(s.t('Lưu trữ thai kỳ', 'Pregnancy archive')),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PregnancyArchive(state: s),
                    ),
                  ),
                  trailing: Icon(MamaIcons.chevronRight),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(MamaIcons.back, color: muted),
                  title: Text(
                    s.t('Quay lại chế độ thai kỳ', 'Return to pregnancy'),
                  ),
                  onTap: () async {
                    final yes = await showMamaConfirm(
                      context,
                      title: s.t(
                        'Quay lại chế độ thai kỳ?',
                        'Return to pregnancy mode?',
                      ),
                      message: s.t(
                        'Nhật ký mẹ và bé vẫn được giữ lại. Chỉ dùng nếu đã xác nhận sinh nhầm.',
                        'Mom and baby logs will be kept. Use this only to correct an accidental birth confirmation.',
                      ),
                      subject: s.t('Chế độ theo dõi', 'Tracking mode'),
                      art: Clay.dueDate,
                      icon: MamaIcons.back,
                      cancel: s.t('Giữ lại', 'Keep'),
                      confirm: s.t('Quay lại', 'Return'),
                    );
                    if (yes == true) await s.returnToPregnancy();
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ] else ...[
          BirthTransitionCard(state: s),
          const SizedBox(height: 12),
        ],
        PremiumEntry(state: s),
        const SizedBox(height: 20),
        SectionTitle(s.t('Thiết lập', 'Settings'), icon: MamaIcons.settings),
        const SizedBox(height: 10),
        SoftCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              ListTile(
                leading: Icon(MamaIcons.profileEdit, color: coral),
                title: Text(
                  s.isPostpartum
                      ? s.t('Chỉnh sửa hồ sơ của bé', 'Edit baby profile')
                      : s.t('Chỉnh sửa hồ sơ', 'Edit profile'),
                ),
                trailing: Icon(MamaIcons.chevronRight),
                onTap: () => s.isPostpartum
                    ? showBirthConfirmation(context, s)
                    : Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ProfileScreen(state: s),
                        ),
                      ),
              ),
              const Divider(height: 1, indent: 17, endIndent: 17),
              ListTile(
                leading: Icon(MamaIcons.language, color: coral),
                title: Text(s.t('Ngôn ngữ', 'Language')),
                subtitle: Text(s.language.nativeName),
                trailing: Icon(MamaIcons.chevronRight),
                onTap: () => openLanguageScreen(context, s),
              ),
              const Divider(height: 1, indent: 17, endIndent: 17),
              ListTile(
                key: const ValueKey('profile-appearance'),
                leading: Icon(MamaIcons.sliders, color: coral),
                title: Text(s.t('Giao diện', 'Appearance')),
                subtitle: Text(s.english ? s.palette.nameEn : s.palette.nameVi),
                trailing: Icon(MamaIcons.chevronRight),
                onTap: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => AppearanceScreen(state: s))),
              ),
              const Divider(height: 1, indent: 17, endIndent: 17),
              ListTile(
                key: const ValueKey('profile-notification-settings'),
                leading: Icon(MamaIcons.notification, color: coral),
                title: Text(s.t('Thông báo', 'Notifications')),
                subtitle: Text(
                  s.activeReminderCount == 0
                      ? s.t('Chưa bật nhắc nhở nào', 'No reminders on')
                      : s.t('${s.activeReminderCount} nhắc nhở đang bật',
                          '${s.activeReminderCount} reminders on'),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (!s.notificationsSeen)
                      Container(
                        margin: const EdgeInsets.only(right: 6),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: coral,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          s.t('Mới', 'New'),
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w800),
                        ),
                      ),
                    Icon(MamaIcons.chevronRight),
                  ],
                ),
                onTap: () => showNotificationSettings(
                  context,
                  s,
                  ads: notificationAds,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 25),
        SectionTitle(s.t('Quyền riêng tư', 'Privacy'), icon: MamaIcons.privacy),
        const SizedBox(height: 10),
        SoftCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              ListTile(
                leading: Icon(MamaIcons.device, color: coral),
                title: Text(s.t('Lưu trữ trên thiết bị', 'On-device storage')),
                subtitle: Text(
                  s.t(
                    'Không đăng nhập · Không đồng bộ',
                    'No account · No cloud sync',
                  ),
                ),
              ),
              if (AppLock.current != null) ...[
                const Divider(height: 1, indent: 17, endIndent: 17),
                AnimatedBuilder(
                  animation: AppLock.current!,
                  builder: (context, _) => ListTile(
                    key: const ValueKey('profile-app-lock'),
                    leading: Icon(MamaIcons.shield, color: coral),
                    title: Text(s.t('Khóa ứng dụng', 'App lock')),
                    subtitle: Text(AppLock.current!.enabled
                        ? s.t('Đang bật', 'On')
                        : s.t('Đang tắt', 'Off')),
                    trailing: Icon(MamaIcons.chevronRight),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => SecuritySettingsScreen(
                            state: s, lock: AppLock.current!),
                      ),
                    ),
                  ),
                ),
              ],
              if (BackupService.supported) ...[
                const Divider(height: 1, indent: 17, endIndent: 17),
                ListTile(
                  key: const ValueKey('profile-backup'),
                  leading: Icon(MamaIcons.save, color: coral),
                  title: Text(s.t('Sao lưu dữ liệu', 'Back up data')),
                  subtitle: Text(s.t('Xuất ra file, có thể đặt mật khẩu',
                      'Export to a file, optionally password-protected')),
                  trailing: Icon(MamaIcons.chevronRight),
                  onTap: () => showBackupSheet(context, s),
                ),
                const Divider(height: 1, indent: 17, endIndent: 17),
                ListTile(
                  key: const ValueKey('profile-restore'),
                  leading: Icon(MamaIcons.history, color: coral),
                  title: Text(
                      s.t('Khôi phục từ bản sao lưu', 'Restore from a backup')),
                  trailing: Icon(MamaIcons.chevronRight),
                  onTap: () => startRestore(context, s),
                ),
              ],
              const Divider(height: 1, indent: 17, endIndent: 17),
              ListTile(
                leading: Icon(MamaIcons.eraseData, color: coral),
                title: Text(s.t('Xóa toàn bộ dữ liệu', 'Erase all data')),
                trailing: Icon(MamaIcons.chevronRight),
                onTap: () async {
                  final approved = await showMamaConfirm(
                    context,
                    title: s.t('Xóa toàn bộ dữ liệu?', 'Erase all data?'),
                    message: s.t(
                      'Hồ sơ, lịch sử, ảnh kỷ niệm và tất cả ghi chép sẽ bị xóa. Không thể hoàn tác.',
                      'Your profile, photos, history and all entries will be erased. This cannot be undone.',
                    ),
                    subject: s.t(
                      'Dữ liệu lưu trên thiết bị này',
                      'Data stored on this device',
                    ),
                    art: Clay.safety,
                    icon: MamaIcons.eraseData,
                    cancel: s.t('Giữ lại', 'Keep data'),
                    confirm: s.t('Xóa dữ liệu', 'Erase data'),
                  );
                  if (approved == true) {
                    await s.reset();
                    await AppLock.current?.disable();
                  }
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        SectionTitle(
          s.t('Thông tin & hỗ trợ', 'Information & support'),
          icon: MamaIcons.info,
        ),
        const SizedBox(height: 10),
        MedicalNotice(state: s),
        const SizedBox(height: 12),
        SoftCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              ListTile(
                key: const ValueKey('profile-privacy-policy'),
                leading: Icon(MamaIcons.privacy, color: coral),
                title: Text(s.t('Chính sách quyền riêng tư', 'Privacy policy')),
                trailing: Icon(MamaIcons.link),
                onTap: () => openLegalPage(context, s, privacyUrl),
              ),
              const Divider(height: 1, indent: 17, endIndent: 17),
              ListTile(
                key: const ValueKey('profile-terms'),
                leading: Icon(MamaIcons.note, color: coral),
                title: Text(s.t('Điều khoản sử dụng', 'Terms of use')),
                trailing: Icon(MamaIcons.link),
                onTap: () => openLegalPage(context, s, termsUrl),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text(
          s.t('Mamá Journey · Phiên bản 2.7.1', 'Mamá Journey · Version 2.7.1'),
          textAlign: TextAlign.center,
          style: TextStyle(color: muted, fontSize: 12),
        ),
        const SizedBox(height: 8),
        Text(
          s.t(
            'Nhật ký theo dõi cá nhân, không phải ứng dụng chẩn đoán y khoa.',
            'A personal tracking journal, not a medical diagnostic app.',
          ),
          textAlign: TextAlign.center,
          style: TextStyle(color: muted, fontSize: 12),
        ),
      ],
    );
  }
}
