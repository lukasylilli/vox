// FILE: test/vox_buecher_test.dart
// PHASE: فاز F.4 (Lukas, 2026-10-14): Bücher sind nur fertige VOX-Bücher aus
//        assets/buecher/buecher.json. Dieser Test schützt die Datei: Format,
//        feste ids, und JEDE Karten-id muss es in assets/vocab/ geben.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vox/features/dativ_verben/models/dativ_verb.dart';
import 'package:vox/features/praepositionen/models/praep_cluster.dart';
import 'package:vox/features/verb_praep/models/verb_praep.dart';
import 'package:vox/features/wortschatz/data/vox_buecher.dart';

void main() {
  test('die echte buecher.json ist gültig, jede Karten-id existiert', () {
    final buecher = voxBuecherLesen(File(voxBuecherAsset).readAsStringSync());
    expect(buecher, isNotEmpty);
    final vorhanden = {
      for (final f in Directory('assets/vocab')
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.json')))
        f.uri.pathSegments.last.replaceAll('.json', ''),
    };
    for (final b in buecher) {
      for (final k in b.karten) {
        expect(vorhanden.contains(k), isTrue,
            reason: 'Buch «${b.id}»: Karte «$k» gibt es nicht');
      }
      expect(b.karten.toSet().length, b.karten.length,
          reason: 'Buch «${b.id}»: Karte doppelt');
    }
  });

  test('alt_buch zeigt nur auf mitgelieferte Decks (DataSeedService)', () {
    final seed =
        File('lib/core/services/data_seed_service.dart').readAsStringSync();
    for (final b in voxBuecherLesen(File(voxBuecherAsset).readAsStringSync())) {
      if (b.altBuch == null) continue;
      expect(seed.contains("_ensureBook('${b.altBuch}')"), isTrue,
          reason: 'Buch «${b.id}»: Deck «${b.altBuch}» unbekannt');
    }
  });

  test('Fehler werden laut (nie still in die App)', () {
    expect(() => voxBuecherLesen('{}'), throwsFormatException);
    expect(
        () => voxBuecherLesen(
            '{"buecher":[{"id":"a","name":"A"},{"id":"a","name":"B"}]}'),
        throwsFormatException);
    expect(() => voxBuecherLesen('{"buecher":[{"id":"A b","name":"x"}]}'),
        throwsFormatException);
    expect(() => voxBuecherLesen('{"buecher":[{"id":"a","name":" "}]}'),
        throwsFormatException);
    expect(
        () => voxBuecherLesen(
            '{"buecher":[{"id":"a","name":"A","karten":[1]}]}'),
        throwsFormatException);
    final ok = voxBuecherLesen(
        '{"buecher":[{"id":"a1_starten_wir","name":"A1 Starten wir","alt_buch":null,"karten":["verb_gehen"]}]}');
    expect(ok.single.karten, ['verb_gehen']);
  });

  // Prinzip 8 (Lukas 2026-12-06): jedes Auswendiglernen-Deck ist ein Buch im
  // Filter und ein Deck im Leitner — aus den Wortkarten, nicht aus `Words`.
  group('Auswendiglernen-Decks als Bücher', () {
    final buecher = {
      for (final b in voxBuecherLesen(File(voxBuecherAsset).readAsStringSync()))
        b.id: b
    };
    test('«Verben mit Präpositionen» = die Präpositionskarten dieses Decks', () {
      final b = buecher['verben_mit_praepositionen']!;
      expect(b.altBuch, isNull, reason: 'alt_buch zeigte auf Deck ①');
      final daten = jsonDecode(
          File('assets/data/verb_praep_data.json').readAsStringSync()) as List;
      final fehlt = [
        for (final j in daten.cast<Map<String, dynamic>>())
          for (final id in VerbPraep.fromJson(j).praepKartenIds)
            if (!b.karten.contains(id)) id,
      ];
      expect(fehlt, isEmpty);
    });

    test('«Nomen · Verb · Adjektiv + Präposition» = alle Präpositionskarten', () {
      final b = buecher['nomen_verb_adjektiv_praeposition']!;
      final daten = jsonDecode(
          File('assets/data/praepositionen_data.json').readAsStringSync()) as List;
      final fehlt = [
        for (final c in daten.cast<Map<String, dynamic>>())
          for (final m in PraepCluster.fromJson(c).members)
            if (!b.karten.contains(m.praepKartenId)) m.praepKartenId,
      ];
      expect(fehlt, isEmpty);
    });

    // Wortschatz 4د (Lukas 2026-12-07): Deck ③ = Satzkarten + Verbkarten.
    test('«Dativ und Akkusativ Verben» = Wortkarte + Satzkarten jeder Zeile', () {
      final b = buecher['dativ_akkusativ_verben']!;
      expect(b.altBuch, isNull);
      final daten = jsonDecode(File('assets/data/dativ_akkusativ_data.json')
          .readAsStringSync()) as List;
      final fehlt = [
        for (final z in daten.cast<Map<String, dynamic>>())
          if (DativVerb.fromJson(z).karte case final k?)
            if (!b.karten.contains(k)) k,
      ];
      expect(fehlt, isEmpty);
      final satz = [
        for (final f in Directory('assets/vocab/zusammenfassung')
            .listSync()
            .whereType<File>()
            .where((f) => f.path.contains('_dativ_akkusativ_')))
          f.uri.pathSegments.last.replaceAll('.json', ''),
      ];
      expect(satz.where((id) => !b.karten.contains(id)), isEmpty);
    });
  });
}
