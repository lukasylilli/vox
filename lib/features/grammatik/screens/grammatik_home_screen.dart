// FILE: lib/features/grammatik/screens/grammatik_home_screen.dart
// DEPS: grammar_catalog_controller.dart, katalog_eintrag_tile.dart, app_routes.dart
// PURPOSE: Grammatik-Home (Stufe G1, GRAMMATIK_MAP.md) — EIN Katalog. Oben
//          Suche und Filter (Niveau · Thema · Lektion · Deck · Prüfung; Lukas
//          2026-12-25) ⇒ Liste der Treffer; sonst eine von fünf Ansichten:
//          Niveau (A1–C2) · Thema · Lektionen (Lernpfad) · Satzglieder ·
//          A–Z (Glossar, G8 2026-11-16)
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/vox_colors.dart';
import '../controllers/grammar_catalog_controller.dart';
import '../models/grammar_catalog.dart';
import '../widgets/katalog_eintrag_tile.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/widgets/such_filter_zeile.dart';
import '../../../core/widgets/vox_badge.dart';
import '../models/grammatik_filter.dart';
import 'grammatik_filter_screen.dart';

class GrammatikHomeScreen extends ConsumerStatefulWidget {
  const GrammatikHomeScreen({super.key});

  @override
  ConsumerState<GrammatikHomeScreen> createState() =>
      _GrammatikHomeScreenState();
}

class _GrammatikHomeScreenState extends ConsumerState<GrammatikHomeScreen> {
  static const _levels = ['a1', 'a2', 'b1', 'b2', 'c1', 'c2'];

  final _such = TextEditingController();
  String _suche = '';

  @override
  void initState() {
    super.initState();
    _such.addListener(
        () => setState(() => _suche = _such.text.toLowerCase().trim()));
  }

  @override
  void dispose() {
    _such.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final katalogAsync = ref.watch(grammatikKatalogProvider);
    final mode         = ref.watch(grammatikSortModeProvider);
    final filter       = ref.watch(grammatikFilterProvider);
    final notifier     = ref.read(grammatikFilterProvider.notifier);
    final treffer      = !filter.istLeer || _suche.isNotEmpty;

    return Scaffold(
      appBar: AppBar(title: const Text('Grammatik')),
      body: katalogAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error  : (e, _) => Center(child: Text('${AppL10n.t(context, 'error')}: $e')),
        data   : (katalog) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SuchFilterZeile(
              name: 'grammatik',
              controller: _such,
              hinweis: AppL10n.t(context, 'grammatik_suchen'),
              aktiv: filter.anzahlAktiv,
              onFilter: () => context.push('${AppRoutes.grammatikFilter}'
                  '${_suche.isEmpty ? '' : '?suche=${Uri.encodeQueryComponent(_suche)}'}'),
              chips: {
                for (final b in GrammatikBereich.values)
                  for (final w in filter.werte(b))
                    grammatikBeschriftung(katalog, b, w, chip: true):
                        '${b.name}:$w',
              },
              onEntfernen: (kodiert) {
                final i = kodiert.indexOf(':');
                notifier.umschalten(
                    GrammatikBereich.values.byName(kodiert.substring(0, i)),
                    kodiert.substring(i + 1));
              },
              onAlleLoeschen: notifier.allesLoeschen,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppSizes.md),
                children: treffer
                    ? _trefferView(context, katalog, filter)
                    : [
                        _SortModeChips(
                          mode    : mode,
                          onChanged: (m) => ref
                              .read(grammatikSortModeProvider.notifier)
                              .set(m),
                        ),
                        const SizedBox(height: AppSizes.md),
                        ...switch (mode) {
                          GrammatikSortMode.niveau =>
                            _niveauView(context, katalog),
                          GrammatikSortMode.thema =>
                            _themaView(context, katalog),
                          GrammatikSortMode.lektionen =>
                            _lektionenView(context, katalog.eintraege),
                          GrammatikSortMode.satzglieder =>
                            _satzgliederView(context, katalog),
                          GrammatikSortMode.alphabetisch =>
                            _alphabetView(context, katalog),
                        },
                      ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Treffer von Suche und Filter ───────────────────────────────────────────

  List<Widget> _trefferView(
      BuildContext context, GrammatikKatalog katalog, GrammatikFilter filter) {
    final liste = grammatikFiltern(katalog, filter, suche: _suche);
    if (liste.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.all(AppSizes.lg),
          child: Text(AppL10n.t(context, 'empty_filter'),
              textAlign: TextAlign.center),
        ),
      ];
    }
    return _lektionenView(context, liste);
  }

  // ── Ansicht: Niveau (A1–C2) ────────────────────────────────────────────────

  List<Widget> _niveauView(BuildContext context, GrammatikKatalog katalog) => [
        GridView.builder(
          shrinkWrap: true,
          physics   : const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount  : 2,
            mainAxisSpacing : AppSizes.md,
            crossAxisSpacing: AppSizes.md,
            childAspectRatio: 1.3,
          ),
          itemCount  : _levels.length,
          itemBuilder: (_, i) {
            final level = _levels[i];
            return _LevelCard(
              level: level,
              count: katalog.byNiveau(level).length,
              color: VoxColors.cefr(level),
              onTap: () => context.push(
                AppRoutes.grammatikKatalog('niveau', level),
              ),
            );
          },
        ),
      ];

  // ── Ansicht: Thema ─────────────────────────────────────────────────────────

  List<Widget> _themaView(BuildContext context, GrammatikKatalog katalog) =>
      katalog.themen
          .map((t) => _GruppenTile(
                icon    : t.icon,
                color   : t.color,
                titleDe : t.de,
                titleFa : AppL10n.meaning(context, fa: t.fa, en: t.en),
                count   : katalog.byThema(t.id).length,
                onTap   : () => context.push(
                  AppRoutes.grammatikKatalog('thema', t.id),
                ),
              ))
          .toList();

  // ── Ansicht: Lektionen (je Niveau ab Lektion 1) ────────────────────────────

  List<Widget> _lektionenView(
          BuildContext context, List<KatalogEintrag> eintraege) =>
      [
        for (final level in _levels)
          if ([for (final e in eintraege) if (e.niveau == level) e]
              case final hier when hier.isNotEmpty) ...[
            Padding(
              key: ValueKey('lektionen_$level'),
              padding: const EdgeInsets.symmetric(vertical: AppSizes.sm),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: VoxBadge.level(level),
              ),
            ),
            for (final e in hier) KatalogEintragTile(eintrag: e),
          ],
      ];

  // ── Ansicht: Satzglieder ───────────────────────────────────────────────────

  List<Widget> _satzgliederView(
          BuildContext context, GrammatikKatalog katalog) =>
      katalog.satzglieder
          .map((s) => _GruppenTile(
                icon    : s.icon,
                color   : Theme.of(context).colorScheme.primary,
                titleDe : s.de,
                titleFa : AppL10n.meaning(context, fa: s.fa, en: s.en),
                count   : katalog.bySatzglied(s.id).length,
                onTap   : () => context.push(
                  AppRoutes.grammatikKatalog('satzglied', s.id),
                ),
              ))
          .toList();

  // ── Ansicht: A–Z (Glossar) ─────────────────────────────────────────────────

  List<Widget> _alphabetView(BuildContext context, GrammatikKatalog katalog) =>
      [
        for (final g in katalog.alphabetisch) ...[
          Padding(
            key: ValueKey('glossar_${g.buchstabe}'),
            padding: const EdgeInsets.fromLTRB(
                AppSizes.xs, AppSizes.sm, AppSizes.xs, AppSizes.sm),
            child: Text(
              g.buchstabe,
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.left,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: Theme.of(context).colorScheme.primary,
                  ),
            ),
          ),
          for (final e in g.eintraege)
            KatalogEintragTile(
              eintrag     : e,
              leadingIcon : katalog.thema(e.thema)?.icon ??
                  Icons.menu_book_rounded,
              leadingColor: katalog.thema(e.thema)?.color,
            ),
        ],
      ];
}

// ─── Ansicht-Umschalter ──────────────────────────────────────────────────────

class _SortModeChips extends StatelessWidget {
  const _SortModeChips({required this.mode, required this.onChanged});

  final GrammatikSortMode mode;
  final ValueChanged<GrammatikSortMode> onChanged;

  static const _labels = {
    GrammatikSortMode.niveau     : 'Niveau',
    GrammatikSortMode.thema      : 'Thema',
    GrammatikSortMode.lektionen  : 'Lektionen',
    GrammatikSortMode.satzglieder: 'Satzglieder',
    GrammatikSortMode.alphabetisch: 'A–Z',
  };

  @override
  Widget build(BuildContext context) {
    // Wrap statt waagrechtem Rollen (G8, 2026-11-16): mit fünf Ansichten lag
    // «A–Z» auf dem Handy unsichtbar rechts außerhalb — jetzt stehen alle
    // Knöpfe sichtbar, notfalls in zwei Zeilen.
    return Wrap(
      spacing   : AppSizes.sm,
      runSpacing: AppSizes.xs,
      children: [
        for (final m in GrammatikSortMode.values)
          ChoiceChip(
            key     : ValueKey('ansicht_${m.name}'),
            label   : Text(_labels[m]!),
            selected: mode == m,
            onSelected: (_) => onChanged(m),
          ),
      ],
    );
  }
}

// ─── Level-Karte (Niveau-Ansicht) ────────────────────────────────────────────

class _LevelCard extends StatelessWidget {
  const _LevelCard({
    required this.level,
    required this.count,
    required this.color,
    required this.onTap,
  });

  final String       level;
  final int          count;
  final Color        color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme  = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin  : Alignment.topLeft,
            end    : Alignment.bottomRight,
            colors : [
              color.withValues(alpha: isDark ? 0.7 : 0.85),
              color.withValues(alpha: isDark ? 0.4 : 0.6),
            ],
          ),
          borderRadius: BorderRadius.circular(AppSizes.radiusLg),
          boxShadow: [
            BoxShadow(
              color : color.withValues(alpha: 0.3),
              blurRadius: 8, offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment : MainAxisAlignment.spaceBetween,
            children: [
              Text(
                level.toUpperCase(),
                style: const TextStyle(
                  color     : Colors.white,
                  fontSize  : 28,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                ),
              ),
              Text(
                count == 0 ? AppL10n.t(context, 'no_topics') : AppL10n.tf(context, 'n_topics', {'n': '$count'}),
                style: const TextStyle(
                  color  : Colors.white70,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Gruppen-Kachel (Thema-/Satzglieder-Ansicht) ─────────────────────────────

class _GruppenTile extends StatelessWidget {
  const _GruppenTile({
    required this.icon,
    required this.color,
    required this.titleDe,
    required this.titleFa,
    required this.count,
    required this.onTap,
  });

  final IconData     icon;
  final Color        color;
  final String       titleDe;
  final String       titleFa;
  final int          count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppSizes.sm),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.15),
          child: Icon(icon, color: color, size: 20),
        ),
        title: Text(titleDe,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(titleFa, maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$count',
              style: TextStyle(
                color     : color,
                fontWeight: FontWeight.w700,
              ),
            ),
            const Icon(Icons.chevron_right_rounded),
          ],
        ),
        onTap: onTap,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}
