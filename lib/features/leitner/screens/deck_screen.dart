// FILE: lib/features/leitner/screens/deck_screen.dart
// PHASE: X.4 (2026-11-17) — Leitner wie Anki (docs/zukunft/PHASE_X.md)
// DEPS: leitner_controller.dart (deckRechner, deckBaum, deckWoerter),
//       deck_zeile.dart, deck_dialoge.dart, wortschatz_zeile.dart
// PURPOSE: Die Seite EINES Decks (früher: Seite einer «Kategorie»,
//          categories/screens/category_detail_screen.dart):
//            · Zahlen: neu · in Lernphase · gelernt, % gelernt (Nr. 2, 6);
//            · heute dran (neu / Wiederholung) + Knopf «dieses Deck üben»
//              — samt Subdecks (Nr. 11);
//            · Subdecks als Zeilen, darunter die Wörter dieses Decks; Wort
//              wischen = aus dem Deck nehmen (Fortschritt bleibt, Nr. 7);
//            · Übungs-Decks (unter «Übungen», Lukas 2026-12-18: «باید هم
//              تمرین و هم کلمات نشان داده بشن»): Wörter UND Übungen des
//              Decks; Tippen auf eine Übung übt sie frei (wie in
//              Prüfungen::Übungen, ab dieser Zeile, ohne Fächer).
//              Grammatik- und Redemittel-Decks haben nur Übungen.
//            · Menü: umbenennen, Subdeck, Modus, Tageslimit, löschen.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_sizes.dart';
import '../../../core/database/app_database.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/leitner/deck_sitzung.dart';
import '../../../core/leitner/leitner_regeln.dart';
import '../../../core/models/word_model.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/vox_button.dart';
import '../../pruefungen/controllers/feste_uebungen_controller.dart';
import '../../pruefungen/controllers/uebungen_controller.dart';
import '../../pruefungen/data/uebungen_katalog.dart';
import '../../pruefungen/screens/uebungen_screen.dart'
    show UebungZeile, uebungTextVon;
import '../../pruefungen/screens/uebungen_sitzung_screen.dart';
import '../../vokabular/controllers/vokabular_controller.dart';
import '../../wortschatz/controllers/word_controller.dart';
import '../../wortschatz/data/such_rang.dart';
import '../../wortschatz/widgets/wortschatz_zeile.dart';
import '../controllers/leitner_controller.dart';
import '../data/standard_decks.dart' show istUebungenDeck;
import '../widgets/leitner_start_auswahl.dart';
import '../widgets/deck_zeile.dart';

class DeckScreen extends ConsumerWidget {
  const DeckScreen({super.key, required this.deckId});

  final String deckId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final baum = ref.watch(deckBaumProvider).valueOrNull;
    if (baum == null) {
      return Scaffold(
          appBar: AppBar(),
          body: const Center(child: CircularProgressIndicator()));
    }
    final i = baum.indexWhere((k) => k.deck.id == deckId);
    if (i < 0) {
      // Gelöscht (auch auf einem anderen Gerät) oder nie da gewesen.
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(AppL10n.t(context, 'empty'))),
      );
    }
    final deck = baum[i].deck;
    final tiefe = baum[i].tiefe;
    // Direkte Subdecks: die folgenden Knoten genau eine Ebene tiefer, bis
    // der Baum wieder auf diese Ebene zurückkehrt.
    final subdecks = <Deck>[];
    for (var j = i + 1; j < baum.length && baum[j].tiefe > tiefe; j++) {
      if (baum[j].tiefe == tiefe + 1) subdecks.add(baum[j].deck);
    }
    // «Übungen»-Decks zählen Übungen, alle anderen Wörter (Lukas 2026-12-23).
    final uebungsDeck = istUebungenDeck(deckId);
    final z = (uebungsDeck
            ? ref.watch(uebungenZaehlerProvider(deckId)).valueOrNull
            : ref.watch(deckRechnerProvider).valueOrNull?.zaehler(deckId)) ??
        const DeckZaehler();
    final woerter = ref.watch(deckWoerterProvider(deckId));
    final uebungen =
        ref.watch(deckUebungenProvider(deckId)).valueOrNull ?? const [];
    // Übungs-Deck ohne eigene Wörter (Ordner A2, Grammatik, Quiz …): keine
    // Wort-Überschrift und kein «noch keine Wörter».
    final nurUebungen = (uebungsDeck || uebungen.isNotEmpty) &&
        (woerter.valueOrNull?.isEmpty ?? false);
    final heute =
        ref.watch(heuteMitUebungenProvider(deckId)).valueOrNull ?? z.heute;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(deck.name),
        actions: [
          DeckMenue(
            deck: deck,
            obersteEbene: tiefe == 0,
            // Navigator statt go_router: die Seite kann auch ohne Router
            // stehen (Tests); im Router ist es dasselbe Zurück.
            nachLoeschen: () => Navigator.of(context).maybePop(),
          ),
        ],
      ),
      // Lazy: ein Standard-Deck wie «A1» hat Tausende Wörter (X.4b).
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _Kopf(deck: deck, z: z)),
          if (istStandardDeck(deck.id))
            SliverToBoxAdapter(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: AppSizes.md),
                child: Text(AppL10n.t(
                        context,
                        uebungsDeck
                            ? 'deck_standard_info_uebungen'
                            : 'deck_standard_info'),
                    style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant)),
              ),
            ),
          if (subdecks.isNotEmpty) ...[
            SliverToBoxAdapter(
                child: _Ueberschrift(AppL10n.t(context, 'deck_subdecks'))),
            SliverList.builder(
              itemCount: subdecks.length,
              itemBuilder: (_, k) =>
                  DeckZeile(deck: subdecks[k], tiefe: 0, obersteEbene: false),
            ),
            const SliverToBoxAdapter(child: Divider(height: AppSizes.lg)),
          ],
          if (!nurUebungen)
            SliverToBoxAdapter(
                child: _Ueberschrift(AppL10n.t(context, 'deck_woerter'))),
          if (!nurUebungen) ...woerter.when(
            loading: () => const [
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(AppSizes.lg),
                  child: Center(child: CircularProgressIndicator()),
                ),
              ),
            ],
            error: (e, _) => [
              SliverToBoxAdapter(
                  child: Center(
                      child: Text('${AppL10n.t(context, 'error')}: $e'))),
            ],
            data: (zeilen) => zeilen.isEmpty
                ? [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSizes.lg),
                        child: Text(AppL10n.t(context, 'deck_leer'),
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant)),
                      ),
                    ),
                  ]
                : [
                    SliverList.builder(
                      itemCount: zeilen.length,
                      itemBuilder: (_, k) =>
                          _WortZeile(deckId: deckId, zeile: zeilen[k]),
                    ),
                  ],
          ),
          if (uebungen.isNotEmpty) ...[
            if (!nurUebungen)
              const SliverToBoxAdapter(child: Divider(height: AppSizes.lg)),
            SliverToBoxAdapter(
              child: _Ueberschrift(
                  '${AppL10n.t(context, 'uebungen_titel')} '
                  '(${Formatters.digits(uebungen.length)})'),
            ),
            _UebungenListe(uebungen: uebungen),
          ],
          const SliverToBoxAdapter(child: SizedBox(height: 96)),
        ],
      ),
      // Lukas 2026-12-07: Übungen sind Leitner-Karten ⇒ mitgezählt; beim
      // Start Auswahl (alles · nur Karten · nur Übungen · eine Übung).
      floatingActionButton: heute > 0
          ? VoxFab.extended(
              key: const ValueKey('deck_ueben'),
              icon: Icons.play_arrow_rounded,
              label: '${AppL10n.t(context, 'deck_ueben')} '
                  '(${Formatters.digits(heute)})',
              onPressed: () => leitnerStartZeigen(context, deckId),
            )
          : null,
    );
  }
}

/// Die Übungen des Decks — dieselben Zeilen wie Prüfungen::Übungen.
class _UebungenListe extends ConsumerWidget {
  const _UebungenListe({required this.uebungen});
  final List<UebungEintrag> uebungen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final byId = ref.watch(vokabIndexByIdProvider).valueOrNull ?? const {};
    final gThemen =
        ref.watch(uebungenGrammatikThemenProvider).valueOrNull ?? const [];
    final fest = ref.watch(festeUebungenProvider).valueOrNull ?? const {};
    final textVon = uebungTextVon(byId, gThemen, fest);
    return SliverList.builder(
      itemCount: uebungen.length,
      itemBuilder: (_, k) {
        final e = uebungen[k];
        return UebungZeile(
          key: ValueKey('deck_uebung_${e.schluessel}_${e.uebung}'),
          wort: textVon(e),
          art: AppL10n.t(context, 'uebung_${e.uebung}'),
          onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) =>
                UebungenSitzungScreen(eintraege: uebungen.sublist(k)),
          )),
        );
      },
    );
  }
}

class _Ueberschrift extends StatelessWidget {
  const _Ueberschrift(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(
            AppSizes.md, AppSizes.md, AppSizes.md, AppSizes.xs),
        child: Text(text,
            style: Theme.of(context)
                .textTheme
                .titleSmall
                ?.copyWith(fontWeight: FontWeight.w800)),
      );
}

/// Zahlen des Decks: Modus, neu · lernt · gelernt, Fortschrittsbalken.
class _Kopf extends ConsumerWidget {
  const _Kopf({required this.deck, required this.z});
  final Deck deck;
  final DeckZaehler z;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    // Wirklicher Modus; «erben» ⇒ Hinweis, dass er vom Deck darüber kommt.
    final wiederholen = (ref.watch(deckModiProvider).valueOrNull?[deck.id] ??
            deck.modus) ==
        deckModusWiederholen;
    final geerbt = deck.elternId != null && deck.modus == deckModusErben;
    Widget zahl(String schluessel, int n, Color farbe) => Expanded(
          child: Column(children: [
            Text(Formatters.digits(n),
                style: theme.textTheme.titleLarge
                    ?.copyWith(color: farbe, fontWeight: FontWeight.w800)),
            Text(
              AppL10n.tf(context, schluessel, {'n': ''}).trim(),
              textAlign: TextAlign.center,
              style: theme.textTheme.labelSmall,
            ),
          ]),
        );
    return Card(
      margin: const EdgeInsets.all(AppSizes.md),
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: [
              Icon(
                  wiederholen
                      ? Icons.repeat_rounded
                      : Icons.menu_book_outlined,
                  size: 18,
                  color:
                      wiederholen ? scheme.primary : scheme.onSurfaceVariant),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  AppL10n.t(context,
                          wiederholen
                              ? 'deck_modus_wiederholen'
                              : 'deck_modus_notiz') +
                      (geerbt
                          ? ' · ${AppL10n.t(context, 'deck_modus_geerbt')}'
                          : ''),
                  style: theme.textTheme.labelLarge,
                ),
              ),
              Text(
                AppL10n.tf(
                    context,
                    istUebungenDeck(deck.id)
                        ? 'deck_uebungen_n'
                        : 'deck_woerter_n',
                    {'n': Formatters.digits(z.woerter)}),
                style: theme.textTheme.labelLarge,
              ),
            ]),
            const SizedBox(height: AppSizes.md),
            Row(children: [
              zahl('deck_neu_n', z.neu, Colors.blue.shade700),
              zahl('deck_lernt_n', z.lernt, Colors.orange.shade800),
              zahl('deck_gelernt_n', z.gelernt, Colors.green.shade700),
            ]),
            const SizedBox(height: AppSizes.md),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: z.anteilGelernt,
                minHeight: 8,
                backgroundColor: scheme.surfaceContainerHighest,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              AppL10n.tf(context, 'deck_gelernt_prozent',
                  {'p': Formatters.digits((z.anteilGelernt * 100).round())}),
              textAlign: TextAlign.end,
              style: theme.textTheme.labelSmall,
            ),
          ],
        ),
      ),
    );
  }
}

/// Ein Wort des Decks — dieselbe Zeile wie in «Alle Wörter»; wischen nimmt
/// es aus diesem Deck (Fortschritt bleibt).
class _WortZeile extends ConsumerWidget {
  const _WortZeile({required this.deckId, required this.zeile});
  final String deckId;
  final ({String wortId, Object wert, bool vonHand}) zeile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wert = zeile.wert;
    final Object eintrag = wert is Word ? wert.toModel() : wert;
    final name = eintrag is WordModel
        ? eintrag.german
        : '${(eintrag as Map)['wort'] ?? ''}';
    final zeileSelbst = WortschatzZeile(
      treffer:
          SuchTreffer<Object>(wert: eintrag, lemma: name, rang: SuchRang.genau),
    );
    // Wörter aus den Daten eines Standard-Decks gehören dazu (z. B. «ist
    // A1») — sie lassen sich nicht herausnehmen, nur von Hand gelegte.
    if (!zeile.vonHand) {
      return KeyedSubtree(
          key: ValueKey('deckwort_${zeile.wortId}'), child: zeileSelbst);
    }
    return Dismissible(
      key: ValueKey('deckwort_${zeile.wortId}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: AlignmentDirectional.centerEnd,
        padding: const EdgeInsetsDirectional.only(end: AppSizes.lg),
        color: Colors.red.withValues(alpha: 0.85),
        child: const Icon(Icons.remove_circle_outline_rounded,
            color: Colors.white),
      ),
      confirmDismiss: (_) => showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(name),
          content: Text(AppL10n.t(ctx, 'deck_aus_entfernen')),
          actions: [
            VoxButton.text(
              label: AppL10n.t(ctx, 'cancel'),
              onPressed: () => Navigator.pop(ctx, false),
            ),
            VoxButton.destructive(
              label: AppL10n.t(ctx, 'delete'),
              onPressed: () => Navigator.pop(ctx, true),
            ),
          ],
        ),
      ),
      onDismissed: (_) =>
          ref.read(leitnerDaoProvider).wortSetzen(deckId, zeile.wortId, false),
      child: zeileSelbst,
    );
  }
}
