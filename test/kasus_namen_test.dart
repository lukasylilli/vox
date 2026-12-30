// Lukas 2026-12-30: In der ganzen App heißt der Fall überall gleich —
// «Akkusativ», nie «Akk», «اکوزاتیو», «accusative» oder «Akkusativ (!)».
// Einzige Quelle der Namen: lib/core/constants/kasus_namen.dart.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vox/core/constants/kasus_namen.dart';

final _verboten = RegExp(
  r'(?<![\p{L}])(Akk|Dat)(?![\p{L}])|\+ ?(?:Gen|Nom)(?![\p{L}])|[آا]کوزاتیو|داتیو|'
  r'نومیناتیو|گنیتیو',
  unicode: true,
);
final _englisch = RegExp(
  r'\b(accusatives?|datives?|nominatives?|genitives?)\b',
  caseSensitive: false,
);

/// Felder ohne Anzeige (Schlüssel) — dort bleibt der Text, wie er ist.
const _schluessel = {
  'id', 'slug', 'relatedSlugs', 'exerciseSlugs', 'lessonSlug', 'route', //
};

void main() {
  test('gespeicherte Notizen alter Zeilen zeigen den richtigen Namen', () {
    expect(grammatikNotizText('akkusativ_only_confusable'), 'Akkusativ');
    expect(grammatikNotizText('dativ_only'), 'Dativ');
    expect(grammatikNotizText('dativ_akkusativ'), 'Dativ + Akkusativ');
    expect(grammatikNotizText('doppelakkusativ'), 'Doppelakkusativ');
    expect(grammatikNotizText('auf + akkusativ'), 'auf + Akkusativ');
    expect(grammatikNotizText('auf + Akk'), 'auf + Akkusativ');
    expect(grammatikNotizText('praeposition'), 'Präposition');
    expect(grammatikNotizText('eigene Notiz'), 'eigene Notiz');
    expect(grammatikNotizText(' '), isNull);
    expect(grammatikNotizText(null), isNull);
  });

  test('Texte der App: Kasusnamen einheitlich und ausgeschrieben', () {
    final fehler = <String>[];
    void geh(Object? x, String datei, bool uebersetzung) {
      if (x is Map) {
        for (final e in x.entries) {
          if (_schluessel.contains(e.key)) continue;
          geh(e.value, datei, uebersetzung || e.key == 'uebersetzung');
        }
      } else if (x is List) {
        for (final v in x) {
          geh(v, datei, uebersetzung);
        }
      } else if (x is String) {
        // Die englische Übersetzung eines deutschen Satzes bleibt englisch.
        if (_verboten.hasMatch(x) || (!uebersetzung && _englisch.hasMatch(x))) {
          fehler.add('$datei: $x');
        }
      }
    }

    for (final o in ['assets/data', 'assets/vocab', 'assets/vocab_uebungen']) {
      for (final f in Directory(o).listSync(recursive: true)) {
        if (f is! File || !f.path.endsWith('.json')) continue;
        geh(jsonDecode(f.readAsStringSync()), f.path, false);
      }
    }
    expect(fehler.take(20), isEmpty, reason: '${fehler.length} Stellen');
  });

  test('Quelltext: keine eigenen Kasusnamen', () {
    final fehler = <String>[];
    for (final f in Directory('lib').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      if (f.path.endsWith('kasus_namen.dart') ||
          f.path.endsWith('vokab_schema.dart')) {
        continue;
      }
      for (final (i, z) in f.readAsLinesSync().indexed) {
        if (z.trimLeft().startsWith('//')) continue;
        if (_verboten.hasMatch(z) || _englisch.hasMatch(z)) {
          fehler.add('${f.path}:${i + 1} $z');
        }
      }
    }
    expect(fehler, isEmpty);
  });
}
