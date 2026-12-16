// FILE: test/verbformen_test.dart
// PURPOSE: Wächter zu den neuen Verbformen (Entscheidung Lukas 2026-12-16):
//          untrennbar = Ring am Rand, gemischt = halb wellig, unregelmäßig =
//          wellig mit dickem Rand. (1) Jede neue Form kommt nur aus Daten,
//          die auf der Karte stehen — fehlt etwas, bleibt die alte Form.
//          (2) «Die bisherigen Formen ändern sich nicht»: Für jede echte
//          Verbkarte ohne verbklasse gemischt/unregelmaessig und ohne Präfix
//          (bei trennbar false) ist das Symbol genau das alte.
//          (3) Jedes Etikett der Grammatikseiten hat eine Form.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vox/core/grammatikon/grammatikon_etiketten.dart';
import 'package:vox/core/grammatikon/grammatikon_resolver.dart';

Map<String, dynamic> verb(Map<String, dynamic> details) =>
    {'wortart': 'verb', 'details': details};

(String, String?) form(Map<String, dynamic> details) {
  final d = GrammatikonResolver.resolve(verb(details));
  return (d.shape, d.innen);
}

/// Die Regel vor 2026-12-16 — zum Vergleich.
String alteForm(Map<String, dynamic> det) {
  if (det['modalverb'] == true) return 'blob_zahnrad';
  final r = det['regelmaessig'] == true;
  if (det['trennbar'] == true) return r ? 'doppel_kreis' : 'doppel_blob';
  return r ? 'kreis' : 'blob_wellig';
}

void main() {
  test('untrennbar braucht ein Präfix auf der Karte', () {
    expect(form({'regelmaessig': true, 'trennbar': false}), ('kreis', null));
    expect(
        form({'regelmaessig': true, 'trennbar': false,
              'praefix': {'praefix': 'be', 'grundverb': 'suchen'}}),
        ('kreis', 'ring_rand'));
    expect(
        form({'regelmaessig': false, 'trennbar': false,
              'praefix': {'praefix': 'ver', 'grundverb': 'stehen'}}),
        ('blob_wellig', 'ring_rand'));
  });

  test('gemischt und unregelmäßig nur mit verbklasse', () {
    expect(form({'regelmaessig': false, 'verbklasse': 'gemischt'}),
        ('blob_halb', null));
    expect(form({'regelmaessig': false, 'verbklasse': 'unregelmaessig'}),
        ('blob_irregulaer', null));
    expect(form({'regelmaessig': false, 'verbklasse': 'stark'}),
        ('blob_wellig', null));
    expect(form({'regelmaessig': false, 'trennbar': true, 'verbklasse': 'gemischt'}),
        ('blob_halb', 'ring_mitte'));
  });

  test('bisherige Formen bleiben', () {
    expect(form({'modalverb': true, 'regelmaessig': false}), ('blob_zahnrad', null));
    expect(form({'regelmaessig': true, 'trennbar': true}), ('doppel_kreis', null));
    expect(form({'regelmaessig': false, 'trennbar': true}), ('doppel_blob', null));
  });

  test('echte Karten: alte Form überall, wo keine neue Angabe da ist', () {
    final dir = Directory('assets/vocab/verb');
    var geprueft = 0;
    final abweichend = <String>[];
    for (final f in dir.listSync().whereType<File>()) {
      if (!f.path.endsWith('.json')) continue;
      final karte = jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
      final det = (karte['details'] as Map).cast<String, dynamic>();
      final klasse = det['verbklasse'];
      final praefix = det['praefix'];
      final neu = det['modalverb'] != true &&
          (klasse == 'gemischt' ||
              klasse == 'unregelmaessig' ||
              (det['trennbar'] != true && praefix is Map));
      if (neu) continue;
      geprueft++;
      final d = GrammatikonResolver.resolve(karte);
      if (d.shape != alteForm(det) || d.innen != null) {
        abweichend.add('${f.path}: ${d.shape}/${d.innen}');
      }
    }
    expect(geprueft, greaterThan(1000));
    expect(abweichend, isEmpty, reason: abweichend.take(20).join('\n'));
  });

  test('jedes Etikett der Grammatikseiten hat eine Form', () {
    for (final t in ['regelmaessig', 'stark', 'gemischt', 'irregular', 'modal',
        'trennbar', 'untrennbar', 'wechselpraefix']) {
      expect(GrammatikonEtiketten.verbTyp(t), isNotNull, reason: t);
    }
    for (final k in ['dativ', 'akkusativ', 'dativ_akkusativ']) {
      expect(GrammatikonEtiketten.kasus(k), isNotNull, reason: k);
    }
    for (final g in ['always_akkusativ', 'always_dativ', 'two_way']) {
      expect(GrammatikonEtiketten.praepGruppe(g), isNotNull, reason: g);
    }
    for (final k in ['nullposition', 'nebensatz', 'adverbial',
        'doppelkonnektor', 'praeposition', 'relativsatz']) {
      expect(GrammatikonEtiketten.konnektor(k), isNotNull, reason: k);
    }
    expect(GrammatikonEtiketten.hilfsverb('sein'), isNotNull);
    expect(GrammatikonEtiketten.hilfsverb('haben'), isNotNull);
    // «haben oder sein»: keine eigene Form — lieber keine als eine falsche.
    expect(GrammatikonEtiketten.hilfsverb('haben_oder_sein'), isNull);
  });
}
