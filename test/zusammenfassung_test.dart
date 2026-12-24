// Zusammenfassungskarte (Lukas 2026-12-06): je Deck und Wort eine Karte —
// vorne eine Wendung (fa + en), hinten die Formen und Präpositionen. Jede
// Präpositionskarte des Decks gehört zu genau einer Zusammenfassung; jede
// Form und jede Karte existiert; die Bücher enthalten sie.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vox/features/vokabular/data/vokab_schema.dart';
import 'package:vox/features/wortschatz/data/vox_buecher.dart';

void main() {
  final zs = [
    for (final f in Directory('assets/vocab/zusammenfassung')
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.json')))
      (jsonDecode(f.readAsStringSync()) as Map).cast<String, dynamic>(),
  ];
  bool gibt(String id) => File(
          'assets/vocab/${id.substring(0, id.indexOf('_'))}/$id.json')
      .existsSync();

  test('jede Zusammenfassung ist gültig und zeigt auf echte Karten', () {
    expect(zs.length, greaterThan(200));
    for (final z in zs) {
      final p = vokabPruefeKarte(z);
      expect(p.fehler, isEmpty, reason: '${z['id']}');
      final d = z['details'] as Map;
      // Satzkarten (Deck ③) haben keine Formen — nur karten.
      for (final id in [...?d['formen'] as List?, ...d['karten'] as List]) {
        expect(gibt(id as String), isTrue, reason: '${z['id']} → $id');
      }
    }
  });

  test('jede Präpositionskarte eines Decks in genau einer Zusammenfassung', () {
    final zaehler = <String, int>{};
    for (final z in zs) {
      final d = z['details'] as Map;
      if (d['satz'] != null) continue; // Deck ③: mehrere Satzkarten je Verb
      for (final k in d['karten'] as List) {
        final key = '${d['deck']}|$k';
        zaehler[key] = (zaehler[key] ?? 0) + 1;
      }
    }
    expect(zaehler.entries.where((e) => e.value != 1), isEmpty);
  });

  test('die Bücher der Decks enthalten ihre Zusammenfassungen', () {
    final buecher = {
      for (final b in voxBuecherLesen(File(voxBuecherAsset).readAsStringSync()))
        b.id: b.karten.toSet()
    };
    const buch = {
      'praepositionen': 'nomen_verb_adjektiv_praeposition',
      'verb_praep': 'verben_mit_praepositionen',
      'dativ_akkusativ': 'dativ_akkusativ_verben',
      'reflexiv': 'reflexivverben',
      'trennbar': 'trennbare_untrennbare_verben',
      'unregelm_verben': 'unregelmaessige_verben',
      'modalverben': 'modalverben',
      'positionsverben': 'positionsverben',
      'konnektoren': 'konnektoren',
      'nvv': 'nomen_verb_verbindungen',
      'redemittel_oesd_b2': 'redemittel_oesd_b2',
      'redemittel_oesd_c1': 'redemittel_oesd_c1',
      'redemittel_1010': 'redemittel_1010',
      'redemittel_goethe_b2': 'redemittel_goethe_b2',
    };
    for (final z in zs) {
      final deck = (z['details'] as Map)['deck'];
      expect(buecher[buch[deck]]!.contains(z['id']), isTrue,
          reason: '${z['id']} fehlt im Buch');
    }
  });
}
