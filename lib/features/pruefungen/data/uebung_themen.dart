// FILE: lib/features/pruefungen/data/uebung_themen.dart
// PHASE: Struktur Grammatik/Übungen, Stufe 3 «تمرین دک‌ها: موضوع و پوشه»
//        (docs/zukunft/STRUKTUR_GRAMMATIK_UEBUNGEN.md, Punkt 6)
// PURPOSE: DIE eine Stelle für das Thema (Dativ, Perfekt, Satzbau …) einer
//          Wort-Übung. Das Thema gehört zu dem, was die Übung wirklich übt,
//          nicht zu allem, was die Karte sonst noch ist: «helfen» liegt in
//          zwei Decks, aber «haben oder sein?» ist keine Dativ-Übung.
//          Drei Quellen, zusammen:
//          1. [uebungArtThemen]: fest je Übungsart — JEDE Art steht hier;
//          2. Karte: Kasus ihres Verbs ([_mitKasus]), Bedeutung ihres
//             Konnektors ([_mitKonnektor]);
//          3. Frage: Zeit oder Bauform, die in der Aufgabe STEHT
//             ([uebungenThemaAusFrage]) — die Fragen haben eine feste Form,
//             darum rechnet das Werkzeug sie beim Bauen
//             (uebung_tabelle.dart), nie die App beim Start.
//          Nie raten: steht es nicht da, fehlt das Thema. Verrät ein Thema
//          die Antwort («Welcher Kasus?», «Welche Gruppe?»), stehen dort
//          alle zur Wahl stehenden Themen bzw. keins.
//          ids aus `schlagwoerter` in grammatik_katalog.json.
//          Reines Dart — test/uebung_themen_test.dart.
import '../../leitner/data/uebung_fragen.dart';

const _alleKasus = ['akkusativ', 'dativ'];

/// Feste Themen je Übungsart. Eine neue Art ohne Eintrag macht den Wächter
/// rot; eine leere Liste ⇒ das Thema kommt aus Karte oder Frage.
const uebungArtThemen = <String, List<String>>{
  // Verben, Nomen, Adjektive mit Präposition
  'praep_praeposition': ['verb_praeposition', 'praepositionen'],
  'praep_kasus': ['verb_praeposition', 'praepositionen', ..._alleKasus],
  'praep_fragewort': ['verb_praeposition', 'fragen'],
  'familie_formen': ['verb_praeposition', 'nomen'],
  'familie_luecke': ['verb_praeposition', 'nomen'],
  'nva_schreiben': ['verb_praeposition'],
  'nva_bedeutung': ['verb_praeposition'],
  'nva_umgekehrt': ['verb_praeposition'],
  'nva_wahl_wort': ['verb_praeposition', 'nomen'],
  'nva_wahl_praep': ['verb_praeposition', 'praepositionen'],
  'nva_formen': ['verb_praeposition', 'nomen'],
  'vp_wahl_verb': ['verb_praeposition'],
  'vp_satz': ['verb_praeposition'],
  'vp_da': ['verb_praeposition'],
  'vp_unterschied': ['verb_praeposition', 'praepositionen'],
  'vp_fest': ['verb_praeposition', 'praepositionen'],
  // Dativ und Akkusativ
  'kasus_typ': _alleKasus,
  'kasus_artikel': ['artikel'],
  'kasus_pronomen': ['pronomen'],
  'kasus_stellung': ['satzbau'],
  'stammformen': [],
  'da_rolle': ['nominativ', ..._alleKasus],
  'da_begleiter': ['artikel'],
  'da_wahl_form': ['artikel', 'adjektive'],
  'da_adjektiv': ['adjektive'],
  'da_pronomen': ['pronomen'],
  'da_verbform': [],
  'da_wahl_verb': [],
  'da_bedeutung': [],
  'da_satz': ['artikel', 'adjektive'],
  'da_akk_frage': ['akkusativ', 'fragen'],
  // Reflexivverben
  'refl_pronomen': ['reflexiv', 'pronomen'],
  'refl_kasus': ['reflexiv', 'pronomen', ..._alleKasus],
  'refl_mit_ohne': ['reflexiv'],
  'refl_stammformen': ['reflexiv'],
  'refl2_pronomen': ['reflexiv', 'pronomen'],
  'refl2_verbform': ['reflexiv'],
  'refl2_praep': ['reflexiv', 'verb_praeposition', 'praepositionen'],
  'refl2_teil': ['reflexiv', 'trennbar'],
  'refl2_mit_ohne': ['reflexiv'],
  'refl2_kontrast': ['reflexiv', 'pronomen'],
  'refl2_bedeutung': ['reflexiv'],
  'refl2_satz': ['reflexiv'],
  'refl2_person': ['reflexiv', 'pronomen'],
  'refl2_fehler': ['reflexiv'],
  'refl2_ordnen': ['reflexiv', 'satzbau'],
  // Trennbare und untrennbare Verben
  'trenn_art': ['trennbar'],
  'trenn_satz': ['trennbar'],
  'trenn_partizip': ['trennbar', 'perfekt'],
  'trenn_zu': ['trennbar', 'infinitiv'],
  'trenn_grundverb': ['trennbar'],
  'trenn_stammformen': ['trennbar'],
  'trenn2_bedeutung': ['trennbar'],
  'trenn2_satz': ['trennbar'],
  'trenn2_schreiben': ['trennbar'],
  'trenn2_verbform': ['trennbar'],
  'trenn2_stelle': ['trennbar', 'satzbau'],
  'trenn2_umbau': ['trennbar'],
  'trenn2_fehler': ['trennbar'],
  'trenn2_doppel': ['trennbar'],
  'trenn2_ordnen': ['trennbar', 'satzbau'],
  // Unregelmäßige Verben
  'unregelm_formen': ['unregelmaessig'],
  'unregelm_infinitiv': ['unregelmaessig', 'perfekt'],
  'unregelm_hilfsverb': ['unregelmaessig', 'perfekt'],
  'unregelm_praesens': ['unregelmaessig', 'praesens'],
  'unregelm_ablaut': ['unregelmaessig', 'praeteritum', 'perfekt'],
  'unregelm_satz': ['unregelmaessig'],
  'unr2_schreiben': ['unregelmaessig'],
  'unr2_bedeutung': ['unregelmaessig'],
  'unr2_satz': ['unregelmaessig'],
  'unr2_zeit': ['unregelmaessig'],
  'unr2_person': ['unregelmaessig'],
  'unr2_hilfsverb': ['unregelmaessig'],
  'unr2_hilfs_k2': ['unregelmaessig', 'konjunktiv_2'],
  'unr2_hilfs_k1': ['unregelmaessig', 'konjunktiv_1'],
  'unr2_tabelle': ['unregelmaessig', 'praeteritum'],
  'unr2_falle': ['unregelmaessig'],
  'unr2_imperativ': ['unregelmaessig', 'imperativ'],
  'unr2_ordnen': ['unregelmaessig', 'satzbau'],
  // Positionsverben
  'zv_wahl': ['positionsverben', 'wechselpraepositionen'],
  'zv_partizip': ['positionsverben', 'perfekt'],
  'zv_hilfsverb': ['positionsverben'],
  'zv_kasus': [
    'positionsverben', 'wechselpraepositionen', 'artikel', ..._alleKasus, //
  ],
  'zv_satz': ['positionsverben', 'wechselpraepositionen'],
  'zv_umbau': ['positionsverben', 'wechselpraepositionen', ..._alleKasus],
  'zv_fehler': ['positionsverben', 'wechselpraepositionen'],
  'zv_bedeutung': ['positionsverben', 'wechselpraepositionen'],
  'zv_ordnen': ['positionsverben', 'wechselpraepositionen', 'satzbau'],
  'zv_schreiben': ['positionsverben'],
  'zv_formen': ['positionsverben', 'praesens', 'praeteritum', 'perfekt'],
  // Modalverben
  'modal_wahl': ['modalverben'],
  'modal_konjugation': ['modalverben'],
  'modal_bedeutung': ['modalverben'],
  'modal_stellung': ['modalverben', 'satzbau'],
  'modal_perfekt': ['modalverben', 'perfekt'],
  'modal_hoeflich': ['modalverben', 'konjunktiv_2'],
  'md_bedeutung': ['modalverben'],
  'md_umgekehrt': ['modalverben'],
  'md_satz': ['modalverben'],
  'md_modal': ['modalverben'],
  'md_zeit': ['modalverben'],
  'md_person': ['modalverben'],
  'md_vollverb': ['modalverben'],
  'md_zu': ['modalverben', 'infinitiv'],
  'md_gebrauch': ['modalverben'],
  'md_umschreibung': ['modalverben'],
  'md_fehler': ['modalverben'],
  'md_ordnen': ['modalverben', 'satzbau'],
  // Satzkonnektoren
  'konn_umgekehrt': ['konnektoren'],
  'konn_schreiben': ['konnektoren'],
  'konn_luecke': ['konnektoren'],
  'konn_satzbau': ['konnektoren', 'satzbau'],
  'konn_verbstelle': ['konnektoren', 'satzbau'],
  'konn_stellung': ['konnektoren', 'satzbau'],
  'konn_bausteine': ['konnektoren', 'satzbau'],
  'konn_umformung': ['konnektoren'],
  'konn_zweiteilig': ['konnektoren'],
  'konn_kasus': ['konnektoren', 'praepositionen', ..._alleKasus, 'genitiv'],
  'konn_artikel': ['konnektoren', 'praepositionen', 'artikel'],
  'konn_verwechsel': ['konnektoren'],
  'konn_gruppe': ['konnektoren'],
  // Nomen-Verb-Verbindungen
  'nvv2_nomen': ['nvv'],
  'nvv2_verb': ['nvv'],
  'nvv2_praep_da': ['nvv', 'praepositionen'],
  'nvv2_praep': ['nvv', 'praepositionen'],
  'nvv2_sich': ['nvv', 'reflexiv', 'pronomen'],
  'nvv2_bedeutung': ['nvv'],
  'nvv2_satz': ['nvv'],
  'nvv2_schreiben': ['nvv'],
  'nvv2_zeit': ['nvv'],
  'nvv2_umformen': ['nvv'],
  'nvv2_paar': ['nvv'],
  'nvv2_wahl_verb': ['nvv'],
  'nvv2_artikel': ['nvv', 'artikel'],
  'nvv2_fehler': ['nvv'],
  'nvv2_ordnen': ['nvv', 'satzbau'],
  // Redemittel
  'rm_bedeutung': ['redemittel'],
  'rm_umgekehrt': ['redemittel'],
  'rm_funktion': ['redemittel'],
  'rm_situation': ['redemittel'],
  'rm_buchstaben': ['redemittel'],
  'rm_luecke': ['redemittel'],
  'rm_anfang': ['redemittel'],
  'rm_mitte': ['redemittel'],
  'rm_ende': ['redemittel'],
  'rm_praep': ['redemittel', 'praepositionen'],
  'rm_schreiben': ['redemittel'],
  'rm_struktur': ['redemittel', 'satzbau'],
  'rm_weiter': ['redemittel'],
  'rm_verb': ['redemittel'],
  'rm_artikel': ['redemittel', 'artikel'],
  'rm_fehler': ['redemittel'],
  'rm_bau': ['redemittel', 'satzbau'],
  'rm_umform': ['redemittel'],
  'rm_ordnen': ['redemittel', 'satzbau'],
};

/// Arten, in denen der Kasus des Verbs der Karte geübt wird.
const _mitKasus = {
  'kasus_artikel', 'kasus_pronomen', 'kasus_stellung', 'da_begleiter', //
  'da_wahl_form', 'da_adjektiv', 'da_pronomen', 'da_verbform', 'da_wahl_verb',
  'da_bedeutung', 'da_satz', 'stammformen', 'nva_umgekehrt',
};

/// Arten, in denen Bedeutung und Art des Konnektors geübt werden — nicht
/// `konn_gruppe` und `konn_stellung`: dort wäre das Thema die Antwort.
const _mitKonnektor = {
  'konn_umgekehrt', 'konn_schreiben', 'konn_luecke', 'konn_satzbau', //
  'konn_verbstelle', 'konn_bausteine', 'konn_umformung', 'konn_zweiteilig',
  'konn_artikel', 'konn_kasus', 'konn_verwechsel',
};

/// Arten, deren Aufgabe eine Zeit, einen Kasus oder eine Bauform nennt.
/// true = sie steht in der Frage selbst («fahren — Präteritum — ihr»),
/// false = im Hinweis («… · Perfekt»).
const uebungenThemaAusFrage = <String, bool>{
  'stammformen': true,
  'refl_stammformen': true,
  'trenn_stammformen': true,
  'unregelm_formen': true,
  'unr2_person': true,
  'unr2_falle': true,
  'modal_konjugation': true,
  'da_verbform': false,
  'da_satz': false,
  'refl2_verbform': false,
  'refl2_satz': false,
  'trenn2_satz': false,
  'trenn2_verbform': false,
  'trenn2_umbau': false,
  'unr2_satz': false,
  'unr2_zeit': false,
  'unr2_hilfsverb': false,
  'zv_satz': false,
  'zv_hilfsverb': false,
  'md_satz': false,
  'md_modal': false,
  'md_zeit': false,
  'md_umschreibung': false,
  'nvv2_satz': false,
  'nvv2_zeit': false,
  'vp_satz': false,
  'konn_artikel': false,
};

/// So steht es in der Aufgabe ⇒ Thema.
final _ausFrage = <String, RegExp>{
  'praesens': RegExp(r'\bPräsens\b'),
  'praeteritum': RegExp(r'\bPräteritum\b'),
  'perfekt': RegExp(r'\bPerfekt\b'),
  'plusquamperfekt': RegExp(r'\bPlusquamperfekt\b'),
  'futur': RegExp(r'\bFutur\b'),
  'imperativ': RegExp(r'\bImperativ\b'),
  'konjunktiv_2': RegExp(r'\bKonjunktiv II\b'),
  'konjunktiv_1': RegExp(r'\bKonjunktiv I\b'),
  'infinitiv': RegExp(r'\bzu-Infinitiv\b|: with zu\b'),
  'modalverben': RegExp(r': with a modal verb\b'),
  'nebensatz': RegExp(r': subordinate clause\b'),
  'akkusativ': RegExp(r'\bAkkusativ\b'),
  'dativ': RegExp(r'\bDativ\b'),
  'genitiv': RegExp(r'\bGenitiv\b'),
};

/// Themen, die in der Aufgabe [q] stehen (3. Quelle). Bei «A ⇒ B» zählt
/// nur B, die verlangte Form.
Set<String> uebungThemenAusFrage(String uebung, UebungFrage q) {
  final inFrage = uebungenThemaAusFrage[uebung];
  if (inFrage == null) return const {};
  final text = inFrage ? q.frage.split('⇒').last : q.hinweis?['en'] ?? '';
  return {
    for (final MapEntry(:key, :value) in _ausFrage.entries)
      if (value.hasMatch(text)) key,
  };
}

/// Themen, die die KARTE selbst nennt: der Kasus ihres Verbs oder ihrer
/// Präposition.
Set<String> _kasusThemen(Map<String, dynamic>? karte) {
  final kasus = [
    (karte?['praep_karte'] as Map?)?['kasus'],
    (karte?['kasus_karte'] as Map?)?['typ'],
  ].whereType<String>().join(' ');
  return {
    for (final k in const ['akkusativ', 'dativ', 'genitiv'])
      if (kasus.contains(k)) k,
  };
}

const _rolleThema = {
  'causal': 'grund_folge',
  'consecutive': 'grund_folge',
  'concessive': 'gegensatz',
  'adversative': 'gegensatz',
  'conditional': 'bedingung',
};

/// Bedeutung und Art eines Konnektors — nur, was für ALLE seine Bedeutungen
/// gilt (während = Zeit und Gegensatz ⇒ nur Nebensatz).
Set<String> _konnektorThemen(Map<String, dynamic>? karte) {
  final zeilen = (karte?['konnektor'] as List?)?.whereType<Map>() ?? const [];
  Set<String>? gemeinsam;
  for (final z in zeilen) {
    final neben = z['typ'] == 'nebensatz';
    final t = {
      ?_rolleThema[z['rolle']],
      if (neben) 'nebensatz',
      if (neben && z['rolle'] == 'temporal') 'zeitsatz',
      if (z['typ'] == 'relativsatz') 'relativsatz',
      if (z['typ'] == 'praeposition') 'praepositionen',
    };
    gemeinsam = gemeinsam?.intersection(t) ?? t;
  }
  return gemeinsam ?? const {};
}

/// Alle Themen einer Wort-Übung; [ausFrage] = die dritte Quelle, beim Bauen
/// gerechnet ([uebungThemenAusFrage]).
Set<String> uebungThemen(String uebung, Map<String, dynamic>? karte,
        [Iterable<String> ausFrage = const []]) =>
    {
      ...?uebungArtThemen[uebung],
      if (_mitKasus.contains(uebung)) ..._kasusThemen(karte),
      if (_mitKonnektor.contains(uebung)) ..._konnektorThemen(karte),
      ...ausFrage,
    };
