// FILE: lib/features/pruefungen/controllers/uebungen_controller.dart
// PHASE: Übungen — eine Sammlung, vier Orte (Lukas 2026-12-17)
// PURPOSE: Provider für Prüfungen::Übungen: die Sammlung
//          (data/uebungen_katalog.dart) und die gewählten Filter.
//          Die Filter gelten für die Seite; ein Link aus Auswendiglernen oder
//          Grammatik setzt sie neu (nur das Thema, z. B. konnektoren).
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../grammatik/controllers/grammatik_lektion_controller.dart'
    show grammatikAlleUebungenProvider, grammatikLektionenProvider;
import '../../leitner/controllers/leitner_controller.dart'
    show standardDecksProvider;
import '../../vokabular/controllers/vokabular_controller.dart';
import '../../wortschatz/controllers/wortschatz_filter_controller.dart'
    show voxBuecherProvider;
import '../data/uebungen_katalog.dart';

/// Die Sammlung aller Übungen — dieselben Lektionen wie die Leitner-Decks
/// «Übungen › Niveau › Lektion» — plus die Übungen der Grammatik-Lektionen
/// (Stufe 2, 2026-12-17).
final uebungenKatalogProvider = FutureProvider<UebungenKatalog>((ref) async {
  final std = await ref.watch(standardDecksProvider.future);
  final byId = await ref.watch(vokabIndexByIdProvider.future);
  final buecher = await ref.watch(voxBuecherProvider.future);
  final lektionen = await ref.watch(grammatikLektionenProvider.future);
  final grammatik = await ref.watch(grammatikAlleUebungenProvider.future);
  return uebungenKatalogBerechnen(
    std: std,
    byId: byId,
    buecher: [for (final b in buecher) (id: b.id, name: b.name, woerter: b.karten)],
    grammatik: [
      for (final u in grammatik.values)
        if (lektionen[u.lektionSlug]?.levels.firstOrNull case final n?)
          (
            schluessel: u.schluessel,
            lektion: u.lektionSlug,
            art: u.art.name,
            niveau: n.toLowerCase(),
          ),
    ],
  );
});

/// Grammatik-Lektionen mit Übungen (Filter «Grammatik»), mit Titel.
final uebungenGrammatikThemenProvider =
    FutureProvider<List<({String id, String name})>>((ref) async {
  final k = await ref.watch(uebungenKatalogProvider.future);
  final lektionen = await ref.watch(grammatikLektionenProvider.future);
  return [
    for (final slug in k.grammatikLektionen)
      (id: slug, name: lektionen[slug]?.titleDe ?? slug),
  ];
});

/// Buch-Themen in der Reihenfolge von buecher.json, mit Namen.
final uebungenThemenProvider =
    FutureProvider<List<({String id, String name})>>((ref) async {
  final k = await ref.watch(uebungenKatalogProvider.future);
  final buecher = await ref.watch(voxBuecherProvider.future);
  final name = {for (final b in buecher) b.id: b.name};
  return [
    for (final id in k.themen([for (final b in buecher) b.id]))
      (id: id, name: name[id] ?? id),
  ];
});

class UebungenFilterNotifier extends StateNotifier<UebungenFilter> {
  UebungenFilterNotifier() : super(UebungenFilter.leer);

  void umschalten(UebungenBereich b, String wert) =>
      state = state.umschalten(b, wert);

  void entfernen(UebungenBereich b, String wert) =>
      state = state.mit(b, {...state.werte(b)}..remove(wert));

  void allesLoeschen() => state = UebungenFilter.leer;

  /// Link aus Auswendiglernen/Grammatik: nur dieses Thema.
  void nurThema(String thema) => state = UebungenFilter(themen: {thema});

  /// Link aus einer Grammatik-Lektion: nur ihre Übungen.
  void nurGrammatik(String slug) => state = UebungenFilter(grammatik: {slug});
}

final uebungenFilterProvider =
    StateNotifierProvider<UebungenFilterNotifier, UebungenFilter>(
        (ref) => UebungenFilterNotifier());
