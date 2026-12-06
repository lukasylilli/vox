// Wortschatz Schritt 4b (Lukas 2026-12-06): im Deck «Nomen · Verb ·
// Adjektiv + Präposition» führt jedes Familienmitglied mit Wortkarte zur
// ganzen Wortseite. id nur über vokabId — hier geprüft.
import 'package:flutter_test/flutter_test.dart';
import 'package:vox/features/praepositionen/models/praep_cluster.dart';

PraepMember _m(String lemma, String wc) => PraepMember(
    lemma: lemma, wordClass: wc, preposition: 'von', grammaticalCase: 'dativ',
    note: '');

void main() {
  test('Wortart und Lemma ⇒ Karten-id', () {
    expect(_m('abhängen', 'verb').vokabKartenId, 'verb_abhaengen');
    expect(_m('abhängig', 'adjective').vokabKartenId, 'adjektiv_abhaengig');
    expect(_m('die Abhängigkeit', 'noun').vokabKartenId,
        'nomen_abhaengigkeit');
    expect(_m('sich bedanken', 'verb').vokabKartenId, 'verb_bedanken');
  });
}
