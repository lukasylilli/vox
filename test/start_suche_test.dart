// FILE: test/start_suche_test.dart
// PHASE: Suchleiste der Startseite (Lukas 2027-01-01)
//
// Wächter: die Startseite hat unter den Kacheln ein Suchfeld mit «چی میخوای؟» und
// daneben den Filterknopf (kein Suchsymbol oben mehr); beide führen zur
// globalen Suche bzw. zu deren Filterseite, und der Filter wirkt dort.
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vox/core/constants/app_routes.dart';
import 'package:vox/core/database/app_database.dart';
import 'package:vox/core/grammatikon/wort_card.dart';
import 'package:vox/features/home/controllers/search_controller.dart';
import 'package:vox/features/home/data/app_bereiche.dart';
import 'package:vox/features/home/data/such_filter.dart';
import 'package:vox/features/home/data/such_index.dart';
import 'package:vox/features/home/screens/home_screen.dart';
import 'package:vox/features/home/screens/search_results_screen.dart';
import 'package:vox/features/home/screens/such_filter_screen.dart';
import 'package:vox/features/home/widgets/section_grid_item.dart';
import 'package:vox/features/leitner/controllers/leitner_controller.dart'
    show imLeitnerMengeProvider;
import 'package:vox/features/vokabular/controllers/vokabular_controller.dart';
import 'package:vox/features/wortschatz/controllers/word_controller.dart';

import 'helpers/wortschatz_overrides.dart';

SuchEintrag _e(SuchBereich b, String titel, String niveau) => SuchEintrag(
    bereich: b, titel: titel, fa: 'x', en: 'y', route: '/', niveau: niveau);

final _index = [
  _e(SuchBereich.grammatik, 'Wartezeit', 'A1'),
  _e(SuchBereich.verbPraep, 'warten auf', 'B1'),
  _e(SuchBereich.verbPraep, 'warten mit', 'A1'),
  _e(SuchBereich.modalverben, 'wartend', ''),
];

Map<String, dynamic> _karte(String id, String wort, String niveau) => {
      'id': id,
      'wort': wort,
      'wortart': 'verb',
      'niveau': niveau,
      'uebersetzung': {
        'fa': <String>['x'],
        'en': <String>['y'],
      },
      'details': <String, dynamic>{},
    };

void main() {
  group('SuchFilter', () {
    final gruppen = suchGruppen(_index, 'wart');

    test('leer lässt alles durch', () {
      expect(suchGruppenFiltern(gruppen, SuchFilter.leer), gruppen);
    });

    test('Niveau und Bereich: UND; ohne Niveau passt nur ohne Filter', () {
      final a1 = SuchFilter.leer.umschalten(SuchFilterArt.niveau, 'a1');
      expect(suchGruppenFiltern(gruppen, a1).keys,
          [SuchBereich.grammatik, SuchBereich.verbPraep]);
      final beide = a1.umschalten(SuchFilterArt.bereich, 'verbPraep');
      expect(suchGruppenFiltern(gruppen, beide).values.expand((l) => l)
          .map((e) => e.titel), ['warten mit']);
      expect(beide.anzahlAktiv, 2);
      expect(beide.bereichPasst(suchWoerter), isFalse);
    });

    test('Zahl je Knopf achtet auf die andere Art', () {
      final a1 = SuchFilter.leer.umschalten(SuchFilterArt.niveau, 'a1');
      const jeNiveau = {'a1': 2, 'b1': 1};
      expect(
          suchAnzahlen(gruppen, a1, SuchFilterArt.bereich,
              woerterJeNiveau: jeNiveau, woerterGesamt: 3),
          {suchWoerter: 2, 'grammatik': 1, 'verbPraep': 1, 'modalverben': 0});
      expect(
          suchAnzahlen(gruppen, a1, SuchFilterArt.niveau,
              woerterJeNiveau: jeNiveau, woerterGesamt: 3),
          {'a1': 4, 'b1': 2});
    });
  });

  group('Bereiche der App', () {
    List<String> titel(String q) => [
          for (final e in suchGruppen(appBereiche(), q)[SuchBereich.seiten] ??
              const <SuchEintrag>[])
            e.titel,
        ];

    test('Leitner, Decks und Seiten in beiden Sprachen', () {
      expect(titel('لایتنر').first, 'Leitner');
      expect(titel('leit').first, 'Leitner');
      expect(titel('گرامر').first, 'Grammatik');
      expect(titel('settings').first, 'Einstellungen');
      expect(titel('Reflexiv'), contains('Reflexivverben'));
      expect(titel('دک').length, greaterThan(10), reason: 'alle Decks');
      expect(titel('goethe'), contains('Goethe B2 Redemittel'));
    });

    test('nur am Wortanfang: «ute», «zen» finden keine Seite', () {
      expect(titel('ute'), isEmpty);
      expect(titel('zen'), isEmpty);
    });
  });

  group('Startseite', () {
    Future<AppDatabase> zeigen(WidgetTester tester, String sprache) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      final router = GoRouter(routes: [
        GoRoute(path: '/', builder: (_, _) => const HomeScreen()),
        GoRoute(
          path: '/search',
          builder: (_, _) => const SearchResultsScreen(),
          routes: [
            GoRoute(
              path: 'filter',
              builder: (_, s) => SuchFilterScreen(
                  suche: s.uri.queryParameters['suche'] ?? ''),
            ),
          ],
        ),
      ]);
      addTearDown(router.dispose);
      await tester.pumpWidget(ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          allWordsProvider.overrideWith((ref) => Stream.value(<Word>[])),
          ...wortschatzGruppenOverrides(),
          imLeitnerMengeProvider.overrideWith((ref) async => <String>{}),
          vokabIndexProvider.overrideWith((ref) async => [
                _karte('verb_warten', 'warten', 'A1'),
                _karte('verb_abwarten', 'abwarten', 'B1'),
              ]),
          vokabFormenStueckeProvider.overrideWith((ref) async => <String>{}),
          suchIndexProvider.overrideWith((ref) async => _index),
          suchLeitnerDecksProvider
              .overrideWith((ref) async => const <SuchEintrag>[]),
        ],
        child: MaterialApp.router(
          locale: Locale(sprache),
          supportedLocales: const [Locale('en'), Locale('fa')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          routerConfig: router,
        ),
      ));
      await tester.pumpAndSettle();
      return db;
    }

    Future<void> warten(WidgetTester tester) async {
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    for (final (sprache, text) in [
      ('fa', 'چی میخوای؟'),
      ('en', 'What are you looking for?'),
    ]) {
      testWidgets('Leiste direkt unter den Kacheln, Filterknopf daneben ($sprache)',
          (tester) async {
        final db = await zeigen(tester, sprache);
        expect(find.text(text), findsOneWidget);
        final feld =
            tester.getRect(find.byKey(const ValueKey('start_such_feld')));
        final knopf =
            tester.getRect(find.byKey(const ValueKey('start_filter_knopf')));
        final kachel = tester.getRect(find.byType(SectionGridItem).last);
        expect(feld.top - kachel.bottom, inInclusiveRange(8, 32));
        expect(740 - feld.bottom, greaterThan(24),
            reason: 'nicht am unteren Rand klebend');
        expect((feld.center.dy - knopf.center.dy).abs(), lessThan(2));
        expect(feld.overlaps(knopf), isFalse);
        expect(find.byIcon(Icons.search_rounded), findsOneWidget,
            reason: 'nur noch in der Leiste, nicht mehr oben');
        // Jede Kachel der Startseite ist auch über die Suche zu finden.
        final seiten = {for (final e in appBereiche()) e.route};
        for (final k in tester
            .widgetList<SectionGridItem>(find.byType(SectionGridItem))) {
          if (k.section.route == AppRoutes.schreiben) continue; // به‌زودی
          expect(seiten, contains(k.section.route));
        }
        await tester.pumpWidget(const SizedBox());
        await db.close();
      });
    }

    testWidgets('Filter von der Startseite wirkt in der Suche', (tester) async {
      final db = await zeigen(tester, 'en');
      await tester.tap(find.byKey(const ValueKey('start_filter_knopf')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('B1'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('suche_filter_anzeigen')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('start_such_feld')));
      await warten(tester);
      await tester.enterText(find.byKey(const ValueKey('such_feld')), 'wart');
      await warten(tester);
      expect(
          tester.widgetList<WortCard>(find.byType(WortCard))
              .map((k) => k.card['id']),
          ['verb_abwarten']);
      expect(find.byKey(const ValueKey('such_gruppe_verbPraep')), findsOneWidget);
      expect(find.byKey(const ValueKey('such_gruppe_grammatik')), findsNothing);

      // Mit Suche trägt der Knopf der Filterseite die Zahl der Treffer.
      await tester.tap(find.byKey(const ValueKey('such_filter_knopf')));
      await warten(tester);
      expect(find.text('Show 2 results'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('suche_filter_alle_loeschen')));
      await warten(tester);
      expect(find.text('Show 6 results'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await db.close();
    });
  });
}
