// FILE: lib/features/grammatik/screens/deck_grammatik_screen.dart
// PURPOSE: Grammatik eines Auswendiglernen-Decks (Stufe 2, Lukas 2026-12-25,
//          docs/zukunft/STRUKTUR_GRAMMATIK_UEBUNGEN.md): ALLE Lektionen des
//          Decks aus dem Grammatik-Katalog (Feld `decks`), je Niveau ein
//          Kapitel, von leicht nach schwer. Kein eigener Inhalt: jede Zeile
//          öffnet dieselbe Lektionsseite wie der Bereich Grammatik.
//          Weiteres Deck umstellen = seine Lektionen in den Katalog, Text
//          `zusammenfassung_fa/en` im Katalog-Deck, Route hierher.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/widgets/deutsch_text.dart';
import '../../auswendiglernen/data/auswendig_decks.dart';
import '../../pruefungen/widgets/uebungen_link.dart';
import '../controllers/grammar_catalog_controller.dart';
import '../models/grammar_catalog.dart';
import '../widgets/grammatik_geruest.dart';

class DeckGrammatikScreen extends ConsumerWidget {
  const DeckGrammatikScreen({super.key, required this.deckId});

  /// [AuswendigDeck.id]
  final String deckId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final deck = auswendigDeck(deckId)!;
    return Scaffold(
      appBar: AppBar(title: DeutschText(deck.titleDe, ganzeZeile: false)),
      body: ref.watch(grammatikKatalogProvider).when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) =>
                Center(child: Text('${AppL10n.t(context, 'error')}: $e')),
            data: (katalog) => _inhalt(context, katalog, deck.thema!),
          ),
    );
  }

  Widget _inhalt(BuildContext context, GrammatikKatalog katalog, String thema) {
    final vomDeck = grammatikVonDeck(context);
    final info = katalog.decks.firstWhere((d) => d.id == thema);
    final je = <String, List<KatalogEintrag>>{};
    for (final e in katalog.byDeck(thema)) {
      (je[e.niveau.toUpperCase()] ??= []).add(e);
    }
    return GrammatikGeruest(
      zusammenfassung: AppL10n.meaning(context,
          fa: info.zusammenfassungFa, en: info.zusammenfassungEn),
      uebungsThema: thema,
      kapitel: [
        for (final MapEntry(key: niveau, value: lektionen) in je.entries)
          GrammatikKapitel(
            id: 'niveau_$niveau',
            titel: AppL10n.tf(context, 'gk_niveau', {'n': niveau}),
            niveau: niveau,
            abschnitte: [
              for (final e in lektionen)
                GrammatikAbschnitt.lektion(
                  id: e.slug,
                  titel: e.de,
                  untertitel: 'Lektion ${e.nummer} · '
                      '${AppL10n.meaning(context, fa: e.fa, en: e.en)}',
                  ziel: AppRoutes.grammatikAusDeck(e.route!, vomDeck: vomDeck),
                ),
            ],
          ),
      ],
    );
  }
}
