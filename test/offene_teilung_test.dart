// Wächter (Lukas 2026-12-30): Eine Karte mit mehreren Bedeutungen (Regel 19)
// oder mehreren festen Präpositionen (Regel 28) wird IMMER in mehrere Karten
// geteilt. Alte ungeteilte Karten stehen in zwei Listen für die Endprüfung;
// die Listen werden nur kürzer. Werkzeug: tool/offene_teilung.dart.
import 'package:flutter_test/flutter_test.dart';

import '../tool/offene_teilung.dart';
import '../tool/pruefung_woerter.dart' show keinWort, pruefListe;

Map<String, dynamic> _k(List<String> fa, List<String> en) => {
  'uebersetzung': {'fa': fa, 'en': en},
};

/// Wort ohne Artikel, klein (der See / die See, der Pin / die PIN = ein
/// Eintrag der Prüfliste).
String _ohne(Map<String, dynamic> k) => '${k['wort']}'.toLowerCase().replaceFirst(
  RegExp(r'^((der|die|das)(/(der|die|das))*) '),
  '',
);

void main() {
  test('mehrdeutig: eine, deutlich mehrere, zu prüfen', () {
    expect(mehrdeutig(_k(['سیب'], ['apple'])), isNull);
    expect(mehrdeutig(_k(['بیمارستان', 'مرکز درمانی'], ['hospital'])), isNull);
    expect(mehrdeutig(_k(['شجاعت', 'جرئت'], ['courage', 'bravery'])), isFalse);
    expect(
      mehrdeutig(_k(['هوا دادن', 'فاش کردن (راز)'], ['to air'])),
      isTrue,
    );
    expect(mehrdeutig(_k(['ا', 'ب', 'ج'], ['a', 'b', 'c'])), isTrue);
  });

  test('Präpositionen im Muster einer Karte', () {
    expect(
      praepositionenDerKarte({
        'details': {
          'rektion': [
            {'muster': 'sich freuen auf + Akkusativ'},
            {'muster': 'stimmen für/gegen + Akkusativ'},
            {'muster': 'helfen + Dativ'},
          ],
        },
      }),
      {'auf', 'für', 'gegen'},
    );
  });

  test('Endprüfung: JEDES Wort ist in der Prüfliste (alle Wortarten)', () {
    // Lukas 2026-12-30: «هم اسم، هم صفت، هم فعل … همه کلمات».
    final karten = ladeKarten();
    final liste = pruefListe(karten);
    final ids = {for (final k in liste) k['id']};
    expect(ids.length, liste.length, reason: 'kein Wort doppelt');
    final woerter = {for (final k in liste) '${k['wortart']}|${_ohne(k)}'};
    final fehlt = [
      for (final k in karten.values)
        if (!keinWort(k) && !woerter.contains('${k['wortart']}|${_ohne(k)}'))
          k['id'],
    ];
    expect(fehlt, isEmpty);
    expect(
      {for (final k in liste) k['wortart']},
      containsAll(['nomen', 'verb', 'adjektiv', 'adverb', 'praeposition']),
    );
  });

  test('keine neue ungeteilte Karte; Listen ohne Erledigtes', () {
    final karten = ladeKarten();
    expect(karten.length, greaterThan(30000));
    final p = praepStand(karten), m = mehrdeutigStand(karten);
    expect(
      p.neu,
      isEmpty,
      reason:
          'Mehrere Präpositionen: je Präposition eine Karte + Mutter + Deck '
          '(Regel 28). Nur Ort/Richtung ⇒ «kein_festes» in $praepOffenDatei.',
    );
    expect(
      m.neu,
      isEmpty,
      reason:
          'Mehrere Übersetzungen: nach Duden teilen (Regel 19) oder '
          'dart tool/pruefung_woerter.dart --erledigt ok <id>',
    );
    expect(
      {...p.erledigt, ...m.erledigt},
      isEmpty,
      reason: 'dart tool/offene_teilung.dart --kuerzen',
    );
  });
}
