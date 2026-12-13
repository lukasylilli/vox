// FILE: lib/core/leitner/uebungen_gesamt.dart
// PHASE: X.5 — Wunsch Lukas 2026-12-10 (docs/zukunft/UEBUNGEN.md, Entscheidung 8c)
// PURPOSE: GESAMTLIMIT aller Übungen eines Mutter-Decks. Jede Übung hat ihr
//          eigenes Tageslimit (uebung_limits.dart, unverändert); dazu
//          begrenzt eine Zahl ALLE Übungen eines Decks der obersten Ebene
//          zusammen — wie im Leitner jedes Deck sein Limit hat und das
//          Mutter-Deck eine Zahl für alle Subdecks.
//          Standard: 5 neue + 25 Wiederholungen am Tag (Lukas 2026-12-10).
//
// Regeln:
//   · gezählt werden alle Übungen außer «Bedeutung» (das ist der Leitner
//     selbst mit seinen Deck-Limits);
//   · heute schon begonnene/wiederholte Karten JEDER Übung zählen gegen das
//     Gesamtlimit des Mutter-Decks (auch wenn in einem Subdeck geübt);
//   · übt man ein Subdeck, gilt das Gesamtlimit seines Mutter-Decks;
//   · mehrere Übungen zusammen: abwechselnd aus jeder Übung (Reißverschluss),
//     sonst füllte die erste Übung das ganze Limit;
//   · fällige Karten derselben Übung bleiben in ihrer Reihenfolge (am
//     längsten überfällig zuerst — so liefert sie DeckRechner).
//
// Rein (ohne Flutter, ohne Datenbank).
import 'deck_sitzung.dart';

/// Eine Karte einer Übung.
typedef UebungKarte = ({String uebung, String wort});

/// Gesamtlimit eines Mutter-Decks.
typedef GesamtLimit = ({int neu, int wiederholung});

/// Heute zu übende Karten der Übungen in [rechner] (Übung ⇒ ihre Rechnung)
/// — für [deckId] samt Subdecks oder (null) alle Decks — nach den Limits je
/// Übung UND dem Gesamtlimit des Mutter-Decks ([limitVon]).
/// [nur]: nur Karten dieser Übungen (z. B. eine einzelne Übung) — gezählt
/// gegen das Gesamtlimit wird trotzdem, was heute in ALLEN Übungen in
/// [rechner] geübt wurde.
List<UebungKarte> uebungenGesamtSitzung({
  required Map<String, DeckRechner> rechner,
  required String? deckId,
  required GesamtLimit Function(String mutterDeck) limitVon,
  Set<String>? nur,
}) {
  if (rechner.isEmpty) return const [];
  final irgendeiner = rechner.values.first;
  final ziele = <(String mutter, String deck)>[
    if (deckId == null)
      for (final m in irgendeiner.obersteDecks) (m, m)
    else if (irgendeiner.obersteVon(deckId) case final m?)
      (m, deckId),
  ];
  final aus = <UebungKarte>[];
  final gesehen = <String>{};
  void dazu(UebungKarte k) {
    if (gesehen.add('${k.uebung}|${k.wort}')) aus.add(k);
  }

  for (final (mutter, deck) in ziele) {
    final l = limitVon(mutter);
    var neuFrei = l.neu, wdhFrei = l.wiederholung;
    for (final r in rechner.values) {
      neuFrei -= r.heuteBegonnenZahl(mutter);
      wdhFrei -= r.heuteWiederholtZahl(mutter);
    }
    _reissverschluss([
      for (final MapEntry(key: u, value: r) in rechner.entries)
        if (nur == null || nur.contains(u))
          [for (final w in r.faelligeHeute(deck)) (uebung: u, wort: w)],
    ]).take(wdhFrei < 0 ? 0 : wdhFrei).forEach(dazu);
    _reissverschluss([
      for (final MapEntry(key: u, value: r) in rechner.entries)
        if (nur == null || nur.contains(u))
          [for (final w in r.neueHeute(deck)) (uebung: u, wort: w)],
    ]).take(neuFrei < 0 ? 0 : neuFrei).forEach(dazu);
  }
  return aus;
}

List<T> _reissverschluss<T>(List<List<T>> listen) {
  final aus = <T>[];
  for (var i = 0;; i++) {
    var noch = false;
    for (final l in listen) {
      if (i < l.length) {
        aus.add(l[i]);
        noch = true;
      }
    }
    if (!noch) return aus;
  }
}
