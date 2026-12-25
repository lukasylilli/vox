// FILE: lib/features/pruefungen/controllers/feste_uebungen_controller.dart
// PHASE: Übungen Stufe 2 «alte Übungen ordnen» (Lukas 2026-12-17)
// PURPOSE: ALLE festen Übungen (ohne eigene Wortkarte) an EINER Stelle —
//          die Übungen der Grammatik-Lektionen und die früheren Quiz der
//          Decks NVV und Redemittel (data/deck_uebungen.dart). Gelesen von
//          Prüfungen::Übungen (Katalog + Sitzung) und vom Leitner (Decks
//          «Übungen › Niveau › Grammatik/Deck › …», Übung `fest`).
//          Reihenfolge = festeGruppen (Grammatik, dann die Decks), innerhalb
//          die Reihenfolge der Quelle.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../grammatik/controllers/grammar_catalog_controller.dart'
    show grammatikKatalogProvider;
import '../../grammatik/controllers/grammatik_lektion_controller.dart'
    show grammatikAlleUebungenProvider, grammatikLektionenProvider;
import '../../grammatik/models/grammatik_uebung.dart';
import '../../nvv/controllers/nvv_controller.dart' show nvvPhrasesProvider;
import '../../redemittel/controllers/redemittel_controller.dart';
import '../../redemittel/models/redemittel_item.dart';
import '../data/deck_uebungen.dart';
import '../data/feste_uebungen.dart';

/// Eine feste Übung: die Übung selbst + ihre Einordnung.
typedef FesteUebung = ({GrammatikUebung uebung, FesteUebungEingabe eingabe});

/// Schlüssel («<quelle>/<id>») → feste Übung, in fester Reihenfolge.
final festeUebungenProvider =
    FutureProvider<Map<String, FesteUebung>>((ref) async {
  final out = <String, FesteUebung>{};
  void dazu(FesteUebung f) => out.putIfAbsent(f.eingabe.schluessel, () => f);

  // Grammatik: Niveau, Nummer und Decks der Lektion aus dem Katalog —
  // dieselbe Einordnung wie im Bereich Grammatik.
  final katalog = await ref.watch(grammatikKatalogProvider.future);
  final orte = {
    for (final (i, e) in katalog.eintraege.indexed) e.slug: (platz: i, e: e),
  };
  final lektionen = await ref.watch(grammatikLektionenProvider.future);
  final grammatik = await ref.watch(grammatikAlleUebungenProvider.future);
  for (final u in grammatik.values) {
    final lek = lektionen[u.lektionSlug];
    final ort = orte[u.lektionSlug];
    if (lek == null || ort == null) continue;
    dazu((
      uebung: u,
      eingabe: (
        schluessel: u.schluessel,
        gruppe: festeGruppeGrammatik,
        unter: u.lektionSlug,
        unterName: lek.titleDe,
        art: u.art.name,
        niveau: ort.e.niveau,
        einheit: u.lektionSlug,
        nummer: ort.e.nummer,
        platz: ort.platz,
        ordner: ort.e.ordner,
        ordnerName: katalog.ordnerVon(ort.e)?.de ?? '',
        decks: ort.e.decks,
      ),
    ));
  }

  // NVV (altes Quiz: Ausdruck → Bedeutung).
  final nvv = await ref.watch(nvvPhrasesProvider.future);
  deckUebungen(
    'nomen_verb_verbindungen',
    [
      for (final p in nvv)
        (
          id: p.id,
          de: p.phraseDe,
          fa: p.meaningFa,
          en: p.meaningEn,
          niveau: p.cefrLevel,
          beispielDe: p.exampleDe,
          beispielFa: p.exampleFa,
          beispielEn: p.exampleEn,
          luecke: '',
          lueckeAblenker: const <String>[],
        ),
    ],
    nvvUebungsArten,
  ).forEach(dazu);

  // Redemittel (altes Quiz: vier Arten), in der Reihenfolge von festeGruppen.
  DeckEintrag redemittel(RedemittelItem r) => (
        id: r.id,
        de: r.phraseDe,
        fa: r.phraseFa,
        en: r.phraseEn,
        niveau: r.cefrLevel,
        beispielDe: r.exampleDe,
        beispielFa: r.exampleFa,
        beispielEn: r.exampleEn,
        luecke: r.fillBlankTarget,
        lueckeAblenker: r.distractors,
      );
  for (final (gruppe, provider) in [
    ('redemittel_goethe_b2', redemittelGoetheB2Provider),
    ('redemittel_oesd_b2', redemittelOesdB2Provider),
    ('redemittel_oesd_c1', redemittelOesdC1Provider),
    ('redemittel_1010', redemittel1010Provider),
  ]) {
    final liste = await ref.watch(provider.future);
    deckUebungen(gruppe, [for (final r in liste) redemittel(r)],
            redemittelUebungsArten)
        .forEach(dazu);
  }
  return out;
});
