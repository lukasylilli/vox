// FILE: lib/features/positionsverben/controllers/positionsverben_controller.dart
// PURPOSE: Deck ⑨ Positionsverben (Lukas 2026-12-21, «۴ص») — die Karten des
//          VOX-Buchs «positionsverben» (assets/buecher/buecher.json); eigene
//          Deck-Daten gibt es nicht (Prinzip 9: die Zeile IST die Wortkarte).
//          Nur für die globale Suche; die Liste ist Wortschatz mit Filter.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../wortschatz/controllers/wortschatz_filter_controller.dart'
    show voxBuecherProvider;

/// id des VOX-Buchs (assets/buecher/buecher.json).
const positionBuch = 'positionsverben';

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

