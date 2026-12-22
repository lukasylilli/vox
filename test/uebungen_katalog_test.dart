// FILE: test/uebungen_katalog_test.dart
// PHASE: Übungen — eine Sammlung, vier Orte (Lukas 2026-12-17,
//        docs/zukunft/UEBUNGEN.md «🗂️»)
//
// Wächter:
//   · Leitner-Decks «Übungen › Niveau › Lektion»: nur Wörter mit Übung,
//     Lektionen zu 20, keine Wort-Zugehörigkeit (kein fester Haken);
//   · Katalog = dieselben Lektionen wie die Decks (eine Einteilung, zwei
//     Orte); Reihenfolge Niveau ⇒ Lektion ⇒ Wort ⇒ Übungsart; rang();
//   · Filter: Niveau/Lektion/Thema/Übungsart, ODER im Bereich, UND zwischen;
//     Zahl je Knopf mit den ÜBRIGEN Filtern;
//   · an den ECHTEN Karten: jedes Auswendiglernen-Deck mit Übungen ist ein
//     Thema; Konnektoren hat Übungen; jede Übung hat Niveau und Lektion;
//   · strikte Trennung im Leitner (Lukas 2026-12-17, «ب»): Wort-Decks üben
//     nur die Wortkarte, «Übungen»-Decks nur Übungen;
//   · feste Form: uebungKarte ist überall gleich (gleiche Optionen, gleiche
//     Reihenfolge) und nie vom Fach abhängig.
import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vox/core/database/app_database.dart';
import 'package:vox/core/database/dao/leitner_dao.dart';
import 'package:vox/core/leitner/leitner_regeln.dart';
import 'package:vox/features/leitner/controllers/leitner_controller.dart';
import 'package:vox/features/vokabular/controllers/vokabular_controller.dart';
import 'package:vox/features/wortschatz/controllers/word_controller.dart';
import 'package:vox/features/leitner/data/standard_decks.dart';
import 'package:vox/features/leitner/data/wort_reihenfolge.dart';
import 'package:vox/features/vokabular/data/vokab_index.dart';
import 'package:vox/features/leitner/data/uebung_fragen.dart';
import 'package:vox/features/leitner/data/uebung_tabelle.dart';
import 'package:vox/features/pruefungen/data/feste_uebungen.dart';
import 'package:vox/features/pruefungen/data/uebungen_katalog.dart';

Map<String, dynamic> _praep(String id, String niveau, String praep) => {
      'id': id,
      'wortart': 'verb',
      'wort': 'denken $praep',
      'niveau': niveau,
      'praep_karte': {
        'praeposition': praep,
        'kasus': 'akkusativ',
        'ohne_praeposition': id,
        'frage_sache': 'wo$praep',
      },
    };

Map<String, dynamic> _ohne(String id, String niveau) =>
    {'id': id, 'wortart': 'nomen', 'wort': id, 'niveau': niveau};

void main() {
  // 25 A1-Wörter mit Übung, 3 B1-Wörter mit Übung, 10 ohne Übung.
  final karten = <Map<String, dynamic>>[
    for (var i = 0; i < 25; i++)
      _praep('v_a1_${i.toString().padLeft(2, '0')}', 'A1', 'an'),
    for (var i = 0; i < 3; i++) _praep('v_b1_$i', 'B1', 'auf'),
    for (var i = 0; i < 10; i++) _ohne('n_$i', 'A1'),
  ];
  final byId = {for (final k in karten) k['id'] as String: k};
  final mitUebung = {
    for (final k in karten)
      if (hatIrgendeineUebung(k, byId)) k['id'] as String,
  };
  final std = standardDecksBerechnen(
    karten: karten,
    altWoerter: const [],
    buecher: const [],
    mitUebung: mitUebung,
  );
  final buecher = <StandardBuch>[
    (id: 'verben', name: 'Verben', woerter: ['v_a1_00', 'v_b1_0']),
  ];
  final k = uebungenKatalogBerechnen(std: std, byId: byId, buecher: buecher);

  test('Decks «Übungen › Niveau › Lektion»: nur Wörter mit Übung', () {
    expect(mitUebung.length, 28);
    final ids = {for (final d in std.decks) d.id};
    expect(ids, containsAll([
      'std:uebungen',
      'std:uebungen:a1',
      'std:uebungen:a1:l1',
      'std:uebungen:a1:l2',
      'std:uebungen:b1',
      'std:uebungen:b1:l1',
    ]));
    expect(std.woerter['std:uebungen:a1:l1']!.length, 20);
    expect(std.woerter['std:uebungen:a1:l2']!.length, 5);
    expect(std.woerter['std:uebungen:a1:l1'], isNot(contains('n_0')));
    expect(istUebungenDeck('std:uebungen:a1:l2'), isTrue);
    expect(istUebungenDeck('std:niveau:a1'), isFalse);
    // Keine Wort-Zugehörigkeit (kein fester Haken in der Deck-Auswahl).
    expect(std.gruppen['v_a1_00']!.any(istUebungenDeck), isFalse);
  });

  test('Katalog: dieselben Lektionen wie die Decks, feste Reihenfolge', () {
    final a1l2 = std.woerter['std:uebungen:a1:l2']!;
    final imKatalog = {
      for (final e in k.eintraege)
        if (e.niveau == 'a1' && e.lektion == 2) e.wortId,
    };
    expect(imKatalog, a1l2.toSet());
    // Reihenfolge: A1 vor B1, Lektion 1 vor 2.
    final erstesB1 = k.eintraege.indexWhere((e) => e.niveau == 'b1');
    final letztesA1 = k.eintraege.lastIndexWhere((e) => e.niveau == 'a1');
    expect(letztesA1 < erstesB1, isTrue);
    expect(k.rang('v_b1_0') > k.rang(a1l2.first), isTrue);
    expect(k.rang('n_0'), greaterThan(1000000));
    // Je Wort jede passende Übungsart.
    expect(
        k.eintraege
            .where((e) => e.wortId == 'v_a1_00')
            .map((e) => e.uebung)
            .toSet(),
        containsAll([uebungPraeposition, uebungKasus, uebungFragewort]));
    expect(k.lektionenMax(), 2);
    expect(k.lektionenMax({'b1'}), 1);
    expect(k.themen(['verben', 'leer']), ['verben']);
  });

  test('Filter: ODER im Bereich, UND zwischen Bereichen; Zahlen', () {
    final nurB1 = uebungenFiltern(
        k, const UebungenFilter(niveaus: {'b1'}));
    expect(nurB1.map((e) => e.wortId).toSet(), {'v_b1_0', 'v_b1_1', 'v_b1_2'});
    final thema = uebungenFiltern(
        k, const UebungenFilter(themen: {'verben'}));
    expect(thema.map((e) => e.wortId).toSet(), {'v_a1_00', 'v_b1_0'});
    final und = uebungenFiltern(k,
        const UebungenFilter(themen: {'verben'}, niveaus: {'a1'}));
    expect(und.map((e) => e.wortId).toSet(), {'v_a1_00'});
    final art = uebungenFiltern(
        k, const UebungenFilter(arten: {uebungKasus}, lektionen: {'2'}));
    expect(art.length, 5);
    // Zahl je Knopf «Niveau» mit dem Thema-Filter, ohne den Niveau-Filter.
    final z = uebungenAnzahlJeWert(
        k,
        const UebungenFilter(themen: {'verben'}, niveaus: {'a1'}),
        UebungenBereich.niveau);
    expect(z['b1'], greaterThan(0));
    // Suche im Wort.
    final s = uebungenFiltern(k, UebungenFilter.leer,
        suche: 'v_b1_2', textVon: (e) => e.wortId);
    expect(s.map((e) => e.wortId).toSet(), {'v_b1_2'});
  });

  // Stufe 2 «alte Übungen ordnen» (Lukas 2026-12-17): feste Übungen
  // (Grammatik + frühere Deck-Quiz) in DERSELBEN Sammlung — je Niveau nach
  // den Wort-Übungen, Lektion 0; Grammatik mit eigenem Filter, Decks als
  // Thema; im Leitner Decks «Übungen › Grammatik/Deck › Niveau › …».
  FesteUebungEingabe fe(String schluessel, String gruppe, String art,
          String niveau,
          {String unter = '', String unterName = '', String einheit = ''}) =>
      (
        schluessel: schluessel,
        gruppe: gruppe,
        unter: unter,
        unterName: unterName,
        art: art,
        niveau: niveau,
        einheit: einheit.isEmpty ? unter : einheit,
      );
  final feste = [
    fe('nebensatz/ex-1', 'grammatik', 'multipleChoice', 'b1',
        unter: 'nebensatz', unterName: 'Nebensätze'),
    fe('nebensatz/bsp-1-matching', 'grammatik', 'matching', 'b1',
        unter: 'nebensatz', unterName: 'Nebensätze'),
    fe('artikel/ex-1', 'grammatik', 'fillBlank', 'a1',
        unter: 'artikel', unterName: 'Artikel'),
    // doppelt ⇒ nur einmal; unbekanntes Niveau/Gruppe ⇒ weg
    fe('artikel/ex-1', 'grammatik', 'fillBlank', 'a1', unter: 'artikel'),
    fe('x/ex-1', 'grammatik', 'fillBlank', 'z9', unter: 'x'),
    fe('y/ex-1', 'unbekannt', 'fillBlank', 'a1'),
    // Deck: 25 Einträge B1 mit je 2 Übungen ⇒ Lektion 1 (20) + 2 (5)
    for (var i = 1; i <= 25; i++) ...[
      fe('redemittel_1010/bsp-$i-bedeutung', 'redemittel_1010', 'bedeutung',
          'b1', einheit: '$i'),
      fe('redemittel_1010/bsp-$i-satzWahl', 'redemittel_1010', 'satzWahl',
          'b1', einheit: '$i'),
    ],
  ];

  test('Feste Übungen: Niveau, Reihenfolge, Filter', () {
    final g = uebungenKatalogBerechnen(
        std: std, byId: byId, buecher: buecher, feste: feste);
    final gr = g.eintraege.where((e) => e.istGrammatik).toList();
    expect(gr.map((e) => e.fest).toList(),
        ['artikel/ex-1', 'nebensatz/ex-1', 'nebensatz/bsp-1-matching']);
    expect(gr.every((e) => e.lektion == 0 && e.wortId.isEmpty), isTrue);
    expect(gr.first.uebung, 'g_fillBlank');
    final deck = g.eintraege.where((e) => e.istFest && !e.istGrammatik);
    expect(deck.length, 50);
    // A1-Grammatik nach allen A1-Wörtern, vor B1; in B1 Grammatik vor Deck.
    final iGa1 = g.eintraege.indexWhere((e) => e.fest == 'artikel/ex-1');
    expect(g.eintraege.lastIndexWhere((e) => e.niveau == 'a1' && !e.istFest),
        lessThan(iGa1));
    expect(g.eintraege.indexWhere((e) => e.niveau == 'b1'), greaterThan(iGa1));
    expect(g.eintraege.indexWhere((e) => e.fest == 'nebensatz/ex-1'),
        lessThan(g.eintraege.indexWhere((e) => e.gruppe == 'redemittel_1010')));
    // Wort-Einträge unverändert; Rang für alles in Sammlungsreihenfolge.
    expect(g.eintraege.where((e) => !e.istFest).length, k.eintraege.length);
    expect(g.rang('artikel/ex-1'), lessThan(g.rang('v_b1_0')));
    expect(g.rang('nebensatz/ex-1'), greaterThan(g.rang('v_b1_0')));
    expect(g.grammatikLektionen, ['artikel', 'nebensatz']);
    expect(g.festeThemen, ['redemittel_1010']);
    expect(g.themen(['verben']), ['verben', 'redemittel_1010']);
    expect(g.arten.take(k.arten.length), k.arten);
    expect(g.arten.skip(k.arten.length),
        ['g_fillBlank', 'g_multipleChoice', 'g_matching', 'g_bedeutung', 'g_satzWahl']);
    // Filter «Grammatik» (Link aus der Lektion) zeigt nur diese Lektion.
    expect(
        uebungenFiltern(g, const UebungenFilter(grammatik: {'nebensatz'}))
            .map((e) => e.fest)
            .toList(),
        ['nebensatz/ex-1', 'nebensatz/bsp-1-matching']);
    // Thema = Deck (Link aus dem Deck) zeigt nur dessen Übungen.
    final redem = uebungenFiltern(
        g, const UebungenFilter(themen: {'redemittel_1010'}));
    expect(redem.length, 50);
    expect(redem.every((e) => e.gruppe == 'redemittel_1010'), isTrue);
    // Thema «verben» schließt Grammatik und Decks aus; Lektion auch.
    expect(uebungenFiltern(g, const UebungenFilter(themen: {'verben'}))
        .any((e) => e.istFest), isFalse);
    expect(uebungenFiltern(g, const UebungenFilter(lektionen: {'1'}))
        .any((e) => e.istFest), isFalse);
    expect(uebungenFiltern(g, const UebungenFilter(niveaus: {'b1'}))
        .where((e) => e.istFest).length, 52);
    expect(uebungenAnzahlJeWert(g, UebungenFilter.leer, UebungenBereich.grammatik),
        {'artikel': 1, 'nebensatz': 2});
    expect(uebungenAnzahlJeWert(g, UebungenFilter.leer, UebungenBereich.thema)
        ['redemittel_1010'], 50);
    expect(uebungenAnzahlJeWert(g, UebungenFilter.leer, UebungenBereich.lektion)
        .containsKey('0'), isFalse);
  });

  test('Leitner: Decks «Übungen › Grammatik/Deck › Niveau › …»', () {
    final s2 = standardDecksBerechnen(
      karten: karten,
      altWoerter: const [],
      buecher: const [],
      mitUebung: mitUebung,
      feste: feste,
    );
    final d = {for (final x in s2.decks) x.id: x};
    expect(d['std:uebungen:grammatik']!.eltern, 'std:uebungen');
    expect(d['std:uebungen:grammatik']!.name, 'Grammatik');
    expect(d['std:uebungen:grammatik:b1']!.virtuell, isFalse);
    expect(d['std:uebungen:grammatik:b1:nebensatz']!.name, 'Nebensätze');
    expect(d['std:uebungen:grammatik:b1:nebensatz']!.virtuell, isTrue);
    expect(s2.woerter['std:uebungen:grammatik:b1:nebensatz'],
        ['nebensatz/ex-1', 'nebensatz/bsp-1-matching']);
    expect(s2.woerter['std:uebungen:grammatik:a1:artikel'], ['artikel/ex-1']);
    expect(d['std:uebungen:redemittel_1010']!.name, '1010 Redemittel');
    expect(s2.woerter['std:uebungen:redemittel_1010:b1:l1']!.length, 40);
    expect(s2.woerter['std:uebungen:redemittel_1010:b1:l2']!.length, 10);
    expect(d['std:uebungen:redemittel_1010:b1:l2']!.name, 'Lektion 2');
    expect(istUebungenDeck('std:uebungen:grammatik:b1:nebensatz'), isTrue);
    // Wort-Übungen unverändert; der Katalog liest weiter nur ihre Lektionen.
    expect(s2.woerter['std:uebungen:a1:l1'], std.woerter['std:uebungen:a1:l1']);
    final g = uebungenKatalogBerechnen(std: s2, byId: byId, feste: feste);
    expect(g.eintraege.where((e) => !e.istFest).length, k.eintraege.length);
    expect(d.containsKey('std:uebungen:y'), isFalse);
  });

  test('Feste Form: dieselbe Karte überall, nie vom Fach abhängig', () {
    final e = byId['v_a1_03']!;
    final a = uebungKarte(uebungPraeposition, e, byId)!;
    final b = uebungKarte(uebungPraeposition, e, byId)!;
    expect(a.optionen, isNotEmpty, reason: 'Auswahl bleibt Auswahl');
    expect(a.optionen, b.optionen);
    expect(a.frage, b.frage);
    // Getippte Übungen bleiben getippt.
    for (final u in uebungenImmerSchreiben) {
      for (final x in byId.values) {
        final f = uebungKarte(u, x, byId);
        if (f != null) expect(f.optionen, isEmpty);
      }
    }
  });

  test('echte Karten: Themen der Decks, Konnektoren mit Übungen', () {
    final liste = File(vokabIndexStueckeDatei);
    if (!liste.existsSync()) {
      markTestSkipped('Wortindex nicht gebaut (dart run tool/vokab_index.dart)');
      return;
    }
    final karten = vokabIndexLesen({
      vokabIndexStueckeDatei: liste.readAsStringSync(),
      for (final p in vokabIndexStueckeLesen(liste.readAsStringSync()))
        p: File(p).readAsStringSync(),
    });
    final byId = {for (final k in karten) k['id'] as String: k};
    final echteStd = standardDecksBerechnen(
      karten: karten,
      altWoerter: const [],
      buecher: const [],
      reihenfolge: wortReihenfolgeLesen(
          File(wortReihenfolgeAsset).readAsStringSync()),
      mitUebung: {
        for (final k in karten)
          if (hatIrgendeineUebung(k, byId)) k['id'] as String,
      },
    );
    final json = jsonDecode(File('assets/buecher/buecher.json')
        .readAsStringSync()) as Map<String, dynamic>;
    final echteBuecher = <StandardBuch>[
      for (final b in json['buecher'] as List)
        (
          id: b['id'] as String,
          name: b['name'] as String,
          woerter: [for (final w in (b['karten'] as List? ?? const [])) '$w'],
        ),
    ];
    final ek = uebungenKatalogBerechnen(
        std: echteStd, byId: byId, buecher: echteBuecher);
    expect(ek.eintraege, isNotEmpty);
    final themen = ek.themen([for (final b in echteBuecher) b.id]);
    expect(themen, contains('konnektoren'));
    // Jedes Buch, dessen Karten Übungen haben, ist ein Thema.
    for (final b in echteBuecher) {
      final hat = b.woerter.any((w) => hatIrgendeineUebung(byId[w], byId) &&
          ['a1', 'a2', 'b1', 'b2', 'c1', 'c2']
              .contains('${byId[w]!['niveau']}'.toLowerCase()));
      expect(themen.contains(b.id), hat, reason: b.id);
    }
    for (final e in ek.eintraege) {
      expect(e.lektion, greaterThan(0));
    }
  });

  test('Leitner: Wort-Decks nur Wortkarte, «Übungen»-Decks nur Übungen',
      () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final dao = LeitnerDao(db);
    final c = ProviderContainer(overrides: [
      databaseProvider.overrideWithValue(db),
      standardDecksProvider.overrideWith((ref) async => std),
      vokabIndexByIdProvider.overrideWith((ref) async => byId),
      uebungTabelleProvider
          .overrideWith((ref) async => uebungTabelleBerechnen(byId)),
    ]);
    addTearDown(c.dispose);
    await c.read(standardDecksEinrichtenProvider.future);
    await dao.deckEinstellen('std:niveau:b1', modus: deckModusWiederholen);
    await dao.deckEinstellen('std:uebungen:b1', modus: deckModusWiederholen);
    await Future<void>.delayed(const Duration(milliseconds: 50));

    final karte = await c.read(deckRechnerProvider.future);
    expect(karte.sitzung('std:niveau:b1'), isNotEmpty);
    expect(karte.sitzung('std:uebungen:b1'), isEmpty,
        reason: '«Übungen» bringt nie die Wortkarte');

    final uebung =
        await c.read(deckRechnerUebungProvider(uebungPraeposition).future);
    expect(uebung.sitzung('std:niveau:b1'), isEmpty,
        reason: 'Wort-Decks bringen keine Übungen');
    expect(uebung.sitzung('std:uebungen:b1'),
        unorderedEquals(['v_b1_0', 'v_b1_1', 'v_b1_2']));
  });
}
