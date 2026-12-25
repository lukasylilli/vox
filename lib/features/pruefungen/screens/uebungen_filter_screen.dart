// FILE: lib/features/pruefungen/screens/uebungen_filter_screen.dart
// PHASE: Übungen — eine Sammlung, vier Orte (Lukas 2026-12-17); Filter
//        Lukas 2026-12-25 (docs/zukunft/STRUKTUR_GRAMMATIK_UEBUNGEN.md)
// PURPOSE: Filterseite von Prüfungen::Übungen (core/widgets/filter_seite.dart):
//          Niveau · Thema · Lektion · Übungsart · Prüfung · Bereich (mit
//          jedem Deck) · Antwortform, jeder Knopf mit seiner Zahl (0 ⇒
//          blass). Jede Änderung gilt sofort.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_l10n.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/filter_accordion.dart';
import '../../../core/widgets/filter_seite.dart';
import '../../grammatik/models/grammar_catalog.dart' show pruefungNamen;
import '../../vokabular/controllers/vokabular_controller.dart';
import '../controllers/feste_uebungen_controller.dart';
import '../controllers/uebungen_controller.dart';
import '../data/uebung_einordnung.dart';
import '../data/uebungen_katalog.dart';
import 'uebungen_screen.dart' show UebungenNamen, uebungTextVon;

class UebungenFilterScreen extends ConsumerWidget {
  const UebungenFilterScreen({super.key, this.suche = ''});

  /// Suche der Liste (klein) — damit die Zahlen genau zur Liste passen.
  final String suche;

  static String titel(UebungenBereich b) => switch (b) {
        UebungenBereich.niveau => 'Niveau',
        UebungenBereich.thema => 'uebungen_filter_thema',
        UebungenBereich.lektion => 'Lektion',
        UebungenBereich.art => 'uebungen_filter_art',
        UebungenBereich.pruefung => 'uebungen_filter_pruefung',
        UebungenBereich.bereich => 'uebungen_filter_bereich',
        UebungenBereich.form => 'uebungen_filter_form',
        UebungenBereich.grammatik => 'uebungen_filter_grammatik',
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final k = ref.watch(uebungenKatalogProvider).valueOrNull;
    final byId = ref.watch(vokabIndexByIdProvider).valueOrNull ??
        const <String, Map<String, dynamic>>{};
    final namen = UebungenNamen.von(ref);
    final filter = ref.watch(uebungenFilterProvider);
    final notifier = ref.read(uebungenFilterProvider.notifier);
    final fest = ref.watch(festeUebungenProvider).valueOrNull ?? const {};
    final textVon = uebungTextVon(byId, namen.grammatik, fest);

    List<String> werte(UebungenBereich b) => switch (b) {
          UebungenBereich.niveau => const ['a1', 'a2', 'b1', 'b2', 'c1', 'c2'],
          UebungenBereich.thema => [for (final t in namen.themen) t.id],
          UebungenBereich.lektion => [
              for (var i = 1;
                  i <= (k?.lektionenMax(filter.niveaus, filter.decks) ?? 0);
                  i++)
                '$i',
            ],
          UebungenBereich.art => k?.arten ?? const [],
          UebungenBereich.pruefung => pruefungNamen.keys.toList(),
          UebungenBereich.bereich => [
              bereichGrammatik,
              bereichAuswendig,
              bereichWoerter,
              for (final d in namen.decks) bereichDeck(d.id),
            ],
          UebungenBereich.form => [for (final f in UebungForm.values) f.name],
          UebungenBereich.grammatik => const [],
        };

    final zahlen = k == null
        ? null
        : uebungenAnzahlen(k, filter, suche: suche, textVon: textVon);
    final gesamt = k == null
        ? null
        : uebungenFiltern(k, filter, suche: suche, textVon: textVon).length;

    return FilterSeite(
      name: 'uebungen',
      laedt: k == null,
      onAlleLoeschen: filter.istLeer ? null : notifier.allesLoeschen,
      anzeigen: gesamt == null
          ? AppL10n.t(context, 'filter_show')
          : AppL10n.tf(context, 'uebungen_anzeigen_n',
              {'n': Formatters.digits(gesamt)}),
      drawer: [
        for (final b in UebungenBereich.drawer)
          FilterDrawer(
            id: b.name,
            label: titel(b),
            // Thema, Lektion, Übungsart haben viele Knöpfe ⇒ zu.
            offen: b == UebungenBereich.niveau,
            selected: filter.werte(b),
            onToggle: (w) => notifier.umschalten(b, w),
            options: [
              for (final w in werte(b))
                FilterOption(
                  value: w,
                  label: namen.beschriftung(context, b, w),
                  uebersetzen: false,
                  anzahl: zahlen?[b]?[w] ?? 0,
                ),
            ],
          ),
      ],
    );
  }
}
