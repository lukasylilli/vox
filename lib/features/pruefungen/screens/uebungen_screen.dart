// FILE: lib/features/pruefungen/screens/uebungen_screen.dart
// PHASE: Übungen — eine Sammlung, vier Orte (Lukas 2026-12-17,
//        docs/zukunft/UEBUNGEN.md «🗂️»)
// PURPOSE: Prüfungen::Übungen — DER Ort aller Übungen. Aussehen wie «Alle
//          Wörter» (Wortschatz): Suche + Filterknopf mit Zahl, Chips der
//          aktiven Filter, Liste. Filter (eigene Seite, uebungen_filter_screen):
//          Niveau (A1…C2) · Lektion (20 Wörter, wie die Leitner-Decks
//          «Übungen › Niveau › Deck › Lektion») · Thema (Deck) · Übungsart.
//          Die Liste ist nach «Niveau · Lektion» gegliedert; jede Zeile =
//          eine Übung (Wort + Übungsart). Üben = freie Übung: ohne Limit,
//          OHNE Fortschritt (Lukas: «جعبه ها فقط در خود لایتنر عوض میشن»),
//          der Reihe nach; Falsches kommt in derselben Sitzung wieder.
//          Auswendiglernen und Grammatik bauen KEINE eigene Seite: sie öffnen
//          diese mit ?thema=… (AppRoutes.uebungenThema) bzw. eine
//          Grammatik-Lektion mit ?grammatik=<slug> (AppRoutes.uebungenGrammatik,
//          Stufe 2 «alte Übungen ordnen», 2026-12-17). Grammatik-Übungen
//          stehen in jedem Niveau nach den Wort-Übungen, Kopf «Niveau ·
//          Grammatik», Zeile = Titel der Lektion + Übungsart.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/filter_chip_bar.dart';
import '../../../core/widgets/vox_button.dart';
import '../../../core/widgets/vox_search_field.dart';
import '../../leitner/data/standard_decks.dart'
    show uebungenOhneDeck, uebungenOhneDeckName;
import '../../vokabular/controllers/vokabular_controller.dart';
import '../controllers/feste_uebungen_controller.dart';
import '../controllers/uebungen_controller.dart';
import '../data/feste_uebungen.dart';
import '../data/uebungen_katalog.dart';
import 'uebungen_sitzung_screen.dart';

class UebungenScreen extends ConsumerStatefulWidget {
  const UebungenScreen({super.key, this.thema, this.grammatik});

  /// Aus Auswendiglernen/Grammatik: nur dieses Thema (Buch-id).
  final String? thema;

  /// Aus einer Grammatik-Lektion: nur ihre Übungen (slug).
  final String? grammatik;

  @override
  ConsumerState<UebungenScreen> createState() => _UebungenScreenState();
}

class _UebungenScreenState extends ConsumerState<UebungenScreen> {
  final _such = TextEditingController();
  String _suche = '';

  @override
  void initState() {
    super.initState();
    _such.addListener(
        () => setState(() => _suche = _such.text.toLowerCase().trim()));
    final t = widget.thema;
    final g = widget.grammatik;
    if (t != null && t.isNotEmpty) {
      // Nach dem ersten Bild: Provider dürfen im Aufbau nicht ändern.
      WidgetsBinding.instance.addPostFrameCallback(
          (_) => ref.read(uebungenFilterProvider.notifier).nurThema(t));
    } else if (g != null && g.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback(
          (_) => ref.read(uebungenFilterProvider.notifier).nurGrammatik(g));
    }
  }

  @override
  void dispose() {
    _such.dispose();
    super.dispose();
  }

  void _ueben(List<UebungEintrag> liste, int ab) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => UebungenSitzungScreen(eintraege: liste.sublist(ab)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final katalogAsync = ref.watch(uebungenKatalogProvider);
    final byId = ref.watch(vokabIndexByIdProvider).valueOrNull ??
        const <String, Map<String, dynamic>>{};
    final themen = ref.watch(uebungenThemenProvider).valueOrNull ?? const [];
    final gThemen =
        ref.watch(uebungenGrammatikThemenProvider).valueOrNull ?? const [];
    final filter = ref.watch(uebungenFilterProvider);
    final notifier = ref.read(uebungenFilterProvider.notifier);
    final cs = Theme.of(context).colorScheme;
    final fest = ref.watch(festeUebungenProvider).valueOrNull ?? const {};
    final textVon = uebungTextVon(byId, gThemen, fest);
    final deckName = {for (final t in themen) t.id: t.name};

    final chips = <String, String>{
      for (final b in UebungenBereich.values)
        for (final w in filter.werte(b))
          uebungenBeschriftung(context, b, w, themen, gThemen): '${b.name}:$w',
    };

    return Scaffold(
      appBar: AppBar(title: const Text('Übungen')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Row(
              children: [
                Expanded(
                  child: VoxSearchField(
                    controller: _such,
                    hint: AppL10n.t(context, 'search_words'),
                    showClear: _suche.isNotEmpty,
                  ),
                ),
                const SizedBox(width: 8),
                Badge(
                  key: const ValueKey('uebungen_filter_knopf'),
                  isLabelVisible: !filter.istLeer,
                  label: Text(Formatters.digits(filter.anzahlAktiv)),
                  backgroundColor: cs.primary,
                  textColor: cs.onPrimary,
                  child: VoxIconButton(
                    icon: Icons.tune_rounded,
                    variant: filter.istLeer
                        ? VoxIconVariant.outlined
                        : VoxIconVariant.filled,
                    tooltip: AppL10n.t(context, 'filter_title'),
                    onPressed: () => context.push(
                        '${AppRoutes.uebungenFilter}'
                        '${_suche.isEmpty ? '' : '?suche=${Uri.encodeQueryComponent(_suche)}'}'),
                  ),
                ),
              ],
            ),
          ),
          if (chips.isNotEmpty) ...[
            const SizedBox(height: 4),
            FilterChipBar(
              activeFilters: chips,
              onRemove: (kodiert) {
                final i = kodiert.indexOf(':');
                final b = UebungenBereich.values
                    .firstWhere((x) => x.name == kodiert.substring(0, i));
                notifier.entfernen(b, kodiert.substring(i + 1));
              },
              onClearAll: notifier.allesLoeschen,
            ),
          ],
          const Divider(height: 12),
          Expanded(
            child: katalogAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('$e')),
              data: (k) {
                final liste = uebungenFiltern(k, filter,
                    suche: _suche, textVon: textVon);
                if (liste.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSizes.lg),
                      child: Text(AppL10n.t(context, 'empty_filter'),
                          textAlign: TextAlign.center),
                    ),
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: ListView.builder(
                        key: const ValueKey('uebungen_liste'),
                        padding: const EdgeInsets.fromLTRB(0, 4, 0, 16),
                        itemCount: liste.length,
                        itemBuilder: (_, i) {
                          final e = liste[i];
                          // Überschrift = Ordner im Leitner: Niveau · Deck ·
                          // Lektion (Lukas 2026-12-22).
                          String teilVon(UebungEintrag x) {
                            final o = k.ort(x, filter.themen);
                            if (o == null) {
                              return festeGruppen[x.gruppe] ?? x.gruppe;
                            }
                            final deck = o.deck == uebungenOhneDeck
                                ? uebungenOhneDeckName
                                : deckName[o.deck] ?? o.deck;
                            return '$deck · Lektion ${o.lektion}';
                          }

                          final neu = i == 0 ||
                              liste[i - 1].niveau != e.niveau ||
                              teilVon(liste[i - 1]) != teilVon(e);
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (neu)
                                _Kopf(
                                    niveau: e.niveau,
                                    teil: teilVon(e)),
                              UebungZeile(
                                key: ValueKey(e.istFest
                                    ? 'uebung_f_${e.fest}'
                                    : 'uebung_${e.wortId}_${e.uebung}'),
                                wort: textVon(e),
                                art: AppL10n.t(context, 'uebung_${e.uebung}'),
                                onTap: () => _ueben(liste, i),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                    SafeArea(
                      top: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                            AppSizes.md, AppSizes.sm, AppSizes.md, AppSizes.sm),
                        child: VoxButton.primary(
                          key: const ValueKey('uebungen_starten'),
                          label: AppL10n.tf(context, 'uebungen_starten_n',
                              {'n': Formatters.digits(liste.length)}),
                          icon: Icons.play_arrow_rounded,
                          expand: true,
                          onPressed: () => _ueben(liste, 0),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Text einer Zeile (und der Suche): Wort der Karte · Titel der
/// Grammatik-Lektion · Ausdruck/Satz einer Deck-Übung ([fest]).
String Function(UebungEintrag) uebungTextVon(
    Map<String, Map<String, dynamic>> byId,
    List<({String id, String name})> grammatik,
    [Map<String, FesteUebung> fest = const {}]) {
  final titel = {for (final g in grammatik) g.id: g.name};
  return (e) {
    if (e.istGrammatik) return titel[e.grammatikLektion] ?? e.grammatikLektion;
    if (e.istFest) return fest[e.fest]?.uebung.loesung ?? e.fest;
    return byId[e.wortId]?['wort'] as String? ?? e.wortId;
  };
}

/// Beschriftung eines Filterwerts (Knopf und Chip).
String uebungenBeschriftung(
        BuildContext context,
        UebungenBereich b,
        String wert,
        List<({String id, String name})> themen,
        [List<({String id, String name})> grammatik = const []]) =>
    switch (b) {
      UebungenBereich.niveau => wert.toUpperCase(),
      UebungenBereich.lektion => 'Lektion $wert',
      UebungenBereich.thema => themen
              .where((t) => t.id == wert)
              .map((t) => t.name)
              .firstOrNull ??
          wert,
      UebungenBereich.grammatik => grammatik
              .where((t) => t.id == wert)
              .map((t) => t.name)
              .firstOrNull ??
          wert,
      UebungenBereich.art => AppL10n.t(context, 'uebung_$wert'),
    };

class _Kopf extends StatelessWidget {
  const _Kopf({required this.niveau, required this.teil});
  final String niveau;

  /// «Reflexivverben · Lektion 3» · «Grammatik» · Name des Decks (Quiz)
  final String teil;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: Text(
          '${niveau.toUpperCase()} · $teil',
          textDirection: TextDirection.ltr,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: Theme.of(context).colorScheme.primary),
        ),
      );
}

/// EINE Übung als Zeile (Prüfungen::Übungen und Seite eines Übungs-Decks im
/// Leitner): Wort/Ausdruck/Lektion + Übungsart, Tippen startet sie.
class UebungZeile extends StatelessWidget {
  const UebungZeile(
      {super.key, required this.wort, required this.art, required this.onTap});
  final String wort;
  final String art;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
        dense: true,
        leading: const Icon(Icons.fitness_center_rounded, size: 20),
        title: Text(wort,
            textDirection: TextDirection.ltr,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(art),
        trailing: const Icon(Icons.play_arrow_rounded),
        onTap: onTap,
      );
}
