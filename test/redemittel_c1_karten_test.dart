// Deck ÖSD C1 Redemittel (Lukas 2026-12-23, UEBUNGEN «۴ت») — jede der 112
// Deck-Zeilen IST eine Karte mit ihrem Wortlaut; dieselbe Wendung wie in
// ÖSD B2 hat nur EINE Karte (steht in beiden Büchern); offene Redemittel
// haben dazu eine Satzkarte.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vox/features/vokabular/data/vokab_schema.dart';
import 'package:vox/features/wortschatz/data/vox_buecher.dart';

Map<String, dynamic> _karte(String id) => (jsonDecode(File(
            'assets/vocab/${id.substring(0, id.indexOf('_'))}/$id.json')
        .readAsStringSync()) as Map)
    .cast<String, dynamic>();

String _text(Object? s) => '$s'.replaceAll(RegExp(r'[\s,.]+'), ' ').trim();

void main() {
  final buecher = {
    for (final b in voxBuecherLesen(File(voxBuecherAsset).readAsStringSync()))
      b.id: b.karten,
  };
  final buch = buecher['redemittel_oesd_c1']!;
  final b2 = buecher['redemittel_oesd_b2']!.toSet();
  final deck = (jsonDecode(File('assets/data/redemittel_oesd_c1.json')
          .readAsStringSync()) as List)
      .cast<Map<String, dynamic>>();
  final karten = {for (final id in buch) id: _karte(id)};

  test('jede Zeile hat ihre Karte im Buch, mit dem Wortlaut des Decks', () {
    expect(deck.length, 112);
    expect(buch.toSet().length, buch.length, reason: 'keine Karte doppelt');
    for (final d in deck) {
      final k = karten[d['karte']];
      expect(k, isNotNull, reason: '${d['id']}');
      expect(_text(k!['wort']), _text(d['phrase_de']));
      // «Ich ersuche Sie» steht zweimal im Deck (Einleitung und Schluss).
      if (b2.contains(d['karte']) || d['id'] == 21) continue;
      expect(k['wort'], d['phrase_de']);
      expect((k['uebersetzung'] as Map)['fa'], [d['phrase_fa']]);
      expect((k['uebersetzung'] as Map)['en'], [d['phrase_en']]);
      expect(k['niveau'], 'C1');
    }
    expect({
      for (final id in buch) if (id.startsWith('ausdruck_')) id,
    }, {for (final d in deck) d['karte']});
  });

  test('dieselbe Wendung wie in ÖSD B2: eine Karte in beiden Büchern', () {
    final b2Texte = {
      for (final id in b2)
        if (id.startsWith('ausdruck_')) _text(_karte(id)['wort']): id,
    };
    var gemeinsam = 0;
    for (final d in deck) {
      final id = b2Texte[_text(d['phrase_de'])];
      if (id == null) continue;
      gemeinsam++;
      expect(d['karte'], id);
    }
    expect(gemeinsam, 6);
  });

  test('offene Redemittel haben eine Satzkarte, vollständige keine', () {
    final mitSatz = {
      for (final k in karten.values)
        if (k['wortart'] == 'zusammenfassung')
          ((k['details'] as Map)['karten'] as List).single,
    };
    for (final MapEntry(key: id, value: k) in karten.entries) {
      if (k['wortart'] != 'ausdruck') continue;
      final danach = '${(k['details'] as Map)['struktur_danach']}';
      if (danach.startsWith('nichts')) {
        expect(mitSatz, isNot(contains(id)));
      } else if (RegExp(r'^(dass|weil|ob|konjugiertes|Infinitiv)')
          .hasMatch(danach)) {
        expect(mitSatz, contains(id));
      }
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
