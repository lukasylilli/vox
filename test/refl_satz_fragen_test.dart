// Deck ④ Reflexivverben — elf Übungen von Lukas (2026-12-20, «۴س»),
// lib/features/leitner/data/refl_satz_fragen.dart. Geprüft an den echten
// Sätzen (assets/data/reflexiv_uebungen.json) und allen 114 Deck-Zeilen.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:vox/features/leitner/data/refl_satz_fragen.dart';
import 'package:vox/features/leitner/data/uebung_fragen.dart';
import 'package:vox/features/vokabular/data/vokab_index.dart';

final _deckZeilen = [
  for (final z
      in jsonDecode(File('assets/data/reflexiv_data.json').readAsStringSync())
          as List)
    (z as Map).cast<String, dynamic>(),
];

final _daten = jsonDecode(File(vokabReflDatei).readAsStringSync());

/// Karten wie im Index: id, wort, Übersetzung der Deck-Zeile, Feld `rf`.
Map<String, Map<String, dynamic>> _byId() {
  final rf = vokabReflZeilen(_daten);
  return {
    for (final z in _deckZeilen)
      '${z['karte']}': {
        'id': z['karte'],
        'wort': z['verb_infinitive'],
        'wortart': 'verb',
        'uebersetzung': {
          'fa': [z['meaning_fa']],
          'en': [z['meaning_en']],
        },
        'rf': ?rf['${z['karte']}'],
      },
  };
}

RegExp _wort(String w) => RegExp(
  '(?<![\\p{L}])${RegExp.escape(w)}(?![\\p{L}])',
  unicode: true,
  caseSensitive: false,
);

const _personPronomen = {
  'ich': {'mich', 'mir'},
  'du': {'dich', 'dir'},
  'er': {'sich'},
  'sie': {'sich'},
  'es': {'sich'},
  'wir': {'uns'},
  'ihr': {'euch'},
  'Sie': {'sich'},
};

/// Verben, die nur in der 3. Person vorkommen (Ereignisse, Wirkungen) —
/// «anderes Subjekt» gibt es dort nicht.
const _nurDritte = {'verb_ereignen', 'verb_auswirken'};

void main() {
  final byId = _byId();

  group('Daten', () {
    test('jede Deck-Zeile hat Übungssätze', () {
      for (final z in _deckZeilen) {
        expect(
          byId['${z['karte']}']!['rf'],
          isNotNull,
          reason: '${z['karte']}',
        );
      }
    });

    test('Markierung, Pronomen, Zeit, Bausteine, Subjekt, falscher Satz', () {
      final fehler = <String>[];
      for (final e in byId.values) {
        for (final s in rflSaetze(e)) {
          final t = s.text;
          if (t.contains('{') || t.contains('[[')) fehler.add('Markierung: $t');
          if (!const {
            'praesens',
            'perfekt',
            'praeteritum',
            'futur',
            'imperativ',
            'modal',
          }.contains(s.zeit)) {
            fehler.add('Zeit ${s.zeit}: $t');
          }
          if (s.zeit == 'modal' && s.von('X').isNotEmpty) {
            fehler.add('modal mit Verbmarkierung: $t');
          }
          if (s.ohne) {
            if (s.pronomen != null) fehler.add('ohne mit Pronomen: $t');
          } else {
            final p = s.von('P').toList();
            if (p.length != 1) {
              fehler.add('Pronomen ≠ 1: $t');
              continue;
            }
            if (_wort(p.single.text).allMatches(t).length != 1) {
              fehler.add('Pronomen mehrfach: $t');
            }
          }
          if (s.ordnen case final o?) {
            final b = rflOrdnen(o);
            final ende = RegExp(r'[.?!]$').hasMatch(t)
                ? t.substring(t.length - 1)
                : '';
            if (rflOrdnenText(b, ende) != t) fehler.add('Bausteine: $o ≠ $t');
            for (final a in s.ordnenAuch) {
              final x = [...rflOrdnen(a).teile]..sort();
              final y = [...b.teile]..sort();
              if (x.join('|') != y.join('|')) fehler.add('ordnen_auch: $a');
            }
          }
          if (s.personTeile case final pt?) {
            final pp = [
              for (final x in pt)
                if (x.art == 'P') x.text.toLowerCase(),
            ];
            if (pp.length != 1 ||
                !_personPronomen[s.personSubjekt]!.contains(pp.single)) {
              fehler.add('Subjekt ${s.personSubjekt}: $pp');
            }
            if (pp.isNotEmpty && pp.single == s.pronomen?.text.toLowerCase()) {
              fehler.add('Pronomen ändert sich nicht: $t');
            }
          }
          if (s.falsch == t) fehler.add('falsch = richtig: $t');
        }
      }
      expect(fehler, isEmpty);
    });
  });

  group('Übungen', () {
    test('jede Übung für jede Karte, deren Art sie hat', () {
      final fehlt = <String>[];
      for (final z in _deckZeilen) {
        final id = '${z['karte']}';
        final e = byId[id]!;
        final soll = {
          uebungRefl2Pronomen,
          uebungRefl2Verbform,
          uebungRefl2Bedeutung,
          uebungRefl2Satz,
          uebungRefl2Fehler,
          uebungRefl2Ordnen,
          if (!_nurDritte.contains(id)) uebungRefl2Person,
          if (z['preposition'] != null) uebungRefl2Praep,
          if (z['separable'] == true) uebungRefl2Teil,
          if (rflSaetze(e).any((s) => s.ohne)) uebungRefl2MitOhne,
        };
        for (final u in soll) {
          if (!uebungPasst(u, e, byId)) fehlt.add('$id · $u');
        }
      }
      expect(fehlt, isEmpty);
      // Der Unterschied «sich» / «ihn» (Lukas): viele Verben.
      expect(
        byId.values.where((e) => uebungPasst(uebungRefl2Kontrast, e, byId)),
        hasLength(greaterThan(40)),
      );
    });

    test(
      'alle elf stehen in uebungenNeu, getippte in uebungenImmerSchreiben',
      () {
        for (final u in uebungenRefl2) {
          expect(uebungenNeu, contains(u));
        }
        for (final u in const [
          uebungRefl2Pronomen,
          uebungRefl2Verbform,
          uebungRefl2Praep,
          uebungRefl2Teil,
          uebungRefl2Satz,
          uebungRefl2Person,
        ]) {
          expect(uebungenImmerSchreiben, contains(u));
        }
      },
    );

    test('eine richtige Antwort, nichts verraten, feste Form', () {
      final schlecht = <String>[];
      for (final e in byId.values) {
        final inf = '${e['wort']}'.toLowerCase().split(' ');
        for (final u in uebungenRefl2) {
          if (!uebungPasst(u, e, byId)) continue;
          for (var i = 0; i < 12; i++) {
            final f = uebungFrage(
              u,
              e,
              byId,
              schreiben: false,
              zufall: Random(i),
            )!;
            final wo = '${e['id']} · $u · ${f.frage}';
            if (f.frage.contains('{') || f.frage.contains('[[')) {
              schlecht.add('Markierung: $wo');
            }
            if (f.optionen.isNotEmpty) {
              if (!f.optionen.contains(f.antwort)) {
                schlecht.add('Antwort fehlt: $wo');
              }
              if (f.optionen.toSet().length != f.optionen.length) {
                schlecht.add('doppelt: $wo');
              }
            }
            if (f.felder.length != f.teilAntworten.length) {
              schlecht.add('Felder: $wo');
            }
            // Eine Lücke: die Antwort steht nicht noch einmal im Satz.
            if (const {
                  uebungRefl2Pronomen,
                  uebungRefl2Praep,
                  uebungRefl2Teil,
                  uebungRefl2Kontrast,
                }.contains(u) &&
                _wort(f.antwort).hasMatch(f.frage.replaceAll('___', ' '))) {
              schlecht.add('Antwort im Satz: $wo');
            }
            // Verbteile, die im Hinweis stehen (Infinitiv), sind nie Lücke.
            if (u == uebungRefl2Verbform || u == uebungRefl2Satz) {
              for (final a in f.teilAntworten) {
                if (a != 'sich' && inf.contains(a.toLowerCase())) {
                  schlecht.add('Infinitiv als Antwort «$a»: $wo');
                }
              }
            }
            if (u == uebungRefl2Person) {
              final vorher = f.frage.split('\n').first;
              for (final a in f.teilAntworten) {
                if (_wort(a).hasMatch(vorher)) {
                  schlecht.add('steht im Ausgangssatz «$a»: $wo');
                }
              }
            }
            if (u == uebungRefl2Kontrast) {
              // nie ihn UND sie (Persisch «او» ohne Geschlecht)
              final o = f.optionen.toSet();
              if (o.containsAll({'ihn', 'sie'}) ||
                  o.containsAll({'ihm', 'ihr'})) {
                schlecht.add('Geschlecht: $wo ${f.optionen}');
              }
              if (f.antwort == 'sich' && !f.hinweis!['fa']!.contains('خود')) {
                schlecht.add('sich ohne «خود»: $wo');
              }
            }
            if (u == uebungRefl2Ordnen) {
              if (f.bausteine.join(' ') == f.antwort ||
                  f.auchRichtig.contains(f.bausteine.join(' '))) {
                schlecht.add('schon geordnet: $wo');
              }
              if (!f.richtig(f.antwort)) schlecht.add('Antwort: $wo');
            }
            if (u == uebungRefl2Fehler &&
                !const {refl2Richtig, refl2Falsch}.contains(f.antwort)) {
              schlecht.add('Fehler-Antwort: $wo');
            }
          }
        }
      }
      expect(schlecht.toSet().take(20), isEmpty);
    });

    test(
      'Beispiel Lukas: «Er hat sich gewaschen» / «Er hat ihn gewaschen»',
      () {
        final e = byId['verb_waschen_2']!;
        final saetze = rflSaetze(e).map((s) => s.text).toList();
        expect(
          saetze,
          containsAll(['Er hat sich gewaschen.', 'Er hat ihn gewaschen.']),
        );
        expect(
          saetze,
          containsAll([
            'Er wäscht sich die Haare.',
            'Er wäscht ihm die Haare.',
          ]),
        );
        final antworten = <String>{};
        for (var i = 0; i < 40; i++) {
          antworten.add(
            uebungFrage(
              uebungRefl2Kontrast,
              e,
              byId,
              schreiben: false,
              zufall: Random(i),
            )!.antwort,
          );
        }
        expect(antworten, containsAll(['sich', 'ihn', 'ihm']));
      },
    );

    test('sich mit etwas aus kennen: fünf Größen in einem Satz', () {
      final e = byId['verb_auskennen']!;
      final f = [
        for (var i = 0; i < 40; i++)
          uebungFrage(
            uebungRefl2Satz,
            e,
            byId,
            schreiben: false,
            zufall: Random(i),
          )!,
      ].firstWhere((f) => f.teilAntworten.length >= 4);
      expect(f.teilAntworten, ['Kennst', 'dich', 'mit', 'aus']);
    });
  });
}
