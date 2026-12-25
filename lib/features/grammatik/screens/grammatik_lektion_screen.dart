// FILE: lib/features/grammatik/screens/grammatik_lektion_screen.dart
// DEPS: grammatik_lektion_controller.dart, app_l10n.dart
// PURPOSE: Rendert eine Grammatik-Lektion aus Content-JSON (Stufe G2).
//          Route /grammatik/lektion/:slug — Blocks + Beispiele + Tabellen +
//          verwandte Lektionen. Deutsch fest, FA/EN aus Settings.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/vox_button.dart';
import '../../../core/widgets/vox_empty_state.dart';
import '../controllers/grammar_catalog_controller.dart';
import '../controllers/grammatik_lektion_controller.dart';
import '../../../features/pruefungen/widgets/uebungen_link.dart' show grammatikVonDeck;
import '../models/beispiel_uebungen.dart';
import '../models/grammar_catalog.dart';
import '../models/grammatik_lektion.dart';
import '../../../core/widgets/deutsch_text.dart';
import '../../../core/widgets/klick_wort_text.dart';

class GrammatikLektionScreen extends ConsumerWidget {
  const GrammatikLektionScreen({super.key, required this.slug});

  final String slug;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lektionAsync = ref.watch(grammatikLektionProvider(slug));

    return lektionAsync.when(
      loading: () => const Scaffold(
          body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(
        appBar: AppBar(),
        body  : Center(child: Text('${AppL10n.t(context, 'error')}: $e')),
      ),
      data: (lek) {
        if (lek == null) {
          return Scaffold(
            appBar: AppBar(),
            body  : const VoxEmptyState.comingSoon(),
          );
        }
        return _LektionView(lek: lek);
      },
    );
  }
}

class _LektionView extends ConsumerWidget {
  const _LektionView({required this.lek});
  final GrammatikLektion lek;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Niveau und Nummer wie im Katalog.
    final katalog = ref.watch(grammatikKatalogProvider).valueOrNull;
    final ort = katalog?.eintraege
        .where((e) => e.slug == lek.slug)
        .firstOrNull;
    return Scaffold(
      appBar: AppBar(title: DeutschText(lek.titleDe, ganzeZeile: false)),
      body: ListView(
        padding: const EdgeInsets.all(AppSizes.md),
        children: [
          // Untertitel: aktive Zweitsprache
          Text(
            deutschImText(
                AppL10n.meaning(context, fa: lek.titleFa, en: lek.titleEn)),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
          if (ort != null) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              children: [
                for (final t in [
                  ort.niveau.toUpperCase(),
                  'Lektion ${ort.nummer}',
                ])
                  Chip(
                    label: Text(t),
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
            if (katalog!.teile(ort) case final teile when teile.length > 1)
              _Teile(teile: teile, hier: ort),
          ],
          const SizedBox(height: AppSizes.md),

          // ── Erklärblöcke ─────────────────────────────────────────
          ...lek.explanationBlocks.map((b) => _Block(b)),

          // ── Tabellen ─────────────────────────────────────────────
          // Unstimmige Tabelle nie zeichnen (DataTable stürzt sonst ab) —
          // dass es keine gibt, prüft test/grammatik_lektionen_test.dart.
          ...lek.tables.where((t) => t.istStimmig).map((t) => _TableCard(t)),

          // ── Beispiele ────────────────────────────────────────────
          if (lek.examples.isNotEmpty) ...[
            const SizedBox(height: AppSizes.sm),
            Text(AppL10n.t(context, 'examples'),
                style: Theme.of(context).textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: AppSizes.sm),
            ...lek.examples.map((e) => _ExampleTile(e)),
          ],

          // ── Übungen dieser Lektion: am Ende, nicht vom Deck aus (dort
          // steht der Knopf eine Seite davor; Lukas 2026-12-25)
          if (!grammatikVonDeck(context)) _UebungStart(slug: lek.slug),

          // ── Verwandte Lektionen ──────────────────────────────────
          if (lek.relatedSlugs.isNotEmpty) ...[
            const SizedBox(height: AppSizes.md),
            _RelatedSection(slugs: lek.relatedSlugs),
          ],
        ],
      ),
    );
  }
}

// ─── Eine Grammatik in mehreren Teilen (je Teil ein Niveau) ──────────────────

/// «Teil 2 von 3» und die Links zum vorigen und nächsten Teil (Lukas
/// 2026-12-25). Vom Deck aus bleibt auch der andere Teil ohne Übungen.
class _Teile extends StatelessWidget {
  const _Teile({required this.teile, required this.hier});
  final List<KatalogEintrag> teile;
  final KatalogEintrag hier;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final i = teile.indexOf(hier);
    Widget link(KatalogEintrag e, String text, IconData icon) => ListTile(
          key: ValueKey('teil_${e.slug}'),
          dense: true,
          contentPadding: EdgeInsets.zero,
          leading: Icon(icon, color: theme.colorScheme.primary),
          title: Text('${AppL10n.t(context, text)} · '
              '${e.niveau.toUpperCase()}'),
          subtitle: DeutschText(e.de, ganzeZeile: false),
          onTap: () => context.push(AppRoutes.grammatikAusDeck(e.route!,
              vomDeck: grammatikVonDeck(context))),
        );
    return Padding(
      padding: const EdgeInsets.only(top: AppSizes.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
              AppL10n.tf(context, 'gk_teil', {
                'n': Formatters.digits(i + 1),
                'von': Formatters.digits(teile.length),
              }),
              style: theme.textTheme.labelLarge),
          if (i > 0)
            link(teile[i - 1], 'gk_teil_vorher', Icons.arrow_upward_rounded),
          if (i + 1 < teile.length)
            link(teile[i + 1], 'gk_teil_weiter', Icons.arrow_downward_rounded),
        ],
      ),
    );
  }
}

// ─── G7a: Einstieg in die Übungen ────────────────────────────────────────────

/// Zahl der Übungen einer Lektion: die der Quelle + je Beispielsatz eine
/// feste (G7c, [BeispielUebungen.fest]) — genau die Übungen dieser Lektion in
/// Prüfungen::Übungen.
int uebungenProDurchgang(GrammatikLektion lek, int quellUebungen) =>
    quellUebungen + BeispielUebungen.anzahl(lek);

/// Knöpfe „Übung (n)" und „Prüfung" — nur, wenn die Lektion Übungen hat.
class _UebungStart extends ConsumerWidget {
  const _UebungStart({required this.slug});
  final String slug;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quelle = ref.watch(grammatikLektionUebungenProvider(slug)).valueOrNull;
    final lek = ref.watch(grammatikLektionProvider(slug)).valueOrNull;
    // G7c: Quell-Übungen + je Beispielsatz eine erzeugte
    final n = quelle == null || lek == null
        ? 0
        : uebungenProDurchgang(lek, quelle.length);
    if (n == 0) return const SizedBox.shrink();
    // Stufe 2 «alte Übungen ordnen» (Lukas 2026-12-17): keine eigene
    // Übungsseite — dieselben Übungen in Prüfungen::Übungen, nur diese Lektion.
    // Daneben (Lukas 2026-12-25) die Prüfung genau dieser Lektion — dieselbe
    // Seite wie in Prüfungen › Prüfung › Grammatikprüfung.
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSizes.md),
      child: Row(
        children: [
          Expanded(
            child: VoxButton.primary(
              key: const ValueKey('lektion_uebung'),
              label: AppL10n.tf(
                  context, 'uebung_start', {'n': Formatters.digits(n)}),
              icon: Icons.edit_note_rounded,
              expand: true,
              onPressed: () => context.push(AppRoutes.uebungenGrammatik(slug)),
            ),
          ),
          const SizedBox(width: AppSizes.sm),
          Expanded(
            child: VoxButton.secondary(
              key: const ValueKey('lektion_pruefung'),
              label: AppL10n.t(context, 'gp_knopf'),
              icon: Icons.assignment_turned_in_rounded,
              expand: true,
              onPressed: () => context.push(AppRoutes.grammatikPruefung(slug)),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Erklärblock ─────────────────────────────────────────────────────────────

class _Block extends StatelessWidget {
  const _Block(this.b);
  final GrammatikExplanationBlock b;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (b.hasHeading)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: DeutschText(
                b.headingDe!,
                style: theme.textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          // Deutsch fest — LTR, sonst rutscht der Schlusspunkt nach links;
          // L.5f: jedes Wort antippbar (Popup → Wort-Seite)
          KlickWortText(b.bodyDe,
              style: theme.textTheme.bodyMedium?.copyWith(height: 1.7)),
          const SizedBox(height: 6),
          // Aktive Zweitsprache
          Text(
            deutschImText(
                AppL10n.meaning(context, fa: b.bodyFa, en: b.bodyEn)),
            style: theme.textTheme.bodySmall?.copyWith(
              color : theme.colorScheme.onSurfaceVariant,
              height: 1.7,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Beispiel ────────────────────────────────────────────────────────────────

class _ExampleTile extends StatelessWidget {
  const _ExampleTile(this.e);
  final GrammatikExample e;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs    = theme.colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: AppSizes.sm),
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            KlickWortText(e.german,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600, height: 1.5)),
            const SizedBox(height: 2),
            Text(
              deutschImText(
                  AppL10n.meaning(context, fa: e.meaningFa, en: e.meaningEn)),
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: cs.onSurfaceVariant),
            ),
            if (e.hasNote) ...[
              const SizedBox(height: 4),
              Text(
                deutschImText(AppL10n.meaning(context,
                    fa: e.noteFa ?? '', en: e.noteEn ?? e.noteDe ?? '')),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: cs.primary, fontStyle: FontStyle.italic),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ─── Tabelle ─────────────────────────────────────────────────────────────────

class _TableCard extends StatelessWidget {
  const _TableCard(this.t);
  final GrammatikTable t;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs    = theme.colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: AppSizes.md),
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DeutschText(t.titleDe,
                style: theme.textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700)),
            Text(
                deutschImText(
                    AppL10n.meaning(context, fa: t.titleFa, en: t.titleEn)),
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: cs.onSurfaceVariant)),
            const SizedBox(height: AppSizes.sm),
            // Die Tabelle ist ganz Deutsch ⇒ fest LTR (2026-09-23): sonst
            // spiegelt die persische Oberfläche die Spalten — «bin | ich»
            // statt «ich | bin» — und die Tabelle klebt rechts.
            // Volle Breite, damit die Tabelle auch in RTL links beginnt.
            SizedBox(
              width: double.infinity,
              child: Directionality(
              textDirection: TextDirection.ltr,
              child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                horizontalMargin: 4,
                columnSpacing: 20,
                headingRowHeight: 34,
                dataRowMinHeight: 30,
                dataRowMaxHeight: 42,
                columns: [
                  for (final c in t.columns)
                    DataColumn(label: DeutschText(c,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 12))),
                ],
                rows: [
                  for (final r in t.rows)
                    DataRow(cells: [
                      DataCell(DeutschText(r.rowLabel,
                          style: const TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 12))),
                      for (final cell in r.cells)
                        DataCell(DeutschText(cell,
                            style: const TextStyle(fontSize: 12))),
                    ]),
                ],
              ),
            ),
            ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Verwandte Lektionen ─────────────────────────────────────────────────────

class _RelatedSection extends ConsumerWidget {
  const _RelatedSection({required this.slugs});
  final List<String> slugs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allAsync = ref.watch(grammatikLektionenProvider);
    final all = allAsync.valueOrNull ?? {};
    // Nur bereits importierte verwandte Lektionen verlinken.
    final available = slugs.where(all.containsKey).toList();
    if (available.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(AppL10n.t(context, 'compare_similar'),
            style: Theme.of(context).textTheme.titleSmall
                ?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: AppSizes.sm),
        ...available.map((s) {
          final lek = all[s]!;
          return Card(
            margin: const EdgeInsets.only(bottom: AppSizes.sm),
            child: ListTile(
              title   : DeutschText(lek.titleDe,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text(AppL10n.meaning(context,
                  fa: lek.titleFa, en: lek.titleEn)),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap   : () =>
                  context.push(AppRoutes.grammatikAusDeck(
                      AppRoutes.grammatikLektion(s),
                      vomDeck: grammatikVonDeck(context))),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
            ),
          );
        }),
      ],
    );
  }
}
