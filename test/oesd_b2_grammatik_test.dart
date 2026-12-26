// Grammatik/Prüfungstraining ÖSD B2 (Lukas 2026-12-22): sein PDF-Skript,
// geordnet, korrigiert und ergänzt — aber NICHTS gelöscht. Wächter: jede
// deutsche Zeile des Wortlauts (docs/quellen/OESD_B2_SKRIPT.md) steht in
// assets/data/redemittel_oesd_b2_grammar.json (als `de`, `original` oder
// Überschrift `skript_titel`) und alles daraus in den Lektionen.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vox/features/grammatik/widgets/spezial_lektion.dart';

String _norm(String s) =>
    s.replaceAll(RegExp(r'[\s./…:,"“”„?!-]+'), '').toLowerCase();

void main() {
  final roh = (jsonDecode(
    File('assets/data/redemittel_oesd_b2_grammar.json').readAsStringSync(),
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
      for (final z in File('docs/quellen/OESD_B2_SKRIPT.md').readAsLinesSync())
        if (z.startsWith('| ') && !z.startsWith('| Deutsch |'))
          z.split('|')[1].trim(),
    ];
    expect(zeilen.length, greaterThan(150));
    expect([for (final z in zeilen) if (!da.contains(_norm(z))) z], isEmpty);
  });

  test('Lukas\' Tipps und Checkliste vollständig', () {
    String fa(String id) => abschnitte
        .firstWhere((s) => s['section_id'] == id)['explanation_fa'] as String;
    for (final n in const ['۱', '۲', '۳', '۴', '۵', '۶', '۷']) {
      expect(fa('tipps_lukas'), contains('\n$n. '));
    }
    for (final n in const ['۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹']) {
      expect(fa('bin_ich_bereit'), contains('☐ $n. '));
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
    expect((roh['uebungen_thema'] as Map)['thema'], 'redemittel_oesd_b2');
  });

  // Seit 2026-12-26 steht jedes Kapitel als Lektion im Bereich Grammatik
  // (docs/zukunft/STRUKTUR_GRAMMATIK_UEBUNGEN.md); die Rohdatei wird nirgends
  // mehr gezeigt. Jedes Redemittel, jedes Muster und jede Quizfrage ist dort.
  test('jedes Kapitel des Skripts steht vollständig in den Lektionen', () {
    final d = jsonDecode(
        File('assets/data/grammatik/redemittel-oesd-b2.json')
            .readAsStringSync()) as Map;
    final lektionen = (d['lessons'] as List).cast<Map<String, dynamic>>();
    final beispiele = {
      for (final l in lektionen)
        for (final e in (l['examples'] as List).cast<Map<String, dynamic>>())
          (e['german'], e['meaningFA'], e['meaningEN']),
    };
    final fragen = {
      for (final u in (d['exercises'] as List).cast<Map<String, dynamic>>())
        if (u['type'] == 'multipleChoice')
          (
            u['promptDE'],
            ((u['payload'] as Map)['options'] as List)[
                (u['payload'] as Map)['correctIndex'] as int],
          ),
    };
    final spezial = spezialLektionenLesen(roh);
    expect(lektionen, hasLength(abschnitte.length + spezial.length));
    for (final s in [...abschnitte, ...spezial]) {
      for (final e in (s['examples'] as List).cast<Map<String, dynamic>>()) {
        expect(beispiele, contains((e['de'], e['fa'], e['en'])),
            reason: '${s['section_id']}');
      }
      for (final f
          in ((s['quiz'] as List?) ?? const []).cast<Map<String, dynamic>>()) {
        expect(fragen, contains((f['de'], f['antwort'])));
      }
    }
  });
}
