// Wortschatz 4د — Deck ③ Dativ und Akkusativ Verben (Lukas 2026-12-07):
// die fünf Übungen fragen aus Index-Daten (kasus_karte, kasus_saetze,
// formen3, Satzkarten). Synthetische Karten + Wächter an den echten Daten.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:vox/features/leitner/data/uebung_fragen.dart';
import 'package:vox/features/vokabular/data/vokab_index.dart';

Map<String, dynamic> _verb(String id, String wort, String typ,
        {List<Map<String, dynamic>> saetze = const [],
        Map<String, String>? formen3}) =>
    {
      'id': id,
      'wort': wort,
      'wortart': 'verb',
      'uebersetzung': {
        'fa': ['معنی'],
        'en': ['meaning'],
      },
      'kasus_karte': {
        'typ': typ,
        'fragen': typ == 'dativ' ? ['wem'] : ['wem', 'was'],
      },
      'kasus_saetze': saetze,
      'formen3': ?formen3,
    };

void main() {
  final geben = _verb('verb_geben', 'geben', 'dativ_akkusativ', saetze: [
    {
      'satz': 'Ich gebe dem Mann das Buch.',
      'dativ': ['dem Mann'],
      'akkusativ': ['das Buch'],
    },
  ], formen3: {
    'praesens': 'gibt',
    'praeteritum': 'gab',
    'perfekt': 'hat gegeben',
  });
  final helfen = _verb('verb_helfen', 'helfen', 'dativ');
  final satzkarte = {
    'id': 'zusammenfassung_helfen_dativ_akkusativ_1',
    'wortart': 'zusammenfassung',
    'zusammenfassung': {
      'deck': 'dativ_akkusativ',
      'karten': ['verb_helfen'],
      'satz': 'Sie hilft ihm.',
      'kasus_rollen': {
        'dativ': ['ihm'],
      },
    },
  };
  final byId = <String, Map<String, dynamic>>{
    'verb_geben': geben,
    'verb_helfen': helfen,
    satzkarte['id'] as String: satzkarte,
  };
  final r = Random(3);

  test('kasus_typ: drei Antworten, die richtige aus kasus_karte', () {
    final f = uebungFrage(uebungKasusTyp, helfen, byId,
        schreiben: false, zufall: r)!;
    expect(f.frage, 'helfen + ___');
    expect(f.antwort, 'Dativ');
    expect(f.optionen, ['Dativ', 'Akkusativ', 'Dativ + Akkusativ']);
  });

  test('kasus_artikel: Lücke im Begleiter, Ablenker aus derselben Familie', () {
    for (var i = 0; i < 10; i++) {
      final f = uebungFrage(uebungKasusArtikel, geben, byId,
          schreiben: false, zufall: Random(i))!;
      expect(f.frage.contains('___'), isTrue);
      expect(['dem', 'das'], contains(f.antwort));
      expect(f.optionen, contains(f.antwort));
      expect(f.optionen.every(['der', 'die', 'das', 'dem', 'den'].contains),
          isTrue);
      expect(f.richtig(f.antwort), isTrue);
    }
    // Schachtel ab 3 ⇒ schreiben
    expect(
        uebungFrage(uebungKasusArtikel, geben, byId,
                schreiben: true, zufall: r)!
            .schreiben,
        isTrue);
  });

  test('kasus_pronomen: aus der Satzkarte, ihm oder ihn?', () {
    expect(uebungPasst(uebungKasusPronomen, helfen, byId), isTrue);
    final f = uebungFrage(uebungKasusPronomen, helfen, byId,
        schreiben: false, zufall: r)!;
    expect(f.frage, 'Sie hilft ___.');
    expect(f.antwort, 'ihm');
    expect(f.optionen.toSet(), {'ihm', 'ihn', 'es'});
    // Pronomen zweimal im Satz ⇒ keine Frage (Subjekt könnte gemeint sein)
    final zweimal = _verb('verb_x', 'x', 'akkusativ', saetze: [
      {'satz': 'Sie sieht sie.', 'akkusativ': ['sie']},
    ]);
    expect(uebungPasst(uebungKasusPronomen, zweimal, {'verb_x': zweimal}),
        isFalse);
  });

  test('kasus_stellung: Bausteine ordnen ergibt die Reihenfolge im Satz', () {
    final f = uebungFrage(uebungKasusStellung, geben, byId,
        schreiben: true, zufall: r)!;
    expect(f.ordnen, isTrue);
    expect(f.schreiben, isFalse);
    expect(f.frage, 'Ich gebe ___ ___.');
    expect(f.antwort, 'dem Mann das Buch');
    expect(f.bausteine.toSet(), {'dem Mann', 'das Buch'});
    expect(f.richtig('das Buch dem Mann'), isFalse);
  });

  test('stammformen: richtige Form + Ablenker (Hilfsverb, schwache Form)', () {
    for (var i = 0; i < 12; i++) {
      final f = uebungFrage(uebungStammformen, geben, byId,
          schreiben: false, zufall: Random(i))!;
      expect(['gibt', 'gab', 'hat gegeben'], contains(f.antwort));
      expect(f.optionen.length, greaterThanOrEqualTo(2));
      expect(f.optionen.toSet().length, f.optionen.length);
      if (f.antwort == 'hat gegeben') {
        expect(f.optionen, contains('ist gegeben'));
      }
    }
    expect(uebungPasst(uebungStammformen, helfen, byId), isFalse);
  });

  test('ohne kasus_karte keine Kasus-Übung', () {
    final ohne = {'id': 'verb_y', 'wort': 'y', 'wortart': 'verb'};
    for (final u in uebungenKasus) {
      expect(uebungPasst(u, ohne, {'verb_y': ohne}), isFalse);
    }
  });

  test('vokabKasusMuster: «+ Dativ · Wem?»', () {
    expect(vokabKasusMuster(helfen), '+ Dativ · Wem?');
    expect(vokabKasusMuster(geben), '+ Dativ + Akkusativ · Wem? Was?');
    expect(vokabKasusMuster({'id': 'a'}), isNull);
  });

  test('vokabKasusSaetze / vokabFormen3 aus einer vollen Karte', () {
    final karte = {
      'kasus_karte': {'typ': 'dativ', 'fragen': ['wem']},
      'beispiele': [
        {
          'satz': 'Ich helfe dir.',
          'kasus_rollen': {
            'dativ': ['dir', 'nicht im Satz'],
          },
        },
        {'satz': 'Ohne Rollen.'},
      ],
      'details': {
        'hilfsverb': 'haben',
        'stammformen': {'partizip2': 'geholfen'},
        'konjugation': {
          'praesens': {'er_sie_es': 'hilft'},
          'praeteritum': {'er_sie_es': 'half'},
        },
      },
    };
    expect(vokabKasusSaetze(karte), [
      {
        'satz': 'Ich helfe dir.',
        'dativ': ['dir'],
      },
    ]);
    expect(vokabFormen3(karte),
        {'praesens': 'hilft', 'praeteritum': 'half', 'perfekt': 'hat geholfen'});
  });

  // ── Wächter an den echten Daten (Lukas 2026-12-07) ────────────────────
  group('Deck ③ echte Daten', () {
    final deck = jsonDecode(
        File('assets/data/dativ_akkusativ_data.json').readAsStringSync()) as List;
    Map<String, dynamic> karte(String id) => jsonDecode(
            File('assets/vocab/verb/$id.json').readAsStringSync())
        as Map<String, dynamic>;
    final satzkarten = [
      for (final f in Directory('assets/vocab/zusammenfassung')
          .listSync()
          .whereType<File>()
          .where((f) => f.path.contains('_dativ_akkusativ_')))
        jsonDecode(f.readAsStringSync()) as Map<String, dynamic>,
    ];

    // Ohne Karte nur, was ausdrücklich noch fehlt (Duden nicht erreichbar).
    const nochOhneKarte = {'unterstützen'};

    test('jede Zeile hat ihre Wortkarte mit kasus_karte, Satz und Hinweis', () {
      for (final z in deck.cast<Map<String, dynamic>>()) {
        final w = z['verb_infinitive'] as String;
        final id = z['karte'] as String?;
        if (id == null) {
          expect(nochOhneKarte, contains(w), reason: '$w ohne Karte');
          continue;
        }
        final k = karte(id);
        expect(k['kasus_karte'], isA<Map>(), reason: id);
        final text = jsonEncode(k);
        expect(text.contains(jsonEncode(z['example_de'])), isTrue,
            reason: '$id: Deck-Satz fehlt');
        if ((z['note'] as String).isNotEmpty) {
          expect(text.contains(jsonEncode(z['note'])), isTrue,
              reason: '$id: Deck-Hinweis fehlt');
        }
      }
    });

    test('jede Karte hat Satzkarten; Rollen stehen wörtlich im Satz', () {
      final von = <String, int>{};
      for (final s in satzkarten) {
        final d = s['details'] as Map;
        for (final k in d['karten'] as List) {
          von[k as String] = (von[k] ?? 0) + 1;
        }
        (d['kasus_rollen'] as Map).forEach((_, teile) {
          for (final t in teile as List) {
            expect((d['satz'] as String).contains(t as String), isTrue,
                reason: s['id'] as String);
          }
        });
      }
      for (final z in deck.cast<Map<String, dynamic>>()) {
        if (z['karte'] case final String id) {
          expect(von[id] ?? 0, greaterThanOrEqualTo(2), reason: id);
        }
      }
    });

    test('alle Pronomen und alle Artikel kommen vor (Lukas: alles üben)', () {
      final dat = <String>{}, akk = <String>{};
      for (final s in satzkarten) {
        final r = (s['details'] as Map)['kasus_rollen'] as Map;
        for (final t in (r['dativ'] as List?) ?? const []) {
          dat.add((t as String).split(' ').first);
        }
        for (final t in (r['akkusativ'] as List?) ?? const []) {
          akk.add((t as String).split(' ').first);
        }
      }
      expect(dat, containsAll(['mir', 'dir', 'ihm', 'ihr', 'uns', 'euch',
          'ihnen', 'Ihnen', 'dem', 'der', 'den']));
      expect(akk, containsAll(['mich', 'dich', 'ihn', 'sie', 'es', 'uns',
          'euch', 'Sie', 'den', 'die', 'das']));
    });
  });
}
