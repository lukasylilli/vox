// FILE: test/uebungen_gesamt_test.dart
// PHASE: X.5 — Gesamtlimit aller Übungen eines Mutter-Decks (Lukas
//        2026-12-10; lib/core/leitner/uebungen_gesamt.dart).
import 'package:flutter_test/flutter_test.dart';
import 'package:vox/core/leitner/deck_sitzung.dart';
import 'package:vox/core/leitner/leitner_regeln.dart';
import 'package:vox/core/leitner/uebung_limits.dart';
import 'package:vox/core/leitner/uebungen_gesamt.dart';

final _jetzt = DateTime(2026, 12, 10, 9);

DeckDaten _w(String id, [String? eltern]) =>
    DeckDaten(id: id, eltern: eltern, modus: deckModusWiederholen);

List<String> _n(String p, int n) => [for (var i = 0; i < n; i++) '$p$i'];

DeckRechner _r(Map<String, LeitnerStand> fortschritt) => DeckRechner(
      decks: [_w('mutter'), _w('a', 'mutter'), _w('b', 'mutter'), _w('x')],
      woerterJeDeck: {'a': _n('a', 30), 'b': _n('b', 30), 'x': _n('x', 30)},
      fortschritt: fortschritt,
      jetzt: _jetzt,
    );

GesamtLimit _standard(String _) =>
    (neu: uebungenGesamtNeuStandard, wiederholung: uebungenGesamtWdhStandard);

void main() {
  test('Standard: 5 neue für ALLE Übungen eines Mutter-Decks zusammen, '
      'abwechselnd aus jeder Übung', () {
    final k = uebungenGesamtSitzung(
      rechner: {'u1': _r(const {}), 'u2': _r(const {}), 'u3': _r(const {})},
      deckId: 'mutter',
      limitVon: _standard,
    );
    expect(k, hasLength(5));
    expect(k.where((e) => e.uebung == 'u1'), hasLength(2));
    expect(k.where((e) => e.uebung == 'u2'), hasLength(2));
    expect(k.where((e) => e.uebung == 'u3'), hasLength(1));
  });

  test('alle Decks: jedes Mutter-Deck hat sein eigenes Gesamtlimit', () {
    final k = uebungenGesamtSitzung(
      rechner: {'u1': _r(const {}), 'u2': _r(const {})},
      deckId: null,
      limitVon: (m) => m == 'x' ? (neu: 2, wiederholung: 0) : _standard(m),
    );
    expect(k.where((e) => e.wort.startsWith('x')), hasLength(2));
    expect(k.where((e) => !e.wort.startsWith('x')), hasLength(5));
  });

  test('Subdeck üben: es gilt das Gesamtlimit des Mutter-Decks; heute '
      'begonnene Karten JEDER Übung zählen dagegen', () {
    final heute = {
      for (final w in _n('b', 3))
        w: LeitnerStand(
            wortId: w,
            fach: 2,
            naechsteWiederholung: _jetzt.add(const Duration(days: 2)),
            ersteWiederholung: _jetzt.subtract(const Duration(hours: 1))),
    };
    final k = uebungenGesamtSitzung(
      rechner: {'u1': _r(heute), 'u2': _r(const {})},
      deckId: 'a',
      limitVon: _standard,
    );
    expect(k, hasLength(2), reason: '5 − 3 heute in «b» (u1) begonnen');
    expect(k.every((e) => e.wort.startsWith('a')), isTrue);
  });

  test('eine einzelne Übung ([nur]): bekommt den Rest des Gesamtlimits '
      'allein, gezählt wird über alle Übungen', () {
    final heute = {
      for (final w in _n('a', 1))
        w: LeitnerStand(
            wortId: w,
            fach: 2,
            naechsteWiederholung: _jetzt.add(const Duration(days: 2)),
            ersteWiederholung: _jetzt.subtract(const Duration(hours: 1))),
    };
    final k = uebungenGesamtSitzung(
      rechner: {'u1': _r(heute), 'u2': _r(const {})},
      deckId: 'mutter',
      limitVon: _standard,
      nur: {'u2'},
    );
    expect(k, hasLength(4));
    expect(k.every((e) => e.uebung == 'u2'), isTrue);
  });

  test('Wiederholungen: höchstens 25 fällige zusammen', () {
    LeitnerStand f(String w) => LeitnerStand(
        wortId: w,
        fach: 2,
        naechsteWiederholung: _jetzt.subtract(const Duration(days: 1)),
        ersteWiederholung: _jetzt.subtract(const Duration(days: 5)));
    final faellig = {for (final w in [..._n('a', 30), ..._n('b', 30)]) w: f(w)};
    final k = uebungenGesamtSitzung(
      rechner: {'u1': _r(faellig), 'u2': _r(faellig)},
      deckId: 'mutter',
      limitVon: (m) => (neu: 0, wiederholung: 25),
    );
    expect(k, hasLength(25));
    expect(k.where((e) => e.uebung == 'u1'), hasLength(13));
  });

  test('Gesamtlimit liegt in derselben Spalte wie die Limits je Übung', () {
    final l = uebungLimitsAusText(uebungLimitsZuText({
      uebungAlle: const UebungLimit(neu: 7, wiederholung: 30),
      'stammformen': const UebungLimit(neu: 3),
    }));
    expect(l[uebungAlle], const UebungLimit(neu: 7, wiederholung: 30));
    expect(l['stammformen']?.neu, 3);
  });
}
