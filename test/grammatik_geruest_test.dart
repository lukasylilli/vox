// FILE: test/grammatik_geruest_test.dart
// Wächter: Lehrgang der Grammatik (docs/zukunft/GRAMMATIK_GERUEST.md).
//   · Teile und Kapitel genau wie die Tabelle des Plans: Thema, Niveau,
//     Reihenfolge; leere Kapitel sind sichtbar;
//   · eine eingeordnete Lektion hat ein Niveau ihres Kapitels;
//   · Auswendiglernen › Deck › Niveau: alle Deck-Lektionen;
//   · jede Lektion hat Hashtags aus dem Katalog, die Suche findet sie.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vox/core/constants/app_routes.dart';
import 'package:vox/core/l10n/app_l10n.dart';
import 'package:vox/core/router/app_router.dart';
import 'package:vox/core/widgets/hashtags.dart';
import 'package:vox/core/widgets/vox_empty_state.dart';
import 'package:vox/features/grammatik/controllers/grammar_catalog_controller.dart';
import 'package:vox/features/grammatik/controllers/grammar_controller.dart';
import 'package:vox/features/grammatik/controllers/grammatik_lektion_controller.dart';
import 'package:vox/features/grammatik/models/grammar_catalog.dart';
import 'package:vox/features/grammatik/models/grammatik_filter.dart';
import 'package:vox/features/grammatik/models/grammatik_hashtags.dart';
import 'package:vox/features/grammatik/models/grammatik_ordner.dart';
import 'package:vox/features/wortschatz/controllers/word_controller.dart';

void main() {
  final katalog = GrammatikKatalog.fromJson(
      jsonDecode(File('assets/data/grammatik_katalog.json').readAsStringSync())
          as Map<String, dynamic>);
  const a = GrammatikAnsicht.geruest;

  List<String> namen(List<String> pfad) =>
      [for (final o in ansichtInhalt(katalog, a, pfad).kinder) o.de];

  test('Kapitel = Tabelle in GRAMMATIK_GERUEST.md', () {
    final zeilen = RegExp(r'^\| ([ABZ])(\d+) \| (.*?) \| ([ABC12·]+) \|',
            multiLine: true)
        .allMatches(
            File('docs/zukunft/GRAMMATIK_GERUEST.md').readAsStringSync());
    expect([
      for (final k in katalog.kapitel) (k.id, k.de, k.niveaus.join('·')),
    ], [
      for (final z in zeilen)
        (
          '${z[1]!.toLowerCase()}${z[2]!.padLeft(2, '0')}',
          z[3],
          z[4]!.toLowerCase(),
        ),
    ]);
    expect(katalog.kapitel.length, 176);
    expect(katalog.teile.length, 28);
  });

  test('Teile und Kapitel vollständig und eindeutig', () {
    final teile = [for (final t in katalog.teile) t.id];
    expect(teile.toSet().length, teile.length);
    expect({for (final t in katalog.teile) t.de}.length, teile.length);
    // Kein Teil leer, Kapitel in der Reihenfolge der Teile.
    expect({for (final k in katalog.kapitel) k.teil}.toList(), teile);
    for (final k in katalog.kapitel) {
      expect([k.de, k.fa, k.en], everyElement(isNotEmpty), reason: k.id);
      expect(katalogNiveaus, containsAll(k.niveaus), reason: k.id);
    }
    for (final t in katalog.teile) {
      expect([t.de, t.fa, t.en], everyElement(isNotEmpty), reason: t.id);
    }
  });

  test('eingeordnete Lektion: Kapitel gibt es, Niveau passt', () {
    final kapitel = {for (final k in katalog.kapitel) k.id: k};
    for (final e in katalog.eintraege.where((e) => e.kapitel.isNotEmpty)) {
      expect(kapitel[e.kapitel]?.niveaus, contains(e.niveau), reason: e.slug);
    }
  });

  test('Einordnung (Stufe 2) = Abschnitt 10 des Plans', () {
    final plan = File('docs/zukunft/GRAMMATIK_GERUEST.md').readAsStringSync();
    // Spalte «م۲»: ✅ genau bei Kapiteln mit Lektionen.
    expect({
      for (final z in RegExp(r'^\| ([ABZ])(\d+) \|.*\| ✅ \| ✅ \| [^|]+ \|$',
              multiLine: true)
          .allMatches(plan))
        '${z[1]!.toLowerCase()}${z[2]!.padLeft(2, '0')}',
    }, {
      for (final e in katalog.eintraege)
        if (e.kapitel.isNotEmpty) e.kapitel,
    });
    // Jede Lektion hat ein Kapitel oder ein Deck (Stufe 3): nichts Neues
    // außerhalb des Lehrgangs.
    for (final e in katalog.eintraege.where((e) => e.kapitel.isEmpty)) {
      expect(e.decks, isNotEmpty, reason: '${e.slug}: ohne Kapitel');
    }
    // Ohne Kapitel nur, was der Plan nennt — und Redemittel, die allein im
    // Ordner Auswendiglernen stehen.
    final offen = plan.substring(plan.indexOf('### بیرون از فصل‌ها'));
    expect({
      for (final e in katalog.eintraege)
        if (e.kapitel.isEmpty && !e.schlagwoerter.contains('redemittel'))
          e.slug,
    }, {
      for (final z in RegExp(r'^\|.*$', multiLine: true).allMatches(offen))
        for (final s in RegExp(r'`([a-z0-9-]+)`').allMatches(z[0]!)) s[1]!,
    });
  });

  test('Lektion n: je Kapitel und Niveau 1, 2, 3 …; Weg und Reihenfolge', () {
    expect(GrammatikAnsicht.standard, a);
    for (final k in katalog.kapitel) {
      for (final n in k.niveaus) {
        final l = ansichtInhalt(katalog, a, [n, k.teil, k.id]).lektionen;
        expect([for (final e in l) e.lehrgangNummer],
            [for (var i = 1; i <= l.length; i++) i],
            reason: '${k.id} $n');
      }
    }
    // Leicht vor schwer, auch wenn die Lektionen aus mehreren Themen kommen.
    List<String> slugs(List<String> pfad) =>
        [for (final e in ansichtInhalt(katalog, a, pfad).lektionen) e.slug];
    final a42 = slugs(['a2', 'satzverbindungen_1', 'a42']);
    expect(a42.first, 'nebensaetze-einfuehrung');
    expect(a42.last, 'modalverben-nebensatz');
    expect(slugs(['b1', 'verben_3', 'a49']).first, 'praeteritum');
    final e = katalog.eintraege.firstWhere((e) => e.slug == a42.first);
    expect(katalog.ortVon(e),
        'Nebensätze mit weil, dass, wenn · Lektion 1');
    expect(katalog.wegVon(e).length, 2);
  });

  test('Ordner: Niveau › Teil › Kapitel, auch leere', () {
    expect(namen([]), [
      'A1', 'A2', 'B1', 'B2', 'C1', 'Auswendiglernen', 'Häufige Fragen', //
    ]);
    expect(namen(['a1']), [
      'Verben 1',
      'Sätze und Fragen',
      'Pronomen, Nomen und Artikel',
      'Verben 2',
      'Präpositionen 1',
      'Wortbildung',
      'Zusatzthemen',
    ]);
    expect(namen(['a1', 'verben_1']).last, 'Imperativ');
    // Ein Teil mit zwei Niveaus: je Niveau nur dessen Kapitel.
    expect(namen(['a1', 'verben_2']),
        ['Präteritum von sein und haben', 'Perfekt mit haben']);
    expect(namen(['a2', 'verben_2']).length, 5);
    // Kapitel mit zwei Niveaus stehen in beiden.
    for (final n in ['b2', 'c1']) {
      expect(namen([n, 'passiv']), contains('Passiv in allen Zeiten'));
    }
    expect(ordnerNamen(katalog, a.ebenen, ['a1', 'verben_1', 'a08']),
        ['A1', 'Verben 1', 'Imperativ']);
  });

  test('Auswendiglernen › Deck › Niveau: jede Deck-Lektion', () {
    final gefunden = <String>{};
    final decks = ansichtInhalt(katalog, a, [auswendigOrdner]).kinder;
    expect(decks.length, katalog.decks.length);
    for (final d in decks) {
      expect(d.de, isNot(d.id));
      for (final n in ansichtInhalt(katalog, a, [auswendigOrdner, d.id]).kinder) {
        final l = ansichtInhalt(katalog, a, [auswendigOrdner, d.id, n.id])
            .lektionen;
        expect(l.length, n.anzahl);
        expect(l.every((e) => e.niveau == n.id && e.decks.contains(d.id)),
            isTrue);
        gefunden.addAll(l.map((e) => e.slug));
      }
    }
    expect(gefunden, {
      for (final e in katalog.eintraege)
        if (e.decks.isNotEmpty) e.slug,
    });
  });

  test('Hashtags: jede Lektion, ohne Doppelte; Suche', () {
    for (final e in katalog.eintraege) {
      final h = grammatikHashtags(katalog, e);
      expect(h.length, greaterThanOrEqualTo(3), reason: e.slug);
      expect(h.toSet().length, h.length);
      expect(h.first, '#${e.niveau.toUpperCase()}');
      expect(h, everyElement(matches(RegExp(r'^#[A-Za-z0-9ÄÖÜäöüß]+$'))));
    }
    final e =
        katalog.eintraege.firstWhere((e) => e.slug == 'reflexive-verben');
    expect(grammatikHashtags(katalog, e),
        containsAll(['#A2', '#Verben', '#ReflexiveVerben']));
    List<String> suche(String s) => [
          for (final e
              in grammatikFiltern(katalog, GrammatikFilter.leer, suche: s))
            e.slug,
        ];
    expect(suche('#a2 #reflexiveverben'), contains('reflexive-verben'));
    expect(suche('#a1 #reflexiveverben'), isNot(contains('reflexive-verben')));
    expect(suche('#a2').length, katalog.byNiveau('a2').length);
    expect(suche('reflexive verben'), contains('reflexiv-gehoben'));
    expect(suche('#gibtesnicht'), isEmpty);
    expect(suche('').length, katalog.eintraege.length);
  });

  for (final sprache in const ['fa', 'en']) {
    testWidgets('Lehrgang wählen, leeres Kapitel, Deck, Hashtags ($sprache)',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(390, 4000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final router = GoRouter(
        initialLocation: AppRoutes.grammatik,
        routes: [
          for (final r in appRouter.configuration.routes)
            if (r is GoRoute && r.path == AppRoutes.grammatik) r,
        ],
      );
      await tester.pumpWidget(ProviderScope(
        overrides: [
          grammatikKatalogProvider.overrideWith((ref) => katalog),
          grammatikLektionenProvider.overrideWith((ref) => const {}),
          grammatikUebungenProvider.overrideWith((ref) => const {}),
          allWordsProvider.overrideWith((ref) => Stream.value(const [])),
          lessonsByLevelProvider
              .overrideWith((ref, _) => Stream.value(const [])),
        ],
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
      Future<void> tippen(String key) async {
        await tester.tap(find.byKey(ValueKey(key)));
        await tester.pumpAndSettle();
      }

      await tester.tap(find.byIcon(Icons.tune_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Niveau › Kapitel'));
      await tester.pumpAndSettle();
      await tippen('grammatik_filter_anzeigen');
      // Leer heißt: keine Lektion und keine häufige Frage (A61 hat eine).
      final leer = katalog.kapitel.firstWhere((k) =>
          !katalog.eintraege.any((e) => e.kapitel == k.id) &&
          !katalog.fragen.any((f) => f.kapitel.contains(k.id)));
      for (final o in [leer.niveaus.first, leer.teil, leer.id]) {
        await tippen('ordner_$o');
      }
      expect(find.byType(VoxEmptyState), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Alle Ordner passen auf ein schmales Handy.
      for (final n in katalogNiveaus) {
        for (final t in ansichtInhalt(katalog, a, [n]).kinder) {
          router.go(AppRoutes.grammatikOrdner(a.name, [n, t.id]));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: '$n ${t.id}');
        }
      }

      router.go(AppRoutes.grammatik);
      await tester.pumpAndSettle();
      for (final o in const [auswendigOrdner, 'reflexivverben', 'a2']) {
        await tippen('ordner_$o');
      }
      await tippen('lektion_reflexive-verben');
      expect(find.byType(Hashtags), findsOneWidget);
      expect(find.text('#ReflexiveVerben'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
