// Redemittel ÖSD B2, C1, 1010 und Goethe B2 (Lukas 2026-12-22 «۴ش», 2026-12-23 «۴ت», «۴ث», 2026-12-24 «۴خ») — Karten, Satzkarten
// und die neunzehn Übungen von redemittel_fragen.dart, geprüft an den echten
// Dateien. Lukas' drei Ziele je Redemittel: verstehen, auswendig können,
// Sätze bauen; fester Teil ohne, variabler Teil immer mit Übersetzung.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vox/core/grammatikon/wort_card.dart' show wortBrichtUm;
import 'package:vox/features/leitner/data/redemittel_fragen.dart';
import 'package:vox/features/leitner/data/uebung_fragen.dart' show UebungFrage, uebungKarte;
import 'package:vox/features/vokabular/data/vokab_index.dart';
import 'package:vox/features/vokabular/data/vokab_schema.dart';
import 'package:vox/features/wortschatz/data/vox_buecher.dart';

Map<String, dynamic> _karte(String id) => (jsonDecode(File(
            'assets/vocab/${id.substring(0, id.indexOf('_'))}/$id.json')
        .readAsStringSync()) as Map)
    .cast<String, dynamic>();

void main() {
  final buecher = {
    for (final b in voxBuecherLesen(File(voxBuecherAsset).readAsStringSync()))
      b.id: b,
  };
  final buch = buecher['redemittel_oesd_b2']!;
  final buchC1 = buecher['redemittel_oesd_c1']!;
  final rm = vokabRedemittelZeilen([
    for (final d in vokabRedemittelDateien)
      jsonDecode(File(d).readAsStringSync()),
  ]);
  final buch1010 = buecher['redemittel_1010']!;
  final buchGoethe = buecher['redemittel_goethe_b2']!;
  // Alle Decks zusammen: gemeinsame Redemittel stehen in mehreren Büchern.
  final alle = {
    ...buch.karten, ...buchC1.karten, ...buch1010.karten, ...buchGoethe.karten,
  };
  final karten = {for (final id in alle) id: _karte(id)};
  final byId = <String, Map<String, dynamic>>{
    for (final MapEntry(key: id, value: k) in karten.entries)
      id: {
        'id': id,
        'wort': k['wort'],
        'wortart': k['wortart'],
        'niveau': k['niveau'],
        'uebersetzung': k['uebersetzung'],
        'rm': ?rm[id],
      },
  };
  final wendungen = [
    for (final id in alle) if (id.startsWith('ausdruck_')) id,
  ];
  final deck = (jsonDecode(File('assets/data/redemittel_oesd_b2.json')
          .readAsStringSync()) as List)
      .cast<Map<String, dynamic>>();

  test('jede Deck-Zeile hat ihre Karte mit dem Wortlaut des Decks', () {
    expect(deck.length, 121);
    expect([for (final d in deck) d['karte']], [
      for (final id in buch.karten) if (id.startsWith('ausdruck_')) id,
    ]);
    expect(rm.keys.toSet(), alle);
    for (final d in deck) {
      final k = karten[d['karte']]!;
      expect(k['wort'], d['phrase_de']);
      expect((k['uebersetzung'] as Map)['fa'], [d['phrase_fa']]);
      expect((k['uebersetzung'] as Map)['en'], [d['phrase_en']]);
    }
  });

  test('Karten gültig ohne Warnung', () {
    final warnungen = <String>[];
    for (final k in karten.values) {
      final p = vokabPruefeKarte(k);
      expect(p.fehler, isEmpty, reason: '${k['id']}');
      warnungen.addAll(p.warnungen);
    }
    expect(warnungen, isEmpty);
  });

  test('Übungssätze = Sätze der Karten; keine Markierung bleibt stehen', () {
    for (final MapEntry(key: id, value: z) in rm.entries) {
      final k = karten[id]!;
      final eigene = id.startsWith('ausdruck_')
          ? [for (final b in k['beispiele'] as List) b['satz']]
          : [(k['details'] as Map)['satz']];
      final saetze = [
        for (final s in z['saetze'] as List) rmText('${(s as Map)['satz']}'),
      ];
      expect(saetze, eigene, reason: id);
      for (final s in saetze) {
        expect(s, isNot(matches(r'[{}~_^/]| {2}')), reason: id);
      }
    }
  });

  test('jede Übung: Antwort richtig, Falsches falsch, keine doppelten '
      'Optionen; keine Art fehlt', () {
    final zahl = <String, int>{};
    for (final e in byId.values) {
      for (final u in uebungenRm) {
        if (!rmUebungPasst(u, e, byId)) continue;
        final f = uebungKarte(u, e, byId);
        final wo = '${e['id']} $u';
        expect(f, isNotNull, reason: wo);
        zahl[u] = (zahl[u] ?? 0) + 1;
        expect(f!.antwort.trim(), isNotEmpty, reason: wo);
        expect(uebungenRmSchreiben.contains(u), f.schreiben, reason: wo);
        if (f.optionen.isNotEmpty) {
          expect(f.optionen.toSet().length, f.optionen.length, reason: wo);
          expect(f.optionen, contains(f.antwort), reason: wo);
          final texte = {for (final o in f.optionen) f.zeige(o, true)};
          expect(texte.length, f.optionen.length, reason: '$wo $texte');
        }
        if (f.teilAntworten.isNotEmpty) {
          expect('___'.allMatches(f.frage).length, f.teilAntworten.length,
              reason: wo);
          expect(f.richtig(f.teilAntworten.join('\n')), isTrue, reason: wo);
          expect(f.richtig(f.teilAntworten.map((_) => 'x').join('\n')),
              isFalse, reason: wo);
        } else {
          expect(f.richtig(f.antwort), isTrue, reason: wo);
          expect(f.richtig('x'), isFalse, reason: wo);
        }
      }
    }
    expect(zahl.keys.toSet(), uebungenRm.toSet());
  });

  test('drei Ziele: jedes Redemittel wird verstanden, geübt und gebaut', () {
    const ziele = {
      'verstehen': [
        uebungRmBedeutung, uebungRmUmgekehrt, uebungRmFunktion,
        uebungRmSituation,
      ],
      'auswendig': [uebungRmBuchstaben, uebungRmAnfang, uebungRmSchreiben],
      'bauen': [uebungRmOrdnen, uebungRmWeiter, uebungRmFehler],
    };
    for (final id in wendungen) {
      final da = {
        for (final u in uebungenRm) if (rmUebungPasst(u, byId[id]!, byId)) u,
      };
      for (final MapEntry(key: ziel, value: arten) in ziele.entries) {
        expect(da.intersection(arten.toSet()), isNotEmpty,
            reason: '$id: $ziel');
      }
      // Was danach kommt: für jedes offene Redemittel gefragt. Deck 1010 hat
      // auch Lücken vorn oder in der Mitte («… ist nebensächlich») und
      // Mischformen: dort nur, wo die Daten eine Struktur nennen.
      if (rm[id]!['strukt'] is String) {
        expect(da, contains(uebungRmStruktur), reason: id);
      }
      if (rm[id]!['typ'] != 'ganz' &&
          (buch.karten.contains(id) || buchC1.karten.contains(id))) {
        expect(da, containsAll([uebungRmStruktur, uebungRmWeiter]),
            reason: id);
      }
    }
  });

  test('jedes Wort des festen Teils ist einmal Lücke (Anfang/Mitte/Ende)', () {
    for (final id in wendungen) {
      final z = rm[id]!;
      final woerter = RegExp(r'\p{L}+', unicode: true)
          .allMatches('${z['kern']}')
          .map((m) => m[0]!)
          .toList();
      if (woerter.length < 2) continue;
      final gefragt = <String>[];
      for (final u in [uebungRmAnfang, uebungRmMitte, uebungRmEnde]) {
        final f = uebungKarte(u, byId[id]!, byId);
        if (f == null) continue;
        final a = f.teilAntworten.isEmpty ? [f.antwort] : f.teilAntworten;
        gefragt.addAll(a.join(' ').split(' '));
      }
      expect(gefragt, woerter, reason: id);
    }
  });

  test('Lukas-Beispiel «Meiner Meinung nach»', () {
    final e = byId['ausdruck_meiner_meinung_nach']!;
    // Fester Teil: keine Übersetzung, nur die Sprechabsicht.
    final anfang = uebungKarte(uebungRmAnfang, e, byId)!;
    expect(anfang.frage, '___ nach …');
    expect(anfang.antwort, 'Meiner Meinung');
    expect(anfang.hinweis!['fa'], isNot(contains('به نظر من')));
    // Variabler Teil: mit Übersetzung; danach das Verb.
    final weiter = uebungKarte(uebungRmWeiter, e, byId)!;
    expect(weiter.antwort, 'ist das Wetter gut');
    expect(weiter.optionen, contains('das Wetter ist gut'));
    expect(weiter.hinweis!['fa'], contains('هوا خوب است'));
    final struktur = uebungKarte(uebungRmStruktur, e, byId)!;
    expect(struktur.zeige(struktur.antwort, false),
        rmStrukturText['inv']!['en']);
    final dass = byId['ausdruck_ich_bin_der_meinung_ansicht_dass']!;
    final s2 = uebungKarte(uebungRmStruktur, dass, byId)!;
    expect(s2.frage, isNot(contains('dass')));
    expect(s2.zeige(s2.antwort, false), rmStrukturText['dass']!['en']);
    // Umformen in beide Richtungen.
    expect(uebungKarte(uebungRmUmform, e, byId)!.antwort,
        'Schüler später mit dem Unterricht beginnen sollten');
    expect(uebungKarte(uebungRmUmform, dass, byId)!.antwort,
        'sollten Eltern mehr Zeit für ihre Kinder haben');
  });

  test('gleichwertiges Wort gilt auch: Meinung = Ansicht', () {
    final e = byId['ausdruck_ich_bin_der_meinung_ansicht_dass']!;
    final f = uebungKarte(uebungRmSchreiben, e, byId)!;
    expect(f.richtig('Ich bin der Meinung, dass'), isTrue);
    expect(f.richtig('Ich bin der Ansicht dass'), isTrue);
    expect(f.richtig('Ich bin die Meinung, dass'), isFalse);
  });

  test('Liste: lange Redemittel brechen um, Wörter bleiben eine Zeile', () {
    bool um(String id) => wortBrichtUm(karten[id]!);
    expect(um('ausdruck_meiner_meinung_nach'), isFalse);
    expect(um('ausdruck_ich_bin_der_meinung_ansicht_dass'), isTrue);
    expect(wortBrichtUm({'wortart': 'nomen', 'wort': 'x' * 60}), isFalse);
  });

  test('variabler Teil immer mit Übersetzung', () {
    for (final e in byId.values) {
      for (final u in [
        uebungRmVerb, uebungRmArtikel, uebungRmWeiter, uebungRmBau,
        uebungRmUmform, uebungRmPraep,
      ]) {
        final f = uebungKarte(u, e, byId);
        if (f == null) continue;
        expect(f.hinweis?['fa'], isNotEmpty, reason: '${e['id']} $u');
        expect(f.hinweis?['en'], isNotEmpty, reason: '${e['id']} $u');
      }
    }
  });

  test('falscher Satz ist nie der richtige und hat denselben Zusammenhang',
      () {
    for (final MapEntry(key: id, value: z) in rm.entries) {
      if (z['nr'] != 0) continue;
      final richtig =
          rmText('${((z['saetze'] as List).first as Map)['satz']}');
      final falsch = '${z['falsch']}';
      expect(falsch, isNot(richtig), reason: id);
      // Sonst verrät die Länge die Lösung.
      expect((falsch.length - richtig.length).abs(), lessThan(20),
          reason: '$id: $falsch');
      final w = z['weiter'] as Map?;
      if (w != null) {
        expect({w['richtig'], ...w['falsch'] as List}.length, 4, reason: id);
      }
    }
  });

  test('Goethe B2: jede Karte des Buchs hat Übungen, drei fremde Ablenker', () {
    for (final id in buchGoethe.karten) {
      final arten = [
        for (final u in uebungenRm) if (rmUebungPasst(u, byId[id]!, byId)) u,
      ];
      expect(arten, contains(uebungRmBedeutung), reason: id);
      expect(arten.length, greaterThanOrEqualTo(
          id.startsWith('ausdruck_') ? 6 : 1), reason: id);
      final z = rm[id]!;
      if (z['nr'] != 0) continue;
      final f = [for (final x in z['funktion'] as List) (x as Map)['fa']];
      expect(f.toSet().length, 4, reason: id);
    }
  });

  test('Deck 1010: jede Karte des Buchs hat Übungen, Beispiele', () {
    UebungFrage f(String u, String id) => uebungKarte(u, byId[id]!, byId)!;
    for (final id in buch1010.karten) {
      final arten = [
        for (final u in uebungenRm) if (rmUebungPasst(u, byId[id]!, byId)) u,
      ];
      expect(arten, contains(uebungRmBedeutung), reason: id);
      expect(arten.length, greaterThanOrEqualTo(
          id.startsWith('ausdruck_') ? 6 : 1), reason: id);
    }
    const id = 'ausdruck_ich_stimme_dir_ihnen_zu_denn_da';
    expect(f(uebungRmStruktur, id).antwort, isNotEmpty);
    expect(f(uebungRmWeiter, id).antwort, 'das Wetter ist wirklich schlecht');
    expect(f(uebungRmUmform, id).antwort, 'das Wetter wirklich schlecht ist');
    expect(f(uebungRmUmform, id).frage, contains('weil'));
    // Kein Ablenker aus einer verwandten Sprechabsicht: drei andere Arten.
    for (final id in buch1010.karten) {
      final z = rm[id]!;
      if (z['nr'] != 0) continue;
      final f = [for (final x in z['funktion'] as List) (x as Map)['fa']];
      expect(f.toSet().length, 4, reason: id);
    }
  });

  test('ÖSD C1: eigene Strukturen und Sonderfälle', () {
    UebungFrage f(String u, String id) => uebungKarte(u, byId[id]!, byId)!;
    // Fester Teil ohne Übersetzung.
    final anfang = f(uebungRmAnfang, 'ausdruck_meines_erachtens');
    expect(anfang.antwort, 'Meines');
    expect(anfang.hinweis!['fa'], isNot(contains('به نظر من')));
    // Nach «Jedoch» sind beide Stellungen richtig ⇒ nie als falsch gezeigt.
    final jedoch = byId['ausdruck_jedoch']!;
    final s = uebungKarte(uebungRmStruktur, jedoch, byId)!;
    expect({for (final o in s.optionen) s.zeige(o, false)},
        isNot(contains(rmStrukturText['sv']!['en'])));
    expect(uebungKarte(uebungRmBau, jedoch, byId)!
        .richtig('ich habe nur wenig Zeit'), isTrue);
    // Fragesatz endet mit «?».
    final frage = f(uebungRmWeiter,
        'ausdruck_waere_es_vielleicht_moeglich_dass');
    expect(frage.frage, endsWith('___?'));
    // Lücke mitten im Redemittel muss man nicht tippen.
    final denn = f(uebungRmSchreiben, 'ausdruck_am_wichtigsten_ist_fuer_mich_denn');
    expect(denn.richtig('Am wichtigsten ist für mich, denn'), isTrue);
    expect(denn.richtig('Am wichtigsten ist für mich denn'), isTrue);
    expect(denn.richtig('Am wichtigste ist für mich, denn'), isFalse);
    expect(f(uebungRmUmform, 'ausdruck_autor_xy_betont_dass').antwort,
        'brauchen die Schulen dringend mehr Lehrkräfte');
  });
}
