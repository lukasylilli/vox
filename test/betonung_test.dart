// Wortschatz 4ه (Lukas 2026-12-07): Verben mit Wechselpräfix — Mutterkarte in
// zwei Gruppen (trennbar / untrennbar), Betonungshinweis je Karte.
import 'package:flutter_test/flutter_test.dart';
import 'package:vox/features/vokabular/data/betonung.dart';

Map<String, dynamic> _v(String id, String wort, bool? trennbar,
        {bool wechsel = true}) =>
    {
      'id': id,
      'wortart': 'verb',
      'wort': wort,
      'details': {
        'trennbar': ?trennbar,
        'praefix': {'praefix': 'über', 'grundverb': 'legen', 'wechselpraefix': wechsel},
      },
    };

void main() {
  test('trennbar ⇒ Betonung vorne, untrennbar ⇒ hinten', () {
    final t = betonungVon(_v('verb_ueberlegen_2', 'überlegen', true))!;
    final u = betonungVon(_v('verb_ueberlegen', 'überlegen', false))!;
    expect(t.ersterTeil, isTrue);
    expect(t.anzeige, 'ÜBER·legen');
    expect(u.ersterTeil, isFalse);
    expect(u.anzeige, 'über·LEGEN');
  });

  test('«sich …» und Großschreibung am Anfang stören nicht', () {
    expect(betonungVon(_v('x', 'sich unterhalten', false))!.anzeige,
        'unter·HALTEN');
    expect(betonungVon(_v('x', 'umfahren', true))!.anzeige, 'UM·fahren');
  });

  test('kein Hinweis ohne Wechselvorsilbe, ohne trennbar oder bei Nomen', () {
    expect(betonungVon(_v('x', 'anrufen', true)), isNull);
    expect(betonungVon(_v('x', 'überlegen', null)), isNull);
    expect(
        betonungVon({'wortart': 'nomen', 'wort': 'die Übersicht', 'details': {}}),
        isNull);
  });

  test('Wort-Seite: nur mit praefix.wechselpraefix', () {
    expect(betonungVon(_v('x', 'umziehen', true, wechsel: false), nurWechsel: true),
        isNull);
    expect(betonungVon(_v('x', 'umfahren', false), nurWechsel: true), isNotNull);
  });

  test('zwei Gruppen nur, wenn beide Arten vorkommen; Rest bleibt', () {
    final glieder = [
      _v('verb_ueberlegen', 'überlegen', false),
      _v('verb_ueberlegen_2', 'überlegen', true),
      {'id': 'nomen_ueberlegung', 'wortart': 'nomen', 'wort': 'die Überlegung', 'details': {}},
    ];
    final g = wechselGruppen(glieder)!;
    expect(g.trennbar.map((e) => e['id']), ['verb_ueberlegen_2']);
    expect(g.untrennbar.map((e) => e['id']), ['verb_ueberlegen']);
    expect(g.rest.map((e) => e['id']), ['nomen_ueberlegung']);

    expect(wechselGruppen(glieder.take(1).toList()), isNull);
    expect(
        wechselGruppen([
          _v('verb_umziehen', 'umziehen', true),
          _v('verb_umziehen_2', 'umziehen', true),
        ]),
        isNull);
  });
}
