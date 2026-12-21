// FILE: lib/features/positionsverben/screens/positionsverben_list_screen.dart
// PURPOSE: Deck ⑨ Positionsverben in Auswendiglernen (Lukas 2026-12-21,
//          «۴ص»: «یک دک بگذار جدا فقط برای همین فعل ها»): liegen ⇄ legen ·
//          sitzen ⇄ sich setzen / setzen · stehen ⇄ stellen · hängen ⇄ hängen.
//          Zeilen GENAU wie in «Alle Wörter» (Prinzip 9) — die zehn Karten
//          des Buchs, davor ihre Satzkarten (deck «positionsverben»). Oben:
//          freie Übung, Grammatik, Prüfung nach Lektionen (wie Deck ③–⑦);
//          über der Liste die Karte «آموزش ویژه» (⇒ Grammatik).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/widgets/vox_button.dart';
import '../../../core/widgets/vox_error_widget.dart';
import '../../../core/widgets/vox_loading_widget.dart';
import '../../auswendiglernen/widgets/deck_karten_liste.dart';
import '../../leitner/screens/uebung_sitzung_screen.dart';
import '../controllers/positionsverben_controller.dart';

class PositionsverbenListScreen extends ConsumerWidget {
  const PositionsverbenListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final kartenAsync = ref.watch(positionKartenProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Positionsverben'),
        actions: [
          VoxIconButton(
            key: const ValueKey('deck_uebungen'),
            icon: Icons.fitness_center_rounded,
            tooltip: AppL10n.t(context, 'uebungen_titel'),
            onPressed: () =>
                uebungAuswahlZeigen(context, positionBuchDeck, frei: true),
          ),
          VoxIconButton(
            icon: Icons.menu_book_rounded,
            tooltip: AppL10n.t(context, 'view_grammar'),
            onPressed: () => context.push(AppRoutes.positionsverbenGrammar),
          ),
          VoxIconButton(
            key: const ValueKey('deck_pruefung'),
            icon: Icons.assignment_turned_in_rounded,
            tooltip: AppL10n.t(context, 'lektion_pruefung'),
            onPressed: () =>
                context.push(AppRoutes.lektionen(positionBuchDeck)),
          ),
        ],
      ),
      body: kartenAsync.when(
        loading: () => const VoxLoadingWidget(),
        error: (e, _) => VoxErrorWidget(error: e),
        data: (karten) => DeckKartenListe(
          deck: positionBuch,
          kartenIds: karten,
          kopf: Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
            child: Card(
              key: const ValueKey('position_lehre_kopf'),
              margin: EdgeInsets.zero,
              child: ListTile(
                leading: const Icon(Icons.star_rounded),
                title: Text(AppL10n.t(context, 'position_lehre_kopf')),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => context.push(AppRoutes.positionsverbenGrammar),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
