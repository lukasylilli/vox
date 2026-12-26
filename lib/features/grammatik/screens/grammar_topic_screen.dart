// FILE: lib/features/grammatik/screens/grammar_topic_screen.dart
// PURPOSE: EIN generischer Screen für alle eigenständigen Grammatik-Themen
//          (Passiv, zu/dass, Tempusformen, Kasus, Modalverben, ...).
//          Aussehen = das gemeinsame Gerüst (grammatik_geruest.dart, Lukas
//          2026-12-24): Zusammenfassung, «آموزش ویژه» (`spezial_lektionen`),
//          Kapitel (`kapitel`, sonst je Niveau).
//          Sprache (FA/EN) folgt der App-Sprache.
//          route: /grammatik/thema/:topicId — Themen in grammar_topic.dart.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_l10n.dart';
import '../../../core/widgets/vox_empty_state.dart';
import '../../../core/widgets/vox_error_widget.dart';
import '../../../core/widgets/vox_loading_widget.dart';
import '../models/grammar_topic.dart';
import '../widgets/deck_einleitung.dart';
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
                  einleitung: DeckEinleitung.oderNull(meta.deck),
                  // Ein Deck zeigt seine Einleitung aus dem Katalog; `summary_*`
                  // bleibt in seiner Datei nur als Rohquelle.
                  zusammenfassung: meta.deck == null
                      ? AppL10n.loc(context, aufbau, 'summary')
                      : '',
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
      inhalt: GrammatikText(
        erklaerung: isEn ? s.explanationEn : s.explanationFa,
        beispiele: [
          for (final e in s.examples)
            (de: e.de, bedeutung: isEn ? e.en : e.fa),
        ],
      ),
    );
  }
}
