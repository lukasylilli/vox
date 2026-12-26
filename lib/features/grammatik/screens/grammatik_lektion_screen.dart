// FILE: lib/features/grammatik/screens/grammatik_lektion_screen.dart
// DEPS: grammatik_lektion_controller.dart, app_l10n.dart
// PURPOSE: Rendert eine Grammatik-Lektion aus Content-JSON (Stufe G2).
//          Route /grammatik/lektion/:slug — Blocks + Beispiele + Tabellen +
//          verwandte Lektionen. Deutsch fest, FA/EN aus Settings. NUR die
//          Grammatik: Übungen und Prüfung stehen auf der Startseite davor
//          (grammatik_start_screen.dart, Lukas 2026-12-25).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/widgets/vox_button.dart';
import '../../../core/widgets/vox_empty_state.dart';
import '../controllers/grammar_catalog_controller.dart';
import '../controllers/grammatik_lektion_controller.dart';
import '../../../features/pruefungen/widgets/uebungen_link.dart' show grammatikVonDeck;
import '../models/beispiel_uebungen.dart';
import '../models/grammatik_lektion.dart';
import '../widgets/erklaerung_teile.dart';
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
                  katalog!.ortVon(ort),
                ])
                  Chip(
                    label: Text(t, textDirection: TextDirection.ltr),
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
          ],
          const SizedBox(height: AppSizes.md),

          // ── Erklärblöcke ─────────────────────────────────────────
          _Erklaerungen(lek.explanationBlocks),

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

/// Zahl der Übungen einer Lektion: die der Quelle + je Beispielsatz eine
/// feste (G7c, [BeispielUebungen.fest]) — genau die Übungen dieser Lektion in
/// Prüfungen::Übungen.
int uebungenProDurchgang(GrammatikLektion lek, int quellUebungen) =>
    quellUebungen + BeispielUebungen.anzahl(lek);

// ─── Erklärblock ─────────────────────────────────────────────────────────────

/// Alle Erklärungen; ein Knopf zeigt sie zusätzlich auf Deutsch
/// (Lukas 2026-12-26).
class _Erklaerungen extends StatefulWidget {
  const _Erklaerungen(this.bloecke);
  final List<GrammatikExplanationBlock> bloecke;

  @override
  State<_Erklaerungen> createState() => _ErklaerungenState();
}

class _ErklaerungenState extends State<_Erklaerungen> {
  bool _mitDeutsch = false;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          KeyedSubtree(
            key: const ValueKey('knopf_erklaerung_deutsch'),
            child: VoxButton.secondary(
              onPressed: () => setState(() => _mitDeutsch = !_mitDeutsch),
              icon: _mitDeutsch
                  ? Icons.visibility_off_outlined
                  : Icons.translate_rounded,
              label: AppL10n.t(context,
                  _mitDeutsch ? 'erkl_deutsch_aus' : 'erkl_deutsch_an'),
              size: VoxButtonSize.small,
              expand: false,
            ),
          ),
          const SizedBox(height: AppSizes.md),
          for (final b in widget.bloecke) _Block(b, mitDeutsch: _mitDeutsch),
        ],
      );
}

class _Block extends StatelessWidget {
  const _Block(this.b, {required this.mitDeutsch});
  final GrammatikExplanationBlock b;

  /// Zusätzlich dieselbe Erklärung auf Deutsch zeigen.
  final bool mitDeutsch;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fett =
        theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (b.hasHeading) ...[
            // Rand und Punkt folgen der Sprache: Persisch rechts, Englisch
            // links; Deutsch immer links (DeutschText).
            Text(
              deutschImText(AppL10n.meaning(context,
                  fa: b.headingFa ?? b.headingDe!,
                  en: b.headingEn ?? b.headingDe!)),
              style: fett,
            ),
            const SizedBox(height: 6),
          ],
          ErklaerungTeile(b.teile),
          if (mitDeutsch)
            Container(
              key: const ValueKey('erklaerung_deutsch'),
              width: double.infinity,
              margin: const EdgeInsets.only(top: AppSizes.sm),
              padding: const EdgeInsets.all(AppSizes.sm),
              decoration: BoxDecoration(
                border: Border.all(color: theme.colorScheme.outlineVariant),
                borderRadius: BorderRadius.circular(AppSizes.radiusSm),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (b.hasHeading)
                    DeutschText(b.headingDe!,
                        style: theme.textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.w700)),
                  // L.5f: jedes Wort antippbar (Popup → Wort-Seite)
                  KlickWortText(b.bodyDe,
                      style: theme.textTheme.bodyMedium?.copyWith(height: 1.7)),
                ],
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
                  // Vom Deck aus direkt der Text (Übung und Prüfung stehen
                  // auf der Deck-Startseite), sonst die Startseite.
                  context.push(grammatikVonDeck(context)
                      ? AppRoutes.grammatikAusDeck(
                          AppRoutes.grammatikLektion(s))
                      : AppRoutes.grammatikStart(s)),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
            ),
          );
        }),
      ],
    );
  }
}
