// FILE: lib/features/pruefungen/screens/uebungen_screen.dart
// PHASE: Übungen — eine Sammlung, vier Orte (Lukas 2026-12-17,
//        docs/zukunft/UEBUNGEN.md «🗂️»); Ordner Lukas 2026-12-25
//        (docs/zukunft/STRUKTUR_GRAMMATIK_UEBUNGEN.md)
// PURPOSE: Prüfungen::Übungen — DER Ort aller Übungen. Oben Suche und
//          Filterknopf (wie «Alle Wörter»). Ohne Suche und Filter: Ordner
//          Niveau › Bereich › Deck › Lektion ([UebungenOrdnerScreen]) —
//          derselbe Baum wie im Leitner. Mit Suche oder Filter: die Liste
//          der Treffer. KEIN Fortschritt auf diesen Seiten (Lukas: «هیچ چیزی
//          برای نمایش سطح پیشرفت وجود نخواهد داشت»). Üben = freie Übung:
//          ohne Limit, ohne Fächer, der Reihe nach; Falsches kommt in
//          derselben Sitzung wieder.
//          Auswendiglernen und Grammatik bauen KEINE eigene Seite: sie öffnen
//          diese mit ?thema=<Deck> (AppRoutes.uebungenThema) bzw. eine
//          Grammatik-Lektion mit ?grammatik=<slug>
//          (AppRoutes.uebungenGrammatik).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/such_filter_zeile.dart';
import '../../../core/widgets/vox_button.dart';
import '../../grammatik/controllers/grammar_catalog_controller.dart'
    show grammatikKatalogProvider;
import '../../grammatik/models/grammar_catalog.dart' show pruefungNamen;
import '../../leitner/data/standard_decks.dart'
    show StandardDeck, uebungenGrammatikOrdnerName, uebungenOhneDeck, uebungenOhneDeckName;
import '../../vokabular/controllers/vokabular_controller.dart';
import '../controllers/feste_uebungen_controller.dart';
import '../controllers/uebungen_controller.dart';
import '../data/feste_uebungen.dart';
import '../data/uebung_einordnung.dart';
import '../data/uebungen_katalog.dart';
import 'uebungen_sitzung_screen.dart';

void _ueben(BuildContext context, List<UebungEintrag> liste, int ab) =>
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => UebungenSitzungScreen(eintraege: liste.sublist(ab)),
    ));

class UebungenScreen extends ConsumerStatefulWidget {
  const UebungenScreen({super.key, this.thema, this.grammatik});

  /// Aus Auswendiglernen/Grammatik: nur dieses Deck (Buch-id).
  final String? thema;

  /// Aus einer Grammatik-Lektion: nur ihre Übungen (slug).
  final String? grammatik;

  @override
  ConsumerState<UebungenScreen> createState() => _UebungenScreenState();
}

class _UebungenScreenState extends ConsumerState<UebungenScreen> {
  final _such = TextEditingController();
  String _suche = '';

  /// Filter des Links gesetzt? Vorher nichts zeigen (sonst blitzt die
  /// falsche Ansicht auf).
  bool _bereit = false;

  @override
  void initState() {
    super.initState();
    _such.addListener(
        () => setState(() => _suche = _such.text.toLowerCase().trim()));
    _linkAnwenden();
  }

  @override
  void didUpdateWidget(UebungenScreen alt) {
    super.didUpdateWidget(alt);
    // Dieselbe Seite, anderer Link (Adresse im Browser geändert).
    if (alt.thema != widget.thema || alt.grammatik != widget.grammatik) {
      _linkAnwenden();
    }
  }

  void _linkAnwenden() {
    final t = widget.thema;
    final g = widget.grammatik;
    // Nach dem ersten Bild: Provider dürfen im Aufbau nicht ändern. Ohne
    // Link beginnt die Seite bei den Ordnern (kein Filter von vorhin).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final filter = ref.read(uebungenFilterProvider.notifier);
      if (t != null && t.isNotEmpty) {
        filter.nurDeck(t);
      } else if (g != null && g.isNotEmpty) {
        filter.nurGrammatik(g);
      } else {
        filter.allesLoeschen();
      }
      setState(() => _bereit = true);
    });
  }

  @override
  void dispose() {
    _such.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final katalogAsync = ref.watch(uebungenKatalogProvider);
    final namen = UebungenNamen.von(ref);
    final filter = ref.watch(uebungenFilterProvider);
    final notifier = ref.read(uebungenFilterProvider.notifier);
    final ordner = filter.istLeer && _suche.isEmpty;

    return Scaffold(
      appBar: AppBar(title: const Text('Übungen')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SuchFilterZeile(
            name: 'uebungen',
            controller: _such,
            hinweis: AppL10n.t(context, 'uebungen_suchen'),
            aktiv: filter.anzahlAktiv,
            onFilter: () => context.push('${AppRoutes.uebungenFilter}'
                '${_suche.isEmpty ? '' : '?suche=${Uri.encodeQueryComponent(_suche)}'}'),
            chips: {
              for (final b in UebungenBereich.values)
                for (final w in filter.werte(b))
                  namen.beschriftung(context, b, w, chip: true): '${b.name}:$w',
            },
            onEntfernen: (kodiert) {
              final i = kodiert.indexOf(':');
              notifier.entfernen(
                  UebungenBereich.values.byName(kodiert.substring(0, i)),
                  kodiert.substring(i + 1));
            },
            onAlleLoeschen: notifier.allesLoeschen,
          ),
          const Divider(height: 12),
          Expanded(
            child: !_bereit
                ? const SizedBox.shrink()
                : ordner
                ? const UebungenOrdnerInhalt(id: UebungenOrdner.wurzel)
                : katalogAsync.when(
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (e, _) => Center(child: Text('$e')),
                    data: (k) => _Treffer(k: k, suche: _suche),
                  ),
          ),
        ],
      ),
    );
  }
}

/// Liste der gefilterten Übungen, gegliedert wie die Ordner.
class _Treffer extends ConsumerWidget {
  const _Treffer({required this.k, required this.suche});
  final UebungenKatalog k;
  final String suche;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final byId = ref.watch(vokabIndexByIdProvider).valueOrNull ??
        const <String, Map<String, dynamic>>{};
    final fest = ref.watch(festeUebungenProvider).valueOrNull ?? const {};
    final namen = UebungenNamen.von(ref);
    final filter = ref.watch(uebungenFilterProvider);
    final textVon = uebungTextVon(byId, namen.grammatik, fest);
    final liste =
        uebungenFiltern(k, filter, suche: suche, textVon: textVon);
    if (liste.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.lg),
          child: Text(AppL10n.t(context, 'empty_filter'),
              textAlign: TextAlign.center),
        ),
      );
    }
    final deckName = {for (final d in namen.decks) d.id: d.name};
    final decks = filter.decks;

    /// Überschrift = Ordner: Deck · Lektion bzw. Grammatik · Lektion.
    String teilVon(UebungEintrag x) {
      if (x.istGrammatik) {
        return 'Grammatik · '
            '${uebungenGrammatikOrdnerName(x.lektion, textVon(x))}';
      }
      final o = k.ort(x, decks);
      if (o == null) {
        final deck = deckName[x.gruppe] ?? festeGruppen[x.gruppe] ?? x.gruppe;
        return x.lektion > 0 ? '$deck · Quiz · Lektion ${x.lektion}' : deck;
      }
      final deck = o.deck == uebungenOhneDeck
          ? uebungenOhneDeckName
          : deckName[o.deck] ?? o.deck;
      return '$deck · Lektion ${o.lektion}';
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
              final neu = i == 0 ||
                  liste[i - 1].niveau != e.niveau ||
                  teilVon(liste[i - 1]) != teilVon(e);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (neu) _Kopf(niveau: e.niveau, teil: teilVon(e)),
                  _zeile(context, e, textVon, () => _ueben(context, liste, i)),
                ],
              );
            },
          ),
        ),
        _StartKnopf(liste: liste),
      ],
    );
  }
}

Widget _zeile(BuildContext context, UebungEintrag e,
        String Function(UebungEintrag) textVon, VoidCallback onTap) =>
    UebungZeile(
      key: ValueKey(
          e.istFest ? 'uebung_f_${e.fest}' : 'uebung_${e.wortId}_${e.uebung}'),
      wort: textVon(e),
      art: AppL10n.t(context, 'uebung_${e.uebung}'),
      onTap: onTap,
    );

/// «n Übungen starten» unten auf der Seite.
class _StartKnopf extends StatelessWidget {
  const _StartKnopf({required this.liste});
  final List<UebungEintrag> liste;

  @override
  Widget build(BuildContext context) => SafeArea(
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
            onPressed: () => _ueben(context, liste, 0),
          ),
        ),
      );
}

// ─── Ordner ──────────────────────────────────────────────────────────────────

/// Ein Ordner als eigene Seite (`/pruefungen/uebungen/ordner?id=…`).
class UebungenOrdnerScreen extends ConsumerWidget {
  const UebungenOrdnerScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pfad = ref.watch(uebungenOrdnerProvider).valueOrNull?.pfad(id) ??
        const <StandardDeck>[];
    return Scaffold(
      appBar: AppBar(
        title: Text(pfad.isEmpty ? 'Übungen' : pfad.last.name,
            textDirection: TextDirection.ltr),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (pfad.length > 1)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Text(
                pfad.take(pfad.length - 1).map((d) => d.name).join(' › '),
                key: const ValueKey('uebungen_pfad'),
                textDirection: TextDirection.ltr,
                textAlign: TextAlign.left,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant),
              ),
            ),
          Expanded(child: UebungenOrdnerInhalt(id: id)),
        ],
      ),
    );
  }
}

/// Unterordner eines Ordners; ohne Unterordner seine Übungen.
class UebungenOrdnerInhalt extends ConsumerWidget {
  const UebungenOrdnerInhalt({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      ref.watch(uebungenOrdnerProvider).when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('$e')),
            data: (o) => _inhalt(context, ref, o),
          );

  Widget _inhalt(BuildContext context, WidgetRef ref, UebungenOrdner o) {
    final kinder = o.kinder(id);
    if (kinder.isEmpty && o.anzahl(id) == 0) {
      return Center(child: Text(AppL10n.t(context, 'empty')));
    }
    final byId = ref.watch(vokabIndexByIdProvider).valueOrNull ??
        const <String, Map<String, dynamic>>{};
    final fest = ref.watch(festeUebungenProvider).valueOrNull ?? const {};
    final textVon =
        uebungTextVon(byId, UebungenNamen.von(ref).grammatik, fest);
    final liste = o.uebungen(id);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: kinder.isEmpty
              ? ListView.builder(
                  key: const ValueKey('uebungen_ordner_liste'),
                  padding: const EdgeInsets.symmetric(vertical: AppSizes.sm),
                  itemCount: liste.length,
                  itemBuilder: (_, i) => _zeile(context, liste[i], textVon,
                      () => _ueben(context, liste, i)),
                )
              : ListView.builder(
                  key: const ValueKey('uebungen_ordner'),
                  padding: const EdgeInsets.all(AppSizes.md),
                  itemCount: kinder.length,
                  itemBuilder: (_, i) => _OrdnerZeile(
                      deck: kinder[i], anzahl: o.anzahl(kinder[i].id)),
                ),
        ),
        if (id != UebungenOrdner.wurzel) _StartKnopf(liste: liste),
      ],
    );
  }
}

class _OrdnerZeile extends StatelessWidget {
  const _OrdnerZeile({required this.deck, required this.anzahl});
  final StandardDeck deck;
  final int anzahl;

  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.only(bottom: AppSizes.sm),
        child: ListTile(
          key: ValueKey('uebungen_ordner_${deck.id}'),
          leading: Icon(Icons.folder_outlined,
              color: Theme.of(context).colorScheme.primary),
          title: Text(deck.name,
              textDirection: TextDirection.ltr,
              textAlign: AppL10n.isFa(context) ? TextAlign.right : null,
              style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: Text(AppL10n.tf(context, 'deck_uebungen_n',
              {'n': Formatters.digits(anzahl)})),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => context.push(AppRoutes.uebungenOrdner(deck.id)),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSizes.radiusLg)),
        ),
      );
}

// ─── Texte ───────────────────────────────────────────────────────────────────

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

/// Namen aller Filterwerte (Knopf auf der Filterseite und Chip).
class UebungenNamen {
  const UebungenNamen(
      {this.themen = const [], this.decks = const [], this.grammatik = const []});

  factory UebungenNamen.von(WidgetRef ref) => UebungenNamen(
        themen: [
          for (final s
              in ref.watch(grammatikKatalogProvider).valueOrNull?.schlagwoerter ??
                  const [])
            (id: s.id, name: s.de),
        ],
        decks: ref.watch(uebungenDecksProvider).valueOrNull ?? const [],
        grammatik:
            ref.watch(uebungenGrammatikThemenProvider).valueOrNull ?? const [],
      );

  final List<({String id, String name})> themen;
  final List<({String id, String name})> decks;
  final List<({String id, String name})> grammatik;

  static String _name(List<({String id, String name})> l, String id) =>
      l.where((x) => x.id == id).firstOrNull?.name ?? id;

  /// [chip]: mit «Deck», wo ein Deck wie ein Thema heißt (Konnektoren).
  String beschriftung(BuildContext context, UebungenBereich b, String wert,
          {bool chip = false}) =>
      switch (b) {
        UebungenBereich.niveau => wert.toUpperCase(),
        UebungenBereich.thema => _name(themen, wert),
        UebungenBereich.lektion => 'Lektion $wert',
        UebungenBereich.art => AppL10n.t(context, 'uebung_$wert'),
        UebungenBereich.pruefung => pruefungNamen[wert] ?? wert,
        UebungenBereich.bereich => switch (wert) {
            bereichGrammatik => 'Grammatik',
            bereichAuswendig => 'Auswendiglernen',
            bereichWoerter => 'Wörter',
            _ => '${chip ? 'Deck: ' : ''}'
                '${_name(decks, wert.replaceFirst(bereichDeckPraefix, ''))}',
          },
        UebungenBereich.form => AppL10n.t(context, 'uebung_form_$wert'),
        UebungenBereich.grammatik => _name(grammatik, wert),
      };
}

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
