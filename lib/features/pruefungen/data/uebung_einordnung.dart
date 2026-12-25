// FILE: lib/features/pruefungen/data/uebung_einordnung.dart
// PHASE: Struktur Grammatik/Übungen, Stufe 1 (Lukas 2026-12-25,
//        docs/zukunft/STRUKTUR_GRAMMATIK_UEBUNGEN.md)
// PURPOSE: Einordnung einer Übung für die Filter «Antwortform», «Bereich»
//          und «Thema» von Prüfungen::Übungen. Reines Dart.
//          Antwortform: steht je Übungsart FEST (jede Karte einer Art hat
//          dieselbe Form) — Wächter: test/uebung_einordnung_test.dart prüft
//          diese Listen an den echten Karten. Neue Übungsart ⇒ hier eintragen,
//          wenn sie nicht «Auswahl» ist.

/// Wie geantwortet wird.
enum UebungForm { wahl, tippen, ordnen }

/// Bereiche (dieselben Namen wie die Ordner im Niveau).
const bereichGrammatik = 'grammatik';
const bereichAuswendig = 'auswendiglernen';
const bereichWoerter = 'woerter';

/// Wert eines einzelnen Decks im Filter «Bereich»: `deck:<Buch-id>`.
const bereichDeckPraefix = 'deck:';
String bereichDeck(String deck) => '$bereichDeckPraefix$deck';

/// Übungsarten, bei denen Kärtchen geordnet werden.
const uebungenOrdnen = {
  'nvv2_ordnen', 'rm_ordnen', 'konn_bausteine', 'konn_satzbau', //
  'trenn2_ordnen', 'unr2_ordnen', 'refl2_ordnen', 'kasus_stellung',
  'modal_stellung', 'md_ordnen', 'zv_ordnen', 'g_wordOrder',
};

/// Übungsarten, die getippt werden.
const uebungenGetippt = {
  'nvv2_nomen', 'nvv2_verb', 'nvv2_praep_da', 'nvv2_praep', 'nvv2_satz', //
  'nvv2_schreiben', 'nvv2_umformen', 'nvv2_zeit', 'rm_buchstaben',
  'rm_luecke', 'rm_anfang', 'rm_ende', 'rm_schreiben', 'rm_verb', 'rm_bau',
  'rm_praep', 'rm_mitte', 'rm_umform', 'konn_umgekehrt', 'konn_schreiben',
  'konn_luecke', 'trenn_satz', 'trenn2_satz', 'trenn2_schreiben',
  'trenn2_verbform', 'trenn2_umbau', 'unregelm_formen',
  'unregelm_infinitiv', 'unregelm_praesens', 'unregelm_satz',
  'unr2_schreiben', 'unr2_satz', 'unr2_zeit', 'unr2_person',
  'unr2_hilfsverb', 'unr2_hilfs_k2', 'unr2_hilfs_k1', 'unr2_tabelle',
  'unr2_imperativ', 'refl_pronomen', 'refl_kasus', 'refl2_pronomen',
  'refl2_verbform', 'refl2_teil', 'refl2_satz', 'refl2_person',
  'nva_schreiben', 'nva_umgekehrt', 'familie_formen', 'familie_luecke',
  'nva_formen', 'vp_satz', 'konn_artikel', 'da_begleiter', 'da_adjektiv',
  'da_pronomen', 'da_verbform', 'da_satz', 'refl2_praep',
  'modal_konjugation', 'modal_perfekt', 'modal_hoeflich', 'md_satz',
  'md_modal', 'md_zeit', 'md_person', 'konn_zweiteilig', 'zv_formen',
  'zv_schreiben', 'zv_kasus', 'zv_satz', 'zv_umbau', 'zv_partizip',
  'zv_hilfsverb', 'nvv2_sich',
  'g_transform',
};

UebungForm uebungFormVon(String uebung) => uebungenOrdnen.contains(uebung)
    ? UebungForm.ordnen
    : uebungenGetippt.contains(uebung)
        ? UebungForm.tippen
        : UebungForm.wahl;

/// Themen, die die KARTE selbst nennt: der Kasus ihres Verbs oder ihrer
/// Präposition (ids aus `schlagwoerter` in grammatik_katalog.json).
Set<String> kasusThemen(Map<String, dynamic>? karte) {
  final kasus = [
    (karte?['praep_karte'] as Map?)?['kasus'],
    (karte?['kasus_karte'] as Map?)?['typ'],
  ].whereType<String>().join(' ');
  return {
    for (final k in const ['akkusativ', 'dativ', 'genitiv'])
      if (kasus.contains(k)) k,
  };
}
