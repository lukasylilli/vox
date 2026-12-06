// Wächter «Auswendiglernen-Karten sind heilig» (R-2.2 Entscheidung 1,
// Lukas 2026-09-22; Wortschatz Schritt 4): kein Text der Deck-Dateien
// darf verschwinden. Werkzeug + Erklärung: tool/auswendig_wache.dart.
import 'package:flutter_test/flutter_test.dart';

import '../tool/auswendig_wache.dart';

void main() {
  test('kein Auswendiglernen-Text ist verschwunden', () {
    final weg = fehlend(ladeBaseline(), aktuelleFingerabdruecke());
    expect(weg, isEmpty,
        reason: 'Verschwundene Texte je Datei: $weg — Auswendiglernen-Inhalte '
            'werden nur erweitert, nie gelöscht oder gekürzt.');
  });

  test('jede Deck-Datei steht in der Baseline', () {
    expect(ladeBaseline().keys.toSet(), containsAll(auswendigDateien));
  });

  test('Fingerabdruck: gleich bei gleichem Text, anders bei Kürzung', () {
    expect(fingerabdruck('Es hängt von dir ab.'),
        fingerabdruck('Es hängt von dir ab.'));
    expect(fingerabdruck('Es hängt von dir ab.'),
        isNot(fingerabdruck('Es hängt von dir')));
    expect(fingerabdruck('x').length, 16);
  });

  test('fehlend() meldet gelöschte, nicht hinzugefügte Texte', () {
    final basis = {
      'a.json': {'1', '2'}
    };
    expect(fehlend(basis, {'a.json': {'1', '2', '3'}}), isEmpty);
    expect(fehlend(basis, {'a.json': {'1'}}), {'a.json': 1});
    expect(fehlend(basis, {}), {'a.json': 2});
  });
}
