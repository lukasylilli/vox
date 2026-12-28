// FILE: test/grammatikon_katalog_test.dart
// PURPOSE: Wächter zur Symbol-Liste (Lukas 2026-12-28: «یک تست خودکار هم بساز ک
//          اگر علامتی کم بود یا دو علامت یکسان بود، خطا بدهد»):
//          (1) alle 60 Symbole der Vorlage + 8 eigene stehen im Katalog,
//          (2) jedes zeichnet wirklich etwas und bleibt auf seiner Kachel,
//          (3) keine zwei sehen in Listengröße gleich aus — auch dann nicht,
//              wenn sie nur die Farbe unterscheiden würde,
//          (4) hell und dunkel dasselbe Bild,
//          (5) jedes Symbol, das ein echtes Wort bekommt, steht im Katalog,
//          (6) jede Erklärung und jedes Beispiel ist vollständig.
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vox/core/grammatikon/grammatikon_katalog.dart';
import 'package:vox/core/grammatikon/grammatikon_painter.dart';
import 'package:vox/core/grammatikon/grammatikon_resolver.dart';
import 'package:vox/core/grammatikon/grammatikon_spec.dart';
import 'package:vox/features/vokabular/data/vokab_index.dart';

const _groesse = 34; // wie in der Wortliste (wort_card.dart)

/// Anzahl je Gruppe laut docs/zukunft/SYMBOLE.md Punkt 4.
const _soll = {
  'nomen': 9, 'artikel': 6, 'adjektiv': 11, 'pronomen': 9, 'verb': 9,
  'verbform': 7, 'adverb': 5, 'praeposition': 6, 'konnektor': 4, 'weitere': 2,
};

final _alle = [for (final g in grammatikonKatalog) ...g.eintraege];

GrammatikonDescriptor _mitFarbe(GrammatikonDescriptor d, Color c) =>
    GrammatikonDescriptor(
        shape: d.shape, fuellung: d.fuellung, color: c, marker: d.marker,
        innen: d.innen, groesse: d.groesse, rahmen: d.rahmen);

bool _istGenus(Color c) =>
    c != GrammatikonSpec.verb && c != GrammatikonSpec.kontur;

Future<Uint8List> _bild(GrammatikonDescriptor d, {Color? grund}) async {
  final rec = ui.PictureRecorder();
  final canvas = Canvas(rec);
  if (grund != null) canvas.drawPaint(Paint()..color = grund);
  GrammatikonPainter(d)
      .paint(canvas, Size(_groesse.toDouble(), _groesse.toDouble()));
  final img = await rec.endRecording().toImage(_groesse, _groesse);
  final b = await img.toByteData(format: ui.ImageByteFormat.rawRgba);
  return b!.buffer.asUint8List();
}

/// Anteil deutlich verschiedener Bildpunkte (Helligkeit, nicht Farbton).
double _unterschied(Uint8List a, Uint8List b) {
  double hell(Uint8List x, int i) =>
      0.3 * x[i] + 0.59 * x[i + 1] + 0.11 * x[i + 2];
  var n = 0;
  for (var i = 0; i < a.length; i += 4) {
    if ((hell(a, i) - hell(b, i)).abs() > 40) n++;
  }
  return n / (a.length / 4);
}

void main() {
  test('kein Symbol fehlt', () {
    expect({for (final g in grammatikonKatalog) g.id: g.eintraege.length}, _soll);
    expect(_alle.length, 68);
    expect(_alle.map((e) => e.id).toSet().length, 68);
  });

  testWidgets('jedes Symbol zeichnet etwas, keine zwei sehen gleich aus',
      (tester) async {
    await tester.runAsync(() async {
      final bilder = <String, Uint8List>{};
      for (final e in _alle) {
        // Alle Genusfarben gleich: die Form allein muss reichen. Nur «der und
        // die» darf dieselbe Form haben wie «Gute» — es ist dieselbe Wortart.
        if (e.id == 'beide_genera') continue;
        final d = _istGenus(e.symbol.color)
            ? _mitFarbe(e.symbol, GrammatikonSpec.neutral)
            : e.symbol;
        final b = await _bild(d);
        // Bildpunkte des Symbols; der helle Rand der Kachel (äußerste Reihe
        // und runde Ecken) zählt nicht.
        var tinte = 0;
        for (var y = 1; y < _groesse - 1; y++) {
          for (var x = 1; x < _groesse - 1; x++) {
            final ecke = (x < 7 || x > _groesse - 8) &&
                (y < 7 || y > _groesse - 8);
            final i = (y * _groesse + x) * 4;
            if (ecke || b[i] + b[i + 1] + b[i + 2] > 640) continue;
            tinte++;
            expect(x > 1 && y > 1 && x < _groesse - 2 && y < _groesse - 2,
                isTrue,
                reason: '${e.id} ragt über die Kachel');
          }
        }
        expect(tinte, greaterThan(25), reason: '${e.id} ist leer');
        bilder[e.id] = b;
      }
      final ids = bilder.keys.toList();
      final gleich = <String>[];
      final paare = <(double, String)>[];
      for (var i = 0; i < ids.length; i++) {
        for (var j = i + 1; j < ids.length; j++) {
          final u = _unterschied(bilder[ids[i]]!, bilder[ids[j]]!);
          paare.add((u, '${ids[i]} / ${ids[j]}'));
          // Grenze an echten Bildern geprüft (2026-12-28): 1,2 % war mit
          // dem Auge kaum zu trennen, ab 1,7 % klar.
          if (u < 0.015) gleich.add('${ids[i]} / ${ids[j]}: $u');
        }
      }
      paare.sort((a, b) => a.$1.compareTo(b.$1));
      expect(gleich, isEmpty,
          reason: 'zu ähnlich:\n${gleich.join('\n')}\n'
              'ähnlichste Paare: ${paare.take(8).join('\n')}');
    });
  });

  testWidgets('hell und dunkel: auf der Kachel genau dasselbe Bild',
      (tester) async {
    await tester.runAsync(() async {
      for (final e in _alle) {
        final hell = await _bild(e.symbol, grund: const Color(0xFFFFFFFF));
        final dunkel = await _bild(e.symbol, grund: const Color(0xFF13131A));
        for (var y = 0; y < _groesse; y++) {
          for (var x = 0; x < _groesse; x++) {
            // Nur die runden Ecken lassen den Hintergrund durch.
            final rand = x < 8 || x > _groesse - 9;
            if (rand && (y < 8 || y > _groesse - 9)) continue;
            if (x == 0 || y == 0 || x == _groesse - 1 || y == _groesse - 1) {
              continue;
            }
            final i = (y * _groesse + x) * 4;
            expect(hell.sublist(i, i + 4), dunkel.sublist(i, i + 4),
                reason: '${e.id} bei $x/$y');
          }
        }
      }
    });
  });

  test('jedes Symbol eines echten Wortes steht im Katalog', () {
    String form(GrammatikonDescriptor d) => [
          d.shape, d.fuellung, d.marker, d.innen, d.groesse, d.rahmen,
          _istGenus(d.color) ? 'genus' : d.color == GrammatikonSpec.verb ? 'verb' : 'schwarz',
        ].join('|');
    final bekannt = {for (final e in _alle) form(e.symbol)};
    // Verb: Umriss und Präfix sind je einzeln erklärt, die Verbindung
    // (wellig + untrennbar, halb + trennbar …) ergibt sich daraus.
    final umrisse = {for (final e in _alle) e.symbol.shape};
    final praefixe = {for (final e in _alle) e.symbol.innen};
    final fremd = <String>{};
    var n = 0;
    // Aus dem Index, wie in der Liste: nur dort steht `wortbildung`.
    final karten = [
      for (final f in Directory(vokabIndexOrdner).listSync().whereType<File>())
        if (!f.path.endsWith('stuecke.json'))
          ...vokabIndexStueckLesen(f.readAsStringSync()),
    ];
    for (final karte in karten) {
      if (vokabIstUebersicht(karte)) continue; // eigene Zeile ohne Symbol
      final d = GrammatikonResolver.resolve(karte);
      if (d.shape == GrammatikonDescriptor.keinSymbol) continue;
      n++;
      // Antippen auf der Wort-Seite findet immer eine Erklärung.
      expect(grammatikonEintragFuer(d), isNotNull, reason: '${karte['id']}');
      if (bekannt.contains(form(d))) continue;
      if (d.color == GrammatikonSpec.verb &&
          d.innen != null &&
          umrisse.contains(d.shape) &&
          praefixe.contains(d.innen)) {
        continue;
      }
      fremd.add('${form(d)} (${karte['id']})');
    }
    expect(n, greaterThan(25000));
    expect(fremd, isEmpty, reason: fremd.take(10).join('\n'));
  });

  test('Erklärung und Beispiel vollständig', () {
    for (final g in grammatikonKatalog) {
      for (final t in [g.titelDe, g.titelFa, g.logikFa, g.logikEn]) {
        expect(t.trim(), isNotEmpty, reason: g.id);
      }
    }
    for (final e in _alle) {
      for (final t in [e.name, e.logikFa, e.logikEn, e.satzFa, e.satzEn]) {
        expect(t.trim(), isNotEmpty, reason: e.id);
      }
      expect(RegExp(r'\*\*').allMatches(e.satzDe).length, isIn([2, 4]),
          reason: '${e.id}: Beispielwort nicht hervorgehoben');
      expect(e.wort.endsWith(e.endung), isTrue, reason: e.id);
    }
  });
}
