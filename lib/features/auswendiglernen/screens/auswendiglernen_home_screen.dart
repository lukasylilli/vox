// FILE: lib/features/auswendiglernen/screens/auswendiglernen_home_screen.dart
// PURPOSE: Auswendiglernen — flat deck list + PRÜFUNGEN section at bottom
//          (Katalog: ../data/auswendig_decks.dart; Antippen ⇒ Startseite des
//          Decks, deck_start_screen.dart)
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/vox_colors.dart';
import '../../../core/services/feature_flags.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/vox_snack_bar.dart';
import '../controllers/auswendiglernen_controller.dart';
import '../data/auswendig_decks.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/widgets/deutsch_text.dart';

// ─── Screen ───────────────────────────────────────────────────────────────────

class AuswendiglernHomeScreen extends ConsumerWidget {
  const AuswendiglernHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final countsAsync = ref.watch(categoryCountsProvider);
    final redewendungenCount =
        countsAsync.valueOrNull?['Redewendungen'] ?? 0;

    String? beschreibung(AuswendigDeck d) => d.beschreibung == null
        ? null
        : AppL10n.t(context, d.beschreibung!);

    void onTap(AuswendigDeck deck) {
      if (FeatureFlags.isComingSoon(deck.flag)) {
        VoxSnackBar.comingSoon(context, deck.titleDe);
        return;
      }
      // Lukas 2026-12-22: jedes Deck öffnet zuerst seine Startseite.
      context.push(AppRoutes.auswendiglernDeckSeite(deck.id));
    }

    // Build list items: learning decks + separator + Prüfungen decks
    final items = <Widget>[
      ...lernDecks.where((d) => FeatureFlags.isVisible(d.flag)).map((d) {
        final desc = d.id == 'redewendungen' && redewendungenCount > 0
            ? Formatters.countLabel(redewendungenCount, AppL10n.t(context, 'card_unit'))
            : beschreibung(d);
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSizes.xs),
          child  : _DeckTile(deck: d, description: desc, onTap: () => onTap(d)),
        );
      }),
      const SizedBox(height: AppSizes.sm),
      _PruefungenDivider(),
      const SizedBox(height: AppSizes.xs),
      ...pruefungsDecks.where((d) => FeatureFlags.isVisible(d.flag)).map((d) => Padding(
            padding: const EdgeInsets.only(bottom: AppSizes.xs),
            child  : _DeckTile(deck: d, description: beschreibung(d), onTap: () => onTap(d)),
          )),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Auswendiglernen')),
      body: ListView(
        padding : const EdgeInsets.fromLTRB(
            AppSizes.md, AppSizes.sm, AppSizes.md, AppSizes.xl),
        children: items,
      ),
    );
  }
}

// ─── Prüfungen divider ────────────────────────────────────────────────────────

class _PruefungenDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Row(
      children: [
        Expanded(child: Divider(color: cs.outlineVariant)),
        const SizedBox(width: 10),
        Row(
          children: [
            Icon(Icons.workspace_premium_rounded,
                size: 14, color: cs.onSurfaceVariant),
            const SizedBox(width: 5),
            Text(
              'PRÜFUNGEN',
              style: tt.labelSmall?.copyWith(
                fontWeight  : FontWeight.w800,
                color       : cs.onSurfaceVariant,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
        const SizedBox(width: 10),
        Expanded(child: Divider(color: cs.outlineVariant)),
      ],
    );
  }
}

// ─── Deck tile ────────────────────────────────────────────────────────────────

class _DeckTile extends StatelessWidget {
  const _DeckTile({
    required this.deck,
    required this.onTap,
    this.description,
  });

  final AuswendigDeck        deck;
  final VoidCallback onTap;
  final String?      description;

  @override
  Widget build(BuildContext context) {
    final scheme  = Theme.of(context).colorScheme;
    final isDark  = Theme.of(context).brightness == Brightness.dark;
    final isSoon  = FeatureFlags.isComingSoon(deck.flag);
    final bgAlpha = isDark ? 0.22 : 0.1;
    final fgAlpha = isSoon ? 0.45 : 1.0;
    final color   = deck.color.withValues(alpha: fgAlpha);

    return Card(
      margin: EdgeInsets.zero,
      child : InkWell(
        onTap       : onTap,
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        child: Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.md, vertical: 10),
          child: Row(
            children: [
              // ── Icon ─────────────────────────────────────────────
              Container(
                width : 42,
                height: 42,
                decoration: BoxDecoration(
                  color       : deck.color.withValues(
                      alpha: isSoon ? 0.08 : bgAlpha),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(deck.icon, color: color, size: 20),
              ),
              const SizedBox(width: AppSizes.sm),
              // ── Title + description ───────────────────────────────
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DeutschText(ganzeZeile: false, // Listentitel neben dem Symbol
                      deck.titleDe,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                            color     : isSoon
                                ? scheme.onSurface.withValues(alpha: 0.45)
                                : null,
                          ),
                    ),
                    Text(
                      AppL10n.t(context, deck.titel),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant
                                .withValues(alpha: isSoon ? 0.45 : 1.0),
                          ),
                    ),
                    if (description != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        description!,
                        style: TextStyle(
                          fontSize: 11,
                          color   : color.withValues(
                              alpha: isSoon ? 0.35 : 0.85),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              // ── Level badges ──────────────────────────────────────
              if (deck.levels.isNotEmpty) ...[
                Wrap(
                  spacing : 3,
                  children: deck.levels
                      .map((l) => _LevelBadge(level: l, faded: isSoon))
                      .toList(),
                ),
                const SizedBox(width: 4),
              ],
              // ── Status icon ───────────────────────────────────────
              isSoon
                  ? Icon(Icons.lock_outline_rounded,
                      size : 16,
                      color: scheme.onSurface.withValues(alpha: 0.3))
                  : Icon(Icons.chevron_right_rounded,
                      size : 20,
                      color: color.withValues(alpha: 0.7)),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Level badge ──────────────────────────────────────────────────────────────

class _LevelBadge extends StatelessWidget {
  const _LevelBadge({required this.level, this.faded = false});
  final String level;
  final bool   faded;

  @override
  Widget build(BuildContext context) {
    final c = VoxColors.cefr(level).withValues(alpha: faded ? 0.35 : 1.0);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
      decoration: BoxDecoration(
        color       : c.withValues(alpha: faded ? 0.06 : 0.12),
        borderRadius: BorderRadius.circular(4),
        border      : Border.all(color: c.withValues(alpha: faded ? 0.2 : 0.4)),
      ),
      child: Text(
        level,
        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: c),
      ),
    );
  }
}
