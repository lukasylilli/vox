// FILE: lib/features/auswendiglernen/data/deck_karten.dart
// PHASE: Wortschatz 4ح Stufe 3 — Mutterkarte (Prinzip 9, Lukas 2026-12-06)
// PURPOSE: Reihenfolge der Zeilen eines Auswendiglernen-Decks: zu jeder
//          Karte zuerst (einmal) ihre Mutterkarte, dann die Karte — in der
//          Reihenfolge des Decks. Fehlt eine id im Index, fällt sie still
//          weg (der Wortindex-Bau und test/vox_buecher_test.dart verhindern
//          das). Mit [deck]: vor der Mutter steht die Zusammenfassungskarte
//          dieses Decks (Lukas 2026-12-06). Rein — test/deck_karten_test.dart.
List<Map<String, dynamic>> deckZeilen(
  Iterable<String> kartenIds,
  Map<String, Map<String, dynamic>> byId, {
  String? deck,
}) {
  // Karte → Zusammenfassungskarte(n) des Decks (eine je Wort; Deck ③:
  // mehrere Satzkarten je Verb, in id-Reihenfolge).
  final zusammen = <String, List<Map<String, dynamic>>>{};
  if (deck != null) {
    for (final e in byId.values) {
      final z = e['zusammenfassung'];
      if (z is! Map || z['deck'] != deck) continue;
      for (final k in (z['karten'] as List?) ?? const []) {
        zusammen.putIfAbsent(k as String, () => []).add(e);
      }
    }
    for (final l in zusammen.values) {
      l.sort((a, b) => '${a['id']}'.compareTo('${b['id']}'));
    }
  }
  final gezeigt = <String>{};
  final aus = <Map<String, dynamic>>[];
  void dazu(Map<String, dynamic>? e) {
    if (e == null) return;
    if (gezeigt.add(e['id'] as String? ?? '')) aus.add(e);
  }

  for (final id in kartenIds) {
    final karte = byId[id];
    if (karte == null) continue;
    for (final z in zusammen[id] ?? const <Map<String, dynamic>>[]) {
      dazu(z);
    }
    dazu(byId[karte['uebersicht_id'] as String? ?? '']);
    dazu(karte);
  }
  return aus;
}
