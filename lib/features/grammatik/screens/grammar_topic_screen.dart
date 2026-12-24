// FILE: lib/features/grammatik/screens/grammar_topic_screen.dart
// PURPOSE: EIN generischer Screen für alle eigenständigen Grammatik-Themen
//          (Passiv, zu/dass, Tempusformen, Kasus, Modalverben, ...).
//          Aussehen = das gemeinsame Gerüst (grammatik_geruest.dart, Lukas
//          2026-12-24): Zusammenfassung, Übungen (`uebungen_thema`,
//          `uebungen_lektionen`; nicht vom Deck aus), «آموزش ویژه»
//          (`spezial_lektionen`), Kapitel (`kapitel`, sonst je Niveau).
//          Sprache (FA/EN) folgt der App-Sprache.
//          route: /grammatik/thema/:topicId — Themen in grammar_topic.dart.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/widgets/vox_empty_state.dart';
import '../../../core/widgets/vox_error_widget.dart';
import '../../../core/widgets/vox_loading_widget.dart';
import '../models/grammar_topic.dart';
import '../widgets/grammatik_geruest.dart';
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

/// Zusammenfassung und Kapitel (`summary_*`, `kapitel`) des Themas.
final grammarTopicAufbauProvider =
    FutureProvider.family<Map<String, dynamic>, String>((ref, asset) async {
  final raw = await rootBundle.loadString(asset);
  final j = jsonDecode(raw) as Map<String, dynamic>;
  return {
    for (final k in const ['summary_fa', 'summary_en', 'kapitel'])
      if (j[k] != null) k: j[k],
  };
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

    final asset = meta.assetPath;
    final sectionsAsync = ref.watch(grammarTopicProvider(asset));
    final aufbauAsync = ref.watch(grammarTopicAufbauProvider(asset));
    final uebungen = ref.watch(grammarTopicUebungProvider(asset)).valueOrNull ??
        const <Map<String, dynamic>>[];
    final deckUebung =
        ref.watch(grammarTopicDeckUebungProvider(asset)).valueOrNull;
    final spezial =
        ref.watch(grammarTopicSpezialProvider(asset)).valueOrNull ??
            const <Map<String, dynamic>>[];
    // Erst wenn beides da ist: sonst spränge die Ordnung beim Laden um.
    final sections = sectionsAsync.valueOrNull;
    final aufbau = aufbauAsync.valueOrNull;
    final fehler = sectionsAsync.error ?? aufbauAsync.error;

    return Scaffold(
      appBar: AppBar(title: DeutschText(meta.titleDe, ganzeZeile: false)),
      body: fehler != null
          ? VoxErrorWidget(error: fehler)
          : sections == null || aufbau == null
              ? const VoxLoadingWidget()
              : GrammatikGeruest(
                  zusammenfassung: AppL10n.loc(context, aufbau, 'summary'),
                  uebungsThema: deckUebung?['thema'] as String?,
                  uebungsTitel: deckUebung == null
                      ? ''
                      : AppL10n.loc(context, deckUebung, 'titel'),
                  weitereUebungen: [
                    for (final u in uebungen) _LektionsUebung(u),
                  ],
                  spezial: [for (final l in spezial) SpezialLektion(l)],
                  kapitel: kapitelAusJson(
                    context,
                    ((aufbau['kapitel'] as List?) ?? const [])
                        .cast<Map<String, dynamic>>(),
                    [for (final s in sections) _abschnitt(context, s)],
                  ),
                ),
    );
  }

  GrammatikAbschnitt _abschnitt(BuildContext context, GrammarTopicSection s) {
    final isEn = !AppL10n.isFa(context);
    return GrammatikAbschnitt(
      id: s.sectionId,
      niveau: s.level,
      titel: isEn ? s.titleEn : s.titleFa,
      inhalt: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isEn ? s.explanationEn : s.explanationFa,
            style:
                Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.7),
          ),
          if (s.examples.isNotEmpty) ...[
            const SizedBox(height: 12),
            GrammatikBeispiele([
              for (final e in s.examples)
                (de: e.de, bedeutung: isEn ? e.en : e.fa),
            ]),
          ],
        ],
      ),
    );
  }
}

/// Übungen einer Grammatik-Lektion zu diesem Thema.
class _LektionsUebung extends StatelessWidget {
  const _LektionsUebung(this.u);
  final Map<String, dynamic> u;

  @override
  Widget build(BuildContext context) {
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
        onTap: () => context.push(AppRoutes.uebungenGrammatik(slug)),
      ),
    );
  }
}
