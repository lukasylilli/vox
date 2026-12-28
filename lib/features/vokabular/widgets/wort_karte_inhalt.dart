// FILE: lib/features/vokabular/widgets/wort_karte_inhalt.dart
// PHASE: L.4b (2026-09-24) — aus wort_seite_screen.dart herausgelöst.
// PURPOSE: Der Inhalt EINER Prompt-Karte (Schema 3.0) als Bausteine — EINE
//          Quelle für beide Seiten, die eine Karte zeigen:
//            · wort_seite_screen.dart  (Karte ohne altes App-Wort)
//            · word_detail_screen.dart (altes App-Wort: seine Seite wird um die
//              Karte ERWEITERT, nichts davon gelöscht — Regel L.4b, Lukas)
//          [WortKarteKopf]       Symbol + Wort(+Homograph-Nr.) + IPA + Niveau → Übersetzung
//                                → andere Karten gleicher Schreibung (Regel 19) → Hinweis
//          [WortKarteAbschnitte] Einordnung (F.6) → Beispiele → Kasus im Beispiel → Details je
//                                Wortart → Synonyme/Gegenteil/Komposita →
//                                Wortbildung → Wortnetz (klickbar) → Meine Notiz
//          Aussehen (Farbe/Form) nur aus core/grammatikon — nie aus der Karte.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/grammatikon/grammatikon_katalog.dart';
import '../../../core/grammatikon/grammatikon_painter.dart';
import '../../../core/grammatikon/grammatikon_resolver.dart';
import '../../../core/grammatikon/grammatikon_spec.dart';
import '../../../core/grammatikon/wort_card.dart' show WortZeile, artikelSpans;
import '../../../core/l10n/app_l10n.dart';
import '../../../core/widgets/vox_badge.dart';
import '../../../core/widgets/vox_button.dart';
import '../../../core/widgets/deutsch_text.dart';
import '../controllers/vokabular_controller.dart';
import '../data/betonung.dart';
import 'betonungs_zeile.dart';
import 'details_renderer.dart';
import 'homograph_hinweis.dart';
import 'kasus_beispiel_block.dart';
import 'wort_einordnung.dart';
import 'wort_notiz.dart';
import 'wortseite_bausteine.dart';

/// Kopf einer Karte: Symbol + Wort (Artikel in Genusfarbe) + IPA + Niveau,
/// darunter Übersetzung (aktive Sprache) und Hinweis (`anmerkung`, Deutsch).
class WortKarteKopf extends StatelessWidget {
  final Map<String, dynamic> card;
  const WortKarteKopf({super.key, required this.card});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final wort = card['wort'] as String? ?? '';
    final niveau = card['niveau'] as String?;
    final ipa = card['ipa'] as String?;
    final anmerkung = card['anmerkung'] as String?;
    final ueb = vokabUeb(context, card['uebersetzung']);
    final bedeutungen = vokabBedeutungenTexte(context, card);

    // Artikel in Genusfarbe — gleiche Quelle wie das Symbol (Puzzling).
    final descriptor = GrammatikonResolver.resolve(card);
    final descriptorColor = descriptor.color;
    final erklaerung = grammatikonEintragFuer(descriptor);
    final farbe = GrammatikonSpec.textFarbe(descriptorColor);
    final teile = wort.split(' ');
    final artikel = card['wortart'] == 'nomen' && teile.length > 1
        ? teile.first
        : null;
    final lemma = artikel != null ? teile.sublist(1).join(' ') : wort;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // ── Kopf ──
        Row(
          children: [
            // Antippen erklärt das Symbol (Lukas 2026-12-28).
            if (erklaerung == null)
              WortSymbol(card: card, size: 52)
            else
              Tooltip(
                message: AppL10n.meaning(context,
                    fa: 'معنی این علامت', en: 'What this symbol means'),
                child: InkWell(
                  key: const ValueKey('wortsymbol_erklaeren'),
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => context
                      .push(AppRoutes.symbolAnleitungBei(erklaerung.id)),
                  child: WortSymbol(card: card, size: 52),
                ),
              ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Fall 4 (der/die Abgeordnete, Lukas 2026-11-15): Artikel
                  // in der Zeile darüber, das Wort darunter — WortZeile.
                  if (artikel != null && artikel.contains('/'))
                    WortZeile(
                      card: card,
                      eineZeile: true,
                      style: theme.textTheme.headlineSmall,
                    )
                  else
                  Text.rich(
                    TextSpan(
                      children: [
                        if (artikel != null) ...[
                          // «der/die» (Regel 21): jeder Artikel in seiner Farbe.
                          ...artikelSpans(artikel, farbe),
                          const TextSpan(text: ' '),
                        ],
                        TextSpan(text: lemma),
                        // Homograph-Nummer (Regel 19): See¹ / See².
                        WidgetSpan(
                          alignment: PlaceholderAlignment.baseline,
                          baseline: TextBaseline.alphabetic,
                          child: HomographNummer(
                            id: card['id'] as String? ?? '',
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                    textDirection: TextDirection.ltr,
                  ),
                  if (ipa != null && ipa.isNotEmpty)
                    Text(
                      ipa,
                      textDirection: TextDirection.ltr,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  // Wechselpräfix (Lukas 2026-12-07): wo liegt die Betonung?
                  if (betonungVon(card, nurWechsel: true) case final b?)
                    BetonungsZeile(betonung: b),
                ],
              ),
            ),
            if (niveau != null) VoxBadge.level(niveau),
          ],
        ),
        // Mehrere Bedeutungen (Regel 20): nummeriert, eine je Zeile, mit
        // Hinweis «۲ معنی» — sonst wie bisher die Übersetzung in einer Zeile.
        if (bedeutungen != null) ...[
          const SizedBox(height: 10),
          Text(
            AppL10n.tf(context, 'bedeutungen_anzahl',
                {'n': vokabNr(context, bedeutungen.length)}),
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
          for (var i = 0; i < bedeutungen.length; i++)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                '${vokabNr(context, i + 1)}. ${bedeutungen[i]}',
                style: theme.textTheme.titleMedium,
              ),
            ),
        ] else if (ueb != null && ueb.isNotEmpty) ...[
          const SizedBox(height: 10),
          Text(ueb, style: theme.textTheme.titleMedium),
        ],
        // Homographen: seit dem Entwurf von Lukas (2026-11-15) steht der Weg
        // zu den anderen Bedeutungen als MehrdeutigBanner GANZ OBEN auf der
        // Wort-Seite (uebersicht_karte.dart), nicht mehr hier im Kopf.
        if (anmerkung != null && anmerkung.isNotEmpty) ...[
          const SizedBox(height: 6),
          // anmerkung ist laut Wort-Prompt immer Deutsch ⇒ DeutschText
          DeutschText(
            anmerkung,
            style: theme.textTheme.bodySmall?.copyWith(
              fontStyle: FontStyle.italic,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}

/// Alle Abschnitte einer Karte unter Kopf und Aktionen.
class WortKarteAbschnitte extends StatelessWidget {
  final Map<String, dynamic> card;

  /// id → Index-Eintrag (NICHT volle Karten) — nur für „gibt es das Wort?".
  final Map<String, Map<String, dynamic>> byId;
  const WortKarteAbschnitte({
    super.key,
    required this.card,
    required this.byId,
  });

  @override
  Widget build(BuildContext context) {
    // etymologie: zweisprachig {fa, en} → aktive Sprache; String = alte Karten.
    final etyRoh = card['etymologie'];
    final etymologie = etyRoh is Map
        ? vokabUeb(context, etyRoh)
        : etyRoh as String?;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // ── Einordnung: Beruf / anstößig / veraltet + Ersatz (F.6) ──
        WortEinordnung(card: card, byId: byId),

        // ── Beispiele ──
        _beispiele(context),

        // ── Mehr Beispiele aus Auswendiglernen (Regel 24) ──
        _weitereBeispiele(context),

        // ── Hinweise aus Auswendiglernen (Regel 26) ──
        _deckHinweise(context),

        // ── Kasus im Beispiel (Extra-Box, nur Dativ/Akkusativ-Verben) ──
        _kasusBeispiele(context),

        // ── Wortart-spezifische Details ──
        DetailsRenderer(card: card),

        // ── Synonyme / Gegenteil (antonyme) / Komposita ──
        _wortListe(context, 'Synonyme', card['synonyme']),
        _wortListe(context, 'Gegenteil', card['antonyme']),
        _wortListe(context, 'Komposita', card['komposita']),

        // ── Wortbildung (etymologie, Schema 3.0 — 1 Zeile) ──
        if (etymologie != null && etymologie.isNotEmpty)
          Sektion(
            titel: 'Wortbildung',
            children: [BeispielBlock(satz: etymologie)],
          ),

        // ── Wortnetz ──
        _wortnetz(context),

        // ── Meine Notiz (Freitext, Farbe pro Wort — user state) ──
        WortNotizSektion(wortId: card['id'] as String? ?? ''),
      ],
    );
  }

  Widget _beispiele(BuildContext context) {
    final beispiele = (card['beispiele'] as List?)?.cast<Map>() ?? const [];
    if (beispiele.isEmpty) return const SizedBox.shrink();
    return Sektion(
      titel: AppL10n.t(context, 'examples'),
      children: [
        for (final b in beispiele)
          BeispielBlock(
            // Regel 20: zu welcher Bedeutung der Satz gehört («A2 · معنی ۲»).
            badge: [
              if (b['niveau'] case final String niveau) niveau,
              if (b['bedeutung'] case final int nr)
                AppL10n.tf(context, 'bedeutung_nr', {'n': vokabNr(context, nr)}),
            ].join(' · '),
            satz: b['satz'] as String? ?? '',
            uebersetzung: vokabUeb(context, b['uebersetzung']),
          ),
      ],
    );
  }

  /// Deck-Namen für das Badge (Regel 24) — Anzeige nur im Code, die Karte
  /// trägt nur den Schlüssel (Regel 1: keine Darstellung in den Daten).
  static const _deckNamen = {
    'praepositionen': 'Nomen · Verb · Adjektiv + Präposition',
    'verb_praep': 'Verben mit Präpositionen',
    'reflexiv': 'Reflexivverben',
    'dativ_akkusativ': 'Dativ und Akkusativ Verben',
    'trennbar': 'Trennbare und untrennbare Verben',
    'unregelm_verben': 'Unregelmäßige Verben',
    'modalverben': 'Modalverben',
    'positionsverben': 'Positionsverben (liegen · legen …)',
    'konnektoren': 'Satzkonnektoren',
    'nvv': 'Nomen-Verb-Verbindungen',
    'redemittel_goethe_b2': 'Goethe B2 Redemittel',
    'redemittel_oesd_b2': 'ÖSD B2 Redemittel',
    'redemittel_oesd_c1': 'ÖSD C1 Redemittel',
    'redemittel_1010': 'Redemittel 1010',
  };

  // Regel 24 (Lukas 2026-12-06): Sätze aus Auswendiglernen-Decks, wörtlich,
  // eigene Sektion unter «Beispiele» (die Regel «genau 2» bleibt unberührt).
  Widget _weitereBeispiele(BuildContext context) {
    final liste =
        (card['weitere_beispiele'] as List?)?.whereType<Map>().toList() ??
            const <Map>[];
    if (liste.isEmpty) return const SizedBox.shrink();
    return Sektion(
      titel: AppL10n.t(context, 'weitere_beispiele'),
      children: [
        for (final b in liste)
          BeispielBlock(
            badge: _deckNamen[b['quelle']] ?? '',
            satz: b['satz'] as String? ?? '',
            uebersetzung: vokabUeb(context, b['uebersetzung']),
          ),
      ],
    );
  }

  // Regel 26 (Lukas 2026-12-06): Hinweise der Auswendiglernen-Decks, wörtlich,
  // eigene Sektion unter «مثال‌های بیشتر»; Badge = Deck (+ Muster).
  Widget _deckHinweise(BuildContext context) {
    final liste = (card['deck_hinweise'] as List?)?.whereType<Map>().toList() ??
        const <Map>[];
    if (liste.isEmpty) return const SizedBox.shrink();
    return Sektion(
      titel: AppL10n.t(context, 'deck_hinweise'),
      children: [
        for (final h in liste)
          BeispielBlock(
            badge: [
              _deckNamen[h['quelle']] ?? '',
              if (h['muster'] case final String m when m.isNotEmpty) m,
            ].where((t) => t.isNotEmpty).join(' · '),
            satz: '',
            uebersetzung: vokabUeb(context, h['text']),
          ),
      ],
    );
  }

  // Extra-Box NUR für Dativ/Akkusativ-Verben: farbige Kasus-Beispiele.
  // Feld kasus_beispiele = [{satz, dativ:[…], akkusativ:[…], uebersetzung}].
  Widget _kasusBeispiele(BuildContext context) {
    final list = (card['kasus_beispiele'] as List?)?.cast<Map>() ?? const [];
    if (list.isEmpty) return const SizedBox.shrink();
    final hatDativ = list.any(
      (b) => ((b['dativ'] as List?) ?? const []).isNotEmpty,
    );
    final hatAkk = list.any(
      (b) => ((b['akkusativ'] as List?) ?? const []).isNotEmpty,
    );
    return Sektion(
      titel: 'Kasus im Beispiel',
      children: [
        KasusLegende(showDativ: hatDativ, showAkkusativ: hatAkk),
        const SizedBox(height: 4),
        for (final b in list)
          KasusBeispielBlock(
            satz: b['satz'] as String? ?? '',
            dativ: ((b['dativ'] as List?) ?? const []).cast<String>(),
            akkusativ: ((b['akkusativ'] as List?) ?? const []).cast<String>(),
            uebersetzung: vokabUeb(context, b['uebersetzung']),
          ),
      ],
    );
  }

  Widget _wortListe(BuildContext context, String titel, dynamic items) {
    final list = (items as List?)?.cast<Map>() ?? const [];
    if (list.isEmpty) return const SizedBox.shrink();
    return Sektion(
      titel: titel,
      children: [
        for (final s in list)
          BeispielBlock(
            satz: s['wort'] as String? ?? '',
            uebersetzung: vokabUeb(context, s['uebersetzung']),
          ),
      ],
    );
  }

  Widget _wortnetz(BuildContext context) {
    final netz = (card['wortnetz'] as Map?)?.cast<String, dynamic>();
    if (netz == null) return const SizedBox.shrink();

    // Schema 3.0: flache woerter-Liste (genau 5, mit id_ref).
    // Fallback: altes 2.0-Format (gruppen) wird flachgeklopft.
    final woerter =
        (netz['woerter'] as List?)?.cast<Map>() ??
        [
          for (final g in (netz['gruppen'] as List?)?.cast<Map>() ?? const [])
            ...(g['woerter'] as List?)?.cast<Map>() ?? const [],
        ];
    if (woerter.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final grundwort = netz['grundwort'] as String?;

    return Sektion(
      titel: grundwort == null ? 'Wortnetz' : 'Wortnetz · $grundwort',
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final w in woerter)
              _netzChip(context, w.cast<String, dynamic>()),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Text(
            AppL10n.t(context, 'wortnetz_hint'),
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.outline,
            ),
          ),
        ),
      ],
    );
  }

  Widget _netzChip(BuildContext context, Map<String, dynamic> eintrag) {
    final theme = Theme.of(context);
    final wort = eintrag['wort'] as String? ?? '';
    final wortart = eintrag['wortart'] as String? ?? '';
    final niveau = eintrag['niveau'] as String?;
    final ueb = vokabUeb(context, eintrag['uebersetzung']);

    // Schema 3.0 liefert id_ref direkt; sonst deterministisch ableiten.
    final id = eintrag['id_ref'] as String? ?? vokabId(wortart, wort);
    final vorhanden = byId.containsKey(id);

    final rand = vorhanden
        ? theme.colorScheme.primary
        : theme.colorScheme.outlineVariant;

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => _netzKlick(context, wort, id, vorhanden),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: rand, width: vorhanden ? 1.5 : 1),
          color: vorhanden
              ? theme.colorScheme.primary.withValues(alpha: 0.08)
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              wort,
              textDirection: TextDirection.ltr,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: vorhanden ? theme.colorScheme.primary : null,
              ),
            ),
            if (ueb != null || niveau != null)
              Text(
                [?niveau, ?ueb].join(' · '),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _netzKlick(
    BuildContext context,
    String wort,
    String id,
    bool vorhanden,
  ) {
    if (vorhanden) {
      // push (nicht go) → Ketten-Navigation Sicht → Ansicht → … und zurück.
      context.push(AppRoutes.vokabularWort(id));
      return;
    }
    showDialog<void>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Text(wort, textDirection: TextDirection.ltr),
        content: Text(AppL10n.t(dialogCtx, 'not_in_vokabular')),
        actions: [
          VoxButton.text(
            label: AppL10n.t(dialogCtx, 'cancel'),
            onPressed: () => Navigator.of(dialogCtx).pop(),
          ),
          VoxButton.text(
            label: AppL10n.t(dialogCtx, 'search_in_vokabular'),
            onPressed: () {
              Navigator.of(dialogCtx).pop();
              // Liste der Vokabular-Karten = «Alle Wörter» (mit Vorbefüllung).
              context.push(
                '${AppRoutes.wortschatzList}?suche=${Uri.encodeComponent(wort)}',
              );
            },
          ),
        ],
      ),
    );
  }
}
