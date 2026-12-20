// Deck ⑤ Trennbare und untrennbare Verben — neun Übungen von Lukas
// (2026-12-20, «۴ع»), lib/features/leitner/data/trenn_satz_fragen.dart.
// Geprüft an den echten Sätzen (assets/data/trennbar_uebungen.json) und allen
// 110 Deck-Zeilen.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:vox/features/leitner/data/trenn_satz_fragen.dart';
import 'package:vox/features/leitner/data/uebung_fragen.dart';
import 'package:vox/features/vokabular/data/vokab_index.dart';

final _deckZeilen = [
  for (final z
      in jsonDecode(File('assets/data/trennbar_data.json').readAsStringSync())
          as List)
    (z as Map).cast<String, dynamic>(),
];

final _daten = jsonDecode(File(vokabTrennDatei).readAsStringSync());

/// Karten wie im Index: id, wort, Übersetzung der Deck-Zeile, Feld `tb`.
Map<String, Map<String, dynamic>> _byId() {
  final tb = vokabTrennZeilen(_daten);
  return {
    for (final z in _deckZeilen)
      '${z['karte']}': {
        'id': z['karte'],
        'wort': '${z['verb_infinitive']}'.replaceFirst(
          RegExp(r'_(un)?trennbar$'),
          '',
        ),
        'wortart': 'verb',
        'uebersetzung': {
          'fa': [z['meaning_fa']],
          'en': [z['meaning_en']],
        },
        'tb': ?tb['${z['karte']}'],
      },
  };
}

RegExp _wort(String w) => RegExp(
  '(?<![\\p{L}])${RegExp.escape(w)}(?![\\p{L}])',
  unicode: true,
  caseSensitive: false,
);

const _zeiten = {
  'praesens',
  'perfekt',
  'praeteritum',
  'futur',
  'imperativ',
  'modal',
  'zu',
};

void main() {
  final byId = _byId();

  group('Daten', () {
    test('jede Deck-Zeile hat Übungssätze, mindestens drei zum Ordnen', () {
      for (final z in _deckZeilen) {
        final e = byId['${z['karte']}']!;
        expect(e['tb'], isNotNull, reason: '${z['karte']}');
        expect(
          tbSaetze(e).where((s) => s.ordnen != null).length,
          greaterThanOrEqualTo(3),
          reason: '${z['karte']}',
        );
        expect(
          (e['tb'] as Map)['trennbar'],
          z['separable'],
          reason: '${z['karte']}',
        );
      }
    });

    test('Markierung, Zeit, Verbzusatz, Bausteine, falsche Sätze', () {
      final fehler = <String>[];
      for (final e in byId.values) {
        final trennbar = (e['tb'] as Map)['trennbar'] == true;
        final praefix = '${(e['tb'] as Map)['praefix']}';
        final strukturen = <String>{};
        for (final s in tbSaetze(e)) {
          final t = s.text;
          strukturen.add(s.bau);
          if (t.contains('{') || t.contains('[[')) fehler.add('Markierung: $t');
          if (!_zeiten.contains(s.zeit)) fehler.add('Zeit ${s.zeit}: $t');
          if (s.von('X').isEmpty) fehler.add('kein Verbteil: $t');
          // Der abgetrennte Verbzusatz ist genau die Vorsilbe des Verbs —
          // und nur bei trennbaren Verben (oder im Doppel-Satz).
          for (final x in s.von('T')) {
            if (x.text != praefix) fehler.add('Verbzusatz ${x.text}: $t');
            if (!trennbar && !s.doppel) fehler.add('untrennbar mit T: $t');
          }
          if (s.ordnen case final o?) {
            final b = tbOrdnen(o);
            final ende = RegExp(r'[.?!]$').hasMatch(t)
                ? t.substring(t.length - 1)
                : '';
            if (tbOrdnenText(b, ende) != t) fehler.add('Bausteine: $o ≠ $t');
            for (final a in s.ordnenAuch) {
              final x = [...tbOrdnen(a).teile]..sort();
              final y = [...b.teile]..sort();
              if (x.join('|') != y.join('|')) fehler.add('ordnen_auch: $a');
            }
          }
          for (final u in s.umbau) {
            if (u.teile.where((x) => x.art.isNotEmpty).isEmpty) {
              fehler.add('Umbau ohne Verb: ${u.text}');
            }
            if (u.text == t) fehler.add('Umbau = Satz: $t');
          }
          // Falsche Anordnungen: drei verschiedene, keine = richtiger Satz,
          // dieselben Wörter (nur die Stelle ist falsch) — außer der
          // Verbzusatz klebt falsch am Verb.
          if (s.stelle.isNotEmpty) {
            if (s.stelle.length != 3 || s.stelle.toSet().length != 3) {
              fehler.add('stelle ≠ 3: $t');
            }
            if (s.stelle.contains(t)) fehler.add('stelle = richtig: $t');
          }
          if (s.falsch == t) fehler.add('falsch = richtig: $t');
        }
        // Lukas: alle Strukturen — Hauptsatz, Nebensatz, Perfekt und
        // Modalverb oder zu bei jedem Verb.
        for (final b in const ['haupt', 'neben', 'perfekt']) {
          if (!strukturen.contains(b)) fehler.add('${e['id']} ohne $b');
        }
        if (!strukturen.contains('modal') && !strukturen.contains('zu')) {
          fehler.add('${e['id']} ohne modal/zu');
        }
      }
      expect(fehler, isEmpty);
    });

    test('Doppelverben: übersetzen und umfahren in beiden Formen', () {
      for (final id in const [
        'verb_uebersetzen',
        'verb_uebersetzen_3',
        'verb_umfahren',
        'verb_umfahren_3',
      ]) {
        expect(
          tbSaetze(byId[id]!).any((s) => s.doppel),
          isTrue,
          reason: id,
        );
      }
    });
  });

  group('Übungen', () {
    test('jede Übung für jede Karte (Lukas: alle Arten für jedes Wort)', () {
      final fehlt = <String>[];
      for (final z in _deckZeilen) {
        final id = '${z['karte']}';
        final e = byId[id]!;
        final soll = {
          uebungTrenn2Bedeutung,
          uebungTrenn2Satz,
          uebungTrenn2Schreiben,
          uebungTrenn2Verbform,
          uebungTrenn2Stelle,
          uebungTrenn2Umbau,
          uebungTrenn2Fehler,
          uebungTrenn2Ordnen,
          if (tbSaetze(e).any((s) => s.doppel)) uebungTrenn2Doppel,
        };
        for (final u in soll) {
          if (!uebungPasst(u, e, byId)) fehlt.add('$id · $u');
        }
      }
      expect(fehlt, isEmpty);
    });

    test(
      'alle neun stehen in uebungenNeu, getippte in uebungenImmerSchreiben',
      () {
        for (final u in uebungenTrenn2) {
          expect(uebungenNeu, contains(u));
        }
        for (final u in const [
          uebungTrenn2Schreiben,
          uebungTrenn2Verbform,
          uebungTrenn2Satz,
          uebungTrenn2Umbau,
        ]) {
          expect(uebungenImmerSchreiben, contains(u));
        }
      },
    );

    test('Rechtschreibung: die Anfangsbuchstaben passen nur zu einem Verb', () {
      final schlecht = <String>[];
      for (final e in byId.values) {
        final a = tbAnfang(e, byId).toLowerCase();
        for (final g in byId.values) {
          if (g['id'] == e['id'] || tbVerb(g) == tbVerb(e)) continue;
          if (tbAehnlich(g, e) && tbVerb(g).toLowerCase().startsWith(a)) {
            schlecht.add('${e['id']} «$a» ↔ ${g['id']}');
          }
        }
      }
      expect(schlecht, isEmpty);
      // anfangen und beginnen haben dieselbe Bedeutung (شروع شدن): ein
      // Anfangsbuchstabe reicht nicht als Hinweis von «beginnen».
      expect(tbAnfang(byId['verb_anfangen_3']!, byId), startsWith('a'));
      expect(tbAnfang(byId['verb_beginnen_3']!, byId), startsWith('b'));
    });

    test('eine richtige Antwort, nichts verraten, feste Form', () {
      final schlecht = <String>[];
      for (final e in byId.values) {
        final inf = tbVerb(e).toLowerCase();
        for (final u in uebungenTrenn2) {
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
            // Verbteile, die im Hinweis stehen (Infinitiv), sind nie Lücke.
            if (u == uebungTrenn2Verbform) {
              for (final a in f.teilAntworten) {
                if (a.toLowerCase() == inf) {
                  schlecht.add('Infinitiv als Antwort «$a»: $wo');
                }
              }
            }
            if (u == uebungTrenn2Umbau) {
              final vorher = f.frage.split('\n').first;
              for (final a in f.teilAntworten) {
                if (_wort(a).hasMatch(vorher)) {
                  schlecht.add('steht im Ausgangssatz «$a»: $wo');
                }
              }
            }
            if (u == uebungTrenn2Schreiben &&
                (f.hinweis!['fa']!.toLowerCase().contains(inf) ||
                    f.hinweis!['en']!.toLowerCase().contains(inf))) {
              schlecht.add('Antwort im Hinweis: $wo');
            }
            if (u == uebungTrenn2Stelle && f.optionen.length != 4) {
              schlecht.add('stelle ≠ 4 Optionen: $wo');
            }
            if (u == uebungTrenn2Ordnen) {
              if (f.bausteine.join(' ') == f.antwort ||
                  f.auchRichtig.contains(f.bausteine.join(' '))) {
                schlecht.add('schon geordnet: $wo');
              }
              if (!f.richtig(f.antwort)) schlecht.add('Antwort: $wo');
            }
            if (u == uebungTrenn2Fehler &&
                !const {trenn2Richtig, trenn2Falsch}.contains(f.antwort)) {
              schlecht.add('Fehler-Antwort: $wo');
            }
          }
        }
      }
      expect(schlecht.toSet().take(20), isEmpty);
    });

    test('Beispiel: «Ich rufe dich morgen früh an.» in allen Strukturen', () {
      final e = byId['verb_anrufen_3']!;
      final s = tbSaetze(e).first;
      expect(s.text, 'Ich rufe dich morgen früh an.');
      expect(s.umbau.map((u) => u.text), [
        'Ich möchte dich morgen früh anrufen.',
        'Ich verspreche dir, dass ich dich morgen früh anrufe.',
      ]);
      final f = [
        for (var i = 0; i < 40; i++)
          uebungFrage(
            uebungTrenn2Verbform,
            e,
            byId,
            schreiben: false,
            zufall: Random(i),
          )!,
      ].firstWhere((f) => f.frage.startsWith('Ich ___'));
      expect(f.teilAntworten, ['rufe', 'an']);
    });
  });
}
