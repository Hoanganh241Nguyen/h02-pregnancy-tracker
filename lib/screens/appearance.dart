import 'package:flutter/material.dart';
import '../state.dart';
import '../theme.dart';

/// Lets mom pick one of the colour themes. Every theme is previewed in its
/// own colours, whatever theme is active.
class AppearanceScreen extends StatelessWidget {
  final MamaState state;
  const AppearanceScreen({super.key, required this.state});

  String _mood(MamaState s, MamaPalette p) => switch (p.id) {
        'forest' => s.t('Xanh lá dịu, vải lanh, lá non',
            'Soft greens, linen and young leaves'),
        'terracotta' => s.t('Đất nung ấm, nắng chiều, mái vòm',
            'Warm terracotta, late sun and arches'),
        'tide' => s.t('Xanh biển êm, thủy tinh biển, sóng nhẹ',
            'Calm sea blues, sea glass and gentle waves'),
        'washi' => s.t('Giấy kem, gỗ mộc, chấm nhỏ',
            'Cream paper, natural wood and tiny dots'),
        _ => s.t('Tím oải hương và hồng phấn', 'Lavender and powder pink'),
      };

  @override
  Widget build(BuildContext context) {
    final s = state;
    return AnimatedBuilder(
      animation: s,
      builder: (context, _) => Scaffold(
        appBar: MamaAppBar(title: Text(s.t('Giao diện', 'Appearance'))),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
            children: [
              Text(
                s.t('Chọn bộ màu mẹ thấy dễ chịu nhất. Có thể đổi lại bất cứ lúc nào.',
                    'Pick the colours that feel calmest to you. You can change them any time.'),
                style: TextStyle(color: muted, fontSize: 13, height: 1.4),
              ),
              const SizedBox(height: 14),
              for (final p in MamaPalette.all)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _PaletteCard(
                    palette: p,
                    title: s.english ? p.nameEn : p.nameVi,
                    mood: _mood(s, p),
                    selected: s.palette.id == p.id,
                    selectedLabel: s.t('Đang dùng', 'In use'),
                    onTap: () => s.setPalette(p),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PaletteCard extends StatelessWidget {
  final MamaPalette palette;
  final String title, mood, selectedLabel;
  final bool selected;
  final VoidCallback onTap;
  const _PaletteCard({
    required this.palette,
    required this.title,
    required this.mood,
    required this.selected,
    required this.selectedLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    Widget dot(Color c) => Container(
          width: 22,
          height: 22,
          margin: const EdgeInsets.only(right: 6),
          decoration: BoxDecoration(
            color: c,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
          ),
        );
    return Semantics(
      button: true,
      selected: selected,
      label: title,
      child: GestureDetector(
        key: ValueKey('palette-${p.id}'),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            color: p.cream,
            border: Border.all(
              color: selected ? p.primary : p.border,
              width: selected ? 2.4 : 1.2,
            ),
            boxShadow: const [
              BoxShadow(
                  color: lightShadow, blurRadius: 14, offset: Offset(0, 5)),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                height: 92,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [p.heroTop, p.heroBottom],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(16, 14, 14, 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title,
                              style: TextStyle(
                                  color: p.ink,
                                  fontSize: 19,
                                  fontWeight: FontWeight.w900)),
                          const SizedBox(height: 3),
                          Text(mood,
                              maxLines: 2,
                              style: TextStyle(
                                  color: p.muted, fontSize: 12, height: 1.3)),
                        ],
                      ),
                    ),
                    if (selected)
                      Container(
                        key: ValueKey('palette-selected-${p.id}'),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: p.primary,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(MamaIcons.check,
                                size: 13, color: Colors.white),
                            const SizedBox(width: 4),
                            Text(selectedLabel,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800)),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 14, 14),
                child: Row(
                  children: [
                    dot(p.primary),
                    dot(p.accent),
                    dot(p.lavender),
                    dot(p.mint),
                    dot(p.peach),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [p.primaryTop, p.primaryBottom],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Icon(MamaIcons.add,
                          size: 16, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
