// FILE: lib/features/auswendiglernen/widgets/deck_karten_liste.dart
// PHASE: Wortschatz 4ح Stufe 3 (Prinzip 9, Lukas 2026-12-06)
// PURPOSE: Liste eines Auswendiglernen-Decks — Zeile für Zeile GENAU wie in
//          «Alle Wörter» (WortschatzZeile: Symbol, Wort, Bedeutung, Niveau,
//          Ton, Leitner-Knopf; Mutterkarte als Übersichtszeile). Antippen ⇒
//          volle Wortseite. Keine eigene Detailseite im Deck mehr.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_l10n.dart';
import '../../vokabular/controllers/vokabular_controller.dart';
import '../../wortschatz/data/such_rang.dart';
import '../../wortschatz/widgets/wortschatz_zeile.dart';
import '../data/deck_karten.dart';

class DeckKartenListe extends ConsumerWidget {
  const DeckKartenListe(
      {super.key,
      required this.kartenIds,
      this.deck,
      this.etiketten = const {},
      this.kopf});

  /// Deck-Schlüssel (wie Regel 24, z. B. `verb_praep`) — dann steht vor
  /// jeder Familie die Zusammenfassungskarte dieses Decks.
  final String? deck;

  /// Karten-ids in der Reihenfolge des Decks (ohne Mutterkarten — die
  /// kommen von selbst vor ihre erste Karte).
  final List<String> kartenIds;

  /// Karten-id ⇒ kleines Etikett unter dem Wort (Deck ④: «sich ثابت»).
  final Map<String, String> etiketten;

  /// Optionaler Kopf über der ersten Zeile (Deck ④: «آموزش ویژه»).
  final Widget? kopf;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final byIdAsync = ref.watch(vokabIndexByIdProvider);
    return byIdAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('$e')),
      data: (byId) {
        final zeilen = deckZeilen(kartenIds, byId, deck: deck);
        if (zeilen.isEmpty) {
          return Center(child: Text(AppL10n.t(context, 'empty_filter')));
        }
        final k = kopf == null ? 0 : 1;
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(0, 4, 0, 80),
          itemCount: zeilen.length + k,
          itemBuilder: (_, j) {
            if (j < k) return kopf!;
            final i = j - k;
            return WortschatzZeile(
              etikett: etiketten[zeilen[i]['id']],
              treffer: SuchTreffer<Object>(
                wert: zeilen[i],
                lemma: zeilen[i]['wort'] as String? ?? '',
                rang: SuchRang.genau,
              ),
            );
          },
        );
      },
    );
  }
}
