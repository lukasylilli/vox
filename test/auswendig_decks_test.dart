// FILE: test/auswendig_decks_test.dart
// PURPOSE: Feste Regel Lukas 2026-12-22: jedes Auswendiglernen-Deck (auch
//          jedes künftige) öffnet dieselbe Startseite — Deckname oben und
//          vier Knöpfe: Grammatik · Übungen · Prüfung · Liste. Wächter für
//          den Katalog, die Adressen und die Seite.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:vox/core/constants/app_routes.dart';
import 'package:vox/core/l10n/app_l10n.dart';
import 'package:vox/core/router/app_router.dart';
import 'package:vox/core/services/feature_flags.dart';
import 'package:vox/features/auswendiglernen/controllers/auswendiglernen_controller.dart';
import 'package:vox/features/auswendiglernen/data/auswendig_decks.dart';
import 'package:vox/features/leitner/data/standard_decks.dart'
    show standardDeckPraefix;
import 'package:vox/features/leitner/screens/lektion_pruefung_screen.dart'
    show buchTitel;
import 'package:vox/features/auswendiglernen/screens/auswendiglernen_home_screen.dart';
import 'package:vox/features/auswendiglernen/screens/deck_start_screen.dart';

const _knoepfe = ['grammatik', 'uebung', 'pruefung', 'liste'];

/// Startet auf der Deck-Liste; alle anderen Ziele zeigen nur ihre Adresse.
Widget _app(String sprache) => ProviderScope(
      overrides: [
        categoryCountsProvider.overrideWith((ref) => <String, int>{}),
      ],
      child: MaterialApp.router(
        locale: Locale(sprache),
        supportedLocales: AppL10n.supportedLocales,
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        routerConfig: GoRouter(
          initialLocation: AppRoutes.auswendiglernen,
          routes: [
            GoRoute(
                path: AppRoutes.auswendiglernen,
                builder: (_, _) => const AuswendiglernHomeScreen()),
            GoRoute(
                path: AppRoutes.auswendiglernDeck,
                builder: (_, s) => DeckStartScreen(
                    deck: auswendigDeck(s.pathParameters['deckId']!)!)),
          ],
          errorBuilder: (_, s) => Scaffold(body: Text('ZIEL ${s.uri}')),
        ),
      ),
    );

void main() {
  final alle = [...lernDecks, ...pruefungsDecks];
  final live = [for (final d in alle) if (FeatureFlags.isLive(d.flag)) d];

  test('Katalog: ids eindeutig, jedes Deck hat sein Flag', () {
    expect(alle.map((d) => d.id).toSet().length, alle.length);
    for (final d in alle) {
      expect(FeatureFlags.keys, contains(d.flag), reason: d.id);
      expect(auswendigDeck(d.id), same(d));
    }
    final flags = FeatureFlags.keys.where((k) => k.startsWith('deck.'));
    expect(flags.toSet(), alle.map((d) => d.flag).toSet(),
        reason: 'jedes deck.*-Flag gehört zu einem Deck im Katalog');
  });

  test('fertige Decks: Liste und Übungen sind da, Adressen führen auf Seiten',
      () {
    for (final d in live) {
      expect(d.liste, isNotNull, reason: '${d.id}: Liste');
      expect(d.uebung, isNotNull, reason: '${d.id}: Übungen');
      for (final ziel in [d.grammatik, d.uebung, d.pruefung, d.liste]) {
        if (ziel == null) continue;
        final treffer = appRouter.configuration.findMatch(Uri.parse(ziel));
        expect(treffer.isError, isFalse, reason: '${d.id}: $ziel');
      }
    }
  });

  test('Buch-Decks: Thema = Buch-id; jedes Buch ist ein vollständiges Deck',
      () {
    final roh = jsonDecode(
        File('assets/buecher/buecher.json').readAsStringSync());
    final liste = (roh is Map ? roh['buecher'] : roh) as List;
    final buecher = {for (final b in liste) (b as Map)['id'] as String};
    final decks = [for (final d in alle) if (d.lektionen) d];
    expect(decks.map((d) => d.thema).toSet(), buecher);
    for (final d in decks) {
      expect(d.grammatik, isNotNull, reason: '${d.id}: Grammatik');
      expect(d.pruefung, isNotNull, reason: '${d.id}: Prüfung');
    }
  });

  // Bis 2026-12-24 stand bei zwölf Decks die id («std:buch:…») als Name.
  test('Prüfung: jedes Buch-Deck heißt wie in Auswendiglernen', () {
    for (final d in alle.where((d) => d.lektionen)) {
      expect(buchTitel('${standardDeckPraefix}buch:${d.thema}'), d.titleDe);
    }
  });

  for (final sprache in const ['fa', 'en']) {
    testWidgets('jedes Deck: Antippen ⇒ Startseite, vier Knöpfe ($sprache)',
        (tester) async {
      tester.view.physicalSize = const Size(1000, 4000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_app(sprache));
      await tester.pumpAndSettle();
      // Nie ein roher Textschlüssel auf dem Bildschirm (bis 2026-12-22
      // stand unter jedem Deck z. B. «deck_konn_sub»).
      expect(find.textContaining('deck_'), findsNothing);

      for (final d in live) {
        await tester.tap(find.text(d.titleDe));
        await tester.pumpAndSettle();
        expect(find.byType(DeckStartScreen), findsOneWidget, reason: d.id);
        expect(
            find.descendant(
                of: find.byType(AppBar), matching: find.text(d.titleDe)),
            findsOneWidget);
        expect(find.textContaining('deck_'), findsNothing, reason: d.id);
        final ziele = [
          d.grammatik == null ? null : AppRoutes.grammatikAusDeck(d.grammatik!),
          d.uebung,
          d.pruefung,
          d.liste,
        ];
        for (var i = 0; i < _knoepfe.length; i++) {
          final knopf = find.byKey(ValueKey('deck_start_${_knoepfe[i]}'));
          expect(knopf, findsOneWidget, reason: '${d.id} ${_knoepfe[i]}');
          if (ziele[i] == null) continue;
          await tester.tap(knopf);
          await tester.pumpAndSettle();
          expect(find.text('ZIEL ${Uri.parse(ziele[i]!)}'), findsOneWidget,
              reason: '${d.id} ${_knoepfe[i]}');
          tester.element(find.textContaining('ZIEL')).pop();
          await tester.pumpAndSettle();
        }
        tester.element(find.byType(DeckStartScreen)).pop();
        await tester.pumpAndSettle();
      }
    });
  }

  // Lukas 2026-12-24: vom Deck aus kein zweiter Übungs-Knopf auf der
  // Grammatik-Seite; aus dem Grammatik-Bereich bleibt er (Regel 2026-12-17).
  for (final d in live.where((d) => d.grammatik != null)) {
    testWidgets('Grammatik von ${d.id}: Übungs-Knopf nur ohne Deck davor',
        (tester) async {
      tester.view.physicalSize = const Size(1000, 4000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      final knopf = find.byWidgetPredicate((w) =>
          w.key is ValueKey<String> &&
          RegExp('^(uebungen_link_|thema_uebungen_|thema_deck_uebungen_)')
              .hasMatch((w.key! as ValueKey<String>).value));
      for (final (ziel, zahl) in [
        (AppRoutes.grammatikAusDeck(d.grammatik!), findsNothing),
        // Positionsverben hatte nie einen Knopf auf der Grammatik-Seite.
        if (d.id != 'positionsverben') (d.grammatik!, findsWidgets),
      ]) {
        final treffer = appRouter.configuration.findMatch(Uri.parse(d.grammatik!));
        final route = treffer.last.route;
        final router = GoRouter(initialLocation: ziel, routes: [
          GoRoute(path: d.grammatik!, builder: route.builder),
        ]);
        await tester.runAsync(() async {
          await tester.pumpWidget(ProviderScope(
            key: UniqueKey(),
            child: MaterialApp.router(
              locale: const Locale('fa'),
              supportedLocales: AppL10n.supportedLocales,
              localizationsDelegates: const [
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              routerConfig: router,
            ),
          ));
          for (var i = 0; i < 10; i++) {
            await Future<void>.delayed(const Duration(milliseconds: 30));
            await tester.pump(const Duration(milliseconds: 50));
          }
        });
        expect(find.byType(Scaffold), findsWidgets);
        expect(knopf, zahl, reason: ziel);
      }
    });
  }

  testWidgets('was ein Deck noch nicht hat, meldet «به‌زودی»', (tester) async {
    // Ein Deck, das noch gar keinen Inhalt hat (die fertigen haben alles).
    final leer = alle.firstWhere((d) => d.pruefung == null && d.liste == null);
    await tester.pumpWidget(ProviderScope(
      child: MaterialApp(
        locale: const Locale('fa'),
        supportedLocales: AppL10n.supportedLocales,
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: DeckStartScreen(deck: leer),
      ),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('deck_start_pruefung')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.byType(DeckStartScreen), findsOneWidget);
  });
}
