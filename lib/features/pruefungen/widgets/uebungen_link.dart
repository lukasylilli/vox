// FILE: lib/features/pruefungen/widgets/uebungen_link.dart
// PHASE: Übungen — eine Sammlung, vier Orte (Lukas 2026-12-17)
// PURPOSE: Weiß, ob eine Grammatik-Seite vom Deck aus geöffnet wurde. Die
//          Übungs-Karte selbst baut das gemeinsame Gerüst
//          (grammatik/widgets/grammatik_geruest.dart, 2026-12-24).
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// true ⇒ die Grammatik-Seite kommt von der Deck-Startseite, die schon einen
/// Übungs-Knopf hat ⇒ hier keiner (Lukas 2026-12-24).
bool grammatikVonDeck(BuildContext context) =>
    GoRouter.maybeOf(context) != null &&
    GoRouterState.of(context).uri.queryParameters['von'] == 'deck';
