import 'package:flutter/material.dart';
import 'sheets.dart';
import 'theme.dart';

/// A reusable confirmation dialog. Dismissing or tapping the barrier never
/// approves an operation; the positive result must come from the action.
Future<bool> showMamaConfirm(
  BuildContext context, {
  required String title,
  required String message,
  required String cancel,
  required String confirm,
  required Clay art,
  String? subject,
  bool destructive = true,
  IconData? icon,
}) async {
  FocusManager.instance.primaryFocus?.unfocus();
  final reduced = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
  ModalRoute<bool>? route;
  final result = await showGeneralDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: const Color(0x80361A4E),
    transitionDuration:
        reduced ? Duration.zero : const Duration(milliseconds: 240),
    pageBuilder: (c, _, __) {
      route = ModalRoute.of<bool>(c);
      return SafeArea(
          child: MamaConfirmDialog(
        title: title,
        message: message,
        cancel: cancel,
        confirm: confirm,
        art: art,
        subject: subject,
        destructive: destructive,
        icon: icon ?? (destructive ? MamaIcons.delete : MamaIcons.check),
      ));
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

class MamaConfirmDialog extends StatelessWidget {
  final String title, message, cancel, confirm;
  final String? subject;
  final Clay art;
  final bool destructive;
  final IconData icon;
  const MamaConfirmDialog(
      {super.key,
      required this.title,
      required this.message,
      required this.cancel,
      required this.confirm,
      required this.art,
      this.subject,
      this.destructive = true,
      required this.icon});

  @override
  Widget build(BuildContext context) {
    final accent = destructive ? danger : purple;
    final tint = destructive ? dangerSurface : lavender;
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
      elevation: 0,
      backgroundColor: Colors.transparent,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
                colors: [Color(0xFFFFFCFF), Color(0xFFF7EDFE)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: Colors.white, width: 1.5),
            boxShadow: const [
              BoxShadow(
                  color: Color(0x33502568),
                  blurRadius: 28,
                  offset: Offset(0, 12))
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
                                ClayArt(art, size: 77),
                                Positioned(
                                    right: -3,
                                    bottom: -2,
                                    child: Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                          color: tint,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                              color: Colors.white, width: 2)),
                                      child:
                                          Icon(icon, size: 21, color: accent),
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
                        if (subject != null && subject!.trim().isNotEmpty) ...[
                          const SizedBox(height: 13),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 13, vertical: 11),
                            decoration: BoxDecoration(
                                color: tint,
                                borderRadius: BorderRadius.circular(14)),
                            child: Row(children: [
                              Icon(
                                  destructive
                                      ? MamaIcons.info
                                      : MamaIcons.calendar,
                                  color: accent,
                                  size: 20),
                              const SizedBox(width: 9),
                              Expanded(
                                  child: Text(subject!,
                                      maxLines: 3,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                          color: accent,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700))),
                            ]),
                          ),
                        ]
                      ]),
                ),
              ),
              const SizedBox(height: 20),
              LayoutBuilder(builder: (context, c) {
                final stack = c.maxWidth < 255 ||
                    MediaQuery.textScalerOf(context).scale(16) > 21;
                final no = OutlinedButton(
                  key: const ValueKey('mama-confirm-cancel'),
                  style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 52),
                      padding: const EdgeInsets.symmetric(
                          vertical: 13, horizontal: 10),
                      backgroundColor: Colors.white.withValues(alpha: .7)),
                  onPressed: () => Navigator.pop(context, false),
                  child: Text(cancel, textAlign: TextAlign.center),
                );
                final yes = PrimaryAction(
                  key: const ValueKey('mama-confirm-approve'),
                  label: confirm,
                  icon: icon,
                  destructive: destructive,
                  onPressed: () => Navigator.pop(context, true),
                );
                return stack
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [no, const SizedBox(height: 9), yes])
                    : Row(children: [
                        Expanded(child: no),
                        const SizedBox(width: 9),
                        Expanded(flex: 2, child: yes)
                      ]);
              }),
            ]),
          ),
        ),
      ),
    );
  }
}

class MamaAction<T> {
  final T value;
  final String label;
  final String? detail;
  final IconData icon;
  final bool destructive;
  const MamaAction(this.value, this.label, this.icon,
      {this.detail, this.destructive = false});
}

/// A contextual action sheet: close the first route before the caller opens
/// an editor or a delete confirmation to avoid overlapping transitions.
Future<T?> showMamaActions<T>(
  BuildContext context, {
  required String title,
  required String subject,
  required String close,
  required Clay art,
  required List<MamaAction<T>> actions,
}) =>
    showMamaSheet<T>(context,
        builder: (c) => MamaSheet(
              title: title,
              subtitle: subject,
              art: art,
              action: close,
              secondaryAction: true,
              showActionIcon: false,
              onSubmit: () => Navigator.pop(c),
              child: Column(children: [
                for (final action in actions)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _OptionRow(
                      label: action.label,
                      detail: action.detail,
                      icon: action.icon,
                      destructive: action.destructive,
                      onTap: () => Navigator.pop(c, action.value),
                    ),
                  ),
              ]),
            ));

class MamaMoreButton<T> extends StatelessWidget {
  final String title, subject, close;
  final Clay art;
  final List<MamaAction<T>> actions;
  final ValueChanged<T> onSelected;
  const MamaMoreButton(
      {super.key,
      required this.title,
      required this.subject,
      required this.close,
      required this.art,
      required this.actions,
      required this.onSelected});
  @override
  Widget build(BuildContext context) => IconButton(
        tooltip: title,
        onPressed: () async {
          final chosen = await showMamaActions<T>(context,
              title: title,
              subject: subject,
              close: close,
              art: art,
              actions: actions);
          if (chosen != null && context.mounted) onSelected(chosen);
        },
        icon: Icon(MamaIcons.more, color: purple),
      );
}

class MamaOption<T> {
  final T value;
  final String label;
  final String? detail;
  final IconData? icon;
  const MamaOption(this.value, this.label, {this.detail, this.icon});
}

/// Shared selection sheet. Changes remain local until explicitly applied.
Future<T?> showMamaOptions<T>(
  BuildContext context, {
  required String title,
  required String subtitle,
  required String apply,
  required Clay art,
  required T initial,
  required List<MamaOption<T>> options,
}) {
  FocusManager.instance.primaryFocus?.unfocus();
  T selected = initial;
  return showMamaSheet<T>(context,
      builder: (c) => StatefulBuilder(
          builder: (c, set) => MamaSheet(
                title: title,
                subtitle: subtitle,
                art: art,
                action: apply,
                onSubmit: () => Navigator.pop(c, selected),
                child: Column(children: [
                  for (final option in options)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _OptionRow(
                          label: option.label,
                          detail: option.detail,
                          icon: option.icon,
                          selected: selected == option.value,
                          onTap: () => set(() => selected = option.value)),
                    ),
                ]),
              )));
}

class _OptionRow extends StatelessWidget {
  final String label;
  final String? detail;
  final IconData? icon;
  final bool destructive;
  final bool? selected;
  final VoidCallback onTap;
  const _OptionRow(
      {required this.label,
      this.detail,
      this.icon,
      this.destructive = false,
      this.selected,
      required this.onTap});
  @override
  Widget build(BuildContext context) {
    final active = selected == true;
    final accent = destructive
        ? danger
        : active
            ? purple
            : ink;
    final fill = destructive
        ? dangerSurface
        : active
            ? rose
            : surface;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: AnimatedContainer(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 160),
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
            decoration: BoxDecoration(
                color: fill,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                    color: active ? violet.withValues(alpha: .6) : Colors.white,
                    width: 1.2),
                boxShadow: const [
                  BoxShadow(
                      color: lightShadow, blurRadius: 8, offset: Offset(0, 3))
                ]),
            child: Row(children: [
              if (icon != null) ...[
                Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                        color: destructive
                            ? Colors.white.withValues(alpha: .7)
                            : lavender,
                        borderRadius: BorderRadius.circular(14)),
                    child: Icon(icon,
                        size: 22, color: destructive ? danger : purple)),
                const SizedBox(width: 12),
              ],
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(label,
                        style: TextStyle(
                            fontSize: 15,
                            color: accent,
                            fontWeight: FontWeight.w800)),
                    if (detail != null && detail!.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(detail!,
                          style: TextStyle(
                              fontSize: 12, color: muted, height: 1.3)),
                    ],
                  ])),
              const SizedBox(width: 8),
              Icon(
                  selected == null
                      ? MamaIcons.chevronRight
                      : active
                          ? MamaIcons.checkCircle
                          : MamaIcons.emptyCircle,
                  color: destructive
                      ? danger
                      : active
                          ? purple
                          : muted,
                  size: 20),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Compact dropdown trigger, without a framework-default popup.
class MamaSelectTrigger extends StatelessWidget {
  final String label, value;
  final VoidCallback onTap;
  const MamaSelectTrigger(
      {super.key,
      required this.label,
      required this.value,
      required this.onTap});
  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: '$label: $value',
        child: Material(
          color: surface,
          borderRadius: BorderRadius.circular(15),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(15),
            child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Text(value,
                      style: TextStyle(
                          fontWeight: FontWeight.w800, color: purple)),
                  const SizedBox(width: 5),
                  Icon(MamaIcons.chevronDown, size: 18, color: purple),
                ])),
          ),
        ),
      );
}
