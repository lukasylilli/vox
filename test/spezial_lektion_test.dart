// «آموزش ویژه» (Lukas 2026-12-14): SpezialLektion zeigt die Lektion aus den
// echten Daten; das Mini-Quiz wertet aus und zählt am Ende. (Modalverben:
// seit 2026-12-26 eigene Lektionen, deck_grammatik_lektionen_test.dart.)
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vox/core/l10n/app_l10n.dart';
import 'package:vox/features/grammatik/widgets/spezial_lektion.dart';

void main() {
  final konn = spezialLektionenLesen(jsonDecode(
    File('assets/data/redemittel_1010_grammar.json').readAsStringSync(),
  ) as Map<String, dynamic>);

  test('1010 Redemittel: zwei Lektionen, jede Quizantwort unter den Optionen', () {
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
    testWidgets('1010 Redemittel: Lektionen + Quiz ($sprache)', (t) async {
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
}
