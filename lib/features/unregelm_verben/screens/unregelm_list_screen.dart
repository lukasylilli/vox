// FILE: lib/features/unregelm_verben/screens/unregelm_list_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/widgets/filter_accordion.dart';
import '../../../core/widgets/filter_chip_bar.dart';
import '../../../core/widgets/vox_search_field.dart';
import '../controllers/unregelm_controller.dart';
import '../models/unregelm_verb.dart';
import '../../../core/widgets/vox_button.dart';
import '../../auswendiglernen/widgets/deck_karten_liste.dart';
import '../../leitner/data/standard_decks.dart' show standardDeckPraefix;
import '../../leitner/data/unregelm_fragen.dart' show unregelmAblautEtikett;
import '../../vokabular/controllers/vokabular_controller.dart'
    show vokabIndexByIdProvider;
import '../../leitner/screens/uebung_sitzung_screen.dart';

/// Buch-Deck dieses Auswendiglernen-Decks im Leitner (Prinzip 8).
const unregelmBuchDeck = '${standardDeckPraefix}buch:unregelmaessige_verben';

class UnregelmListScreen extends ConsumerStatefulWidget {
  const UnregelmListScreen({super.key});

  @override
  ConsumerState<UnregelmListScreen> createState() =>
      _UnregelmListScreenState();
}

class _UnregelmListScreenState extends ConsumerState<UnregelmListScreen> {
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

  static const _classOptions = [
    FilterOption(value: 'stark',     label: 'stark'),
    FilterOption(value: 'gemischt',  label: 'gemischt'),
    FilterOption(value: 'modal',     label: 'modal'),
    FilterOption(value: 'irregular', label: 'irregulär'),
  ];

  static const _topicOptions = [
    FilterOption(value: 'daily-life',    label: 'topic_daily_life'),
    FilterOption(value: 'economy',       label: 'topic_economy'),
    FilterOption(value: 'emotions',      label: 'topic_emotions'),
    FilterOption(value: 'general',       label: 'topic_general'),
    FilterOption(value: 'health',        label: 'topic_health'),
    FilterOption(value: 'legal',         label: 'topic_legal'),
    FilterOption(value: 'media-news',    label: 'topic_media'),
    FilterOption(value: 'relationships', label: 'topic_relationships'),
    FilterOption(value: 'school',        label: 'topic_school'),
    FilterOption(value: 'travel',        label: 'topic_travel'),
    FilterOption(value: 'work',          label: 'topic_work'),
  ];

  Map<String, String> _activeFilters(UnregelmFilter f) {
    final m = <String, String>{};
    for (final l in f.cefrLevels) {
      m[l] = 'level:$l';
    }
    for (final c in f.verbClasses) {
      m[c.labelDe] = 'class:${c.name}';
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

  void _removeFilter(String encoded, UnregelmFilterNotifier n) {
    if (encoded.startsWith('level:')) {
      n.toggleLevel(encoded.substring(6));
    } else if (encoded.startsWith('class:')) {
      final c = VerbClass.values
          .firstWhere((v) => v.name == encoded.substring(6));
      n.toggleClass(c);
    } else if (encoded.startsWith('topic:')) {
      n.toggleTopic(encoded.substring(6));
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = ref.watch(filteredUnregelmProvider);
    final filter   = ref.watch(unregelVerbenFilterProvider);
    final notifier = ref.read(unregelVerbenFilterProvider.notifier);
    final activeMap = _activeFilters(filter);

    return Scaffold(
      appBar: AppBar(
        title: Text(AppL10n.t(context, 'unregelm_title')),
        actions: [
          // Freie Übung (wie Deck ③–⑤): alle Karten des Buch-Decks, ohne
          // Limit und ohne Fortschritt (Leitner-Übung: im Leitner).
          VoxIconButton(
            key: const ValueKey('deck_uebungen'),
            icon: Icons.fitness_center_rounded,
            tooltip: AppL10n.t(context, 'uebungen_titel'),
            onPressed: () =>
                uebungAuswahlZeigen(context, unregelmBuchDeck, frei: true),
          ),
          VoxIconButton(
            icon: Icons.menu_book_rounded,
            tooltip  : AppL10n.t(context, 'view_grammar'),
            onPressed: () => context.push(AppRoutes.unregelVerbenGrammar),
          ),
          // Prüfung nach Lektionen (ersetzt das alte Quiz, wie Deck ①–⑤).
          VoxIconButton(
            key: const ValueKey('deck_pruefung'),
            icon: Icons.assignment_turned_in_rounded,
            tooltip  : AppL10n.t(context, 'lektion_pruefung'),
            onPressed: () =>
                context.push(AppRoutes.lektionen(unregelmBuchDeck)),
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
              hint      : AppL10n.t(context, 'search_unregelm'),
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
                  label   : 'Typ',
                  options : _classOptions,
                  selected: filter.verbClasses.map((c) => c.name).toSet(),
                  onChanged: (v, _) => notifier.toggleClass(
                      VerbClass.values.firstWhere((c) => c.name == v)),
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
                            v.principalParts.praeteritum
                                .toLowerCase()
                                .contains(_query) ||
                            v.meaningFa.contains(_query))
                        .toList();

                // Prinzip 9 (wie Deck ③–⑤, Lukas 2026-12-13: «in zwei
                // Orten — Wortschatz und Auswendiglernen»): Zeilen wie in
                // «Alle Wörter» = die Karten der Deck-Bedeutung. Etikett =
                // Lautgruppe der KARTE (wie die Übung unregelm_ablaut; nur
                // starke Verben — Regel 3: lieber keins als ein falsches).
                final byId = ref.watch(vokabIndexByIdProvider).valueOrNull ??
                    const <String, Map<String, dynamic>>{};
                return DeckKartenListe(
                  kartenIds: [
                    for (final v in list)
                      if (v.karte case final k?) k,
                  ],
                  etiketten: {
                    for (final v in list)
                      if (v.karte case final k?)
                        if (byId[k] case final e?)
                          if (unregelmAblautEtikett(e) case final a?) k: a,
                  },
                  // آموزش ویژه (Lukas 2026-12-09, Deck ⑥ (ه)) ⇒ Grammatik.
                  kopf: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
                    child: Card(
                      key: const ValueKey('unregelm_lehre_kopf'),
                      margin: EdgeInsets.zero,
                      child: ListTile(
                        leading: const Icon(Icons.star_rounded),
                        title:
                            Text(AppL10n.t(context, 'unregelm_lehre_kopf')),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () =>
                            context.push(AppRoutes.unregelVerbenGrammar),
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
