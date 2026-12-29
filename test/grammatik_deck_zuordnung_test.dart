// FILE: test/grammatik_deck_zuordnung_test.dart
// PURPOSE: Feste Regel Lukas 2026-12-29: Gehört eine Grammatik-Lektion zum
//          Thema eines Decks in Auswendiglernen, zeigt das Deck sie auch —
//          dieselbe Seite, keine Kopie. Der eine «Code» dafür ist das Feld
//          `decks` im Katalog (assets/data/grammatik_katalog.json); daraus
//          kommen Grammatik, Übung und Prüfung des Decks von selbst.
//
//   · trägt eine Lektion ein Schlagwort eines Decks (konnektoren, trennbar …)
//     oder liegt sie im Ordner Dativ, gehört sie in das Deck;
//   · jede Lektion OHNE Deck steht unten in [_ohneDeck]: bewusst geprüft.
//     Eine neue Lektion macht den Test rot, bis entschieden ist: `decks`
//     setzen oder hier eintragen.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vox/features/grammatik/models/grammar_catalog.dart';

/// Geprüft: gehört zu keinem Deck (Regel und Maßstab: GRAMMATIK_GERUEST.md 5).
const _ohneDeck = {
  'adjektivdeklination',
  'adjektivdeklination-genauer',
  'adjektive-als-nomen',
  'adjektive-als-nomen-genauer',
  'adjektivendungen-anfang',
  'angaben',
  'angaben-genauer',
  'apposition',
  'attribute',
  'aus-von-nach-zu',
  'bestimmter-unbestimmter-artikel',
  'bis-gegen-um',
  'demonstrativartikel',
  'demonstrativpronomen',
  'demonstrativpronomen-genauer',
  'derselbe-solcher-jener',
  'fragen-genauer',
  'fragewoerter',
  'futur-1',
  'futur-2',
  'genitiv',
  'genitiv-genauer',
  'genus-endungen',
  'genus-ge-komposita',
  'genus-gruppen',
  'genus-zwei-artikel',
  'genusbestimmung',
  'grad-und-satzadverbien',
  'hin-her-ueberall',
  'indefinitartikel',
  'indefinitartikel-genauer',
  'indefinitpronomen',
  'indefinitpronomen-genauer',
  'infinitivsaetze',
  'infinitivsaetze-genauer',
  'interrogativartikel',
  'ja-nein-fragen',
  'komparativ-superlativ',
  'komposita',
  'komposita-genauer',
  'konjugation-praesens',
  'konjunktiv-1',
  'konjunktiv-1-genauer',
  'konjunktiv-2-passiv',
  'konjunktiv-2-vergangenheit',
  'lokaladverbien',
  'lokale-temporale-praepositionen',
  'modaladverbien',
  'n-deklination',
  'n-deklination-genauer',
  'negation-genauer',
  'negation-verneinung',
  'nicht-passivfaehige-verben',
  'nominalisierung',
  'nominalstil-umformen',
  'nominativergaenzung',
  'nullartikel',
  'nullartikel-genauer',
  'ordnungszahlen-datum',
  'partikeln',
  'partikeln-genauer',
  'partizipialattribute',
  'partizipien-als-adjektive',
  'passiv-ohne-subjekt',
  'passiv-ueberblick',
  'passiv-von-durch',
  'passiversatz',
  'passiversatz-genauer',
  'personalpronomen',
  'plural-regeln',
  'pluralbildung',
  'plusquamperfekt-genauer',
  'possessivartikel',
  'possessivartikel-endungen',
  'praepositionen-akkusativ',
  'praepositionen-dativ',
  'pronomen-es',
  'pronomen-es-genauer',
  'regelmaessige-verben',
  'satzarten',
  'superlativ',
  'temporaladverbien',
  'tempusformen-genauer',
  'tempusformen-ueberblick',
  'vergleiche-genauer',
  'vorgangspassiv',
  'was-fuer-ein',
  'wunschsaetze',
  'wunschsaetze-genauer',
  'zahlwoerter',
  'zeitwoerter-genauer',
  'zustandspassiv',
  'zustandspassiv-genauer',
};

/// Ordner, deren Lektionen immer in dieses Deck gehören.
const _ordnerDeck = {
  'dativ': 'dativ_akkusativ_verben',
  'dativ_akkusativ': 'dativ_akkusativ_verben',
};

void main() {
  final katalog = GrammatikKatalog.fromJson(
      jsonDecode(File('assets/data/grammatik_katalog.json').readAsStringSync())
          as Map<String, dynamic>);

  test('Schlagwort oder Ordner eines Decks ⇒ die Lektion ist im Deck', () {
    for (final e in katalog.eintraege) {
      // Skript-Kapitel (ÖSD, Goethe, 1010) lehren Redemittel für die Prüfung
      // und bleiben bei ihrem eigenen Deck.
      if (e.decks.isNotEmpty &&
          e.decks.every((d) => d.startsWith('redemittel_'))) {
        continue;
      }
      for (final s in e.schlagwoerter) {
        final passend = {
          for (final d in katalog.decks)
            if (d.schlagwoerter.contains(s)) d.id,
        };
        if (passend.isEmpty) continue;
        expect(e.decks.toSet().intersection(passend), isNotEmpty,
            reason: '${e.slug}: Schlagwort $s, aber nicht im Deck $passend');
      }
      if (_ordnerDeck[e.ordner] case final deck?) {
        expect(e.decks, contains(deck), reason: e.slug);
      }
    }
  });

  test('jede Lektion ohne Deck ist bewusst geprüft', () {
    final ohne = {
      for (final e in katalog.eintraege)
        if (e.decks.isEmpty) e.slug,
    };
    expect(ohne.difference(_ohneDeck), isEmpty,
        reason: 'Zu welchem Deck gehört sie? `decks` setzen oder hier eintragen');
    expect(_ohneDeck.difference(ohne), isEmpty, reason: 'veraltet');
  });

  test('jedes Deck einer Lektion gibt es, keins doppelt', () {
    final ids = {for (final d in katalog.decks) d.id};
    for (final e in katalog.eintraege) {
      expect(ids, containsAll(e.decks), reason: e.slug);
      expect(e.decks.toSet().length, e.decks.length, reason: e.slug);
    }
  });
}
