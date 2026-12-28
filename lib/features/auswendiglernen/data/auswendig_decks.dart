// FILE: lib/features/auswendiglernen/data/auswendig_decks.dart
// PURPOSE: Katalog ALLER Auswendiglernen-Decks — die einzige Quelle für die
//          Deck-Liste (auswendiglernen_home_screen.dart) und die Startseite
//          eines Decks (deck_start_screen.dart). Feste Regel Lukas
//          2026-12-22: jedes Deck, auch jedes künftige, öffnet dieselbe
//          Startseite mit vier Knöpfen: Grammatik · Übung · Prüfung · Liste.
//          Neues Deck = ein Eintrag hier + Flag `deck.<id>` in
//          feature_flags.dart. Wächter: test/auswendig_decks_test.dart.
import 'package:flutter/material.dart';

import '../../../core/constants/app_routes.dart';
import '../../leitner/data/standard_decks.dart' show standardDeckPraefix;

class AuswendigDeck {
  const AuswendigDeck({
    required this.id,
    required this.titleDe,
    required this.titel,
    required this.levels,
    required this.icon,
    required this.color,
    this.beschreibung,
    this.liste,
    this.grammatik,
    this.thema,
    this.lektionen = false,
    this.uebungRoute,
  });

  /// Schlüssel in der Adresse (`/auswendiglernen/deck/<id>`) und im Flag.
  final String id;
  final String titleDe;

  /// l10n-Schlüssel: Name in der Lernersprache.
  final String titel;

  /// l10n-Schlüssel: kurze Beschreibung (Anzahl, Inhalt).
  final String? beschreibung;
  final List<String> levels;
  final IconData icon;
  final Color color;

  /// Adresse der Listenseite; `null` nur bei Decks ohne Inhalt (به‌زودی).
  final String? liste;

  /// Adresse der Grammatikseite; `null` ⇒ Knopf «به‌زودی».
  final String? grammatik;

  /// Thema in Prüfungen::Übungen (bei Büchern = Buch-id).
  final String? thema;

  /// Buch-Deck mit Prüfung nach Lektionen.
  final bool lektionen;

  /// Nur für Decks, deren Übung nicht in Prüfungen::Übungen liegt
  /// (Redewendungen: persönliche Karten, Entscheidung Lukas 2026-12-06).
  final String? uebungRoute;

  /// FeatureFlags-Schlüssel.
  String get flag => 'deck.$id';

  /// Adresse der Übungen; `null` ⇒ Knopf «به‌زودی».
  String? get uebung =>
      uebungRoute ?? (thema == null ? null : AppRoutes.uebungenThema(thema!));

  /// Adresse der Prüfung; `null` ⇒ Knopf «به‌زودی».
  String? get pruefung => lektionen
      ? AppRoutes.lektionen('${standardDeckPraefix}buch:$thema')
      : null;
}

/// Deck zu einer id aus der Adresse; `null` ⇒ gibt es nicht.
AuswendigDeck? auswendigDeck(String id) {
  for (final d in [...lernDecks, ...pruefungsDecks]) {
    if (d.id == id) return d;
  }
  return null;
}

/// Deutscher Name des Decks zu seinem Buch ([AuswendigDeck.thema]).
String deckNameVonThema(String thema) =>
    [...lernDecks, ...pruefungsDecks]
        .where((d) => d.thema == thema)
        .firstOrNull
        ?.titleDe ??
    thema;

// ─── Lern-Decks ──────────────────────────────────────────────────────────────

const lernDecks = [
  AuswendigDeck(
    id          : 'konnektoren',
    titleDe     : 'Satzkonnektoren',
    titel       : 'deck_konnektoren',
    beschreibung: 'deck_konn_sub',
    levels      : ['C1', 'C2'],
    icon        : Icons.link_rounded,
    color       : Color(0xFF1565C0),
    liste       : AppRoutes.konnektoren,
    grammatik   : AppRoutes.konnektorenGrammar,
    thema       : 'konnektoren',
    lektionen   : true,
  ),
  AuswendigDeck(
    id          : 'dativ_verben',
    titleDe     : 'Dativ und Akkusativ Verben',
    titel       : 'deck_dativ',
    beschreibung: 'deck_dativ_sub',
    levels      : ['A1', 'A2'],
    icon        : Icons.swap_horiz_rounded,
    color       : Color(0xFF6A1B9A),
    liste       : AppRoutes.dativVerben,
    grammatik   : AppRoutes.dativVerbenGrammar,
    thema       : 'dativ_akkusativ_verben',
    lektionen   : true,
  ),
  AuswendigDeck(
    id          : 'nvv',
    titleDe     : 'Nomen-Verb-Verbindungen',
    titel       : 'deck_nvv',
    beschreibung: 'deck_nvv_sub',
    levels      : ['A1', 'A2', 'B1', 'B2', 'C1'],
    icon        : Icons.extension_rounded,
    color       : Color(0xFF00695C),
    liste       : AppRoutes.nvv,
    grammatik   : AppRoutes.nvvGrammar,
    thema       : 'nomen_verb_verbindungen',
    lektionen   : true,
  ),
  AuswendigDeck(
    id          : 'praepositionen',
    titleDe     : 'Nomen · Verb · Adjektiv + Präposition',
    titel       : 'deck_praep',
    beschreibung: 'deck_praep_sub',
    levels      : ['B2'],
    icon        : Icons.category_rounded,
    color       : Color(0xFF2E7D32),
    liste       : AppRoutes.praepositionen,
    grammatik   : AppRoutes.praepositonenGrammar,
    thema       : 'nomen_verb_adjektiv_praeposition',
    lektionen   : true,
  ),
  AuswendigDeck(
    id          : 'redewendungen',
    titleDe     : 'Redewendungen',
    titel       : 'deck_idioms_sub',
    beschreibung: 'deck_personal_sub',
    levels      : [],
    icon        : Icons.format_quote_rounded,
    color       : Color(0xFF6750A4),
    liste       : AppRoutes.redewendungen,
    uebungRoute : AppRoutes.redewendungenCloze,
  ),
  AuswendigDeck(
    id          : 'relativsatz',
    titleDe     : 'Relativsatz',
    titel       : 'deck_relativ_sub',
    levels      : ['B1', 'B2'],
    icon        : Icons.account_tree_rounded,
    color       : Color(0xFFC62828),
  ),
  AuswendigDeck(
    id          : 'unregelm_verben',
    titleDe     : 'Unregelmäßige Verben',
    titel       : 'deck_unregelm',
    beschreibung: 'deck_unregelm_sub',
    levels      : ['A1', 'A2', 'B1'],
    icon        : Icons.format_list_numbered_rounded,
    color       : Color(0xFF1565C0),
    liste       : AppRoutes.unregelVerben,
    grammatik   : AppRoutes.unregelVerbenGrammar,
    thema       : 'unregelmaessige_verben',
    lektionen   : true,
  ),
  AuswendigDeck(
    id          : 'trennbar_verben',
    titleDe     : 'Trennbare und untrennbare Verben',
    titel       : 'deck_trennbar',
    beschreibung: 'deck_trennbar_sub',
    levels      : ['A1', 'A2'],
    icon        : Icons.call_split_rounded,
    color       : Color(0xFF0277BD),
    liste       : AppRoutes.trennbar,
    grammatik   : AppRoutes.trennbarGrammar,
    thema       : 'trennbare_untrennbare_verben',
    lektionen   : true,
  ),
  AuswendigDeck(
    id          : 'reflexiv_verben',
    titleDe     : 'Reflexivverben',
    titel       : 'deck_reflexiv',
    beschreibung: 'deck_reflexiv_sub',
    levels      : ['A2', 'B1'],
    icon        : Icons.loop_rounded,
    color       : Color(0xFF558B2F),
    liste       : AppRoutes.reflexiv,
    grammatik   : AppRoutes.reflexivGrammar,
    thema       : 'reflexivverben',
    lektionen   : true,
  ),
  AuswendigDeck(
    id          : 'verb_praep',
    titleDe     : 'Verben mit Präpositionen',
    titel       : 'deck_verbpraep',
    beschreibung: 'deck_verbpraep_sub',
    levels      : ['B1', 'B2'],
    icon        : Icons.merge_type_rounded,
    color       : Color(0xFF6A1B9A),
    liste       : AppRoutes.verbPraep,
    grammatik   : AppRoutes.verbPraepGrammar,
    thema       : 'verben_mit_praepositionen',
    lektionen   : true,
  ),
  AuswendigDeck(
    id          : 'modalverben',
    titleDe     : 'Modalverben',
    titel       : 'deck_modal',
    beschreibung: 'deck_modal_sub',
    levels      : ['A1', 'A2', 'B1'],
    icon        : Icons.tune_rounded,
    color       : Color(0xFF00695C),
    liste       : AppRoutes.modalverben,
    grammatik   : AppRoutes.modalverbenGrammar,
    thema       : 'modalverben',
    lektionen   : true,
  ),
  AuswendigDeck(
    id          : 'positionsverben',
    titleDe     : 'Positionsverben (liegen · legen …)',
    titel       : 'deck_position',
    beschreibung: 'deck_position_sub',
    levels      : ['A1', 'A2', 'B1'],
    icon        : Icons.chair_rounded,
    color       : Color(0xFF4E342E),
    liste       : AppRoutes.positionsverben,
    grammatik   : AppRoutes.positionsverbenGrammar,
    thema       : 'positionsverben',
    lektionen   : true,
  ),
  AuswendigDeck(
    id          : 'da_praepositionen',
    titleDe     : 'Da + Präpositionen',
    titel       : 'deck_dapraep',
    levels      : ['B1', 'B2'],
    icon        : Icons.merge_rounded,
    color       : Color(0xFFBF360C),
  ),
  AuswendigDeck(
    id          : 'adjektive',
    titleDe     : 'Adjektive',
    titel       : 'deck_adjektive',
    levels      : ['A2'],
    icon        : Icons.star_rounded,
    color       : Color(0xFFF9A825),
  ),
  AuswendigDeck(
    id          : 'adjektivdeklination',
    titleDe     : 'Adjektivdeklination (Mindmap)',
    titel       : 'deck_adj_sub',
    levels      : ['B1'],
    icon        : Icons.account_tree_rounded,
    color       : Color(0xFFFF8F00),
  ),
  AuswendigDeck(
    id          : 'tempusformen',
    titleDe     : 'Tempusformen',
    titel       : 'deck_tempus',
    levels      : ['C2'],
    icon        : Icons.access_time_rounded,
    color       : Color(0xFF37474F),
  ),
];

// ─── Prüfungs-Decks (unter der Trennlinie) ───────────────────────────────────

const pruefungsDecks = [
  AuswendigDeck(
    id          : 'goethe_b2',
    titleDe     : 'Goethe B2 Redemittel',
    titel       : 'deck_goethe',
    beschreibung: 'deck_goethe_sub',
    levels      : ['B2'],
    icon        : Icons.school_rounded,
    color       : Color(0xFF283593),
    liste       : AppRoutes.redemittelGoetheB2,
    grammatik   : AppRoutes.redemittelGoetheB2Grammar,
    thema       : 'redemittel_goethe_b2',
    lektionen   : true,
  ),
  AuswendigDeck(
    id          : 'oesd_b2',
    titleDe     : 'ÖSD B2 Redemittel',
    titel       : 'deck_oesd_b2',
    beschreibung: 'deck_oesd_sub',
    levels      : ['B2'],
    icon        : Icons.school_rounded,
    color       : Color(0xFF1A237E),
    liste       : AppRoutes.redemittelOesdB2,
    grammatik   : AppRoutes.redemittelOesdB2Grammar,
    thema       : 'redemittel_oesd_b2',
    lektionen   : true,
  ),
  AuswendigDeck(
    id          : 'oesd_c1',
    titleDe     : 'ÖSD C1 Redemittel',
    titel       : 'deck_oesd_c1',
    beschreibung: 'deck_oesd_c1_sub',
    levels      : ['C1'],
    icon        : Icons.school_rounded,
    color       : Color(0xFF880E4F),
    liste       : AppRoutes.redemittelOesdC1,
    grammatik   : AppRoutes.redemittelOesdC1Grammar,
    thema       : 'redemittel_oesd_c1',
    lektionen   : true,
  ),
  AuswendigDeck(
    id          : 'redemittel_1010',
    titleDe     : '1010 Redemittel',
    titel       : 'deck_1010',
    beschreibung: 'deck_1010_sub',
    levels      : ['B2', 'C1'],
    icon        : Icons.format_list_bulleted_rounded,
    color       : Color(0xFF4A148C),
    liste       : AppRoutes.redemittel1010,
    grammatik   : AppRoutes.redemittel1010Grammar,
    thema       : 'redemittel_1010',
    lektionen   : true,
  ),
  AuswendigDeck(
    id          : 'zusammenfassung',
    titleDe     : 'Redemittel für Zusammenfassung',
    titel       : 'deck_zusammenfassung',
    levels      : ['B2', 'C1'],
    icon        : Icons.summarize_rounded,
    color       : Color(0xFF00838F),
  ),
  AuswendigDeck(
    id          : 'a2_zusammenfassung',
    titleDe     : 'A2 Zusammenfassung',
    titel       : 'deck_a2_grammar',
    levels      : ['A2'],
    icon        : Icons.auto_stories_rounded,
    color       : Color(0xFF0277BD),
  ),
];
