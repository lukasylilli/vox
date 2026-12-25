// FILE: lib/features/grammatik/screens/grammatik_pruefung_screen.dart
// PURPOSE: Grammatikprüfung (Lukas 2026-12-25), Quelle:
//          Prüfungen › Prüfung › Grammatikprüfung.
//          · [GrammatikPruefungenScreen]: Ordner je Niveau, darin die Lektionen;
//          · [GrammatikPruefungScreen]: die Prüfung EINER Lektion — dieselbe
//            Seite (eine Adresse) aus dieser Liste und vom Knopf auf der
//            Startseite der Lektion im Bereich Grammatik.
//          Regeln wie jede VOX-Prüfung (PruefungsAblauf): Zeit je Frage, keine
//          Lösung, Punkte nur am Ende (Selbstlernen), Leitner unberührt.
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/backup/pruefungs_ergebnis.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/deutsch_text.dart';
import '../../../core/widgets/vox_button.dart';
import '../../../core/widgets/vox_empty_state.dart';
import '../../leitner/data/lektion_pruefung.dart' show lektionSekundenJeFrage;
import '../../pruefungen/controllers/pruefungs_ergebnisse_controller.dart';
import '../../pruefungen/widgets/pruefungs_ablauf.dart';
import '../../pruefungen/widgets/pruefungs_ordner.dart';
import '../controllers/grammar_catalog_controller.dart';
import '../controllers/grammatik_pruefung_controller.dart';
import '../models/grammatik_uebung.dart';
import '../widgets/uebung_karte.dart';
import 'grammatik_niveautest_screen.dart' show NiveauTestKarte;

class GrammatikPruefungenScreen extends ConsumerWidget {
  const GrammatikPruefungenScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final beste = besteGrammatikErgebnisse(
        ref.watch(pruefungsErgebnisseProvider).valueOrNull ?? const []);
    final katalog = ref.watch(grammatikKatalogProvider).valueOrNull;
    return Scaffold(
      appBar: AppBar(title: Text(AppL10n.t(context, 'gp_titel'))),
      body: ref.watch(grammatikPruefungenProvider).when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('$e')),
            data: (alle) {
              final je = <String, List<GrammatikPruefung>>{};
              for (final p in alle.values) {
                (je[p.lektion.niveau.toUpperCase()] ??= []).add(p);
              }
              return ListView(
                padding: const EdgeInsets.all(AppSizes.md),
                children: [
                  for (final (i, MapEntry(:key, :value)) in je.entries.indexed)
                    PruefungsOrdner(
                      niveau: key,
                      anzahl: value.length,
                      gemacht: value
                          .where((p) => beste.containsKey(p.lektion.slug))
                          .length,
                      offen: i == 0,
                      children: [
                        NiveauTestKarte(level: key),
                        for (final (j, p) in value.indexed) ...[
                          // Ordner wie im Bereich Grammatik; die Nummer
                          // beginnt in jedem bei 1.
                          if (j == 0 ||
                              value[j - 1].lektion.ordner != p.lektion.ordner)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(AppSizes.md,
                                  AppSizes.sm, AppSizes.md, 0),
                              child: DeutschText(
                                katalog?.ordnerVon(p.lektion)?.de ?? '',
                                ganzeZeile: false,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(
                                        fontWeight: FontWeight.w800,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .primary),
                              ),
                            ),
                          PruefungsZeile(
                            key: ValueKey('gp_${p.lektion.slug}'),
                            nummer: p.lektion.nummer,
                            // Ganzer Titel als eine Links-nach-rechts-Einheit
                            // («Das Verb 'sein'» behält sein Schlusszeichen).
                            titel: Text('\u2066${p.lektion.de}\u2069'),
                            untertitel: AppL10n.tf(context, 'gp_fragen_n',
                                {'n': Formatters.digits(p.fragen.length)}),
                            ergebnis: beste[p.lektion.slug],
                            onTap: () => context.push(
                                AppRoutes.grammatikPruefung(p.lektion.slug)),
                          ),
                        ],
                      ],
                    ),
                ],
              );
            },
          ),
    );
  }
}

class GrammatikPruefungScreen extends ConsumerWidget {
  const GrammatikPruefungScreen({super.key, required this.slug, this.zufall});

  final String slug;

  /// Nur für Tests: fester Zufall.
  final Random? zufall;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final titel = AppL10n.t(context, 'gp_titel');
    final alle = ref.watch(grammatikPruefungenProvider);
    final p = alle.valueOrNull?[slug];
    if (p == null) {
      return Scaffold(
        appBar: AppBar(title: Text(titel)),
        body: alle.isLoading
            ? const Center(child: CircularProgressIndicator())
            : const VoxEmptyState.comingSoon(),
      );
    }
    final beste = besteGrammatikErgebnisse(
        ref.watch(pruefungsErgebnisseProvider).valueOrNull ?? const [])[slug];
    final theme = Theme.of(context);
    final l = p.lektion;
    final ort = ref.watch(grammatikKatalogProvider).valueOrNull?.ortVon(l) ??
        'Lektion ${l.nummer}';
    return Scaffold(
      appBar: AppBar(title: Text(titel)),
      body: ListView(
        padding: const EdgeInsets.all(AppSizes.lg),
        children: [
          const Icon(Icons.assignment_turned_in_rounded, size: 56),
          const SizedBox(height: AppSizes.md),
          Text(l.de,
              textAlign: TextAlign.center,
              textDirection: TextDirection.ltr,
              style: theme.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: AppSizes.xs),
          Text(deutschImText(AppL10n.meaning(context, fa: l.fa, en: l.en)),
              textAlign: TextAlign.center, style: theme.textTheme.bodyMedium),
          const SizedBox(height: AppSizes.md),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 6,
            children: [
              for (final t in [
                l.niveau.toUpperCase(),
                ort,
                AppL10n.tf(context, 'gp_fragen_n',
                    {'n': Formatters.digits(p.fragen.length)}),
                if (beste != null)
                  AppL10n.tf(context, 'gp_beste',
                      {'p': Formatters.percent(beste)}),
              ])
                Chip(label: Text('\u2068$t\u2069'), visualDensity: VisualDensity.compact),
            ],
          ),
          const SizedBox(height: AppSizes.md),
          Text(AppL10n.t(context, 'lektion_regeln'),
              textAlign: TextAlign.center, style: theme.textTheme.bodyMedium),
          const SizedBox(height: AppSizes.lg),
          VoxButton.primary(
            key: const ValueKey('gp_start'),
            label: AppL10n.t(context, 'lektion_start'),
            expand: true,
            size: VoxButtonSize.large,
            onPressed: () => _starten(context, ref, p, ort),
          ),
        ],
      ),
    );
  }

  void _starten(
      BuildContext context, WidgetRef ref, GrammatikPruefung p, String ort) {
    final fragen = [...p.fragen]..shuffle(zufall ?? Random());
    final speicher = ref.read(pruefungsErgebnisseProvider.notifier);
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => PruefungsAblauf(
        titel: '${p.lektion.niveau.toUpperCase()} · $ort',
        anzahl: fragen.length,
        sekundenJeFrage: lektionSekundenJeFrage,
        frage: (_, i, antwort) => UebungKarte(
          key: ValueKey(fragen[i].schluessel),
          uebung: fragen[i],
          pruefung: true,
          onGeprueft: antwort,
        ),
        onFertig: (richtig, dauer) =>
            speicher.merken(_ergebnis(p, fragen, richtig, dauer)),
      ),
    ));
  }

  PruefungsErgebnis _ergebnis(GrammatikPruefung p,
          List<GrammatikUebung> fragen, int richtig, int dauer) =>
      PruefungsErgebnis(
        id: neuePruefungsId(),
        art: pruefungsArtGrammatikLektion,
        niveau: p.lektion.slug, // welche Lektion — wie bei den Buch-Decks
        am: DateTime.now().toUtc(),
        dauerSekunden: dauer,
        zeitLimitSekunden: fragen.length * lektionSekundenJeFrage,
        punkte: richtig,
        maxPunkte: fragen.length,
        teile: {
          teilGrammatik:
              PruefungsTeil(punkte: richtig, maxPunkte: fragen.length),
        },
      );
}
