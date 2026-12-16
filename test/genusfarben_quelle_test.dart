// FILE: test/genusfarben_quelle_test.dart
// PURPOSE: Wächter zur Artikelfarben-Entscheidung von Lukas (2026-12-16):
//          der = blau, die = rot, das = grün, Plural = orange, der/die = lila.
//          (1) Die fünf Wortfarben stehen als Zahl NUR in grammatikon_spec.dart
//              (REGELN §5.4 — eine Quelle).
//          (2) Kasus-Markierung im Beispielsatz trägt keine Farbe mehr
//              (Dativ = durchgezogen, Akkusativ = gepunktet unterstrichen).
//          (3) Die fünf Wortfarben sind paarweise verschieden und keine ist
//              die neutrale Etikett-Farbe.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vox/core/constants/vox_colors.dart';
import 'package:vox/core/grammatikon/grammatikon_spec.dart';

String _hex(Color c) =>
    c.toARGB32().toRadixString(16).padLeft(8, '0').substring(2).toUpperCase();

void main() {
  final wortfarben = <String, Color>{
    'maskulin'   : GrammatikonSpec.maskulin,
    'feminin'    : GrammatikonSpec.feminin,
    'neutral'    : GrammatikonSpec.neutral,
    'plural'     : GrammatikonSpec.plural,
    'beideGenera': GrammatikonSpec.beideGenera,
  };

  test('Wortfarben stehen als Zahl nur in grammatikon_spec.dart', () {
    final muster = wortfarben.values.map(_hex).toList();
    final treffer = <String>[];
    for (final e in Directory('lib').listSync(recursive: true)) {
      if (e is! File || !e.path.endsWith('.dart')) continue;
      final pfad = e.path.replaceAll(r'\', '/');
      if (pfad.endsWith('core/grammatikon/grammatikon_spec.dart')) continue;
      final text = e.readAsStringSync().toUpperCase();
      for (final m in muster) {
        if (text.contains(m)) treffer.add('$pfad: $m');
      }
    }
    expect(treffer, isEmpty,
        reason: 'Artikelfarbe außerhalb von GrammatikonSpec definiert:\n'
            '${treffer.join('\n')}');
  });

  test('Kasus-Markierung ohne Farbe, nur Unterstreichung', () {
    const basis = TextStyle(fontSize: 14);
    final dat = VoxColors.kasusDativStil(basis);
    final akk = VoxColors.kasusAkkusativStil(basis);
    expect(dat.color, isNull);
    expect(akk.color, isNull);
    expect(dat.backgroundColor, isNull);
    expect(akk.backgroundColor, isNull);
    expect(dat.decoration, TextDecoration.underline);
    expect(akk.decoration, TextDecoration.underline);
    expect(dat.decorationStyle, TextDecorationStyle.solid);
    expect(akk.decorationStyle, TextDecorationStyle.dotted);
  });

  test('Wortfarben paarweise verschieden und nicht die Etikett-Farbe', () {
    expect(wortfarben.values.toSet().length, wortfarben.length);
    expect(wortfarben.values, isNot(contains(VoxColors.etikett)));
    expect(wortfarben.values, isNot(contains(GrammatikonSpec.verb)));
    expect(wortfarben.values, isNot(contains(GrammatikonSpec.kontur)));
  });
}
