// FILE: lib/features/grammatik/screens/grammar_topic_screen.dart
// PURPOSE: EIN generischer Screen für alle eigenständigen Grammatik-Themen
//          (Passiv, zu/dass, Tempusformen, Kasus, Modalverben, ...).
//          Level-Sektionen (VoxBadge.level) aufklappbar; darüber, falls das
//          JSON `spezial_lektionen` hat, «آموزش ویژه» (SpezialLektion —
//          Deck ⑦ Modalverben, Lukas 2026-12-14). Hat das JSON
//          `uebungen_lektionen`, führt ganz oben je eine Karte zu den
//          Übungen dieser Grammatik-Lektionen (Lukas 2026-12-15: Übungen aus seinem
//          PDF; eine Seite, zwei Orte); `uebungen_thema` ebenso zu den
//          Übungen eines Decks (NVV, Lukas 2026-12-22) — beide nicht, wenn
//          die Seite von der Deck-Startseite kommt (2026-12-24). Sprache (FA/EN)
//          folgt der App-Sprache aus den Einstellungen.
//          route: /grammatik/thema/:topicId — Themen in grammar_topic.dart.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/widgets/vox_badge.dart';
import '../../../core/widgets/vox_empty_state.dart';
import '../../../core/widgets/vox_error_widget.dart';
import '../../../core/widgets/vox_loading_widget.dart';
import '../../pruefungen/widgets/uebungen_link.dart';
import '../models/grammar_topic.dart';
import '../widgets/spezial_lektion.dart';
import '../../../core/widgets/deutsch_text.dart';

final grammarTopicProvider =
    FutureProvider.family<List<GrammarTopicSection>, String>((ref, asset) async {
  final raw  = await rootBundle.loadString(asset);
  final json = jsonDecode(raw) as Map<String, dynamic>;
  return (json['sections'] as List)
      .cast<Map<String, dynamic>>()
      .map(GrammarTopicSection.fromJson)
      .toList();
});

/// Grammatik-Lektionen mit den Übungen dieses Themas
/// (`uebungen_lektionen`: [{lektion, titel_fa, titel_en}]).
final grammarTopicUebungProvider =
    FutureProvider.family<List<Map<String, dynamic>>, String>(
        (ref, asset) async {
  final raw = await rootBundle.loadString(asset);
  return [
    for (final e in ((jsonDecode(raw) as Map<String, dynamic>)
            ['uebungen_lektionen'] as List?) ??
        const [])
      if (e is Map<String, dynamic> && e['lektion'] is String) e,
  ];
});

/// Übungen eines Auswendiglernen-Decks zu diesem Thema
/// (`uebungen_thema`: {thema, titel_fa, titel_en}) — Prüfungen::Übungen mit
/// dem Themenfilter des Decks. null ⇒ keine Karte.
final grammarTopicDeckUebungProvider =
    FutureProvider.family<Map<String, dynamic>?, String>((ref, asset) async {
  final raw = await rootBundle.loadString(asset);
  final u = (jsonDecode(raw) as Map<String, dynamic>)['uebungen_thema'];
  return u is Map<String, dynamic> && u['thema'] is String ? u : null;
});

/// «آموزش ویژه» eines Themas (`spezial_lektionen` im selben JSON).
final grammarTopicSpezialProvider =
    FutureProvider.family<List<Map<String, dynamic>>, String>(
        (ref, asset) async {
  final raw = await rootBundle.loadString(asset);
  return spezialLektionenLesen(jsonDecode(raw) as Map<String, dynamic>);
});

class GrammarTopicScreen extends ConsumerWidget {
  const GrammarTopicScreen({super.key, required this.topicId});

  final String topicId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final meta = grammarTopics[topicId];
    if (meta == null) {
      return Scaffold(
        appBar: AppBar(),
        body  : const VoxEmptyState.noData(),
      );
    }

    final sectionsAsync = ref.watch(grammarTopicProvider(meta.assetPath));
    // Vom Deck aus steht der Übungs-Knopf schon eine Seite davor.
    final vomDeck = grammatikVonDeck(context);
    final uebungen = vomDeck
        ? const <Map<String, dynamic>>[]
        : ref.watch(grammarTopicUebungProvider(meta.assetPath)).valueOrNull ??
            const <Map<String, dynamic>>[];
    final deckUebung = vomDeck
        ? null
        : ref
            .watch(grammarTopicDeckUebungProvider(meta.assetPath))
            .valueOrNull;
    final kopf = deckUebung == null ? 0 : 1;
    final spezial =
        ref.watch(grammarTopicSpezialProvider(meta.assetPath)).valueOrNull ??
            const <Map<String, dynamic>>[];

    return Scaffold(
      appBar: AppBar(title: DeutschText(meta.titleDe, ganzeZeile: false)),
      body: sectionsAsync.when(
        loading: () => const VoxLoadingWidget(),
        error  : (e, _) => VoxErrorWidget(error: e),
        data   : (sections) => ListView.builder(
          padding    : const EdgeInsets.fromLTRB(
              AppSizes.md, AppSizes.sm, AppSizes.md, AppSizes.xl),
          itemCount  : kopf + uebungen.length + spezial.length + sections.length,
          itemBuilder: (_, nr) {
            if (nr < kopf) {
              final thema = deckUebung!['thema'] as String;
              return Card(
                key: ValueKey('thema_deck_uebungen_$thema'),
                margin: const EdgeInsets.only(bottom: AppSizes.sm),
                child: ListTile(
                  leading: const Icon(Icons.fitness_center_rounded),
                  title: Text(AppL10n.t(context, 'thema_uebungen')),
                  subtitle: Text(AppL10n.loc(context, deckUebung, 'titel')),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push(AppRoutes.uebungenThema(thema)),
                ),
              );
            }
            final k = nr - kopf;
            if (k < uebungen.length) {
              final u = uebungen[k];
              final slug = u['lektion'] as String;
              final titel = AppL10n.loc(context, u, 'titel');
              return Card(
                key: ValueKey('thema_uebungen_$slug'),
                margin: const EdgeInsets.only(bottom: AppSizes.sm),
                child: ListTile(
                  leading: const Icon(Icons.edit_note_rounded),
                  title: Text(AppL10n.t(context, 'thema_uebungen')),
                  subtitle: titel.isEmpty ? null : Text(titel),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () =>
                      context.push(AppRoutes.uebungenGrammatik(slug)),
                ),
              );
            }
            final j = k - uebungen.length;
            if (j < spezial.length) return SpezialLektion(spezial[j]);
            final i = j - spezial.length;
            return _SectionCard(
                section: sections[i],
                initiallyExpanded: i == 0 && spezial.isEmpty);
          },
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.section,
    this.initiallyExpanded = false,
  });

  final GrammarTopicSection section;
  final bool initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs    = theme.colorScheme;
    final isEn  = Localizations.localeOf(context).languageCode == 'en';

    return Card(
      margin: const EdgeInsets.only(bottom: AppSizes.sm),
      child : ExpansionTile(
        initiallyExpanded: initiallyExpanded,
        tilePadding      : const EdgeInsets.symmetric(
            horizontal: AppSizes.md, vertical: 2),
        childrenPadding  : const EdgeInsets.fromLTRB(
            AppSizes.md, 0, AppSizes.md, AppSizes.md),
        leading: VoxBadge.level(section.level),
        title  : Text(
          isEn ? section.titleEn : section.titleFa,
          style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700),
        ),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isEn ? section.explanationEn : section.explanationFa,
            style: theme.textTheme.bodyMedium?.copyWith(height: 1.7),
          ),
          if (section.examples.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              width  : double.infinity,
              padding: const EdgeInsets.all(AppSizes.sm),
              decoration: BoxDecoration(
                color       : cs.surfaceContainerHighest
                    .withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(AppSizes.radiusSm),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final ex in section.examples) ...[
                    DeutschText(
                      ex.de,
                      style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600),
                    ),
                    Text(
                      isEn ? ex.en : ex.fa,
                      style: theme.textTheme.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant),
                    ),
                    const SizedBox(height: 8),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
