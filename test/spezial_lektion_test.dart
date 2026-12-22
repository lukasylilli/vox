// «آموزش ویژه» (Deck ⑦ (د), Lukas 2026-12-14): SpezialLektion zeigt die
// Lektion aus den echten Daten; das Mini-Quiz wertet aus und zählt am Ende.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vox/core/l10n/app_l10n.dart';
import 'package:vox/features/grammatik/widgets/spezial_lektion.dart';

void main() {
  final lektionen = spezialLektionenLesen(jsonDecode(
    File('assets/data/modalverben_grammar.json').readAsStringSync(),
  ) as Map<String, dynamic>);

  for (final sprache in const ['fa', 'en']) {
    testWidgets('Modalverben: zwei Lektionen + Quiz ($sprache)', (t) async {
      t.view.physicalSize = const Size(1200, 6000);
      t.view.devicePixelRatio = 1.0;
      addTearDown(t.view.reset);
      await t.pumpWidget(MaterialApp(
        locale: Locale(sprache),
        supportedLocales: AppL10n.supportedLocales,
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Scaffold(
          body: ListView(children: [
            for (final l in lektionen) SpezialLektion(l),
          ]),
        ),
      ));
      expect(t.takeException(), isNull);
      expect(lektionen, hasLength(2));
      final l = lektionen.first;
      final quiz = (l['quiz'] as List).cast<Map<String, dynamic>>();
      final id = l['section_id'];
      for (var i = 0; i < quiz.length; i++) {
        await t.tap(find.byKey(ValueKey('${id}_quiz_${i}_${quiz[i]['antwort']}')));
        await t.pump();
      }
      expect(find.byKey(ValueKey('${id}_quiz_ergebnis')), findsOneWidget);
      expect(
        find.textContaining('${quiz.length}'),
        findsWidgets,
      );
    });
  }

  // Deck ⑧ (ه), Lukas 2026-12-16: drei Positionen · aber/sondern/wenn/als/ob.
  final konn = spezialLektionenLesen(jsonDecode(
    File('assets/data/konnektoren_grammar.json').readAsStringSync(),
  ) as Map<String, dynamic>);

  test('Konnektoren: zwei Lektionen, jede Quizantwort unter den Optionen', () {
    expect(konn, hasLength(2));
    for (final l in konn) {
      final quiz = (l['quiz'] as List).cast<Map<String, dynamic>>();
      expect(quiz, isNotEmpty);
      for (final f in quiz) {
        expect((f['optionen'] as List), contains(f['antwort']));
        expect(f['de'] as String, contains('___'));
      }
    }
  });

  for (final sprache in const ['fa', 'en']) {
    testWidgets('Konnektoren: Lektionen + Quiz ($sprache)', (t) async {
      t.view.physicalSize = const Size(1200, 8000);
      t.view.devicePixelRatio = 1.0;
      addTearDown(t.view.reset);
      await t.pumpWidget(MaterialApp(
        locale: Locale(sprache),
        supportedLocales: AppL10n.supportedLocales,
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Scaffold(
          body: ListView(children: [
            for (final l in konn) SpezialLektion(l),
          ]),
        ),
      ));
      expect(t.takeException(), isNull);
      for (final l in konn) {
        final quiz = (l['quiz'] as List).cast<Map<String, dynamic>>();
        final id = l['section_id'];
        for (var i = 0; i < quiz.length; i++) {
          final knopf =
              find.byKey(ValueKey('${id}_quiz_${i}_${quiz[i]['antwort']}'));
          await t.ensureVisible(knopf);
          await t.tap(knopf);
          await t.pump();
        }
        expect(find.byKey(ValueKey('${id}_quiz_ergebnis')), findsOneWidget);
      }
    });
  }

  // Nomen-Verb-Verbindungen (Lukas 2026-12-22): stehen/stellen · falsches Verb.
  final nvvRoh = jsonDecode(
    File('assets/data/nvv_grammar.json').readAsStringSync(),
  ) as Map<String, dynamic>;

  test('NVV: zwei Lektionen mit Quiz, Abschnitte zweisprachig, Deck-Übungen', () {
    final nvv = spezialLektionenLesen(nvvRoh);
    expect(nvv, hasLength(2));
    for (final l in nvv) {
      final quiz = (l['quiz'] as List).cast<Map<String, dynamic>>();
      expect(quiz, hasLength(6));
      for (final f in quiz) {
        expect((f['optionen'] as List), contains(f['antwort']));
        expect((f['optionen'] as List).toSet().length,
            (f['optionen'] as List).length);
        expect(f['de'] as String, contains('___'));
      }
    }
    for (final s in (nvvRoh['sections'] as List).cast<Map<String, dynamic>>()) {
      for (final f in const ['title', 'explanation']) {
        expect('${s['${f}_fa']}', isNotEmpty);
        expect('${s['${f}_en']}', isNotEmpty);
      }
      expect(s['examples'], isNotEmpty);
    }
    expect((nvvRoh['uebungen_thema'] as Map)['thema'],
        'nomen_verb_verbindungen');
  });

  for (final sprache in const ['fa', 'en']) {
    testWidgets('NVV: Lektionen + Quiz ($sprache)', (t) async {
      t.view.physicalSize = const Size(1200, 9000);
      t.view.devicePixelRatio = 1.0;
      addTearDown(t.view.reset);
      final nvv = spezialLektionenLesen(nvvRoh);
      await t.pumpWidget(MaterialApp(
        locale: Locale(sprache),
        supportedLocales: AppL10n.supportedLocales,
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Scaffold(
          body: ListView(children: [for (final l in nvv) SpezialLektion(l)]),
        ),
      ));
      expect(t.takeException(), isNull);
      for (final l in nvv) {
        final quiz = (l['quiz'] as List).cast<Map<String, dynamic>>();
        for (var i = 0; i < quiz.length; i++) {
          final knopf = find.byKey(
              ValueKey('${l['section_id']}_quiz_${i}_${quiz[i]['antwort']}'));
          await t.ensureVisible(knopf);
          await t.tap(knopf);
          await t.pump();
        }
        expect(find.byKey(ValueKey('${l['section_id']}_quiz_ergebnis')),
            findsOneWidget);
      }
    });
  }
}
