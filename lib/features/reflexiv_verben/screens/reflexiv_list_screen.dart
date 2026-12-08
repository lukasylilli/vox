// FILE: lib/features/reflexiv_verben/screens/reflexiv_list_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/widgets/filter_accordion.dart';
import '../../../core/widgets/filter_chip_bar.dart';
import '../../../core/widgets/vox_search_field.dart';
import '../controllers/reflexiv_controller.dart';
import '../models/reflexiv_verb.dart';
import '../../../core/widgets/vox_button.dart';
import '../../auswendiglernen/widgets/deck_karten_liste.dart';
import '../../leitner/data/standard_decks.dart' show standardDeckPraefix;
import '../../leitner/screens/uebung_sitzung_screen.dart';

/// Buch-Deck dieses Auswendiglernen-Decks im Leitner (Prinzip 8).
const reflexivBuchDeck = '${standardDeckPraefix}buch:reflexivverben';

class ReflexivListScreen extends ConsumerStatefulWidget {
  const ReflexivListScreen({super.key});

  @override
  ConsumerState<ReflexivListScreen> createState() => _ReflexivListScreenState();
}

class _ReflexivListScreenState extends ConsumerState<ReflexivListScreen> {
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

  // ── filter option lists ───────────────────────────────────────────────────

  static const _cefrOptions = [
    FilterOption(value: 'A1', label: 'A1'),
    FilterOption(value: 'A2', label: 'A2'),
    FilterOption(value: 'B1', label: 'B1'),
    FilterOption(value: 'B2', label: 'B2'),
    FilterOption(value: 'C1', label: 'C1'),
  ];

  static final _typeOptions = ReflexivityType.values
      .map((t) => FilterOption(value: t.name, label: t.shortLabel))
      .toList();

  static const _topicOptions = [
    FilterOption(value: 'daily-life',    label: 'topic_daily_life'),
    FilterOption(value: 'relationships', label: 'topic_relationships'),
    FilterOption(value: 'work',          label: 'topic_work'),
    FilterOption(value: 'emotions',      label: 'topic_emotions'),
    FilterOption(value: 'school',        label: 'topic_school'),
    FilterOption(value: 'health',        label: 'topic_health'),
    FilterOption(value: 'travel',        label: 'topic_travel'),
    FilterOption(value: 'media-news',    label: 'topic_media'),
    FilterOption(value: 'nature',        label: 'topic_nature'),
    FilterOption(value: 'social',        label: 'topic_social'),
    FilterOption(value: 'body',          label: 'topic_body'),
    FilterOption(value: 'communication', label: 'topic_communication'),
  ];

  // ── active filter chip map ────────────────────────────────────────────────

  Map<String, String> _activeFilters(ReflexivFilter f) {
    final m = <String, String>{};
    for (final lvl in f.cefrLevels) {
      m[lvl] = 'level:$lvl';
    }
    for (final t in f.reflexivityTypes) {
      m[t.shortLabel] = 'type:${t.name}';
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

  void _removeFilter(String encoded, ReflexivFilterNotifier n) {
    if (encoded.startsWith('level:')) {
      n.toggleCefr(encoded.substring(6));
    } else if (encoded.startsWith('type:')) {
      final t = ReflexivityType.values
          .firstWhere((c) => c.name == encoded.substring(5));
      n.toggleType(t);
    } else if (encoded.startsWith('topic:')) {
      n.toggleTopic(encoded.substring(6));
    }
  }

  // ── build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final filtered  = ref.watch(filteredReflexivVerbenProvider);
    final filter    = ref.watch(reflexivFilterProvider);
    final notifier  = ref.read(reflexivFilterProvider.notifier);
    final activeMap = _activeFilters(filter);

    return Scaffold(
      appBar: AppBar(
        title: Text(AppL10n.t(context, 'reflexiv_title')),
        actions: [
          // Freie Übung (wie Deck ③): alle Karten des Buch-Decks, ohne
          // Limit und ohne Fortschritt (Leitner-Übung: im Leitner).
          VoxIconButton(
            key: const ValueKey('deck_uebungen'),
            icon: Icons.fitness_center_rounded,
            tooltip: AppL10n.t(context, 'uebungen_titel'),
            onPressed: () =>
                uebungAuswahlZeigen(context, reflexivBuchDeck, frei: true),
          ),
          VoxIconButton(
            icon: Icons.menu_book_rounded,
            tooltip : AppL10n.t(context, 'view_grammar'),
            onPressed: () => context.push(AppRoutes.reflexivGrammar),
          ),
          // Prüfung nach Lektionen (ersetzt das alte Quiz, wie Deck ①–③).
          VoxIconButton(
            key: const ValueKey('deck_pruefung'),
            icon: Icons.assignment_turned_in_rounded,
            tooltip  : AppL10n.t(context, 'lektion_pruefung'),
            onPressed: () =>
                context.push(AppRoutes.lektionen(reflexivBuchDeck)),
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
              hint      : AppL10n.t(context, 'search_reflexiv'),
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
                  label   : 'Typ',
                  options : _typeOptions,
                  selected: filter.reflexivityTypes.map((t) => t.name).toSet(),
                  onChanged: (v, _) => notifier.toggleType(
                      ReflexivityType.values
                          .firstWhere((t) => t.name == v)),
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
                    : verbs
                        .where((v) =>
                            v.verbInfinitive.toLowerCase().contains(_query) ||
                            v.meaningFa.contains(_query))
                        .toList();

                // Prinzip 9 (wie Deck ③): Zeilen wie in «Alle Wörter» —
                // Satzkarten, Mutterkarte, Wortkarte, Präpositionskarten.
                // Lukas 2026-12-08: Etikett «sich ثابت / حذف‌شدنی» an der
                // Wortkarte jeder Zeile (nur wo sicher, Regel 3) und oben
                // der Weg zur «آموزش ویژه» (Grammatikseite, ganz oben).
                final fest = AppL10n.t(context, 'refl_sich_fest');
                final weg = AppL10n.t(context, 'refl_sich_weg');
                return DeckKartenListe(
                  kartenIds: [for (final v in list) ...v.karten],
                  etiketten: {
                    for (final v in list)
                      if (v.karte case final k?)
                        if (v.sichFest case final f?) k: f ? fest : weg,
                  },
                  kopf: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
                    child: Card(
                      key: const ValueKey('refl_lehre_kopf'),
                      margin: EdgeInsets.zero,
                      child: ListTile(
                        leading: const Icon(Icons.star_rounded),
                        title: Text(AppL10n.t(context, 'refl_lehre_kopf')),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => context.push(AppRoutes.reflexivGrammar),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
