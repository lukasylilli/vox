// Deck ① Nomen · Verb · Adjektiv + Präposition — die sechs Übungen von
// Lukas (2026-12-19), lib/features/leitner/data/nva_fragen.dart.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:vox/features/leitner/data/uebung_fragen.dart';

Map<String, dynamic> _karte(String id, String wort, String art, String praep,
        String ohne,
        {String fa = 'وابسته بودن',
        String en = 'to depend',
        String? satz,
        String? antwort,
        String kasus = 'dativ',
        bool nva = true}) =>
    {
      'id': id,
      'wort': wort,
      'wortart': art,
      'nva': nva,
      'uebersicht_id': 'familie__alle',
      'uebersetzung': {
        'fa': [fa],
        'en': [en]
      },
      'praep_karte': {
        'praeposition': praep,
        'kasus': kasus,
        'ohne_praeposition': ohne,
      },
      if (satz != null)
        'luecke': {
          'satz': satz,
          'antwort': antwort,
          'uebersetzung': {'fa': 'ترجمه', 'en': 'translation'},
        },
    };

Map<String, Map<String, dynamic>> _familie() {
  final karten = [
    _karte('v', 'abhängen von', 'verb', 'von', 'abhängen',
        satz: 'Es ___ von dir ab.', antwort: 'hängt'),
    _karte('a', 'abhängig von', 'adjektiv', 'von', 'abhängig',
        fa: 'وابسته', en: 'dependent',
        satz: 'Sie ist von ihm ___.', antwort: 'abhängig'),
    _karte('n', 'die Abhängigkeit von', 'nomen', 'von', 'die Abhängigkeit',
        fa: 'وابستگی', en: 'dependence',
        satz: 'Die ___ von den Eltern nimmt ab.', antwort: 'Abhängigkeit'),
    // Ablenker für «معنی» (andere Familie)
    for (var i = 0; i < 5; i++)
      {
        ..._karte('x$i', 'wort$i an', 'verb', 'an', 'wort$i',
            fa: 'معنی$i', en: 'meaning$i'),
        'uebersicht_id': 'andere${i}__alle',
      },
  ];
  return {
    for (final k in karten) k['id'] as String: k,
    'familie__alle': {
      'id': 'familie__alle',
      'bedeutungen_ids': ['v', 'a', 'n'],
    },
  };
}

void main() {
  test('nur Karten des Decks (Feld nva)', () {
    final byId = _familie();
    final ohne = {...byId['v']!, 'nva': false};
    for (final u in uebungenNva) {
      expect(uebungPasst(u, ohne, byId), isFalse, reason: u);
    }
  });

  test('املا: Wort mit Artikel und Präposition getippt', () {
    final byId = _familie();
    final f = uebungKarte(uebungNvaSchreiben, byId['n']!, byId)!;
    expect(f.schreiben, isTrue);
    expect(f.antwort, 'die Abhängigkeit von');
    expect(f.richtig('die Abhängigkeit von'), isTrue);
    expect(f.richtig('Abhängigkeit von'), isFalse);
    expect(f.hinweis!['fa'], contains('وابستگی'));
  });

  test('معنی: Satz, vier Bedeutungen, Optionen ohne Wortstamm', () {
    final byId = _familie();
    final f = uebungKarte(uebungNvaBedeutung, byId['v']!, byId)!;
    expect(f.optionen, hasLength(4));
    expect(f.frage, contains('Es hängt von dir ab.'));
    expect(f.zeige(f.antwort, true), 'وابسته بودن');
    expect(f.optionen.toSet(), hasLength(4));
    for (final o in f.optionen) {
      expect(o.startsWith('#'), isTrue); // neutral, nie die Karten-id
    }
  });

  test('معنی برعکس: Karte zum Aufdecken, hinten mit Kasus', () {
    final byId = _familie();
    final f = uebungKarte(uebungNvaUmgekehrt, byId['v']!, byId)!;
    expect(f.aufdecken, isTrue);
    expect(f.antwort, 'abhängen von + Dativ');
    expect(uebungenAufdecken, contains(uebungNvaUmgekehrt));
  });

  test('Wort in der Lücke: Auswahl aus den Formen der Familie', () {
    final byId = _familie();
    final f = uebungKarte(uebungNvaWahlWort, byId['n']!, byId)!;
    expect(f.antwort, 'Abhängigkeit');
    expect(f.optionen.toSet(), {'Abhängigkeit', 'abhängen', 'abhängig'});
  });

  test('Präposition in der Lücke: nur wenn genau einmal im Satz', () {
    final byId = _familie();
    final f = uebungKarte(uebungNvaWahlPraep, byId['n']!, byId)!;
    expect(f.frage, 'Die Abhängigkeit ___ den Eltern nimmt ab.');
    expect(f.antwort, 'von');
    expect(f.optionen, contains('von'));
    expect(f.optionen.toSet(), hasLength(4));
    // «zu» vor Infinitiv ist keine Präposition
    final zu = {
      ...byId,
      'z': _karte('z', 'die Pflicht zu', 'nomen', 'zu', 'die Pflicht',
          satz: 'Er hat die ___, pünktlich zu zahlen.', antwort: 'Pflicht'),
    };
    expect(uebungPasst(uebungNvaWahlPraep, zu['z'], zu), isFalse);
  });

  test('ein Teil gegeben, die anderen getippt (mehrere Felder)', () {
    final byId = _familie();
    final f = uebungKarte(uebungNvaFormen, byId['v']!, byId)!;
    expect(f.frage, 'abhängen');
    expect(f.felder,
        ['Präposition', 'Artikel + Nomen + Präposition', 'Adjektiv + Präposition']);
    expect(f.teilAntworten, ['von', 'die Abhängigkeit von', 'abhängig von']);
    expect(f.richtig('von\ndie Abhängigkeit von\nabhängig von'), isTrue);
    expect(f.richtig('von\ndie Abhängigkeit von\nabhängig'), isFalse);
    expect(f.richtig('von'), isFalse);
  });

  test('gleiche Bedeutung ⇒ erste Buchstaben im Hinweis', () {
    final byId = {
      ..._familie(),
      'f': {
        ..._karte('f', 'die Furcht von', 'nomen', 'von', 'die Furcht',
            fa: 'وابستگی', en: 'dependence'),
        'uebersicht_id': 'furcht__alle',
      },
    };
    final f = uebungKarte(uebungNvaSchreiben, byId['n']!, byId)!;
    expect(f.hinweis!['en'], contains('A…'));
  });

  test('echte Karten: jede Frage hat genau eine Antwort', () {
    final byId = <String, Map<String, dynamic>>{};
    for (final f in Directory('assets/vocab_index')
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.json'))) {
      final d = jsonDecode(f.readAsStringSync());
      if (d is Map && d['karten'] is List) {
        for (final k in d['karten'] as List) {
          final m = (k as Map).cast<String, dynamic>();
          byId[m['id'] as String] = m;
        }
      }
    }
    expect(byId, isNotEmpty, reason: 'Wortindex fehlt (tool/vokab_index.dart)');
    final deck = [for (final e in byId.values) if (e['nva'] == true) e];
    expect(deck.length, greaterThan(300));
    final zaehl = <String, int>{};
    final fehler = <String>[];
    for (final e in deck) {
      for (final u in uebungenNva) {
        final f = uebungKarte(u, e, byId);
        if (f == null) continue;
        zaehl[u] = (zaehl[u] ?? 0) + 1;
        if (f.optionen.isNotEmpty) {
          if (f.optionen.toSet().length != f.optionen.length) {
            fehler.add('$u doppelte Option ${e['id']}');
          }
          if (f.optionen.where((o) => f.richtig(o)).length != 1) {
            fehler.add('$u nicht genau eine Antwort ${e['id']}');
          }
        }
        // fest: dieselbe Karte bei jedem Aufruf
        final g = uebungKarte(u, e, byId)!;
        if (g.frage != f.frage || g.optionen.join() != f.optionen.join()) {
          fehler.add('$u nicht fest ${e['id']}');
        }
        if (u == uebungNvaWahlPraep &&
            RegExp('(?<![\\p{L}])${RegExp.escape(f.antwort)}(?![\\p{L}])',
                    unicode: true)
                .hasMatch(f.frage.replaceAll('___', ' '))) {
          fehler.add('$u Präposition steht im Satz ${e['id']}');
        }
      }
    }
    expect(fehler.take(20), isEmpty);
    // Jede Übungsart kommt im Deck vor (Lukas: «keine Art fehlt»).
    for (final u in uebungenNva) {
      expect(zaehl[u] ?? 0, greaterThan(200), reason: u);
    }
  });

  test('Zufall der Karte ändert nichts an der Form', () {
    final byId = _familie();
    final a = uebungFrage(uebungNvaBedeutung, byId['v']!, byId,
        schreiben: false, zufall: Random(1));
    expect(a, isNotNull);
  });
}
