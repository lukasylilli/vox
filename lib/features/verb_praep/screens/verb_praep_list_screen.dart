// FILE: lib/features/verb_praep/screens/verb_praep_list_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/widgets/filter_accordion.dart';
import '../../../core/widgets/filter_chip_bar.dart';
import '../../../core/widgets/vox_search_field.dart';
import '../controllers/verb_praep_controller.dart';
import '../models/verb_praep.dart';
import '../../../core/widgets/vox_button.dart';
import '../../auswendiglernen/widgets/deck_karten_liste.dart';
import '../../leitner/data/standard_decks.dart' show standardDeckPraefix;
import '../../leitner/screens/uebung_sitzung_screen.dart';

class VerbPraepListScreen extends ConsumerStatefulWidget {
  const VerbPraepListScreen({super.key});

  @override
  ConsumerState<VerbPraepListScreen> createState() =>
      _VerbPraepListScreenState();
}

class _VerbPraepListScreenState extends ConsumerState<VerbPraepListScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    _searchCtrl.addListener(
        () => setState(() => _query = _searchCtrl.text.toLowerCase().trim()));
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  static const _cefrOptions = [
    FilterOption(value: 'A1', label: 'A1'),
    FilterOption(value: 'A2', label: 'A2'),
    FilterOption(value: 'B1', label: 'B1'),
    FilterOption(value: 'B2', label: 'B2'),
  ];

  static const _caseOptions = [
    FilterOption(value: 'akkusativ', label: 'Akkusativ'),
    FilterOption(value: 'dativ',     label: 'Dativ'),
  ];

  static const _topicOptions = [
    FilterOption(value: 'daily-life',    label: 'topic_daily_life'),
    FilterOption(value: 'economy',       label: 'topic_economy'),
    FilterOption(value: 'emotions',      label: 'topic_emotions'),
    FilterOption(value: 'general',       label: 'topic_general'),
    FilterOption(value: 'health',        label: 'topic_health'),
    FilterOption(value: 'politics',      label: 'topic_politics'),
    FilterOption(value: 'relationships', label: 'topic_relationships'),
    FilterOption(value: 'school',        label: 'topic_school'),
    FilterOption(value: 'work',          label: 'topic_work'),
  ];

  Map<String, String> _activeFilters(VerbPraepFilter f) {
    final m = <String, String>{};
    for (final l in f.cefrLevels) {
      m[l] = 'level:$l';
    }
    for (final c in f.prepCases) {
      m[c.labelFa] = 'case:${c.name}';
    }
    for (final t in f.topics) {
      final label = _topicOptions
          .firstWhere((o) => o.value == t,
              orElse: () => FilterOption(value: t, label: t))
          .label;
      m[label] = 'topic:$t';
    }
    return m;
  }

  void _removeFilter(String encoded, VerbPraepFilterNotifier n) {
    if (encoded.startsWith('level:')) {
      n.toggleLevel(encoded.substring(6));
    } else if (encoded.startsWith('case:')) {
      final c = PrepositionCase.values
          .firstWhere((v) => v.name == encoded.substring(5));
      n.toggleCase(c);
    } else if (encoded.startsWith('topic:')) {
      n.toggleTopic(encoded.substring(6));
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = ref.watch(filteredVerbPraepProvider);
    final filter   = ref.watch(verbPraepFilterProvider);
    final notifier = ref.read(verbPraepFilterProvider.notifier);
    final activeMap = _activeFilters(filter);

    return Scaffold(
      appBar: AppBar(
        title: Text(AppL10n.t(context, 'verb_praep_title')),
        actions: [
          // Freie Übung (Lukas 2026-12-07): alle Karten seines Buch-Decks,
          // ohne Limit und ohne Fortschritt (Leitner-Übung: im Leitner).
          VoxIconButton(
            key: const ValueKey('deck_uebungen'),
            icon: Icons.fitness_center_rounded,
            tooltip: AppL10n.t(context, 'uebungen_titel'),
            onPressed: () => uebungAuswahlZeigen(
                context, '${standardDeckPraefix}buch:verben_mit_praepositionen',
                frei: true),
          ),
          VoxIconButton(
            icon: Icons.menu_book_rounded,
            tooltip  : AppL10n.t(context, 'view_grammar'),
            onPressed: () => context.push(AppRoutes.verbPraepGrammar),
          ),
          // Lukas 2026-12-07: Prüfung nach Lektionen (ersetzt das alte Quiz).
          VoxIconButton(
            key: const ValueKey('deck_pruefung'),
            icon: Icons.assignment_turned_in_rounded,
            tooltip  : AppL10n.t(context, 'lektion_pruefung'),
            onPressed: () => context.push(AppRoutes.lektionen(
                '${standardDeckPraefix}buch:verben_mit_praepositionen')),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: VoxSearchField(
              controller: _searchCtrl,
              hint      : AppL10n.t(context, 'search_verb_praep'),
              showClear : _query.isNotEmpty,
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Column(
              children: [
                FilterAccordion(
                  label   : 'Niveau',
                  options : _cefrOptions,
                  selected: filter.cefrLevels,
                  onChanged: (v, _) => notifier.toggleLevel(v),
                ),
                FilterAccordion(
                  label   : 'Kasus',
                  options : _caseOptions,
                  selected: filter.prepCases.map((c) => c.name).toSet(),
                  onChanged: (v, _) => notifier.toggleCase(
                      PrepositionCase.values.firstWhere((c) => c.name == v)),
                ),
                FilterAccordion(
                  label   : 'Thema',
                  options : _topicOptions,
                  selected: filter.topics,
                  onChanged: (v, _) => notifier.toggleTopic(v),
                ),
              ],
            ),
          ),

          if (activeMap.isNotEmpty) ...[
            const SizedBox(height: 4),
            FilterChipBar(
              activeFilters: activeMap,
              onRemove     : (v) => _removeFilter(v, notifier),
              onClearAll   : notifier.clearAll,
            ),
          ],

          const Divider(height: 12),

          Expanded(
            child: filtered.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error  : (e, _) => Center(child: Text('$e')),
              data   : (verbs) {
                final list = _query.isEmpty
                    ? verbs
                    : verbs
                        .where((v) =>
                            v.verbInfinitive.toLowerCase().contains(_query) ||
                            v.preposition.toLowerCase().contains(_query) ||
                            v.meaningFa.contains(_query))
                        .toList();

                // Prinzip 9 (Lukas 2026-12-06): Zeilen wie in «Alle Wörter»
                // — Mutterkarte + die Präpositionskarten dieses Decks.
                return DeckKartenListe(deck: 'verb_praep', kartenIds: [
                  for (final v in list) ...v.praepKartenIds,
                ]);
              },
            ),
          ),
        ],
      ),
    );
  }
}
