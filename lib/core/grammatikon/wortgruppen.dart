// FILE: lib/core/grammatikon/wortgruppen.dart
// PURPOSE: Geschlossene Wortgruppen für die Symbole (Lukas 2026-12-28,
//          docs/zukunft/SYMBOLE.md Punkt 5): was die Karte selbst nicht sagt,
//          aber grammatisch feststeht. Reines Dart; nur der
//          GrammatikonResolver liest diese Listen.
//          Test: test/grammatikon_wortschatz_test.dart

/// Adverbien, die zwei Sätze verbinden (deshalb, trotzdem …). Je Karte, nicht
/// je Wort: «danach» verbindet, «danach³» (= demgemäß) nicht.
/// Grundstock = die Adverbien des Decks Satzkonnektoren mit Inversion; dazu
/// Karten, deren Beispielsätze dieselbe Stellung zeigen.
/// «nämlich» fehlt mit Absicht: es steht nie am Satzanfang.
const Set<String> konjunktionaladverbKarten = {
  // Folge
  'adverb_deshalb', 'adverb_deswegen', 'adverb_daher_3', 'adverb_darum_3',
  'adverb_also', 'adverb_folglich', 'adverb_infolgedessen', 'adverb_somit',
  'adverb_demzufolge', 'adverb_demnach', 'adverb_demgemaess',
  'adverb_mithin', 'adverb_daraufhin', 'adverb_damit_2', 'adverb_dadurch_2',
  // Gegensatz, Einschränkung
  'adverb_trotzdem', 'adverb_dennoch', 'adverb_jedoch', 'adverb_gleichwohl',
  'adverb_nichtsdestotrotz', 'adverb_allerdings', 'adverb_freilich',
  'adverb_dagegen_3', 'adverb_demgegenueber', 'adverb_indessen_2',
  'adverb_vielmehr', 'adverb_stattdessen', 'adverb_immerhin',
  'adverb_immerhin_2', 'adverb_zumindest', 'adverb_jedenfalls',
  'adverb_dabei_5', 'adverb_einerseits', 'adverb_andererseits',
  // Sonst-Fall, Bedingung
  'adverb_sonst_3', 'adverb_andernfalls', 'adverb_ansonsten_2',
  'adverb_anders_3', 'adverb_dann_2',
  // Zusatz
  'adverb_ausserdem', 'adverb_zudem', 'adverb_darueber_hinaus',
  'adverb_des_weiteren', 'adverb_weiterhin_3', 'adverb_weiters',
  'adverb_ebenfalls', 'adverb_ebenso', 'adverb_dazu', 'adverb_dafuer_4',
  'adverb_dann_3',
  // Zeitfolge
  'adverb_dann', 'adverb_danach', 'adverb_anschliessend', 'adverb_vorher',
  'adverb_zuvor', 'adverb_zuerst', 'adverb_zuletzt', 'adverb_schliesslich',
  'adverb_waehrenddessen', 'adverb_waehrenddem', 'adverb_indessen',
  'adverb_dabei_3',
};

/// Pronomen, die ihr Genus ganz zeigen (er, der, derselbe) ⇒ voll gefärbt.
const Map<String, String> pronomenGenus = {
  'er': 'maskulin',
  'es': 'neutral',
  'der': 'maskulin',
  'derselbe': 'maskulin',
};

/// Pronomen, bei denen nur die Endung das Genus zeigt (dies-er) ⇒ nur die
/// innere Form gefärbt. Alles, was in keiner der beiden Listen steht (ich,
/// man, wer, kein, alle …), zeigt kein Genus und bleibt leer.
const Map<String, String> pronomenEndungGenus = {
  'dieser': 'maskulin',
  'jeder': 'maskulin',
  'jener': 'maskulin',
  'welcher': 'maskulin',
  'alles': 'neutral',
};

/// Sieht wie ein Verb als Nomen aus, ist aber keins (das Fohlen = junges
/// Pferd, nicht «fohlen»).
const Set<String> keinVerbAlsNomen = {'das Fohlen'};
