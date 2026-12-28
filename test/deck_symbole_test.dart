// FILE: test/deck_symbole_test.dart
// PURPOSE: Symbole in den 14 Auswendiglernen-Decks (Lukas 2026-12-28,
//          docs/zukunft/SYMBOLE.md Stufe 3), Deck für Deck an den echten
//          Karten: jede Wortkarte hat ein erklärtes Symbol, und das Symbol
//          sagt dasselbe wie das Deck. Ein neues Deck in buecher.json ist
//          automatisch dabei.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vox/core/grammatikon/grammatikon_katalog.dart';
import 'package:vox/core/grammatikon/grammatikon_resolver.dart';
import 'package:vox/features/vokabular/data/vokab_index.dart';

final Map<String, Map<String, dynamic>> _index = {
  for (final f in Directory(vokabIndexOrdner).listSync().whereType<File>())
    if (!f.path.endsWith('stuecke.json'))
      for (final e in vokabIndexStueckLesen(f.readAsStringSync()))
        e['id'] as String: e,
};

List<Map> _daten(String datei) {
  final roh = jsonDecode(File('assets/data/$datei').readAsStringSync());
  return ((roh is List ? roh : (roh as Map).values.firstWhere((v) => v is List))
          as List)
      .cast<Map>();
}

GrammatikonDescriptor _symbol(String id) =>
    GrammatikonResolver.resolve(_index[id]!);

/// Verbkarten einer Deck-Zeile (`karte` und `karten`).
Iterable<String> _verben(Map zeile) => {
      if (zeile['karte'] is String) zeile['karte'] as String,
      ...((zeile['karten'] as List?) ?? const []).cast<String>(),
    }.where((id) => id.startsWith('verb_'));

void main() {
  final roh = jsonDecode(File('assets/buecher/buecher.json').readAsStringSync());
  final buecher =
      ((roh is List ? roh : (roh as Map)['buecher']) as List).cast<Map>();

  test('alle 14 Decks sind dabei', () {
    expect(buecher.length, greaterThanOrEqualTo(14));
  });

  for (final buch in buecher) {
    test('${buch['name']}: jede Wortkarte hat ein erklärtes Symbol', () {
      for (final id in (buch['karten'] as List).cast<String>()) {
        final e = _index[id];
        expect(e, isNotNull, reason: id);
        final d = GrammatikonResolver.resolve(e!);
        // Ausdrücke und Satzkarten: mehrere Wörter ⇒ kein Symbol.
        if (e['wortart'] == 'ausdruck' || e['wortart'] == 'zusammenfassung') {
          expect(d.shape, GrammatikonDescriptor.keinSymbol, reason: id);
        } else {
          expect(grammatikonEintragFuer(d), isNotNull, reason: id);
        }
      }
    });
  }

  test('Verb + Präposition hat dasselbe Symbol wie das Verb allein', () {
    final allein = <String, Set<GrammatikonDescriptor>>{};
    String verb(Map e) =>
        (e['wort'] as String).replaceFirst(RegExp('^sich '), '').split(' ').first;
    final verben = _index.values
        .where((e) => e['wortart'] == 'verb' && e['uebersicht'] != true);
    for (final e in verben) {
      if (e['praep_karte'] == null) {
        (allein[verb(e)] ??= {}).add(GrammatikonResolver.resolve(e));
      }
    }
    final anders = [
      for (final e in verben)
        if (e['praep_karte'] != null &&
            allein[verb(e)] != null &&
            !allein[verb(e)]!.contains(GrammatikonResolver.resolve(e)))
          e['id'],
    ];
    expect(anders, isEmpty);
  });

  test('Trennbare und untrennbare Verben: Präfix wie im Deck', () {
    for (final z in _daten('trennbar_data.json')) {
      for (final id in _verben(z)) {
        expect(_symbol(id).innen,
            z['separable'] == true ? 'praefix_aussen' : 'praefix_innen',
            reason: id);
      }
    }
  });

  test('Unregelmäßige Verben und Modalverben: Umriss wie im Deck', () {
    for (final z in _daten('unregelm_verb_data.json')) {
      for (final id in _verben(z)) {
        final d = _symbol(id);
        expect(d.shape, z['verb_class'] == 'gemischt' ? 'blob_halb' : 'blob_wellig',
            reason: id);
        expect(d.fuellung == 'loch', z['verb_class'] == 'modal', reason: id);
      }
    }
    for (final z in _daten('modalverben_data.json')) {
      expect(_symbol(z['karte'] as String).fuellung, 'loch');
    }
  });

  test('Satzkonnektoren: Symbol je Gruppe', () {
    final falsch = <String>[];
    for (final z in _daten('konnektoren_data.json')) {
      final id = z['karte'];
      if (id is! String) continue;
      final e = _index[id]!;
      final shape = _symbol(id).shape;
      final zweiteilig = (e['wort'] as String).contains(' … ');
      final soll = switch (e['wortart']) {
        'praeposition' => 'kapsel',
        'pronomen' => 'quadrat',
        'konjunktion' when zweiteilig => 'linie_doppel',
        'konjunktion' when z['connector_type'] == 'nullposition' => 'linie_mitte',
        'konjunktion' when z['word_order_effect'] == 'verb_end' => 'linie_ende',
        _ => shape, // Adverbien: grammatikon_wortschatz_test.dart
      };
      if (shape != soll) falsch.add('$id: $shape statt $soll');
    }
    expect(falsch, isEmpty);
    expect(_symbol('konjunktion_weder_noch').shape, 'linie_doppel');
    expect(_symbol('konjunktion_je_desto').shape, 'linie_doppel');
    expect(_symbol('konjunktion_um_zu').shape, 'linie_ende');
  });

  test('Nomen + Präposition: Verb als Nomen auch hier', () {
    expect(_symbol('nomen_treffen_mit').fuellung, 'verb_innen');
    expect(_symbol('nomen_vertrauen_in').fuellung, 'verb_innen');
    expect(_symbol('nomen_interesse_an').fuellung, 'voll');
  });

  test('Mutterkarte eines Doppelverbs: Präfix am Rand', () {
    var n = 0;
    for (final e in _index.values.where((e) => e['doppelform'] == true)) {
      if (e['uebersicht'] != true) continue;
      final d = GrammatikonResolver.doppelverb([
        for (final id in e['bedeutungen_ids'] as List)
          if (_index[id] case final g?) g,
      ]);
      expect(d?.innen, 'praefix_beides', reason: '${e['id']}');
      expect(grammatikonEintragFuer(d!)?.id, 'verb_beides');
      n++;
    }
    expect(n, greaterThanOrEqualTo(11));
  });
}
