// FILE: lib/features/leitner/data/lektion_pruefung.dart
// PHASE: X.5 — Entscheidung 8c (Lukas 2026-12-07, docs/zukunft/UEBUNGEN.md)
// PURPOSE: Prüfung nach Lektionen für die Buch-Decks (Auswendiglernen):
//          · Lektion = 20 Karten des Buch-Decks in Deck-Reihenfolge
//            (Lukas: «ب ۲۰ کلمه»); nur Karten mit mindestens einer Übung.
//          · Fragen = dieselben Fragen wie Übungen/Leitner (alle Übungen, die
//            zu einer Karte passen) — in der Prüfung immer als Auswahl.
//          · 30 Sekunden je Frage; nur als Ganzes: wer abbricht, für den
//            wird nichts gespeichert. Ergebnis = nur Punkte (Selbstlernen),
//            der Leitner/die Fächer bleiben unberührt.
//
// ⚠️ Reines Dart (kein Flutter) — testbar ohne Widgets.
//
// SPEICHERN: als [PruefungsErgebnis] mit art = [pruefungsArtLektion] und
// niveau = [lektionsSchluessel] (Buch-Deck + Lektionsnummer). Das Feld
// `niveau` trägt hier die Lektion — so bleibt der Sicherungs-Vertrag
// unverändert (ältere App-Fassungen lesen und behalten den Eintrag).
import 'dart:math';

import 'uebung_fragen.dart';

/// Testart einer Lektionsprüfung — nie umbenennen.
const String pruefungsArtLektion = 'lektion';

/// Karten je Lektion (Lukas 2026-12-07).
const int lektionGroesse = 20;

/// Sekunden je Frage (Lukas 2026-12-07).
const int lektionSekundenJeFrage = 30;

/// Teilt die Karten eines Buch-Decks in Lektionen zu je [lektionGroesse]
/// (die letzte darf kürzer sein). Reihenfolge bleibt erhalten.
List<List<String>> lektionenBilden(List<String> karten) => [
      for (var i = 0; i < karten.length; i += lektionGroesse)
        karten.sublist(i, min(i + lektionGroesse, karten.length)),
    ];

/// Schlüssel einer Lektion: `<buchDeckId>#<nummer>` (Nummer ab 1).
String lektionsSchluessel(String buchDeckId, int nummer) =>
    '$buchDeckId#$nummer';

/// Gegenstück zu [lektionsSchluessel]; null bei fremden Werten.
({String buchDeckId, int nummer})? lektionAusSchluessel(String? s) {
  if (s == null) return null;
  final i = s.lastIndexOf('#');
  if (i <= 0) return null;
  final n = int.tryParse(s.substring(i + 1));
  if (n == null || n < 1) return null;
  return (buchDeckId: s.substring(0, i), nummer: n);
}

/// Hat die Karte mindestens eine Übungsfrage? (Nur solche kommen in
/// Lektionen.)
bool hatUebung(String id, Map<String, Map<String, dynamic>> byId) {
  final e = byId[id];
  if (e == null) return false;
  return uebungenNeu
      .where((u) => !uebungenAufdecken.contains(u))
      .any((u) => uebungPasst(u, e, byId));
}

/// Alle Prüfungsfragen einer Lektion: je Karte jede passende Übung (Auswahl,
/// getippt oder Bausteine — wie die Übung es vorgibt), gemischt. Ablenker kommen aus den Karten der Lektion.
List<UebungFrage> lektionsFragen(
  List<String> karten,
  Map<String, Map<String, dynamic>> byId, {
  Random? zufall,
}) {
  final r = zufall ?? Random();
  final pool = [for (final id in karten) ?byId[id]];
  final fragen = <UebungFrage>[];
  for (final id in karten) {
    final e = byId[id];
    if (e == null) continue;
    for (final u in uebungenNeu) {
      final f =
          uebungFrage(u, e, byId, schreiben: false, zufall: r, pool: pool);
      // Prüfung = Auswahl, außer die Übung ist immer getippt (Antwort
      // stünde sonst sichtbar in der Auswahl — Lukas 2026-12-07) oder
      // wird mit Bausteinen gelegt.
      // Aufdecken (selbst bewertet) ist keine Prüfungsfrage.
      if (f != null && !f.aufdecken) fragen.add(f);
    }
  }
  return fragen..shuffle(r);
}
