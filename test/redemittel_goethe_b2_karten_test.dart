// Deck Goethe B2 Redemittel (Lukas 2026-12-24, UEBUNGEN «۴خ») — jede der 61
// Deck-Zeilen hat ihre Karte; dieselbe Wendung wie in ÖSD B2/C1 oder 1010 hat nur EINE Karte; der Beispielsatz des Decks steht auf der Karte;
// jede Wendung mit Fortsetzung oder Lücke hat eine Satzkarte.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vox/features/vokabular/data/vokab_schema.dart';
import 'package:vox/features/wortschatz/data/vox_buecher.dart';

Map<String, dynamic> _karte(String id) => (jsonDecode(File(
            'assets/vocab/${id.substring(0, id.indexOf('_'))}/$id.json')
        .readAsStringSync()) as Map)
    .cast<String, dynamic>();

void main() {
  final buch = voxBuecherLesen(File(voxBuecherAsset).readAsStringSync())
      .firstWhere((b) => b.id == 'redemittel_goethe_b2')
      .karten;
  final deck = (jsonDecode(
              File('assets/data/redemittel_goethe_b2.json').readAsStringSync())
          as List)
      .cast<Map<String, dynamic>>();
  final karten = {for (final id in buch) id: _karte(id)};

  test('jede Zeile hat ihre Karte im Buch, das Buch nichts darüber hinaus', () {
    expect(deck.length, 61);
    expect(buch.toSet().length, buch.length, reason: 'keine Karte doppelt');
    expect({
      for (final id in buch) if (id.startsWith('ausdruck_')) id,
    }, {for (final d in deck) d['karte']});
    for (final id in buch) {
      expect(id.startsWith('ausdruck_') || id.startsWith('zusammenfassung_'),
          isTrue, reason: id);
    }
  });

  test('der Beispielsatz jeder Zeile steht auf ihrer Karte', () {
    for (final d in deck) {
      final k = karten[d['karte']]!;
      final saetze = {
        for (final feld in const ['beispiele', 'weitere_beispiele'])
          for (final b in (k[feld] ?? const []) as List) (b as Map)['satz'],
      };
      expect(saetze, contains(d['example_de']), reason: '${d['id']}');
    }
  });

  test('offene Redemittel haben eine Satzkarte, vollständige keine', () {
    final zeilen = <String, Set<String>>{};
    for (final d in deck) {
      (zeilen[d['karte'] as String] ??= {}).add(d['example_de'] as String);
    }
    final mitSatz = <String>{};
    for (final k in karten.values) {
      if (k['wortart'] != 'zusammenfassung') continue;
      final d = k['details'] as Map;
      final id = (d['karten'] as List).single as String;
      mitSatz.add(id);
      if (d['deck'] == 'redemittel_goethe_b2') {
        expect(zeilen[id], contains(d['satz']), reason: '${k['id']}');
      }
    }
    for (final MapEntry(key: id, value: k) in karten.entries) {
      if (k['wortart'] != 'ausdruck') continue;
      final danach = '${(k['details'] as Map)['struktur_danach']}';
      expect(mitSatz.contains(id), !danach.startsWith('nichts'), reason: id);
    }
  });

  test('Karten gültig ohne Warnung, Links führen auf echte Karten', () {
    for (final k in karten.values) {
      final p = vokabPruefeKarte(k);
      expect([...p.fehler, ...p.warnungen], isEmpty, reason: '${k['id']}');
      for (final t in ((k['details'] as Map)['bestandteile'] ?? []) as List) {
        final id = (t as Map)['id_ref'] as String;
        expect(_karte(id)['id'], id, reason: '${k['id']}');
      }
    }
  });
}
