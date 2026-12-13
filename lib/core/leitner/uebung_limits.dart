// FILE: lib/core/leitner/uebung_limits.dart
// PHASE: X.5 — Entscheidung 4 + 8b (Lukas 2026-12-06/07, docs/zukunft/UEBUNGEN.md)
// PURPOSE: Tageslimits JE ÜBUNG eines Decks — «neue» und «Wiederholungen»,
//          beide von Hand einstellbar (eigene Einstellungsseite des Decks).
//          Nicht gesetzt (null) ⇒ es gilt das Limit des Decks selbst
//          (`neuProTag` / `wiederholungProTag`), wie bisher.
//
// ⚠️ Reines Dart (kein Flutter, keine Ablage) — benutzt von der Datenbank
//    (Spalte `Decks.uebungLimits`, Text), der Sicherung (`nutzer_zustand.dart`)
//    und der Leitner-Rechnung (`leitner_controller.dart`).
//
// TEXTFORM (Datenbank): JSON `{"<übung>":{"neu":10,"wdh":50}}`, Schlüssel
// sortiert (gleicher Inhalt ⇒ gleicher Text ⇒ kein grundloses Hochladen).
// Leere Einträge fallen weg; keine Einträge ⇒ null. Kaputter Text ⇒ leer
// (eine Einstellung darf nie die App oder die Sicherung zum Absturz bringen).
import 'dart:convert';

/// Schlüssel für das GESAMTLIMIT aller Übungen eines Mutter-Decks (Lukas
/// 2026-12-10): neben dem Limit je Übung ein Limit für alle Übungen
/// zusammen, wie im Leitner jedes Deck sein eigenes Limit hat und das
/// Mutter-Deck zusätzlich eine Zahl für alle Subdecks. Steht in derselben
/// Spalte; nur beim Deck der obersten Ebene gesetzt.
const uebungAlle = '_alle';

/// Standard des Gesamtlimits (Lukas 2026-12-10): 5 neue, 25 Wiederholungen.
const uebungenGesamtNeuStandard = 5;
const uebungenGesamtWdhStandard = 25;

/// Tageslimits einer Übung. null = Limit des Decks.
class UebungLimit {
  const UebungLimit({this.neu, this.wiederholung});

  /// Neue Karten pro Tag.
  final int? neu;

  /// Höchstens so viele fällige Karten pro Tag.
  final int? wiederholung;

  bool get leer => neu == null && wiederholung == null;

  Map<String, dynamic> toJson() => {
        if (neu != null) 'neu': neu,
        if (wiederholung != null) 'wdh': wiederholung,
      };

  static UebungLimit vonJson(Object? j) {
    if (j is! Map) return const UebungLimit();
    int? zahl(Object? v) => v is num && v >= 0 ? v.toInt() : null;
    return UebungLimit(neu: zahl(j['neu']), wiederholung: zahl(j['wdh']));
  }

  @override
  bool operator ==(Object other) =>
      other is UebungLimit &&
      other.neu == neu &&
      other.wiederholung == wiederholung;

  @override
  int get hashCode => Object.hash(neu, wiederholung);
}

/// Limits eines Decks je Übung — ohne leere Einträge.
typedef UebungLimits = Map<String, UebungLimit>;

/// Bereinigt: leere Einträge weg, Schlüssel sortiert.
UebungLimits uebungLimitsBereinigt(UebungLimits l) {
  final schluessel = l.keys.where((k) => !l[k]!.leer).toList()..sort();
  return {for (final k in schluessel) k: l[k]!};
}

/// JSON-Form (Sicherung); null, wenn nichts gesetzt ist.
Map<String, dynamic>? uebungLimitsZuJson(UebungLimits l) {
  final b = uebungLimitsBereinigt(l);
  if (b.isEmpty) return null;
  return {for (final e in b.entries) e.key: e.value.toJson()};
}

/// Aus der JSON-Form; fremde/kaputte Werte ⇒ leer.
UebungLimits uebungLimitsVonJson(Object? j) {
  if (j is! Map) return const {};
  return uebungLimitsBereinigt({
    for (final e in j.entries)
      if (e.key is String) e.key as String: UebungLimit.vonJson(e.value),
  });
}

/// Textform für die Datenbank-Spalte; null, wenn nichts gesetzt ist.
String? uebungLimitsZuText(UebungLimits l) {
  final j = uebungLimitsZuJson(l);
  return j == null ? null : jsonEncode(j);
}

/// Aus der Datenbank-Spalte; null/kaputt ⇒ leer.
UebungLimits uebungLimitsAusText(String? t) {
  if (t == null || t.isEmpty) return const {};
  try {
    return uebungLimitsVonJson(jsonDecode(t));
  } on FormatException {
    return const {};
  }
}
