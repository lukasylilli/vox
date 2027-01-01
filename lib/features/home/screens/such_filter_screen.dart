// FILE: lib/features/home/screens/such_filter_screen.dart
// PHASE: Suchleiste der Startseite (Lukas 2027-01-01)
// PURPOSE: Filterseite der globalen Suche (core/widgets/filter_seite.dart):
//          Niveau und Bereich. Geöffnet von der Suchleiste der Startseite
//          (noch ohne Suche, dann ohne Zahlen) und von den Ergebnissen (mit
//          Suche: jeder Knopf mit Zahl).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_l10n.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/filter_accordion.dart';
import '../../../core/widgets/filter_seite.dart';
import '../../wortschatz/controllers/wortschatz_filter_controller.dart';
import '../../wortschatz/data/wortschatz_filter.dart';
import '../controllers/search_controller.dart';
import '../data/such_filter.dart';
import '../data/such_index.dart';

/// Beschriftung eines Filterwerts (Knopf und Chip).
String suchFilterBeschriftung(
        BuildContext context, SuchFilterArt art, String wert) =>
    switch (art) {
      SuchFilterArt.niveau => wert.toUpperCase(),
      SuchFilterArt.bereich => wert == suchWoerter
          ? AppL10n.t(context, 'such_gruppe_woerter')
          : SuchBereich.values.asNameMap()[wert]?.titel ?? wert,
    };

class SuchFilterScreen extends ConsumerWidget {
  const SuchFilterScreen({super.key, this.suche = ''});

  /// Laufende Suche; leer = von der Startseite.
  final String suche;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(suchFilterProvider);
    final notifier = ref.read(suchFilterProvider.notifier);
    final index = ref.watch(suchIndexProvider);

    // Nur Bereiche, in denen es überhaupt etwas gibt.
    final vorhanden = {
      for (final e in index.valueOrNull ?? const <SuchEintrag>[]) e.bereich,
    };
    final bereiche = [
      suchWoerter,
      for (final b in SuchBereich.values)
        if (b == SuchBereich.leitner || vorhanden.contains(b)) b.name,
    ];

    final q = suche.trim();
    Map<SuchFilterArt, Map<String, int>>? zahlen;
    int? gesamt;
    if (q.isNotEmpty) {
      final basis = wortschatzBasisLesen(ref, q);
      final gruppen = ref.watch(suchGruppenProvider(q)).valueOrNull;
      if (basis != null && gruppen != null) {
        final jeNiveau = wortschatzAnzahlJeWert(
            basis, WortschatzFilter.leer, FilterBereich.niveau);
        final alle = wortschatzAnzahl(basis, WortschatzFilter.leer);
        zahlen = {
          for (final a in SuchFilterArt.values)
            a: suchAnzahlen(gruppen, filter, a,
                woerterJeNiveau: jeNiveau, woerterGesamt: alle),
        };
        gesamt = zahlen[SuchFilterArt.bereich]!
            .entries
            .where((e) => filter.bereichPasst(e.key))
            .fold<int>(0, (n, e) => n + e.value);
      }
    }

    FilterDrawer drawer(SuchFilterArt a, String label, List<String> werte) =>
        FilterDrawer(
          id: a.name,
          label: label,
          offen: true,
          selected: filter.werte(a),
          onToggle: (w) => notifier.umschalten(a, w),
          options: [
            for (final w in werte)
              FilterOption(
                value: w,
                label: suchFilterBeschriftung(context, a, w),
                uebersetzen: false,
                anzahl: zahlen == null ? null : zahlen[a]![w] ?? 0,
              ),
          ],
        );

    return FilterSeite(
      name: 'suche',
      laedt: index.isLoading && !index.hasValue,
      onAlleLoeschen: filter.istLeer ? null : notifier.allesLoeschen,
      anzeigen: gesamt == null
          ? AppL10n.t(context, 'such_filter_anwenden')
          : AppL10n.tf(context, 'such_anzeigen_n',
              {'n': Formatters.digits(gesamt)}),
      drawer: [
        drawer(SuchFilterArt.niveau, 'Niveau', wortschatzNiveaus),
        drawer(SuchFilterArt.bereich, 'such_filter_bereich', bereiche),
      ],
    );
  }
}
