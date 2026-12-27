// FILE: test/grammatik_einstufig_test.dart
// PHASE: Struktur Grammatik/Übungen, Stufe 5 «درس‌های موجود: تک‌سطحی کردن»
//        (docs/zukunft/STRUKTUR_GRAMMATIK_UEBUNGEN.md, Punkt 7ح)
//
// Wächter: jede Lektion hat genau EIN Niveau (in Katalog und Datei dasselbe)
// und mindestens 8 geschriebene Übungen. Ausnahme sind nur die Lektionen in
// [_offen] — die Liste wird mit jeder Runde kürzer, nie länger, und eine
// fertige Lektion darf nicht darin bleiben.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vox/features/grammatik/models/grammar_topic.dart';

/// Noch mehrstufig bzw. unter 8 Übungen (Stand 2026-12-27, Runde 1 und 2
/// fertig: A1/A2, A2/B1).
const _offen = {
  // B1/B2
  'plusquamperfekt', 'vorgangspassiv', 'zustandspassiv', 'passiv-ueberblick',
  'konjunktiv-2-gegenwart', 'wunschsaetze', 'irreale-bedingungssaetze',
  'infinitivsaetze', 'n-deklination', 'genitiv', 'partizipien-als-adjektive',
  'partikeln', 'demonstrativpronomen', 'pronomen-es',
  'praepositionen-genitiv', 'attribute', 'angaben', 'adjektive-als-nomen',
  'futur-1', 'nicht-passivfaehige-verben',
  // B2–C2
  'futur-2', 'passiversatz', 'konjunktiv-2-vergangenheit',
  'irreale-vergleichssaetze', 'nominalisierung', 'konjunktiv-1',
};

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

  test('jede fertige Lektion: ein Niveau, mindestens 8 Übungen', () {
    expect({
      for (final e in eintraege)
        if (!_offen.contains(e['slug']))
          if (fehler(e) case final f?) e['slug']: f,
    }, isEmpty);
  });

  test('die offene Liste enthält nur wirklich offene Lektionen', () {
    final slugs = {for (final e in eintraege) e['slug']};
    expect(slugs, containsAll(_offen));
    expect([
      for (final e in eintraege)
        if (_offen.contains(e['slug']) && fehler(e) == null) e['slug'],
    ], isEmpty, reason: 'fertig ⇒ aus _offen streichen');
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
