// FILE: lib/features/dativ_verben/screens/dativ_verben_list_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/widgets/filter_accordion.dart';
import '../../../core/widgets/filter_chip_bar.dart';
import '../../../core/widgets/vox_search_field.dart';
import '../controllers/dativ_verben_controller.dart';
import '../models/dativ_verb.dart';
import '../../../core/widgets/vox_button.dart';
import '../../auswendiglernen/widgets/deck_karten_liste.dart';
import '../../leitner/data/standard_decks.dart' show standardDeckPraefix;
import '../../leitner/screens/uebung_sitzung_screen.dart';

/// Buch-Deck dieses Auswendiglernen-Decks im Leitner (Prinzip 8).
const dativBuchDeck = '${standardDeckPraefix}buch:dativ_akkusativ_verben';

class DativVerbenListScreen extends ConsumerStatefulWidget {
  const DativVerbenListScreen({super.key});

  @override
  ConsumerState<DativVerbenListScreen> createState() =>
      _DativVerbenListScreenState();
}

class _DativVerbenListScreenState
    extends ConsumerState<DativVerbenListScreen> {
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

  // ─── filter option lists ──────────────────────────────────────────────────

  static const _cefrOptions = [
    FilterOption(value: 'A1', label: 'A1'),
    FilterOption(value: 'A2', label: 'A2'),
    FilterOption(value: 'B1', label: 'B1'),
    FilterOption(value: 'B2', label: 'B2'),
    FilterOption(value: 'C1', label: 'C1'),
    FilterOption(value: 'C2', label: 'C2'),
  ];

  static final _caseOptions = CaseType.values
      .map((ct) => FilterOption(value: ct.name, label: ct.labelDe))
      .toList();

  static const _topicOptions = [
    FilterOption(value: 'daily-life',    label: 'topic_daily_life'),
    FilterOption(value: 'relationships', label: 'topic_relationships'),
    FilterOption(value: 'work',          label: 'topic_work'),
    FilterOption(value: 'emotions',      label: 'topic_emotions'),
    FilterOption(value: 'school',        label: 'topic_school'),
    FilterOption(value: 'legal',         label: 'topic_legal'),
    FilterOption(value: 'economy',       label: 'topic_economy'),
    FilterOption(value: 'health',        label: 'topic_health'),
    FilterOption(value: 'politics',      label: 'topic_political'),
    FilterOption(value: 'media-news',    label: 'topic_media'),
    FilterOption(value: 'travel',        label: 'topic_travel'),
  ];

  // ─── active filter chip map ───────────────────────────────────────────────

  Map<String, String> _activeFilters(DativFilter f) {
    final m = <String, String>{};
    for (final lvl in f.cefrLevels) {
      m[lvl] = 'level:$lvl';
    }
    for (final ct in f.caseTypes) {
      m[ct.labelDe] = 'case:${ct.name}';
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

  void _removeFilter(String encoded, DativFilterNotifier n) {
    if (encoded.startsWith('level:')) {
      n.toggleCefr(encoded.substring(6));
    } else if (encoded.startsWith('case:')) {
      final ct = CaseType.values
          .firstWhere((c) => c.name == encoded.substring(5));
      n.toggleCaseType(ct);
    } else if (encoded.startsWith('topic:')) {
      n.toggleTopic(encoded.substring(6));
    }
  }

  // ─── build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final filtered  = ref.watch(filteredDativVerbenProvider);
    final filter    = ref.watch(dativFilterProvider);
    final notifier  = ref.read(dativFilterProvider.notifier);
    final activeMap = _activeFilters(filter);

    return Scaffold(
      appBar: AppBar(
        title: Text(AppL10n.t(context, 'dativ_title')),
        actions: [
          // Freie Übung (Lukas 2026-12-07): alle Karten des Buch-Decks, ohne
          // Limit und ohne Fortschritt (Leitner-Übung: im Leitner).
          VoxIconButton(
            key: const ValueKey('deck_uebungen'),
            icon: Icons.fitness_center_rounded,
            tooltip: AppL10n.t(context, 'uebungen_titel'),
            onPressed: () =>
                uebungAuswahlZeigen(context, dativBuchDeck, frei: true),
          ),
          VoxIconButton(
            icon: Icons.menu_book_rounded,
            tooltip : AppL10n.t(context, 'view_grammar'),
            onPressed: () => context.push(AppRoutes.dativVerbenGrammar),
          ),
          // Prüfung nach Lektionen (ersetzt das alte Quiz, wie Deck ① und ②).
          VoxIconButton(
            key: const ValueKey('deck_pruefung'),
            icon: Icons.assignment_turned_in_rounded,
            tooltip  : AppL10n.t(context, 'lektion_pruefung'),
            onPressed: () => context.push(AppRoutes.lektionen(dativBuchDeck)),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── search bar ────────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: VoxSearchField(
              controller: _searchCtrl,
              hint      : AppL10n.t(context, 'search_dativ'),
              showClear : _query.isNotEmpty,
            ),
          ),

          // ── filter accordions ─────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Column(
              children: [
                FilterAccordion(
                  label   : 'Niveau',
                  options : _cefrOptions,
                  selected: filter.cefrLevels,
                  onChanged: (v, _) => notifier.toggleCefr(v),
                ),
                FilterAccordion(
                  label   : 'Kasus',
                  options : _caseOptions,
                  selected: filter.caseTypes.map((c) => c.name).toSet(),
                  onChanged: (v, _) => notifier.toggleCaseType(
                      CaseType.values.firstWhere((c) => c.name == v)),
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

          // ── active filter bar ─────────────────────────────────────────────
          if (activeMap.isNotEmpty) ...[
            const SizedBox(height: 4),
            FilterChipBar(
              activeFilters: activeMap,
              onRemove     : (v) => _removeFilter(v, notifier),
              onClearAll   : notifier.reset,
            ),
          ],

          const Divider(height: 12),

          // ── results ───────────────────────────────────────────────────────
          Expanded(
            child: filtered.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error  : (e, _) => Center(child: Text('$e')),
              data   : (verbs) {
                final list = _query.isEmpty
                    ? verbs
                    : verbs.where((v) =>
                        v.verbInfinitive.toLowerCase().contains(_query) ||
                        v.meaningFa.contains(_query)).toList();

                // Prinzip 9 (Lukas 2026-12-06/07): Zeilen wie in «Alle
                // Wörter» — Satzkarten + Mutterkarte + die Verbkarte.
                return DeckKartenListe(deck: 'dativ_akkusativ', kartenIds: [
                  for (final v in list) ?v.karte,
                ]);
              },
            ),
          ),
        ],
      ),
    );
  }
}
