// X.5 Entscheidung 8c (Lukas 2026-12-07): Prüfung nach Lektionen zu je 20
// Karten, Fragen = dieselben Übungsfragen, immer als Auswahl.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:vox/features/leitner/data/uebung_fragen.dart';
import 'package:vox/features/leitner/data/lektion_pruefung.dart';

Map<String, dynamic> _k(String id, String wort, String praep, String ohne) => {
      'id': id,
      'wortart': 'verb',
      'wort': wort,
      'praep_karte': {
        'praeposition': praep,
        'kasus': 'akkusativ',
        'ohne_praeposition': ohne,
      },
    };

void main() {
  test('Lektionen zu je 20 Karten, Reihenfolge bleibt, letzte kürzer', () {
    final karten = [for (var i = 0; i < 45; i++) 'k$i'];
    final l = lektionenBilden(karten);
    expect(l.map((x) => x.length), [20, 20, 5]);
    expect(l.first.first, 'k0');
    expect(l[1].first, 'k20');
    expect(l.expand((x) => x), karten);
    expect(lektionenBilden(const []), isEmpty);
  });

  // Lukas 2026-12-24: zuerst das Niveau, dann die Lektion.
  test('Lektionen je Niveau: nie gemischt, nichts fehlt, Ordnung A1 … C2', () {
    const stufen = ['c1', 'A2', 'B1', null];
    final niveau = {for (var i = 0; i < 100; i++) 'k$i': stufen[i % 4]};
    final l = lektionenJeNiveau([...niveau.keys], (id) => niveau[id]);
    expect(l.keys, ['A2', 'B1', 'C1', '']);
    for (final e in l.entries) {
      expect(e.value.map((x) => x.length), [20, 5], reason: e.key);
      for (final id in e.value.expand((x) => x)) {
        expect((niveau[id] ?? '').toUpperCase(), e.key);
      }
    }
    expect(l['A2']!.first.take(2), ['k1', 'k5']);
    expect(l.values.expand((x) => x).expand((x) => x).toSet(),
        niveau.keys.toSet());
  });

  test('Schlüssel hin und zurück, alte Ergebnisse bleiben lesbar', () {
    const buch = 'std:buch:verben_mit_praepositionen';
    final s = lektionsSchluessel(buch, 'B1', 3);
    expect(s, '$buch@B1#3');
    expect(lektionAusSchluessel(s),
        (buchDeckId: buch, niveau: 'B1', nummer: 3));
    // bis 2026-12-24 ohne Niveau
    expect(lektionAusSchluessel('$buch#3'),
        (buchDeckId: buch, niveau: null, nummer: 3));
    expect(lektionAusSchluessel('A1'), isNull);
    expect(lektionAusSchluessel('x#0'), isNull);
    expect(lektionAusSchluessel(null), isNull);
  });

  test('Fragen: nur Auswahl, nur Karten der Lektion, jede passende Übung', () {
    final karten = [
      _k('verb_warten_auf', 'warten auf', 'auf', 'warten'),
      _k('verb_denken_an', 'denken an', 'an', 'denken'),
      _k('verb_bitten_um', 'bitten um', 'um', 'bitten'),
    ];
    final byId = {for (final e in karten) e['id'] as String: e};
    final ids = byId.keys.toList();
    expect(ids.every((id) => hatUebung(id, byId)), isTrue);
    expect(hatUebung('gibt_es_nicht', byId), isFalse);

    final f = lektionsFragen(ids, byId, zufall: Random(1));
    expect(f, isNotEmpty);
    // Auswahl — außer Übungen, die immer getippt werden (Lukas 2026-12-07)
    expect(
        f.every((q) =>
            q.optionen.isNotEmpty || uebungenImmerSchreiben.contains(q.uebung)),
        isTrue);
    expect(f.every((q) => ids.contains(q.wortId)), isTrue);
    expect(
        f.every((q) => q.schreiben || q.optionen.contains(q.antwort)), isTrue);
    // je Karte mindestens zwei Übungen (Präposition + Kasus)
    for (final id in ids) {
      expect(f.where((q) => q.wortId == id).length, greaterThanOrEqualTo(2));
    }
  });
}
