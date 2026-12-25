// Seite «Prüfung» eines Decks (Lukas 2026-12-24): Ordner je Niveau, darin die
// Lektionen; alte Ergebnisse stehen nur noch in Selbstlernen, gekennzeichnet.
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vox/core/backup/pruefungs_ergebnis.dart';
import 'package:vox/core/l10n/app_l10n.dart';
import 'package:vox/features/grammatik/controllers/grammatik_pruefung_controller.dart';
import 'package:vox/features/grammatik/models/grammar_catalog.dart';
import 'package:vox/features/leitner/controllers/leitner_controller.dart';
import 'package:vox/features/leitner/data/lektion_pruefung.dart';
import 'package:vox/features/leitner/data/standard_decks.dart';
import 'package:vox/features/leitner/data/uebung_fragen.dart';
import 'package:vox/features/leitner/screens/lektion_pruefung_screen.dart';
import 'package:vox/features/pruefungen/controllers/pruefungs_ergebnisse_controller.dart';
import 'package:vox/features/selbstlernen/screens/pruefungs_ergebnisse_screen.dart';
import 'package:vox/features/vokabular/controllers/vokabular_controller.dart';

const _buch = 'std:buch:modalverben';

PruefungsErgebnis _e(String schluessel, num punkte) => PruefungsErgebnis(
      id: neuePruefungsId(),
      art: pruefungsArtLektion,
      niveau: schluessel,
      fassung: 1,
      am: DateTime.utc(2026, 12, 1),
      punkte: punkte,
      maxPunkte: 10,
    );

class _Ergebnisse extends PruefungsErgebnisseNotifier {
  @override
  Future<List<PruefungsErgebnis>> build() async => [
        _e('$_buch#1', 10), // alte Einteilung
        _e('$_buch@A1#2', 5),
        _e('$_buch@A1#2', 9),
      ];
}

Widget _app(Widget seite, {Map<String, GrammatikPruefung> grammatik = const {}}) =>
    ProviderScope(
      overrides: [
        pruefungsErgebnisseProvider.overrideWith(_Ergebnisse.new),
        grammatikPruefungenProvider.overrideWith((ref) async => grammatik),
        lektionenProvider(_buch).overrideWith((ref) async => {
              'A1': [
                [for (var i = 0; i < 20; i++) 'a$i'],
                ['a20'],
              ],
              'C1': [
                ['c0'],
              ],
            }),
      ],
      child: MaterialApp(
        locale: const Locale('fa'),
        supportedLocales: AppL10n.supportedLocales,
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: seite,
      ),
    );

void main() {
  testWidgets('Ordner je Niveau, bestes Ergebnis nur der neuen Lektionen',
      (tester) async {
    await tester.pumpWidget(_app(const LektionenScreen(buchDeckId: _buch)));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('lektion_niveau_A1')), findsOneWidget);
    expect(find.byKey(const ValueKey('lektion_niveau_C1')), findsOneWidget);
    expect(find.textContaining(RegExp('^[1۱] درس انجام شده')), findsOneWidget);

    Finder in_(String key, Finder was) =>
        find.descendant(of: find.byKey(ValueKey(key)), matching: was);
    // Das alte Ergebnis (100 %) darf nicht bei Lektion 1 stehen.
    expect(in_('lektion_A1_1', find.byIcon(Icons.play_arrow_rounded)),
        findsOneWidget);
    expect(in_('lektion_A1_2', find.textContaining(RegExp('90|۹۰'))), findsOneWidget);

    expect(find.byKey(const ValueKey('lektion_C1_1')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('lektion_niveau_C1')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('lektion_C1_1')), findsOneWidget);
  });

  // 2026-12-26: die Seite war leer, bis der Nutzer den Leitner einmal geöffnet
  // hatte. Die Lektionen kommen allein aus den Daten.
  test('Lektionen brauchen keine angelegten Leitner-Decks', () async {
    final c = ProviderContainer(overrides: [
      standardDecksProvider.overrideWith((ref) async => const StandardDecks(
          [], {'$_buch:l001': ['a', 'b'], '$_buch:l002': ['c'], 'std:x': ['z']})),
      uebungTabelleProvider.overrideWith((ref) async => {
            for (final id in ['a', 'b', 'c', 'z']) id: [uebungenNeu.first],
          }),
      vokabIndexByIdProvider.overrideWith((ref) async => {
            for (final id in ['a', 'b', 'c', 'z']) id: {'id': id, 'niveau': 'A1'},
          }),
    ]);
    addTearDown(c.dispose);
    expect(await c.read(lektionenProvider(_buch).future), {
      'A1': [
        ['a', 'b', 'c'],
      ],
    });
  });

  // Lukas 2026-12-26: Auswendiglernen › Deck › Prüfung zeigt auch die
  // Grammatikprüfungen dieses Decks — und nur die; ohne solche nichts.
  testWidgets('Grammatikprüfungen des Decks, fremde nicht', (tester) async {
    await tester.pumpWidget(_app(const LektionenScreen(buchDeckId: _buch)));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('pruefung_bereich_Grammatik')), findsNothing);

    KatalogEintrag lektion(String slug, List<String> decks) => KatalogEintrag(
          slug: slug, de: slug, fa: slug, en: slug, niveaus: const ['b1'],
          thema: 'verben', satzglied: 'praedikat', lektion: null,
          route: null, nummer: 1, decks: decks,
        );
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(_app(const LektionenScreen(buchDeckId: _buch),
        grammatik: {
          'meine': (lektion: lektion('meine', ['modalverben']), fragen: const []),
          'fremde': (lektion: lektion('fremde', ['konnektoren']), fragen: const []),
          'ohne': (lektion: lektion('ohne', const []), fragen: const []),
        }));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('pruefung_bereich_Grammatik')), findsOneWidget);
    expect(find.byKey(const ValueKey('lektion_niveau_A1')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('grammatik_niveau_B1')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('gp_meine')), findsOneWidget);
    expect(find.byKey(const ValueKey('gp_fremde')), findsNothing);
    expect(find.byKey(const ValueKey('gp_ohne')), findsNothing);
  });

  testWidgets('Selbstlernen zeigt alte Ergebnisse weiter, gekennzeichnet',
      (tester) async {
    await tester.pumpWidget(_app(const PruefungsErgebnisseScreen()));
    await tester.pumpAndSettle();
    expect(find.textContaining('درس‌بندی قبلی'), findsOneWidget);
    expect(find.textContaining('Modalverben · A1'), findsNWidgets(2));
  });
}
