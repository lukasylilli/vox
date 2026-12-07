// FILE: lib/features/leitner/screens/deck_uebung_limits_screen.dart
// PHASE: X.5 — Entscheidung 4 + 8b (Lukas 2026-12-06/07, docs/zukunft/UEBUNGEN.md)
// PURPOSE: Eigene Einstellungsseite eines Decks (nicht im Aufklappmenü,
//          Lukas 2026-12-06): Tageslimit JE ÜBUNG — neue Karten und
//          Wiederholungen, beide von Hand. Leer ⇒ die Limits des Decks.
//          Gespeichert in `Decks.uebungLimits` (Teil der Sicherung).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_sizes.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/leitner/leitner_regeln.dart';
import '../../../core/leitner/uebung_limits.dart';
import '../../../core/utils/formatters.dart';
import '../controllers/leitner_controller.dart';
import '../data/uebung_fragen.dart' show uebungenNeu;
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
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
          title: Text('${deck.name} · '
              '${AppL10n.t(context, 'uebung_limits_titel')}')),
      body: ListView(
        padding: const EdgeInsets.all(AppSizes.md),
        children: [
          Text(AppL10n.t(context, 'uebung_limits_info'),
              style: theme.textTheme.bodyMedium),
          const SizedBox(height: AppSizes.md),
          for (final u in uebungenNeu)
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
