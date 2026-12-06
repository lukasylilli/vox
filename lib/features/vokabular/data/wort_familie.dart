// FILE: lib/features/vokabular/data/wort_familie.dart
// PHASE: Wortschatz 4ح — Mutterkarte (Prinzip 9, Lukas 2026-12-06)
// PURPOSE: Reine Helfer für die Lernkarte einer Familienkarte:
//          · vorne NUR das Wort ohne Präposition (+ Situationshinweis, wenn
//            zwei Karten sonst gleich aussähen) — Prompt-Regel 28;
//          · hinten Bedeutung, Präposition + Kasus und die anderen
//            Wortarten derselben Mutterkarte (Verb ⇒ Nomen + Adjektiv …).
//          Nur aus Index-Einträgen (keine volle Karte). test/wort_familie_test.dart
import 'vokab_index.dart' show vokabIstUebersicht;

/// Text vorne auf der Lernkarte: bei einer Präpositionskarte das Wort ohne
/// Präposition («sich freuen»), sonst das Wort.
String vorderseitenWort(Map<String, dynamic> eintrag) {
  final pk = eintrag['praep_karte'];
  if (pk is Map && pk['ohne_praeposition'] is String) {
    return pk['ohne_praeposition'] as String;
  }
  return eintrag['wort'] as String? ?? '';
}

const _kasusKurz = {
  'akkusativ': 'Akk',
  'dativ': 'Dat',
  'genitiv': 'Gen',
  'nominativ': 'Nom',
};

/// «auf + Akk» einer Präpositionskarte, sonst null.
String? praepMuster(Map<String, dynamic> eintrag) {
  final pk = eintrag['praep_karte'];
  if (pk is! Map || pk['praeposition'] is! String) return null;
  final k = _kasusKurz[pk['kasus']];
  return k == null ? pk['praeposition'] as String : '${pk['praeposition']} + $k';
}

/// Situationshinweis vorne in der gewünschten Sprache, sonst null.
String? hinweisVorne(Map<String, dynamic> eintrag, {required bool fa}) {
  final h = eintrag['hinweis_vorne'];
  if (h is! Map) return null;
  final t = h[fa ? 'fa' : 'en'];
  return t is String && t.trim().isNotEmpty ? t : null;
}

const wortartReihe = ['verb', 'nomen', 'adjektiv'];

/// Die ANDEREN Wortarten derselben Mutterkarte (Verb, Nomen, Adjektiv), je
/// Wortart in der Reihenfolge der Mutter. Je Wortart zuerst die
/// Präpositionskarten; gibt es keine, die einfachen Wörter. Leere Map =
/// keine Familie (nur Bedeutungen eines Wortes oder gar keine Mutter).
Map<String, List<Map<String, dynamic>>> familienFormen(
  Map<String, dynamic> eintrag,
  Map<String, Map<String, dynamic>> byId,
) {
  final mutter = byId[eintrag['uebersicht_id'] as String? ?? ''];
  if (mutter == null || !vokabIstUebersicht(mutter)) return const {};
  final eigeneArt = eintrag['wortart'];
  final glieder = [
    for (final id in (mutter['bedeutungen_ids'] as List?) ?? const [])
      if (byId[id] != null && id != eintrag['id']) byId[id]!,
  ];
  final aus = <String, List<Map<String, dynamic>>>{};
  for (final art in wortartReihe) {
    if (art == eigeneArt) continue;
    final mitPraep = [
      for (final g in glieder)
        if (g['wortart'] == art && g['praep_karte'] is Map) g
    ];
    final liste = mitPraep.isNotEmpty
        ? mitPraep
        : [
            for (final g in glieder)
              if (g['wortart'] == art) g
          ];
    if (liste.isNotEmpty) aus[art] = liste;
  }
  return aus;
}
