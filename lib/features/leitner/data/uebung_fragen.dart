// FILE: lib/features/leitner/data/uebung_fragen.dart
// PHASE: X.5 / Wortschatz 4ح Stufe 5 — die fünf Übungen (Lukas 2026-12-06)
// PURPOSE: Fragen aus den DATEN der Karte (Prinzip 7) — nur Index-Einträge:
//          · praep_praeposition  «sich freuen ___» ⇒ auf
//          · praep_kasus         «sich freuen auf ___» ⇒ Akk / Dat
//          · praep_fragewort     Fragewort für Sache / Person
//          · familie_formen      eine Form gezeigt, eine andere gefragt
//            (Fortschritt auf der GEFRAGTEN Karte — Entscheidung 6)
//          · familie_luecke      dieselbe Frage als Lücke in einem Satz
//            der Karte (Index-Feld `luecke`, vokab_index.dart)
//          Jede Übung hat ihren eigenen Leitner-Stand (Prinzip 6).
//          FESTE FORM (Lukas 2026-12-17, ersetzt Entscheidung 2 «Schachtel
//          1–2 Auswahl, ab 3 Schreiben»): jede Übung ist wie eine Leitner-
//          Karte immer gleich — Auswahl bleibt Auswahl, Getipptes bleibt
//          getippt, in jedem Fach und an jedem Ort. Die App fragt darum
//          NUR über [uebungKarte] (feste Form + fester Zufall je Karte).
//          Getippt sind die Übungen in [uebungenImmerSchreiben] — dort sieht
//          man die Antwort der Frage an («suchen nach» ⇒ «die Suche nach»),
//          eine Auswahl wäre keine Frage.
//          Schreiben wird GENAU verglichen (Entscheidung 5).
//          Deck ③: kasus_fragen.dart · Deck ④: reflexiv_fragen.dart ·
//          Deck ⑤: trennbar_fragen.dart · Deck ⑥: unregelm_fragen.dart ·
//          Deck ⑦: modal_fragen.dart · Deck ⑧: konnektor_fragen.dart ·
//          Deck ① (weitere sechs, 2026-12-19): nva_fragen.dart ·
//          Deck ② (2026-12-19): vp_fragen.dart (+ vier aus nva_fragen.dart).
//          Deck ③ (weitere neun, 2026-12-20): da_fragen.dart.
//          Deck ④ (weitere elf, 2026-12-20): refl_satz_fragen.dart.
//          Deck ⑤ (weitere neun, 2026-12-20): trenn_satz_fragen.dart.
//          Nomen-Verb-Verbindungen (2026-12-22): nvv_satz_fragen.dart.
//          Redemittel ÖSD B2 (2026-12-22): redemittel_fragen.dart.
//          Rein (ohne Flutter) — test/uebung_fragen_test.dart.
import 'dart:math';

import '../../grammatik/models/grammatik_uebung.dart' show GrammatikUebung;
import '../../vokabular/data/wort_familie.dart' show wortartReihe;
import 'kasus_fragen.dart';
import 'reflexiv_fragen.dart';
import 'trennbar_fragen.dart';
import 'modal_fragen.dart';
import 'konnektor_fragen.dart';
import 'unregelm_fragen.dart';
import 'nva_fragen.dart';
import 'nvv_satz_fragen.dart';
import 'redemittel_fragen.dart';
import 'vp_fragen.dart';
import 'da_fragen.dart';
import 'refl_satz_fragen.dart';
import 'trenn_satz_fragen.dart';
import 'unregelm_satz_fragen.dart';
import 'positions_fragen.dart';
import 'modal_satz_fragen.dart';

export 'kasus_fragen.dart' show uebungenKasus;
export 'reflexiv_fragen.dart'
    show
        uebungenReflexiv,
        uebungReflPronomen,
        uebungReflKasus,
        uebungReflMitOhne,
        uebungReflStammformen,
        reflOhne;
export 'trennbar_fragen.dart'
    show
        uebungenTrennbar,
        uebungTrennArt,
        uebungTrennSatz,
        uebungTrennPartizip,
        uebungTrennZu,
        uebungTrennGrundverb,
        uebungTrennStammformen,
        trennJa,
        trennNein;
export 'konnektor_fragen.dart'
    show
        uebungenKonnektoren,
        uebungKonnUmgekehrt,
        uebungKonnSchreiben,
        uebungKonnLuecke,
        uebungKonnSatzbau,
        uebungKonnVerbstelle,
        uebungKonnArtikel,
        konnArtName,
        uebungKonnStellung,
        uebungKonnBausteine,
        uebungKonnUmformung,
        uebungKonnZweiteilig,
        uebungKonnKasus,
        uebungKonnVerwechsel,
        uebungKonnGruppe;
export 'nva_fragen.dart'
    show
        uebungenNva,
        uebungNvaBedeutung,
        uebungNvaUmgekehrt,
        uebungNvaSchreiben,
        uebungNvaWahlWort,
        uebungNvaWahlPraep,
        uebungNvaFormen;
export 'nvv_satz_fragen.dart'
    show
        uebungenNvv,
        uebungNvvNomen,
        uebungNvvVerb,
        uebungNvvPraepDa,
        uebungNvvPraep,
        uebungNvvSich,
        uebungNvvBedeutung,
        uebungNvvSatz,
        uebungNvvSchreiben,
        uebungNvvZeit,
        uebungNvvUmformen,
        uebungNvvPaar,
        uebungNvvWahlVerb,
        uebungNvvArtikel,
        uebungNvvFehler,
        uebungNvvOrdnen,
        nvvRichtig,
        nvvFalsch,
        nvvOhneArtikel;
export 'redemittel_fragen.dart'
    show
        uebungenRm,
        uebungRmBedeutung,
        uebungRmUmgekehrt,
        uebungRmFunktion,
        uebungRmSituation,
        uebungRmBuchstaben,
        uebungRmLuecke,
        uebungRmAnfang,
        uebungRmMitte,
        uebungRmEnde,
        uebungRmPraep,
        uebungRmSchreiben,
        uebungRmStruktur,
        uebungRmWeiter,
        uebungRmVerb,
        uebungRmArtikel,
        uebungRmFehler,
        uebungRmBau,
        uebungRmUmform,
        uebungRmOrdnen,
        rmRichtig,
        rmFalsch;
export 'vp_fragen.dart'
    show
        uebungenVp,
        uebungVpWahlVerb,
        uebungVpSatz,
        uebungVpDa,
        uebungVpUnterschied,
        uebungVpFest,
        vpFestJa,
        vpFestNein,
        vpDaWort;
export 'da_fragen.dart'
    show
        uebungenDa,
        uebungDaBegleiter,
        uebungDaAdjektiv,
        uebungDaPronomen,
        uebungDaRolle,
        uebungDaVerbform,
        uebungDaWahlForm,
        uebungDaWahlVerb,
        uebungDaBedeutung,
        uebungDaSatz,
        uebungDaAkkFrage;
export 'refl_satz_fragen.dart'
    show
        uebungenRefl2,
        uebungRefl2Pronomen,
        uebungRefl2Verbform,
        uebungRefl2Praep,
        uebungRefl2Teil,
        uebungRefl2MitOhne,
        uebungRefl2Kontrast,
        uebungRefl2Bedeutung,
        uebungRefl2Satz,
        uebungRefl2Person,
        uebungRefl2Fehler,
        uebungRefl2Ordnen,
        refl2Richtig,
        refl2Falsch;
export 'trenn_satz_fragen.dart'
    show
        uebungenTrenn2,
        uebungTrenn2Bedeutung,
        uebungTrenn2Satz,
        uebungTrenn2Schreiben,
        uebungTrenn2Verbform,
        uebungTrenn2Stelle,
        uebungTrenn2Umbau,
        uebungTrenn2Fehler,
        uebungTrenn2Doppel,
        uebungTrenn2Ordnen,
        trenn2Richtig,
        trenn2Falsch;
export 'unregelm_satz_fragen.dart'
    show
        uebungenUnr2,
        uebungUnr2Schreiben,
        uebungUnr2Bedeutung,
        uebungUnr2Satz,
        uebungUnr2Zeit,
        uebungUnr2Person,
        uebungUnr2Hilfsverb,
        uebungUnr2HilfsK2,
        uebungUnr2HilfsK1,
        uebungUnr2Tabelle,
        uebungUnr2Falle,
        uebungUnr2Imperativ,
        uebungUnr2Ordnen;
export 'modal_satz_fragen.dart'
    show
        uebungenMd,
        uebungMdBedeutung,
        uebungMdUmgekehrt,
        uebungMdSatz,
        uebungMdModal,
        uebungMdZeit,
        uebungMdPerson,
        uebungMdVollverb,
        uebungMdZu,
        uebungMdGebrauch,
        uebungMdUmschreibung,
        uebungMdFehler,
        uebungMdOrdnen,
        mdRichtig,
        mdFalsch,
        mdMitZu,
        mdOhneZu,
        mdGebrauchText;
export 'positions_fragen.dart'
    show
        uebungenZv,
        uebungZvWahl,
        uebungZvPartizip,
        uebungZvHilfsverb,
        uebungZvKasus,
        uebungZvSatz,
        uebungZvUmbau,
        uebungZvFehler,
        uebungZvBedeutung,
        uebungZvOrdnen,
        uebungZvSchreiben,
        uebungZvFormen,
        zvRichtig,
        zvFalsch;
export 'modal_fragen.dart'
    show
        uebungenModal,
        uebungModalWahl,
        uebungModalKonjugation,
        uebungModalBedeutung,
        uebungModalStellung,
        uebungModalPerfekt,
        uebungModalHoeflich;
export 'unregelm_fragen.dart'
    show
        uebungenUnregelm,
        uebungUnregelmFormen,
        uebungUnregelmInfinitiv,
        uebungUnregelmHilfsverb,
        uebungUnregelmPraesens,
        uebungUnregelmAblaut,
        uebungUnregelmSatz,
        unregelmAblautGruppen,
        unregelmAblautEtikett;

const uebungPraeposition = 'praep_praeposition';
const uebungKasus = 'praep_kasus';
const uebungFragewort = 'praep_fragewort';
const uebungFamilieFormen = 'familie_formen';
const uebungFamilieLuecke = 'familie_luecke';
// Deck ③ Dativ und Akkusativ Verben (Lukas 2026-12-07) — Regel 30:
const uebungKasusTyp = 'kasus_typ';
const uebungKasusArtikel = 'kasus_artikel';
const uebungKasusPronomen = 'kasus_pronomen';
const uebungKasusStellung = 'kasus_stellung';
const uebungStammformen = 'stammformen';

/// Übungen, die NIE Auswahl sind (Lukas 2026-12-07): die richtige Antwort
/// wäre unter den Optionen offensichtlich (gleicher Wortstamm wie die Frage).
///
/// Deck ④ (Lukas 2026-12-07): das Reflexivpronomen wird IMMER getippt, ohne
/// Auswahl und ohne Hinweis auf die Wortart.
const uebungenImmerSchreiben = {
  uebungFamilieFormen,
  uebungFamilieLuecke,
  uebungReflPronomen,
  uebungReflKasus,
  // Deck ⑤ (Lukas 2026-12-08): die abgetrennte Vorsilbe wird getippt.
  uebungTrennSatz,
  // Deck ⑥ (Lukas 2026-12-09): Formen werden getippt (Plan ۴ط).
  uebungUnregelmFormen,
  uebungUnregelmInfinitiv,
  uebungUnregelmPraesens,
  uebungUnregelmSatz,
  // Deck ⑦ (Lukas 2026-12-14, Plan ۴ی): Formen werden getippt.
  uebungModalKonjugation,
  uebungModalPerfekt,
  uebungModalHoeflich,
  // Deck ⑧ (Lukas 2026-12-16, Plan ۴ک): zweiter Teil getippt.
  uebungKonnZweiteilig,
  // Deck ⑧ (Lukas 2026-12-17): «املا» — Konnektor, Lücke, Artikel getippt.
  uebungKonnSchreiben,
  uebungKonnLuecke,
  uebungKonnArtikel,
  // Deck ① (Lukas 2026-12-19): «املا» und «eine Form gezeigt, die übrigen
  // gefragt» werden getippt.
  uebungNvaSchreiben,
  uebungNvaFormen,
  // Deck ② (Lukas 2026-12-19): Verbform + Präposition werden getippt.
  uebungVpSatz,
  // Deck ③ (Lukas 2026-12-19/20, «۴ن» — «املا»): Begleiter, Adjektiv,
  // Pronomen, Verbform und der ganze Satz werden getippt.
  uebungDaBegleiter,
  uebungDaAdjektiv,
  uebungDaPronomen,
  uebungDaVerbform,
  uebungDaSatz,
  // Deck ④ (Lukas 2026-12-20, «۴س»): Pronomen ohne Wortart-Hinweis,
  // Verbform, Präposition, Verbzusatz, Satz umgekehrt, anderes Subjekt.
  uebungRefl2Pronomen,
  uebungRefl2Verbform,
  uebungRefl2Praep,
  uebungRefl2Teil,
  uebungRefl2Satz,
  uebungRefl2Person,
  // Deck ⑤ (Lukas 2026-12-20, «۴ع»): Rechtschreibung, Verbform, Satz
  // umgekehrt und Struktur umbauen werden getippt.
  uebungTrenn2Schreiben,
  uebungTrenn2Verbform,
  uebungTrenn2Satz,
  uebungTrenn2Umbau,
  // Deck ⑥ (Lukas 2026-12-21, «۴ف»): Rechtschreibung, Satz umgekehrt,
  // Zeiten, Personen, Hilfsverb, Tabelle und Imperativ werden getippt.
  uebungUnr2Schreiben,
  uebungUnr2Satz,
  uebungUnr2Zeit,
  uebungUnr2Person,
  uebungUnr2Hilfsverb,
  uebungUnr2HilfsK2,
  uebungUnr2HilfsK1,
  uebungUnr2Tabelle,
  uebungUnr2Imperativ,
  // Deck ⑨ Positionsverben (Lukas 2026-12-21, «۴ص»): Partizip, Hilfsverb,
  // Artikel, Satz umgekehrt und Gegenstück werden getippt.
  uebungZvPartizip,
  uebungZvHilfsverb,
  uebungZvKasus,
  uebungZvSatz,
  uebungZvUmbau,
  uebungZvSchreiben,
  uebungZvFormen,
  // Deck ⑦ zweite Runde (Lukas 2026-12-21, «۴ق»): Modalverb, Zeit und
  // Person werden getippt.
  uebungMdSatz,
  uebungMdModal,
  uebungMdZeit,
  uebungMdPerson,
  // Nomen-Verb-Verbindungen (Lukas 2026-12-22, «۴ر»): Variablen, ganze
  // Wendung, andere Zeit und Umformung werden getippt.
  ...uebungenNvvSchreiben,
  // Redemittel (Lukas 2026-12-22, «۴ش»): fester Teil, Verbform, Fortsetzung
  // und Umformung werden getippt.
  ...uebungenRmSchreiben,
};

/// Mindestniveau einer Übungsart (Lukas 2026-12-21, «۴ف»: «اگ konj 2 باشه،
/// سطح تمرین بالا حساب میشه»). Niveau einer Übung = das höhere von Wort und
/// Art ([uebungNiveau]) — in Prüfungen::Übungen und im Leitner gleich.
const uebungMindestNiveau = unr2MindestNiveau;

const _niveauReihe = ['a1', 'a2', 'b1', 'b2', 'c1', 'c2'];

/// Ist [n] ein Niveau a1 … c2 (Groß/klein egal)?
bool uebungNiveauBekannt(String n) => _niveauReihe.contains(n.toLowerCase());

/// Niveau des Leitner-Decks «Übungen › Niveau (› Deck › Lektion)» — sonst
/// null (`std:uebungen:b2:konnektoren:l3` ⇒ b2).
String? uebungenDeckNiveau(String deckId) =>
    RegExp(r'^std:uebungen:([abc][12])(:|$)').firstMatch(deckId)?.group(1);

/// Zusätzliche Niveaus einer Karte durch Übungen mit Mindestniveau (leer:
/// alle Übungen stehen beim Niveau des Worts).
Set<String> uebungZusatzNiveausVon(
    Map<String, dynamic> e, Map<String, Map<String, dynamic>> byId) {
  final w = '${e['niveau'] ?? ''}';
  return uebungZusatzNiveausAus(w, [
    for (final u in uebungMindestNiveau.keys)
      if (uebungPasst(u, e, byId)) u,
  ]);
}

/// Dasselbe, wenn die Übungsarten [arten] der Karte schon bekannt sind
/// (uebung_tabelle.dart).
Set<String> uebungZusatzNiveausAus(String wortNiveau, Iterable<String> arten) {
  final w = wortNiveau.toLowerCase();
  if (!_niveauReihe.contains(w)) return const {};
  return {
    for (final u in arten)
      if (uebungMindestNiveau.containsKey(u) && uebungNiveau(u, w) != w)
        uebungNiveau(u, w),
  };
}

/// Niveau (a1 … c2) der Übung [uebung] zu einem Wort des Niveaus
/// [wortNiveau]: das höhere von beiden; unbekanntes Wort-Niveau bleibt.
String uebungNiveau(String uebung, String wortNiveau) {
  final m = uebungMindestNiveau[uebung];
  final w = wortNiveau.toLowerCase();
  if (m == null || !_niveauReihe.contains(w)) return w;
  return _niveauReihe.indexOf(m) > _niveauReihe.indexOf(w) ? m : w;
}

/// Übungen zum Aufdecken (selbst bewertet, Lukas 2026-12-17) — nie in der
/// Prüfung nach Lektionen.
const uebungenAufdecken = {uebungKonnUmgekehrt, uebungNvaUmgekehrt};

/// FESTE Übungen ohne eigene Wortkarte (Lukas 2026-12-17, Stufe 2 «alte
/// Übungen ordnen»): Grammatik-Übungen und die früheren Quiz der Decks
/// (pruefungen/data/feste_uebungen.dart). Im Leitner ist das EINE Übung mit
/// eigenem Fortschritt; die «Karte» ist der Schlüssel der Übung
/// («<quelle>/<id>»), die Frage steht in [UebungFrage.fest]. Für Wortkarten
/// passt sie nie ([uebungPasst]).
const uebungFest = 'fest';

/// Die neuen Übungen in Anzeigereihenfolge ([uebungFest] am Ende).
const uebungenNeu = [
  uebungPraeposition,
  uebungKasus,
  uebungFragewort,
  uebungFamilieFormen,
  uebungFamilieLuecke,
  // Deck ① (Lukas 2026-12-19) — Reihenfolge seiner Liste.
  uebungNvaSchreiben,
  uebungNvaBedeutung,
  uebungNvaUmgekehrt,
  uebungNvaWahlWort,
  uebungNvaWahlPraep,
  uebungNvaFormen,
  // Deck ② (Lukas 2026-12-19, ۴م).
  uebungVpWahlVerb,
  uebungVpSatz,
  uebungVpDa,
  uebungVpUnterschied,
  uebungVpFest,
  uebungKasusTyp,
  uebungKasusArtikel,
  uebungKasusPronomen,
  uebungKasusStellung,
  uebungStammformen,
  // Deck ③ — die neun von 2026-12-20 (Reihenfolge der Liste von Lukas).
  uebungDaRolle,
  uebungDaBegleiter,
  uebungDaWahlForm,
  uebungDaAdjektiv,
  uebungDaPronomen,
  uebungDaVerbform,
  uebungDaWahlVerb,
  uebungDaBedeutung,
  uebungDaSatz,
  // Doppelakkusativ (Lukas 2026-12-30).
  uebungDaAkkFrage,
  uebungReflPronomen,
  uebungReflKasus,
  uebungReflMitOhne,
  uebungReflStammformen,
  // Deck ④ — die elf von 2026-12-20 (Reihenfolge der Liste von Lukas).
  uebungRefl2Pronomen,
  uebungRefl2Verbform,
  uebungRefl2Praep,
  uebungRefl2Teil,
  uebungRefl2MitOhne,
  uebungRefl2Kontrast,
  uebungRefl2Bedeutung,
  uebungRefl2Satz,
  uebungRefl2Person,
  uebungRefl2Fehler,
  uebungRefl2Ordnen,
  uebungTrennArt,
  uebungTrennSatz,
  uebungTrennPartizip,
  uebungTrennZu,
  uebungTrennGrundverb,
  uebungTrennStammformen,
  // Deck ⑤ — die neun von 2026-12-20 (Reihenfolge der Liste von Lukas).
  uebungTrenn2Bedeutung,
  uebungTrenn2Satz,
  uebungTrenn2Schreiben,
  uebungTrenn2Verbform,
  uebungTrenn2Stelle,
  uebungTrenn2Umbau,
  uebungTrenn2Fehler,
  uebungTrenn2Doppel,
  uebungTrenn2Ordnen,
  uebungUnregelmFormen,
  uebungUnregelmInfinitiv,
  uebungUnregelmHilfsverb,
  uebungUnregelmPraesens,
  uebungUnregelmAblaut,
  uebungUnregelmSatz,
  // Deck ⑥ — die zwölf von 2026-12-21 (Reihenfolge der Liste von Lukas).
  ...uebungenUnr2,
  // Deck ⑨ Positionsverben (Lukas 2026-12-21, «۴ص»).
  ...uebungenZv,
  uebungModalWahl,
  uebungModalKonjugation,
  uebungModalBedeutung,
  uebungModalStellung,
  uebungModalPerfekt,
  uebungModalHoeflich,
  // Deck ⑦ zweite Runde (Lukas 2026-12-21, «۴ق») — Reihenfolge seiner Liste.
  ...uebungenMd,
  // Nomen-Verb-Verbindungen (Lukas 2026-12-22, «۴ر»).
  ...uebungenNvv,
  // Redemittel ÖSD B2 (Lukas 2026-12-22, «۴ش»).
  ...uebungenRm,
  // Deck ⑧ — die sechs von 2026-12-17 zuerst (Reihenfolge von Lukas).
  uebungKonnUmgekehrt,
  uebungKonnSchreiben,
  uebungKonnLuecke,
  uebungKonnSatzbau,
  uebungKonnVerbstelle,
  uebungKonnArtikel,
  uebungKonnStellung,
  uebungKonnBausteine,
  uebungKonnUmformung,
  uebungKonnZweiteilig,
  uebungKonnKasus,
  uebungKonnVerwechsel,
  uebungKonnGruppe,
  uebungFest,
];

/// Hat die Karte mindestens eine Übung (auch zum Aufdecken)? Nur solche
/// Wörter liegen in den Leitner-Decks «Übungen» und in Prüfungen::Übungen.
bool hatIrgendeineUebung(
        Map<String, dynamic>? e, Map<String, Map<String, dynamic>> byId) =>
    e != null && uebungenNeu.any((u) => uebungPasst(u, e, byId));

/// Fester Zufall einer Übungskarte (Lukas 2026-12-17: «کارتشون ثابته و
/// عوض نمیشه»): aus Karte und Übung (FNV-1a, auf allen Plattformen gleich)
/// ⇒ dieselben Ablenker, dieselbe Reihenfolge, dieselbe Variante — überall
/// (Prüfungen::Übungen, Auswendiglernen, Grammatik, Leitner, Prüfung).
Random uebungZufall(String wortId, String uebung) {
  var h = 0x811c9dc5;
  for (final c in '$wortId|$uebung'.codeUnits) {
    h ^= c;
    h = (h * 0x01000193) & 0xffffffff;
  }
  return Random(h);
}

/// Frage einer festen Übung ([uebungFest]) — [schluessel] = «<quelle>/<id>».
UebungFrage festeUebungFrage(String schluessel, GrammatikUebung u) =>
    UebungFrage(
        wortId: schluessel,
        uebung: uebungFest,
        frage: '',
        antwort: '',
        fest: u);

/// DIE Übungskarte, wie die App sie überall zeigt: feste Form (nie vom Fach
/// abhängig) und fester Zufall ([uebungZufall]). null ⇒ passt nicht.
UebungFrage? uebungKarte(String uebung, Map<String, dynamic> e,
        Map<String, Map<String, dynamic>> byId) =>
    uebungFrage(uebung, e, byId,
        schreiben: false,
        zufall: uebungZufall(e['id'] as String? ?? '', uebung));

/// Häufige feste Präpositionen — Ablenker für die Auswahl.
const _praepositionen = [
  'an', 'auf', 'aus', 'bei', 'für', 'gegen', 'in', 'mit', 'nach', 'über',
  'um', 'unter', 'von', 'vor', 'zu', 'als', 'gegenüber',
];

const _kasusText = {
  'akkusativ': 'Akkusativ',
  'dativ': 'Dativ',
  'genitiv': 'Genitiv',
  'nominativ': 'Nominativ',
};

/// Bausteine gemischt — nie schon in der richtigen Reihenfolge (sonst stünde
/// die Antwort in der Frage, Regel 🚫 Lukas 2026-12-07; Prüfung Deck ⑧
/// 2026-12-18: 39 von 91 Karten zeigten zwei Bausteine schon richtig).
/// Bleibt das Mischen gleich, wird um eine Stelle verschoben; gleich dem
/// Zufall [r] ⇒ immer dieselbe Form.
List<String> bausteineGemischt(List<String> teile, Random r) {
  final richtig = teile.join(' ');
  final gemischt = [...teile]..shuffle(r);
  if (gemischt.join(' ') != richtig) return gemischt;
  for (var i = 1; i < teile.length; i++) {
    final v = [...teile.sublist(i), ...teile.sublist(0, i)];
    if (v.join(' ') != richtig) return v;
  }
  return gemischt;
}

/// Eine gestellte Frage. [optionen] leer ⇒ Schreiben.
class UebungFrage {
  const UebungFrage({
    required this.wortId,
    required this.uebung,
    required this.frage,
    required this.antwort,
    this.hinweis,
    this.optionen = const [],
    this.gezeigt,
    this.bausteine = const [],
    this.auchRichtig = const [],
    this.aufdecken = false,
    this.fest,
    this.felder = const [],
    this.teilAntworten = const [],
    this.teilAuchRichtig = const [],
    this.optionenText = const {},
    this.form,
  });

  /// Was genau getippt wird (Regel Lukas 2026-12-20: «وقتی تمرین املا هست،
  /// حتما در سوال نوشته شود — فقط فعل، فعل و حرف اضافه و غیره»): nur das
  /// Verb? mit Artikel? mit Präposition? mit Hilfsverb? Gesetzt mit
  /// [uebungForm]. Fehlt es, gilt [antwortForm] (Lücke im Satz ⇒ Zahl der
  /// Wörter). Wächter: test/uebung_antwortform_test.dart.
  final Map<String, String>? form;

  /// Hinweis zur Form der Antwort — nur bei getippten Fragen.
  Map<String, String>? get antwortForm {
    if (!schreiben) return null;
    if (form != null) return form;
    if (teilAntworten.isNotEmpty) {
      final lang = [
        for (final (i, a) in teilAntworten.indexed)
          if (_woerter(a) > 1) (i + 1, _woerter(a)),
      ];
      if (lang.isEmpty) {
        return const {
          'fa': 'در هر خانه فقط یک کلمه',
          'en': 'One word in each box',
        };
      }
      return {
        'fa':
            'در هر خانه یک کلمه، جز ${lang.map((x) => '(${x.$1}) ${_faZahl(x.$2)} کلمه').join('، ')}',
        'en':
            'One word in each box, except ${lang.map((x) => '(${x.$1}) ${x.$2} words').join(', ')}',
      };
    }
    // Lücke im Satz: nur die Lücke, so viele Wörter.
    if (frage.contains('___')) return formWoerter(_woerter(antwort));
    return null;
  }

  /// Mehrere Felder zum Tippen (Deck ①, Lukas 2026-12-19: «eine Form
  /// gezeigt, die übrigen gefragt»): Beschriftung je Feld; die Eingabe ist
  /// die Felder mit «\n» verbunden, jedes muss [teilAntworten] gleich sein.
  final List<String> felder;
  final List<String> teilAntworten;

  /// Weitere richtige Eingaben je Feld (Deck ⑥, 2026-12-21: «du fandest /
  /// fandst», regional «ist gelegen») — leer oder so lang wie [teilAntworten].
  final List<List<String>> teilAuchRichtig;

  /// Anzeige einer Option in der Sprache des Nutzers (Deck ①, «معنی»):
  /// Option ⇒ {fa, en}. Fehlt sie, wird die Option selbst gezeigt.
  final Map<String, Map<String, String>> optionenText;

  /// Text einer Option (oder der Antwort) für die Anzeige.
  String zeige(String o, bool fa) {
    final t = optionenText[o];
    if (t == null) return o;
    return (fa ? t['fa'] : t['en']) ?? o;
  }

  /// Feste Übung ([uebungFest]): die Übung selbst (Grammatik-Modell, Ansicht
  /// UebungKarte). Dann gelten [frage]/[antwort]/[optionen] nicht.
  final GrammatikUebung? fest;

  /// Karte, deren Stand bewertet wird.
  final String wortId;
  final String uebung;

  /// Deutscher Text der Frage («sich freuen ___»).
  final String frage;

  /// Situationshinweis (fa/en) oder Wortart der gesuchten Form.
  final Map<String, String>? hinweis;
  final String antwort;
  final List<String> optionen;

  /// Bei familie_formen: id der gezeigten Karte.
  final String? gezeigt;

  /// Bausteine zum Ordnen («چیدن تکه‌ها»): angetippt in Reihenfolge,
  /// mit Leerzeichen verbunden ⇒ muss [antwort] ergeben.
  final List<String> bausteine;

  /// Weitere richtige Schreibweisen (sodass / so dass, je … desto / umso).
  final List<String> auchRichtig;

  /// Karte zum Aufdecken (Lukas 2026-12-17, «معنی برعکس»): Vorderseite =
  /// [hinweis], Rückseite = [antwort]; der Nutzer sagt selbst «بلدم» /
  /// «بلد نیستم» — keine Eingabe. Nie in der Prüfung (keine Bewertung).
  final bool aufdecken;

  bool get ordnen => fest == null && bausteine.isNotEmpty;
  bool get schreiben =>
      fest == null && optionen.isEmpty && bausteine.isEmpty && !aufdecken;

  /// Genau wie gespeichert — nur Leerzeichen (am Rand, doppelt) und «…»
  /// zählen nicht («entweder oder» = «entweder … oder»).
  bool richtig(String eingabe) {
    if (teilAntworten.isNotEmpty) {
      final teile = eingabe.split('\n');
      if (teile.length != teilAntworten.length) return false;
      for (var i = 0; i < teile.length; i++) {
        final t = _glatt(teile[i]);
        final auch = i < teilAuchRichtig.length ? teilAuchRichtig[i] : const [];
        if (t != _glatt(teilAntworten[i]) &&
            !auch.any((a) => _glatt(a) == t)) {
          return false;
        }
      }
      return true;
    }
    final e = _glatt(eingabe);
    return e == _glatt(antwort) || auchRichtig.any((a) => _glatt(a) == e);
  }

  static String _glatt(String s) => s
      .replaceAll('…', ' ')
      .replaceAll('...', ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}

int _woerter(String s) =>
    s.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;

String _faZahl(int n) =>
    '$n'.split('').map((c) => '۰۱۲۳۴۵۶۷۸۹'[int.parse(c)]).join();

/// «فقط جای خالی — n کلمه».
Map<String, String> formWoerter(int n) => {
  'fa': 'فقط جای خالی — ${n == 1 ? 'یک' : _faZahl(n)} کلمه',
  'en': 'Only the gap — ${n == 1 ? 'one word' : '$n words'}',
};

/// Bausteine von [uebungForm].
const _formTeile = {
  'artikel': ('آرتیکل', 'article'),
  'nomen': ('اسم', 'noun'),
  'verb': ('فعل', 'verb'),
  'infinitiv': ('مصدر کامل', 'full infinitive'),
  'adjektiv': ('صفت', 'adjective'),
  'praep': ('حرف اضافه', 'preposition'),
  'sich': ('sich', 'sich'),
  'hilfsverb': ('فعل کمکی (hat/ist)', 'auxiliary (hat/ist)'),
  'zusatz': ('تکه‌ی جداشده', 'separable part'),
  'konnektor': ('کلمه‌ی ربط', 'connector'),
};

/// Form der Antwort aus Bausteinen, z. B. ['artikel', 'nomen', 'praep'] ⇒
/// «بنویس: آرتیکل + اسم + حرف اضافه». [nur] ⇒ «فقط …» (ein Baustein).
Map<String, String> uebungForm(List<String> teile) {
  final fa = [for (final t in teile) _formTeile[t]!.$1];
  final en = [for (final t in teile) _formTeile[t]!.$2];
  if (teile.length == 1) return {'fa': 'فقط ${fa.first}', 'en': 'Only the ${en.first}'};
  return {'fa': 'بنویس: ${fa.join(' + ')}', 'en': 'Write: ${en.join(' + ')}'};
}

const _formArtikel = {'der', 'die', 'das'};
const _formPraep = {
  'an', 'auf', 'aus', 'bei', 'für', 'gegen', 'in', 'mit', 'nach', 'über',
  'um', 'unter', 'von', 'vor', 'zu', 'gegenüber', 'zwischen', 'durch',
  'ohne', 'hinter', 'neben', 'als',
};

/// Wort mit Präposition (Decks ① ②, Familie): Artikel, sich und
/// Präposition so, wie sie in der Antwort stehen («die Arbeit an» ⇒
/// آرتیکل + اسم + حرف اضافه).
Map<String, String> formWortMitPraep(String wortart, String antwort) {
  final w = antwort.trim().split(RegExp(r'\s+'));
  return uebungForm([
    if (w.first == 'sich') 'sich',
    if (_formArtikel.contains(w.first)) 'artikel',
    switch (wortart) {
      'nomen' => 'nomen',
      'adjektiv' => 'adjektiv',
      _ => 'verb',
    },
    if (w.length > 1 && _formPraep.contains(w.last)) 'praep',
  ]);
}

/// Verbform (Deck ⑥): Hilfsverb? Verb, abgetrennter Teil? («ist
/// abgefahren» ⇒ فعل کمکی + فعل · «fuhr ab» ⇒ فعل + تکه‌ی جداشده).
Map<String, String> formVerb(String antwort) {
  final w = antwort.trim().split(RegExp(r'\s+'));
  final hilf = w.length > 1 && const {'hat', 'ist'}.contains(w.first);
  final rest = hilf ? w.length - 1 : w.length;
  return uebungForm([
    if (hilf) 'hilfsverb',
    'verb',
    if (rest > 1) 'zusatz',
  ]);
}

Map<String, dynamic>? _pk(Map<String, dynamic> e) {
  final pk = e['praep_karte'];
  return pk is Map ? pk.cast<String, dynamic>() : null;
}

/// Andere Präpositionskarten derselben Mutter mit ANDERER Wortart
/// (die Formen, nach denen familie_formen fragen kann).
List<Map<String, dynamic>> _geschwister(
    Map<String, dynamic> e, Map<String, Map<String, dynamic>> byId) {
  final mutter = byId[e['uebersicht_id'] as String? ?? ''];
  if (mutter == null) return const [];
  return [
    for (final id in (mutter['bedeutungen_ids'] as List?) ?? const [])
      if (byId[id] case final g?)
        if (g['id'] != e['id'] &&
            g['wortart'] != e['wortart'] &&
            _pk(g) != null &&
            wortartReihe.contains(g['wortart']))
          g,
  ];
}

/// Geschwister mit DERSELBEN Präposition (Lukas 2026-12-07: «die Freude
/// über» ⇒ «sich freuen über», nie «sich freuen auf»).
List<Map<String, dynamic>> _geschwisterGleichePraep(
        Map<String, dynamic> e, Map<String, Map<String, dynamic>> byId) =>
    [
      for (final g in _geschwister(e, byId))
        if (_pk(g)!['praeposition'] == _pk(e)!['praeposition'] &&
            // gleich geschrieben (das Vertrauen in ⇒ vertrauen in) ⇒ die
            // Antwort stünde in der Frage — keine Frage.
            _kern(g) != _kern(e))
          g,
    ];

/// Wort ohne Artikel/«sich», klein («das Vertrauen in» ⇒ «vertrauen in»).
String _kern(Map<String, dynamic> e) => '${e['wort']}'
    .replaceFirst(RegExp(r'^(der|die|das|sich) '), '')
    .toLowerCase()
    .trim();

/// Hinweis in der Frage (Lukas 2026-12-07): bei Wörtern mit mehreren
/// Präpositionen wären sonst mehrere Antworten richtig («arbeiten ___»: an /
/// bei / mit). Daher zuerst die Übersetzung des Deck-Satzes der Karte
/// («او روی یک پروژه جدید کار می‌کند»), sonst der Situationshinweis der
/// Vorderseite (Regel 28), sonst die Bedeutung.
Map<String, String>? _bedeutungHinweis(Map<String, dynamic> e) {
  final l = e['luecke'];
  final lu = l is Map ? l['uebersetzung'] : null;
  if (lu is Map && lu['fa'] is String && lu['en'] is String) {
    return {'fa': lu['fa'] as String, 'en': lu['en'] as String};
  }
  final hv = e['hinweis_vorne'];
  if (hv is Map && hv['fa'] is String && hv['en'] is String) {
    return {'fa': hv['fa'] as String, 'en': hv['en'] as String};
  }
  final u = (e['uebersetzung'] as Map?) ?? const {};
  String erst(Object? x) =>
      x is List && x.isNotEmpty ? '${x.first}' : (x is String ? x : '');
  final fa = erst(u['fa']), en = erst(u['en']);
  if (fa.isEmpty && en.isEmpty) return null;
  return {'fa': fa, 'en': en};
}

/// Gibt es für diese Karte eine Frage dieser Übung?
bool uebungPasst(String uebung, Map<String, dynamic>? e,
    Map<String, Map<String, dynamic>> byId) {
  if (e == null || uebung == uebungFest) return false;
  if (uebungenKasus.contains(uebung)) return kasusUebungPasst(uebung, e, byId);
  if (uebungenReflexiv.contains(uebung)) {
    return reflUebungPasst(uebung, e, byId);
  }
  if (uebungenTrennbar.contains(uebung)) {
    return trennUebungPasst(uebung, e, byId);
  }
  if (uebungenUnregelm.contains(uebung)) {
    return unregelmUebungPasst(uebung, e, byId);
  }
  if (uebungenModal.contains(uebung)) {
    return modalUebungPasst(uebung, e, byId);
  }
  if (uebungenKonnektoren.contains(uebung)) {
    return konnektorUebungPasst(uebung, e, byId);
  }
  if (uebungenNva.contains(uebung)) return nvaUebungPasst(uebung, e, byId);
  if (uebungenVp.contains(uebung)) return vpUebungPasst(uebung, e, byId);
  if (uebungenDa.contains(uebung)) return daUebungPasst(uebung, e, byId);
  if (uebungenRefl2.contains(uebung)) {
    return refl2UebungPasst(uebung, e, byId);
  }
  if (uebungenTrenn2.contains(uebung)) {
    return trenn2UebungPasst(uebung, e, byId);
  }
  if (uebungenUnr2.contains(uebung)) return unr2UebungPasst(uebung, e, byId);
  if (uebungenZv.contains(uebung)) return zvUebungPasst(uebung, e, byId);
  if (uebungenMd.contains(uebung)) return mdUebungPasst(uebung, e, byId);
  if (uebungenNvv.contains(uebung)) return nvvUebungPasst(uebung, e, byId);
  if (uebungenRm.contains(uebung)) return rmUebungPasst(uebung, e, byId);
  final pk = _pk(e);
  if (pk == null) return false;
  return switch (uebung) {
    uebungPraeposition => true,
    uebungKasus => pk['kasus'] == 'akkusativ' || pk['kasus'] == 'dativ',
    uebungFragewort => pk['frage_sache'] is String,
    uebungFamilieFormen => _geschwisterGleichePraep(e, byId).isNotEmpty,
    uebungFamilieLuecke =>
      e['luecke'] is Map && _geschwister(e, byId).isNotEmpty,
    _ => false,
  };
}

List<String> _mitAblenkern(
    String richtig, Iterable<String> pool, Set<String> verboten, Random r) {
  final kandidaten = [
    for (final p in pool)
      if (p != richtig && !verboten.contains(p)) p
  ]..shuffle(r);
  return [richtig, ...kandidaten.take(3)]..shuffle(r);
}

/// Baut die Frage — Baustein von [uebungKarte]; die App ruft immer
/// [uebungKarte]. [schreiben] gibt es nur noch für Tests der getippten
/// Variante. [pool] wird nicht mehr gebraucht. null ⇒ passt nicht.
UebungFrage? uebungFrage(
  String uebung,
  Map<String, dynamic> e,
  Map<String, Map<String, dynamic>> byId, {
  required bool schreiben,
  Random? zufall,
  Iterable<Map<String, dynamic>> pool = const [],
}) {
  if (!uebungPasst(uebung, e, byId)) return null;
  final r = zufall ?? Random();
  if (uebungenKasus.contains(uebung)) {
    return kasusUebungFrage(uebung, e, byId, schreiben: schreiben, zufall: r);
  }
  if (uebungenReflexiv.contains(uebung)) {
    return reflUebungFrage(uebung, e, byId, schreiben: schreiben, zufall: r);
  }
  if (uebungenTrennbar.contains(uebung)) {
    return trennUebungFrage(uebung, e, byId, schreiben: schreiben, zufall: r);
  }
  if (uebungenUnregelm.contains(uebung)) {
    return unregelmUebungFrage(uebung, e, byId,
        schreiben: schreiben, zufall: r);
  }
  if (uebungenModal.contains(uebung)) {
    return modalUebungFrage(uebung, e, byId,
        schreiben: schreiben, zufall: r);
  }
  if (uebungenKonnektoren.contains(uebung)) {
    return konnektorUebungFrage(uebung, e, byId,
        schreiben: schreiben, zufall: r);
  }
  if (uebungenNva.contains(uebung)) {
    return nvaUebungFrage(uebung, e, byId, zufall: r);
  }
  if (uebungenVp.contains(uebung)) {
    return vpUebungFrage(uebung, e, byId, zufall: r);
  }
  if (uebungenDa.contains(uebung)) {
    return daUebungFrage(uebung, e, byId, zufall: r);
  }
  if (uebungenRefl2.contains(uebung)) {
    return refl2UebungFrage(uebung, e, byId, zufall: r);
  }
  if (uebungenTrenn2.contains(uebung)) {
    return trenn2UebungFrage(uebung, e, byId, zufall: r);
  }
  if (uebungenUnr2.contains(uebung)) {
    return unr2UebungFrage(uebung, e, byId, zufall: r);
  }
  if (uebungenMd.contains(uebung)) {
    return mdUebungFrage(uebung, e, byId, zufall: r);
  }
  if (uebungenNvv.contains(uebung)) {
    return nvvUebungFrage(uebung, e, byId, zufall: r);
  }
  if (uebungenRm.contains(uebung)) {
    return rmUebungFrage(uebung, e, byId, zufall: r);
  }
  if (uebungenZv.contains(uebung)) {
    return zvUebungFrage(uebung, e, byId, zufall: r);
  }
  final pk = _pk(e)!;
  final id = e['id'] as String;
  final ohne = pk['ohne_praeposition'] as String;
  final praep = pk['praeposition'] as String;
  final hinweis = _bedeutungHinweis(e);

  // Präpositionen der Schwesterkarten mit gleicher Vorderseite und die aus
  // «auch_richtig» wären ebenfalls «richtig» — nie als Ablenker.
  final auchRichtig = [
    for (final p in (pk['auch_richtig'] as List?) ?? const []) '$p',
  ];
  Set<String> gleicheVorderseite() => {
        ...auchRichtig,
        for (final g in byId.values)
          if (_pk(g) case final p?)
            if (p['ohne_praeposition'] == ohne && g['id'] != id)
              p['praeposition'] as String,
      };

  switch (uebung) {
    case uebungPraeposition:
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: '$ohne ___',
        hinweis: hinweis,
        antwort: praep,
        optionen: schreiben
            ? const []
            : _mitAblenkern(praep, _praepositionen, gleicheVorderseite(), r),
      );
    case uebungKasus:
      final k = _kasusText[pk['kasus']]!;
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: '$ohne $praep + ___',
        hinweis: hinweis,
        antwort: k,
        optionen: const ['Akkusativ', 'Dativ'],
      );
    case uebungFragewort:
      // Lukas 2026-12-07: «aufhören mit — Worauf/Worüber/Womit» verrät die
      // Antwort. Die Präposition steht daher NICHT in der Frage — nur das
      // Wort ohne Präposition + Bedeutung als Hinweis; die Optionen sind
      // Fragewörter anderer Präpositionen (nie die einer Schwesterkarte mit
      // gleicher Vorderseite — sie wären auch richtig).
      final person = pk['frage_person'];
      final nachPerson = person is String && r.nextBool();
      final feld = nachPerson ? 'frage_person' : 'frage_sache';
      final antwort = pk[feld] as String;
      final verboten = {
        for (final g in byId.values)
          if (_pk(g) case final p?)
            if (p['ohne_praeposition'] == ohne && g['id'] != id)
              if (p[feld] case final String w) w,
        for (final p in auchRichtig)
          for (final g in byId.values)
            if (_pk(g) case final q?)
              if (q['praeposition'] == p)
                if (q[feld] case final String w) w,
      };
      final alle = {
        for (final g in byId.values)
          if (_pk(g) case final p?)
            if (p[feld] case final String w) w,
      };
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: '$ohne — ${nachPerson ? '👤' : '📦'} ___?',
        hinweis: {
          'fa': '${hinweis?['fa'] ?? ''} · '
              '${nachPerson ? 'سؤال برای شخص' : 'سؤال برای چیز'}',
          'en': '${hinweis?['en'] ?? ''} · '
              '${nachPerson ? 'question about a person' : 'question about a thing'}',
        },
        antwort: antwort,
        optionen:
            schreiben ? const [] : _mitAblenkern(antwort, alle, verboten, r),
      );
    case uebungFamilieFormen:
      // Gezeigt: eine Form der Familie MIT DERSELBEN Präposition; gefragt:
      // DIESE Karte (ihr Stand). Immer getippt (uebungenImmerSchreiben).
      final gez = (_geschwisterGleichePraep(e, byId)..shuffle(r)).first;
      final art = e['wortart'] as String;
      final antwort = e['wort'] as String;
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: '${gez['wort']}  ⇒  ${_artName[art]} ?',
        hinweis: {'fa': _artFa[art]!, 'en': _artName[art]!},
        antwort: antwort,
        form: formWortMitPraep(art, antwort),
        gezeigt: gez['id'] as String,
        // immer getippt (uebungenImmerSchreiben)
      );
    case uebungFamilieLuecke:
      // Lukas 2026-12-07: «Die Arbeit an ⇒ Verb · Er ___ bei …» verriet das
      // Wort. Jetzt: nur der Satz mit Lücke + Wortart + Bedeutung der Karte
      // als Hinweis; getippt, genau wie im Satz.
      final art = e['wortart'] as String;
      final l = (e['luecke'] as Map).cast<String, dynamic>();
      final bed = _bedeutungHinweis(e);
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: '${_artName[art]} ?\n\n${l['satz']}',
        hinweis: {
          'fa': '${_artFa[art]!} · ${bed?['fa'] ?? ''}',
          'en': '${_artName[art]!} · ${bed?['en'] ?? ''}',
        },
        antwort: l['antwort'] as String,
      );
  }
  return null;
}

const _artName = {'verb': 'Verb', 'nomen': 'Nomen', 'adjektiv': 'Adjektiv'};
const _artFa = {'verb': 'فعل', 'nomen': 'اسم', 'adjektiv': 'صفت'};
