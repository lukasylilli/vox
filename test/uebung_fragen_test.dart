// X.5 (Lukas 2026-12-06): die Übungen fragen aus den Daten der Karte;
// Auswahl in Schachtel 1–2, Schreiben ab 3 — genauer Vergleich.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:vox/features/leitner/data/uebung_fragen.dart';

Map<String, dynamic> _k(String id, String art, String wort, String praep,
        String kasus, String ohne,
        {Map<String, String>? hv, String? sache, String? person}) =>
    {
      'id': id,
      'wortart': art,
      'wort': wort,
      'uebersicht_id': 'verb_freuen__alle',
      'praep_karte': {
        'praeposition': praep,
        'kasus': kasus,
        'ohne_praeposition': ohne,
        'frage_sache': ?sache,
        'frage_person': ?person,
      },
      'hinweis_vorne': ?hv,
    };

void main() {
  final auf = _k('verb_sich_freuen_auf', 'verb', 'sich freuen auf', 'auf',
      'akkusativ', 'sich freuen',
      hv: {'fa': 'آینده', 'en': 'future'}, sache: 'worauf', person: 'auf wen');
  final ueber = _k('verb_sich_freuen_ueber', 'verb', 'sich freuen über',
      'über', 'akkusativ', 'sich freuen', sache: 'worüber', person: 'über wen');
  final nomen = _k('nomen_freude_ueber', 'nomen', 'die Freude über', 'über',
      'akkusativ', 'die Freude');
  final byId = <String, Map<String, dynamic>>{
    'verb_freuen__alle': {
      'id': 'verb_freuen__alle',
      'uebersicht': true,
      'bedeutungen_ids': [
        'verb_sich_freuen_auf', 'verb_sich_freuen_ueber', 'nomen_freude_ueber'
      ],
    },
    for (final e in [auf, ueber, nomen]) e['id'] as String: e,
  };

  test('Präposition: Auswahl ohne die Schwester-Präposition, Schreiben genau', () {
    for (var s = 0; s < 20; s++) {
      final f = uebungFrage(uebungPraeposition, auf, byId,
          schreiben: false, zufall: Random(s))!;
      expect(f.frage, 'sich freuen ___');
      expect(f.optionen, contains('auf'));
      expect(f.optionen, isNot(contains('über')));
      expect(f.optionen, hasLength(4));
      expect(f.hinweis!['fa'], 'آینده');
    }
    final w = uebungFrage(uebungPraeposition, auf, byId, schreiben: true)!;
    expect(w.schreiben, isTrue);
    expect(w.richtig(' auf '), isTrue);
    expect(w.richtig('Auf'), isFalse, reason: 'genau (Entscheidung 5)');
  });

  test('Kasus: immer zwei Möglichkeiten', () {
    final f = uebungFrage(uebungKasus, auf, byId, schreiben: true)!;
    expect(f.optionen, ['Akkusativ', 'Dativ']);
    expect(f.antwort, 'Akkusativ');
  });

  // Lukas 2026-12-07/17: genau eine richtige Antwort — «der Geruch nach /
  // von» sind beide richtig, also steht «von» nie zur Auswahl.
  test('auch_richtig: weitere richtige Präposition nie als Ablenker', () {
    final e = {
      ...auf,
      'praep_karte': {
        ...(auf['praep_karte'] as Map),
        'auch_richtig': ['von', 'mit'],
      },
    };
    for (var s = 0; s < 60; s++) {
      final f = uebungFrage(uebungPraeposition, e, byId,
          schreiben: false, zufall: Random(s))!;
      expect(f.optionen, contains('auf'));
      expect(f.optionen.any((o) => o == 'von' || o == 'mit'), isFalse);
    }
  });

  test('Fragewort: Sache oder Person aus den Daten', () {
    final antworten = {
      for (var s = 0; s < 20; s++)
        uebungFrage(uebungFragewort, auf, byId,
                schreiben: true, zufall: Random(s))!
            .antwort
    };
    expect(antworten, {'worauf', 'auf wen'});
    // Lukas 2026-12-07: die Präposition steht nicht in der Frage
    final f = uebungFrage(uebungFragewort, auf, byId,
        schreiben: false, zufall: Random(4))!;
    expect(f.frage.contains(' auf'), isFalse);
    expect(f.frage, startsWith('sich freuen — '));
    expect(f.optionen, contains(f.antwort));
    // Fragewörter der Schwesterkarte (gleiche Vorderseite) nie als Ablenker
    expect(f.optionen.any((o) => o == 'worüber' || o == 'über wen'), isFalse);
    expect(uebungPasst(uebungFragewort, nomen, byId), isFalse);
  });

  test('Formen: andere Wortart gezeigt, DIESE Karte gefragt', () {
    final f = uebungFrage(uebungFamilieFormen, nomen, byId,
        schreiben: false, pool: byId.values, zufall: Random(1))!;
    expect(f.wortId, 'nomen_freude_ueber');
    expect(f.antwort, 'die Freude über');
    // Lukas 2026-12-07: nie Auswahl — «die Suche nach» stünde sichtbar da.
    expect(f.schreiben, isTrue);
    expect(f.optionen, isEmpty);
    // gleiche Präposition in Frage und Antwort (Lukas 2026-12-07)
    expect(f.gezeigt, 'verb_sich_freuen_ueber');
    // «sich freuen auf» hat keine Form mit «auf» in einer anderen Wortart
    expect(uebungPasst(uebungFamilieFormen, auf, byId), isFalse);
    expect(uebungPasst(uebungFamilieFormen, ueber, byId), isTrue);
  });

  test('Karte ohne Präposition ⇒ keine Frage', () {
    expect(uebungPasst(uebungPraeposition, {'id': 'x', 'wortart': 'verb'}, byId),
        isFalse);
  });

  test('Lücke: Satz der Karte, andere Form gezeigt, Wort genau wie im Satz', () {
    final mitLuecke = {
      ...nomen,
      'luecke': {'satz': 'Die ___ über das Geschenk war riesig.', 'antwort': 'Freude'},
    };
    final b = {...byId, 'nomen_freude_ueber': mitLuecke};
    expect(uebungPasst(uebungFamilieLuecke, mitLuecke, b), isTrue);
    expect(uebungPasst(uebungFamilieLuecke, nomen, byId), isFalse);
    final f = uebungFrage(uebungFamilieLuecke, mitLuecke, b,
        schreiben: true, zufall: Random(2))!;
    expect(f.frage, contains('Die ___ über das Geschenk war riesig.'));
    expect(f.frage, contains('Nomen'));
    expect(f.richtig('Freude'), isTrue);
    expect(f.richtig('freude'), isFalse);
    // auch in Schachtel 1–2 immer getippt
    expect(
        uebungFrage(uebungFamilieLuecke, mitLuecke, b,
                schreiben: false, zufall: Random(2))!
            .schreiben,
        isTrue);
  });
}
