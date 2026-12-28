// FILE: test/struktur_grammatik_uebungen_test.dart
// PHASE: Struktur Grammatik/Übungen, Stufe 1 (Lukas 2026-12-25,
//        docs/zukunft/STRUKTUR_GRAMMATIK_UEBUNGEN.md)
//
// Wächter an den ECHTEN Daten:
//   · Katalog: jede Lektion hat genau ein Niveau und eine Nummer (je Niveau
//     1, 2, 3 …), mindestens ein Thema; Decks und Themen gibt es wirklich;
//   · Antwortform je Übungsart stimmt mit den echten Fragen überein;
//   · Ordner: Niveau › Grammatik · Auswendiglernen · Wörter; jede Übung ist
//     über die Ordner erreichbar; ÖSD/Goethe Redemittel heißen so;
//   · Filter: Thema (Dativ), Prüfung (ÖSD), Deck zeigt auch die Übungen der
//     Grammatik des Decks;
//   · Seiten: Prüfungen mit drei Knöpfen, Übungen als Ordner OHNE
//     Fortschritt, Grammatik mit Suche und Filter.
import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vox/core/constants/app_routes.dart';
import 'package:vox/core/database/app_database.dart';
import 'package:vox/core/l10n/app_l10n.dart';
import 'package:vox/core/router/app_router.dart';
import 'package:vox/features/auswendiglernen/data/auswendig_decks.dart';
import 'package:vox/features/grammatik/controllers/grammar_catalog_controller.dart';
import 'package:vox/features/grammatik/models/grammar_catalog.dart';
import 'package:vox/features/grammatik/models/grammatik_filter.dart';
import 'package:vox/features/leitner/controllers/leitner_controller.dart';
import 'package:vox/features/leitner/data/uebung_fragen.dart';
import 'package:vox/features/leitner/data/uebungen_umzug.dart';
import 'package:vox/features/pruefungen/controllers/uebungen_controller.dart';
import 'package:vox/features/pruefungen/data/uebung_einordnung.dart';
import 'package:vox/features/pruefungen/data/uebungen_katalog.dart';
import 'package:vox/features/vokabular/controllers/vokabular_controller.dart';
import 'package:vox/features/wortschatz/controllers/word_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final katalog = GrammatikKatalog.fromJson(
      jsonDecode(File('assets/data/grammatik_katalog.json').readAsStringSync())
          as Map<String, dynamic>);

  late AppDatabase db;
  late ProviderContainer c;
  setUpAll(() {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase.forTesting(NativeDatabase.memory());
    c = ProviderContainer(
        overrides: [databaseProvider.overrideWithValue(db)]);
  });
  tearDownAll(() async {
    c.dispose();
    await db.close();
  });

  group('Grammatik-Katalog', () {
    test('Lektionen je Ordner und Niveau ab 1, ohne Lücke', () {
      final je = <String, List<int>>{};
      for (final e in katalog.eintraege) {
        (je['${e.ordner}|${e.niveau}'] ??= []).add(e.nummer);
      }
      for (final MapEntry(:key, :value) in je.entries) {
        expect(value, [for (var i = 1; i <= value.length; i++) i], reason: key);
      }
      expect([for (final n in katalogNiveaus) ...katalog.byNiveau(n)],
          katalog.eintraege,
          reason: 'jede Lektion genau einmal, von leicht nach schwer');
    });

    test('Themen und Decks gibt es wirklich', () {
      final themen = {for (final s in katalog.schlagwoerter) s.id};
      final ober = {for (final t in katalog.themen) t.id};
      final decks = {
        for (final d in [...lernDecks, ...pruefungsDecks])
          if (d.thema case final t?) t,
      };
      for (final s in katalog.schlagwoerter) {
        expect(ober, contains(s.thema), reason: s.id);
      }
      for (final e in katalog.eintraege) {
        expect(e.schlagwoerter, isNotEmpty, reason: e.slug);
        expect(themen, containsAll(e.schlagwoerter), reason: e.slug);
        expect(decks, containsAll(e.decks), reason: e.slug);
        expect(pruefungNamen.keys, containsAll(e.pruefungen), reason: e.slug);
      }
      // Jedes Deck mit Übungen ist eingeordnet und hat Grammatik.
      expect({for (final d in katalog.decks) d.id}, decks);
      for (final d in katalog.decks) {
        expect(themen, containsAll(d.schlagwoerter), reason: d.id);
        expect(katalog.eintraege.any((e) => e.decks.contains(d.id)), isTrue,
            reason: d.id);
      }
      // Kein Thema ohne Lektion.
      final benutzt = {for (final e in katalog.eintraege) ...e.schlagwoerter};
      expect(benutzt, themen);
    });

    test('Filter: UND zwischen Bereichen, Suche in allen Sprachen', () {
      var f = GrammatikFilter.leer.umschalten(GrammatikBereich.thema, 'dativ');
      final dativ = grammatikFiltern(katalog, f);
      expect(dativ.map((e) => e.slug), contains('dativergaenzung'));
      f = f.umschalten(GrammatikBereich.niveau, 'a1');
      final a1 = grammatikFiltern(katalog, f);
      expect(a1, isNotEmpty);
      expect(a1.every((e) => e.niveau == 'a1'), isTrue);
      expect(a1.length, lessThan(dativ.length));
      expect(
          grammatikAnzahlen(katalog, f, GrammatikBereich.niveau)
              .values
              .reduce((a, b) => a + b),
          dativ.length);
      final oesd = grammatikFiltern(katalog,
          GrammatikFilter.leer.umschalten(GrammatikBereich.pruefung, 'oesd'));
      // Je Kapitel der beiden ÖSD-Skripte eine Lektion (2026-12-26).
      expect({for (final e in oesd) ...e.decks},
          {'redemittel_oesd_b2', 'redemittel_oesd_c1'});
      expect(
          grammatikFiltern(katalog, GrammatikFilter.leer, suche: 'مجهول'),
          isNotEmpty);
    });
  });

  test('Antwortform: die Liste stimmt für jede echte Übungsart', () async {
    final byId = await c.read(vokabIndexByIdProvider.future);
    final tabelle = await c.read(uebungTabelleProvider.future);
    final gesehen = <String, int>{};
    for (final MapEntry(key: id, value: arten) in tabelle.entries) {
      for (final u in arten) {
        final n = gesehen[u] = (gesehen[u] ?? 0) + 1;
        if (n > 5) continue;
        final q = uebungKarte(u, byId[id]!, byId)!;
        final form = q.bausteine.isNotEmpty
            ? UebungForm.ordnen
            : q.optionen.isNotEmpty
                ? UebungForm.wahl
                : UebungForm.tippen;
        expect(uebungFormVon(u), form, reason: '$u · $id');
      }
    }
    expect(gesehen.length, greaterThan(80));
  });

  group('Sammlung und Ordner (echte Daten)', () {
    late UebungenKatalog k;
    late UebungenOrdner o;
    setUpAll(() async {
      k = await c.read(uebungenKatalogProvider.future);
      o = await c.read(uebungenOrdnerProvider.future);
    });

    test('Niveau › Grammatik · Auswendiglernen · Wörter, nichts geht verloren',
        () {
      const w = UebungenOrdner.wurzel;
      expect([for (final d in o.kinder(w)) d.name],
          ['A1', 'A2', 'B1', 'B2', 'C1', 'C2']);
      for (final n in o.kinder(w)) {
        for (final d in o.kinder(n.id)) {
          expect(['Grammatik', 'Auswendiglernen', 'Wörter'], contains(d.name));
        }
        expect(o.uebungen(n.id).every((e) => 'std:uebungen:${e.niveau}' == n.id),
            isTrue);
      }
      expect(o.anzahl(w), k.eintraege.length);
      expect(o.pfad('std:uebungen:b2:konnektoren').map((d) => d.name),
          ['B2', 'Auswendiglernen', 'Konnektoren B2']);
    });

    test('Prüfungs-Decks: «ÖSD Redemittel» im eigenen Niveau, nie doppelt', () {
      List<String> namen(String n) => [
            for (final d in o.kinder('std:uebungen:$n:auswendiglernen')) d.name,
          ];
      expect(namen('b2'), containsAll(['ÖSD Redemittel', 'Goethe Redemittel']));
      expect(namen('c1'), contains('ÖSD Redemittel'));
      for (final n in const ['a1', 'a2', 'b1', 'b2', 'c1', 'c2']) {
        expect(namen(n).toSet().length, namen(n).length, reason: n);
      }
    });

    test('Grammatik liegt in denselben Ordnern wie der Bereich Grammatik', () {
      for (final e in katalog.eintraege) {
        final d = o.deck('std:uebungen:${e.niveau}:grammatik:${e.slug}');
        if (d == null) continue; // Lektion ohne eigene Übungen
        expect([for (final x in o.pfad(d.id)) x.name], [
          e.niveau.toUpperCase(),
          'Grammatik',
          katalog.ordnerVon(e)!.de,
          'Lektion ${e.nummer} · ${e.de}',
        ], reason: e.slug);
      }
    });

    test('Filter Thema, Prüfung, Form', () {
      final dativ = uebungenFiltern(k, const UebungenFilter(themen: {'dativ'}));
      expect(dativ.any((e) => e.istGrammatik), isTrue);
      expect(dativ.any((e) => !e.istFest), isTrue);
      final b1 = uebungenFiltern(
          k,
          const UebungenFilter(
              niveaus: {'b1'}, themen: {'dativ'}, formen: {'tippen'}));
      expect(b1, isNotEmpty);
      expect(
          b1.every((e) =>
              e.niveau == 'b1' &&
              uebungFormVon(e.uebung) == UebungForm.tippen &&
              k.themenVon(e).contains('dativ')),
          isTrue);
      final oesd =
          uebungenFiltern(k, const UebungenFilter(pruefungen: {'oesd'}));
      expect({for (final e in oesd) ...k.decksVon(e)},
          containsAll(['redemittel_oesd_b2', 'redemittel_oesd_c1']));
    });

    test('Deck: auch die Übungen seiner Grammatik, jede einmal', () {
      final mitUebungen = {
        for (final e in k.eintraege)
          if (e.istGrammatik) e.grammatikLektion,
      };
      for (final d in katalog.decks) {
        final liste =
            uebungenFiltern(k, UebungenFilter(bereiche: {'deck:${d.id}'}));
        expect(liste, isNotEmpty, reason: d.id);
        expect(liste.toSet().length, liste.length, reason: d.id);
        final da = {for (final e in liste) e.grammatikLektion};
        for (final e in katalog.eintraege) {
          if (e.decks.contains(d.id) && mitUebungen.contains(e.slug)) {
            expect(da, contains(e.slug), reason: d.id);
          }
        }
      }
    });
  });

  test('Gespeicherte Ordner: heutiger Name, eigener Name bleibt', () {
    expect(uebungenOrdnerName('std:uebungen:b1:grammatik', 'Grammatik B1',
        'Grammatik'), 'Grammatik');
    expect(uebungenOrdnerName('std:uebungen:b1:grammatik:x', 'Nebensätze',
        'Lektion 5 · Nebensätze'), 'Lektion 5 · Nebensätze');
    expect(uebungenOrdnerName('std:uebungen:b1:grammatik:x',
        'Lektion 4 · Nebensätze', 'Lektion 5 · Nebensätze'),
        'Lektion 5 · Nebensätze');
    expect(uebungenOrdnerName('std:uebungen:a1:weitere', 'Weitere Wörter A1',
        'Wörter'), 'Wörter');
    expect(uebungenOrdnerName('std:uebungen:b2:redemittel_oesd_b2',
        'ÖSD B2 Redemittel', 'ÖSD Redemittel'), 'ÖSD Redemittel');
    expect(uebungenOrdnerName('std:uebungen:b2:redemittel_oesd_b2',
        'Meine Sätze', 'ÖSD Redemittel'), 'Meine Sätze');
  });

  test('Leitner: ein früher eingestelltes Deck zieht in «Auswendiglernen» um, '
      'Einstellung bleibt', () async {
    final db2 = AppDatabase.forTesting(NativeDatabase.memory());
    final c2 = ProviderContainer(
        overrides: [databaseProvider.overrideWithValue(db2)]);
    addTearDown(() async {
      c2.dispose();
      await db2.close();
    });
    final std = await c2.read(standardDecksProvider.future);
    final dao = c2.read(leitnerDaoProvider);
    await dao.standardDecksAnlegen([
      for (final d in std.decks)
        if (!d.virtuell)
          (id: d.id, name: d.name, eltern: d.eltern, ordnung: d.ordnung),
    ]);
    const id = 'std:uebungen:b2:konnektoren';
    await dao.deckSicherstellen(const Deck(
      id: id,
      name: 'Konnektoren B2',
      elternId: 'std:uebungen:b2', // Ort bis 2026-12-25
      ordnung: 3,
      modus: 'wiederholen',
      neuProTag: 7,
    ));
    final sub = c2.listen(deckListeProvider, (_, _) {});
    addTearDown(sub.close);
    List<Deck> decks = const [];
    for (var i = 0; i < 40; i++) {
      decks = await c2.read(deckListeProvider.future);
      if (decks.any((d) => d.id == '$id:l1')) break;
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    final d = decks.where((d) => d.id == id).toList();
    expect(d.length, 1);
    expect(d.single.elternId, 'std:uebungen:b2:auswendiglernen');
    expect(d.single.modus, 'wiederholen');
    expect(d.single.neuProTag, 7);
    expect(decks.where((x) => x.id == '$id:l1').single.elternId, id);
  });

  group('Seiten', () {
    Future<void> oeffnen(WidgetTester tester, String ziel, String sprache) async {
      tester.view.physicalSize = const Size(390 * 3, 844 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final router = GoRouter(
        initialLocation: ziel,
        routes: [
          for (final r in appRouter.configuration.routes)
            if (r is GoRoute &&
                (r.path == AppRoutes.pruefungen ||
                    r.path == AppRoutes.grammatik))
              r,
        ],
      );
      await tester.pumpWidget(UncontrolledProviderScope(
        container: c,
        child: MaterialApp.router(
          locale: Locale(sprache),
          supportedLocales: AppL10n.supportedLocales,
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          routerConfig: router,
        ),
      ));
      await tester.pumpAndSettle();
    }

    setUpAll(() async {
      await c.read(uebungenOrdnerProvider.future);
      await c.read(uebungenDecksProvider.future);
      await c.read(uebungenGrammatikThemenProvider.future);
      await c.read(grammatikKatalogProvider.future);
    });

    for (final sprache in const ['fa', 'en']) {
      testWidgets('Prüfungen: drei Knöpfe ⇒ Übungen als Ordner ($sprache)',
          (tester) async {
        await oeffnen(tester, AppRoutes.pruefungen, sprache);
        for (final x in const ['lernen', 'uebungen', 'pruefung']) {
          expect(find.byKey(ValueKey('pruefungen_$x')), findsOneWidget);
        }
        await tester.tap(find.byKey(const ValueKey('pruefungen_uebungen')));
        await tester.pumpAndSettle();
        for (final id in const [
          'std:uebungen:b2',
          'std:uebungen:b2:auswendiglernen',
          'std:uebungen:b2:konnektoren',
          'std:uebungen:b2:konnektoren:l1',
        ]) {
          // Kein Fortschritt auf diesen Seiten.
          expect(find.byType(LinearProgressIndicator), findsNothing);
          expect(find.textContaining('uebung_'), findsNothing);
          final z = find.byKey(ValueKey('uebungen_ordner_$id'));
          await tester.scrollUntilVisible(z, 200,
              scrollable: find.byType(Scrollable).last);
          await tester.tap(z);
          await tester.pumpAndSettle();
        }
        expect(find.byKey(const ValueKey('uebungen_ordner_liste')),
            findsOneWidget);
        expect(find.text('B2 › Auswendiglernen › Konnektoren B2'),
            findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('Grammatik: Suche und Filter ($sprache)', (tester) async {
        c.invalidate(grammatikFilterProvider);
        await oeffnen(tester, AppRoutes.grammatik, sprache);
        await tester.enterText(find.byType(TextField), 'perfekt');
        await tester.pumpAndSettle();
        expect(find.text('Das Perfekt mit haben: Ich habe gearbeitet'), findsOneWidget);
        await tester.enterText(find.byType(TextField), '');
        await tester.pumpAndSettle();
        await tester.tap(find.byIcon(Icons.tune_rounded));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Niveau'));
        await tester.pumpAndSettle();
        await tester.tap(find.textContaining('B2').first);
        await tester.pumpAndSettle();
        await tester
            .tap(find.byKey(const ValueKey('grammatik_filter_anzeigen')));
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('lektionen_b2')), findsOneWidget);
        expect(find.byKey(const ValueKey('lektionen_a1')), findsNothing);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
