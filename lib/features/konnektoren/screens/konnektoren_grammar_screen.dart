// FILE: lib/features/konnektoren/screens/konnektoren_grammar_screen.dart
// PURPOSE: Grammatik der Konnektoren; ganz oben «آموزش ویژه» (SpezialLektion,
//          Kapitel aus dem JSON (`kapitel`, `sections`);
//          Aussehen: gemeinsames Gerüst (grammatik_geruest.dart);
//          `spezial_lektionen` in konnektoren_grammar.json — Deck ⑧ (ه),
//          Lukas 2026-12-16: drei Positionen · aber/sondern · wenn/als/ob).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_l10n.dart';
import '../../../core/widgets/deutsch_text.dart';
import '../../auswendiglernen/data/auswendig_decks.dart';
import '../../grammatik/widgets/deck_einleitung.dart';
import '../../grammatik/widgets/grammatik_geruest.dart';
import '../controllers/konnektoren_controller.dart';
import '../models/konnektor.dart';
import '../widgets/connector_type_badge.dart';
import '../../grammatik/widgets/spezial_lektion.dart';

class KonnektorenGrammarScreen extends ConsumerWidget {
  const KonnektorenGrammarScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final grammarAsync = ref.watch(konnektorenGrammarProvider);

    return Scaffold(
      appBar: AppBar(
          title: DeutschText(auswendigDeck('konnektoren')!.titleDe,
              ganzeZeile: false)),
      body  : grammarAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error  : (e, _) => Center(child: Text('$e')),
        data   : (g) => GrammatikGeruest(
          einleitung: const DeckEinleitung('konnektoren'),
          spezial: [for (final l in spezialLektionenLesen(g)) SpezialLektion(l)],
          kapitel: [
            GrammatikKapitel(
              id: 'grundlagen',
              titel: AppL10n.t(context, 'gk_grundlagen'),
              icon: Icons.info_outline_rounded,
              abschnitte: [
                GrammatikAbschnitt(
                  id: 'arten',
                  titel: AppL10n.t(context, 'connector_types'),
                  icon: Icons.category_outlined,
                  inhalt: const _TypesOverview(),
                ),
                GrammatikAbschnitt(
                  id: 'wortstellung',
                  titel: AppL10n.t(context, 'effect_on_order'),
                  icon: Icons.swap_horiz_rounded,
                  inhalt: const _WordOrder(),
                ),
              ],
            ),
            // Sechs Gruppen · ähnliche Bedeutungen · Fehler (2026-12-24).
            ...kapitelMitInhalt(context, g,
                inhalt: (s) => GrammatikText.ausJson(context, s)),
          ],
        ),
      ),
    );
  }
}

// ─── shared overview cards ────────────────────────────────────────────────────

class _TypesOverview extends StatelessWidget {
  const _TypesOverview();

  @override
  Widget build(BuildContext context) {
    return Column(
        children: ConnectorType.values.map((ct) {
          final color = Konnektor.colorFor(ct, context);
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child  : Row(
              children: [
                ConnectorTypeBadge(ct),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    switch (ct) {
                      ConnectorType.nullposition    =>
                        AppL10n.t(context, 'ct_no_change'),
                      ConnectorType.nebensatz       =>
                        AppL10n.t(context, 'ct_verb_end'),
                      ConnectorType.adverbial       =>
                        AppL10n.t(context, 'ct_inversion'),
                      ConnectorType.doppelkonnektor =>
                        AppL10n.t(context, 'ct_two_part'),
                      ConnectorType.praeposition    =>
                        AppL10n.t(context, 'ct_prep'),
                      ConnectorType.relativsatz     =>
                        AppL10n.t(context, 'ct_relative'),
                    },
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: color.withValues(alpha: 0.85)),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
    );
  }
}

class _WordOrder extends StatelessWidget {
  const _WordOrder();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
        children: [
          _WORow('verb_end', AppL10n.t(context, 'wo_verb_end'), 'Nebensatz + Relativsatz', cs),
          _WORow('inversion', 'Inversion',
              AppL10n.meaning(context, fa: 'Adverbial در Pos1', en: 'Adverbial in Pos1'), cs),
          _WORow('no_change', AppL10n.t(context, 'wo_no_change'), 'Nullposition + Präposition', cs),
          _WORow('variable', AppL10n.t(context, 'wo_variable'), 'Doppelkonnektor', cs),
        ],
    );
  }
}

class _WORow extends StatelessWidget {
  const _WORow(this.key2, this.labelFa, this.note, this.cs);
  final String key2, labelFa, note;
  final ColorScheme cs;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child  : Row(
      children: [
        Container(
          width  : 90,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color       : cs.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(labelFa,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
              textAlign: TextAlign.center),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(note,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: cs.onSurfaceVariant)),
        ),
      ],
    ),
  );
}

