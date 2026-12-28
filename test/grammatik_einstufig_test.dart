// FILE: test/grammatik_einstufig_test.dart
// PHASE: Struktur Grammatik/Übungen, Stufe 5 «درس‌های موجود: تک‌سطحی کردن»
//        (docs/zukunft/STRUKTUR_GRAMMATIK_UEBUNGEN.md, Punkt 7ح)
//
// Wächter: jede Lektion hat genau EIN Niveau (in Katalog und Datei dasselbe)
// und mindestens 8 geschriebene Übungen. Keine Ausnahmen: seit Runde 4
// (2026-12-28) sind alle Lektionen fertig; neue müssen es von Anfang an sein.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vox/features/grammatik/models/grammar_topic.dart';

void main() {
  final katalog = jsonDecode(File('assets/data/grammatik_katalog.json')
      .readAsStringSync()) as Map<String, dynamic>;
  final eintraege = (katalog['eintraege'] as List).cast<Map<String, dynamic>>();
  final niveaus = <String, List<String>>{};
  final uebungen = <String, int>{};
  for (final f in Directory('assets/data/grammatik')
      .listSync()
      .whereType<File>()
      .where((f) => f.path.endsWith('.json'))) {
    final d = jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
    for (final l in (d['lessons'] as List).cast<Map<String, dynamic>>()) {
      niveaus[l['slug'] as String] = [
        for (final n in l['levels'] as List) '$n'.toLowerCase(),
      ];
    }
    for (final u in d['exercises'] as List) {
      final s = (u as Map)['lessonSlug'] as String;
      uebungen[s] = (uebungen[s] ?? 0) + 1;
    }
  }

  String? fehler(Map<String, dynamic> e) {
    final slug = e['slug'] as String;
    if ((e['niveaus'] as List).length != 1) return 'mehrere Niveaus';
    if (niveaus[slug] == null) return 'keine Lektionsdatei';
    if (niveaus[slug]!.join() != (e['niveaus'] as List).join()) {
      return 'Katalog ${e['niveaus']}, Datei ${niveaus[slug]}';
    }
    if ((uebungen[slug] ?? 0) < 8) return '${uebungen[slug]} Übungen';
    return null;
  }

  test('jede Lektion: ein Niveau, mindestens 8 Übungen', () {
    expect({
      for (final e in eintraege)
        if (fehler(e) case final f?) e['slug']: f,
    }, isEmpty);
  });

  test('frühere Themen-Seiten führen zu einer vorhandenen Lektion', () {
    for (final MapEntry(key: thema, value: slug)
        in grammarTopicZuLektion.entries) {
      expect(grammarTopics, isNot(contains(thema)));
      final e = eintraege.singleWhere((e) => e['slug'] == slug);
      expect(e['route'], '/grammatik/lektion/$slug');
      expect(niveaus, contains(slug));
    }
  });
}
