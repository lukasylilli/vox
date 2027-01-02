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
  'ab-von-an-bis-zum',
  'adjektivdeklination-genauer',
  'adjektive-als-nomen',
  'adjektive-als-nomen-genauer',
  'akkusativ-ohne-passiv',
  'akkusativ-und-genitiv',
  'angaben',
  'angaben-genauer',
  'apposition',
  'attribute',
  'auch-fokuspartikeln',
  'aus-mit-zu-viele-bedeutungen',
  'aus-von-nach-zu',
  'bekannt-und-neu',
  'bis-gegen-um',
  'demonstrativartikel',
  'demonstrativpronomen-genauer',
  'durch-gegen-um-von-aus',
  'entlang-gegenueber-bis-zu',
  'fragen-genauer',
  'fragewoerter',
  'futur-1',
  'futur-2',
  'futur-vermuten-versprechen',
  'genitiv',
  'genitiv-genauer',
  'genus-endungen',
  'genus-ge-komposita',
  'genus-gruppen',
  'genus-zwei-artikel',
  'genusbestimmung',
  'grad-und-satzadverbien',
  'in-an-auf-viele-bedeutungen',
  'in-der-sonne-auf-dem-amt',
  'indefinitartikel',
  'indefinitartikel-genauer',
  'indefinitpronomen',
  'indefinitpronomen-genauer',
  'innerhalb-ueber-lang-als-mit',
  'interrogativartikel',
  'ja-nein-fragen',
  'komparativ-superlativ',
  'komposita',
  'komposita-genauer',
  'konjugation-praesens',
  'konjunktiv-1',
  'konjunktiv-1-genauer',
  'konjunktiv-2-passiv',
  'laender-mit-artikel',
  'lokale-temporale-praepositionen',
  'modaladverbien',
  'n-deklination-genauer',
  'negation-verneinung',
  'nicht-passivfaehige-verben',
  'nomen-chen-er-in',
  'nomen-ung-infinitiv',
  'nullartikel',
  'oberhalb-jenseits-inmitten',
  'ordnungszahlen-datum',
  'partikeln',
  'partikeln-genauer',
  'partizipialattribute',
  'passiv-ohne-subjekt',
  'passiv-von-durch',
  'passiversatz-adjektive',
  'personalpronomen',
  'plural-regeln',
  'pluralbildung',
  'possessivartikel',
  'praepositionen-akkusativ',
  'praepositionen-dativ',
  'praepositionen-text-grafik',
  'pronomen-es',
  'pronomen-es-genauer',
  'regelmaessige-verben',
  'saetze-mit-verb-am-anfang',
  'satzarten',
  'superlativ',
  'ueber-unter-vor-viele-bedeutungen',
  'um-bei-von-nach-viele-bedeutungen',
  'verbposition-satzbruecke',
  'vergleiche-genauer',
  'vor-nach-in-seit',
  'wann-am-im-um-auf-bei',
  'was-fuer-ein',
  'wo-wohin-woher',
  'wunschsaetze',
  'wunschsaetze-genauer',
  'zahlwoerter',
  'zustandspassiv',
  'zustandspassiv-genauer',
  'zweiteilige-praepositionen',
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
