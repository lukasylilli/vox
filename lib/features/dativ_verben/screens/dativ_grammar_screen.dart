// FILE: lib/features/dativ_verben/screens/dativ_grammar_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_l10n.dart';
import '../../auswendiglernen/data/auswendig_decks.dart';
import '../../grammatik/widgets/grammatik_geruest.dart';
import '../controllers/dativ_verben_controller.dart';
import '../models/dativ_verb.dart';
import '../widgets/case_type_badge.dart';
import '../../../core/widgets/deutsch_text.dart';

class DativGrammarScreen extends ConsumerWidget {
  const DativGrammarScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final grammarAsync = ref.watch(dativGrammarProvider);
    final verbsAsync   = ref.watch(dativVerbenProvider);

    return Scaffold(
      appBar: AppBar(
          title: DeutschText(auswendigDeck('dativ_verben')!.titleDe,
              ganzeZeile: false)),
      body  : grammarAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error  : (e, _) => Center(child: Text('$e')),
        data   : (g) {
          final byId = {
            for (final v in verbsAsync.valueOrNull ?? const <DativVerb>[])
              v.id: v,
          };
          Text absatz(String feld) => Text(
                AppL10n.loc(context, g, feld),
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(height: 1.8),
              );
          GrammatikAbschnitt verben(
                  String id, String titel, CaseType art, String feld) =>
              GrammatikAbschnitt(
                id: id,
                titel: AppL10n.t(context, titel),
                icon: Icons.list_rounded,
                inhalt: _CommonVerbs(
                  caseType: art,
                  ids: (g[feld] as List).cast<int>(),
                  byId: byId,
                ),
              );
          return GrammatikGeruest(
            zusammenfassung: AppL10n.loc(context, g, 'summary'),
            uebungsThema: 'dativ_akkusativ_verben',
            kapitel: [
              GrammatikKapitel(
                id: 'grundlagen',
                titel: AppL10n.t(context, 'gk_grundlagen'),
                icon: Icons.info_outline_rounded,
                abschnitte: [
                  GrammatikAbschnitt(
                    id: 'regel',
                    titel: AppL10n.t(context, 'full_explanation'),
                    icon: Icons.info_outline_rounded,
                    inhalt: absatz('rule_explanation'),
                  ),
                  GrammatikAbschnitt(
                    id: 'wortstellung',
                    titel: AppL10n.t(context, 'object_order_title'),
                    icon: Icons.swap_horiz_rounded,
                    inhalt: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        absatz('word_order_rule'),
                        const SizedBox(height: 10),
                  ...(g['word_order_examples'] as List).map((e) {
                    final ex = e as Map<String, dynamic>;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: Theme.of(context)
                              .colorScheme
                              .surfaceContainerLow,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            DeutschText(ex['de'] as String,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700)),
                            const SizedBox(height: 2),
                            Text(AppL10n.meaning(context, fa: ex['fa'] as String,
                                en: ex['en'] as String? ?? ex['fa'] as String),
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(height: 1.5)),
                          ],
                        ),
                      ),
                    );
                  }),
                      ],
                    ),
                  ),
                  GrammatikAbschnitt(
                    id: 'tipps',
                    titel: AppL10n.t(context, 'key_tips'),
                    icon: Icons.lightbulb_outline_rounded,
                    inhalt: Column(
                children: ((AppL10n.isFa(context) ? g['tips_fa'] : (g['tips_en'] ?? g['tips_fa'])) as List).map((t) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('• ', style: TextStyle(fontWeight: FontWeight.w700)),
                      Expanded(child: Text(t as String,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(height: 1.7))),
                    ],
                  ),
                )).toList(),
              ),
                  ),
                ],
              ),
              GrammatikKapitel(
                id: 'verben',
                titel: AppL10n.t(context, 'gk_verben'),
                icon: Icons.list_rounded,
                abschnitte: [
                  verben('dativ', 'common_dativ_verbs', CaseType.datumOnly,
                      'common_dativ_only_verb_ids'),
                  verben('dativ_akkusativ', 'common_dativ_akk_verbs',
                      CaseType.dativAkkusativ,
                      'common_dativ_akkusativ_verb_ids'),
                  verben('akkusativ', 'akk_verbs_mistake',
                      CaseType.akkusativOnlyConfusable,
                      'confusable_akkusativ_verb_ids'),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

// ── common verbs mini-list ──

class _CommonVerbs extends StatelessWidget {
  const _CommonVerbs({
    required this.caseType,
    required this.ids,
    required this.byId,
  });

  final CaseType            caseType;
  final List<int>           ids;
  final Map<int, DativVerb> byId;

  @override
  Widget build(BuildContext context) {
    final verbs = ids.map((id) => byId[id]).whereType<DativVerb>().toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CaseTypeBadge(caseType),
        const SizedBox(height: 10),
        Wrap(
          spacing   : 8,
          runSpacing: 8,
          children  : verbs.map((v) => _VerbChip(v)).toList(),
        ),
      ],
    );
  }
}

class _VerbChip extends StatelessWidget {
  const _VerbChip(this.verb);
  final DativVerb verb;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color       : cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
        border      : Border.all(color: cs.outlineVariant),
      ),
      child: DeutschText(ganzeZeile: false, verb.verbInfinitive,
          style: Theme.of(context)
              .textTheme
              .bodySmall
              ?.copyWith(fontWeight: FontWeight.w600)),
    );
  }
}
