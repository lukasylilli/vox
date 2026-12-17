// FILE: lib/features/konnektoren/screens/konnektoren_home_screen.dart
// PURPOSE: Deck ⑧ Konnektoren in Auswendiglernen (Lukas 2026-12-16, ۴ک (ج)):
//          Suche + Filter (Niveau, Art, Semantik) bleiben; die Zeilen sind
//          GENAU wie in «Alle Wörter» (Prinzip 9) — je Deck-Zeile die Karte
//          der Deck-Bedeutung (Feld `karte`), davor ihre Satzkarten (deck
//          «konnektoren»); Etikett = Art des Konnektors (Nebensatz,
//          Inversion …). Oben: freie Übung, Grammatik, Prüfung nach
//          Lektionen (wie Deck ③–⑦); über der Liste die Karte «آموزش ویژه»
//          (⇒ Grammatik). Antippen ⇒ Wortseite.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/widgets/filter_accordion.dart';
import '../../../core/widgets/filter_chip_bar.dart';
import '../../../core/widgets/vox_search_field.dart';
import '../controllers/konnektoren_controller.dart';
import '../models/konnektor.dart';
import '../../../core/widgets/vox_button.dart';
import '../../auswendiglernen/widgets/deck_karten_liste.dart';
import '../../leitner/data/standard_decks.dart' show standardDeckPraefix;
import '../../leitner/screens/uebung_sitzung_screen.dart';

/// Buch-Deck dieses Auswendiglernen-Decks im Leitner (Prinzip 8).
const konnektorenBuchDeck = '${standardDeckPraefix}buch:konnektoren';

class KonnektorenHomeScreen extends ConsumerStatefulWidget {
  const KonnektorenHomeScreen({super.key});

  @override
  ConsumerState<KonnektorenHomeScreen> createState() =>
      _KonnektorenHomeScreenState();
}

class _KonnektorenHomeScreenState
    extends ConsumerState<KonnektorenHomeScreen> {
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

  static final _typeOptions = ConnectorType.values
      .map((ct) => FilterOption(value: ct.name, label: ct.labelDe))
      .toList();

  static final _semantikOptions = SemanticRole.values
      .map((sr) => FilterOption(value: sr.name, label: sr.labelFa))
      .toList();

  // ─── active filter chip map ───────────────────────────────────────────────

  Map<String, String> _activeFilters(KonnektorFilter f) {
    final m = <String, String>{};
    for (final lvl in f.cefrLevels) {
      m[lvl] = 'level:$lvl';
    }
    for (final ct in f.connectorTypes) {
      m[ct.labelDe] = 'type:${ct.name}';
    }
    for (final sr in f.semanticRoles) {
      m[sr.labelFa] = 'role:${sr.name}';
    }
    return m;
  }

  void _removeFilter(String encoded, KonnektorFilterNotifier n) {
    if (encoded.startsWith('level:')) {
      n.toggleCefr(encoded.substring(6));
    } else if (encoded.startsWith('type:')) {
      final ct = ConnectorType.values
          .firstWhere((c) => c.name == encoded.substring(5));
      n.toggleType(ct);
    } else if (encoded.startsWith('role:')) {
      final sr = SemanticRole.values
          .firstWhere((s) => s.name == encoded.substring(5));
      n.toggleSemanticRole(sr);
    }
  }

  // ─── build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final filteredAsync = ref.watch(filteredKonnektorenProvider);
    final filter        = ref.watch(konnektorFilterProvider);
    final notifier      = ref.read(konnektorFilterProvider.notifier);
    final activeFilters = _activeFilters(filter);

    return Scaffold(
      appBar: AppBar(
        title: Text(AppL10n.t(context, 'konnektoren_title')),
        actions: [
          // Freie Übung: alle Karten des Buch-Decks, ohne Limit und ohne
          // Fortschritt (Leitner-Übung: im Leitner).
          VoxIconButton(
            key: const ValueKey('deck_uebungen'),
            icon: Icons.fitness_center_rounded,
            tooltip: AppL10n.t(context, 'uebungen_titel'),
            onPressed: () =>
                uebungAuswahlZeigen(context, konnektorenBuchDeck, frei: true),
          ),
          VoxIconButton(
            icon: Icons.menu_book_rounded,
            tooltip: AppL10n.t(context, 'view_grammar'),
            onPressed: () => context.push(AppRoutes.konnektorenGrammar),
          ),
          // Prüfung nach Lektionen (ersetzt das alte Quiz, wie Deck ①–⑦).
          VoxIconButton(
            key: const ValueKey('deck_pruefung'),
            icon: Icons.assignment_turned_in_rounded,
            tooltip: AppL10n.t(context, 'lektion_pruefung'),
            onPressed: () =>
                context.push(AppRoutes.lektionen(konnektorenBuchDeck)),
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
              hint      : AppL10n.t(context, 'search_konnektoren'),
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
                  label   : 'Art',
                  options : _typeOptions,
                  selected: filter.connectorTypes.map((ct) => ct.name).toSet(),
                  onChanged: (v, _) => notifier.toggleType(
                      ConnectorType.values.firstWhere((c) => c.name == v)),
                ),
                FilterAccordion(
                  label   : 'Semantik',
                  options : _semantikOptions,
                  selected: filter.semanticRoles.map((sr) => sr.name).toSet(),
                  onChanged: (v, _) => notifier.toggleSemanticRole(
                      SemanticRole.values.firstWhere((s) => s.name == v)),
                ),
              ],
            ),
          ),

          // ── active filter bar ─────────────────────────────────────────────
          if (activeFilters.isNotEmpty) ...[
            const SizedBox(height: 4),
            FilterChipBar(
              activeFilters: activeFilters,
              onRemove     : (v) => _removeFilter(v, notifier),
              onClearAll   : notifier.reset,
            ),
          ],

          const Divider(height: 12),

          // ── results ───────────────────────────────────────────────────────
          Expanded(
            child: filteredAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error  : (e, _) => Center(child: Text('$e')),
              data   : (all) {
                final list = _query.isEmpty
                    ? all
                    : all.where((k) =>
                        k.connector.toLowerCase().contains(_query) ||
                        k.meaningFa.contains(_query) ||
                        k.meaningEn.toLowerCase().contains(_query)).toList();

                // Prinzip 9: Zeilen wie in «Alle Wörter» = die Karten der
                // Deck-Bedeutung (gleiche Karte nur einmal, z. B. der/die/
                // das ⇒ pronomen_der), davor ihre Satzkarten.
                final ids = <String>[];
                final etiketten = <String, String>{};
                for (final k in list) {
                  final id = k.karte;
                  if (id == null || ids.contains(id)) continue;
                  ids.add(id);
                  etiketten[id] = k.connectorType.labelDe;
                }
                return DeckKartenListe(
                  deck: 'konnektoren',
                  kartenIds: ids,
                  etiketten: etiketten,
                  // آموزش ویژه (Lukas 2026-12-16, Deck ⑧ (ه)) ⇒ Grammatik.
                  kopf: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
                    child: Card(
                      key: const ValueKey('konn_lehre_kopf'),
                      margin: EdgeInsets.zero,
                      child: ListTile(
                        leading: const Icon(Icons.star_rounded),
                        title: Text(AppL10n.t(context, 'konn_lehre_kopf')),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () =>
                            context.push(AppRoutes.konnektorenGrammar),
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
