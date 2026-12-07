// X.5 Entscheidung 4 + 8b (Lukas 2026-12-06/07): Tageslimits je Übung —
// Textform (Datenbank), JSON (Sicherung), Zusammenführen.
import 'package:flutter_test/flutter_test.dart';
import 'package:vox/core/backup/nutzer_zustand.dart';
import 'package:vox/core/leitner/uebung_limits.dart';

void main() {
  test('Text hin und zurück; leere Einträge fallen weg; sortiert', () {
    final l = {
      'praep_kasus': const UebungLimit(neu: 5),
      'leer': const UebungLimit(),
      'familie_luecke': const UebungLimit(neu: 3, wiederholung: 40),
    };
    final t = uebungLimitsZuText(l)!;
    expect(t, '{"familie_luecke":{"neu":3,"wdh":40},"praep_kasus":{"neu":5}}');
    final z = uebungLimitsAusText(t);
    expect(z.keys, ['familie_luecke', 'praep_kasus']);
    expect(z['praep_kasus'], const UebungLimit(neu: 5));
    expect(uebungLimitsZuText(const {}), isNull);
    expect(uebungLimitsZuText({'x': const UebungLimit()}), isNull);
  });

  test('kaputter oder fremder Text ⇒ leer, nie ein Absturz', () {
    expect(uebungLimitsAusText(null), isEmpty);
    expect(uebungLimitsAusText(''), isEmpty);
    expect(uebungLimitsAusText('{kaputt'), isEmpty);
    expect(uebungLimitsAusText('[1,2]'), isEmpty);
    expect(uebungLimitsAusText('{"a":{"neu":-3,"wdh":"x"}}'), isEmpty);
  });

  test('Sicherung: Feld nur, wenn gesetzt; Rundweg', () {
    const ohne = KategorieStand(id: 'd', name: 'D');
    expect(ohne.toJson().containsKey('uebungLimits'), isFalse);
    final mit = KategorieStand(
        id: 'd',
        name: 'D',
        uebungLimits: {'praep_kasus': const UebungLimit(wiederholung: 7)});
    final j = mit.toJson();
    expect(j['uebungLimits'], {
      'praep_kasus': {'wdh': 7},
    });
    expect(KategorieStand.vonJson(j).uebungLimits,
        {'praep_kasus': const UebungLimit(wiederholung: 7)});
    // Ältere Sicherung ohne Feld
    expect(KategorieStand.vonJson({'id': 'd', 'name': 'D'}).uebungLimits,
        isEmpty);
  });

  test('Zusammenführen: Limits gehen mit den Einstellungen der später '
      'geänderten Seite', () {
    final t1 = DateTime.utc(2026, 12, 1);
    final t2 = DateTime.utc(2026, 12, 7);
    final alt = NutzerZustand(kategorien: [
      KategorieStand(
          id: 'd',
          name: 'D',
          uebungLimits: {'praep_kasus': const UebungLimit(neu: 1)},
          standAm: t1),
    ]);
    final neu = NutzerZustand(kategorien: [
      KategorieStand(
          id: 'd',
          name: 'D',
          uebungLimits: {'familie_luecke': const UebungLimit(neu: 9)},
          standAm: t2),
    ]);
    for (final z in [alt.zusammenfuehren(neu), neu.zusammenfuehren(alt)]) {
      expect(z.kategorien.single.uebungLimits,
          {'familie_luecke': const UebungLimit(neu: 9)});
    }
  });
}
