// FILE: lib/features/home/controllers/search_controller.dart
// PHASE: G8 (2026-11-16) — globale Suche über die ganze App
// DEPS: such_index.dart (Regeln), die Provider aller Decks, Grammatik-Katalog
// PURPOSE: Trägt alles zusammen, was die globale Suche außerhalb der Wörter
//          findet: Grammatik-Katalog (84 Lektionen + Themen), alle Decks aus
//          Auswendiglernen und die vom Nutzer importierten Inhalte (alte
//          Grammatik-Lektionen, Redewendungen) aus der Datenbank.
//
// Vorher (bis 2026-11-16) suchte die globale Suche Grammatik und Phrasen nur
// in zwei Datenbank-Tabellen, die bei normalen Nutzern LEER sind (nur der
// Import füllt sie) — Lektionen und Decks waren gar nicht auffindbar.
//
// Die Wörter kommen nicht von hier: der Screen nimmt sie aus derselben
// Quelle wie «Alle Wörter» (wortschatzBasisLesen → wortschatzZeilen), damit
// Reihenfolge, gebeugte Formen und Zeile überall gleich sind.
//
// ⚠️ Neues Deck in Auswendiglernen ⇒ hier einen Abschnitt und in
//    such_index.dart einen [SuchBereich] ergänzen;
//    test/globale_suche_test.dart prüft, dass jeder Bereich Einträge hat und
//    jede Route zu einer Seite führt.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/services/feature_flags.dart';
import '../../auswendiglernen/controllers/auswendiglernen_controller.dart'
    show memorizeCategories;
import '../../dativ_verben/controllers/dativ_verben_controller.dart';
import '../../grammatik/controllers/grammar_catalog_controller.dart';
import '../../leitner/controllers/leitner_controller.dart'
    show deckListeProvider, standardDecksEinrichtenProvider;
import '../../leitner/data/standard_decks.dart' show istStandardLektion;
import '../../konnektoren/controllers/konnektoren_controller.dart';
import '../../modalverben/controllers/modalverben_controller.dart';
import '../../nvv/controllers/nvv_controller.dart';
import '../../positionsverben/controllers/positionsverben_controller.dart';
import '../../vokabular/controllers/vokabular_controller.dart'
    show vokabIndexByIdProvider;
import '../../praepositionen/controllers/praepositionen_controller.dart';
import '../../redemittel/controllers/redemittel_controller.dart';
import '../../redemittel/models/redemittel_item.dart';
import '../../reflexiv_verben/controllers/reflexiv_controller.dart';
import '../../trennbar_verben/controllers/trennbar_controller.dart';
import '../../unregelm_verben/controllers/unregelm_controller.dart';
import '../../verb_praep/controllers/verb_praep_controller.dart';
import '../../wortschatz/controllers/word_controller.dart' show databaseProvider;
import '../data/app_bereiche.dart';
import '../data/such_filter.dart';
import '../data/such_index.dart';

/// Ist der Bereich freigeschaltet? Ein Deck, das «به‌زودی» oder verborgen
/// ist, wird nicht durchsucht.
bool suchBereichAktiv(SuchBereich b) =>
    b.flag.isEmpty || FeatureFlags.isLive(b.flag);

List<SuchEintrag> _redemittel(
  SuchBereich bereich,
  List<RedemittelItem> liste,
  String Function(int id) route,
) =>
    [
      for (final r in liste)
        SuchEintrag(
          bereich: bereich,
          titel: r.phraseDe,
          fa: r.phraseFa,
          en: r.phraseEn,
          // Prinzip 9: hat die Zeile eine Karte, IST sie die Karte.
          route: r.karte == null
              ? route(r.id)
              : AppRoutes.vokabularWort(r.karte!),
          niveau: r.cefrLevel,
        ),
    ];

/// Alle durchsuchbaren Einträge außer den Wörtern. Einmal geladen, bleibt im
/// Speicher (~2.500 kurze Einträge); die Suche selbst ist [suchGruppen].
final suchIndexProvider = FutureProvider<List<SuchEintrag>>((ref) async {
  final eintraege = <SuchEintrag>[...appBereiche()];
  Future<void> wenn(
      SuchBereich b, Future<List<SuchEintrag>> Function() laden) async {
    if (suchBereichAktiv(b)) eintraege.addAll(await laden());
  }

  // ── Grammatik: der Katalog (Lektionen + Themen), nur was es schon gibt ──
  final katalog = await ref.watch(grammatikKatalogProvider.future);
  for (final e in katalog.eintraege) {
    eintraege.add(SuchEintrag(
      bereich: SuchBereich.grammatik,
      titel: e.de,
      fa: e.fa,
      en: e.en,
      route: AppRoutes.grammatikStart(e.slug),
      niveau: e.niveau.toUpperCase(),
      // Andere Namen: «Imperfekt» findet Präteritum.
      formen: [...katalog.begriffeZu([e.kapitel])],
    ));
  }
  for (final f in katalog.fragen) {
    eintraege.add(SuchEintrag(
      bereich: SuchBereich.grammatik,
      titel: f.de,
      fa: f.fa,
      en: f.en,
      route: AppRoutes.grammatikFrage(f.slug),
      niveau: f.niveau.toUpperCase(),
      formen: [...katalog.begriffeZu(f.kapitel)],
    ));
  }
  // Vom Nutzer importierte Lektionen (Datenbank; sonst leer).
  final db = ref.watch(databaseProvider);
  for (final l in await db.select(db.grammarLessons).get()) {
    eintraege.add(SuchEintrag(
      bereich: SuchBereich.grammatik,
      titel: l.title,
      fa: '',
      en: '',
      route: '/grammatik/lesson/${l.id}',
      niveau: l.level.toUpperCase(),
    ));
  }

  // ── Decks, in der Reihenfolge von Auswendiglernen ───────────────────────
  await wenn(SuchBereich.konnektoren, () async => [
        for (final k in await ref.watch(konnektorenProvider.future))
          if (k.karte case final karte?)
          SuchEintrag(
            bereich: SuchBereich.konnektoren,
            titel: k.connector,
            fa: k.meaningFa,
            en: k.meaningEn,
            // Prinzip 9: die Deck-Zeile IST die Wortkarte (Deck ⑧, ۴ک).
            route: AppRoutes.vokabularWort(karte),
            niveau: k.cefrLevel,
          ),
      ]);
  await wenn(SuchBereich.dativVerben, () async => [
        for (final v in await ref.watch(dativVerbenProvider.future))
          if (v.karte case final karte?)
          SuchEintrag(
            bereich: SuchBereich.dativVerben,
            titel: v.verbInfinitive,
            fa: v.meaningFa,
            en: v.meaningEn,
            // Prinzip 9: die Deck-Zeile IST die Wortkarte (Deck ③, 4د).
            route: AppRoutes.vokabularWort(karte),
            niveau: v.cefrLevel,
            formen: [
              v.principalParts.praesens3sg,
              v.principalParts.praeteritum,
              v.principalParts.perfekt,
            ],
          ),
      ]);
  await wenn(SuchBereich.nvv, () async => [
        for (final p in await ref.watch(nvvPhrasesProvider.future))
          if (p.karte case final karte?)
          SuchEintrag(
            bereich: SuchBereich.nvv,
            titel: p.phraseDe,
            fa: p.meaningFa,
            en: p.meaningEn,
            // Prinzip 9: die Deck-Zeile IST die Karte (NVV, ۴ر).
            route: AppRoutes.vokabularWort(karte),
            niveau: p.cefrLevel,
            formen: [p.synonymDe],
          ),
      ]);
  await wenn(SuchBereich.praepositionen, () async => [
        for (final c in await ref.watch(praepClusterProvider.future))
          SuchEintrag(
            bereich: SuchBereich.praepositionen,
            titel: c.vollform,
            fa: c.meaningFa,
            en: c.meaningEn,
            // Prinzip 9: Deck-Seiten gibt es nicht mehr ⇒ Karte der Gruppe.
            route: AppRoutes.vokabularWort(c.members.first.praepKartenId),
            niveau: c.cefrLevel,
          ),
      ]);
  await wenn(SuchBereich.unregelmVerben, () async => [
        for (final v in await ref.watch(unregelVerbenProvider.future))
          if (v.karte case final karte?)
          SuchEintrag(
            bereich: SuchBereich.unregelmVerben,
            titel: v.verbInfinitive,
            fa: v.meaningFa,
            en: v.meaningEn,
            // Prinzip 9: die Deck-Zeile IST die Wortkarte (Deck ⑥, 4ط).
            route: AppRoutes.vokabularWort(karte),
            niveau: v.cefrLevel,
            formen: [
              v.principalParts.praesens3sg,
              v.principalParts.praeteritum,
              v.principalParts.partizipIi,
            ],
          ),
      ]);
  await wenn(SuchBereich.trennbarVerben, () async => [
        for (final v in await ref.watch(trennbarVerbenProvider.future))
          if (v.karte case final karte?)
          SuchEintrag(
            bereich: SuchBereich.trennbarVerben,
            // Doppelverben heißen in den Daten «übersetzen_trennbar» —
            // gezeigt wird nur das Verb.
            titel: v.verbInfinitive
                .replaceFirst(RegExp(r'_(un)?trennbar$'), ''),
            fa: v.meaningFa,
            en: v.meaningEn,
            // Prinzip 9: die Deck-Zeile IST die Wortkarte (Deck ⑤, 4و).
            route: AppRoutes.vokabularWort(karte),
            niveau: v.cefrLevel,
            formen: [
              v.principalParts.praesens3sg,
              v.principalParts.praeteritum,
              v.principalParts.perfekt,
            ],
          ),
      ]);
  await wenn(SuchBereich.reflexivVerben, () async => [
        for (final v in await ref.watch(reflexivVerbenProvider.future))
          if (v.karte case final karte?)
          SuchEintrag(
            bereich: SuchBereich.reflexivVerben,
            titel: v.verbInfinitive,
            fa: v.meaningFa,
            en: v.meaningEn,
            // Prinzip 9: die Deck-Zeile IST die Wortkarte (Deck ④, 4ه).
            route: AppRoutes.vokabularWort(karte),
            niveau: v.cefrLevel,
            formen: [
              v.principalParts.praesens3sg,
              v.principalParts.praeteritum,
              v.principalParts.perfekt,
            ],
          ),
      ]);
  await wenn(SuchBereich.verbPraep, () async => [
        for (final v in await ref.watch(verbPraepProvider.future))
          SuchEintrag(
            bereich: SuchBereich.verbPraep,
            titel: '${v.displayVerb} ${v.preposition}',
            fa: v.meaningFa,
            en: v.meaningEn,
            route: AppRoutes.vokabularWort(v.praepKartenIds.first),
            niveau: v.cefrLevel,
            formen: [
              if (v.woCompound.isNotEmpty) v.woCompound,
              v.principalParts.praesens3sg,
              v.principalParts.praeteritum,
              v.principalParts.partizipIi,
            ],
          ),
      ]);
  await wenn(SuchBereich.modalverben, () async => [
        for (final v in await ref.watch(modalVerbenProvider.future))
          if (v.karte case final karte?)
          SuchEintrag(
            bereich: SuchBereich.modalverben,
            titel: v.infinitive,
            fa: v.meaningFa,
            en: v.meaningEn,
            // Prinzip 9: die Deck-Zeile IST die Wortkarte (Deck ⑦, ۴ی).
            route: AppRoutes.vokabularWort(karte),
            formen: [
              ...v.praesens.values,
              ...v.praeteritum.values,
              v.partizip2,
            ],
          ),
      ]);
  // Deck ⑨ (Lukas 2026-12-21): die Zeilen sind die Wortkarten des Buchs.
  await wenn(SuchBereich.positionsverben, () async {
    final byId = await ref.watch(vokabIndexByIdProvider.future);
    String erst(Object? l) => l is List && l.isNotEmpty ? '${l.first}' : '';
    return [
      for (final id in await ref.watch(positionKartenProvider.future))
        if (byId[id] case final k?)
          SuchEintrag(
            bereich: SuchBereich.positionsverben,
            titel: '${k['wort']}',
            fa: erst((k['uebersetzung'] as Map?)?['fa']),
            en: erst((k['uebersetzung'] as Map?)?['en']),
            route: AppRoutes.vokabularWort(id),
            niveau: '${k['niveau'] ?? ''}',
          ),
    ];
  });
  await wenn(
      SuchBereich.redemittelGoetheB2,
      () async => _redemittel(
          SuchBereich.redemittelGoetheB2,
          await ref.watch(redemittelGoetheB2Provider.future),
          AppRoutes.redemittelGoetheB2Detail));
  await wenn(
      SuchBereich.redemittelOesdB2,
      () async => _redemittel(
          SuchBereich.redemittelOesdB2,
          await ref.watch(redemittelOesdB2Provider.future),
          AppRoutes.redemittelOesdB2Detail));
  await wenn(
      SuchBereich.redemittelOesdC1,
      () async => _redemittel(
          SuchBereich.redemittelOesdC1,
          await ref.watch(redemittelOesdC1Provider.future),
          AppRoutes.redemittelOesdC1Detail));
  await wenn(
      SuchBereich.redemittel1010,
      () async => _redemittel(
          SuchBereich.redemittel1010,
          await ref.watch(redemittel1010Provider.future),
          AppRoutes.redemittel1010Detail));

  // ── Auswendiglernen: vom Nutzer importierte Phrasen (Datenbank) ─────────
  for (final p in await db.select(db.memorizeItems).get()) {
    final nr = memorizeCategories.indexOf(p.category);
    eintraege.add(SuchEintrag(
      bereich: SuchBereich.auswendiglernen,
      titel: p.phrase,
      fa: p.meaning,
      en: p.meaningEn ?? p.meaning,
      route: nr < 0
          ? AppRoutes.auswendiglernen
          : '${AppRoutes.auswendiglernen}/$nr',
      niveau: p.level ?? '',
    ));
  }
  return eintraege;
});

/// Treffer der globalen Suche außerhalb der Wörter, gruppiert
/// ([suchGruppen]). Leer, solange die Suche zu kurz ist.
final suchGruppenProvider = FutureProvider.family<
    Map<SuchBereich, List<SuchEintrag>>, String>((ref, query) async {
  if (suchNormal(query).length < suchMindestLaenge) return const {};
  return suchGruppen([
    ...await ref.watch(suchIndexProvider.future),
    // Kommt nach, sobald die Decks da sind — die übrige Suche wartet nicht.
    ...ref.watch(suchLeitnerDecksProvider).valueOrNull ?? const <SuchEintrag>[],
  ], query);
});

/// Alle Decks des Leitners (Standard-Decks und eigene) außer den einzelnen
/// Lektionen. Die Standard-Decks werden dabei eingerichtet wie beim Öffnen
/// des Leitners, damit sie auch davor schon gefunden werden.
final suchLeitnerDecksProvider = FutureProvider<List<SuchEintrag>>((ref) async {
  await ref.watch(standardDecksEinrichtenProvider.future);
  final decks = await ref.watch(deckListeProvider.future);
  final nachId = {for (final d in decks) d.id: d};
  String pfad(String? id) {
    final namen = <String>['Leitner'];
    final ab = <String>[];
    for (var d = nachId[id]; d != null; d = nachId[d.elternId]) {
      ab.insert(0, d.name);
    }
    return [...namen, ...ab].join(' › ');
  }

  return [
    for (final d in decks)
      if (!istStandardLektion(d.id))
        SuchEintrag(
          bereich: SuchBereich.leitner,
          titel: d.name,
          fa: pfad(d.elternId),
          en: pfad(d.elternId),
          route: AppRoutes.leitnerDeckSeite(d.id),
        ),
  ];
});

/// Filter der globalen Suche, geteilt zwischen Startseite, Filterseite und
/// Ergebnissen. Nicht auf dem Gerät gemerkt: ein vergessener Filter von
/// gestern würde heute still Treffer verstecken.
class SuchFilterNotifier extends StateNotifier<SuchFilter> {
  SuchFilterNotifier() : super(SuchFilter.leer);

  void umschalten(SuchFilterArt a, String wert) =>
      state = state.umschalten(a, wert);

  void allesLoeschen() => state = SuchFilter.leer;
}

final suchFilterProvider =
    StateNotifierProvider<SuchFilterNotifier, SuchFilter>(
        (_) => SuchFilterNotifier());
