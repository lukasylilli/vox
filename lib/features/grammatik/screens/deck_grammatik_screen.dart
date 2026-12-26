// FILE: lib/features/grammatik/screens/deck_grammatik_screen.dart
// PURPOSE: Grammatik eines Auswendiglernen-Decks (Stufe 2, Lukas 2026-12-25,
//          docs/zukunft/STRUKTUR_GRAMMATIK_UEBUNGEN.md): Ordner je Niveau
//          (`?niveau=a2`), darin ALLE Lektionen des Decks aus dem Grammatik-
//          Katalog (Feld `decks`) — dieselben Zeilen wie im Bereich
//          Grammatik. Tippen öffnet direkt den Text: Übung und Prüfung stehen
//          schon auf der Deck-Startseite. Kein eigener Inhalt.
//          Weiteres Deck umstellen = seine Lektionen in den Katalog, Text
//          `einleitung` (Satzkarten wie in der Lektion) im Katalog-Deck,
//          Route hierher.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/widgets/deutsch_text.dart';
import '../../../core/widgets/ordner_zeile.dart';
import '../../auswendiglernen/data/auswendig_decks.dart';
import '../controllers/grammar_catalog_controller.dart';
import '../models/grammar_catalog.dart';
import '../models/grammatik_ordner.dart';
import '../widgets/deck_einleitung.dart';
import '../widgets/ordner_inhalt.dart';

class DeckGrammatikScreen extends ConsumerWidget {
  const DeckGrammatikScreen({super.key, required this.deckId, this.niveau});

  /// [AuswendigDeck.id]
  final String deckId;

  /// a1 … c2 ⇒ dieser Ordner; `null` ⇒ die Ordner des Decks.
  final String? niveau;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final deck = auswendigDeck(deckId)!;
    return Scaffold(
      appBar: AppBar(
          title: DeutschText(niveau?.toUpperCase() ?? deck.titleDe,
              ganzeZeile: false)),
      body: ref.watch(grammatikKatalogProvider).when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) =>
                Center(child: Text('${AppL10n.t(context, 'error')}: $e')),
            data: (katalog) => _inhalt(context, katalog, deck),
          ),
    );
  }

  Widget _inhalt(
      BuildContext context, GrammatikKatalog katalog, AuswendigDeck deck) {
    final n = niveau;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OrdnerPfad([
          'Auswendiglernen',
          deck.titleDe,
          if (n != null) 'Grammatik',
        ]),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(AppSizes.md),
            children: [
              if (n == null)
                DeckEinleitung(deck.thema!),
              ...grammatikOrdnerZeilen(
                context,
                katalog,
                ordnerInhalt(katalog, const [OrdnerEbene.niveau], [?n],
                    deck: deck.thema),
                ortZeigen: true,
                onOrdner: (o) => context.push(AppRoutes.grammatikAusDeck(
                    deck.grammatik!,
                    niveau: o.id)),
                onLektion: (e) =>
                    context.push(AppRoutes.grammatikAusDeck(e.route!)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
