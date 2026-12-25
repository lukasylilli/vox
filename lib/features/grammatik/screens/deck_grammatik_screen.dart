// FILE: lib/features/grammatik/screens/deck_grammatik_screen.dart
// PURPOSE: Grammatik eines Auswendiglernen-Decks (Stufe 2, Lukas 2026-12-25,
//          docs/zukunft/STRUKTUR_GRAMMATIK_UEBUNGEN.md): Ordner je Niveau
//          (`?niveau=a2`), darin ALLE Lektionen des Decks aus dem Grammatik-
//          Katalog (Feld `decks`) — dieselben Zeilen wie im Bereich
//          Grammatik. Tippen öffnet direkt den Text: Übung und Prüfung stehen
//          schon auf der Deck-Startseite. Kein eigener Inhalt.
//          Weiteres Deck umstellen = seine Lektionen in den Katalog, Text
//          `zusammenfassung_fa/en` im Katalog-Deck, Route hierher.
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
    final info = katalog.decks.firstWhere((d) => d.id == deck.thema);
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
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                      AppSizes.xs, 0, AppSizes.xs, AppSizes.md),
                  child: Text(
                    deutschImText(AppL10n.meaning(context,
                        fa: info.zusammenfassungFa,
                        en: info.zusammenfassungEn)),
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(height: 1.7),
                  ),
                ),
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
