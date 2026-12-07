// FILE: lib/features/leitner/widgets/leitner_start_auswahl.dart
// PHASE: X.5 — Entscheidung 8b (Lukas 2026-12-07, docs/zukunft/UEBUNGEN.md)
// PURPOSE: Beim Start des Leitners (eines Decks oder aller): was geübt wird —
//          1) alles gemischt (Standard) · 2) nur Lernkarten · 3) nur alle
//          Übungen · 4) eine bestimmte Übung. Übungen sind Leitner-Karten:
//          dieselben Fächer, dieselbe Regel (richtig ⇒ weiter, falsch ⇒ 1).
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/l10n/app_l10n.dart';
import '../screens/leitner_review_screen.dart' show LeitnerArt;
import '../screens/uebung_sitzung_screen.dart' show uebungAuswahlZeigen;

Future<void> leitnerStartZeigen(BuildContext context, String? deckId) =>
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheet) {
        void starte(LeitnerArt art) {
          Navigator.of(sheet).pop();
          context.push(AppRoutes.leitnerUeben(deckId, art: art.text));
        }

        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(AppL10n.t(sheet, 'leitner_start_titel'),
                  style: Theme.of(sheet).textTheme.titleMedium),
              ListTile(
                key: const ValueKey('leitner_art_alles'),
                leading: const Icon(Icons.shuffle_rounded),
                title: Text(AppL10n.t(sheet, 'leitner_art_alles')),
                onTap: () => starte(LeitnerArt.alles),
              ),
              ListTile(
                key: const ValueKey('leitner_art_karten'),
                leading: const Icon(Icons.style_rounded),
                title: Text(AppL10n.t(sheet, 'leitner_art_karten')),
                onTap: () => starte(LeitnerArt.nurKarten),
              ),
              ListTile(
                key: const ValueKey('leitner_art_uebungen'),
                leading: const Icon(Icons.fitness_center_rounded),
                title: Text(AppL10n.t(sheet, 'leitner_art_uebungen')),
                onTap: () => starte(LeitnerArt.nurUebungen),
              ),
              ListTile(
                key: const ValueKey('leitner_art_eine'),
                leading: const Icon(Icons.filter_1_rounded),
                title: Text(AppL10n.t(sheet, 'leitner_art_eine')),
                onTap: () {
                  Navigator.of(sheet).pop();
                  uebungAuswahlZeigen(context, deckId);
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
