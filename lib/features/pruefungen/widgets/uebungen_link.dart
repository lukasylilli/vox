// FILE: lib/features/pruefungen/widgets/uebungen_link.dart
// PHASE: Übungen — eine Sammlung, vier Orte (Lukas 2026-12-17)
// PURPOSE: Knopf «تمرین‌ها» für Grammatik-Seiten (und jeden anderen Ort):
//          baut KEINE eigene Übungsseite, sondern öffnet Prüfungen::Übungen
//          mit dem Thema (z. B. konnektoren ⇒ Prüfungen::Übungen::Konnektoren).
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/widgets/vox_button.dart';

/// true ⇒ die Grammatik-Seite kommt von der Deck-Startseite, die schon einen
/// Übungs-Knopf hat ⇒ hier keiner (Lukas 2026-12-24).
bool grammatikVonDeck(BuildContext context) =>
    GoRouter.maybeOf(context) != null &&
    GoRouterState.of(context).uri.queryParameters['von'] == 'deck';

class UebungenLinkKnopf extends StatelessWidget {
  const UebungenLinkKnopf({super.key, required this.thema});

  /// Thema = id des Buch-Decks ohne Präfix (`konnektoren`).
  final String thema;

  @override
  Widget build(BuildContext context) {
    if (grammatikVonDeck(context)) return const SizedBox.shrink();
    return VoxIconButton(
      key: ValueKey('uebungen_link_$thema'),
      icon: Icons.fitness_center_rounded,
      tooltip: AppL10n.t(context, 'uebungen_titel'),
      onPressed: () => context.push(AppRoutes.uebungenThema(thema)),
    );
  }
}
