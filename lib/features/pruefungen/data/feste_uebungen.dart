// FILE: lib/features/pruefungen/data/feste_uebungen.dart
// PHASE: Übungen Stufe 2 «alte Übungen ordnen» (Lukas 2026-12-17)
// PURPOSE: «Feste Übungen» = Übungen OHNE eigene Wortkarte: die Übungen der
//          Grammatik-Lektionen und die früheren Quiz der Decks (NVV, vier
//          Redemittel-Decks). Lukas: «همه Quiz ها وارد مجموعه تمرین بشن،
//          حواست به ساختار و پوشه بندی صحیح باشه».
//          Jede feste Übung hat eine feste Form (wie eine Leitner-Karte) und
//          einen Schlüssel «<quelle>/<id>» (GrammatikUebung.schluessel).
//          Diese Datei beschreibt nur ihre EINORDNUNG — gemeinsam für
//          · Prüfungen::Übungen (uebungen_katalog.dart: Niveau, Thema bzw.
//            Grammatik-Lektion, Übungsart) und
//          · den Leitner (standard_decks.dart): Decks
//              Übungen › <Niveau> › Grammatik › <Lektion>
//              Übungen › <Niveau> › <Deck> › Lektion n   (20 Einträge)
//            (feste Regel Lukas 2026-12-22: immer zuerst das Niveau).
//          Im Leitner haben alle festen Übungen die Übung [uebungFest]
//          (uebung_fragen.dart) — eigener Fortschritt je Schlüssel.
//
// ⚠️ Reines Dart (kein Flutter).

/// Gruppe der Grammatik-Übungen.
const festeGruppeGrammatik = 'grammatik';

/// Die Gruppen fester Übungen in fester Reihenfolge: id → Name (im Leitner
/// und im Filter «Thema»). Die Deck-ids sind dieselben wie im Rest der App
/// (NVV = Buch `nomen_verb_verbindungen`).
const festeGruppen = <String, String>{
  festeGruppeGrammatik: 'Grammatik',
  'nomen_verb_verbindungen': 'Nomen-Verb-Verbindungen',
  'redemittel_goethe_b2': 'Goethe B2 Redemittel',
  'redemittel_oesd_b2': 'ÖSD B2 Redemittel',
  'redemittel_oesd_c1': 'ÖSD C1 Redemittel',
  'redemittel_1010': '1010 Redemittel',
};

/// Eine feste Übung, eingeordnet — in der Reihenfolge ihrer Quelle.
typedef FesteUebungEingabe = ({
  /// «<quelle>/<id>» (GrammatikUebung.schluessel)
  String schluessel,

  /// Schlüssel aus [festeGruppen]
  String gruppe,

  /// Grammatik: Lektion (slug); Deck: ''
  String unter,

  /// Name von [unter] (Titel der Grammatik-Lektion); Deck: ''
  String unterName,

  /// UebungsArt.name
  String art,

  /// a1 … c2
  String niveau,

  /// Wofür die Übung ist — Deck: der Eintrag (Lektionen zu 20 Einträgen);
  /// Grammatik: die Lektion.
  String einheit,

  /// Grammatik: «Lektion n» im Ordner (KatalogEintrag.nummer); Deck: 0
  int nummer,

  /// Grammatik: Platz der Lektion im Katalog — die eine Reihenfolge; Deck: 0
  int platz,

  /// Grammatik: Ordner (KatalogOrdner.id) und sein deutscher Name, z. B.
  /// «Reflexive Verben»; Deck: ''
  String ordner,
  String ordnerName,

  /// Grammatik: Auswendiglernen-Decks (Buch-ids) der Lektion — ihr
  /// Übungs-Knopf zeigt auch diese Übung (Lukas 2026-12-25); Deck: leer.
  List<String> decks,
});

const _niveaus = ['a1', 'a2', 'b1', 'b2', 'c1', 'c2'];

/// Niveau «A1», «b2 » … ⇒ `a1` / `b2`; unbekannt ⇒ ''.
String festesNiveau(String roh) {
  final n = roh.trim().toLowerCase();
  return _niveaus.contains(n) ? n : '';
}

/// Dieselben Übungen, die der Grammatik in der Reihenfolge des Katalogs
/// (sonst bleibt die Reihenfolge der Quelle).
List<FesteUebungEingabe> festeGeordnet(Iterable<FesteUebungEingabe> feste) {
  final liste = feste.indexed.toList()
    ..sort((a, b) {
      final n = a.$2.platz.compareTo(b.$2.platz);
      return n != 0 ? n : a.$1.compareTo(b.$1);
    });
  return [for (final f in liste) f.$2];
}
