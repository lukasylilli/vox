// Gemeinsames Gerüst aller Grammatik-Themenseiten (Lukas 2026-12-24):
// Kapitel statt langer Liste — und nichts geht dabei verloren.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:vox/core/l10n/app_l10n.dart';
import 'package:vox/core/router/app_router.dart';
import 'package:vox/features/auswendiglernen/data/auswendig_decks.dart';
import 'package:vox/features/grammatik/screens/deck_grammatik_screen.dart';
import 'package:vox/features/grammatik/widgets/grammatik_geruest.dart';

void main() {
  test('Feld kapitel: jeder Abschnitt genau einmal, beide Sprachen', () {
    var mitKapitel = 0;
    for (final f in Directory('assets/data').listSync().whereType<File>()) {
      if (!f.path.endsWith('_grammar.json')) continue;
      final g = jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
      final kapitel = (g['kapitel'] as List?)?.cast<Map<String, dynamic>>();
      final ids = [
        for (final s in (g['sections'] as List?) ?? const [])
          (s as Map)['section_id'] as String,
      ];
      expect(ids.toSet().length, ids.length, reason: f.path);
      if (kapitel == null) {
        // Ohne Kapitel wird nach Niveau geordnet ⇒ jeder braucht eines.
        for (final s in (g['sections'] as List?) ?? const []) {
          expect((s as Map)['level'], isNotEmpty, reason: f.path);
        }
        continue;
      }
      mitKapitel++;
      expect([for (final k in kapitel) ...k['sections'] as List]..sort(),
          ids.where((id) => !id.startsWith('spezial_')).toList()..sort(),
          reason: f.path);
      for (final k in kapitel) {
        for (final feld in ['id', 'title_fa', 'title_en']) {
          expect(k[feld], isNotEmpty, reason: '${f.path} $feld');
        }
        expect(grammatikSymbolNamen, contains(k['icon']), reason: f.path);
      }
    }
    expect(mitKapitel, 8);
  });

  final decks = [...lernDecks, ...pruefungsDecks]
      .where((d) => d.lektionen && d.grammatik != null)
      .toList();
  test('alle vierzehn fertigen Decks', () => expect(decks, hasLength(14)));

  for (final d in decks) {
    for (final sprache in const ['fa', 'en']) {
      testWidgets('${d.id}: Kapitel und alle Abschnitte öffnen ($sprache)',
          (tester) async {
        tester.view.physicalSize = const Size(390, 200000);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);
        final route = appRouter.configuration
            .findMatch(Uri.parse(d.grammatik!))
            .last
            .route;
        final router = GoRouter(initialLocation: d.grammatik!, routes: [
          GoRoute(path: d.grammatik!, builder: route.builder),
        ]);
        await tester.runAsync(() async {
          await tester.pumpWidget(ProviderScope(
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
          for (var i = 0;
              i < 60 &&
                  find.byType(GrammatikGeruest).evaluate().isEmpty &&
                  find.byKey(const ValueKey('ordner_a2')).evaluate().isEmpty;
              i++) {
            await Future<void>.delayed(const Duration(milliseconds: 30));
            await tester.pump(const Duration(milliseconds: 50));
          }
          await Future<void>.delayed(const Duration(milliseconds: 100));
        });
        await tester.pumpAndSettle();
        // Deck mit Lektionen im Katalog (Stufe 2): Ordner je Niveau statt
        // Kapitel — deck_grammatik_lektionen_test.dart.
        if (find.byType(DeckGrammatikScreen).evaluate().isNotEmpty) {
          // Prüfungs-Decks haben nur ihr eigenes Niveau (B2 oder C1).
          expect(
              ['a2', 'b2', 'c1'].any((n) =>
                  find.byKey(ValueKey('ordner_$n')).evaluate().isNotEmpty),
              isTrue);
          expect(tester.takeException(), isNull);
          return;
        }
        expect(find.byType(GrammatikGeruest), findsOneWidget);

        Finder mit(String vorne) => find.byWidgetPredicate((w) =>
            w.key is ValueKey<String> &&
            (w.key! as ValueKey<String>).value.startsWith(vorne));
        // Jedes fertige Deck hat seine «آموزش ویژه», außer diesen.
        expect(
            find.byKey(const ValueKey('kapitel_spezial')).evaluate().isEmpty,
            const {
              'praepositionen',
              'verb_praep',
            }.contains(d.id),
            reason: d.id);

        final kapitel = [
          for (final e in mit('kapitel_').evaluate())
            (e.widget.key! as ValueKey<String>).value,
        ];
        final zuerst = kapitel.firstWhere((k) => k != 'kapitel_spezial');
        for (final k in kapitel.where((k) => k != zuerst)) {
          await tester.tap(find
              .descendant(
                  of: find.byKey(ValueKey(k)), matching: find.byType(ListTile))
              .first);
          await tester.pumpAndSettle();
        }
        final abschnitte = [
          for (final e in mit('abschnitt_').evaluate())
            (e.widget.key! as ValueKey<String>).value,
        ];
        expect(abschnitte, isNotEmpty);
        for (final a in abschnitte) {
          final kachel = find.byKey(ValueKey(a));
          final vorher =
              find.descendant(of: kachel, matching: find.byType(RichText));
          final n = vorher.evaluate().length;
          await tester.tap(
              find.descendant(of: kachel, matching: find.byType(ListTile)).first);
          await tester.pumpAndSettle();
          expect(vorher.evaluate().length, greaterThan(n), reason: a);
        }
        expect(tester.takeException(), isNull);
      });
    }
  }
}
