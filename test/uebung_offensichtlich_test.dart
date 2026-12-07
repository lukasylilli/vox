// Lukas 2026-12-07: «suchen nach» ⇒ Auswahl mit «die Suche nach» ist keine
// Frage — die Antwort sieht man der Frage an. Wächter: keine Auswahlfrage
// darf eine richtige Antwort haben, die als EINZIGE Option denselben
// Wortstamm wie die Frage trägt. Geprüft an allen Karten der VOX-Bücher.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:vox/features/leitner/data/uebung_fragen.dart';
import 'package:vox/features/wortschatz/data/vox_buecher.dart';

Set<String> _staemme(String text) => {
      for (final w in text.toLowerCase().split(RegExp(r'[^\p{L}]+', unicode: true)))
        if (w.length >= 4) w.substring(0, 4),
    };

/// Steht die Antwort wörtlich in der Frage? (Lukas 2026-12-07:
/// «aufhören mit — Worauf/Worüber/Womit», «Die Arbeit an ⇒ Verb».)
bool antwortInFrage(UebungFrage f) {
  final a = f.antwort.trim();
  // kurze Funktionswörter (der, die, an …) stehen oft zufällig woanders im
  // Satz — die Präposition prüft der Test unten eigens.
  if (a.length < 4) return false;
  return RegExp('(?<![\\p{L}])${RegExp.escape(a)}(?![\\p{L}])',
          caseSensitive: false, unicode: true)
      .hasMatch(f.frage.replaceAll('___', ' '));
}

/// Ist die richtige Antwort unter den Optionen «offensichtlich»?
bool offensichtlich(UebungFrage f) {
  if (antwortInFrage(f)) return true;
  if (f.optionen.isEmpty) return false;
  final frage = _staemme(f.frage.replaceAll('___', ' '));
  bool teilt(String o) => _staemme(o).intersection(frage).isNotEmpty;
  return teilt(f.antwort) &&
      f.optionen.where((o) => o != f.antwort).every((o) => !teilt(o));
}

void main() {
  test('Regel: Antwort mit gleichem Stamm als einzige Option ⇒ offensichtlich',
      () {
    const schlecht = UebungFrage(
        wortId: 'x',
        uebung: 'u',
        frage: 'suchen nach  ⇒  Nomen ?',
        antwort: 'die Suche nach',
        optionen: ['die Suche nach', 'die Angst vor', 'der Stolz auf']);
    expect(offensichtlich(schlecht), isTrue);
    const gut = UebungFrage(
        wortId: 'x',
        uebung: 'u',
        frage: 'sich freuen ___',
        antwort: 'auf',
        optionen: ['auf', 'an', 'über', 'mit']);
    expect(offensichtlich(gut), isFalse);
    const tipp = UebungFrage(
        wortId: 'x', uebung: 'u', frage: 'Sie ___ an einem Projekt.\n\narbeitet',
        antwort: 'arbeitet');
    expect(antwortInFrage(tipp), isTrue);
  });

  test('keine offensichtliche Auswahlfrage in den Büchern', () {
    final byId = <String, Map<String, dynamic>>{};
    for (final f in Directory('assets/vocab_index')
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.json'))) {
      final d = jsonDecode(f.readAsStringSync());
      if (d is Map && d['karten'] is List) {
        for (final k in d['karten'] as List) {
          final m = (k as Map).cast<String, dynamic>();
          byId[m['id'] as String] = m;
        }
      }
    }
    expect(byId, isNotEmpty, reason: 'Wortindex fehlt (tool/vokab_index.dart)');
    final schlecht = <String>[];
    for (final b in voxBuecherLesen(File(voxBuecherAsset).readAsStringSync())) {
      final pool = [for (final id in b.karten) ?byId[id]];
      for (final id in b.karten) {
        final e = byId[id];
        if (e == null) continue;
        for (final u in uebungenNeu) {
          for (var s = 0; s < 3; s++) {
            final f = uebungFrage(u, e, byId,
                schreiben: false, zufall: Random(s), pool: pool);
            if (f != null && offensichtlich(f)) {
              schlecht.add('$u · ${f.frage} ⇒ ${f.antwort} ${f.optionen}');
            }
            // Fragen nach der Präposition / dem Fragewort: die Präposition
            // der Karte darf nicht in der Frage stehen.
            if (f != null &&
                (u == uebungPraeposition || u == uebungFragewort)) {
              final p = (e['praep_karte'] as Map?)?['praeposition'] as String?;
              if (p != null &&
                  RegExp('(?<![\\p{L}])${RegExp.escape(p)}(?![\\p{L}])',
                          caseSensitive: false, unicode: true)
                      .hasMatch(f.frage.replaceAll('___', ' '))) {
                schlecht.add('$u · Präposition «$p» in «${f.frage}»');
              }
            }
            // Präposition in Frage und Antwort gleich (Lukas 2026-12-07:
            // «die Freude über» ⇒ «sich freuen über», nie «… auf»).
            if (f != null && f.gezeigt != null) {
              final g = byId[f.gezeigt]?['praep_karte'] as Map?;
              final p = e['praep_karte'] as Map?;
              if (g?['praeposition'] != p?['praeposition']) {
                schlecht.add('$u · Präposition ${g?['praeposition']} ≠ '
                    '${p?['praeposition']} (${e['id']})');
              }
            }
          }
        }
      }
    }
    expect(schlecht.toSet().take(20), isEmpty);
  });
}
