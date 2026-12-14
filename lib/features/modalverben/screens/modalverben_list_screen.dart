// FILE: lib/features/modalverben/screens/modalverben_list_screen.dart
// PURPOSE: Deck ⑦ Modalverben in Auswendiglernen (Lukas 2026-12-14, ۴ی):
//          Zeilen GENAU wie in «Alle Wörter» (Prinzip 9) — je Deck-Zeile
//          die Karte der Deck-Bedeutung (Feld `karte`), davor ihre
//          Satzkarten (deck «modalverben»). Oben: freie Übung, Grammatik,
//          Prüfung nach Lektionen (wie Deck ③–⑥); über der Liste die Karte
//          «آموزش ویژه» (⇒ Grammatik). Antippen ⇒ Wortseite.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/widgets/vox_button.dart';
import '../../../core/widgets/vox_error_widget.dart';
import '../../../core/widgets/vox_loading_widget.dart';
import '../../auswendiglernen/widgets/deck_karten_liste.dart';
import '../../leitner/data/standard_decks.dart' show standardDeckPraefix;
import '../../leitner/screens/uebung_sitzung_screen.dart';
import '../controllers/modalverben_controller.dart';

/// Buch-Deck dieses Auswendiglernen-Decks im Leitner (Prinzip 8).
const modalBuchDeck = '${standardDeckPraefix}buch:modalverben';

class ModalverbenListScreen extends ConsumerWidget {
  const ModalverbenListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final verbsAsync = ref.watch(modalVerbenProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Modalverben'),
        actions: [
          // Freie Übung: alle Karten des Buch-Decks, ohne Limit und ohne
          // Fortschritt (Leitner-Übung: im Leitner).
          VoxIconButton(
            key: const ValueKey('deck_uebungen'),
            icon: Icons.fitness_center_rounded,
            tooltip: AppL10n.t(context, 'uebungen_titel'),
            onPressed: () =>
                uebungAuswahlZeigen(context, modalBuchDeck, frei: true),
          ),
          VoxIconButton(
            icon: Icons.menu_book_rounded,
            tooltip: AppL10n.t(context, 'view_grammar'),
            onPressed: () => context.push(AppRoutes.modalverbenGrammar),
          ),
          // Prüfung nach Lektionen (wie Deck ①–⑥).
          VoxIconButton(
            key: const ValueKey('deck_pruefung'),
            icon: Icons.assignment_turned_in_rounded,
            tooltip: AppL10n.t(context, 'lektion_pruefung'),
            onPressed: () => context.push(AppRoutes.lektionen(modalBuchDeck)),
          ),
        ],
      ),
      body: verbsAsync.when(
        loading: () => const VoxLoadingWidget(),
        error: (e, _) => VoxErrorWidget(error: e),
        data: (verbs) => DeckKartenListe(
          deck: 'modalverben',
          kartenIds: [for (final v in verbs) ?v.karte],
          // آموزش ویژه (Lukas 2026-12-14, Deck ⑦ (د)) ⇒ Grammatik.
          kopf: Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
            child: Card(
              key: const ValueKey('modal_lehre_kopf'),
              margin: EdgeInsets.zero,
              child: ListTile(
                leading: const Icon(Icons.star_rounded),
                title: Text(AppL10n.t(context, 'modal_lehre_kopf')),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => context.push(AppRoutes.modalverbenGrammar),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
