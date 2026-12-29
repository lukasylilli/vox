// FILE: test/grammatik_fragen_test.dart
// PURPOSE: Wächter (Lukas 2026-12-29):
//   · Häufige Fragen (docs/zukunft/HAEUFIGE_FRAGEN.md): vollständig, in
//     Ordnern, Filter und Suche, jede führt zu ihren Lektionen;
//   · andere Namen der Grammatik («Imperfekt») finden die Lektion, sind aber
//     nirgends zu sehen;
//   · der Ordner Auswendiglernen in jedem Kapitel zeigt die Decks mit allen
//     ihren Lektionen — ohne Kopie.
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
import 'package:vox/features/grammatik/controllers/grammar_catalog_controller.dart';
import 'package:vox/features/grammatik/models/grammar_catalog.dart';
import 'package:vox/features/grammatik/models/grammatik_filter.dart';
import 'package:vox/features/grammatik/models/grammatik_ordner.dart';
import 'package:vox/features/grammatik/screens/grammatik_frage_screen.dart';
import 'package:vox/features/grammatik/screens/grammatik_ordner_screen.dart';
import 'package:vox/features/grammatik/widgets/lage_bild.dart';

void main() {
  final katalog = GrammatikKatalog.fromJson(
      jsonDecode(File('assets/data/grammatik_katalog.json').readAsStringSync())
          as Map<String, dynamic>);
  final slugs = {for (final e in katalog.eintraege) e.slug};
  const geruest = GrammatikAnsicht.geruest;

  test('Fragen: vollständig, ids gibt es, Niveau vom Kapitel', () {
    expect(katalog.fragen.length, greaterThanOrEqualTo(42));
    expect({for (final f in katalog.fragen) f.slug},
        hasLength(katalog.fragen.length));
    for (final f in katalog.fragen) {
      final kap = katalog.kapitel.where((c) => f.kapitel.contains(c.id));
      expect(kap, hasLength(f.kapitel.length), reason: f.slug);
      expect(kap.expand((c) => c.niveaus), contains(f.niveau), reason: f.slug);
      expect(f.lektionen, isNotEmpty, reason: f.slug);
      expect(slugs, containsAll(f.lektionen), reason: f.slug);
      expect(katalog.schlagwoerter.map((s) => s.id),
          containsAll(f.schlagwoerter),
          reason: f.slug);
      expect(f.schlagwoerter, isNotEmpty, reason: f.slug);
      expect(f.de, contains('?'), reason: f.slug);
      expect(f.fa, contains('؟'), reason: f.slug);
      expect(f.en, endsWith('?'), reason: f.slug);
      expect(f.bodyDe, isNotEmpty, reason: f.slug);
      expect(f.teile.where((t) => t.istSatz), isNotEmpty, reason: f.slug);
      for (final t in f.teile.where((t) => t.bild.isNotEmpty)) {
        expect(LageBild.gibtEs(t.bild), isTrue, reason: f.slug);
      }
      expect(appRouter.configuration
          .findMatch(Uri.parse(AppRoutes.grammatikFrage(f.slug)))
          .isError, isFalse);
    }
  });

  test('Fragen: in jeder Ansicht ein Ordner, im Kapitel unter den Lektionen',
      () {
    for (final a in GrammatikAnsicht.values) {
      if (a == GrammatikAnsicht.alphabetisch) continue;
      expect(ansichtInhalt(katalog, a, const []).kinder.map((o) => o.id),
          contains(fragenOrdner));
      final gefunden = <String>[
        for (final n in ansichtInhalt(katalog, a, [fragenOrdner]).kinder)
          for (final f in fragenIn(katalog, a, [fragenOrdner, n.id])) f.slug,
      ];
      expect(gefunden.toSet(), {for (final f in katalog.fragen) f.slug});
      expect(gefunden, hasLength(katalog.fragen.length));
    }
    for (final f in katalog.fragen) {
      final orte = [
        for (final c in katalog.kapitel)
          if (f.kapitel.contains(c.id))
            for (final n in c.niveaus)
              ...fragenIn(katalog, geruest, [n, c.teil, c.id])
                  .where((x) => x.slug == f.slug),
      ];
      expect(orte, isNotEmpty, reason: f.slug);
    }
  });

  test('Fragen: Suche und Filter', () {
    List<String> s(String suche, [GrammatikFilter f = GrammatikFilter.leer]) =>
        [for (final x in grammatikFragenFiltern(katalog, f, suche: suche)) x.slug];
    expect(s('stellen'), contains('stehen-stellen'));
    expect(s('#häufigefragen #passiv'), ['was-ist-werden']);
    expect(s('imperfekt'), contains('perfekt-oder-praeteritum'));
    final b1 = GrammatikFilter.leer.umschalten(GrammatikBereich.niveau, 'b1');
    expect(s('', b1), isNotEmpty);
    expect(s('', b1).length, lessThan(katalog.fragen.length));
    expect(
        s('', GrammatikFilter.leer
            .umschalten(GrammatikBereich.deck, 'reflexivverben')),
        contains('mich-oder-mir'));
    expect(s('', GrammatikFilter.leer.umschalten(GrammatikBereich.lektion, '1')),
        isEmpty);
  });

  test('andere Namen: jeder findet mindestens eine Lektion', () {
    expect(katalog.begriffe.length, greaterThanOrEqualTo(65));
    final kapitel = {for (final c in katalog.kapitel) c.id};
    for (final b in katalog.begriffe) {
      expect(kapitel, containsAll(b.kapitel), reason: b.de);
      // Noch leeres Kapitel: der Name wirkt, sobald eine Lektion da ist.
      if (!katalog.eintraege.any((e) => b.kapitel.contains(e.kapitel))) {
        expect(b.kapitel, ['b07'], reason: b.de);
        continue;
      }
      expect(
          grammatikFiltern(katalog, GrammatikFilter.leer,
              suche: b.de.toLowerCase()),
          isNotEmpty,
          reason: b.de);
    }
    List<String> l(String s) => [
          for (final e in grammatikFiltern(katalog, GrammatikFilter.leer,
              suche: s))
            e.slug,
        ];
    expect(l('imperfekt'), contains('praeteritum'));
    expect(l('irrealis'), contains('konjunktiv-2-gegenwart'));
    expect(l('substantiv'), contains('pluralbildung'));
    expect(l('verbvalenz'), contains('verb-und-ergaenzungen'));
  });

  test('Kapitel › Auswendiglernen: Decks mit allen ihren Lektionen', () {
    var n = 0;
    for (final c in katalog.kapitel) {
      for (final niveau in c.niveaus) {
        final pfad = [niveau, c.teil, c.id];
        final hier = ansichtInhalt(katalog, geruest, pfad);
        final decks = {for (final e in hier.lektionen) ...e.decks};
        expect(hier.kinder.map((o) => o.id),
            decks.isEmpty ? isEmpty : [auswendigOrdner],
            reason: '$pfad');
        if (decks.isEmpty) continue;
        n++;
        final innen = [...pfad, auswendigOrdner];
        final ordner = ansichtInhalt(katalog, geruest, innen).kinder;
        expect({for (final o in ordner) o.id}, decks, reason: '$pfad');
        for (final o in ordner) {
          expect(o.anzahl, katalog.byDeck(o.id).length);
          // Derselbe Ordner wie oben unter Auswendiglernen.
          expect(unterordnerPfad(innen, o), [auswendigOrdner, o.id]);
        }
        expect(ordnerNamen(katalog, geruest.ebenenFuer(innen), innen).last,
            'Auswendiglernen');
      }
    }
    expect(n, greaterThan(60));
  });

  // Lukas 2026-12-29: in einem Deck stehen ALLE passenden Lektionen.
  test('Decks: verwandte Decks und Grundlagen fehlen nicht', () {
    Set<String> deck(String id) =>
        {for (final e in katalog.byDeck(id)) e.slug};
    // Verben sind ein Teil von Nomen · Verb · Adjektiv + Präposition.
    expect(
        deck('nomen_verb_adjektiv_praeposition'),
        containsAll(deck('verben_mit_praepositionen')
            .where((s) => s.startsWith('verb-praep-'))));
    expect(
        deck('konnektoren'),
        containsAll([
          'und-oder-aber-denn', 'konjunktionen', 'deshalb-trotzdem-dann', //
          'nebensaetze-einfuehrung', 'dass-saetze', 'modalverben-nebensatz',
          'plusquamperfekt', 'negation-genauer', 'temporaladverbien',
          'nominalstil-umformen', 'zweiteilige-konnektoren',
        ]));
    expect(
        deck('unregelmaessige_verben'),
        containsAll([
          'modalverben', 'positionsverben-perfekt', 'vorgangspassiv', //
          'tempusformen-ueberblick',
        ]));
  });

  Widget app(String sprache, Widget seite) => ProviderScope(
        overrides: [
          grammatikKatalogProvider.overrideWith((ref) => katalog),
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
            routes: [GoRoute(path: '/', builder: (_, _) => seite)],
            errorBuilder: (_, s) => Scaffold(body: Text('ZIEL ${s.uri}')),
          ),
        ),
      );

  for (final sprache in const ['fa', 'en']) {
    testWidgets('jede Frage wird gezeichnet, schmales Handy ($sprache)',
        (tester) async {
      tester.view.physicalSize = const Size(320, 6000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      for (final f in katalog.fragen) {
        await tester.pumpWidget(app(
            sprache, GrammatikFrageScreen(key: ValueKey(f.slug), slug: f.slug)));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: f.slug);
        for (final s in f.lektionen) {
          expect(find.byKey(ValueKey('lektion_$s')), findsOneWidget,
              reason: f.slug);
        }
        await tester.pumpWidget(const SizedBox());
      }
    });
  }

  testWidgets('Kapitelseite: Lektionen, Frage, Ordner Auswendiglernen',
      (tester) async {
    tester.view.physicalSize = const Size(400, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(app(
        'fa',
        const GrammatikOrdnerScreen(
            ansicht: geruest, pfad: ['b1', 'verben_3', 'a51'])));
    await tester.pumpAndSettle();
    final lektion = tester.getTopLeft(
        find.byKey(const ValueKey('lektion_reflexivpronomen-dativ')));
    final frage =
        tester.getTopLeft(find.byKey(const ValueKey('frage_mich-oder-mir')));
    final ordner = find.byKey(const ValueKey('ordner_auswendiglernen'));
    expect(lektion.dy, lessThan(frage.dy));
    expect(frage.dy, lessThan(tester.getTopLeft(ordner).dy));
    await tester.tap(ordner);
    await tester.pumpAndSettle();
    expect(
        find.text('ZIEL ${AppRoutes.grammatikOrdner('geruest', [
              'b1', 'verben_3', 'a51', 'auswendiglernen', //
            ])}'),
        findsOneWidget);
  });
}
