// FILE: lib/features/grammatik/screens/grammatik_filter_screen.dart
// PHASE: Struktur Grammatik/Übungen, Stufe 1 (Lukas 2026-12-25)
// PURPOSE: Filterseite des Bereichs Grammatik (core/widgets/filter_seite.dart):
//          oben, wie die Ordner liegen ([GrammatikAnsicht]; Lukas
//          2026-12-25: alles auf EINER Seite hinter dem Filterknopf), dann
//          Niveau · Thema · Lektion · Deck · Prüfung, jeder Knopf mit Zahl.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_l10n.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/filter_accordion.dart';
import '../../../core/widgets/filter_seite.dart';
import '../../auswendiglernen/data/auswendig_decks.dart';
import '../controllers/grammar_catalog_controller.dart';
import '../models/grammar_catalog.dart';
import '../models/grammatik_filter.dart';
import '../models/grammatik_ordner.dart';

/// Beschriftung eines Filterwerts (Knopf und Chip). [chip]: mit «Deck», wo
/// ein Deck wie ein Thema heißt (Konnektoren).
String grammatikBeschriftung(
        GrammatikKatalog? k, GrammatikBereich b, String wert,
        {bool chip = false}) =>
    switch (b) {
      GrammatikBereich.niveau => wert.toUpperCase(),
      GrammatikBereich.thema =>
        k?.schlagwoerter.where((s) => s.id == wert).firstOrNull?.de ?? wert,
      GrammatikBereich.lektion => 'Lektion $wert',
      GrammatikBereich.deck => '${chip ? 'Deck: ' : ''}${_deckName(wert)}',
      GrammatikBereich.pruefung => pruefungNamen[wert] ?? wert,
    };

String _deckName(String id) =>
    [...lernDecks, ...pruefungsDecks]
        .where((d) => d.thema == id)
        .firstOrNull
        ?.titleDe ??
    id;

class GrammatikFilterScreen extends ConsumerWidget {
  const GrammatikFilterScreen({super.key, this.suche = ''});

  /// Suche der Startseite (klein) — damit die Zahlen zur Liste passen.
  final String suche;

  static const _ansichten = {
    GrammatikAnsicht.thema: 'Thema › Niveau',
    GrammatikAnsicht.niveau: 'Niveau › Thema',
    GrammatikAnsicht.lektionen: 'Lektionen',
    GrammatikAnsicht.satzglieder: 'Satzglieder',
    GrammatikAnsicht.alphabetisch: 'A–Z',
  };

  static String _titel(GrammatikBereich b) => switch (b) {
        GrammatikBereich.niveau => 'Niveau',
        GrammatikBereich.thema => 'uebungen_filter_thema',
        GrammatikBereich.lektion => 'Lektion',
        GrammatikBereich.deck => 'filter_deck',
        GrammatikBereich.pruefung => 'uebungen_filter_pruefung',
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final k = ref.watch(grammatikKatalogProvider).valueOrNull;
    final filter = ref.watch(grammatikFilterProvider);
    final notifier = ref.read(grammatikFilterProvider.notifier);
    final ansicht = ref.watch(grammatikAnsichtProvider);

    List<String> werte(GrammatikKatalog k, GrammatikBereich b) => switch (b) {
          GrammatikBereich.niveau => const ['a1', 'a2', 'b1', 'b2', 'c1', 'c2'],
          GrammatikBereich.thema => [for (final s in k.schlagwoerter) s.id],
          GrammatikBereich.lektion => [
              for (var i = 1;
                  i <= k.eintraege.fold(0, (m, e) => e.nummer > m ? e.nummer : m);
                  i++)
                '$i',
            ],
          GrammatikBereich.deck => [for (final d in k.decks) d.id],
          GrammatikBereich.pruefung => pruefungNamen.keys.toList(),
        };

    return FilterSeite(
      name: 'grammatik',
      laedt: k == null,
      onAlleLoeschen: filter.istLeer ? null : notifier.allesLoeschen,
      anzeigen: k == null
          ? AppL10n.t(context, 'filter_show')
          : AppL10n.tf(context, 'grammatik_anzeigen_n', {
              'n': Formatters.digits(
                  grammatikFiltern(k, filter, suche: suche).length),
            }),
      drawer: [
        FilterDrawer(
          id: 'ansicht',
          label: 'grammatik_ansicht',
          selected: {ansicht.name}, // immer genau eine, darum immer offen
          onToggle: (w) => ref
              .read(grammatikAnsichtProvider.notifier)
              .set(GrammatikAnsicht.values.byName(w)),
          options: [
            for (final MapEntry(key: a, value: name) in _ansichten.entries)
              FilterOption(value: a.name, label: name, uebersetzen: false),
          ],
        ),
        if (k != null)
          for (final b in GrammatikBereich.values)
            FilterDrawer(
              id: b.name,
              label: _titel(b),
              selected: filter.werte(b),
              onToggle: (w) => notifier.umschalten(b, w),
              options: [
                for (final MapEntry(key: w, value: n) in {
                  for (final w in werte(k, b)) w: 0,
                  ...grammatikAnzahlen(k, filter, b, suche: suche),
                }.entries)
                  FilterOption(
                    value: w,
                    label: grammatikBeschriftung(k, b, w),
                    uebersetzen: false,
                    anzahl: n,
                  ),
              ],
            ),
      ],
    );
  }
}
