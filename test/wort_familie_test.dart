// Wortschatz 4ح (Lukas 2026-12-06): Lernkarte einer Familienkarte — vorne
// nur ein Wort, hinten Präposition + Kasus und die anderen Wortarten.
import 'package:flutter_test/flutter_test.dart';
import 'package:vox/features/vokabular/data/wort_familie.dart';

Map<String, dynamic> _e(String id, String art, String wort,
        {Map<String, dynamic>? pk, Map<String, dynamic>? hv}) =>
    {
      'id': id,
      'wortart': art,
      'wort': wort,
      'uebersicht_id': 'verb_freuen__alle',
      'praep_karte': ?pk,
      'hinweis_vorne': ?hv,
    };

void main() {
  final auf = _e('verb_sich_freuen_auf', 'verb', 'sich freuen auf',
      pk: {'praeposition': 'auf', 'kasus': 'akkusativ', 'ohne_praeposition': 'sich freuen'},
      hv: {'fa': 'برای چیزی در آینده', 'en': 'for something in the future'});
  final byId = <String, Map<String, dynamic>>{
    'verb_freuen__alle': {
      'id': 'verb_freuen__alle',
      'uebersicht': true,
      'bedeutungen_ids': [
        'verb_freuen', 'verb_sich_freuen_auf', 'nomen_freude',
        'nomen_freude_ueber', 'adjektiv_froh', 'adjektiv_froh_ueber',
      ],
    },
    'verb_freuen': _e('verb_freuen', 'verb', 'freuen'),
    'verb_sich_freuen_auf': auf,
    'nomen_freude': _e('nomen_freude', 'nomen', 'die Freude'),
    'nomen_freude_ueber': _e('nomen_freude_ueber', 'nomen', 'die Freude über',
        pk: {'praeposition': 'über', 'kasus': 'akkusativ', 'ohne_praeposition': 'die Freude'}),
    'adjektiv_froh': _e('adjektiv_froh', 'adjektiv', 'froh'),
    'adjektiv_froh_ueber': _e('adjektiv_froh_ueber', 'adjektiv', 'froh über',
        pk: {'praeposition': 'über', 'kasus': 'akkusativ', 'ohne_praeposition': 'froh'}),
  };

  test('vorne nur das Wort ohne Präposition, Hinweis je Sprache', () {
    expect(vorderseitenWort(auf), 'sich freuen');
    expect(vorderseitenWort(byId['nomen_freude']!), 'die Freude');
    expect(hinweisVorne(auf, fa: true), 'برای چیزی در آینده');
    expect(hinweisVorne(auf, fa: false), 'for something in the future');
    expect(hinweisVorne(byId['nomen_freude']!, fa: true), isNull);
  });

  test('hinten: Präposition + Kasus', () {
    expect(praepMuster(auf), 'auf + Akkusativ');
    expect(praepMuster(byId['verb_freuen']!), isNull);
  });

  test('hinten: andere Wortarten, Präpositionskarten zuerst', () {
    final f = familienFormen(auf, byId);
    expect(f.keys, ['nomen', 'adjektiv']);
    expect([for (final e in f['nomen']!) e['id']], ['nomen_freude_ueber']);
    expect([for (final e in f['adjektiv']!) e['id']], ['adjektiv_froh_ueber']);
    // Nomen-Karte: Verb und Adjektiv.
    expect(familienFormen(byId['nomen_freude_ueber']!, byId).keys,
        ['verb', 'adjektiv']);
  });

  test('ohne Mutter ⇒ keine Familie', () {
    expect(familienFormen({'id': 'x', 'wortart': 'verb'}, byId), isEmpty);
  });
}
