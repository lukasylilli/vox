// FILE: lib/features/vokabular/screens/wort_seite_screen.dart
// PURPOSE: Wort-Seite — vollständige Ansicht einer Karte (Schema 3.0, فاز V Stufe ۴).
//          Kopf (Symbol + Wort + IPA + Niveau) → Übersetzung (aktive Sprache) →
//          Actions → Beispiele → Details je Wortart → Synonyme/Antonyme/Komposita →
//          Wortnetz (klickbar: vorhanden → push nächste Wort-Seite, Ketten-Navigation;
//          fehlt → Dialog mit Suche). IDs der Wortnetz-Einträge werden über vokabId()
//          abgeleitet (deterministisch, Regel 5) — das id_ref der Karte wird hier nicht gelesen.
//          Kopf und Abschnitte: widgets/wort_karte_inhalt.dart (EINE Quelle, auch
//          für die erweiterte alte Seite).
//
// GRUNDREGEL (Lukas, 2026-09-24, ersetzt L.4b/L.4b-2/L.4c): JEDE Karte hat
//   IMMER ihre eigene Seite — auch wenn es das Wort (allein, mit Präposition,
//   mit «sich» oder als Teil eines Ausdrucks) schon vorher in der App gab.
//   Keine Umleitung auf eine alte Seite. Doppelte sucht Claude erst ganz am
//   Ende (L.4d); was damit passiert, entscheidet Lukas.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_l10n.dart';
import '../controllers/vokabular_controller.dart';
import '../widgets/wort_actions.dart';
import '../widgets/uebersicht_karte.dart';
import '../widgets/wort_karte_inhalt.dart';
import '../widgets/zusammenfassung_karte.dart';
import '../data/vokab_index.dart' show vokabIstZusammenfassung;

class WortSeiteScreen extends ConsumerWidget {
  final String wortId;
  const WortSeiteScreen({super.key, required this.wortId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // V.2: die volle Karte wird erst hier geladen (eine Datei); für die
    // Wortnetz-Links genügt der Index (gibt es das Wort?).
    final karteAsync = ref.watch(vokabKarteProvider(wortId));
    final byId = ref.watch(vokabIndexByIdProvider).valueOrNull ??
        const <String, Map<String, dynamic>>{};

    return karteAsync.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('$e'))),
      data: (card) {
        if (card == null) {
          return Scaffold(
            appBar: AppBar(),
            body: Center(
                child: Text(AppL10n.t(context, 'no_words_found'),
                    style: Theme.of(context).textTheme.bodyMedium)),
          );
        }
        // Übersichtskarte «الف» (Vier Fälle): eigene Seite, keine Datei.
        if (istUebersicht(card)) return UebersichtSeite(karte: card);
        // Zusammenfassungskarte (Lukas 2026-12-06): Index-Eintrag mit Formen.
        final eintrag = byId[card['id']];
        if (vokabIstZusammenfassung(eintrag)) {
          return ZusammenfassungSeite(karte: eintrag!);
        }
        return _WortSeiteBody(card: card, byId: byId);
      },
    );
  }
}

class _WortSeiteBody extends StatelessWidget {
  final Map<String, dynamic> card;

  /// id → Index-Eintrag (NICHT volle Karten) — nur für „gibt es das Wort?".
  final Map<String, Map<String, dynamic>> byId;
  const _WortSeiteBody({required this.card, required this.byId});

  @override
  Widget build(BuildContext context) {
    final wort = card['wort'] as String? ?? '';
    final teile = wort.split(' ');
    final lemma = card['wortart'] == 'nomen' && teile.length > 1
        ? teile.sublist(1).join(' ')
        : wort;

    return Scaffold(
      appBar: AppBar(title: Text(lemma)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Fall 4 (substantiviertes Adjektiv): erste Zeile = Verweis auf
          // die Grammatik-Lektion «Adjektive als Nomen» (Lukas 2026-11-15).
          if (istAdjektivischesNomen(card)) ...[
            const AdjektivNomenVerweis(),
            const SizedBox(height: 12),
          ],
          // Bedeutungskarte «ب/ج»: ganz oben der Weg zur Übersicht «الف».
          MehrdeutigBanner(id: card['id'] as String? ?? ''),
          // ── Kopf ──
          WortKarteKopf(card: card),
          const SizedBox(height: 14),
          WortActions(card: card),

          // ── Beispiele … Wortnetz … Meine Notiz ──
          WortKarteAbschnitte(card: card, byId: byId),
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}
