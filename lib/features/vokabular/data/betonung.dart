// FILE: lib/features/vokabular/data/betonung.dart
// PHASE: Wortschatz 4ه — Verben mit Wechselpräfix (Entscheidung Lukas 2026-12-07)
// PURPOSE: Verben, die je nach Bedeutung trennbar ODER untrennbar sind
//          (über-, um-, durch-, unter-, wider-, wieder-, hinter-, voll-):
//          · jede Bedeutung = eigene Karte (Regel 19), die Mutterkarte «الف»
//            zeigt sie in ZWEI Gruppen (trennbar / untrennbar);
//          · jede Karte bekommt einen Betonungshinweis: trennbar ⇒ Betonung
//            auf dem ersten Teil (ÜBER·legen), untrennbar ⇒ auf dem zweiten
//            (über·LEGEN).
//          Nur berechnet (Prompt-Regel 1: keine Darstellung in den Daten) —
//          aus «wort», «trennbar» und (volle Karte) «praefix».
//          Test: test/betonung_test.dart
import 'vokab_index.dart' show vokabIstUebersicht, vokabWechselvorsilben;

/// Vorsilben, die je nach Bedeutung trennbar oder untrennbar sind (Duden) —
/// eine Quelle: vokab_index.dart.
const wechselPraefixe = vokabWechselvorsilben;

class Betonung {
  const Betonung(this.praefix, this.rest, {required this.ersterTeil});

  /// Vorsilbe, wie im Wort geschrieben («über»).
  final String praefix;

  /// Rest des Wortes («legen»).
  final String rest;

  /// true = Betonung auf der Vorsilbe (trennbar).
  final bool ersterTeil;

  /// «ÜBER·legen» bzw. «über·LEGEN».
  String get anzeige => ersterTeil
      ? '${praefix.toUpperCase()}·$rest'
      : '$praefix·${rest.toUpperCase()}';
}

/// Vorsilbe aus [wechselPraefixe] am Wortanfang (ohne «sich »), sonst null.
String? _wechselPraefix(String wort) {
  var w = wort.trim();
  if (w.startsWith('sich ')) w = w.substring(5);
  for (final p in wechselPraefixe) {
    if (w.length > p.length + 1 && w.toLowerCase().startsWith(p)) return p;
  }
  return null;
}

/// Betonung eines Verbs mit Wechselpräfix aus einem Index-Eintrag oder einer
/// vollen Karte. null, wenn kein Verb, «trennbar» unbekannt oder keine
/// Wechselvorsilbe am Anfang. [nurWechsel] = nur, wenn die volle Karte
/// `praefix.wechselpraefix: true` trägt (Wort-Seite einer Karte).
Betonung? betonungVon(Map<String, dynamic> eintrag, {bool nurWechsel = false}) {
  if (eintrag['wortart'] != 'verb') return null;
  final details = eintrag['details'];
  final trennbar = eintrag['trennbar'] ??
      (details is Map ? details['trennbar'] : null);
  if (trennbar is! bool) return null;
  if (nurWechsel) {
    final pf = details is Map ? details['praefix'] : null;
    if (pf is! Map || pf['wechselpraefix'] != true) return null;
  }
  var wort = (eintrag['wort'] as String? ?? '').trim();
  if (wort.startsWith('sich ')) wort = wort.substring(5);
  wort = wort.split(' ').first;
  final p = _wechselPraefix(wort);
  if (p == null) return null;
  return Betonung(wort.substring(0, p.length), wort.substring(p.length),
      ersterTeil: trennbar);
}

/// Die Bedeutungen einer Mutterkarte in zwei Gruppen — NUR wenn darunter
/// Verben mit einer Wechselvorsilbe sind, die einmal trennbar und einmal
/// untrennbar sind (überlegen ↔ überlegen). Sonst null (normales Raster).
/// [rest] = alle übrigen Glieder (Nomen, Präpositionskarten …), in ihrer
/// Reihenfolge — sie stehen unter den beiden Gruppen.
({
  List<Map<String, dynamic>> trennbar,
  List<Map<String, dynamic>> untrennbar,
  List<Map<String, dynamic>> rest,
})? wechselGruppen(List<Map<String, dynamic>> glieder) {
  final t = <Map<String, dynamic>>[];
  final u = <Map<String, dynamic>>[];
  final r = <Map<String, dynamic>>[];
  for (final g in glieder) {
    final b = vokabIstUebersicht(g) ? null : betonungVon(g);
    if (b == null) {
      r.add(g);
    } else {
      (b.ersterTeil ? t : u).add(g);
    }
  }
  if (t.isEmpty || u.isEmpty) return null;
  return (trennbar: t, untrennbar: u, rest: r);
}
