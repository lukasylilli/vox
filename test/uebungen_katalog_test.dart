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
import 'package:vox/features/pruefungen/controllers/feste_uebungen_controller.dart';
import 'package:vox/features/pruefungen/controllers/uebungen_controller.dart';
import 'package:vox/core/database/app_database.dart';
import 'package:vox/core/database/dao/leitner_dao.dart';
import 'package:vox/core/leitner/leitner_regeln.dart';
import 'package:vox/features/leitner/controllers/leitner_controller.dart';
import 'package:vox/features/vokabular/controllers/vokabular_controller.dart';
import 'package:vox/features/wortschatz/controllers/word_controller.dart';
import 'package:vox/features/leitner/data/standard_decks.dart';
import 'package:vox/features/leitner/data/uebungen_umzug.dart';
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
      if (uebungArtenVon(k, byId) case final a when a.isNotEmpty)
        k['id'] as String: a,
  };
  final buecher = <StandardBuch>[
    (id: 'verben', name: 'Verben', woerter: ['v_a1_00', 'v_b1_0']),
  ];
  final std = standardDecksBerechnen(
    karten: karten,
    altWoerter: const [],
    buecher: buecher,
    mitUebung: mitUebung,
  );
  final k = uebungenKatalogBerechnen(std: std, byId: byId, buecher: buecher);

  test('Decks «Übungen › Niveau › Deck › Lektion»: nur Wörter mit Übung', () {
    expect(mitUebung.length, 28);
    final d = {for (final x in std.decks) x.id: x};
    // Direkt unter «Übungen» NUR Niveaus (feste Regel Lukas 2026-12-22).
    expect([for (final x in std.decks) if (x.eltern == 'std:uebungen') x.name],
        ['A1', 'B1']);
    // Deck auf zwei Niveaus ⇒ zwei Ordner, Niveau im Namen.
    expect(d['std:uebungen:a1:verben']!.name, 'Verben A1');
    expect(d['std:uebungen:b1:verben']!.name, 'Verben B1');
    expect(d['std:uebungen:a1:verben']!.eltern, 'std:uebungen:a1:auswendiglernen');
    expect(d['std:uebungen:a1:auswendiglernen']!.name, 'Auswendiglernen');
    expect(d['std:uebungen:a1:auswendiglernen']!.eltern, 'std:uebungen:a1');
    expect(d['std:uebungen:a1:auswendiglernen']!.virtuell, isTrue);
    expect(d['std:uebungen:a1:verben']!.virtuell, isTrue);
    expect(d['std:uebungen:a1']!.virtuell, isFalse);
    expect(std.woerter['std:uebungen:a1:verben:l1'], ['v_a1_00']);
    expect(std.woerter['std:uebungen:b1:verben:l1'], ['v_b1_0']);
    // Bereiche (Lukas 2026-12-25): das Deck in «Auswendiglernen», Karten
    // ohne Deck in «Wörter», keine geht verloren.
    expect(d['std:uebungen:a1:weitere']!.name, 'Wörter');
    expect(d['std:uebungen:a1:weitere']!.eltern, 'std:uebungen:a1');
    // Darin nach Gruppen (Stufe 4, 2026-12-27).
    expect(d['std:uebungen:a1:weitere_praeposition']!.name,
        'Wörter mit Präposition');
    expect(d['std:uebungen:a1:weitere_praeposition']!.eltern,
        'std:uebungen:a1:weitere');
    expect(std.woerter['std:uebungen:a1:weitere_praeposition:l1']!.length, 20);
    expect(std.woerter['std:uebungen:a1:weitere_praeposition:l2']!.length, 4);
    expect({
      for (final e in std.woerter.entries)
        if (istUebungenDeck(e.key)) ...e.value,
    }, mitUebung.keys.toSet());
    expect(istUebungenDeck('std:uebungen:a1:verben:l1'), isTrue);
    expect(istStandardLektion('std:uebungen:a1:verben'), isTrue);
    expect(istStandardLektion('std:uebungen:a1'), isFalse);
    expect(istUebungenDeck('std:niveau:a1'), isFalse);
    // Keine Wort-Zugehörigkeit (kein fester Haken in der Deck-Auswahl).
    expect(std.gruppen['v_a1_00']!.any(istUebungenDeck), isFalse);
  });

  test('Deck auf nur einem Niveau: Name ohne Niveau; Karte in zwei Decks', () {
    final s2 = standardDecksBerechnen(
      karten: karten,
      altWoerter: const [],
      buecher: const [
        (id: 'eins', name: 'Eins', woerter: ['v_b1_1', 'v_b1_0']),
        (id: 'zwei', name: 'Zwei', woerter: ['v_b1_0', 'v_a1_00']),
      ],
      mitUebung: mitUebung,
    );
    final d = {for (final x in s2.decks) x.id: x};
    expect(d['std:uebungen:b1:eins']!.name, 'Eins');
    expect(d['std:uebungen:b1:zwei']!.name, 'Zwei B1');
    expect(s2.woerter['std:uebungen:b1:eins:l1'], ['v_b1_1', 'v_b1_0']);
    expect(s2.woerter['std:uebungen:b1:zwei:l1'], ['v_b1_0']);
    final g = uebungenKatalogBerechnen(std: s2, byId: byId);
    // In der Sammlung einmal; Lektion und Platz je Deck.
    final e = g.eintraege.where((e) => e.wortId == 'v_b1_0').toList();
    expect(e.map((x) => x.uebung).toSet().length, e.length);
    expect(g.ort(e.first)!.deck, 'eins');
    expect(g.ort(e.first, {'zwei'})!.deck, 'zwei');
  });

  test('Katalog: dieselben Lektionen wie die Decks, feste Reihenfolge', () {
    final a1l2 = std.woerter['std:uebungen:a1:weitere_praeposition:l2']!;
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
    expect(k.lektionenMax({'a1'}, {'verben'}), 1);
    expect(k.decks(['verben', 'leer']), ['verben']);
  });

  test('Filter: ODER im Bereich, UND zwischen Bereichen; Zahlen', () {
    final nurB1 = uebungenFiltern(
        k, const UebungenFilter(niveaus: {'b1'}));
    expect(nurB1.map((e) => e.wortId).toSet(), {'v_b1_0', 'v_b1_1', 'v_b1_2'});
    final thema = uebungenFiltern(
        k, const UebungenFilter(bereiche: {'deck:verben'}));
    expect(thema.map((e) => e.wortId).toSet(), {'v_a1_00', 'v_b1_0'});
    final und = uebungenFiltern(k,
        const UebungenFilter(bereiche: {'deck:verben'}, niveaus: {'a1'}));
    expect(und.map((e) => e.wortId).toSet(), {'v_a1_00'});
    final art = uebungenFiltern(
        k, const UebungenFilter(arten: {uebungKasus}, lektionen: {'2'}));
    expect(art.length, 4);
    // Zahl je Knopf «Niveau» mit dem Thema-Filter, ohne den Niveau-Filter.
    final z = uebungenAnzahlJeWert(
        k,
        const UebungenFilter(bereiche: {'deck:verben'}, niveaus: {'a1'}),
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
          {String unter = '',
          String unterName = '',
          String einheit = '',
          int nummer = 0,
          List<String> decks = const []}) =>
      (
        schluessel: schluessel,
        gruppe: gruppe,
        unter: unter,
        unterName: unterName,
        art: art,
        niveau: niveau,
        einheit: einheit.isEmpty ? unter : einheit,
        nummer: nummer,
        platz: nummer,
        ordner: '',
        ordnerName: '',
        decks: decks,
      );
  final feste = [
    fe('nebensatz/ex-1', 'grammatik', 'multipleChoice', 'b1',
        unter: 'nebensatz', unterName: 'Nebensätze', nummer: 3),
    fe('nebensatz/bsp-1-matching', 'grammatik', 'matching', 'b1',
        unter: 'nebensatz', unterName: 'Nebensätze', nummer: 3),
    fe('artikel/ex-1', 'grammatik', 'fillBlank', 'a1',
        unter: 'artikel', unterName: 'Artikel', nummer: 1),
    // doppelt ⇒ nur einmal; unbekanntes Niveau/Gruppe ⇒ weg
    fe('artikel/ex-1', 'grammatik', 'fillBlank', 'a1',
        unter: 'artikel', nummer: 1),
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
    // Lektion = Nummer der Grammatik-Lektion.
    expect(gr.map((e) => e.lektion), [1, 3, 3]);
    expect(gr.every((e) => e.wortId.isEmpty), isTrue);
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
    expect(g.festeDecks, ['redemittel_1010']);
    expect(g.decks(['verben']), ['verben', 'redemittel_1010']);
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
        g, const UebungenFilter(bereiche: {'deck:redemittel_1010'}));
    expect(redem.length, 50);
    expect(redem.every((e) => e.gruppe == 'redemittel_1010'), isTrue);
    // Deck «verben» schließt Grammatik und andere Decks aus; Lektion 1:
    // auch Grammatik-Lektion 1.
    expect(uebungenFiltern(g, const UebungenFilter(bereiche: {'deck:verben'}))
        .any((e) => e.istFest), isFalse);
    expect(
        uebungenFiltern(g, const UebungenFilter(lektionen: {'1'}))
            .where((e) => e.istFest)
            .map((e) => e.fest),
        ['artikel/ex-1']);
    expect(uebungenFiltern(g, const UebungenFilter(niveaus: {'b1'}))
        .where((e) => e.istFest).length, 52);
    expect(uebungenAnzahlJeWert(g, UebungenFilter.leer, UebungenBereich.grammatik),
        {'artikel': 1, 'nebensatz': 2});
    expect(uebungenAnzahlJeWert(g, UebungenFilter.leer, UebungenBereich.bereich)
        ['deck:redemittel_1010'], 50);
    expect(uebungenAnzahlJeWert(g, UebungenFilter.leer, UebungenBereich.lektion)
        .containsKey('0'), isFalse);
  });

  // Lukas 2026-12-24: der Übungs-Knopf des Decks Modalverben zeigt auch die
  // Übungen der beiden Grammatik-Lektionen — dieselben, keine Kopie.
  test('Thema Modalverben: auch die Grammatik-Übungen, jede einmal', () {
    final g = uebungenKatalogBerechnen(
      std: std,
      byId: byId,
      buecher: const [
        (id: 'modalverben', name: 'Modalverben', woerter: ['v_a1_00']),
      ],
      feste: [
        ...feste,
        fe('modalverben/ex-1', 'grammatik', 'fillBlank', 'a1',
            unter: 'modalverben', nummer: 1, decks: ['modalverben']),
        fe('modalverben-vertiefung/ex-1', 'grammatik', 'fillBlank', 'b1',
            unter: 'modalverben-vertiefung',
            nummer: 2,
            decks: ['modalverben']),
      ],
    );
    const thema = UebungenFilter(bereiche: {'deck:modalverben'});
    final liste = uebungenFiltern(g, thema);
    expect([for (final e in liste) if (e.istFest) e.fest],
        ['modalverben/ex-1', 'modalverben-vertiefung/ex-1']);
    expect({for (final e in liste) if (!e.istFest) e.wortId}, {'v_a1_00'});
    expect(uebungenAnzahlJeWert(g, UebungenFilter.leer, UebungenBereich.bereich)
        ['deck:modalverben'], liste.length);
    // Im Deck mit dem Filter «Grammatik» allein auswählbar.
    expect(
        uebungenFiltern(
            g,
            const UebungenFilter(
                bereiche: {'deck:modalverben'}, grammatik: {'modalverben'})).length,
        1);
    expect(g.eintraege.where((e) => e.fest == 'modalverben/ex-1').length, 1);
  });

  test('Leitner: feste Übungen unter «Übungen › Niveau › Grammatik/Deck»', () {
    final s2 = standardDecksBerechnen(
      karten: karten,
      altWoerter: const [],
      buecher: buecher,
      mitUebung: mitUebung,
      feste: feste,
    );
    final d = {for (final x in s2.decks) x.id: x};
    expect([for (final x in s2.decks) if (x.eltern == 'std:uebungen') x.name],
        ['A1', 'B1']);
    expect(d['std:uebungen:b1:grammatik']!.name, 'Grammatik');
    expect(d['std:uebungen:b1:grammatik']!.eltern, 'std:uebungen:b1');
    expect(d['std:uebungen:b1:grammatik:nebensatz']!.name,
        'Lektion 3 · Nebensätze');
    expect(d['std:uebungen:b1:grammatik:nebensatz']!.virtuell, isTrue);
    expect(s2.woerter['std:uebungen:b1:grammatik:nebensatz'],
        ['nebensatz/ex-1', 'nebensatz/bsp-1-matching']);
    expect(s2.woerter['std:uebungen:a1:grammatik:artikel'], ['artikel/ex-1']);
    expect(d['std:uebungen:b1:redemittel_1010']!.name, '1010 Redemittel');
    expect(d['std:uebungen:b1:redemittel_1010']!.eltern,
        'std:uebungen:b1:auswendiglernen');
    expect(s2.woerter['std:uebungen:b1:redemittel_1010:q1']!.length, 40);
    expect(s2.woerter['std:uebungen:b1:redemittel_1010:q2']!.length, 10);
    expect(d['std:uebungen:b1:redemittel_1010:q2']!.name, 'Lektion 2');
    // Wort-Übungen unverändert; der Katalog liest weiter nur ihre Lektionen.
    expect(s2.woerter['std:uebungen:a1:weitere:l1'],
        std.woerter['std:uebungen:a1:weitere:l1']);
    final g = uebungenKatalogBerechnen(std: s2, byId: byId, feste: feste);
    expect(g.eintraege.where((e) => !e.istFest).length, k.eintraege.length);
    expect(d.keys.any((x) => x.endsWith(':y')), isFalse);
  });

  test('Umzug: alte Ordner verschwinden, begonnene Übungen kommen weiter dran',
      () async {
    final s2 = standardDecksBerechnen(
      karten: karten,
      altWoerter: const [],
      buecher: buecher,
      mitUebung: mitUebung,
      feste: feste,
    );
    final alteL2 = s2.uebungenJeNiveau['a1']!.skip(20).toList();
    expect(neueUebungenDecks('std:uebungen:a1:l2', s2, {alteL2.last}),
        ['std:uebungen:a1:weitere_praeposition:l2']);
    expect(neueUebungenDecks('std:uebungen:grammatik:b1:nebensatz', s2, {}),
        ['std:uebungen:b1:grammatik:nebensatz']);
    expect(neueUebungenDecks('std:uebungen:redemittel_1010:b1:l2', s2, {}),
        ['std:uebungen:b1:redemittel_1010:q2']);
    expect(neueUebungenDecks('std:uebungen:grammatik', s2, {}),
        ['std:uebungen:a1:grammatik', 'std:uebungen:b1:grammatik']);
    for (final d in s2.decks) {
      expect(istAltesUebungenDeck(d.id), isFalse, reason: d.id);
    }

    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final dao = LeitnerDao(db);
    await dao.standardDecksAnlegen([
      for (final d in s2.decks)
        if (!d.virtuell)
          (id: d.id, name: d.name, eltern: d.eltern, ordnung: d.ordnung),
      (id: 'std:uebungen:grammatik', name: 'Grammatik', eltern: 'std:uebungen', ordnung: 100),
      (id: 'std:uebungen:grammatik:b1', name: 'B1', eltern: 'std:uebungen:grammatik', ordnung: 0),
      (id: 'std:uebungen:a1:l2', name: 'Lektion 2', eltern: 'std:uebungen:a1', ordnung: 1),
    ]);
    await dao.deckEinstellen('std:uebungen:a1:l2',
        modus: deckModusWiederholen, neuProTag: () => 3);
    await dao.deckEinstellen('std:uebungen:grammatik:b1',
        modus: deckModusWiederholen);
    await dao.bewerten(alteL2.last, uebungPraeposition, gewusst: true);
    final vorher = await dao.fortschritt(alteL2.last, uebungPraeposition);

    await uebungenDecksUmziehen(dao, s2);
    final nach = {for (final d in await dao.decks()) d.id: d};
    expect(nach.keys.any(istAltesUebungenDeck), isFalse);
    expect(nach['std:uebungen:a1:weitere_praeposition:l2']!.modus, deckModusWiederholen);
    expect(nach['std:uebungen:a1:weitere_praeposition:l2']!.neuProTag, 3);
    expect(nach['std:uebungen:b1:grammatik']!.modus, deckModusWiederholen);
    expect((await dao.fortschritt(alteL2.last, uebungPraeposition))!.fach,
        vorher!.fach, reason: 'Fortschritt bleibt');
    // Zweiter Lauf: nichts mehr zu tun.
    await uebungenDecksUmziehen(dao, s2);
    expect((await dao.decks()).length, nach.length);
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
    final echteStd = standardDecksBerechnen(
      karten: karten,
      altWoerter: const [],
      buecher: echteBuecher,
      reihenfolge: wortReihenfolgeLesen(
          File(wortReihenfolgeAsset).readAsStringSync()),
      mitUebung: {
        for (final k in karten)
          if (uebungArtenVon(k, byId) case final a when a.isNotEmpty)
            k['id'] as String: a,
      },
    );
    // Feste Regel Lukas 2026-12-22: unter «Übungen» nur A1 … C2, darunter
    // die Decks; mehrere Niveaus ⇒ Niveau im Namen.
    expect([
      for (final d in echteStd.decks)
        if (d.eltern == 'std:uebungen') d.name,
    ], ['A1', 'A2', 'B1', 'B2', 'C1', 'C2']);
    final namen = {for (final d in echteStd.decks) d.id: d.name};
    for (final n in const ['a1', 'a2', 'b1']) {
      expect(namen['std:uebungen:$n:dativ_akkusativ_verben'],
          'Dativ und Akkusativ Verben ${n.toUpperCase()}');
    }
    expect(namen['std:uebungen:b2:redemittel_oesd_b2'], 'ÖSD Redemittel');
    expect({
      for (final e in echteStd.woerter.entries)
        if (istUebungenDeck(e.key)) ...e.value,
    }.length, karten.where((k) => hatIrgendeineUebung(k, byId)).length);
    final ek = uebungenKatalogBerechnen(
        std: echteStd, byId: byId, buecher: echteBuecher);
    expect(ek.eintraege, isNotEmpty);
    final themen = ek.decks([for (final b in echteBuecher) b.id]);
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

  // Lukas 2026-12-23: unter den Ordnern von «Übungen» steht die Zahl der
  // ÜBUNGEN (vorher «0 Wörter»).
  test('Leitner: Ordner zählen Übungen — wie die Liste, jede einmal', () async {
    final s2 = standardDecksBerechnen(
      karten: karten,
      altWoerter: const [],
      // v_b1_0 liegt in zwei Decks ⇒ im Niveau trotzdem nur einmal.
      buecher: const [
        (id: 'eins', name: 'Eins', woerter: ['v_b1_1', 'v_b1_0']),
        (id: 'zwei', name: 'Zwei', woerter: ['v_b1_0', 'v_a1_00']),
      ],
      mitUebung: mitUebung,
    );
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final dao = LeitnerDao(db);
    final tabelle = uebungTabelleBerechnen(byId);
    final katalog =
        uebungenKatalogBerechnen(std: s2, byId: byId, tabelle: tabelle);
    final c = ProviderContainer(overrides: [
      databaseProvider.overrideWithValue(db),
      standardDecksProvider.overrideWith((ref) async => s2),
      vokabIndexByIdProvider.overrideWith((ref) async => byId),
      festeUebungenProvider.overrideWith((ref) async => const {}),
      uebungTabelleProvider.overrideWith((ref) async => tabelle),
      uebungenKatalogProvider.overrideWith((ref) async => katalog),
    ]);
    addTearDown(c.dispose);
    await c.read(standardDecksEinrichtenProvider.future);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    Future<int> zahl(String d) async =>
        (await c.read(uebungenZaehlerProvider(d).future)).woerter;
    expect(await zahl('std:uebungen'), katalog.eintraege.length);
    expect(await zahl('std:uebungen:b1'),
        katalog.eintraege.where((e) => e.niveau == 'b1').length);
    for (final d in const [
      'std:uebungen:b1:eins:l1',
      'std:uebungen:b1:zwei:l1',
      'std:uebungen:a1:weitere_praeposition:l2',
    ]) {
      expect(await zahl(d), greaterThan(0));
      expect(await zahl(d), (await c.read(deckUebungenProvider(d).future)).length,
          reason: d);
    }
    // Fortschritt: je Übung, die Wortkarte zählt nicht.
    await dao.bewerten('v_b1_0', uebungPraeposition, gewusst: true);
    await dao.bewerten('v_b1_0', uebungBedeutung, gewusst: true);
    await Future<void>.delayed(const Duration(milliseconds: 80));
    final z = await c.read(uebungenZaehlerProvider('std:uebungen:b1').future);
    expect(z.lernt, 1);
    expect(z.neu, z.woerter - 1);
  });
}
