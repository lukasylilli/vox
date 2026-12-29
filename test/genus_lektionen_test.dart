// FILE: test/genus_lektionen_test.dart
// PHASE: «آرتیکل‌ها چطور تعیین می‌شوند؟» (Lukas 2026-12-26/27)
//
// Wächter der Lektionen «Genus und Plural › der, die, das»:
//   · fünf Lektionen, je ein Niveau, Inhalt und mindestens 8 Übungen;
//   · JEDER Artikel in Karten, Tabellen, Beispielen und Übungen stimmt mit
//     den Wortkarten der App überein (`genus`), damit die Lektion nie etwas
//     anderes sagt als Wortschatz.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vox/features/vokabular/data/vokab_index.dart';

const _slugs = {
  'genusbestimmung': 'A1',
  'genus-endungen': 'A1',
  'genus-gruppen': 'A1',
  'genus-ge-komposita': 'B2',
  'genus-zwei-artikel': 'B2',
};

void main() {
  final d = jsonDecode(File('assets/data/grammatik/nomen.json')
      .readAsStringSync()) as Map<String, dynamic>;
  final lektionen = {
    for (final l in (d['lessons'] as List).cast<Map<String, dynamic>>())
      if (_slugs.containsKey(l['slug'])) l['slug'] as String: l,
  };
  final uebungen = <String, List<Map<String, dynamic>>>{};
  for (final u in (d['exercises'] as List).cast<Map<String, dynamic>>()) {
    if (_slugs.containsKey(u['lessonSlug'])) {
      (uebungen[u['lessonSlug'] as String] ??= []).add(u);
    }
  }

  test('fünf Lektionen, ein Niveau, Inhalt und mindestens 8 Übungen', () {
    expect(lektionen.keys.toSet(), _slugs.keys.toSet());
    for (final MapEntry(key: slug, value: l) in lektionen.entries) {
      expect(l['levels'], [_slugs[slug]], reason: slug);
      expect((l['explanationBlocks'] as List).length, greaterThanOrEqualTo(3),
          reason: slug);
      expect(l['tables'], isNotEmpty, reason: slug);
      expect((l['examples'] as List).length, greaterThanOrEqualTo(6),
          reason: slug);
      expect(uebungen[slug]!.length, greaterThanOrEqualTo(8), reason: slug);
    }
  });

  test('jeder Artikel stimmt mit der Wortkarte überein', () {
    final liste = File(vokabIndexStueckeDatei).readAsStringSync();
    final genus = <String, Set<String>>{};
    for (final k in vokabIndexLesen({
      vokabIndexStueckeDatei: liste,
      for (final p in vokabIndexStueckeLesen(liste))
        p: File(p).readAsStringSync(),
    })) {
      if (k['wortart'] != 'nomen') continue;
      final g = '${(k['details'] as Map?)?['genus'] ?? ''}';
      if (g.isEmpty) continue;
      final wort = '${k['wort']}'
          .replaceFirst(RegExp(r'^(der|die|das)(/(der|die|das))* '), '');
      (genus[wort] ??= {}).addAll(
          RegExp(r'\b(der|die|das)\b').allMatches(g).map((m) => m[0]!));
    }
    expect(genus.length, greaterThan(5000));

    final falsch = <String>{};
    final gefunden = <String>{};
    void pruefe(String artikel, String wort, String wo) {
      final g = genus[wort];
      if (g == null || g.isEmpty) return; // keine Wortkarte
      gefunden.add(wort);
      if (!g.contains(artikel)) falsch.add('$wo: $artikel $wort (Karte: $g)');
    }

    final paar = RegExp(r'^(der|die|das) ([A-ZÄÖÜ][\wäöüßÄÖÜ-]*)$');
    void texte(Object? x, String wo) {
      switch (x) {
        case final Map m:
          for (final v in m.values) {
            texte(v, wo);
          }
        case final List l:
          for (final v in l) {
            texte(v, wo);
          }
        case final String s:
          for (final teil in s.split(RegExp('[,،] '))) {
            if (paar.firstMatch(teil.trim()) case final m?) {
              pruefe(m[1]!, m[2]!, wo);
            }
          }
      }
    }

    for (final MapEntry(key: slug, value: l) in lektionen.entries) {
      texte(l['explanationBlocks'], slug);
      texte(l['tables'], slug);
      texte(l['examples'], slug);
      for (final u in uebungen[slug]!) {
        texte(u['erklaerung'], slug);
        final p = u['payload'] as Map;
        for (final x in (p['pairs'] as List?) ?? const []) {
          final m = x as Map;
          if (const {'der', 'die', 'das'}.contains(m['right'])) {
            pruefe('${m['right']}', '${m['left']}', '${u['id']}');
          }
        }
        // «___ Kind schläft» ⇒ Artikel + Nomen.
        if (p['type'] == 'fillBlank') {
          final m = RegExp(r'___ ([A-ZÄÖÜ][\wäöüßÄÖÜ-]*)')
              .firstMatch('${p['sentenceWithBlank']}');
          if (m != null) {
            pruefe('${p['correctAnswer']}'.toLowerCase(), m[1]!, '${u['id']}');
          }
        }
      }
    }
    expect(falsch, isEmpty);
    expect(gefunden.length, greaterThan(70));
  });
}
