// Deck ⑥ Unregelmäßige Verben — zwölf Übungen von Lukas (2026-12-21, «۴ف»),
// lib/features/leitner/data/unregelm_satz_fragen.dart. Geprüft an den echten
// Sätzen (assets/data/unregelm_uebungen.json), den echten Karten und allen
// Deck-Zeilen.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:vox/features/leitner/data/uebung_fragen.dart';
import 'package:vox/features/leitner/data/unregelm_satz_fragen.dart';
import 'package:vox/features/vokabular/data/vokab_index.dart';

final _deckZeilen = [
  for (final z
      in jsonDecode(
            File('assets/data/unregelm_verb_data.json').readAsStringSync(),
          )
          as List)
    (z as Map).cast<String, dynamic>(),
];

/// Die echten Karten der Deck-Zeilen, wie im Index: mit Feld `ur`.
Map<String, Map<String, dynamic>> _byId() {
  final karten = <String, Map<String, dynamic>>{
    for (final z in _deckZeilen)
      '${z['karte']}':
          (jsonDecode(
                    File(
                      'assets/vocab/verb/${z['karte']}.json',
                    ).readAsStringSync(),
                  )
                  as Map)
              .cast<String, dynamic>(),
  };
  final ur = vokabUnregelm2Zeilen(
    jsonDecode(File(vokabUnregelm2Datei).readAsStringSync()),
    karten,
  );
  return {
    for (final MapEntry(:key, :value) in karten.entries)
      key: {
        'id': key,
        'wort': value['wort'],
        'wortart': 'verb',
        'niveau': value['niveau'],
        'uebersetzung': value['uebersetzung'],
        'ur': ?ur[key],
      },
  };
}

const _aux = {
  'haben': {
    'perfekt': {'habe', 'hast', 'hat', 'haben', 'habt'},
    'plusquam': {'hatte', 'hattest', 'hatten', 'hattet'},
    'k2': {'hätte', 'hättest', 'hätten', 'hättet'},
    'k1': {'habe'},
  },
  'sein': {
    'perfekt': {'bin', 'bist', 'ist', 'sind', 'seid'},
    'plusquam': {'war', 'warst', 'waren', 'wart'},
    'k2': {'wäre', 'wärst', 'wären', 'wärt'},
    'k1': {'sei', 'seien'},
  },
};

const _werden = {'werde', 'wirst', 'wird', 'werden', 'werdet'};

RegExp _wort(String w) => RegExp(
  '(?<![\\p{L}])${RegExp.escape(w)}(?![\\p{L}])',
  unicode: true,
  caseSensitive: false,
);

void main() {
  final byId = _byId();

  group('Daten', () {
    test('jede Deck-Zeile: Kern in fünf Zeiten, Nebensatz, Konjunktiv II/I', () {
      for (final z in _deckZeilen) {
        final e = byId['${z['karte']}']!;
        expect(e['ur'], isNotNull, reason: '${z['karte']}');
        final s = urSaetze(e);
        expect(
          [
            for (final x in s)
              if (x.kern) x.zeit,
          ],
          ['praesens', 'praeteritum', 'perfekt', 'plusquam', 'futur'],
          reason: '${z['karte']}',
        );
        expect(s.where((x) => x.neben && x.ordnen != null), isNotEmpty);
        expect(s.where((x) => x.zeit == 'k2'), isNotEmpty);
        expect(s.where((x) => x.zeit == 'k1'), isNotEmpty);
      }
    });

    test('Markierung stimmt mit der Karte (Hilfsverb, Partizip, Tabellen)', () {
      for (final e in byId.values) {
        final u = (e['ur'] as Map).cast<String, dynamic>();
        final hilfs = u['hilfs'] as String;
        final p2 = u['partizip2'] as String;
        final inf = u['infinitiv'] as String;
        final praes = {
          for (final f in (u['praesens'] as Map).values) '$f'.split(' ').first,
        };
        final praet = {
          for (final f in (u['praeteritum'] as Map).values)
            '$f'.split(' ').first,
        };
        for (final s in urSaetze(e)) {
          final wo = '${e['id']} ${s.zeit}: ${s.text}';
          final art = {for (final t in s.teile) t.art: t.text};
          expect(s.teile.where((t) => t.istVerb), isNotEmpty, reason: wo);
          switch (s.zeit) {
            case 'praesens':
              expect(praes, contains(art['V']), reason: wo);
            case 'praeteritum':
              expect(praet, contains(art['V']), reason: wo);
            case 'futur':
              expect(_werden, contains(art['H']), reason: wo);
              expect(art['I'], inf, reason: wo);
            default:
              // Modalverb mit Ersatzinfinitiv («hat kommen können») ⇒ haben.
              final ersatz = u['modal'] == true && art.containsKey('I');
              final fam = ersatz ? 'haben' : hilfs;
              final zeit = s.zeit;
              expect(_aux[fam]![zeit], contains(art['H']), reason: wo);
              if (ersatz) {
                expect(art['I'], inf, reason: wo);
              } else {
                expect(art['P'], p2, reason: wo);
              }
          }
          if (u['praefix'] case final String p
              when s.zeit == 'praesens' || s.zeit == 'praeteritum') {
            expect(art['T'], p, reason: wo);
          }
        }
      }
    });
  });

  group('Übungen', () {
    final ausnahmen = {
      // Keine Präteritum-Tabelle: Verben nur in der 3. Person.
      uebungUnr2Tabelle: 15,
      // Kein Imperativ: Modalverben und Verben ohne sinnvollen Imperativ.
      uebungUnr2Imperativ: 60,
      // Zu wenige sichere falsche Formen.
      uebungUnr2Falle: 4,
    };

    test('jede Übungsart für jede Karte (bis auf feste Ausnahmen)', () {
      for (final u in uebungenUnr2) {
        final ohne = [
          for (final e in byId.values)
            if (!unr2UebungPasst(u, e, byId)) e['id'],
        ];
        expect(
          ohne.length,
          lessThanOrEqualTo(ausnahmen[u] ?? 0),
          reason: '$u fehlt bei $ohne',
        );
      }
    });

    test('Fragen: eine Antwort, nie in der Frage, Form angegeben', () {
      for (final e in byId.values) {
        for (final u in uebungenUnr2) {
          if (!unr2UebungPasst(u, e, byId)) continue;
          for (var seed = 0; seed < 3; seed++) {
            final f = unr2UebungFrage(u, e, byId, zufall: Random(seed))!;
            final wo = '${e['id']} $u: ${f.frage} ⇒ ${f.antwort}';
            expect(f.richtig(f.teilAntworten.isEmpty
                ? (f.optionen.isEmpty ? f.antwort : f.antwort)
                : f.teilAntworten.join('\n')), isTrue, reason: wo);
            if (f.schreiben) {
              expect(f.antwortForm, isNotNull, reason: wo);
            }
            if (f.optionen.isNotEmpty) {
              expect(f.optionen.toSet().length, f.optionen.length, reason: wo);
              expect(f.optionen, contains(f.antwort), reason: wo);
            }
            if (u == uebungUnr2Ordnen) {
              expect(f.bausteine.join(' '), isNot(f.antwort), reason: wo);
            }
            // Hilfsverb, Person, Imperativ: die Antwort steht nie schon da.
            if (const {
              uebungUnr2Hilfsverb,
              uebungUnr2HilfsK2,
              uebungUnr2HilfsK1,
              uebungUnr2Person,
            }.contains(u)) {
              expect(_wort(f.antwort).hasMatch(f.frage), isFalse, reason: wo);
            }
            // Zeit und Satz: kein Feld, das wörtlich schon dasteht.
            if (u == uebungUnr2Zeit) {
              for (final a in f.teilAntworten) {
                expect(_wort(a).hasMatch(f.frage), isFalse, reason: wo);
              }
            }
            // Konjunktiv nur in den beiden Konjunktiv-Übungen.
            if (u != uebungUnr2HilfsK2 && u != uebungUnr2HilfsK1) {
              expect(
                RegExp(r'\b(hätte|hättest|hätten|wäre|wären|wärst)\b')
                    .hasMatch(f.frage),
                isFalse,
                reason: wo,
              );
            }
          }
        }
      }
    });

    test('Konjunktiv: Hinweis nennt die Zeit, Antwort ist Konjunktiv', () {
      for (final e in byId.values) {
        final k2 = unr2UebungFrage(uebungUnr2HilfsK2, e, byId,
            zufall: Random(1))!;
        expect(k2.hinweis!['fa'], contains('Konjunktiv II'));
        expect(_aux['haben']!['k2']!.union(_aux['sein']!['k2']!),
            contains(k2.antwort));
        final k1 = unr2UebungFrage(uebungUnr2HilfsK1, e, byId,
            zufall: Random(1))!;
        expect(k1.hinweis!['fa'], contains('Konjunktiv I'));
        expect(const {'habe', 'sei', 'seien'}, contains(k1.antwort));
      }
    });

    test('welche Form: genau eine echte Form unter vier', () {
      for (final e in byId.values) {
        for (final form in const ['praeteritum', 'partizip2']) {
          final f = urFalle(e, form);
          if (f == null) continue;
          // Präteritum: keine Präteritum- oder Konjunktiv-II-Form ist falsch
          // angeboten; Partizip: keine echte Form des Verbs.
          final echt = form == 'praeteritum'
              ? {
                  ...urTabelle(e, 'praeteritum').values,
                  ...urTabelle(e, 'k2').values,
                }
              : {
                  for (final z in const ['praesens', 'praeteritum', 'k2'])
                    ...urTabelle(e, z).values,
                  '${(e['ur'] as Map)['partizip2']}',
                };
          expect(f.falsch.length, 3);
          for (final x in f.falsch) {
            expect(echt.contains(x), isFalse, reason: '${e['id']} $x');
          }
          expect(echt, contains(f.richtig));
          expect({f.richtig, ...f.falsch}.length, 4);
        }
      }
    });

    test('nur Hochdeutsch: «ist gelegen» falsch; Doppelformen richtig', () {
      // Lukas 2026-12-21 (REGELN 5.8): regionale Formen nur als Anmerkung.
      for (final id in const [
        'verb_liegen_2',
        'verb_sitzen',
        'verb_stehen_6',
        'verb_haengen',
      ]) {
        for (final u in const [uebungUnr2Hilfsverb, uebungUnr2HilfsK2]) {
          for (var seed = 0; seed < 10; seed++) {
            final f = unr2UebungFrage(u, byId[id]!, byId,
                zufall: Random(seed))!;
            expect(f.antwort, startsWith('h'), reason: '$id ${f.frage}');
            for (final x in const [
              'ist', 'sind', 'war', 'waren', 'wäre', 'wären', 'sei', 'bin',
            ]) {
              expect(f.richtig(x), isFalse, reason: '$id ${f.frage} $x');
            }
          }
        }
      }
      final finden = byId['verb_finden_3']!;
      final t = unr2UebungFrage(uebungUnr2Tabelle, finden, byId,
          zufall: Random(0))!;
      final eingabe = [...t.teilAntworten];
      eingabe[1] = eingabe[1] == 'fandest' ? 'fandst' : 'fandest';
      expect(t.richtig(eingabe.join('\n')), isTrue);
      eingabe[1] = 'fandet';
      expect(t.richtig(eingabe.join('\n')), isFalse);
    });

    test('zwei richtige Formen: sandte/sendete, gewandt/gewendet; '
        'schaffte/geschafft nie als falsche Form', () {
      for (final id in const ['verb_senden', 'verb_wenden_4']) {
        final e = byId[id]!;
        final t = unr2UebungFrage(uebungUnr2Tabelle, e, byId,
            zufall: Random(0))!;
        final zweite = [
          for (final a in t.teilAntworten)
            unregelmDoppelform(id, a).single,
        ];
        expect(t.richtig(zweite.join('\n')), isTrue, reason: id);
        final p2 = '${(e['ur'] as Map)['partizip2']}';
        for (final form in const ['praeteritum', 'partizip2']) {
          final f = urFalle(e, form);
          expect(f?.falsch ?? const <String>[],
              isNot(contains(unregelmDoppelform(id, p2).single)));
        }
      }
      for (final (id, schwach) in const [
        ('verb_schaffen', ['schaffte', 'geschafft']),
        ('verb_wiegen_2', ['wiegte', 'gewiegt']),
        ('verb_haengen', ['hängte', 'gehängt']),
        ('verb_bewegen_3', ['bewegte']),
        ('verb_erschrecken', ['erschreckte', 'erschreckt']),
        ('verb_schleifen', ['schleifte', 'geschleift']),
        ('verb_schwellen', ['schwellte', 'geschwellt']),
        ('verb_weichen', ['weichte', 'geweicht']),
      ]) {
        for (final form in const ['praeteritum', 'partizip2']) {
          final f = urFalle(byId[id]!, form);
          for (final x in schwach) {
            expect(f?.falsch ?? const <String>[], isNot(contains(x)),
                reason: '$id $x');
          }
        }
      }
    });

    test('zweiteiliges Verb (spazieren gehen): falsche Formen behalten die '
        'Form «ging spazieren» / «spazieren gegangen»', () {
      final e = byId['verb_spazieren_gehen']!;
      for (final x in urFalle(e, 'praeteritum')!.falsch) {
        expect(x, matches(r'^\S+ spazieren$'));
      }
      for (final x in urFalle(e, 'partizip2')!.falsch) {
        expect(x, matches(r'^spazieren \S+$'));
      }
    });

    test('Mindestniveau: Konjunktiv II ⇒ mindestens B2, I ⇒ mindestens C1',
        () {
      expect(uebungNiveau(uebungUnr2HilfsK2, 'A1'), 'b2');
      expect(uebungNiveau(uebungUnr2HilfsK2, 'c1'), 'c1');
      expect(uebungNiveau(uebungUnr2HilfsK1, 'b2'), 'c1');
      expect(uebungNiveau(uebungUnr2Hilfsverb, 'A1'), 'a1');
      expect(uebungenDeckNiveau('std:uebungen:b2:l3'), 'b2');
      expect(uebungenDeckNiveau('std:uebungen:b2:t1'), 'b2');
      expect(uebungenDeckNiveau('std:niveau:b2'), isNull);
      final fahren = byId['verb_fahren']!;
      expect(uebungZusatzNiveausVon(fahren, byId), {'b2', 'c1'});
    });
  });
}
