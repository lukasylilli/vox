// Wortschatz 4و — Deck ⑤ Trennbare und untrennbare Verben (Lukas
// 2026-12-08/09): die Übungen trenn_art, trenn_satz, trenn_partizip,
// trenn_zu, trenn_grundverb, trenn_stammformen fragen aus Index-Daten
// (`praefix`, `formen3`, Satzkarten des Decks). Synthetische Karten +
// Wächter an den echten Daten.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:vox/features/leitner/data/uebung_fragen.dart';
import 'package:vox/features/vokabular/data/vokab_index.dart';
import 'package:vox/features/wortschatz/data/vox_buecher.dart';

Map<String, dynamic> _verb(String id, String wort, String praefix,
        String grund, String art, Map<String, String> formen,
        {bool sich = false}) =>
    {
      'id': id,
      'wort': wort,
      'wortart': 'verb',
      'uebersetzung': {
        'fa': ['معنی'],
        'en': ['meaning'],
      },
      'praefix': {
        'praefix': praefix,
        'grundverb': grund,
        'art': art,
        if (sich) 'sich': true,
      },
      'formen3': formen,
    };

Map<String, dynamic> _satz(String id, String karte, String satz) => {
      'id': id,
      'wort': 'x',
      'wortart': 'zusammenfassung',
      'uebersetzung': {
        'fa': ['ترجمه'],
        'en': ['translation'],
      },
      'zusammenfassung': {
        'deck': 'trennbar',
        'karten': [karte],
        'satz': satz,
        'kasus_rollen': {
          'akkusativ': ['dich'],
        },
      },
    };

void main() {
  final abholen = _verb('verb_abholen_2', 'abholen', 'ab', 'holen', 'trennbar',
      {'praesens': 'holt ab', 'praeteritum': 'holte ab', 'perfekt': 'hat abgeholt'});
  final verstehen = _verb('verb_verstehen_2', 'verstehen', 'ver', 'stehen',
      'untrennbar', {
    'praesens': 'versteht',
    'praeteritum': 'verstand',
    'perfekt': 'hat verstanden',
  });
  final vorbereiten = _verb('verb_vorbereiten', 'vorbereiten', 'vor',
      'bereiten', 'trennbar', {
    'praesens': 'bereitet vor',
    'praeteritum': 'bereitete vor',
    'perfekt': 'hat vorbereitet',
  });
  final festhalten = _verb('verb_festhalten_3', 'festhalten', 'fest', 'halten',
      'trennbar', {
    'praesens': 'hält fest',
    'praeteritum': 'hielt fest',
    'perfekt': 'hat festgehalten',
  }, sich: true);
  final byId = <String, Map<String, dynamic>>{
    for (final e in [
      abholen,
      verstehen,
      vorbereiten,
      festhalten,
      _satz('zusammenfassung_abholen_trennbar_1', 'verb_abholen_2',
          'Ich hole dich ab.'),
      // «auf» zweimal ⇒ keine Lücke (die Antwort stünde in der Frage)
      _satz('zusammenfassung_abholen_trennbar_2', 'verb_abholen_2',
          'Ich hole dich ab, ab morgen.'),
      _satz('zusammenfassung_verstehen_trennbar_1', 'verb_verstehen_2',
          'Verstehst du dich?'),
    ])
      e['id'] as String: e,
  };
  UebungFrage f(String u, Map<String, dynamic> e, [int s = 0]) =>
      uebungFrage(u, e, byId, schreiben: false, zufall: Random(s))!;

  test('trenn_art: trennbar / untrennbar, Bedeutung als Hinweis', () {
    expect(f(uebungTrennArt, abholen).antwort, trennJa);
    expect(f(uebungTrennArt, verstehen).antwort, trennNein);
    expect(f(uebungTrennArt, festhalten).frage, 'sich festhalten');
    expect(f(uebungTrennArt, abholen).hinweis!['fa'], 'معنی');
  });

  test('trenn_satz: getippt, nur trennbar, Vorsilbe genau einmal', () {
    expect(uebungenImmerSchreiben, contains(uebungTrennSatz));
    for (var s = 0; s < 10; s++) {
      final x = f(uebungTrennSatz, abholen, s);
      expect(x.frage, 'Ich hole dich ___.');
      expect(x.antwort, 'ab');
      expect(x.hinweis!['fa'], 'ترجمه');
    }
    expect(uebungPasst(uebungTrennSatz, verstehen, byId), isFalse);
  });

  test('trenn_partizip: ge an der richtigen Stelle', () {
    final a = f(uebungTrennPartizip, abholen);
    expect(a.frage, 'er holt ab  ⇒  er hat ___');
    expect(a.antwort, 'abgeholt');
    expect(a.optionen.length, 4);
    expect(
        {'abgeholt', 'geabholt', 'abholt', 'abholen', 'abgeholen'}
            .containsAll(a.optionen),
        isTrue);
    final v = f(uebungTrennPartizip, verstehen);
    expect(v.antwort, 'verstanden');
    expect(v.optionen, contains('verstanden'));
    expect(v.optionen.toSet().length, v.optionen.length);
    expect(v.optionen.toSet().intersection({'geverstanden', 'vergestanden'}),
        isNotEmpty);
    // vor·bereitet hat kein ge ⇒ keine Frage (nie raten)
    expect(uebungPasst(uebungTrennPartizip, vorbereiten, byId), isFalse);
  });

  test('trenn_zu: abzuholen / zu verstehen, sich bleibt davor', () {
    expect(f(uebungTrennZu, abholen).antwort, 'abzuholen');
    expect(f(uebungTrennZu, abholen).optionen, contains('zu abholen'));
    expect(f(uebungTrennZu, verstehen).antwort, 'zu verstehen');
    expect(f(uebungTrennZu, verstehen).optionen, contains('verzustehen'));
    expect(f(uebungTrennZu, vorbereiten).antwort, 'vorzubereiten');
    expect(f(uebungTrennZu, festhalten).antwort, 'sich festzuhalten');
  });

  test('trenn_grundverb: «holen ⇒ ___holen» ⇒ ab, vier Optionen', () {
    final x = f(uebungTrennGrundverb, abholen);
    expect(x.frage, 'holen  ⇒  ___holen');
    expect(x.antwort, 'ab');
    expect(x.optionen.length, 4);
    expect(x.optionen.toSet().length, 4);
  });

  test('trenn_stammformen: Ablenker mit falscher Trennung', () {
    final a = <String>{};
    for (var s = 0; s < 30; s++) {
      final x = f(uebungTrennStammformen, abholen, s);
      a.add(x.antwort);
      if (x.antwort == 'holt ab') expect(x.optionen, contains('abholt'));
    }
    expect(a, {'holt ab', 'holte ab', 'hat abgeholt'});
    for (var s = 0; s < 30; s++) {
      final x = f(uebungTrennStammformen, verstehen, s);
      if (x.antwort == 'versteht') expect(x.optionen, contains('steht ver'));
    }
    // sich obligatorisch ⇒ übt refl_stammformen
    expect(uebungPasst(uebungTrennStammformen, festhalten, byId), isFalse);
  });

  test('Index: praefix nur mit ausdrücklicher Vorsilbe, nie bei Präpositionskarten',
      () {
    Map<String, dynamic> k(String wort, Map<String, dynamic> d,
            {bool praep = false}) =>
        {
          'id': 'verb_x',
          'wort': wort,
          'wortart': 'verb',
          'details': d,
          if (praep) 'praep_karte': {'praeposition': 'auf'},
        };
    expect(
        vokabPraefixEintrag(k('abholen', {
          'trennbar': true,
          'praefix': {'praefix': 'ab', 'grundverb': 'holen'},
        })),
        {'praefix': 'ab', 'grundverb': 'holen', 'art': 'trennbar'});
    expect(
        vokabPraefixEintrag(k('festhalten', {
          'trennbar': true,
          'reflexiv': 'obligatorisch',
          'praefix': {'praefix': 'fest', 'grundverb': 'halten'},
        }))!['sich'],
        isTrue);
    // ohne «praefix» ⇒ nichts
    expect(vokabPraefixEintrag(k('anrufen', {'trennbar': true})), isNull);
    // Präpositionskarte ⇒ nichts
    expect(
        vokabPraefixEintrag(k('aufpassen auf', {
          'trennbar': true,
          'praefix': {'praefix': 'auf', 'grundverb': 'passen'},
        }, praep: true)),
        isNull);
    // Wort beginnt nicht mit der Vorsilbe ⇒ nichts
    expect(
        vokabPraefixEintrag(k('holen', {
          'trennbar': true,
          'praefix': {'praefix': 'ab', 'grundverb': 'holen'},
        })),
        isNull);
  });

  // ── Wächter an den echten Daten ───────────────────────────────────────
  group('Deck ⑤ echte Daten', () {
    final deck = (jsonDecode(
            File('assets/data/trennbar_data.json').readAsStringSync()) as List)
        .cast<Map<String, dynamic>>();
    Map<String, dynamic>? karte(String id) {
      final f = File(
          'assets/vocab/${id.substring(0, id.indexOf('_'))}/$id.json');
      return f.existsSync()
          ? jsonDecode(f.readAsStringSync()) as Map<String, dynamic>
          : null;
    }

    test('jede Zeile: Wortkarte + alle Karten vorhanden, Buch = Zeilen', () {
      final buch = voxBuecherLesen(File(voxBuecherAsset).readAsStringSync())
          .firstWhere((b) => b.id == 'trennbare_untrennbare_verben');
      final alle = <String>[];
      for (final z in deck) {
        final id = z['karte'] as String?;
        expect(id, isNotNull, reason: '${z['verb_infinitive']} ohne Karte');
        final karten = (z['karten'] as List).cast<String>();
        expect(karten, contains(id));
        for (final k in karten) {
          expect(karte(k), isNotNull, reason: k);
          if (!alle.contains(k)) alle.add(k);
        }
      }
      expect(buch.karten, alle);
    });

    test('Satzkarten: ≥2 je Zeile, zeigen auf die Wortkarte; trennbar ⇒ '
        'Vorsilbe abgetrennt im Satz', () {
      for (final z in deck) {
        final k = karte(z['karte'] as String)!;
        final saetze = [
          for (final id in (z['karten'] as List).cast<String>())
            if (id.startsWith('zusammenfassung_')) karte(id)!,
        ];
        expect(saetze.length, greaterThanOrEqualTo(2), reason: z['karte']);
        final d = k['details'] as Map;
        final praefix = (d['praefix'] as Map?)?['praefix'] as String?;
        for (final s in saetze) {
          final sd = s['details'] as Map;
          expect(sd['deck'], 'trennbar');
          expect((sd['karten'] as List).first, z['karte']);
          if (d['trennbar'] == true && praefix != null) {
            final w = (sd['satz'] as String)
                .toLowerCase()
                .split(RegExp(r'[^\p{L}]+', unicode: true));
            expect(w, contains(praefix.toLowerCase()), reason: s['id']);
          }
        }
      }
    });

    // Lukas 2026-12-09 (آموزش ویژه): Etikett je Zeile = details.trennbar
    // der Wortkarte; Mini-Quiz stimmt mit den Deck-Karten überein.
    test('Etikett trennbar = Wortkarte; آموزش ویژه + Mini-Quiz stimmen', () {
      final trennt = <String, bool>{};
      for (final z in deck) {
        final k = karte(z['karte'] as String)!;
        expect(z['trennbar'], (k['details'] as Map)['trennbar'],
            reason: z['karte']);
        trennt['${k['wort']}'] = z['trennbar'] as bool;
      }
      final g = jsonDecode(File('assets/data/trennbar_grammar.json')
          .readAsStringSync()) as Map<String, dynamic>;
      final l = (g['spezial_lektionen'] as List).cast<Map<String, dynamic>>();
      expect([for (final x in l) x['section_id']],
          ['spezial_welche_praefixe', 'spezial_doppelverben']);
      final quiz = (l.first['quiz'] as List).cast<Map<String, dynamic>>();
      expect(quiz.length, greaterThanOrEqualTo(8));
      for (final q in quiz) {
        expect(trennt.containsKey(q['de']), isTrue, reason: q['de']);
        expect(q['antwort'], trennt[q['de']]! ? trennJa : trennNein,
            reason: q['de']);
        expect(q['fa'], isNotEmpty);
        expect(q['en'], isNotEmpty);
      }
    });

    test('Übungen: jede Deck-Karte mit Vorsilbe hat trenn_art; trenn_satz '
        'für die meisten trennbaren', () {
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
      var art = 0, satz = 0, trennbar = 0;
      for (final z in deck) {
        final e = byId[z['karte']];
        expect(e, isNotNull, reason: z['karte']);
        if (e!['praefix'] == null) continue;
        art++;
        expect(uebungPasst(uebungTrennArt, e, byId), isTrue);
        if ((e['praefix'] as Map)['art'] == trennJa) {
          trennbar++;
          if (uebungPasst(uebungTrennSatz, e, byId)) satz++;
        }
      }
      expect(art, greaterThan(90));
      expect(satz, greaterThan(trennbar * 0.85));
    });
  });
}
