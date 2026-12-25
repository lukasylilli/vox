// FILE: test/deck_grammatik_lektionen_test.dart
// PHASE: Struktur Grammatik/Übungen, Stufe 2 (Lukas 2026-12-25,
//        docs/zukunft/STRUKTUR_GRAMMATIK_UEBUNGEN.md)
//
// Wächter für Decks, deren Grammatik aus Lektionen des Katalogs besteht
// (bisher: Dativ und Akkusativ Verben, Reflexivverben, Trennbare Verben):
//   · jede Lektion hat genau EIN Niveau (Katalog = Inhalt), mehrere
//     Erklärungen, eine Tabelle, mindestens 8 geschriebene Übungen;
//   · nichts aus der alten Deck-Grammatik ist verloren;
//   · Reihen («Teil 2 von 3») steigen im Niveau;
//   · eine umgezogene Übung behält ihren Schlüssel (Leitner-Fortschritt);
//   · Seite des Decks: dieselben Lektionen, von dort nirgends Übungen.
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
import 'package:vox/core/widgets/deutsch_text.dart';
import 'package:vox/features/grammatik/controllers/grammar_catalog_controller.dart';
import 'package:vox/features/grammatik/controllers/grammatik_lektion_controller.dart';
import 'package:vox/features/grammatik/models/beispiel_uebungen.dart';
import 'package:vox/features/grammatik/models/grammar_catalog.dart';
import 'package:vox/features/grammatik/models/grammatik_lektion.dart';
import 'package:vox/features/grammatik/models/grammatik_uebung.dart';
import 'package:vox/features/grammatik/screens/grammatik_lektion_screen.dart';
import 'package:vox/features/wortschatz/controllers/word_controller.dart';

const _decks = [
  'dativ_akkusativ_verben',
  'reflexivverben',
  'trennbare_untrennbare_verben',
];

Map<String, dynamic> _lies(String pfad) =>
    jsonDecode(File(pfad).readAsStringSync()) as Map<String, dynamic>;

void main() {
  final katalog =
      GrammatikKatalog.fromJson(_lies('assets/data/grammatik_katalog.json'));
  final roh = <String, Map<String, dynamic>>{};
  final lektionen = <String, GrammatikLektion>{};
  final uebungen = <String, List<GrammatikUebung>>{};
  for (final pfad in grammatikContentFiles) {
    final d = _lies(pfad);
    for (final l in (d['lessons'] as List).cast<Map<String, dynamic>>()) {
      roh[l['slug'] as String] = l;
      lektionen[l['slug'] as String] = GrammatikLektion.fromJson(l);
    }
    for (final e in (d['exercises'] as List).cast<Map<String, dynamic>>()) {
      final u = GrammatikUebung.ausJson(e)!;
      (uebungen[u.lektionSlug] ??= []).add(u);
    }
  }

  for (final deck in _decks) {
    test('$deck: jede Lektion ein Niveau, Inhalt und Übungen', () {
      final hier = katalog.byDeck(deck);
      expect(hier, isNotEmpty);
      for (final e in hier) {
        final l = lektionen[e.slug]!;
        expect(e.niveaus, hasLength(1), reason: e.slug);
        expect([for (final n in l.levels) n.toLowerCase()], e.niveaus,
            reason: e.slug);
        expect(l.titleDe, e.de);
        expect(l.titleFa, e.fa);
        expect(l.explanationBlocks.length, greaterThanOrEqualTo(3),
            reason: e.slug);
        expect(l.tables, isNotEmpty, reason: e.slug);
        expect(l.examples.length, greaterThanOrEqualTo(6), reason: e.slug);
        expect(uebungen[e.slug]!.length, greaterThanOrEqualTo(8),
            reason: e.slug);
        for (final s in l.relatedSlugs) {
          expect(katalog.eintraege.map((x) => x.slug), contains(s));
        }
      }
      final info = katalog.decks.firstWhere((d) => d.id == deck);
      expect(info.zusammenfassungFa, isNotEmpty);
      expect(info.zusammenfassungEn, isNotEmpty);
    });

    test('$deck: Übungen verraten die Antwort nicht', () {
      for (final e in katalog.byDeck(deck)) {
        for (final u in uebungen[e.slug]!) {
          switch (u.art) {
            case UebungsArt.matching:
              expect(u.rechteWerte.length, greaterThan(1),
                  reason: '${u.schluessel}: nur eine Antwort möglich');
            case UebungsArt.fillBlank:
              final ohne = u.satz.replaceAll('___', ' ');
              expect(
                  RegExp('(^|[^\\wäöüß])${RegExp.escape(u.loesung)}'
                          r'($|[^\wäöüß])')
                      .hasMatch(ohne),
                  isFalse,
                  reason: '${u.schluessel}: Lösung steht im Satz');
            case UebungsArt.transform:
              // Getippt: der Auftrag sagt immer, dass ein ganzer Satz kommt.
              expect(u.anweisungFa, contains('کل جمله را بنویس'),
                  reason: u.schluessel);
            default:
          }
        }
      }
    });
  }

  test('Alte Deck-Grammatik Dativ/Akkusativ: alles in den Lektionen', () {
    final alt = _lies('assets/data/dativ_akkusativ_grammar.json');
    final verben = {
      for (final v in (jsonDecode(
              File('assets/data/dativ_akkusativ_data.json').readAsStringSync())
          as List))
        (v as Map)['id']: v['verb_infinitive'] as String,
    };
    final text = jsonEncode([
      for (final e in katalog.byDeck('dativ_akkusativ_verben')) roh[e.slug],
    ]);
    for (final e in alt['word_order_examples'] as List) {
      expect(text, contains((e as Map)['de']));
    }
    for (final feld in const [
      'common_dativ_only_verb_ids',
      'common_dativ_akkusativ_verb_ids',
      'confusable_akkusativ_verb_ids',
      'a1_simple_verb_ids',
    ]) {
      for (final id in alt[feld] as List) {
        expect(text, contains(verben[id]!), reason: '$feld ${verben[id]}');
      }
    }
    for (final x in const ['beantworten', 'unterstützen', 'Ich gebe dir es']) {
      expect(text, contains(x));
    }
  });

  test('Alte Deck-Grammatik Reflexivverben: alles in den Lektionen', () {
    final alt = _lies('assets/data/reflexiv_grammar.json');
    final text = jsonEncode([
      for (final e in katalog.byDeck('reflexivverben')) roh[e.slug],
    ]);
    final abschnitte = {
      for (final s in alt['sections'] as List)
        (s as Map)['section_id'] as String: s,
    };
    for (final g
        in abschnitte['prepositions_with_reflexive']!['groups'] as List) {
      for (final e in (g as Map)['examples'] as List) {
        expect(text, contains((e as Map)['example_de']));
      }
    }
    for (final p
        in abschnitte['akkusativ_vs_dativ_pronoun']!['comparison_pairs']
            as List) {
      expect(text, contains(((p as Map)['akkusativ'] as Map)['de']));
      expect(text, contains((p['dativ'] as Map)['de']));
    }
    for (final id in const ['reciprocal', 'partizip_perfekt']) {
      for (final e in abschnitte[id]!['examples'] as List) {
        expect(text, contains((e as Map)['de']));
      }
    }
    for (final r in abschnitte['word_order']!['rules'] as List) {
      for (final e in (r as Map)['examples'] as List) {
        expect(text, contains((e as Map)['de']));
      }
    }
  });

  test('Alte Deck-Grammatik Trennbare Verben: alles in den Lektionen', () {
    final alt = _lies('assets/data/trennbar_grammar.json');
    final hier = katalog.byDeck('trennbare_untrennbare_verben');
    final text = jsonEncode([for (final e in hier) roh[e.slug]]);
    final paare = {
      for (final u in uebungen['trennbar-oder-untrennbar']!)
        for (final p in u.paare) p.links: p.rechts,
    };
    for (final z in alt['prefix_meaning_table'] as List) {
      expect(text, contains((z as Map)['prefix']));
      for (final v in (z['example_de'] as String).split(', ')) {
        expect(text, contains(v));
      }
    }
    for (final l in alt['spezial_lektionen'] as List) {
      for (final e in (l as Map)['examples'] as List) {
        expect(text, contains((e as Map)['de']));
      }
      // Das frühere Mini-Quiz ist jetzt eine echte Übung.
      for (final q in (l['quiz'] as List?) ?? const []) {
        expect(paare[(q as Map)['de']], q['antwort']);
      }
    }
    for (final r in alt['grammar_rules'] as List) {
      for (final e in (r as Map)['examples'] as List) {
        expect(text, contains((e as Map)['de']));
      }
    }
  });

  test('Deutsch im persischen Text: jede Stelle für sich isoliert', () {
    String zeigen(String s) => deutschImText(s)
        .replaceAll('\u2066', '[')
        .replaceAll('\u2069', ']');
    expect(zeigen('با bei-، entgegen- و ent- می‌آید.'),
        'با [bei-]، [entgegen-] و [ent-] می‌آید.');
    expect(zeigen('جدا می‌شوند: Ich stimme dir zu. ولی نه.'),
        'جدا می‌شوند: [Ich stimme dir zu.] ولی نه.');
    expect(zeigen('مذکر: dem. جمع یک -n دارد (Wem? به کی؟)'),
        'مذکر: [dem]. جمع یک [-n] دارد ([Wem?] به کی؟)');
    expect(deutschImText('Only English.'), 'Only English.');
  });

  test('Reihen: Teile steigen im Niveau', () {
    const ordnung = ['a1', 'a2', 'b1', 'b2', 'c1', 'c2'];
    final reihen = {for (final e in katalog.eintraege) ?e.reihe};
    expect(reihen, isNotEmpty);
    for (final r in reihen) {
      final teile =
          katalog.teile(katalog.eintraege.firstWhere((e) => e.reihe == r));
      expect(teile.length, greaterThan(1), reason: r);
      for (var i = 1; i < teile.length; i++) {
        expect(ordnung.indexOf(teile[i].niveau),
            greaterThan(ordnung.indexOf(teile[i - 1].niveau)),
            reason: r);
      }
    }
  });

  test('umgezogene Übung behält ihren Schlüssel; Beispiel-Übungen gleich', () {
    final u = uebungen['akkusativ-dativ-im-passiv']!
        .firstWhere((u) => u.id == 'ex-akk-4');
    expect(u.schluessel, 'akkusativergaenzung/ex-akk-4');
    expect(
        uebungen['trennbar-perfekt']!
            .firstWhere((u) => u.id == 'ex-trenn-4')
            .schluessel,
        'trennbare-verben/ex-trenn-4');
    // Schlüssel vor dem Umbau (2026-12-25) — der Leitner hängt daran.
    const vorher = <String, List<String>>{
      'trennbare-verben': [
        'bsp-1-matching',
        'bsp-2-richtigFalsch',
        'bsp-3-richtigFalsch',
        'bsp-4-richtigFalsch',
        'bsp-5-bedeutung',
        'bsp-6-wordOrder',
      ],
      'reflexive-verben': [
        'bsp-1-matching',
        'bsp-2-wordOrder',
        'bsp-3-satzWahl',
        'bsp-4-wordOrder',
        'bsp-5-richtigFalsch',
        'bsp-6-wordOrder',
      ],
      'akkusativergaenzung': [
        'bsp-1-matching',
        'bsp-2-satzWahl',
        'bsp-3-bedeutung',
        'bsp-4-richtigFalsch',
        'bsp-5-bedeutung',
        'bsp-6-richtigFalsch',
      ],
      'dativergaenzung': [
        'bsp-1-richtigFalsch',
        'bsp-2-matching',
        'bsp-3-bedeutung',
        'bsp-4-satzWahl',
        'bsp-5-richtigFalsch',
        'bsp-6-matching',
      ],
      'dativ-akkusativ-ergaenzung': [
        'bsp-1-matching',
        'bsp-2-bedeutung',
        'bsp-3-satzWahl',
        'bsp-4-matching',
        'bsp-5-matching',
        'bsp-6-matching',
      ],
    };
    for (final MapEntry(:key, :value) in vorher.entries) {
      expect([
        for (final u in BeispielUebungen.fest(lektionen[key]!)) u.id,
      ], value, reason: key);
    }
  });

  for (final sprache in const ['fa', 'en']) {
    testWidgets('Deck ⇒ Lektion ⇒ nächster Teil, nirgends Übungen ($sprache)',
        (tester) async {
      tester.view.physicalSize = const Size(390, 9000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final router = GoRouter(
        initialLocation: AppRoutes.grammatikAusDeck(AppRoutes.dativVerbenGrammar),
        routes: [
          for (final r in appRouter.configuration.routes)
            if (r is GoRoute &&
                (r.path == AppRoutes.dativVerben ||
                    r.path == AppRoutes.grammatik))
              r,
        ],
      );
      await tester.pumpWidget(ProviderScope(
        overrides: [
          grammatikKatalogProvider.overrideWith((ref) => katalog),
          grammatikLektionenProvider.overrideWith((ref) => lektionen),
          grammatikUebungenProvider.overrideWith((ref) => uebungen),
          // Antippbare Wörter: ohne Datenbank.
          allWordsProvider.overrideWith((ref) => Stream.value(const [])),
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
      final uebungsKnopf = find.byIcon(Icons.edit_note_rounded);
      for (final n in const ['A2', 'B1', 'B2', 'C1']) {
        await tester.tap(find.byKey(ValueKey('kapitel_niveau_$n')));
        await tester.pumpAndSettle();
      }
      final hier = katalog.byDeck('dativ_akkusativ_verben');
      for (final e in hier) {
        expect(find.byKey(ValueKey('lektion_${e.slug}')), findsOneWidget);
      }
      expect(find.byIcon(Icons.fitness_center_rounded), findsNothing);

      await tester
          .tap(find.byKey(const ValueKey('lektion_dativ-erste-verben')));
      await tester.pumpAndSettle();
      expect(find.byType(GrammatikLektionScreen), findsOneWidget);
      expect(uebungsKnopf, findsNothing);
      await tester.tap(find.byKey(const ValueKey('teil_dativergaenzung')));
      await tester.pumpAndSettle();
      expect(find.text('Die Dativergänzung'), findsWidgets);
      expect(uebungsKnopf, findsNothing);
      expect(find.byKey(const ValueKey('teil_dativverben-mit-praefix')),
          findsOneWidget);

      // Aus dem Bereich Grammatik: Übungen am Ende der Lektion.
      router.go(AppRoutes.grammatikLektion('dativergaenzung'));
      await tester.pumpAndSettle();
      expect(uebungsKnopf, findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
