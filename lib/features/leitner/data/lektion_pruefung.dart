// FILE: lib/features/leitner/data/lektion_pruefung.dart
// PHASE: X.5 — Entscheidung 8c (Lukas 2026-12-07, docs/zukunft/UEBUNGEN.md)
// PURPOSE: Prüfung nach Lektionen für die Buch-Decks (Auswendiglernen):
//          · ZUERST das Niveau, dann die Lektion (Lukas 2026-12-24): jede
//            Lektion hat nur Karten EINES Niveaus, die Nummern beginnen in
//            jedem Niveau bei 1.
//          · Lektion = 20 Karten in Deck-Reihenfolge (Lukas: «ب ۲۰ کلمه»);
//            nur Karten mit mindestens einer Übung.
//          · Fragen = dieselben Fragen wie Übungen/Leitner (alle Übungen, die
//            zu einer Karte passen) — in der Prüfung immer als Auswahl.
//          · 30 Sekunden je Frage; nur als Ganzes: wer abbricht, für den
//            wird nichts gespeichert. Ergebnis = nur Punkte (Selbstlernen),
//            der Leitner/die Fächer bleiben unberührt.
//
// ⚠️ Reines Dart (kein Flutter) — testbar ohne Widgets.
//
// SPEICHERN: als [PruefungsErgebnis] mit art = [pruefungsArtLektion] und
// niveau = [lektionsSchluessel] (Buch-Deck + Niveau + Lektionsnummer). Das
// Feld `niveau` trägt hier die Lektion — so bleibt der Sicherungs-Vertrag
// unverändert (ältere App-Fassungen lesen und behalten den Eintrag).
// Ergebnisse bis 2026-12-24 haben einen Schlüssel OHNE Niveau (alte
// Einteilung): sie bleiben für immer in Selbstlernen lesbar, zählen aber
// nicht für die neuen Lektionen (andere Karten).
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

/// Reihenfolge der Niveau-Ordner.
const List<String> lektionNiveaus = ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'];

/// Lektionen je Niveau, in der Ordnung [lektionNiveaus]; leere Niveaus
/// fehlen. Karten ohne gültiges Niveau stehen unter '' ganz am Ende — nie
/// still weglassen.
Map<String, List<List<String>>> lektionenJeNiveau(
  List<String> karten,
  String? Function(String id) niveauVon,
) {
  final je = <String, List<String>>{};
  for (final id in karten) {
    final n = niveauVon(id)?.toUpperCase();
    (je[lektionNiveaus.contains(n) ? n! : ''] ??= []).add(id);
  }
  return {
    for (final n in [...lektionNiveaus, ''])
      if (je[n] case final k?) n: lektionenBilden(k),
  };
}

/// Schlüssel einer Lektion: `<buchDeckId>@<Niveau>#<nummer>` (Nummer ab 1 in
/// jedem Niveau) — nie ändern, sonst verwaisen Ergebnisse.
String lektionsSchluessel(String buchDeckId, String niveau, int nummer) =>
    '$buchDeckId@$niveau#$nummer';

/// Gegenstück zu [lektionsSchluessel]; null bei fremden Werten.
/// `niveau == null` ⇒ alte Einteilung (bis 2026-12-24).
({String buchDeckId, String? niveau, int nummer})? lektionAusSchluessel(
    String? s) {
  if (s == null) return null;
  final i = s.lastIndexOf('#');
  if (i <= 0) return null;
  final n = int.tryParse(s.substring(i + 1));
  if (n == null || n < 1) return null;
  final vorne = s.substring(0, i);
  final j = vorne.lastIndexOf('@');
  return j <= 0
      ? (buchDeckId: vorne, niveau: null, nummer: n)
      : (
          buchDeckId: vorne.substring(0, j),
          niveau: vorne.substring(j + 1),
          nummer: n
        );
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

/// Alle Prüfungsfragen einer Lektion: je Karte jede passende Übung — genau
/// die feste Übungskarte ([uebungKarte]), nur die Reihenfolge gemischt.
List<UebungFrage> lektionsFragen(
  List<String> karten,
  Map<String, Map<String, dynamic>> byId, {
  Random? zufall,
}) {
  final r = zufall ?? Random();
  final fragen = <UebungFrage>[];
  for (final id in karten) {
    final e = byId[id];
    if (e == null) continue;
    for (final u in uebungenNeu) {
      // Dieselbe Karte wie überall (feste Form, Lukas 2026-12-17).
      // Aufdecken (selbst bewertet) ist keine Prüfungsfrage.
      final f = uebungKarte(u, e, byId);
      if (f != null && !f.aufdecken) fragen.add(f);
    }
  }
  return fragen..shuffle(r);
}
