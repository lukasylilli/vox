// FILE: test/verbformen_test.dart
// PURPOSE: Wächter zu den Verbsymbolen (Entscheidung Lukas 2026-12-28,
//          docs/zukunft/SYMBOLE.md): glatt = regelmäßig, wellig =
//          unregelmäßig, halb = gemischt, Loch = Modalverb, leer = Hilfsverb;
//          Präfix außen = trennbar, innen = untrennbar.
//          (1) Jede Form kommt nur aus Daten, die auf der Karte stehen —
//          fehlt etwas, bleibt die einfache Form (nie raten).
//          (2) Alle echten Verbkarten werden gegen dieselbe Regel geprüft.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vox/core/grammatikon/grammatikon_resolver.dart';
import 'package:vox/core/grammatikon/wortgruppen.dart';

(String, String, String?) form(Map<String, dynamic> details,
    [String wort = 'testen']) {
  final d = GrammatikonResolver.resolve(
      {'wort': wort, 'wortart': 'verb', 'details': details});
  return (d.shape, d.fuellung, d.innen);
}

void main() {
  test('Umriss: glatt, wellig, halb', () {
    expect(form({'regelmaessig': true}), ('kreis', 'voll', null));
    expect(form({'regelmaessig': false}), ('blob_wellig', 'voll', null));
    expect(form({'regelmaessig': false, 'verbklasse': 'stark'}),
        ('blob_wellig', 'voll', null));
    expect(form({'regelmaessig': false, 'verbklasse': 'unregelmaessig'}, 'tun'),
        ('blob_wellig', 'voll', null));
    expect(form({'regelmaessig': false, 'verbklasse': 'gemischt'}),
        ('blob_halb', 'voll', null));
    // Ohne verbklasse zeigt es das Partizip II auf der Karte.
    Map<String, dynamic> d(String p2) =>
        {'regelmaessig': false, 'stammformen': {'partizip2': p2}};
    expect(form(d('nachgedacht'), 'nachdenken über').$1, 'blob_halb');
    expect(form(d('gehabt'), 'vorhaben').$1, 'blob_wellig');
    expect(form(d('gelungen'), 'gelingen').$1, 'blob_wellig');
  });

  test('untrennbare Vorsilbe ohne Eintrag: am Partizip II erkannt', () {
    String? innen(String wort, String p2, {bool regel = true}) => form({
          'regelmaessig': regel,
          'trennbar': false,
          'stammformen': {'partizip2': p2},
        }, wort).$3;
    for (final (w, p) in const [
      ('beginnen', 'begonnen'), ('erlauben', 'erlaubt'),
      ('sich verlassen auf', 'verlassen'), ('gewinnen', 'gewonnen'),
      ('umarmen', 'umarmt'), ('verlieren', 'verloren'),
      ('übernachten', 'übernachtet'), ('gehören zu', 'gehört'),
    ]) {
      expect(innen(w, p), 'praefix_innen', reason: w);
    }
    for (final (w, p) in const [
      ('beten', 'gebetet'), ('beißen', 'gebissen'), ('gelten', 'gegolten'),
      ('gehen', 'gegangen'), ('geben', 'gegeben'), ('ernten', 'geerntet'),
      ('generieren', 'generiert'), ('betonieren', 'betoniert'),
      ('entern', 'geentert'), ('werden', 'worden'), ('spielen', 'gespielt'),
    ]) {
      expect(innen(w, p), isNull, reason: w);
    }
  });

  test('Modalverb und Hilfsverb', () {
    expect(form({'modalverb': true, 'regelmaessig': false}, 'können'),
        ('blob_wellig', 'loch', null));
    for (final w in ['sein', 'haben', 'werden']) {
      expect(form({'regelmaessig': false}, w), ('blob_wellig', 'leer', null));
    }
  });

  test('Präfix: außen = trennbar, innen nur mit Präfix auf der Karte', () {
    expect(form({'regelmaessig': true, 'trennbar': true}),
        ('kreis', 'voll', 'praefix_aussen'));
    expect(
        form({'regelmaessig': false, 'trennbar': true, 'verbklasse': 'gemischt'}),
        ('blob_halb', 'voll', 'praefix_aussen'));
    expect(form({'regelmaessig': true, 'trennbar': false}),
        ('kreis', 'voll', null));
    expect(
        form({
          'regelmaessig': false,
          'trennbar': false,
          'praefix': {'praefix': 'ver', 'grundverb': 'stehen'}
        }),
        ('blob_wellig', 'voll', 'praefix_innen'));
  });

  test('echte Karten: Umriss und Präfix wie auf der Karte', () {
    var geprueft = 0;
    final falsch = <String>[];
    for (final f in Directory('assets/vocab/verb').listSync().whereType<File>()) {
      if (!f.path.endsWith('.json')) continue;
      final karte = jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
      final det = (karte['details'] as Map).cast<String, dynamic>();
      final d = GrammatikonResolver.resolve(karte);
      final wellig =
          det['modalverb'] == true || det['regelmaessig'] != true;
      final umriss = istGemischtesVerb(karte['wort'] as String, det) &&
              det['modalverb'] != true
          ? 'blob_halb'
          : wellig
              ? 'blob_wellig'
              : 'kreis';
      if (d.shape != umriss ||
          (d.innen == 'praefix_aussen') != (det['trennbar'] == true)) {
        falsch.add('${f.path}: ${d.shape}/${d.fuellung}/${d.innen}');
      }
      geprueft++;
    }
    expect(geprueft, greaterThan(5000));
    expect(falsch, isEmpty, reason: falsch.take(20).join('\n'));
  });
}
