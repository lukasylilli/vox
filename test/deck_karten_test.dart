// Wortschatz 4ح Stufe 3 (Lukas 2026-12-06): im Deck steht vor den Karten
// einer Familie EINMAL die Mutterkarte; Reihenfolge = Deck.
import 'package:flutter_test/flutter_test.dart';
import 'package:vox/features/auswendiglernen/data/deck_karten.dart';

void main() {
  final byId = <String, Map<String, dynamic>>{
    'verb_freuen__alle': {'id': 'verb_freuen__alle', 'uebersicht': true},
    'verb_sich_freuen_auf': {
      'id': 'verb_sich_freuen_auf',
      'uebersicht_id': 'verb_freuen__alle'
    },
    'verb_sich_freuen_ueber': {
      'id': 'verb_sich_freuen_ueber',
      'uebersicht_id': 'verb_freuen__alle'
    },
    'verb_warten_auf': {'id': 'verb_warten_auf'},
  };

  test('Mutter einmal vor ihrer ersten Karte, dann Deck-Reihenfolge', () {
    final z = deckZeilen(
        ['verb_sich_freuen_auf', 'verb_warten_auf', 'verb_sich_freuen_ueber'],
        byId);
    expect([for (final e in z) e['id']], [
      'verb_freuen__alle',
      'verb_sich_freuen_auf',
      'verb_warten_auf',
      'verb_sich_freuen_ueber',
    ]);
  });

  test('doppelte und fehlende ids ⇒ einmal bzw. gar nicht', () {
    final z = deckZeilen(
        ['verb_warten_auf', 'verb_warten_auf', 'verb_gibt_es_nicht'], byId);
    expect([for (final e in z) e['id']], ['verb_warten_auf']);
  });

  test('mit Deck: Zusammenfassung vor der Mutter, nur dieses Decks', () {
    final mit = {
      ...byId,
      'zusammenfassung_freuen_verb_praep': {
        'id': 'zusammenfassung_freuen_verb_praep',
        'wortart': 'zusammenfassung',
        'zusammenfassung': {
          'deck': 'verb_praep',
          'karten': ['verb_sich_freuen_auf', 'verb_sich_freuen_ueber'],
        },
      },
    };
    final z = deckZeilen(
        ['verb_sich_freuen_auf', 'verb_sich_freuen_ueber'], mit,
        deck: 'verb_praep');
    expect([for (final e in z) e['id']], [
      'zusammenfassung_freuen_verb_praep',
      'verb_freuen__alle',
      'verb_sich_freuen_auf',
      'verb_sich_freuen_ueber',
    ]);
    final anderes = deckZeilen(['verb_sich_freuen_auf'], mit,
        deck: 'praepositionen');
    expect(anderes.first['id'], 'verb_freuen__alle');
  });
}
