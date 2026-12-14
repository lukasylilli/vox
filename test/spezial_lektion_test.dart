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
}
