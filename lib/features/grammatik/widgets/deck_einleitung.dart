// FILE: lib/features/grammatik/widgets/deck_einleitung.dart
// PURPOSE: Kurze Einleitung oben auf der Grammatik-Seite eines Decks — über
//          der Liste A1–C1 — im selben Aussehen wie eine Lektion (Satzkarten,
//          Lukas 2026-12-26, docs/REGELN.md 3.12). EINE Stelle für alle
//          Decks; Text: `einleitung` in assets/data/grammatik_katalog.json.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_sizes.dart';
import '../controllers/grammar_catalog_controller.dart';
import '../models/grammar_catalog.dart';
import 'erklaerung_teile.dart';

class DeckEinleitung extends ConsumerWidget {
  const DeckEinleitung(this.deck, {super.key});

  /// `id` des Decks im Katalog.
  final String deck;

  static DeckEinleitung? oderNull(String? deck) =>
      deck == null ? null : DeckEinleitung(deck);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final decks = ref.watch(grammatikKatalogProvider).valueOrNull?.decks;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSizes.xs, AppSizes.xs, AppSizes.xs, AppSizes.md),
      child: ErklaerungTeile([
        for (final d in decks ?? const <KatalogDeck>[])
          if (d.id == deck) ...d.einleitung,
      ]),
    );
  }
}
