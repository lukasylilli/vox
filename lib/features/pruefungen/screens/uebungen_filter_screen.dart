// FILE: lib/features/pruefungen/screens/uebungen_filter_screen.dart
// PHASE: Übungen — eine Sammlung, vier Orte (Lukas 2026-12-17)
// PURPOSE: Filterseite von Prüfungen::Übungen — wie die Filterseite von
//          «Alle Wörter» (wortschatz_filter_screen.dart): alle Filter als
//          Drawer untereinander (Niveau · Lektion · Thema · Grammatik · Übungsart), jeder
//          Knopf mit seiner Zahl (0 ⇒ blass), unten «Alle löschen» und
//          «N Übungen anzeigen». Jede Änderung gilt sofort.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_sizes.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/filter_accordion.dart';
import '../../../core/widgets/vox_button.dart';
import '../../vokabular/controllers/vokabular_controller.dart';
import '../controllers/feste_uebungen_controller.dart';
import '../controllers/uebungen_controller.dart';
import '../data/uebungen_katalog.dart';
import 'uebungen_screen.dart' show uebungTextVon, uebungenBeschriftung;

class UebungenFilterScreen extends ConsumerWidget {
  const UebungenFilterScreen({super.key, this.suche = ''});

  /// Suche der Liste (klein) — damit die Zahlen genau zur Liste passen.
  final String suche;

  static String titel(UebungenBereich b) => switch (b) {
        UebungenBereich.niveau => 'Niveau',
        UebungenBereich.lektion => 'Lektion',
        UebungenBereich.thema => 'uebungen_filter_thema',
        UebungenBereich.grammatik => 'uebungen_filter_grammatik',
        UebungenBereich.art => 'uebungen_filter_art',
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final k = ref.watch(uebungenKatalogProvider).valueOrNull;
    final byId = ref.watch(vokabIndexByIdProvider).valueOrNull ??
        const <String, Map<String, dynamic>>{};
    final themen = ref.watch(uebungenThemenProvider).valueOrNull ?? const [];
    final gThemen =
        ref.watch(uebungenGrammatikThemenProvider).valueOrNull ?? const [];
    final filter = ref.watch(uebungenFilterProvider);
    final notifier = ref.read(uebungenFilterProvider.notifier);
    final fest = ref.watch(festeUebungenProvider).valueOrNull ?? const {};
    final textVon = uebungTextVon(byId, gThemen, fest);

    List<String> werte(UebungenBereich b) => switch (b) {
          UebungenBereich.niveau => const ['a1', 'a2', 'b1', 'b2', 'c1', 'c2'],
          UebungenBereich.lektion => [
              for (var i = 1;
                  i <= (k?.lektionenMax(filter.niveaus, filter.themen) ?? 0);
                  i++)
                '$i',
            ],
          UebungenBereich.thema => [for (final t in themen) t.id],
          UebungenBereich.grammatik => [for (final t in gThemen) t.id],
          UebungenBereich.art => k?.arten ?? const [],
        };

    final gesamt = k == null
        ? null
        : uebungenFiltern(k, filter, suche: suche, textVon: textVon).length;

    return Scaffold(
      appBar: AppBar(title: Text(AppL10n.t(context, 'filter_title'))),
      body: k == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(
                  AppSizes.sm, AppSizes.sm, AppSizes.sm, AppSizes.lg),
              children: [
                for (final b in UebungenBereich.values) ...[
                  Builder(builder: (context) {
                    final anzahl = uebungenAnzahlJeWert(k, filter, b,
                        suche: suche, textVon: textVon);
                    return FilterAccordion(
                      key: ValueKey('uebungen_filter_${b.name}'),
                      label: titel(b),
                      // Lektion und Übungsart haben viele Knöpfe ⇒ zu.
                      initiallyExpanded: b == UebungenBereich.niveau ||
                          b == UebungenBereich.thema,
                      selected: filter.werte(b),
                      options: [
                        for (final w in werte(b))
                          FilterOption(
                            value: w,
                            label: uebungenBeschriftung(
                                context, b, w, themen, gThemen),
                            uebersetzen: false,
                            anzahl: anzahl[w] ?? 0,
                          ),
                      ],
                      onChanged: (w, _) => notifier.umschalten(b, w),
                    );
                  }),
                  const Divider(height: AppSizes.md),
                ],
              ],
            ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(
              AppSizes.md, AppSizes.sm, AppSizes.md, AppSizes.sm),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            border: Border(
              top: BorderSide(
                  color: Theme.of(context).colorScheme.outlineVariant),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: VoxButton.secondary(
                  key: const ValueKey('uebungen_filter_alle_loeschen'),
                  label: AppL10n.t(context, 'filter_clear_all'),
                  expand: true,
                  onPressed: filter.istLeer ? null : notifier.allesLoeschen,
                ),
              ),
              const SizedBox(width: AppSizes.sm),
              Expanded(
                child: VoxButton.primary(
                  key: const ValueKey('uebungen_filter_anzeigen'),
                  label: gesamt == null
                      ? AppL10n.t(context, 'filter_show')
                      : AppL10n.tf(context, 'uebungen_anzeigen_n',
                          {'n': Formatters.digits(gesamt)}),
                  expand: true,
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
