import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart' show CupertinoPicker;
import 'theme.dart';

/// One keyboard-safe editor surface for the pregnancy tools.
Future<T?> showMamaSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool dismissible = true,
  bool draggable = true,
}) async {
  ModalRoute<T>? route;
  final reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
  final result = await showModalBottomSheet<T>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    constraints: const BoxConstraints(maxWidth: 560),
    barrierColor: MamaPalette.current.ink.withAlpha(0x80),
    sheetAnimationStyle: reduceMotion
        ? AnimationStyle.noAnimation
        : AnimationStyle(
            duration: Duration(milliseconds: 300),
            reverseDuration: Duration(milliseconds: 215)),
    showDragHandle: false,
    isDismissible: dismissible,
    enableDrag: draggable,
    builder: (c) {
      route = ModalRoute.of<T>(c);
      return builder(c);
    },
  );
  // Wait until the closing animation has removed the editors before callers
  // release their TextEditingControllers or present the next sheet.
  await route?.completed;
  return result;
}

/// Shared, responsive sheet layout. When the keyboard reduces usable height,
/// the header scrolls with the form while the primary action stays visible.
class MamaSheet extends StatelessWidget {
  final String title, subtitle, action;
  final Clay art;
  final Widget child;
  final Widget? headerIllustration;
  final VoidCallback? onSubmit;
  final bool busy, secondaryAction;

  /// Animate the painted sheet by resizing its body inside the Material.
  final bool animateContentSize;
  final IconData? actionIcon;
  final bool showActionIcon;
  final VoidCallback? onClose;
  final String? closeTooltip;
  const MamaSheet({
    super.key,
    required this.title,
    required this.subtitle,
    required this.art,
    required this.child,
    required this.action,
    required this.onSubmit,
    this.headerIllustration,
    this.busy = false,
    this.secondaryAction = false,
    this.animateContentSize = false,
    this.actionIcon,
    this.showActionIcon = true,
    this.onClose,
    this.closeTooltip,
  });

  @override
  Widget build(BuildContext context) {
    final local = MaterialLocalizations.of(context);
    return PopScope(
      canPop: !busy,
      child: Padding(
        padding:
            EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: Material(
          key: const ValueKey('mama-sheet-surface'),
          color: cream,
          clipBehavior: Clip.antiAlias,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
            side: BorderSide(color: Colors.white, width: 1.3),
          ),
          child: SafeArea(
            top: false,
            child: LayoutBuilder(builder: (context, constraints) {
              final compact = constraints.maxHeight < 460 ||
                  MediaQuery.textScalerOf(context).scale(16) > 22;
              final header = Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
                child: Container(
                  decoration: claySurface(
                      color: lavender, radius: 23, gradient: heroGradient),
                  padding: EdgeInsets.fromLTRB(
                      12, compact ? 6 : 9, 5, compact ? 6 : 9),
                  child: Row(children: [
                    headerIllustration ??
                        ClayBadge(art, size: compact ? 44 : 64),
                    const SizedBox(width: 10),
                    Expanded(
                        child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title,
                            style: TextStyle(
                                fontSize: compact ? 18 : 21,
                                fontWeight: FontWeight.w900,
                                height: 1.12)),
                        if (subtitle.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(subtitle,
                              style: TextStyle(
                                  color: muted, fontSize: 12, height: 1.3)),
                        ],
                      ],
                    )),
                    IconButton(
                      tooltip: closeTooltip ?? local.closeButtonTooltip,
                      onPressed: busy
                          ? null
                          : (onClose ?? () => Navigator.pop(context)),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white.withValues(alpha: .48),
                        minimumSize: const Size(40, 40),
                      ),
                      icon: Icon(
                          onClose == null ? MamaIcons.close : MamaIcons.back,
                          color: muted,
                          size: 20),
                    ),
                  ]),
                ),
              );
              final body = SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (compact) header,
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
                        child: child,
                      ),
                    ]),
              );
              return ConstrainedBox(
                constraints:
                    BoxConstraints(maxHeight: constraints.maxHeight * .98),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const SizedBox(height: 9),
                  Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                          color: Color.lerp(MamaPalette.current.border, MamaPalette.current.muted, .3)!,
                          borderRadius: BorderRadius.circular(9))),
                  if (!compact) header,
                  Flexible(
                    child: animateContentSize &&
                            !MediaQuery.disableAnimationsOf(context)
                        ? AnimatedSize(
                            // Animate inside the painted Material, not around
                            // a transparent modal wrapper. Header follows the
                            // moving top edge; footer remains bottom-anchored.
                            duration: const Duration(milliseconds: 280),
                            curve: Curves.easeInOutCubic,
                            alignment: Alignment.topCenter,
                            clipBehavior: Clip.hardEdge,
                            child: body,
                          )
                        : body,
                  ),
                  Container(
                    padding: EdgeInsets.fromLTRB(20, 8, 20, compact ? 8 : 14),
                    decoration: BoxDecoration(
                        color: cream,
                        border: Border(top: BorderSide(color: lilacBorder))),
                    child: secondaryAction
                        ? SizedBox(
                            width: double.infinity,
                            child: OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                    minimumSize: const Size(0, 52)),
                                onPressed: busy ? null : onSubmit,
                                child: Text(action)))
                        : PrimaryAction(
                            label: action,
                            icon: showActionIcon
                                ? actionIcon ?? MamaIcons.check
                                : null,
                            busy: busy,
                            onPressed: onSubmit),
                  ),
                ]),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class SheetLabel extends StatelessWidget {
  final String text;
  const SheetLabel(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8, top: 3),
        child: Text(text,
            style: TextStyle(
                fontSize: 13, fontWeight: FontWeight.w800, color: ink)),
      );
}

class SheetChoice extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool selected;
  final VoidCallback onTap;
  const SheetChoice(
      {super.key,
      required this.label,
      this.icon,
      required this.selected,
      required this.onTap});
  @override
  Widget build(BuildContext context) => Semantics(
        selected: selected,
        button: true,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(16),
            child: AnimatedContainer(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 160),
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
              decoration: BoxDecoration(
                gradient: selected
                    ? LinearGradient(
                        colors: [MamaPalette.current.heroTop, MamaPalette.current.heroBottom])
                    : null,
                color: selected ? null : surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                    color: selected ? violet : lilacBorder, width: 1.3),
                boxShadow: const [
                  BoxShadow(
                      color: lightShadow, blurRadius: 5, offset: Offset(0, 2))
                ],
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                if (icon != null) ...[
                  Icon(icon, size: 19, color: selected ? purple : muted),
                  const SizedBox(width: 6),
                ],
                Flexible(
                    child: Text(label,
                        style: TextStyle(
                            color: selected ? purple : ink,
                            fontSize: 13,
                            fontWeight: FontWeight.w700))),
                const SizedBox(width: 5),
                AnimatedOpacity(
                    opacity: selected ? 1 : 0,
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 140),
                    child: Icon(MamaIcons.checkCircle,
                        size: 16, color: purple)),
              ]),
            ),
          ),
        ),
      );
}

class SheetPicker extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final VoidCallback onTap;
  const SheetPicker(
      {super.key,
      required this.label,
      required this.value,
      required this.icon,
      required this.onTap});
  @override
  Widget build(BuildContext context) => SoftCard(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        onTap: onTap,
        child: Row(children: [
          Icon(icon, color: purple, size: 21),
          const SizedBox(width: 9),
          Expanded(
              child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(color: muted, fontSize: 11)),
              const SizedBox(height: 2),
              Text(value,
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, fontSize: 14)),
            ],
          )),
          Icon(MamaIcons.chevronDown, size: 17, color: muted),
        ]),
      );
}

InputDecoration sheetInput(String label, IconData icon,
        {String? hint, String? suffix}) =>
    InputDecoration(
        labelText: label,
        hintText: hint,
        suffixText: suffix,
        prefixIcon: Icon(icon, color: purple, size: 20),
        floatingLabelStyle:
            TextStyle(color: purple, fontWeight: FontWeight.w700),
        fillColor: Colors.white);

/// The same smooth, labelled numeric wheel is used for time and gestational age.
class MamaNumberWheel extends StatelessWidget {
  final FixedExtentScrollController controller;
  final int count, selected;
  final ValueChanged<int> onChanged;
  final String Function(int)? format;
  final String label;
  const MamaNumberWheel(
      {super.key,
      required this.controller,
      required this.count,
      required this.selected,
      required this.onChanged,
      required this.label,
      this.format});

  @override
  Widget build(BuildContext context) => Semantics(
        label: label,
        child: CupertinoPicker.builder(
          scrollController: controller,
          itemExtent: 46,
          diameterRatio: 1.5,
          magnification: 1.08,
          useMagnifier: true,
          selectionOverlay: Container(
            decoration: BoxDecoration(
                color: lavender.withValues(alpha: .3),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Color.lerp(MamaPalette.current.border, MamaPalette.current.primary, .2)!)),
          ),
          onSelectedItemChanged: onChanged,
          childCount: count,
          itemBuilder: (context, i) => Center(
            child: Text(format?.call(i) ?? '$i',
                style: TextStyle(
                    fontFamily:
                        Theme.of(context).textTheme.bodyLarge?.fontFamily,
                    fontSize: 24,
                    color: i == selected ? purple : muted,
                    fontWeight:
                        i == selected ? FontWeight.w900 : FontWeight.w600)),
          ),
        ),
      );
}
