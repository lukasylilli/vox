// FILE: tool/auswendig_wache.dart
// PHASE: Wortschatz, Schritt 4 (docs/zukunft/UEBUNGEN.md) — Wächter für das
//        feste Gesetz «Auswendiglernen-Karten sind heilig» (R-2.2
//        Entscheidung 1, Lukas 2026-09-22): nichts wird gelöscht oder
//        gekürzt — kein Beispiel, keine Übersetzung, keine Erklärung. Nur
//        Hinzufügen ist erlaubt.
//
// Wie: Für jede Auswendiglernen-Datei wird jeder Text (jeder JSON-String)
//      als kurzer Fingerabdruck in tool/daten/auswendig_baseline.json
//      gespeichert. test/auswendig_wache_test.dart prüft, dass jeder
//      Fingerabdruck noch da ist. Fehlt einer ⇒ CI rot.
//      (Fingerabdruck statt Volltext: 1,3 MB Text würde sonst doppelt im
//      Repo liegen.)
//
//   dart tool/auswendig_wache.dart              # prüfen (wie der Test)
//   dart tool/auswendig_wache.dart --erweitern  # neue Texte in die Baseline
//                                               # aufnehmen — NUR wenn nichts
//                                               # fehlt (die Baseline wächst
//                                               # nur, sie schrumpft nie)
//
// Soll ein Text wirklich ersetzt werden (z. B. Tippfehler), entscheidet
// Lukas — erst dann wird sein Fingerabdruck von Hand aus der Baseline
// entfernt (im selben Commit, mit Begründung in docs/VERLAUF.md).
import 'dart:convert';
import 'dart:io';

/// Dateien der Auswendiglernen-Decks (Daten + Deck-Grammatik), so wie die
/// Deck-Controller sie laden. Neue Decks (L.2d) hier ergänzen.
const auswendigDateien = [
  'assets/data/praepositionen_data.json',
  'assets/data/verb_praep_data.json',
  'assets/data/verb_praep_grammar.json',
  'assets/data/reflexiv_data.json',
  'assets/data/reflexiv_grammar.json',
  'assets/data/dativ_akkusativ_data.json',
  'assets/data/dativ_akkusativ_grammar.json',
  'assets/data/trennbar_data.json',
  'assets/data/trennbar_grammar.json',
  'assets/data/unregelm_verb_data.json',
  'assets/data/unregelm_verb_grammar.json',
  'assets/data/modalverben_data.json',
  'assets/data/modalverben_grammar.json',
  'assets/data/positionsverben_grammar.json',
  'assets/data/konnektoren_data.json',
  'assets/data/konnektoren_rich.json',
  'assets/data/konnektoren_grammar.json',
  'assets/data/nvv_data.json',
  'assets/data/nvv_grammar.json',
  'assets/data/redemittel_goethe_b2.json',
  'assets/data/redemittel_goethe_b2_grammar.json',
  'assets/data/redemittel_oesd_b2.json',
  'assets/data/redemittel_oesd_b2_grammar.json',
  'assets/data/redemittel_oesd_c1.json',
  'assets/data/redemittel_oesd_c1_grammar.json',
  'assets/data/redemittel_1010.json',
];

const baselinePfad = 'tool/daten/auswendig_baseline.json';

/// 16-stelliger Fingerabdruck: zweimal FNV-1a (32 Bit) mit verschiedenen
/// Startwerten über die UTF-8-Bytes. Nur auf der Dart-VM benutzt (Werkzeug
/// und Test), nie im Web.
String fingerabdruck(String text) {
  int fnv(int start) {
    var h = start;
    for (final b in utf8.encode(text)) {
      h = ((h ^ b) * 16777619) & 0xFFFFFFFF;
    }
    return h;
  }

  String hex(int x) => x.toRadixString(16).padLeft(8, '0');
  return hex(fnv(2166136261)) + hex(fnv(0x5bd1e995));
}

/// Alle Texte einer JSON-Struktur (Werte, keine Schlüssel). Leere Texte
/// zählen nicht.
Set<String> texte(dynamic x) {
  final out = <String>{};
  void geh(dynamic v) {
    if (v is String) {
      if (v.trim().isNotEmpty) out.add(v);
    } else if (v is Map) {
      v.values.forEach(geh);
    } else if (v is List) {
      v.forEach(geh);
    }
  }

  geh(x);
  return out;
}

/// Aktuelle Fingerabdrücke je Datei.
Map<String, Set<String>> aktuelleFingerabdruecke() => {
      for (final p in auswendigDateien)
        p: texte(jsonDecode(File(p).readAsStringSync()))
            .map(fingerabdruck)
            .toSet(),
    };

Map<String, Set<String>> ladeBaseline() {
  final d = jsonDecode(File(baselinePfad).readAsStringSync()) as Map;
  return {
    for (final e in (d['dateien'] as Map).entries)
      e.key as String: {for (final h in e.value as List) h as String},
  };
}

/// Datei ⇒ Zahl der verschwundenen Texte (leer = alles gut).
Map<String, int> fehlend(
    Map<String, Set<String>> baseline, Map<String, Set<String>> jetzt) {
  final out = <String, int>{};
  for (final e in baseline.entries) {
    final da = jetzt[e.key];
    final n = da == null ? e.value.length : e.value.difference(da).length;
    if (n > 0) out[e.key] = n;
  }
  return out;
}

void _schreibe(Map<String, Set<String>> m) {
  final sortiert = {
    for (final k in m.keys.toList()..sort()) k: (m[k]!.toList()..sort()),
  };
  File(baselinePfad).writeAsStringSync(
      '${const JsonEncoder.withIndent(' ').convert({
        'hinweis': 'Erzeugt von tool/auswendig_wache.dart — nicht von Hand '
            'ändern. Wächst nur (R-2.2 Entscheidung 1).',
        'dateien': sortiert,
      })}\n');
}

void main(List<String> args) {
  final jetzt = aktuelleFingerabdruecke();
  if (!File(baselinePfad).existsSync()) {
    _schreibe(jetzt);
    print('Baseline neu: ${jetzt.values.fold(0, (a, s) => a + s.length)} '
        'Texte in ${jetzt.length} Dateien.');
    return;
  }
  final basis = ladeBaseline();
  final weg = fehlend(basis, jetzt);
  if (weg.isNotEmpty) {
    for (final e in weg.entries) {
      print('✗ ${e.key}: ${e.value} Text(e) verschwunden');
    }
    print('Auswendiglernen-Texte dürfen nicht gelöscht/gekürzt werden. '
        'Vergleich: git diff -- <Datei>');
    exit(1);
  }
  if (args.contains('--erweitern')) {
    final neu = {
      for (final p in {...basis.keys, ...jetzt.keys})
        p: {...?basis[p], ...?jetzt[p]},
    };
    _schreibe(neu);
    print('Baseline erweitert.');
    return;
  }
  print('✓ Alle Auswendiglernen-Texte sind noch da.');
}
