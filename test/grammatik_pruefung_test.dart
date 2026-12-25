// Grammatikprüfung (Lukas 2026-12-25): Quelle Prüfungen › Prüfung ›
// Grammatikprüfung; am Ende jeder Grammatik-Lektion dieselbe Seite, nur für
// diese Lektion. Zeit je Frage, Lösung nie sichtbar, Punkte nur am Ende.
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:vox/core/backup/pruefungs_ergebnis.dart';
import 'package:vox/core/constants/app_routes.dart';
import 'package:vox/core/l10n/app_l10n.dart';
import 'package:vox/features/grammatik/controllers/grammar_catalog_controller.dart';
import 'package:vox/features/grammatik/controllers/grammatik_lektion_controller.dart';
import 'package:vox/features/grammatik/controllers/grammatik_pruefung_controller.dart';
import 'package:vox/features/grammatik/models/grammatik_uebung.dart';
import 'package:vox/features/grammatik/screens/grammatik_lektion_screen.dart';
import 'package:vox/features/grammatik/screens/grammatik_pruefung_screen.dart';
import 'package:vox/features/grammatik/widgets/uebung_karte.dart';
import 'package:vox/features/leitner/data/lektion_pruefung.dart';
import 'package:vox/features/pruefungen/controllers/pruefungs_ergebnisse_controller.dart';

const _slug = 'trennbar-perfekt';

GrammatikUebung _frage(int i) => GrammatikUebung.ausJson({
      'id': 'f$i',
      'lessonSlug': _slug,
      'type': 'fillBlank',
      'promptDE': 'Ergänze.',
      'promptFA': 'کامل کن.',
      'promptEN': 'Complete.',
      'payload': {
        'type': 'fillBlank',
        'sentenceWithBlank': 'Satz ___.',
        'correctAnswer': 'gut',
        'alternatives': ['schlecht'],
      },
      'explanationAfterAnswerDE': 'Erklärung',
      'explanationAfterAnswerFA': 'توضیح',
      'explanationAfterAnswerEN': 'why',
    })!;

final _gemerkt = <PruefungsErgebnis>[];

class _Ergebnisse extends PruefungsErgebnisseNotifier {
  @override
  Future<List<PruefungsErgebnis>> build() async => [];
  @override
  Future<void> merken(PruefungsErgebnis e) async {
    _gemerkt.add(e);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('jede Lektion mit Übungen hat genau eine Prüfung aus ihren Übungen',
      () async {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    final p = await c.read(grammatikPruefungenProvider.future);
    final alle = await c.read(grammatikAlleUebungenProvider.future);
    final katalog = await c.read(grammatikKatalogProvider.future);
    final slugs = {for (final e in katalog.eintraege) e.slug};
    expect(p.keys.toSet(),
        {for (final u in alle.values) u.lektionSlug}.intersection(slugs));
    expect(p.length, greaterThan(80));
    for (final MapEntry(:key, :value) in p.entries) {
      expect(value.fragen, isNotEmpty);
      expect(value.fragen.every((u) => u.lektionSlug == key), isTrue);
    }
  });

  group('Ablauf', () {
    late ProviderContainer echt;
    late GrammatikPruefung pruefung;
    setUpAll(() async {
      echt = ProviderContainer();
      final p = (await echt.read(grammatikPruefungenProvider.future))[_slug]!;
      pruefung = (lektion: p.lektion, fragen: [_frage(1), _frage(2)]);
    });
    tearDownAll(() => echt.dispose());

    Future<void> oeffnen(WidgetTester tester, String start) async {
      _gemerkt.clear();
      final lektionen = echt.read(grammatikLektionenProvider).value!;
      final uebungen = echt.read(grammatikUebungenProvider).value!;
      final katalog = echt.read(grammatikKatalogProvider).value!;
      final router = GoRouter(initialLocation: start, routes: [
        GoRoute(
            path: '/grammatik/lektion/:slug',
            builder: (_, s) =>
                GrammatikLektionScreen(slug: s.pathParameters['slug']!)),
        GoRoute(
            path: AppRoutes.grammatikPruefungen,
            builder: (_, _) => const GrammatikPruefungenScreen(),
            routes: [
              GoRoute(
                  path: ':slug',
                  builder: (_, s) => GrammatikPruefungScreen(
                      slug: s.pathParameters['slug']!, zufall: Random(1))),
            ]),
      ]);
      await tester.pumpWidget(ProviderScope(
        overrides: [
          pruefungsErgebnisseProvider.overrideWith(_Ergebnisse.new),
          grammatikPruefungenProvider
              .overrideWith((ref) async => {_slug: pruefung}),
          grammatikLektionenProvider.overrideWith((ref) async => lektionen),
          grammatikUebungenProvider.overrideWith((ref) async => uebungen),
          grammatikKatalogProvider.overrideWith((ref) async => katalog),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          locale: const Locale('fa'),
          supportedLocales: AppL10n.supportedLocales,
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
        ),
      ));
      await tester.pumpAndSettle();
    }

    testWidgets('Liste ⇒ Prüfung ⇒ Punkte; Lösung nie sichtbar; Zeit um = falsch',
        (tester) async {
      await oeffnen(tester, AppRoutes.grammatikPruefungen);
      await tester.tap(find.byKey(const ValueKey('gp_$_slug')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('gp_start')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(uebungOptionKey('gut')));
      await tester.pump();
      expect(find.text('توضیح'), findsNothing);
      expect(_gemerkt, isEmpty, reason: 'vor der letzten Frage nichts');

      await tester.pump(const Duration(seconds: lektionSekundenJeFrage));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('lektion_ergebnis')), findsOneWidget);
      final e = _gemerkt.single;
      expect((e.art, e.niveau, e.punkte, e.maxPunkte),
          (pruefungsArtGrammatikLektion, _slug, 1, 2));
    });

    testWidgets('Abbrechen speichert nichts', (tester) async {
      await oeffnen(tester, AppRoutes.grammatikPruefung(_slug));
      await tester.tap(find.byKey(const ValueKey('gp_start')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(uebungOptionKey('gut')));
      await tester.pump();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.tap(find.text('بیرون رفتن'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('gp_start')), findsOneWidget);
      expect(_gemerkt, isEmpty);
    });

    testWidgets('Ende der Lektion: Knopf neben der Übung ⇒ dieselbe Seite',
        (tester) async {
      tester.view.physicalSize = const Size(390 * 3, 844 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await oeffnen(tester, AppRoutes.grammatikLektion(_slug));
      final knopf = find.byKey(const ValueKey('lektion_pruefung'));
      await tester.scrollUntilVisible(knopf, 400,
          scrollable: find.byType(Scrollable).first);
      await tester.pumpAndSettle();
      expect(tester.getCenter(knopf).dy,
          tester.getCenter(find.byKey(const ValueKey('lektion_uebung'))).dy);
      await tester.tap(knopf);
      await tester.pumpAndSettle();
      expect(tester.widget<GrammatikPruefungScreen>(
              find.byType(GrammatikPruefungScreen)).slug,
          _slug);
    });

    testWidgets('vom Deck aus: weder Übung noch Prüfung', (tester) async {
      await oeffnen(tester,
          AppRoutes.grammatikAusDeck(AppRoutes.grammatikLektion(_slug)));
      await tester.fling(
          find.byType(Scrollable).first, const Offset(0, -20000), 20000);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('lektion_pruefung')), findsNothing);
      expect(find.byKey(const ValueKey('lektion_uebung')), findsNothing);
    });
  });
}
