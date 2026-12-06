// Wortschatz Schritt 4 / R-2.2 Entscheidung 2 (Lukas 2026-09-22, bestätigt
// 2026-12-06): hat ein Deck-Wort eine Wortkarte, stehen die Deck-Sätze
// dieses Wortes WÖRTLICH in seiner Karte (in «beispiele», bei «rektion» /
// «mit_praeposition» oder in «weitere_beispiele», Prompt-Regel 24).
// Mehrere Bedeutungen (Regel 19): irgendeine Karte der Familie genügt.
// Deck ohne Karte ⇒ (noch) nichts zu prüfen.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vox/features/praepositionen/models/praep_cluster.dart';

/// Texte aller Karten der Familie zur Grund-id (null = keine Karte).
String? _familienText(String grundId) {
  final wortart = grundId.substring(0, grundId.indexOf('_'));
  final ordner = Directory('assets/vocab/$wortart');
  final grund = File('${ordner.path}/$grundId.json');
  if (!grund.existsSync()) return null;
  final muster = RegExp('^${RegExp.escape(grundId)}(_[0-9]+)?\\.json\$');
  return [
    for (final f in ordner.listSync().whereType<File>())
      if (muster.hasMatch(f.uri.pathSegments.last)) f.readAsStringSync()
  ].join('\n');
}

void main() {
  test('Deck «Nomen · Verb · Adjektiv + Präposition»: Sätze in der Karte', () {
    final daten = jsonDecode(
        File('assets/data/praepositionen_data.json').readAsStringSync()) as List;
    final fehlt = <String>[];
    var geprueft = 0;
    for (final c in daten.cast<Map<String, dynamic>>()) {
      final cluster = PraepCluster.fromJson(c);
      for (final m in cluster.members) {
        final text = _familienText(m.vokabKartenId);
        if (text == null) continue;
        for (final e in cluster.examples) {
          if (e.memberLemma != m.lemma ||
              e.memberPreposition != m.preposition) {
            continue;
          }
          geprueft++;
          // Im JSON sind Anführungszeichen escaped — so vergleichen.
          final satz = jsonEncode(e.de);
          if (!text.contains(satz.substring(1, satz.length - 1))) {
            fehlt.add('${m.vokabKartenId}: ${e.de}');
          }
        }
      }
    }
    expect(geprueft, greaterThan(200));
    expect(fehlt, isEmpty, reason: 'Deck-Sätze fehlen in der Karte:\n${fehlt.join('\n')}');
  });
}
