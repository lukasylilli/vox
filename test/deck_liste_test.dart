// FILE: test/deck_liste_test.dart
// PURPOSE: Feste Regel Lukas (2026-12-06, bekräftigt 2026-12-22): die Liste
//          eines Auswendiglernen-Decks IST Wortschatz mit dem Filter dieses
//          Decks und zeigt nie mehr. Wächter: jedes Buch-Deck öffnet diese
//          Seite; ihre Zeilen = Zeilen von «Alle Wörter» mit Buch-Filter;
//          von einer Familie nur Mutterkarte + Karten des Decks; der Filter
//          des Decks und der von «Alle Wörter» berühren sich nicht.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vox/core/constants/app_routes.dart';
import 'package:vox/core/database/app_database.dart';
import 'package:vox/core/router/app_router.dart';
import 'package:vox/features/auswendiglernen/data/auswendig_decks.dart';
import 'package:vox/features/vokabular/controllers/vokabular_controller.dart';
import 'package:vox/features/wortschatz/controllers/word_controller.dart';
import 'package:vox/features/wortschatz/controllers/wortschatz_filter_controller.dart';
import 'package:vox/features/wortschatz/data/vox_buecher.dart';
import 'package:vox/features/wortschatz/data/wortschatz_filter.dart';
import 'package:vox/features/wortschatz/screens/wortschatz_filter_screen.dart';
import 'package:vox/features/wortschatz/screens/wortschatz_list_screen.dart';
import 'package:vox/features/wortschatz/widgets/wortschatz_zeile.dart';

import 'helpers/wortschatz_overrides.dart';

Map<String, dynamic> _k(String id, String wort, String niveau,
        {String? mutter}) =>
    {
      'id': id,
      'wort': wort,
      'wortart': 'verb',
      'niveau': niveau,
      'uebersetzung': {
        'fa': ['x'],
        'en': ['x'],
      },
      'details': <String, dynamic>{},
      'uebersicht_id': ?mutter,
    };

final _index = <Map<String, dynamic>>[
  {
    ..._k('verb_freuen__alle', 'freuen', 'A1'),
    'uebersicht': true,
    'bedeutungen_ids': [
      'verb_freuen', 'verb_sich_freuen_auf', 'verb_sich_freuen_ueber',
    ],
  },
  _k('verb_freuen', 'freuen', 'A1', mutter: 'verb_freuen__alle'),
  _k('verb_sich_freuen_auf', 'sich freuen auf', 'A1',
      mutter: 'verb_freuen__alle'),
  _k('verb_sich_freuen_ueber', 'sich freuen über', 'A2',
      mutter: 'verb_freuen__alle'),
  _k('verb_gehen', 'gehen', 'A1'),
  _k('verb_warten_auf', 'warten auf', 'A2'),
];

const _buch = VoxBuch(id: 'deck_x', name: 'Deck X', karten: [
  'verb_sich_freuen_auf', 'verb_warten_auf',
]);

const _erwartet = [
  'verb_freuen__alle', 'verb_sich_freuen_auf', 'verb_warten_auf',
];

List<String> _zeilen(WidgetTester t) => [
      for (final z
          in t.widgetList<WortschatzZeile>(find.byType(WortschatzZeile)))
        (z.treffer.wert as Map)['id'] as String,
    ];

void main() {
  test('jedes Buch-Deck: die Adresse seiner Liste gehört zu seinem Buch', () {
    final quelle =
        File('lib/core/router/app_router.dart').readAsStringSync();
    for (final d
        in [...lernDecks, ...pruefungsDecks].where((d) => d.lektionen)) {
      expect(quelle, contains("_deckListe('${d.id}')"), reason: d.id);
      expect(appRouter.configuration.findMatch(Uri.parse(d.liste!)).isError,
          isFalse);
    }
  });

  test('echte Bücher: nur Karten, keine alten Wörter (sonst doppelt)', () {
    final buecher =
        voxBuecherLesen(File(voxBuecherAsset).readAsStringSync());
    for (final b in buecher) {
      expect(b.karten, isNotEmpty, reason: b.id);
      expect(b.altBuch, isNull, reason: b.id);
    }
  });

  test('Buch-Filter: Familie nur Mutterkarte + Karten des Buchs', () {
    final z = WortschatzZugehoerigkeit(buecher: [
      FilterGruppe(id: 'deck_x', name: 'X', karten: _buch.karten.toSet()),
    ]);
    final basis = wortschatzBasis(
        alleWoerter: const [],
        kartenTreffer: _index,
        query: '',
        zugehoerigkeit: z);
    final byId = {for (final k in _index) k['id'] as String: k};
    List<String> ids(WortschatzFilter f) => [
          for (final t in wortschatzZeilen(basis, f, karteNachId: byId))
            (t.wert as Map)['id'] as String,
        ];
    expect(ids(WortschatzFilter(buecher: {'deck_x'})), _erwartet);
    // Ohne Buch-Filter bleibt die Familie vollständig (Vier Fälle).
    expect(ids(WortschatzFilter.leer), hasLength(_index.length));
  });

  testWidgets('Deck-Liste = Wortschatz mit Filter, nie mehr', (tester) async {
    tester.view.physicalSize = const Size(900, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // In «Alle Wörter» ist etwas anderes gewählt — darf hier nicht wirken.
    SharedPreferences.setMockInitialValues({
      wortschatzFilterSchluessel: jsonEncode({
        'niveaus': ['b2'],
      }),
    });
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    final container = ProviderContainer(overrides: [
      databaseProvider.overrideWithValue(db),
      allWordsProvider.overrideWith((ref) => Stream.value(<Word>[])),
      vokabIndexProvider.overrideWith((ref) async => _index),
      vokabIndexByIdProvider.overrideWith((ref) async =>
          {for (final k in _index) k['id'] as String: k}),
      ...wortschatzGruppenOverrides(buecher: const [_buch]),
    ]);
    Future<void> zeige(Widget seite) async {
      await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('en'),
          supportedLocales: const [Locale('en'), Locale('fa')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: seite,
        ),
      ));
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    const liste =
        WortschatzListScreen(buch: 'deck_x', titel: 'Deck X (Titel)');
    await zeige(liste);
    expect(find.text('Deck X (Titel)'), findsOneWidget);
    expect(_zeilen(tester), _erwartet);
    // Das Deck selbst ist kein Chip und zählt nicht am Filterknopf.
    expect(find.text('Deck X'), findsNothing);

    // Filterseite des Decks: kein Drawer «Bücher», Niveau wirkt nur hier.
    await zeige(const WortschatzFilterScreen(buch: 'deck_x'));
    expect(find.byKey(const ValueKey('filter_buch')), findsNothing);
    expect(find.text('Show 2 words'), findsOneWidget);
    await tester.tap(find.text('A2'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Show 1 words'), findsOneWidget);
    await zeige(liste);
    expect(_zeilen(tester), ['verb_warten_auf']);
    expect(container.read(wortschatzFilterProvider).niveaus,
        isNot(contains('a2')));

    // «Alle löschen» lässt das Deck stehen.
    await container.read(deckFilterProvider('deck_x').notifier).allesLoeschen();
    await tester.pump(const Duration(milliseconds: 100));
    expect(_zeilen(tester), _erwartet);

    await tester.pumpWidget(const SizedBox());
    container.dispose();
    await db.close();
  });

  testWidgets('solange der Wortindex lädt: Ladeanzeige, nie «nichts gefunden»',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    final index = Completer<List<Map<String, dynamic>>>();
    final container = ProviderContainer(overrides: [
      databaseProvider.overrideWithValue(db),
      allWordsProvider.overrideWith((ref) => Stream.value(<Word>[])),
      vokabIndexProvider.overrideWith((ref) => index.future),
      ...wortschatzGruppenOverrides(buecher: const [_buch]),
    ]);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: const MaterialApp(
        locale: Locale('en'),
        supportedLocales: [Locale('en'), Locale('fa')],
        localizationsDelegates: [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: WortschatzListScreen(buch: 'deck_x', titel: 'X'),
      ),
    ));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.textContaining('No results'), findsNothing);
    index.complete(_index);
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byType(WortschatzZeile), findsWidgets);
    await tester.pumpWidget(const SizedBox());
    container.dispose();
    await db.close();
  });

  test('Adresse der Filterseite trägt Suche und Deck', () {
    expect(AppRoutes.wortschatzFilterSeite(), AppRoutes.wortschatzFilter);
    expect(AppRoutes.wortschatzFilterSeite(suche: 'gehen', buch: 'nvv'),
        '${AppRoutes.wortschatzFilter}?suche=gehen&buch=nvv');
  });
}
