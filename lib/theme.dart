import 'package:flutter/material.dart';
import 'mama_icons.dart';
import 'clay_motion.dart';
import 'app_palette.dart';
export 'app_palette.dart';
export 'mama_icons.dart';

// Shared visual language with the period tracker. Bright colors are reserved
// for illustrations; foreground/CTA purple and pink are intentionally deeper.
Color get cream => MamaPalette.current.cream;
Color get ink => MamaPalette.current.ink;
Color get coral => MamaPalette.current.accent;
Color get pink => MamaPalette.current.accentSoft;
const danger = Color(0xFFB8325A);
const dangerSurface = Color(0xFFFFE5EB);
Color get violet => MamaPalette.current.primaryTop;
Color get purple => MamaPalette.current.primary;
Color get muted => MamaPalette.current.muted;
Color get rose => MamaPalette.current.rose;
Color get lavender => MamaPalette.current.lavender;
Color get mint => MamaPalette.current.mint;
Color get peach => MamaPalette.current.peach;
Color get surface => MamaPalette.current.surface;
const lightShadow = Color(0x135D317C);
Color get lilacBorder => MamaPalette.current.border;

LinearGradient get buttonGradient => LinearGradient(
      colors: [
        MamaPalette.current.primaryTop,
        MamaPalette.current.primaryBottom
      ],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    );
const dangerGradient = LinearGradient(
  colors: [Color(0xFFD54877), Color(0xFFB12D56)],
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
);
LinearGradient get pinkGradient => LinearGradient(
      colors: [
        Color.lerp(
            MamaPalette.current.accentSoft, MamaPalette.current.accent, .35)!,
        MamaPalette.current.accent
      ],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
LinearGradient get heroGradient => LinearGradient(
      colors: [MamaPalette.current.heroTop, MamaPalette.current.heroBottom],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );

/// Sculpted, softly lit surfaces shared across screens. The rim and contact
/// shadow keep adjacent cards distinct without adding visual clutter.
BoxDecoration claySurface({
  Color? color,
  double radius = 20,
  Gradient? gradient,
  bool lifted = true,
}) =>
    _claySurface(color ?? surface, radius, gradient, lifted);

BoxDecoration _claySurface(
        Color color, double radius, Gradient? gradient, bool lifted) =>
    BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      gradient: gradient ??
          LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.lerp(color, Colors.white, .62)!,
              color,
              Color.lerp(color, MamaPalette.current.heroBottom, .12)!,
            ],
            stops: const [0, .54, 1],
          ),
      border: Border.all(color: Colors.white, width: 1.2),
      boxShadow: lifted
          ? const [
              BoxShadow(
                  color: Color(0x1A73439B),
                  blurRadius: 11,
                  offset: Offset(0, 5)),
              BoxShadow(
                  color: Color(0x145D317C),
                  blurRadius: 2,
                  offset: Offset(0, 1)),
            ]
          : null,
    );

/// Soft rounded typeface bundled in assets (works offline).
const appFontFamily = 'MamaRounded';

/// [fontFamily] null falls back to the platform font (Roboto on Android).
ThemeData mamaTheme({String? fontFamily = appFontFamily}) {
  final base = ThemeData(
    useMaterial3: true,
    fontFamily: fontFamily,
    colorScheme: ColorScheme.fromSeed(seedColor: violet, surface: cream),
    scaffoldBackgroundColor: cream,
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(bodyColor: ink, displayColor: ink),
    appBarTheme: AppBarTheme(
      backgroundColor: cream,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      foregroundColor: ink,
      titleTextStyle: base.textTheme.titleLarge?.copyWith(
        color: ink,
        fontSize: 21,
        fontWeight: FontWeight.w800,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: purple,
        foregroundColor: Colors.white,
        minimumSize: const Size(0, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        textStyle: TextStyle(
            fontFamily: fontFamily, fontWeight: FontWeight.w700, fontSize: 16),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: purple,
        side: BorderSide(
            color: Color.lerp(
                MamaPalette.current.border, MamaPalette.current.primary, .25)!),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: cream,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          color: ink,
          fontSize: 22,
          fontWeight: FontWeight.w900),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: ink,
      contentTextStyle: TextStyle(
          fontFamily: fontFamily,
          color: Colors.white,
          fontWeight: FontWeight.w600),
      behavior: SnackBarBehavior.floating,
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      actionTextColor:
          Color.lerp(MamaPalette.current.accentSoft, Colors.white, .45)!,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: cream,
      surfaceTintColor: Colors.transparent,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: lilacBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: violet, width: 1.6),
      ),
      contentPadding: const EdgeInsets.all(16),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: surface,
      indicatorColor: Colors.transparent,
      elevation: 0,
      height: 76,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontFamily: fontFamily,
          color: states.contains(WidgetState.selected) ? coral : muted,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected) ? coral : muted,
        ),
      ),
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.selected) ? violet : Colors.transparent,
      ),
      side: BorderSide(
          color: Color.lerp(
              MamaPalette.current.border, MamaPalette.current.primary, .3)!,
          width: 1.4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
    ),
    chipTheme: base.chipTheme.copyWith(
      showCheckmark: false,
      backgroundColor: surface,
      selectedColor: rose,
      side: BorderSide(color: lilacBorder),
      labelStyle: TextStyle(
          fontFamily: fontFamily, color: ink, fontWeight: FontWeight.w600),
    ),
  );
}

class SoftCard extends StatefulWidget {
  final Widget child;
  final Color? color;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  const SoftCard({
    super.key,
    required this.child,
    this.color,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
  });
  @override
  State<SoftCard> createState() => _SoftCardState();
}

class _SoftCardState extends State<SoftCard> {
  bool _pressed = false;

  void _press(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final card = Container(
      decoration: claySurface(color: widget.color),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: widget.onTap,
          onHighlightChanged: widget.onTap == null ? null : _press,
          borderRadius: BorderRadius.circular(20),
          child: Padding(padding: widget.padding, child: widget.child),
        ),
      ),
    );
    if (widget.onTap == null) return card;
    // Tappable cards sink a little under the finger.
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return AnimatedScale(
      scale: _pressed && !still ? .97 : 1,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      child: card,
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String title;
  final Widget? action;
  final IconData? icon;
  const SectionTitle(this.title, {super.key, this.action, this.icon});
  @override
  Widget build(BuildContext context) => Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 21, color: purple),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                letterSpacing: -.4,
              ),
            ),
          ),
          if (action != null) action!,
        ],
      );
}

/// Original clay artwork with a distinct asset for each feature.
/// Reuse is intentional only when two entry points open the same feature.
enum Clay {
  mother,
  baby,
  kicks,
  timer,
  bag,
  weight,
  calendar,
  diary,
  checklist,
  healthCheck,
  healthReport,
  bloodPressure,
  medicalRecords,
  ultrasound,
  labTest,
  expenses,
  shopping,
  birthPlan,
  dueDate,
  medication,
  note,
  safety,
  knowledge,
  water,
  quickAdd,
  nutrition,
  activity,
  earlyPregnancy,
  sleep,
  symptoms,
  mood,
  photoAlbum,
  photoCamera,
  babyBooties,
  pregnancyTest,
  vaccine,
  glucoseMeter,
  vitamins,
  foodSafety,
  coffee,
  noAlcohol,
  noSmoking,
  nausea,
  heartburn,
  digestive,
  backPain,
  pelvic,
  swollenFoot,
  headache,
  skinItch,
  bleeding,
  support,
  travel,
  urineSample,
  preterm,
  waterBreak,
  induction,
  cesarean,
  breastfeeding,
  skinContact,
  crib,
  postpartumMood,
  diaper,
  babyScale,
  feedingBottle,
}

extension ClayAsset on Clay {
  /// The clay art recoloured for the active theme (see design/theme_art).
  String get assetPath => MamaPalette.current.motif == PaletteMotif.none
      ? 'assets/images/icons/${name}.webp'
      : 'assets/images/themes/${MamaPalette.current.id}/icons/${name}.webp';
}

class ClayArt extends StatelessWidget {
  final Clay art;
  final double size;
  final String? semanticLabel;
  const ClayArt(this.art, {super.key, this.size = 80, this.semanticLabel});
  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: semanticLabel != null,
      label: semanticLabel,
      child: ExcludeSemantics(
        child: SizedBox.square(
          dimension: size,
          child: Image.asset(
            art.assetPath,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.high,
          ),
        ),
      ),
    );
  }
}

/// A small, raised plinth for a clay illustration.
class ClayBadge extends StatelessWidget {
  final Clay art;
  final Color? tint;
  final double size;
  const ClayBadge(this.art, {super.key, this.tint, this.size = 58});
  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: claySurface(color: tint ?? lavender, radius: size * .30),
        child: Center(child: ClayArt(art, size: size * .93)),
      );
}

/// A lit circular stage, rather than a plain image pasted onto a flat card.
class ClaySpotlight extends StatelessWidget {
  final Clay art;
  final double size;
  final String? semanticLabel;

  /// Plays the illustration's gentle ambient motion (see ClayMotion).
  final bool animate;
  const ClaySpotlight(this.art,
      {super.key,
      required this.size,
      this.semanticLabel,
      this.animate = false});
  @override
  Widget build(BuildContext context) => SizedBox.square(
        dimension: size,
        child: Stack(alignment: Alignment.center, children: [
          Container(
            width: size * .93,
            height: size * .93,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                center: const Alignment(-.35, -.5),
                radius: .85,
                colors: [
                  Colors.white,
                  Color.lerp(MamaPalette.current.lavender, Colors.white, .4)!,
                  lavender.withAlpha(60)
                ],
              ),
              border:
                  Border.all(color: Colors.white.withAlpha(220), width: 1.5),
            ),
          ),
          Positioned(
              bottom: size * .07,
              child: Container(
                width: size * .58,
                height: size * .08,
                decoration: BoxDecoration(
                  color: MamaPalette.current.primary.withAlpha(0x19),
                  borderRadius: BorderRadius.circular(50),
                  boxShadow: [
                    BoxShadow(
                        color: MamaPalette.current.primary.withAlpha(0x26),
                        blurRadius: 9)
                  ],
                ),
              )),
          animate
              ? ClayMotion(art, size: size, semanticLabel: semanticLabel)
              : ClayArt(art, size: size, semanticLabel: semanticLabel),
        ]),
      );
}

class ClayProgressBar extends StatelessWidget {
  final double value;
  final String label;
  const ClayProgressBar({super.key, required this.value, required this.label});
  @override
  Widget build(BuildContext context) {
    final fraction = value.clamp(0.0, 1.0).toDouble();
    return Semantics(
      label: label,
      value: '${(fraction * 100).round()}%',
      child: Container(
        height: 10,
        decoration: BoxDecoration(
            color: const Color(0x88FFFFFF),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white)),
        child: LayoutBuilder(
            builder: (context, constraints) => Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Container(
                    width: constraints.maxWidth * fraction,
                    decoration: BoxDecoration(
                      gradient: buttonGradient,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                            color: MamaPalette.current.primary.withAlpha(0x33),
                            blurRadius: 3)
                      ],
                    ),
                  ),
                )),
      ),
    );
  }
}

/// Retains the custom family glyphs; only the active destination gets depth.
class MamaNavGlyph extends StatelessWidget {
  final IconData glyph;
  const MamaNavGlyph(this.glyph, {super.key});
  @override
  Widget build(BuildContext context) => Container(
        width: 50,
        height: 30,
        decoration: BoxDecoration(
          gradient: buttonGradient,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
              color:
                  Color.lerp(MamaPalette.current.primary, Colors.white, .45)!),
          boxShadow: [
            BoxShadow(
                color: MamaPalette.current.primary.withAlpha(0x33),
                blurRadius: 5,
                offset: Offset(0, 2)),
          ],
        ),
        child: Icon(glyph, color: Colors.white, size: 22),
      );
}

Clay? clayForIcon(IconData icon) =>
    _clayByCode[icon.codePoint];

// Keyed by codepoint so every theme's icon set maps to the same art.
final Map<int, Clay?> _clayByCode = {
  MamaIcons.footprints.codePoint: Clay.kicks,
  MamaIcons.heart.codePoint: Clay.kicks,
  MamaIcons.baby.codePoint: Clay.baby,
  MamaIcons.health.codePoint: Clay.healthCheck,
  MamaIcons.timer.codePoint: Clay.timer,
  MamaIcons.bag.codePoint: Clay.bag,
  MamaIcons.shopping.codePoint: Clay.shopping,
  MamaIcons.weight.codePoint: Clay.weight,
  MamaIcons.pulse.codePoint: Clay.bloodPressure,
  MamaIcons.calendar.codePoint: Clay.calendar,
  MamaIcons.calendarCheck.codePoint: Clay.calendar,
  MamaIcons.calendarNote.codePoint: Clay.calendar,
  MamaIcons.calendarEdit.codePoint: Clay.calendar,
  MamaIcons.diary.codePoint: Clay.diary,
  MamaIcons.note.codePoint: Clay.note,
  MamaIcons.medication.codePoint: Clay.medication,
  MamaIcons.labTest.codePoint: Clay.labTest,
  MamaIcons.medicalRecords.codePoint: Clay.medicalRecords,
  MamaIcons.ultrasound.codePoint: Clay.ultrasound,
  MamaIcons.expenses.codePoint: Clay.expenses,
  MamaIcons.report.codePoint: Clay.healthReport,
  MamaIcons.checklist.codePoint: Clay.checklist,
  MamaIcons.birthPlan.codePoint: Clay.birthPlan,
  MamaIcons.shield.codePoint: Clay.safety,
  MamaIcons.water.codePoint: Clay.water,
  MamaIcons.profile.codePoint: Clay.mother,
  MamaIcons.profileSelected.codePoint: Clay.mother,
  MamaIcons.mood.codePoint: Clay.mood,
};

class IconTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;
  const IconTile(this.icon, this.color, {super.key, this.size = 48});
  @override
  Widget build(BuildContext context) {
    final art = clayForIcon(icon);
    if (art != null) return ClayBadge(art, tint: color, size: size);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.white.withOpacity(.75), color],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(size * .30),
      ),
      child: Icon(icon, color: purple, size: size * .48),
    );
  }
}

/// A real Material button with gradient ink, semantic label and disabled state.
class PrimaryAction extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool destructive, busy;
  const PrimaryAction({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.destructive = false,
    this.busy = false,
  });
  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !busy;
    final shape = BorderRadius.circular(24);
    return Semantics(
      button: true,
      enabled: enabled,
      child: Material(
        color: Colors.transparent,
        borderRadius: shape,
        child: Ink(
          decoration: BoxDecoration(
            gradient: enabled
                ? (destructive ? dangerGradient : buttonGradient)
                : null,
            color: enabled
                ? null
                : Color.lerp(MamaPalette.current.border,
                    MamaPalette.current.muted, .15)!,
            borderRadius: shape,
            border:
                enabled ? Border.all(color: Colors.white.withAlpha(60)) : null,
            boxShadow: enabled
                ? [
                    BoxShadow(
                      color: MamaPalette.current.primary.withAlpha(0x33),
                      blurRadius: 9,
                      offset: Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: InkWell(
            onTap: enabled ? onPressed : null,
            borderRadius: shape,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (busy) ...[
                    SizedBox.square(
                        dimension: 19,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: purple)),
                    const SizedBox(width: 8),
                  ] else if (icon != null) ...[
                    Icon(icon, color: enabled ? Colors.white : muted, size: 21),
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: enabled ? Colors.white : muted,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Use the same icon language on detail pages, retaining the platform's
// localized back/close tooltip and Navigator.maybePop behavior.
class MamaAppBar extends AppBar {
  MamaAppBar({super.key, super.title, super.actions})
      : super(leading: const _MamaBackButton());
}

class _MamaBackButton extends StatelessWidget {
  const _MamaBackButton();
  @override
  Widget build(BuildContext context) {
    final route = ModalRoute.of(context);
    if (route?.impliesAppBarDismissal != true) return const SizedBox.shrink();
    final fullscreen = route is PageRoute && route.fullscreenDialog;
    return IconButton(
      tooltip: fullscreen
          ? MaterialLocalizations.of(context).closeButtonTooltip
          : MaterialLocalizations.of(context).backButtonTooltip,
      icon: Icon(fullscreen ? MamaIcons.close : MamaIcons.back),
      onPressed: () => Navigator.maybePop(context),
    );
  }
}

/// Very faint repeating pattern of the active palette, behind the main tabs.
class PaletteMotifBackground extends StatelessWidget {
  final Widget child;
  const PaletteMotifBackground({super.key, required this.child});
  @override
  Widget build(BuildContext context) {
    final p = MamaPalette.current;
    if (p.motif == PaletteMotif.none) return child;
    return CustomPaint(
      painter: _MotifPainter(p.motif, p.motifColor),
      child: child,
    );
  }
}

class _MotifPainter extends CustomPainter {
  final PaletteMotif motif;
  final Color color;
  const _MotifPainter(this.motif, this.color);
  @override
  void paint(Canvas canvas, Size size) {
    final fill = Paint()..color = color;
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    const step = 96.0;
    var row = 0;
    for (double y = -20; y < size.height + step; y += step * .8, row++) {
      var col = 0;
      for (double x = (row.isOdd ? step / 2 : 0) - 20;
          x < size.width + step;
          x += step, col++) {
        canvas.save();
        canvas.translate(x, y);
        canvas.rotate(((row * 7 + col * 3) % 5 - 2) * .22);
        switch (motif) {
          case PaletteMotif.leaves:
            final leaf = Path()
              ..moveTo(0, -16)
              ..quadraticBezierTo(12, 0, 0, 16)
              ..quadraticBezierTo(-12, 0, 0, -16);
            canvas.drawPath(leaf, fill);
            canvas.drawLine(const Offset(0, -10), const Offset(0, 22), stroke);
          case PaletteMotif.waves:
            final w = Path()..moveTo(-30, 0);
            for (var i = 0; i < 3; i++) {
              w.quadraticBezierTo(-20 + i * 20, -9, -10 + i * 20, 0);
              w.quadraticBezierTo(i * 20.0, 9, 10 + i * 20, 0);
            }
            canvas.drawPath(w, stroke);
          case PaletteMotif.arches:
            for (final r in [18.0, 10.0]) {
              canvas.drawArc(Rect.fromCircle(center: Offset.zero, radius: r),
                  3.14159, 3.14159, false, stroke);
            }
          case PaletteMotif.dots:
            canvas.drawCircle(Offset.zero, 4, fill);
          case PaletteMotif.none:
            break;
        }
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(covariant _MotifPainter old) =>
      old.motif != motif || old.color != color;
}

/// Rebuilds the whole subtree when the palette changes, so widgets that read
/// colour getters pick up the new theme without losing their state.
class PaletteScope extends StatefulWidget {
  final Widget child;
  const PaletteScope({super.key, required this.child});
  @override
  State<PaletteScope> createState() => _PaletteScopeState();
}

class _PaletteScopeState extends State<PaletteScope> {
  String id = MamaPalette.current.id;
  @override
  void didUpdateWidget(covariant PaletteScope oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (id == MamaPalette.current.id) return;
    id = MamaPalette.current.id;
    void mark(Element e) {
      e.markNeedsBuild();
      e.visitChildren(mark);
    }

    (context as Element).visitChildren(mark);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
