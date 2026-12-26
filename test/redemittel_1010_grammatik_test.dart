// Grammatik zum Deck 1010 Redemittel (Lukas 2026-12-23: kein Skript, Claude
// schreibt eine allgemeine Grammatik). Wächter: jeder Abschnitt des Decks
// kommt vor, übernommene Redemittel stehen wörtlich wie im Deck (sonst
// `python3 tool/redemittel_1010_grammatik.py` neu starten), der Inhalt der
// alten Seite (Satzmuster + Register) ist da, alles steht in den Lektionen.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vox/features/grammatik/widgets/spezial_lektion.dart';

void main() {
  final roh = (jsonDecode(
    File('assets/data/redemittel_1010_grammar.json').readAsStringSync(),
  ) as Map)
      .cast<String, dynamic>();
  final abschnitte = (roh['sections'] as List).cast<Map<String, dynamic>>();
  final deck = {
    for (final z in (jsonDecode(
      File('assets/data/redemittel_1010.json').readAsStringSync(),
    ) as List)
        .cast<Map<String, dynamic>>())
      z['id'] as int: z,
  };

  test('jeder Abschnitt des Decks kommt genau einmal vor', () {
    final da = [
      for (final s in abschnitte)
        ...(s['deck_abschnitte'] as List).cast<int>(),
    ];
    expect(da.toSet().length, da.length);
    expect(da.toSet(), {for (final z in deck.values) z['section_id']});
  });

  test('Redemittel aus dem Deck: Wortlaut wie im Deck', () {
    for (final s in abschnitte) {
      for (final e in (s['examples'] as List).cast<Map<String, dynamic>>()) {
        if (e['quelle'] != 'deck') continue;
        final z = deck[e['deck_id']]!;
        for (final f in const ['de', 'fa', 'en']) {
          expect(e[f], z['phrase_$f'], reason: '${e['deck_id']}');
        }
      }
    }
  });

  test('alle Satzmuster und Register des Decks mit aktueller Zahl', () {
    for (final (feld, nr) in const [('grammar_pattern', 1), ('register', 2)]) {
      final zahl = <String, int>{};
      for (final z in deck.values) {
        zahl.update(z[feld] as String, (n) => n + 1, ifAbsent: () => 1);
      }
      final text = abschnitte
          .where((s) =>
              nr == 2 ? s['section_id'] == 'register' :
              '${s['section_id']}'.startsWith('muster_'))
          .map((s) => s['explanation_en'])
          .join(' ');
      for (final e in zahl.entries) {
        expect(text, matches(RegExp('\\b${e.value}\\b')), reason: e.key);
      }
    }
  });

  test('zweisprachig, ids eindeutig, zwei Lektionen mit Quiz', () {
    final ids = [for (final s in abschnitte) s['section_id']];
    expect(ids.toSet().length, ids.length);
    for (final s in abschnitte) {
      for (final f in const ['title', 'explanation']) {
        expect('${s['${f}_fa']}', isNotEmpty, reason: '${s['section_id']}');
        expect('${s['${f}_en']}', isNotEmpty, reason: '${s['section_id']}');
      }
      expect(s['examples'] as List, isNotEmpty, reason: '${s['section_id']}');
      for (final e in (s['examples'] as List).cast<Map<String, dynamic>>()) {
        expect(e['quelle'], isIn(const ['deck', 'ergaenzt']));
        for (final f in const ['de', 'fa', 'en']) {
          expect('${e[f] ?? ''}', isNotEmpty, reason: '$e');
        }
      }
    }
    final spezial = spezialLektionenLesen(roh);
    expect(spezial, hasLength(2));
    for (final l in spezial) {
      final quiz = (l['quiz'] as List).cast<Map<String, dynamic>>();
      expect(quiz, hasLength(6));
      for (final f in quiz) {
        final o = (f['optionen'] as List).cast<String>();
        expect(o, contains(f['antwort']));
        expect(o.toSet().length, o.length);
        expect(f['de'] as String, contains('___'));
      }
    }
    expect((roh['uebungen_thema'] as Map)['thema'], 'redemittel_1010');
  });

  // Seit 2026-12-26 steht jedes Kapitel als Lektion im Bereich Grammatik
  // (docs/zukunft/STRUKTUR_GRAMMATIK_UEBUNGEN.md); die Rohdatei wird nirgends
  // mehr gezeigt. Jedes Redemittel, jedes Muster und jede Quizfrage ist dort.
  test('jedes Kapitel des Skripts steht vollständig in den Lektionen', () {
    final d = jsonDecode(
        File('assets/data/grammatik/redemittel-1010.json')
            .readAsStringSync()) as Map;
    final lektionen = (d['lessons'] as List).cast<Map<String, dynamic>>();
    final beispiele = {
      for (final l in lektionen)
        for (final e in (l['examples'] as List).cast<Map<String, dynamic>>())
          (e['german'], e['meaningFA'], e['meaningEN']),
    };
    final fragen = {
      for (final u in (d['exercises'] as List).cast<Map<String, dynamic>>())
        if (u['type'] == 'multipleChoice')
          (
            u['promptDE'],
            ((u['payload'] as Map)['options'] as List)[
                (u['payload'] as Map)['correctIndex'] as int],
          ),
    };
    final spezial = spezialLektionenLesen(roh);
    expect(lektionen, hasLength(abschnitte.length + spezial.length));
    for (final s in [...abschnitte, ...spezial]) {
      for (final e in (s['examples'] as List).cast<Map<String, dynamic>>()) {
        expect(beispiele, contains((e['de'], e['fa'], e['en'])),
            reason: '${s['section_id']}');
      }
      for (final f
          in ((s['quiz'] as List?) ?? const []).cast<Map<String, dynamic>>()) {
        expect(fragen, contains((f['de'], f['antwort'])));
      }
    }
  });
}
