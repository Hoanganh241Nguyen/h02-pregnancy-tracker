import 'package:flutter/painting.dart';
import 'mama_icons.dart';

/// Background pattern drawn very faintly behind the main tabs.
enum PaletteMotif { none, leaves, arches, waves, dots }

/// One complete colour theme. Every token keeps WCAG AA contrast:
/// ink on cream >= 7:1, muted on cream and on the main card wash >= 4.5:1,
/// white on primary and on the button gradient >= 4.5:1.
class MamaPalette {
  final String id, nameVi, nameEn;
  final PaletteMotif motif;
  final Color cream, surface, ink, muted, primary, primaryTop, primaryBottom;
  final Color accent, accentSoft, rose, lavender, mint, peach, border;
  final Color heroTop, heroBottom, motifColor;
  const MamaPalette({
    required this.id,
    required this.nameVi,
    required this.nameEn,
    required this.motif,
    required this.cream,
    required this.surface,
    required this.ink,
    required this.muted,
    required this.primary,
    required this.primaryTop,
    required this.primaryBottom,
    required this.accent,
    required this.accentSoft,
    required this.rose,
    required this.lavender,
    required this.mint,
    required this.peach,
    required this.border,
    required this.heroTop,
    required this.heroBottom,
    required this.motifColor,
  });

  static const lavenderDream = MamaPalette(
    id: 'lavender',
    nameVi: 'Oải Hương',
    nameEn: 'Lavender',
    motif: PaletteMotif.none,
    cream: Color(0xFFFCF5FF),
    surface: Color(0xFFFFFCFF),
    ink: Color(0xFF3D174D),
    muted: Color(0xFF6F5C78),
    primary: Color(0xFF7938BB),
    primaryTop: Color(0xFF9150D6),
    primaryBottom: Color(0xFF7338B9),
    accent: Color(0xFFB82E68),
    accentSoft: Color(0xFFF66BA7),
    rose: Color(0xFFFCE2EF),
    lavender: Color(0xFFEBDDFB),
    mint: Color(0xFFE5F4E8),
    peach: Color(0xFFFFE9DF),
    border: Color(0xFFF2E8F7),
    heroTop: Color(0xFFFFF6FB),
    heroBottom: Color(0xFFEDDDFB),
    motifColor: Color(0x00000000),
  );

  static const forest = MamaPalette(
    id: 'forest',
    nameVi: 'Rừng An Yên',
    nameEn: 'Moss & Linen',
    motif: PaletteMotif.leaves,
    cream: Color(0xFFF4F6EE),
    surface: Color(0xFFFCFDF8),
    ink: Color(0xFF283A2D),
    muted: Color(0xFF58654F),
    primary: Color(0xFF49613E),
    primaryTop: Color(0xFF586D4C),
    primaryBottom: Color(0xFF3B5133),
    accent: Color(0xFF725B31),
    accentSoft: Color(0xFFA9B98F),
    rose: Color(0xFFEEE9D8),
    lavender: Color(0xFFDFE9D8),
    mint: Color(0xFFD6E5DC),
    peach: Color(0xFFE9EBD7),
    border: Color(0xFFDCE3D3),
    heroTop: Color(0xFFE4EDD9),
    heroBottom: Color(0xFFD3E3CB),
    motifColor: Color(0xFFE2E6DA),
  );

  static const terracotta = MamaPalette(
    id: 'terracotta',
    nameVi: 'Nắng Đất Nung',
    nameEn: 'Maison Terra',
    motif: PaletteMotif.arches,
    cream: Color(0xFFFCF3EA),
    surface: Color(0xFFFFFBF6),
    ink: Color(0xFF4B2E24),
    muted: Color(0xFF74564B),
    primary: Color(0xFFA04E36),
    primaryTop: Color(0xFFAD583D),
    primaryBottom: Color(0xFF8E402D),
    accent: Color(0xFF8F4E31),
    accentSoft: Color(0xFFE3A587),
    rose: Color(0xFFF3DFC8),
    lavender: Color(0xFFF0DDCF),
    mint: Color(0xFFEDE5D6),
    peach: Color(0xFFF7E5D4),
    border: Color(0xFFEEDDD0),
    heroTop: Color(0xFFF8E5D3),
    heroBottom: Color(0xFFF7E4D5),
    motifColor: Color(0xFFEFE2D6),
  );

  static const tide = MamaPalette(
    id: 'tide',
    nameVi: 'Biển Êm Đềm',
    nameEn: 'Nordic Tide',
    motif: PaletteMotif.waves,
    cream: Color(0xFFF1F6F8),
    surface: Color(0xFFFCFEFD),
    ink: Color(0xFF243C47),
    muted: Color(0xFF51656F),
    primary: Color(0xFF3C6376),
    primaryTop: Color(0xFF497287),
    primaryBottom: Color(0xFF32566C),
    accent: Color(0xFF3D6763),
    accentSoft: Color(0xFF8DB8C9),
    rose: Color(0xFFE1EBEB),
    lavender: Color(0xFFDCE8EF),
    mint: Color(0xFFDCEAE4),
    peach: Color(0xFFE8E7DE),
    border: Color(0xFFD9E4E8),
    heroTop: Color(0xFFE5F0F5),
    heroBottom: Color(0xFFD0E2EB),
    motifColor: Color(0xFFDDE6EA),
  );

  static const washi = MamaPalette(
    id: 'washi',
    nameVi: 'Nắng Màu Kem',
    nameEn: 'Hinoki Paper',
    motif: PaletteMotif.dots,
    cream: Color(0xFFF9F5EB),
    surface: Color(0xFFFFFDF7),
    ink: Color(0xFF38342C),
    muted: Color(0xFF675D4C),
    primary: Color(0xFF79603D),
    primaryTop: Color(0xFF866A46),
    primaryBottom: Color(0xFF695132),
    accent: Color(0xFF6E6235),
    accentSoft: Color(0xFFD9C08E),
    rose: Color(0xFFEFE7D5),
    lavender: Color(0xFFEDE4D2),
    mint: Color(0xFFE8E9D9),
    peach: Color(0xFFF3E9D2),
    border: Color(0xFFE8DFCE),
    heroTop: Color(0xFFF5EFDE),
    heroBottom: Color(0xFFEEE3CB),
    motifColor: Color(0xFFE6E0D2),
  );

  static const all = [lavenderDream, forest, terracotta, tide, washi];

  static MamaPalette byId(Object? id) =>
      all.firstWhere((p) => p.id == id, orElse: () => lavenderDream);

  /// The palette every screen reads. Changed only through MamaState.
  static MamaPalette get current => _current;
  static set current(MamaPalette value) {
    _current = value;
    MamaIconStyle.current = value.id;
  }

  static MamaPalette _current = lavenderDream;
}
