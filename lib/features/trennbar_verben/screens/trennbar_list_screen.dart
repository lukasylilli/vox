// FILE: lib/features/trennbar_verben/screens/trennbar_list_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/widgets/filter_accordion.dart';
import '../../../core/widgets/filter_chip_bar.dart';
import '../../../core/widgets/vox_search_field.dart';
import '../controllers/trennbar_controller.dart';
import '../models/trennbar_verb.dart';
import '../../../core/widgets/vox_button.dart';
import '../../auswendiglernen/widgets/deck_karten_liste.dart';
import '../../leitner/data/standard_decks.dart' show standardDeckPraefix;
import '../../leitner/screens/uebung_sitzung_screen.dart';

/// Buch-Deck dieses Auswendiglernen-Decks im Leitner (Prinzip 8).
const trennbarBuchDeck =
    '${standardDeckPraefix}buch:trennbare_untrennbare_verben';

class TrennbarListScreen extends ConsumerStatefulWidget {
  const TrennbarListScreen({super.key});

  @override
  ConsumerState<TrennbarListScreen> createState() => _TrennbarListScreenState();
}

class _TrennbarListScreenState extends ConsumerState<TrennbarListScreen> {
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
    FilterOption(value: 'C1', label: 'C1'),
  ];

  static final _typeOptions = PrefixType.values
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
    FilterOption(value: 'general',       label: 'topic_general'),
    FilterOption(value: 'economy',       label: 'topic_economy'),
    FilterOption(value: 'legal',         label: 'topic_legal'),
  ];

  Map<String, String> _activeFilters(TrennbarFilter f) {
    final m = <String, String>{};
    for (final lvl in f.cefrLevels) {
      m[lvl] = 'level:$lvl';
    }
    for (final t in f.prefixTypes) {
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

  void _removeFilter(String encoded, TrennbarFilterNotifier n) {
    if (encoded.startsWith('level:')) {
      n.toggleCefr(encoded.substring(6));
    } else if (encoded.startsWith('type:')) {
      final t = PrefixType.values
          .firstWhere((c) => c.name == encoded.substring(5));
      n.toggleType(t);
    } else if (encoded.startsWith('topic:')) {
      n.toggleTopic(encoded.substring(6));
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered  = ref.watch(filteredTrennbarVerbenProvider);
    final filter    = ref.watch(trennbarFilterProvider);
    final notifier  = ref.read(trennbarFilterProvider.notifier);
    final activeMap = _activeFilters(filter);

    return Scaffold(
      appBar: AppBar(
        title: Text(AppL10n.t(context, 'trennbar_title')),
        actions: [
          // Freie Übung (wie Deck ③/④): alle Karten des Buch-Decks, ohne
          // Limit und ohne Fortschritt (Leitner-Übung: im Leitner).
          VoxIconButton(
            key: const ValueKey('deck_uebungen'),
            icon: Icons.fitness_center_rounded,
            tooltip: AppL10n.t(context, 'uebungen_titel'),
            onPressed: () =>
                uebungAuswahlZeigen(context, trennbarBuchDeck, frei: true),
          ),
          VoxIconButton(
            icon: Icons.menu_book_rounded,
            tooltip : AppL10n.t(context, 'view_grammar'),
            onPressed: () => context.push(AppRoutes.trennbarGrammar),
          ),
          // Prüfung nach Lektionen (ersetzt das alte Quiz, wie Deck ①–④).
          VoxIconButton(
            key: const ValueKey('deck_pruefung'),
            icon: Icons.assignment_turned_in_rounded,
            tooltip  : AppL10n.t(context, 'lektion_pruefung'),
            onPressed: () =>
                context.push(AppRoutes.lektionen(trennbarBuchDeck)),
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
              hint      : AppL10n.t(context, 'search_trennbar'),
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
                  onChanged: (v, _) => notifier.toggleCefr(v),
                ),
                FilterAccordion(
                  label   : 'Typ',
                  options : _typeOptions,
                  selected: filter.prefixTypes.map((t) => t.name).toSet(),
                  onChanged: (v, _) => notifier.toggleType(
                      PrefixType.values.firstWhere((t) => t.name == v)),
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
              onClearAll   : notifier.reset,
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
                            v.meaningFa.contains(_query) ||
                            v.prefix.toLowerCase().contains(_query))
                        .toList();

                // Prinzip 9 (wie Deck ③/④): Zeilen wie in «Alle Wörter» —
                // Satzkarten, Mutterkarte, Wortkarte, Präpositionskarte.
                // Lukas 2026-12-09: Etikett «جداشدنی / جدانشدنی» an der
                // Wortkarte jeder Zeile und oben der Weg zur آموزش ویژه.
                final ja = AppL10n.t(context, 'trenn_etikett_ja');
                final nein = AppL10n.t(context, 'trenn_etikett_nein');
                return DeckKartenListe(
                  kartenIds: [for (final v in list) ...v.karten],
                  etiketten: {
                    for (final v in list)
                      if (v.karte case final k?)
                        if (v.trennbar case final t?) k: t ? ja : nein,
                  },
                  kopf: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
                    child: Card(
                      key: const ValueKey('trenn_lehre_kopf'),
                      margin: EdgeInsets.zero,
                      child: ListTile(
                        leading: const Icon(Icons.star_rounded),
                        title: Text(AppL10n.t(context, 'trenn_lehre_kopf')),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => context.push(AppRoutes.trennbarGrammar),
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

