// FILE: lib/features/pruefungen/controllers/uebungen_controller.dart
// PHASE: Übungen — eine Sammlung, vier Orte (Lukas 2026-12-17)
// PURPOSE: Provider für Prüfungen::Übungen: die Sammlung
//          (data/uebungen_katalog.dart), ihre Ordner und die Filter.
//          Die Filter gelten für die Seite; ein Link aus Auswendiglernen oder
//          Grammatik setzt sie neu (nur das Deck, z. B. konnektoren).
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/feste_uebungen.dart';
import 'feste_uebungen_controller.dart';
import '../../leitner/controllers/leitner_controller.dart'
    show standardDecksProvider, uebungFrageThemenProvider, uebungTabelleProvider;
import '../../leitner/data/standard_decks.dart' show istUebungenDeck;
import '../../leitner/data/uebung_fragen.dart' show uebungenDeckNiveau;
import '../../auswendiglernen/data/auswendig_decks.dart';
import '../../grammatik/controllers/grammar_catalog_controller.dart'
    show grammatikKatalogProvider;
import '../../vokabular/controllers/vokabular_controller.dart';
import '../../wortschatz/controllers/wortschatz_filter_controller.dart'
    show voxBuecherProvider;
import '../data/uebung_einordnung.dart' show bereichDeck;
import '../data/uebungen_katalog.dart';

/// Die Sammlung aller Übungen — dieselben Lektionen wie die Leitner-Decks
/// «Übungen › Niveau › Deck › Lektion» — plus die festen Übungen (Grammatik und die
/// früheren Quiz der Decks; Stufe 2, 2026-12-17).
final uebungenKatalogProvider = FutureProvider<UebungenKatalog>((ref) async {
  final std = await ref.watch(standardDecksProvider.future);
  final byId = await ref.watch(vokabIndexByIdProvider.future);
  final buecher = await ref.watch(voxBuecherProvider.future);
  final feste = await ref.watch(festeUebungenProvider.future);
  final katalog = await ref.watch(grammatikKatalogProvider.future);
  return uebungenKatalogBerechnen(
    std: std,
    byId: byId,
    tabelle: await ref.watch(uebungTabelleProvider.future),
    frageThemen: await ref.watch(uebungFrageThemenProvider.future),
    buecher: [for (final b in buecher) (id: b.id, name: b.name, woerter: b.karten)],
    feste: [for (final f in feste.values) f.eingabe],
    einordnung: UebungenEinordnung(
      deckThemen: {for (final d in katalog.decks) d.id: d.schlagwoerter},
      deckPruefungen: {for (final d in katalog.decks) d.id: d.pruefungen},
      lektionThemen: {
        for (final e in katalog.eintraege) e.slug: e.schlagwoerter,
      },
      lektionPruefungen: {
        for (final e in katalog.eintraege) e.slug: e.pruefungen,
      },
    ),
  );
});

/// Die Ordner von Prüfungen::Übungen (Niveau › Bereich › Deck › Lektion) —
/// derselbe Baum wie im Leitner, ohne Fortschritt.
final uebungenOrdnerProvider = FutureProvider<UebungenOrdner>((ref) async =>
    UebungenOrdner.berechnen(await ref.watch(standardDecksProvider.future),
        await ref.watch(uebungenKatalogProvider.future)));

/// Die Übungen EINES Übungs-Decks im Leitner (ohne Subdecks), in der
/// Reihenfolge der Sammlung — für die Seite des Decks (Lukas 2026-12-18:
/// «باید هم تمرین و هم کلمات نشان داده بشن»): Wort-Übungen der Wörter dieses
/// Decks (Übungen › A1 › Reflexivverben A1 › Lektion 3) und feste Übungen
/// (Übungen › B1 › Grammatik B1 › Nebensätze).
/// Andere Decks haben hier nichts (ihre Übungen liegen unter «Übungen»).
final deckUebungenProvider =
    FutureProvider.family<List<UebungEintrag>, String>((ref, deckId) async {
  if (!istUebungenDeck(deckId)) return const [];
  final std = await ref.watch(standardDecksProvider.future);
  final inhalt = {...?std.woerter[deckId]};
  if (inhalt.isEmpty) return const [];
  final k = await ref.watch(uebungenKatalogProvider.future);
  // Nur Übungen dieses Niveaus, in der Reihenfolge des Decks (Lukas
  // 2026-12-22: «تمرین های هر سطح جداگانه»).
  final niveau = uebungenDeckNiveau(deckId);
  final je = <String, List<UebungEintrag>>{};
  for (final e in k.eintraege) {
    if (inhalt.contains(e.schluessel) &&
        (niveau == null || e.niveau == niveau)) {
      (je[e.schluessel] ??= []).add(e);
    }
  }
  return [for (final w in inhalt) ...?je[w]];
});

/// Grammatik-Lektionen mit Übungen (Filter «Grammatik»), mit Titel.
final uebungenGrammatikThemenProvider =
    FutureProvider<List<({String id, String name})>>((ref) async {
  final k = await ref.watch(uebungenKatalogProvider.future);
  final feste = await ref.watch(festeUebungenProvider.future);
  final name = {
    for (final f in feste.values)
      if (f.eingabe.gruppe == festeGruppeGrammatik)
        f.eingabe.unter: f.eingabe.unterName,
  };
  return [
    for (final slug in k.grammatikLektionen) (id: slug, name: name[slug] ?? slug),
  ];
});

/// Decks mit Übungen, in der Reihenfolge von buecher.json, mit demselben
/// Namen wie in Auswendiglernen.
final uebungenDecksProvider =
    FutureProvider<List<({String id, String name})>>((ref) async {
  final k = await ref.watch(uebungenKatalogProvider.future);
  final buecher = await ref.watch(voxBuecherProvider.future);
  final name = {
    ...festeGruppen,
    for (final b in buecher) b.id: b.name,
    for (final d in [...lernDecks, ...pruefungsDecks])
      if (d.thema case final t?) t: d.titleDe,
  };
  return [
    for (final id in k.decks([for (final b in buecher) b.id]))
      (id: id, name: name[id] ?? id),
  ];
});

class UebungenFilterNotifier extends StateNotifier<UebungenFilter> {
  UebungenFilterNotifier() : super(UebungenFilter.leer);

  void umschalten(UebungenBereich b, String wert) =>
      state = state.umschalten(b, wert);

  void entfernen(UebungenBereich b, String wert) =>
      state = state.mit(b, {...state.werte(b)}..remove(wert));

  void allesLoeschen() => state = UebungenFilter.leer;

  /// Link aus Auswendiglernen/Grammatik: nur dieses Deck.
  void nurDeck(String deck) =>
      state = UebungenFilter(bereiche: {bereichDeck(deck)});

  /// Link aus einer Grammatik-Lektion: nur ihre Übungen.
  void nurGrammatik(String slug) => state = UebungenFilter(grammatik: {slug});
}

final uebungenFilterProvider =
    StateNotifierProvider<UebungenFilterNotifier, UebungenFilter>(
        (ref) => UebungenFilterNotifier());
