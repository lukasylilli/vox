// FILE: lib/features/grammatik/screens/grammatik_home_screen.dart
// PURPOSE: Grammatik-Home — EIN Katalog. Oben Suche und Filterknopf (wie
//          «Alle Wörter» und Prüfungen::Übungen), darunter die Ordner. Wie
//          sie liegen (Thema › Niveau, Niveau › Thema, Lektionen,
//          Satzglieder, A–Z), wählt der Nutzer auf der Filterseite — hier
//          stehen dafür keine Knöpfe mehr (Lukas 2026-12-25). Mit Suche oder
//          Filter: die Liste der Treffer.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/widgets/deutsch_text.dart';
import '../../../core/widgets/such_filter_zeile.dart';
import '../../../core/widgets/vox_badge.dart';
import '../controllers/grammar_catalog_controller.dart';
import '../models/grammar_catalog.dart';
import '../models/grammatik_filter.dart';
import '../models/grammatik_ordner.dart';
import '../widgets/katalog_eintrag_tile.dart';
import '../widgets/katalog_frage_tile.dart';
import 'grammatik_filter_screen.dart';
import 'grammatik_ordner_screen.dart';

class GrammatikHomeScreen extends ConsumerStatefulWidget {
  const GrammatikHomeScreen({super.key});

  @override
  ConsumerState<GrammatikHomeScreen> createState() =>
      _GrammatikHomeScreenState();
}

class _GrammatikHomeScreenState extends ConsumerState<GrammatikHomeScreen> {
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
    final ansicht      = ref.watch(grammatikAnsichtProvider);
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
                    : ansicht == GrammatikAnsicht.alphabetisch
                        ? _alphabetView(context, katalog)
                        : grammatikBereichZeilen(
                            context, katalog, ansicht, const []),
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
    final fragen = grammatikFragenFiltern(katalog, filter, suche: _suche);
    if (liste.isEmpty && fragen.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.all(AppSizes.lg),
          child: Text(AppL10n.t(context, 'empty_filter'),
              textAlign: TextAlign.center),
        ),
      ];
    }
    return [
      ..._lektionenView(context, katalog, liste),
      if (fragen.isNotEmpty) ...[
        Padding(
          key: const ValueKey('treffer_fragen'),
          padding: const EdgeInsets.symmetric(vertical: AppSizes.sm),
          child: DeutschText('Häufige Fragen',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700)),
        ),
        for (final f in fragen) KatalogFrageTile(frage: f, mitNiveau: true),
      ],
    ];
  }

  /// Treffer je Niveau, mit dem Ordner jeder Lektion.
  List<Widget> _lektionenView(BuildContext context, GrammatikKatalog katalog,
          List<KatalogEintrag> eintraege) =>
      [
        for (final level in katalogNiveaus)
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
            for (final e in hier)
              KatalogEintragTile(eintrag: e, ort: katalog.ortVon(e)),
          ],
      ];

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
            KatalogEintragTile(eintrag: e, ort: katalog.ortVon(e)),
        ],
      ];
}

