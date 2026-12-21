// FILE: lib/features/positionsverben/controllers/positionsverben_controller.dart
// PURPOSE: Deck ⑨ Positionsverben (Lukas 2026-12-21, «۴ص») — die Karten des
//          VOX-Buchs «positionsverben» (assets/buecher/buecher.json); eigene
//          Deck-Daten gibt es nicht (Prinzip 9: die Zeile IST die Wortkarte).
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../leitner/data/standard_decks.dart' show standardDeckPraefix;
import '../../wortschatz/controllers/wortschatz_filter_controller.dart'
    show voxBuecherProvider;

/// id des VOX-Buchs (assets/buecher/buecher.json).
const positionBuch = 'positionsverben';

/// Buch-Deck dieses Auswendiglernen-Decks im Leitner (Prinzip 8).
const positionBuchDeck = '${standardDeckPraefix}buch:$positionBuch';

/// Die Wortkarten des Decks (ohne Satzkarten) — in der Reihenfolge des Buchs.
final positionKartenProvider = FutureProvider<List<String>>((ref) async {
  final buecher = await ref.watch(voxBuecherProvider.future);
  final b = buecher.where((b) => b.id == positionBuch);
  return [
    if (b.isNotEmpty)
      for (final k in b.first.karten)
        if (!k.startsWith('zusammenfassung_')) k,
  ];
});

