// FILE: lib/features/leitner/screens/deck_uebung_limits_screen.dart
// PHASE: X.5 — Entscheidung 4 + 8b (Lukas 2026-12-06/07, docs/zukunft/UEBUNGEN.md)
// PURPOSE: Eigene Einstellungsseite eines Decks (nicht im Aufklappmenü,
//          Lukas 2026-12-06): Tageslimit JE ÜBUNG — neue Karten und
//          Wiederholungen, beide von Hand. Leer ⇒ die Limits des Decks.
//          Gespeichert in `Decks.uebungLimits` (Teil der Sicherung).
//          Dazu beim Mutter-Deck (oberste Ebene) das GESAMTLIMIT aller
//          Übungen zusammen (Lukas 2026-12-10; Standard 5 neue / 25
//          Wiederholungen; core/leitner/uebungen_gesamt.dart).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_sizes.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/leitner/leitner_regeln.dart';
import '../../../core/leitner/uebung_limits.dart';
import '../../../core/utils/formatters.dart';
import '../controllers/leitner_controller.dart';
import '../widgets/deck_dialoge.dart';

class DeckUebungLimitsScreen extends ConsumerWidget {
  const DeckUebungLimitsScreen({super.key, required this.deckId});
  final String deckId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final decks = ref.watch(deckListeProvider).valueOrNull;
    final deck = decks?.where((d) => d.id == deckId).firstOrNull;
    if (deck == null) {
      return Scaffold(
          appBar: AppBar(),
          body: const Center(child: CircularProgressIndicator()));
    }
    final limits = uebungLimitsAusText(deck.uebungLimits);
    final deckNeu = deck.neuProTag ??
        (deck.elternId == null ? neuProTagDeck : neuProTagSubdeck);
    final deckWdh = deck.wiederholungProTag;
    final wieDeckNeu = AppL10n.tf(
        context, 'uebung_limit_wie_deck_n', {'n': Formatters.digits(deckNeu)});
    final wieDeckWdh = deckWdh == null
        ? AppL10n.t(context, 'uebung_limit_wie_deck_ohne')
        : AppL10n.tf(context, 'uebung_limit_wie_deck_n',
            {'n': Formatters.digits(deckWdh)});
    final standardNeu = AppL10n.tf(context, 'uebung_limit_standard_n',
        {'n': Formatters.digits(uebungenGesamtNeuStandard)});
    final standardWdh = AppL10n.tf(context, 'uebung_limit_standard_n',
        {'n': Formatters.digits(uebungenGesamtWdhStandard)});
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
          title: Text('${deck.name} · '
              '${AppL10n.t(context, 'uebung_limits_titel')}')),
      body: ListView(
        padding: const EdgeInsets.all(AppSizes.md),
        children: [
          // Gesamtlimit aller Übungen — nur beim Mutter-Deck (oberste
          // Ebene), wie im Leitner (Lukas 2026-12-10). Standard 5 / 25.
          if (deck.elternId == null) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSizes.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding:
                          const EdgeInsets.symmetric(horizontal: AppSizes.md),
                      child: Text(AppL10n.t(context, 'uebung_$uebungAlle'),
                          style: theme.textTheme.titleMedium),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                          AppSizes.md, AppSizes.xs, AppSizes.md, 0),
                      child: Text(
                          AppL10n.t(context, 'uebung_limits_gesamt_info'),
                          style: theme.textTheme.bodySmall),
                    ),
                    ListTile(
                      key: const ValueKey('uebung_limit_neu_$uebungAlle'),
                      leading: const Icon(Icons.fiber_new_rounded),
                      title: Text(AppL10n.t(context, 'uebung_limit_neu')),
                      trailing: Text(Formatters.digits(
                          limits[uebungAlle]?.neu ??
                              uebungenGesamtNeuStandard)),
                      onTap: () => deckUebungLimitAendern(
                          context, ref, deck, uebungAlle,
                          wiederholung: false,
                          standardText: standardNeu,
                          info: AppL10n.t(context, 'uebung_limit_gesamt_info')),
                    ),
                    ListTile(
                      key: const ValueKey('uebung_limit_wdh_$uebungAlle'),
                      leading: const Icon(Icons.replay_rounded),
                      title: Text(AppL10n.t(context, 'uebung_limit_wdh')),
                      trailing: Text(Formatters.digits(
                          limits[uebungAlle]?.wiederholung ??
                              uebungenGesamtWdhStandard)),
                      onTap: () => deckUebungLimitAendern(
                          context, ref, deck, uebungAlle,
                          wiederholung: true,
                          standardText: standardWdh,
                          info: AppL10n.t(context, 'uebung_limit_gesamt_info')),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSizes.md),
          ],
          Text(AppL10n.t(context, 'uebung_limits_info'),
              style: theme.textTheme.bodyMedium),
          const SizedBox(height: AppSizes.md),
          // Nur die Übungen, die es in diesem Deck gibt.
          for (final u in ref
                  .watch(uebungsArtenVonDeckProvider(deckId))
                  .valueOrNull ??
              const <String>[])
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSizes.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding:
                          const EdgeInsets.symmetric(horizontal: AppSizes.md),
                      child: Text(AppL10n.t(context, 'uebung_$u'),
                          style: theme.textTheme.titleMedium),
                    ),
                    ListTile(
                      key: ValueKey('uebung_limit_neu_$u'),
                      leading: const Icon(Icons.fiber_new_rounded),
                      title: Text(AppL10n.t(context, 'uebung_limit_neu')),
                      trailing: Text(limits[u]?.neu == null
                          ? wieDeckNeu
                          : Formatters.digits(limits[u]!.neu!)),
                      onTap: () => deckUebungLimitAendern(
                          context, ref, deck, u,
                          wiederholung: false, standardText: wieDeckNeu),
                    ),
                    ListTile(
                      key: ValueKey('uebung_limit_wdh_$u'),
                      leading: const Icon(Icons.replay_rounded),
                      title: Text(AppL10n.t(context, 'uebung_limit_wdh')),
                      trailing: Text(limits[u]?.wiederholung == null
                          ? wieDeckWdh
                          : Formatters.digits(limits[u]!.wiederholung!)),
                      onTap: () => deckUebungLimitAendern(
                          context, ref, deck, u,
                          wiederholung: true, standardText: wieDeckWdh),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
