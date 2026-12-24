// Grammatik zum Deck 1010 Redemittel (Lukas 2026-12-23: kein Skript, Claude
// schreibt eine allgemeine Grammatik). Wächter: jeder Abschnitt des Decks
// kommt vor, übernommene Redemittel stehen wörtlich wie im Deck (sonst
// `python3 tool/redemittel_1010_grammatik.py` neu starten), der Inhalt der
// alten Seite (Satzmuster + Register) ist da; Seite in fa und en ohne Fehler.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vox/core/l10n/app_l10n.dart';
import 'package:vox/features/grammatik/models/grammar_topic.dart';
import 'package:vox/features/grammatik/screens/grammar_topic_screen.dart';
import 'package:vox/features/grammatik/widgets/spezial_lektion.dart';

void main() {
  final roh = (jsonDecode(
    File('assets/data/redemittel_1010_grammar.json').readAsStringSync(),
  ) as Map)
      .cast<String, dynamic>();
  final abschnitte = (roh['sections'] as List).cast<Map<String, dynamic>>();
  final deck = {
    for (final z in (jsonDecode(
      File('assets/data/redemittel_1010.json').readAsStringSync(),
    ) as List)
        .cast<Map<String, dynamic>>())
      z['id'] as int: z,
  };

  test('jeder Abschnitt des Decks kommt genau einmal vor', () {
    final da = [
      for (final s in abschnitte)
        ...(s['deck_abschnitte'] as List).cast<int>(),
    ];
    expect(da.toSet().length, da.length);
    expect(da.toSet(), {for (final z in deck.values) z['section_id']});
  });

  test('Redemittel aus dem Deck: Wortlaut wie im Deck', () {
    for (final s in abschnitte) {
      for (final e in (s['examples'] as List).cast<Map<String, dynamic>>()) {
        if (e['quelle'] != 'deck') continue;
        final z = deck[e['deck_id']]!;
        for (final f in const ['de', 'fa', 'en']) {
          expect(e[f], z['phrase_$f'], reason: '${e['deck_id']}');
        }
      }
    }
  });

  test('alle Satzmuster und Register des Decks mit aktueller Zahl', () {
    for (final (feld, nr) in const [('grammar_pattern', 1), ('register', 2)]) {
      final zahl = <String, int>{};
      for (final z in deck.values) {
        zahl.update(z[feld] as String, (n) => n + 1, ifAbsent: () => 1);
      }
      final text = abschnitte
          .where((s) =>
              nr == 2 ? s['section_id'] == 'register' :
              '${s['section_id']}'.startsWith('muster_'))
          .map((s) => s['explanation_en'])
          .join(' ');
      for (final e in zahl.entries) {
        expect(text, matches(RegExp('\\b${e.value}\\b')), reason: e.key);
      }
    }
  });

  test('zweisprachig, ids eindeutig, zwei Lektionen mit Quiz', () {
    final ids = [for (final s in abschnitte) s['section_id']];
    expect(ids.toSet().length, ids.length);
    for (final s in abschnitte) {
      for (final f in const ['title', 'explanation']) {
        expect('${s['${f}_fa']}', isNotEmpty, reason: '${s['section_id']}');
        expect('${s['${f}_en']}', isNotEmpty, reason: '${s['section_id']}');
      }
      expect(s['examples'] as List, isNotEmpty, reason: '${s['section_id']}');
      for (final e in (s['examples'] as List).cast<Map<String, dynamic>>()) {
        expect(e['quelle'], isIn(const ['deck', 'ergaenzt']));
        for (final f in const ['de', 'fa', 'en']) {
          expect('${e[f] ?? ''}', isNotEmpty, reason: '$e');
        }
      }
    }
    final spezial = spezialLektionenLesen(roh);
    expect(spezial, hasLength(2));
    for (final l in spezial) {
      final quiz = (l['quiz'] as List).cast<Map<String, dynamic>>();
      expect(quiz, hasLength(6));
      for (final f in quiz) {
        final o = (f['optionen'] as List).cast<String>();
        expect(o, contains(f['antwort']));
        expect(o.toSet().length, o.length);
        expect(f['de'] as String, contains('___'));
      }
    }
    expect((roh['uebungen_thema'] as Map)['thema'], 'redemittel_1010');
  });

  for (final sprache in const ['fa', 'en']) {
    testWidgets('Seite: alle Abschnitte öffnen sich ($sprache)', (t) async {
      t.view.physicalSize = const Size(390, 250000);
      t.view.devicePixelRatio = 1.0;
      addTearDown(t.view.reset);
      final asset = grammarTopics['redemittel_1010']!.assetPath;
      await t.pumpWidget(ProviderScope(
        overrides: [
          grammarTopicProvider(asset).overrideWith((ref) async =>
              [for (final s in abschnitte) GrammarTopicSection.fromJson(s)]),
          grammarTopicUebungProvider(asset)
              .overrideWith((ref) async => const []),
          grammarTopicDeckUebungProvider(asset).overrideWith(
              (ref) async => roh['uebungen_thema'] as Map<String, dynamic>),
          grammarTopicAufbauProvider(asset).overrideWith((ref) async => roh),
          grammarTopicSpezialProvider(asset)
              .overrideWith((ref) async => spezialLektionenLesen(roh)),
        ],
        child: MaterialApp(
          locale: Locale(sprache),
          supportedLocales: AppL10n.supportedLocales,
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: const GrammarTopicScreen(topicId: 'redemittel_1010'),
        ),
      ));
      await t.pumpAndSettle();
      // Kapitel (2026-12-24): die zugeklappten zuerst öffnen.
      final kapitel = (roh['kapitel'] as List).cast<Map<String, dynamic>>();
      for (final k in [
        'spezial',
        for (final k in kapitel.skip(1)) k['id'] as String,
      ]) {
        await t.tap(find
            .descendant(
                of: find.byKey(ValueKey('kapitel_$k')),
                matching: find.byType(ListTile))
            .first);
        await t.pumpAndSettle();
      }
      expect(find.byType(SpezialLektion), findsNWidgets(2));
      for (final s in abschnitte) {
        final titel = find.text(s['title_$sprache'] as String);
        expect(titel, findsOneWidget);
        await t.tap(titel);
        await t.pumpAndSettle();
        expect(find.text(s['explanation_$sprache'] as String), findsOneWidget,
            reason: '${s['section_id']}');
      }
      expect(t.takeException(), isNull);
    });
  }
}
