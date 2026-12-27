// FILE: lib/features/grammatik/controllers/grammatik_pruefung_controller.dart
// PURPOSE: Die Grammatikprüfungen (Lukas 2026-12-25): je Lektion genau eine,
//          Fragen = ALLE Übungen dieser Lektion aus der einen Quelle
//          (grammatikAlleUebungenProvider, dieselben wie Prüfungen › Übungen)
//          und nichts anderes. Es gibt keine eigenen Prüfungsdaten: eine
//          geänderte oder neue Übung ist von selbst in der Prüfung.
import 'dart:math' show min;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/backup/pruefungs_ergebnis.dart';
import '../../pruefungen/data/pruefungs_schlagwoerter.dart';
import '../models/grammar_catalog.dart';
import '../models/grammatik_uebung.dart';
import 'grammar_catalog_controller.dart';
import 'grammatik_lektion_controller.dart';

/// Eine Grammatikprüfung: Lektion (Katalog) und ihre Fragen.
typedef GrammatikPruefung = ({
  KatalogEintrag lektion,
  List<GrammatikUebung> fragen,
});

/// slug → Prüfung, in der Reihenfolge des Katalogs (Niveau, Ordner,
/// Nummer).
/// Lektionen ohne Übung haben keine Prüfung.
final grammatikPruefungenProvider =
    FutureProvider<Map<String, GrammatikPruefung>>((ref) async {
  final katalog = await ref.watch(grammatikKatalogProvider.future);
  final alle = await ref.watch(grammatikAlleUebungenProvider.future);
  final je = <String, List<GrammatikUebung>>{};
  for (final u in alle.values) {
    (je[u.lektionSlug] ??= []).add(u);
  }
  return {
    for (final e in katalog.eintraege)
      if (je[e.slug] case final fragen?) e.slug: (lektion: e, fragen: fragen),
  };
});

/// Ein Niveau-Test in Prüfungen: Zahl der Fragen, Grenze, Schlagwörter.
typedef NiveauPruefung = ({
  int fragen,
  int quoteProzent,
  PruefungsSchlagwoerter schlagwoerter,
});

/// Niveau (`a1`…`c2`) → Niveau-Test, von leicht nach schwer. Niveaus ohne
/// Fragen fehlen.
final niveauPruefungenProvider =
    FutureProvider<Map<String, NiveauPruefung>>((ref) async {
  final test = await ref.watch(grammatikNiveauTestProvider.future);
  if (test == null) return const {};
  final katalog = await ref.watch(grammatikKatalogProvider.future);
  final lektionen = await ref.watch(grammatikLektionenProvider.future);
  final uebungen = await ref.watch(grammatikUebungenProvider.future);
  return {
    for (final n in test.niveaus)
      if (test.vorrat(n, lektionen, uebungen) case final vorrat
          when vorrat.isNotEmpty)
        n.toLowerCase(): (
          fragen: min(test.fragenProNiveau, vorrat.length),
          quoteProzent: test.quoteProzent,
          schlagwoerter: test.schlagwoerter(n, vorrat, katalog),
        ),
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
