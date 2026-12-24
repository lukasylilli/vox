// FILE: lib/features/auswendiglernen/screens/deck_start_screen.dart
// PURPOSE: Startseite JEDES Auswendiglernen-Decks (Lukas 2026-12-22, Stufe 1):
//          Deckname oben, darunter vier Knöpfe — Grammatik · Übungen ·
//          Prüfung · Liste. Aussehen wie die Wortschatz-Startseite
//          (core/widgets/bereich_menue.dart), Inhalt aus dem Katalog
//          (../data/auswendig_decks.dart). Baut nichts Eigenes: alle Knöpfe
//          führen zu den bestehenden Seiten. Was ein Deck noch nicht hat,
//          steht blass als «به‌زودی» da — die vier Knöpfe sind immer gleich.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/widgets/bereich_menue.dart';
import '../../../core/widgets/deutsch_text.dart';
import '../../../core/widgets/vox_snack_bar.dart';
import '../data/auswendig_decks.dart';

class DeckStartScreen extends StatelessWidget {
  const DeckStartScreen({super.key, required this.deck});

  final AuswendigDeck deck;

  @override
  Widget build(BuildContext context) {
    Widget zeile(String key, IconData icon, String titleDe, String titel,
            String? ziel) =>
        BereichZeile(
          key: ValueKey('deck_start_$key'),
          icon: icon,
          titleDe: titleDe,
          titel: AppL10n.t(context, titel),
          baldVerfuegbar: ziel == null,
          onTap: () => ziel == null
              ? VoxSnackBar.comingSoon(context, titleDe)
              : context.push(ziel),
        );

    return Scaffold(
      appBar: AppBar(title: DeutschText(deck.titleDe, ganzeZeile: false)),
      body: ListView(
        padding: const EdgeInsets.all(AppSizes.md),
        children: [
          BereichKopf(
            icon: deck.icon,
            titel: AppL10n.t(context, deck.titel),
            untertitel: deck.beschreibung == null
                ? null
                : AppL10n.t(context, deck.beschreibung!),
          ),
          const SizedBox(height: AppSizes.md),
          zeile('grammatik', Icons.menu_book_rounded, 'Grammatik',
              'view_grammar',
              deck.grammatik == null
                  ? null
                  : AppRoutes.grammatikAusDeck(deck.grammatik!)),
          zeile('uebung', Icons.fitness_center_rounded, 'Übungen',
              'deck_start_uebung', deck.uebung),
          zeile('pruefung', Icons.assignment_turned_in_rounded, 'Prüfung',
              'lektion_pruefung', deck.pruefung),
          zeile('liste', Icons.filter_list_rounded, 'Liste',
              'deck_start_liste', deck.liste),
        ],
      ),
    );
  }
}
