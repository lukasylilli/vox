// Grammatik/Prüfungstraining Goethe B2 (Lukas 2026-12-24): sein PDF-Skript,
// geordnet, korrigiert und ergänzt — aber NICHTS gelöscht. Wächter: jede
// deutsche Zeile des Wortlauts (docs/quellen/GOETHE_B2_SKRIPT.md) steht in
// assets/data/redemittel_goethe_b2_grammar.json (als `de`, `original` oder
// Überschrift `skript_titel`); Seite in fa und en ohne Fehler.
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

String _norm(String s) =>
    s.replaceAll(RegExp(r'[\s→./…:,"“”„?!-]+'), '').toLowerCase();

void main() {
  final roh = (jsonDecode(
    File('assets/data/redemittel_goethe_b2_grammar.json').readAsStringSync(),
  ) as Map)
      .cast<String, dynamic>();
  final abschnitte = (roh['sections'] as List).cast<Map<String, dynamic>>();

  test('nichts aus dem Skript fehlt', () {
    final da = <String>{};
    for (final s in abschnitte) {
      da.addAll((s['skript_titel'] as List).cast<String>().map(_norm));
      for (final e in (s['examples'] as List).cast<Map<String, dynamic>>()) {
        if (e['quelle'] != 'skript') continue;
        da.add(_norm(e['de'] as String));
        da.addAll(((e['original'] as List?) ?? const [])
            .cast<String>()
            .map(_norm));
      }
    }
    final zeilen = [
      for (final z in File('docs/quellen/GOETHE_B2_SKRIPT.md').readAsLinesSync())
        if (z.startsWith('| ') && !z.startsWith('| Deutsch |'))
          z.split('|')[1].trim(),
    ];
    expect(zeilen.length, 161);
    expect([for (final z in zeilen) if (!da.contains(_norm(z))) z], isEmpty);
  });

  test('Mustertexte: Wortzahl wie in der Prüfung (goethe.de)', () {
    for (final (id, woerter) in const [
      ('schreiben_1_muster', 150),
      ('schreiben_2_muster', 100),
    ]) {
      final s = abschnitte.firstWhere((s) => s['section_id'] == id);
      final de = ((s['examples'] as List).first as Map)['de'] as String;
      expect(de.split(RegExp(r'\s+')).length, greaterThanOrEqualTo(woerter),
          reason: id);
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
      for (final e in (s['examples'] as List).cast<Map<String, dynamic>>()) {
        expect(e['quelle'], isIn(const ['skript', 'ergaenzt']));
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
    expect((roh['uebungen_thema'] as Map)['thema'], 'redemittel_goethe_b2');
  });

  for (final sprache in const ['fa', 'en']) {
    testWidgets('Seite: alle Abschnitte öffnen sich ($sprache)', (t) async {
      t.view.physicalSize = const Size(390, 120000);
      t.view.devicePixelRatio = 1.0;
      addTearDown(t.view.reset);
      final asset = grammarTopics['redemittel_goethe_b2']!.assetPath;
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
          home: const GrammarTopicScreen(topicId: 'redemittel_goethe_b2'),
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
