import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../app_lock.dart';
import '../backup.dart';
import '../mama_dialogs.dart';
import '../sheets.dart';
import '../state.dart';
import '../theme.dart';
import '../event_motion.dart';

// ---------------------------------------------------------------------------
// PIN pad
// ---------------------------------------------------------------------------

class PinPad extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;
  final VoidCallback? onBiometric;
  final String biometricLabel, deleteLabel;
  final bool enabled;

  /// Bump to shake the PIN dots after a rejected entry.
  final int shake;
  const PinPad({
    super.key,
    required this.value,
    required this.onChanged,
    required this.deleteLabel,
    this.biometricLabel = '',
    this.onBiometric,
    this.enabled = true,
    this.shake = 0,
  });

  void _digit(String d) {
    if (!enabled || value.length >= AppLock.pinLength) return;
    HapticFeedback.selectionClick();
    onChanged(value + d);
  }

  Widget _key(BuildContext c,
      {required Widget child, String? label, VoidCallback? onTap, Key? key}) {
    return Semantics(
      button: true,
      label: label,
      enabled: onTap != null && enabled,
      excludeSemantics: label != null,
      child: SizedBox.square(
        dimension: 74,
        child: Material(
          key: key,
          color: onTap == null ? Colors.transparent : surface,
          shape: CircleBorder(side: BorderSide(color: lilacBorder)),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: enabled ? onTap : null,
            child: Center(child: child),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget digit(String d) => _key(context,
        key: ValueKey('pin-key-$d'),
        label: d,
        onTap: () => _digit(d),
        child: Text(d,
            style: TextStyle(
                fontSize: 28, fontWeight: FontWeight.w700, color: ink)));
    Widget row(List<Widget> keys) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 7),
          child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: keys),
        );
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Semantics(
        label: '${value.length} / ${AppLock.pinLength}',
        child: ClayPop(
          key: const ValueKey('pin-shake'),
          trigger: shake,
          when: triggerIncreased,
          style: PopStyle.shake,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < AppLock.pinLength; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 120),
                  margin: const EdgeInsets.symmetric(horizontal: 9),
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i < value.length ? purple : Colors.transparent,
                    border: Border.all(color: purple, width: 2),
                  ),
                ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 26),
      ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 330),
        child: Column(children: [
          row([digit('1'), digit('2'), digit('3')]),
          row([digit('4'), digit('5'), digit('6')]),
          row([digit('7'), digit('8'), digit('9')]),
          row([
            onBiometric == null
                ? const SizedBox.square(dimension: 74)
                : _key(context,
                    key: const ValueKey('pin-biometric'),
                    label: biometricLabel,
                    onTap: onBiometric,
                    child:
                        Icon(Icons.fingerprint, size: 34, color: purple)),
            digit('0'),
            _key(context,
                key: const ValueKey('pin-delete'),
                label: deleteLabel,
                onTap: value.isEmpty
                    ? null
                    : () => onChanged(value.substring(0, value.length - 1)),
                child: Icon(Icons.backspace_outlined,
                    size: 26, color: muted)),
          ]),
        ]),
      ),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Lock gate and lock screen
// ---------------------------------------------------------------------------

/// Covers every route (including dialogs) while the app is locked. Used as
/// MaterialApp.builder, so it must not rely on a Navigator.
class AppLockGate extends StatelessWidget {
  final AppLock lock;
  final MamaState state;
  final Widget? child;
  const AppLockGate(
      {super.key, required this.lock, required this.state, this.child});

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: lock,
        builder: (context, _) {
          if (lock.locked) FocusManager.instance.primaryFocus?.unfocus();
          return Stack(fit: StackFit.expand, children: [
            if (child != null)
              ExcludeSemantics(
                  excluding: lock.locked,
                  child: TickerMode(enabled: !lock.locked, child: child!)),
            if (lock.locked)
              LockScreen(lock: lock, state: state)
            else if (lock.obscured)
              ColoredBox(
                  key: ValueKey('privacy-cover'),
                  color: cream,
                  child: Center(child: ClayBadge(Clay.safety, size: 92))),
          ]);
        },
      );
}

class LockScreen extends StatefulWidget {
  final AppLock lock;
  final MamaState state;
  const LockScreen({super.key, required this.lock, required this.state});
  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  int shakes = 0;
  String pin = '';
  String? error;
  bool busy = false, forgot = false;
  Timer? ticker;

  MamaState get s => widget.state;
  AppLock get lock => widget.lock;

  @override
  void initState() {
    super.initState();
    _tick();
    if (lock.biometric) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        await lock.refreshBiometricAvailability();
        if (mounted && lock.locked) await _biometric();
      });
    }
  }

  void _tick() {
    ticker?.cancel();
    if (lock.lockoutRemaining > Duration.zero) {
      ticker = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;
        setState(() {});
        if (lock.lockoutRemaining == Duration.zero) {
          ticker?.cancel();
          setState(() => error = null);
        }
      });
    }
  }

  @override
  void dispose() {
    ticker?.cancel();
    super.dispose();
  }

  String _lockoutText() => s.t(
      'Nhập sai quá nhiều lần. Thử lại sau ${lock.lockoutRemaining.inSeconds + 1} giây.',
      'Too many attempts. Try again in ${lock.lockoutRemaining.inSeconds + 1} seconds.');

  Future<void> _biometric() async {
    if (busy) return;
    await lock.unlockWithBiometric(
      title: s.t('Mở khóa Mamá Journey', 'Unlock Mamá Journey'),
      subtitle:
          s.t('Dùng vân tay hoặc khuôn mặt', 'Use your fingerprint or face'),
      cancel: s.t('Dùng mã PIN', 'Use PIN'),
    );
  }

  Future<void> _changed(String value) async {
    setState(() {
      pin = value;
      error = null;
    });
    if (value.length < AppLock.pinLength) return;
    setState(() => busy = true);
    final result = await lock.unlock(value);
    if (!mounted) return;
    setState(() {
      busy = false;
      pin = '';
      shakes++;
      if (result == PinCheck.wrong) {
        final left = AppLock.freeAttempts - lock.failedAttempts;
        error = left > 0
            ? s.t('Sai mã PIN. Còn $left lần thử.',
                'Wrong PIN. $left attempts left.')
            : s.t('Sai mã PIN.', 'Wrong PIN.');
        HapticFeedback.heavyImpact();
      } else if (result == PinCheck.lockedOut) {
        error = _lockoutText();
        _tick();
      }
    });
  }

  Future<void> _eraseEverything() async {
    setState(() => busy = true);
    await s.reset();
    await lock.disable();
  }

  @override
  Widget build(BuildContext context) {
    final lockedOut = lock.lockoutRemaining > Duration.zero;
    final showBiometric = lock.biometric && lock.biometricAvailable;
    return Material(
      key: const ValueKey('lock-screen'),
      color: cream,
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                child: forgot
                    ? _forgotPanel()
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const ClayBadge(Clay.safety, size: 82),
                          const SizedBox(height: 16),
                          Text('mamá.',
                              style: TextStyle(
                                  fontSize: 30,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: -1,
                                  color: ink)),
                          const SizedBox(height: 8),
                          Text(
                              s.t('Nhập mã PIN để mở khóa',
                                  'Enter your PIN to unlock'),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  fontSize: 17, fontWeight: FontWeight.w700)),
                          SizedBox(
                            height: 44,
                            child: Center(
                              child: Text(
                                lockedOut ? _lockoutText() : (error ?? ''),
                                key: const ValueKey('lock-error'),
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                    color: danger, fontWeight: FontWeight.w600),
                              ),
                            ),
                          ),
                          PinPad(
                            shake: shakes,
                            value: pin,
                            enabled: !busy && !lockedOut,
                            onChanged: _changed,
                            deleteLabel: s.t('Xóa', 'Delete'),
                            biometricLabel: s.t('Mở bằng vân tay / khuôn mặt',
                                'Unlock with biometrics'),
                            onBiometric: showBiometric ? _biometric : null,
                          ),
                          const SizedBox(height: 14),
                          TextButton(
                            key: const ValueKey('lock-forgot'),
                            onPressed: busy
                                ? null
                                : () => setState(() => forgot = true),
                            child: Text(s.t('Quên mã PIN?', 'Forgot PIN?')),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _forgotPanel() => Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const ClayBadge(Clay.safety, size: 82),
          const SizedBox(height: 18),
          Text(s.t('Quên mã PIN?', 'Forgot PIN?'),
              style:
                  const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
          const SizedBox(height: 12),
          Text(
            s.t(
              'Dữ liệu chỉ lưu trên thiết bị này và không có tài khoản, nên không thể lấy lại mã PIN. Bạn có thể xóa toàn bộ dữ liệu để dùng lại ứng dụng, sau đó khôi phục từ file sao lưu nếu có.',
              'Your data is only stored on this device and there is no account, so the PIN cannot be recovered. You can erase all data to use the app again, then restore from a backup file if you have one.',
            ),
            textAlign: TextAlign.center,
            style: TextStyle(color: muted, height: 1.4),
          ),
          const SizedBox(height: 24),
          PrimaryAction(
            key: const ValueKey('lock-erase'),
            label: s.t('Xóa toàn bộ dữ liệu', 'Erase all data'),
            icon: MamaIcons.eraseData,
            destructive: true,
            busy: busy,
            onPressed: _eraseEverything,
          ),
          const SizedBox(height: 10),
          TextButton(
            onPressed: busy ? null : () => setState(() => forgot = false),
            child: Text(s.t('Quay lại nhập mã PIN', 'Back to PIN entry')),
          ),
        ],
      );
}

// ---------------------------------------------------------------------------
// PIN entry pages (set, confirm, verify)
// ---------------------------------------------------------------------------

/// Asks for a new PIN twice. Returns the PIN, or null when cancelled.
Future<String?> askNewPin(BuildContext context, MamaState s) =>
    Navigator.of(context).push<String>(MaterialPageRoute(
        builder: (_) => _PinEntryPage(state: s, verify: null)));

/// Asks for the current PIN. Returns true when it matches.
Future<bool> verifyCurrentPin(
    BuildContext context, MamaState s, AppLock lock) async {
  if (!lock.enabled) return true;
  final ok = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => _PinEntryPage(state: s, verify: lock)));
  return ok == true;
}

class _PinEntryPage extends StatefulWidget {
  final MamaState state;
  final AppLock? verify;
  const _PinEntryPage({required this.state, required this.verify});
  @override
  State<_PinEntryPage> createState() => _PinEntryPageState();
}

class _PinEntryPageState extends State<_PinEntryPage> {
  int shakes = 0;
  String pin = '';
  String? first, error;
  bool busy = false;
  MamaState get s => widget.state;

  Future<void> _changed(String value) async {
    setState(() {
      pin = value;
      error = null;
    });
    if (value.length < AppLock.pinLength) return;
    final lock = widget.verify;
    if (lock != null) {
      setState(() => busy = true);
      final r = await lock.check(value);
      if (!mounted) return;
      if (r == PinCheck.ok) {
        Navigator.pop(context, true);
        return;
      }
      setState(() {
        busy = false;
        pin = '';
        shakes++;
        error = r == PinCheck.lockedOut
            ? s.t('Nhập sai quá nhiều lần. Vui lòng thử lại sau.',
                'Too many attempts. Please try again later.')
            : s.t('Sai mã PIN.', 'Wrong PIN.');
      });
      return;
    }
    if (first == null) {
      setState(() {
        first = value;
        pin = '';
      });
    } else if (first == value) {
      Navigator.pop(context, value);
    } else {
      setState(() {
        first = null;
        pin = '';
        shakes++;
        error = s.t('Mã PIN không khớp. Hãy nhập lại.',
            'PINs do not match. Please try again.');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final verifying = widget.verify != null;
    final title = verifying
        ? s.t('Nhập mã PIN hiện tại', 'Enter your current PIN')
        : first == null
            ? s.t('Tạo mã PIN 4 số', 'Create a 4-digit PIN')
            : s.t('Nhập lại mã PIN', 'Confirm your PIN');
    return Scaffold(
      backgroundColor: cream,
      appBar: MamaAppBar(title: Text(s.t('Mã PIN', 'PIN'))),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Column(children: [
            const ClayBadge(Clay.safety, size: 72),
            const SizedBox(height: 14),
            Text(title,
                key: const ValueKey('pin-entry-title'),
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            SizedBox(
              height: 42,
              child: Center(
                child: Text(
                  error ??
                      (verifying
                          ? ''
                          : s.t('Đừng dùng ngày sinh hay dãy số dễ đoán.',
                              'Avoid birthdays or easy sequences.')),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: error == null ? muted : danger,
                      fontWeight: FontWeight.w600),
                ),
              ),
            ),
            PinPad(
              shake: shakes,
              value: pin,
              enabled: !busy,
              onChanged: _changed,
              deleteLabel: s.t('Xóa', 'Delete'),
            ),
          ]),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Security settings page
// ---------------------------------------------------------------------------

String autoLockLabel(MamaState s, int seconds) => switch (seconds) {
      0 => s.t('Ngay khi rời ứng dụng', 'Immediately'),
      60 => s.t('Sau 1 phút', 'After 1 minute'),
      _ => s.t('Sau 5 phút', 'After 5 minutes'),
    };

class SecuritySettingsScreen extends StatefulWidget {
  final MamaState state;
  final AppLock lock;
  const SecuritySettingsScreen(
      {super.key, required this.state, required this.lock});
  @override
  State<SecuritySettingsScreen> createState() => _SecuritySettingsScreenState();
}

class _SecuritySettingsScreenState extends State<SecuritySettingsScreen> {
  MamaState get s => widget.state;
  AppLock get lock => widget.lock;

  @override
  void initState() {
    super.initState();
    unawaited(lock.refreshBiometricAvailability());
  }

  void _snack(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _toggleLock(bool on) async {
    if (on) {
      final pin = await askNewPin(context, s);
      if (pin == null || !mounted) return;
      await lock.setPin(pin);
      await lock.refreshBiometricAvailability();
      if (mounted) _snack(s.t('Đã bật khóa ứng dụng.', 'App lock is on.'));
    } else {
      if (!await verifyCurrentPin(context, s, lock) || !mounted) return;
      await lock.disable();
      if (mounted) _snack(s.t('Đã tắt khóa ứng dụng.', 'App lock is off.'));
    }
  }

  Future<void> _changePin() async {
    if (!await verifyCurrentPin(context, s, lock) || !mounted) return;
    final pin = await askNewPin(context, s);
    if (pin == null || !mounted) return;
    await lock.setPin(pin);
    if (mounted) _snack(s.t('Đã đổi mã PIN.', 'PIN changed.'));
  }

  Future<void> _toggleBiometric(bool on) async {
    if (on) {
      final ok = await lock.authenticate(
        title: s.t('Bật mở khóa sinh trắc học', 'Turn on biometric unlock'),
        subtitle: s.t('Xác nhận vân tay hoặc khuôn mặt',
            'Confirm your fingerprint or face'),
        cancel: s.t('Hủy', 'Cancel'),
      );
      if (!ok) return;
    }
    await lock.setBiometric(on);
  }

  Future<void> _autoLock() async {
    final picked = await showMamaOptions<int>(
      context,
      title: s.t('Tự động khóa', 'Auto-lock'),
      subtitle: s.t('Khóa lại khi bạn rời ứng dụng',
          'Lock again after you leave the app'),
      apply: s.t('Áp dụng', 'Apply'),
      art: Clay.safety,
      initial: lock.autoLockSeconds,
      options: [
        for (final v in AppLock.autoLockChoices)
          MamaOption(v, autoLockLabel(s, v))
      ],
    );
    if (picked != null) await lock.setAutoLock(picked);
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: lock,
        builder: (context, _) => Scaffold(
          backgroundColor: cream,
          appBar: MamaAppBar(title: Text(s.t('Khóa ứng dụng', 'App lock'))),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
            children: [
              SoftCard(
                padding: EdgeInsets.zero,
                child: Column(children: [
                  SwitchListTile(
                    key: const ValueKey('lock-toggle'),
                    secondary: Icon(MamaIcons.shield, color: coral),
                    title: Text(s.t('Khóa bằng mã PIN', 'Lock with a PIN')),
                    subtitle: Text(s.t('Yêu cầu mã PIN mỗi khi mở ứng dụng',
                        'Ask for a PIN whenever the app opens')),
                    value: lock.enabled,
                    onChanged: _toggleLock,
                  ),
                  if (lock.enabled) ...[
                    const Divider(height: 1, indent: 17, endIndent: 17),
                    ListTile(
                      key: const ValueKey('lock-change-pin'),
                      leading: Icon(MamaIcons.edit, color: coral),
                      title: Text(s.t('Đổi mã PIN', 'Change PIN')),
                      trailing: Icon(MamaIcons.chevronRight),
                      onTap: _changePin,
                    ),
                    const Divider(height: 1, indent: 17, endIndent: 17),
                    SwitchListTile(
                      key: const ValueKey('lock-biometric'),
                      secondary: Icon(Icons.fingerprint, color: coral),
                      title: Text(s.t('Mở bằng vân tay / khuôn mặt',
                          'Unlock with biometrics')),
                      subtitle: Text(lock.biometricAvailable
                          ? s.t('Dùng sinh trắc học đã cài trên máy',
                              'Use the biometrics set up on this device')
                          : s.t('Thiết bị chưa cài vân tay hoặc khuôn mặt',
                              'No fingerprint or face is set up on this device')),
                      value: lock.biometric && lock.biometricAvailable,
                      onChanged:
                          lock.biometricAvailable ? _toggleBiometric : null,
                    ),
                    const Divider(height: 1, indent: 17, endIndent: 17),
                    ListTile(
                      key: const ValueKey('lock-auto'),
                      leading: Icon(MamaIcons.clock, color: coral),
                      title: Text(s.t('Tự động khóa', 'Auto-lock')),
                      subtitle: Text(autoLockLabel(s, lock.autoLockSeconds)),
                      trailing: Icon(MamaIcons.chevronRight),
                      onTap: _autoLock,
                    ),
                  ],
                ]),
              ),
              const SizedBox(height: 16),
              SoftCard(
                color: lavender,
                child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(MamaIcons.info, color: purple),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          s.t(
                            'Nếu quên mã PIN, cách duy nhất để dùng lại ứng dụng là xóa toàn bộ dữ liệu. Hãy sao lưu dữ liệu thường xuyên.',
                            'If you forget your PIN, the only way back into the app is to erase all data. Back up your data regularly.',
                          ),
                          style: const TextStyle(height: 1.4),
                        ),
                      ),
                    ]),
              ),
            ],
          ),
        ),
      );
}

// ---------------------------------------------------------------------------
// Backup and restore flows
// ---------------------------------------------------------------------------

String backupErrorText(MamaState s, BackupError e) => switch (e) {
      BackupError.unavailable => s.t('Thiết bị này chưa hỗ trợ sao lưu.',
          'Backup is not available on this device.'),
      BackupError.invalidFile => s.t(
          'File này không phải bản sao lưu Mamá Journey hợp lệ.',
          'This file is not a valid Mamá Journey backup.'),
      BackupError.newerVersion => s.t(
          'Bản sao lưu được tạo bởi phiên bản mới hơn. Hãy cập nhật ứng dụng.',
          'This backup was made by a newer version. Please update the app.'),
      BackupError.wrongPassword => s.t('Sai mật khẩu.', 'Wrong password.'),
      BackupError.failed => s.t('Không thể lưu bản sao lưu. Vui lòng thử lại.',
          'Could not save the backup. Please try again.'),
    };

Future<void> showBackupSheet(BuildContext context, MamaState s,
    {BackupService? service}) async {
  final backup = service ?? BackupService(s);
  final messenger = ScaffoldMessenger.of(context);
  final password = TextEditingController(), confirm = TextEditingController();
  var protect = true, busy = false;
  String? error;
  final outcome = await showMamaSheet<String>(
    context,
    builder: (c) => StatefulBuilder(builder: (c, set) {
      Future<void> submit() async {
        if (protect) {
          if (password.text.length < 6) {
            set(() => error = s.t('Mật khẩu cần ít nhất 6 ký tự.',
                'Password must be at least 6 characters.'));
            return;
          }
          if (password.text != confirm.text) {
            set(() => error = s.t(
                'Mật khẩu nhập lại không khớp.', 'Passwords do not match.'));
            return;
          }
        }
        set(() {
          busy = true;
          error = null;
        });
        try {
          final saved =
              await backup.export(password: protect ? password.text : null);
          if (c.mounted) Navigator.pop(c, saved ? 'saved' : null);
        } on BackupException catch (e) {
          set(() {
            busy = false;
            error = backupErrorText(s, e.error);
          });
        }
      }

      return MamaSheet(
        title: s.t('Sao lưu dữ liệu', 'Back up data'),
        subtitle: s.t('Lưu một bản sao vào nơi bạn chọn',
            'Save a copy wherever you choose'),
        art: Clay.safety,
        action: s.t('Tạo file sao lưu', 'Create backup file'),
        actionIcon: MamaIcons.save,
        busy: busy,
        onSubmit: busy ? null : submit,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(
            s.t(
              'Gồm hồ sơ, nhật ký, số đo, lịch hẹn và ${s.photos.length} ảnh kỷ niệm. Bạn có thể lưu vào Tải xuống, Google Drive hoặc gửi sang máy khác.',
              'Includes your profile, journal, measurements, appointments and ${s.photos.length} photos. Save it to Downloads, Google Drive or send it to another device.',
            ),
            style: TextStyle(color: muted, height: 1.4),
          ),
          const SizedBox(height: 10),
          SwitchListTile(
            key: const ValueKey('backup-protect'),
            contentPadding: EdgeInsets.zero,
            title: Text(s.t('Bảo vệ bằng mật khẩu', 'Protect with a password')),
            subtitle: Text(s.t('Nên bật: file chứa dữ liệu sức khỏe',
                'Recommended: the file holds health data')),
            value: protect,
            onChanged: busy ? null : (v) => set(() => protect = v),
          ),
          if (protect) ...[
            const SizedBox(height: 6),
            TextField(
              key: const ValueKey('backup-password'),
              controller: password,
              obscureText: true,
              enabled: !busy,
              autofillHints: const [AutofillHints.newPassword],
              decoration: InputDecoration(
                  labelText: s.t('Mật khẩu', 'Password'),
                  prefixIcon: Icon(MamaIcons.shield)),
            ),
            const SizedBox(height: 10),
            TextField(
              key: const ValueKey('backup-password-confirm'),
              controller: confirm,
              obscureText: true,
              enabled: !busy,
              decoration: InputDecoration(
                  labelText: s.t('Nhập lại mật khẩu', 'Confirm password'),
                  prefixIcon: Icon(MamaIcons.shield)),
            ),
            const SizedBox(height: 8),
            Text(
              s.t('Không thể khôi phục file nếu quên mật khẩu.',
                  'The file cannot be restored without this password.'),
              style: TextStyle(color: muted, fontSize: 12),
            ),
          ],
          if (error != null) ...[
            const SizedBox(height: 10),
            Text(error!,
                key: const ValueKey('backup-error'),
                style: const TextStyle(
                    color: danger, fontWeight: FontWeight.w600)),
          ],
        ]),
      );
    }),
  );
  password.dispose();
  confirm.dispose();
  if (outcome == 'saved') {
    messenger.showSnackBar(
        SnackBar(content: Text(s.t('Đã lưu bản sao lưu.', 'Backup saved.'))));
  }
}

Future<String?> _askBackupPassword(
    BuildContext context, MamaState s, Future<String?> Function(String) tryIt) {
  final controller = TextEditingController();
  var busy = false;
  String? error;
  return showMamaSheet<String>(
    context,
    builder: (c) => StatefulBuilder(builder: (c, set) {
      Future<void> submit() async {
        if (controller.text.isEmpty) return;
        set(() {
          busy = true;
          error = null;
        });
        final e = await tryIt(controller.text);
        if (!c.mounted) return;
        if (e == null) {
          Navigator.pop(c, 'ok');
        } else {
          set(() {
            busy = false;
            error = e;
          });
        }
      }

      return MamaSheet(
        title: s.t('Nhập mật khẩu', 'Enter password'),
        subtitle:
            s.t('Bản sao lưu này được bảo vệ', 'This backup is protected'),
        art: Clay.safety,
        action: s.t('Mở bản sao lưu', 'Open backup'),
        busy: busy,
        onSubmit: busy ? null : submit,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          TextField(
            key: const ValueKey('restore-password'),
            controller: controller,
            obscureText: true,
            autofocus: true,
            enabled: !busy,
            onSubmitted: (_) => submit(),
            decoration: InputDecoration(
                labelText: s.t('Mật khẩu', 'Password'),
                prefixIcon: Icon(MamaIcons.shield)),
          ),
          if (error != null) ...[
            const SizedBox(height: 10),
            Text(error!,
                style: const TextStyle(
                    color: danger, fontWeight: FontWeight.w600)),
          ],
        ]),
      );
    }),
  ).whenComplete(controller.dispose);
}

Future<T> _withProgress<T>(
    BuildContext context, MamaState s, Future<T> Function() task) async {
  final nav = Navigator.of(context);
  unawaited(showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => PopScope(
      canPop: false,
      child: Center(
        child: SoftCard(
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            const SizedBox.square(
                dimension: 22,
                child: CircularProgressIndicator(strokeWidth: 2.5)),
            const SizedBox(width: 14),
            Text(s.t('Đang xử lý…', 'Working…'),
                style: const TextStyle(fontWeight: FontWeight.w700)),
          ]),
        ),
      ),
    ),
  ));
  try {
    return await task();
  } finally {
    nav.pop();
  }
}

/// [confirmReplace] asks before picking a file; skip it during first-run
/// setup, where there is no journal data yet to lose.
Future<void> startRestore(BuildContext context, MamaState s,
    {BackupService? service, bool confirmReplace = true}) async {
  final backup = service ?? BackupService(s);
  final messenger = ScaffoldMessenger.of(context);
  void snack(String t) => messenger.showSnackBar(SnackBar(content: Text(t)));

  final go = !confirmReplace ||
      await showMamaConfirm(
        context,
        title: s.t('Khôi phục từ bản sao lưu?', 'Restore from a backup?'),
        message: s.t(
          'Toàn bộ dữ liệu hiện có trên máy sẽ được thay bằng dữ liệu trong file sao lưu.',
          'All data currently on this device will be replaced by the data in the backup file.',
        ),
        art: Clay.safety,
        icon: MamaIcons.history,
        cancel: s.t('Hủy', 'Cancel'),
        confirm: s.t('Chọn file', 'Choose file'),
      );
  if (!go || !context.mounted) return;

  PickedBackup? picked;
  File? plain;
  ParsedBackup? parsed;
  var applied = false;
  try {
    picked = await backup.pick();
    if (picked == null || !context.mounted) return;
    if (picked.encrypted) {
      final p = picked;
      final ok = await _askBackupPassword(context, s, (password) async {
        try {
          plain = await backup.decrypt(p, password);
          return null;
        } on BackupException catch (e) {
          return backupErrorText(s, e.error);
        }
      });
      if (ok == null || !context.mounted) return;
    } else {
      plain = picked.file;
    }
    final file = plain!;
    final p =
        await _withProgress<ParsedBackup>(context, s, () => backup.read(file));
    parsed = p;
    if (!context.mounted) return;
    final details = [
      if (p.name.isNotEmpty) p.name,
      if (p.dueDate != null)
        s.t('Dự sinh ${fmtDate(p.dueDate!)}', 'Due ${fmtDate(p.dueDate!)}'),
      s.t('${p.photoCount} ảnh', '${p.photoCount} photos'),
    ].join(' · ');
    final sure = await showMamaConfirm(
      context,
      title: s.t('Khôi phục bản sao lưu này?', 'Restore this backup?'),
      message: s.t(
        'Bản sao lưu ngày ${fmtDate(p.createdAt)}. Dữ liệu hiện tại sẽ bị thay thế và không thể hoàn tác.',
        'Backup from ${fmtDate(p.createdAt)}. Current data will be replaced. This cannot be undone.',
      ),
      subject: details,
      art: Clay.safety,
      icon: MamaIcons.history,
      cancel: s.t('Hủy', 'Cancel'),
      confirm: s.t('Khôi phục', 'Restore'),
    );
    if (!sure || !context.mounted) return;
    applied = await _withProgress<bool>(context, s, () => backup.apply(p));
    snack(applied
        ? s.t('Đã khôi phục dữ liệu.', 'Data restored.')
        : backupErrorText(s, BackupError.invalidFile));
  } on BackupException catch (e) {
    snack(backupErrorText(s, e.error));
  } finally {
    if (!applied) await backup.discard(parsed);
    await backup.cleanup([picked?.file, plain]);
  }
}
