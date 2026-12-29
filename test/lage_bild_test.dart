// FILE: test/lage_bild_test.dart
// PURPOSE: Wächter der kleinen Zeichnungen (docs/zukunft/BILDER.md): jeder
//          Code in den Daten hat ein Bild, jedes Bild wird benutzt, und es
//          passt zum Satz — Präposition und Kasus (Wo? Dativ, Wohin?
//          Akkusativ). Ein falsches Bild ist schlimmer als keins.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vox/features/grammatik/models/grammatik_lektion.dart';
import 'package:vox/features/grammatik/widgets/lage_bild.dart';

const _form = {
  'in': {'in', 'im', 'ins'},
  'an': {'an', 'am', 'ans'},
  'auf': {'auf'},
  'ueber': {'über'},
  'unter': {'unter'},
  'vor': {'vor'},
  'hinter': {'hinter'},
  'neben': {'neben'},
  'zwischen': {'zwischen'},
};

void main() {
  final mitBild = <(String, GrammatikTeil)>[
    for (final f in Directory('assets/data/grammatik').listSync())
      if (f.path.endsWith('.json'))
        for (final l in (jsonDecode(File(f.path).readAsStringSync())
            as Map)['lessons'] as List)
          for (final b in GrammatikLektion.fromJson(l as Map<String, dynamic>)
              .explanationBlocks)
            for (final t in b.teile)
              if (t.bild.isNotEmpty) (l['slug'] as String, t),
  ];

  test('jeder Code hat ein Bild, jedes Bild wird benutzt', () {
    expect({for (final (_, t) in mitBild) t.bild}, LageBild.codes.toSet());
    expect(LageBild.gibtEs('wo_nirgends'), isFalse);
  });

  test('wo_… und wohin_…: Präposition und Kasus stimmen mit dem Satz', () {
    for (final (slug, t) in mitBild) {
      final m = RegExp(r'^(wo|wohin)_(\w+)$').firstMatch(t.bild);
      if (m == null) continue;
      final w = t.de.toLowerCase().split(RegExp(r'[^a-zäöüß]+'));
      final ort = '$slug: ${t.de} (${t.bild})';
      final i = w.indexWhere(_form[m[2]]!.contains);
      expect(i, isNonNegative, reason: ort);
      // Kurzform oder das Wort danach zeigt den Kasus.
      final kasus = const {'im', 'am'}.contains(w[i])
          ? 'dem'
          : const {'ins', 'ans'}.contains(w[i])
              ? 'das'
              : w[i + 1];
      expect(
        m[1] == 'wo'
            ? const {'dem', 'der', 'den'}
            : const {'den', 'die', 'das'},
        contains(kasus),
        reason: ort,
      );
    }
  });

  testWidgets('unbekannter Code zeichnet nichts, alle anderen etwas',
      (tester) async {
    for (final c in [...LageBild.codes, 'unbekannt']) {
      await tester.pumpWidget(MaterialApp(
          home: Center(child: LageBild(c, key: ValueKey(c)))));
      expect(tester.takeException(), isNull, reason: c);
      expect(
        find.descendant(
            of: find.byType(LageBild), matching: find.byType(CustomPaint)),
        c == 'unbekannt' ? findsNothing : findsOneWidget,
        reason: c,
      );
    }
  });
}
