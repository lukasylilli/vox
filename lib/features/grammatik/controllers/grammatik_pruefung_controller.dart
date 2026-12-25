// FILE: lib/features/grammatik/controllers/grammatik_pruefung_controller.dart
// PURPOSE: Die Grammatikprüfungen (Lukas 2026-12-25): je Lektion genau eine,
//          Fragen = ALLE Übungen dieser Lektion aus der einen Quelle
//          (grammatikAlleUebungenProvider, dieselben wie Prüfungen › Übungen)
//          und nichts anderes. Es gibt keine eigenen Prüfungsdaten: eine
//          geänderte oder neue Übung ist von selbst in der Prüfung.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/backup/pruefungs_ergebnis.dart';
import '../models/grammar_catalog.dart';
import '../models/grammatik_uebung.dart';
import 'grammar_catalog_controller.dart';
import 'grammatik_lektion_controller.dart';

/// Eine Grammatikprüfung: Lektion (Katalog) und ihre Fragen.
typedef GrammatikPruefung = ({
  KatalogEintrag lektion,
  List<GrammatikUebung> fragen,
});

/// slug → Prüfung, in der Reihenfolge des Katalogs (Niveau, Nummer).
/// Lektionen ohne Übung haben keine Prüfung.
final grammatikPruefungenProvider =
    FutureProvider<Map<String, GrammatikPruefung>>((ref) async {
  final katalog = await ref.watch(grammatikKatalogProvider.future);
  final alle = await ref.watch(grammatikAlleUebungenProvider.future);
  final je = <String, List<GrammatikUebung>>{};
  for (final u in alle.values) {
    (je[u.lektionSlug] ??= []).add(u);
  }
  final lektionen = [
    for (final e in katalog.eintraege)
      if (je.containsKey(e.slug)) e,
  ]..sort((a, b) {
      final n = a.niveau.compareTo(b.niveau);
      return n != 0 ? n : a.nummer.compareTo(b.nummer);
    });
  return {
    for (final e in lektionen) e.slug: (lektion: e, fragen: je[e.slug]!),
  };
});

/// slug → bestes Ergebnis (0…1).
Map<String, double> besteGrammatikErgebnisse(
    Iterable<PruefungsErgebnis> ergebnisse) {
  final beste = <String, double>{};
  for (final e in ergebnisse) {
    final s = e.niveau;
    if (e.art != pruefungsArtGrammatikLektion || s == null) continue;
    if (e.anteil >= (beste[s] ?? 0)) beste[s] = e.anteil;
  }
  return beste;
}
