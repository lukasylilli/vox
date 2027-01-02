// FILE: test/grammatik_niveautest_test.dart
// PHASE: فاز G → G7b (2026-09-16) · فاز LAUNCH → L.2e
// PURPOSE: Kombinierter Niveau-Test A1–C2.
//
// Wächter:
//   · Einstellungen = Quelle (10 Fragen, 70 %, A1–C2), unbrauchbare ⇒ kein Test
//   · jedes Niveau bis C1 hat Fragen, nur aus Lektionen dieses Niveaus, ohne transform
//   · ein Durchgang zieht höchstens 10, keine doppelt; C2 hat nur 3
//   · steht in Prüfungen › Prüfung › Grammatikprüfung, nicht in Grammatik,
//     und trägt Schlagwörter (Lukas 2026-12-27)
//   · Seite: Einführung → Fragen; Ergebnis „bestanden/nicht bestanden"
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vox/core/l10n/app_l10n.dart';
import 'package:vox/features/grammatik/controllers/grammar_catalog_controller.dart';
import 'package:vox/features/grammatik/controllers/grammar_controller.dart';
import 'package:vox/features/grammatik/controllers/grammatik_lektion_controller.dart';
import 'package:vox/features/grammatik/controllers/grammatik_pruefung_controller.dart';
import 'package:vox/features/grammatik/models/grammar_catalog.dart';
import 'package:vox/features/grammatik/models/grammatik_lektion.dart';
import 'package:vox/features/grammatik/models/grammatik_niveautest.dart';
import 'package:vox/features/grammatik/models/grammatik_ordner.dart';
import 'package:vox/features/grammatik/models/grammatik_uebung.dart';
import 'package:vox/features/grammatik/screens/grammatik_niveautest_screen.dart';
import 'package:vox/features/grammatik/screens/grammatik_ordner_screen.dart';
import 'package:vox/features/grammatik/screens/grammatik_pruefung_screen.dart';
import 'package:vox/features/grammatik/widgets/uebung_karte.dart';
import 'package:vox/features/grammatik/widgets/uebungs_sitzung.dart';
import 'package:vox/features/pruefungen/data/pruefungs_schlagwoerter.dart';

Map<String, dynamic> lies(String pfad) =>
    jsonDecode(File(pfad).readAsStringSync()) as Map<String, dynamic>;

Widget app(Widget kind,
        {String sprache = 'en', List<Override> overrides = const []}) =>
    ProviderScope(
      overrides: overrides,
      child: MaterialApp(
        locale: Locale(sprache),
        supportedLocales: AppL10n.supportedLocales,
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: kind,
      ),
    );

void main() {
  final lektionen = <String, GrammatikLektion>{};
  final uebungen = <String, List<GrammatikUebung>>{};
  for (final pfad in grammatikContentFiles) {
    final d = lies(pfad);
    for (final l in (d['lessons'] as List)) {
      final lek = GrammatikLektion.fromJson(l as Map<String, dynamic>);
      lektionen[lek.slug] = lek;
    }
    for (final e in (d['exercises'] as List)) {
      final u = GrammatikUebung.ausJson(e as Map<String, dynamic>);
      if (u != null) (uebungen[u.lektionSlug] ??= []).add(u);
    }
  }
  final niveauTest = GrammatikNiveauTest.ausJson(lies(grammatikNiveauTestDatei))!;

  // Die beiden Bücher des Lehrgangs enden bei C1 (Lukas 2026-12-28): seit der
  // Einordnung 2026-12-29 hat C2 keine Lektion und darum keinen Test.
  final mitTest = [for (final n in niveauTest.niveaus) if (n != 'C2') n];

  final katalog =
      GrammatikKatalog.fromJson(lies('assets/data/grammatik_katalog.json'));

  List<Override> overrides() => [
        grammatikKatalogProvider.overrideWith((ref) async => katalog),
        grammatikLektionenProvider.overrideWith((ref) async => lektionen),
        grammatikUebungenProvider.overrideWith((ref) async => uebungen),
        grammatikNiveauTestProvider.overrideWith((ref) async => niveauTest),
      ];

  group('Einstellungen', () {
    test('wie in der Quelle', () {
      expect(niveauTest.fragenProNiveau, 10);
      expect(niveauTest.bestehensQuote, 0.7);
      expect(niveauTest.quoteProzent, 70);
      expect(niveauTest.niveaus, ['A1', 'A2', 'B1', 'B2', 'C1', 'C2']);
      // Die Datei stammt aus der Quelle — dort steht dieselbe Einstellung.
      final quelle =
          File('old files Lukasalmani/1/Grammatik').readAsStringSync();
      expect(quelle, contains('"questionsPerLevel": 10'));
      expect(quelle, contains('"passThreshold": 0.7'));
    });

    test('unbrauchbare Einstellungen ⇒ kein Test', () {
      Map<String, dynamic> mit(Map<String, dynamic> c) => {'config': c};
      const gut = {
        'questionsPerLevel': 10,
        'passThreshold': 0.7,
        'levels': ['A1'],
      };
      expect(GrammatikNiveauTest.ausJson(mit(gut)), isNotNull);
      expect(GrammatikNiveauTest.ausJson({}), isNull);
      expect(GrammatikNiveauTest.ausJson(mit({...gut, 'questionsPerLevel': 0})),
          isNull);
      expect(GrammatikNiveauTest.ausJson(mit({...gut, 'passThreshold': 1.5})),
          isNull);
      expect(GrammatikNiveauTest.ausJson(mit({...gut, 'levels': []})), isNull);
      expect(GrammatikNiveauTest.ausJson(mit({...gut, 'levels': [1]})), isNull);
    });
  });

  group('Fragen', () {
    test('jedes Niveau bis C1 hat Fragen — nur passende Lektionen, ohne transform', () {
      for (final n in mitTest) {
        final vorrat = niveauTest.vorrat(n, lektionen, uebungen);
        expect(vorrat, isNotEmpty, reason: n);
        for (final u in vorrat) {
          expect(lektionen[u.lektionSlug]!.levels, contains(n),
              reason: '${u.schluessel} gehört nicht zu $n');
          expect(u.art, isNot(UebungsArt.transform), reason: u.schluessel);
        }
        expect(vorrat.map((u) => u.schluessel).toSet().length, vorrat.length,
            reason: '$n: doppelt');
      }
    });

    test('Vorratsgrößen (Stand der Inhalte)', () {
      final groesse = {
        for (final n in niveauTest.niveaus)
          n: niveauTest.vorrat(n, lektionen, uebungen).length,
      };
      // A1: 86 aus der alten Quelle + 5 aus Buch-Lektion 1 (personalpronomen,
      // L.6 2026-09-18; die sechste ist transform und zählt hier nie mit)
      // + 3 aus Buch-Lektion 2 (konjugation-praesens, L.6 2026-09-18;
      // multipleChoice/fillBlank, keine transform/wordOrder).
      // B1/B2: je + 4 aus adjektive-als-nomen (Vier Fälle Fall 4, 2026-11-15).
      // Lukas-PDF Modalverben (2026-12-15): A1/A2 je + 17 (modalverben),
      // B1/B2/C1 je + 15 (modalverben-vertiefung, ohne die eine transform).
      // Dativ/Akkusativ (2026-12-25): 11 Lektionen, jede genau ein Niveau.
      // Reflexivverben (2026-12-25): 10 Lektionen, ebenso.
      // Trennbare und untrennbare Verben (2026-12-25): 8 Lektionen, ebenso.
      // Unregelmäßige Verben (2026-12-25): 13 Lektionen, ebenso.
      // Modalverben (2026-12-26): 19 Lektionen, A1 bis C2, ebenso (die
      // früheren Zählungen je Niveau oben gelten für die alten zwei).
      // Verben mit Präpositionen (2026-12-26): 17 Lektionen, ebenso.
      // Nomen · Verb · Adjektiv + Präposition (2026-12-26): 19 Lektionen.
      // Satzkonnektoren (28), Nomen-Verb-Verbindungen (11) und
      // Goethe B2 (40), ÖSD B2 (38), ÖSD C1 (47) und 1010 (62), 2026-12-26;
      // seit 2026-12-27 mit mindestens 8 geschriebenen Übungen je Lektion.
      // Buch-Kapitel A36–A39 (2026-12-29): A2 + 166, B1 + 49 — 227 neue
      // Übungen ohne die 12 transform.
      expect(groesse, {
        'A1': 1283, 'A2': 1058, 'B1': 1676, 'B2': 2187, 'C1': 1034, 'C2': 0,
      });
      expect(niveauTest.vorrat('a1', lektionen, uebungen).length, 1283,
          reason: 'Kleinschreibung aus der Route');
      expect(niveauTest.vorrat('X9', lektionen, uebungen), isEmpty);
    });

    test('mit Zufall: Beispiel-Übungen dazu, aber kein Satzbau daraus (G7c)', () {
      for (final n in mitTest) {
        final fest = niveauTest.vorrat(n, lektionen, uebungen);
        final mit = niveauTest.vorrat(n, lektionen, uebungen, zufall: Random(3));
        final erzeugt = mit.where((u) => u.ausBeispiel).toList();
        expect(mit.length, fest.length + erzeugt.length, reason: n);
        expect(erzeugt, isNotEmpty, reason: n);
        for (final u in erzeugt) {
          expect(u.art, isNot(UebungsArt.wordOrder), reason: u.schluessel);
          expect(lektionen[u.lektionSlug]!.levels, contains(n));
        }
        expect(mit.map((u) => u.schluessel).toSet().length, mit.length,
            reason: '$n: doppelt');
      }
    });

    test('ein Durchgang: höchstens 10, keine doppelt, zufällig', () {
      final a1 = niveauTest.vorrat('A1', lektionen, uebungen);
      final eins = niveauTest.ziehe(a1, Random(1));
      final zwei = niveauTest.ziehe(a1, Random(2));
      expect(eins.length, 10);
      expect(eins.map((u) => u.schluessel).toSet().length, 10);
      expect(eins.map((u) => u.schluessel).toList(),
          isNot(zwei.map((u) => u.schluessel).toList()));
      final c1 = niveauTest.ziehe(niveauTest.vorrat('C1', lektionen, uebungen), Random(1));
      expect(c1.length, 10);
    });
  });

  group('Seite', () {
    for (final sprache in const ['en', 'fa']) {
      testWidgets('Einführung → erste Frage ($sprache)', (tester) async {
        tester.view.physicalSize = const Size(900, 3000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(app(
          GrammatikNiveauTestScreen(level: 'b1', zufall: Random(7)),
          sprache: sprache,
          overrides: overrides(),
        ));
        await tester.pump();
        await tester.pump();
        expect(tester.takeException(), isNull);
        final start = sprache == 'fa' ? 'شروع آزمون' : 'Start the test';
        expect(find.text(start), findsOneWidget);
        await tester.tap(find.text(start));
        await tester.pump();
        expect(find.byType(UebungKarte), findsOneWidget);
        final fortschritt =
            sprache == 'fa' ? 'تمرین 1 از 10' : 'Exercise 1 of 10';
        expect(find.text(fortschritt), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('Niveau ohne Test ⇒ „به‌زودی", kein Absturz', (tester) async {
      await tester.pumpWidget(app(
        const GrammatikNiveauTestScreen(level: 'x9'),
        overrides: overrides(),
      ));
      await tester.pump();
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.byType(UebungKarte), findsNothing);
    });

    testWidgets('Karte im Katalog nur für Niveaus mit Test', (tester) async {
      await tester.pumpWidget(app(
        const Scaffold(
          body: Column(children: [
            NiveauTestKarte(level: 'c1'),
            NiveauTestKarte(level: 'c2'),
            NiveauTestKarte(level: 'x9'),
          ]),
        ),
        overrides: overrides(),
      ));
      await tester.pump();
      await tester.pump();
      expect(find.text('Level test C1'), findsOneWidget);
      expect(find.text('Level test C2'), findsNothing);
      expect(find.text('Level test X9'), findsNothing);
      expect(find.text('10 random questions from the C1 lessons — pass mark 70%'),
          findsOneWidget);
    });
  });

  group('Ort und Schlagwörter (Lukas 2026-12-27)', () {
    Future<Map<String, NiveauPruefung>> pruefungen() {
      final c = ProviderContainer(overrides: overrides());
      addTearDown(c.dispose);
      return c.read(niveauPruefungenProvider.future);
    }

    test('jeder Test trägt alle Merkmale', () async {
      final p = await pruefungen();
      expect(p.keys, [for (final n in mitTest) n.toLowerCase()]);
      final themen = {for (final s in katalog.schlagwoerter) s.id: s.de};
      for (final MapEntry(key: n, value: t) in p.entries) {
        final s = t.schlagwoerter;
        for (final m in PruefungsMerkmal.values) {
          expect(s.von(m), isNotEmpty, reason: '$n: ${m.name}');
        }
        expect(s.von(PruefungsMerkmal.niveau), {n});
        expect(themen.keys, containsAll(s.von(PruefungsMerkmal.thema)));
        // Jeder Wert hat einen Namen, jeder Name ist ein echter Hashtag.
        final h = s.hashtags(themen: themen);
        expect(h.length, s.werte.values.expand((w) => w).length);
        expect(h.toSet().length, h.length);
        for (final x in h) {
          expect(x, matches(RegExp(r'^#[A-Za-z0-9ÄÖÜäöüß]+$')));
        }
      }
    });

    test('Themen = genau die der Lektionen, aus denen gezogen wird', () async {
      final p = await pruefungen();
      for (final n in p.keys) {
        final slugs = {
          for (final u in niveauTest.vorrat(n, lektionen, uebungen))
            u.lektionSlug,
        };
        expect(p[n]!.schlagwoerter.von(PruefungsMerkmal.thema), {
          for (final e in katalog.eintraege)
            if (slugs.contains(e.slug)) ...e.schlagwoerter,
        });
      }
    });

    test('Filter: ein Wert je Merkmal genügt, alle Merkmale müssen passen',
        () async {
      final a1 = (await pruefungen())['a1']!.schlagwoerter;
      const m = PruefungsMerkmal.values;
      expect(a1.passt(const {}), isTrue);
      expect(a1.passt({for (final x in m) x: const {}}), isTrue);
      expect(a1.passt({PruefungsMerkmal.niveau: {'a1', 'b2'}}), isTrue);
      expect(
          a1.passt({
            PruefungsMerkmal.niveau: {'b2'},
            PruefungsMerkmal.auswahl: {'zufall'},
          }),
          isFalse);
    });

    for (final sprache in const ['fa', 'en']) {
      testWidgets('in Prüfungen ja, in Grammatik nein ($sprache, schmal)',
          (tester) async {
        tester.view.physicalSize = const Size(360, 3000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final karte = find.byKey(const ValueKey('niveautest_a1'));

        await tester.pumpWidget(app(const GrammatikPruefungenScreen(),
            sprache: sprache, overrides: overrides()));
        await tester.pumpAndSettle();
        expect(karte, findsOneWidget);
        for (final h in ['#A1', '#Grammatik', '#Niveautest', '#Zufallsfragen']) {
          expect(find.descendant(of: karte, matching: find.text(h)),
              findsOneWidget);
        }
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(app(
            const GrammatikOrdnerScreen(
                ansicht: GrammatikAnsicht.niveau, pfad: ['a1']),
            sprache: sprache,
            overrides: [
              ...overrides(),
              lessonsByLevelProvider.overrideWith((ref, _) => Stream.value(const [])),
            ]));
        await tester.pump();
        await tester.pump();
        expect(find.byType(ListView), findsOneWidget);
        expect(find.byType(NiveauTestKarte), findsNothing);
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('Ergebnis', () {
    Future<void> beantworte(
        WidgetTester tester, List<GrammatikUebung> fragen, int richtig) async {
      for (var i = 0; i < fragen.length; i++) {
        final u = fragen[i];
        final wahl = i < richtig
            ? u.loesung
            : u.optionen.firstWhere((o) => o != u.loesung);
        await tester.tap(find
            .descendant(
                of: find.byType(OutlinedButton), matching: find.text(wahl))
            .first);
        await tester.pump();
        await tester.tap(find.byKey(uebungWeiterKey));
        await tester.pump();
      }
    }

    final mc = [
      for (final l in uebungen.values)
        for (final u in l)
          if (u.art == UebungsArt.multipleChoice) u,
    ].take(10).toList();

    testWidgets('7 von 10 ⇒ bestanden', (tester) async {
      tester.view.physicalSize = const Size(900, 3000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      var neu = 0;
      final fertig = <(int, int)>[];
      await tester.pumpWidget(app(Scaffold(
        body: UebungsSitzung(
          uebungen: mc,
          bestehensQuote: 0.7,
          onNochmal: () => neu++,
          onZurueck: () {},
          onFertig: (r, n) => fertig.add((r, n)),
        ),
      )));
      await beantworte(tester, mc, 7);
      // T.1: genau einmal, mit dem Ergebnis — Grundlage fürs Speichern.
      expect(fertig, [(7, 10)]);
      expect(find.text('7 of 10 correct'), findsOneWidget);
      expect(find.text('Passed!'), findsOneWidget);
      await tester.tap(find.text('New test'));
      expect(neu, 1);
    });

    testWidgets('6 von 10 ⇒ nicht bestanden', (tester) async {
      tester.view.physicalSize = const Size(900, 3000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(app(Scaffold(
        body: UebungsSitzung(
          uebungen: mc,
          bestehensQuote: 0.7,
          onZurueck: () {},
        ),
      )));
      await beantworte(tester, mc, 6);
      expect(find.text('6 of 10 correct'), findsOneWidget);
      expect(find.text('Not yet — review the lessons and try again'),
          findsOneWidget);
    });
  });
}
