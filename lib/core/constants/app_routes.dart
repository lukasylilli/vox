// FILE: lib/core/constants/app_routes.dart
// PURPOSE: Route path constants — single source of truth for all navigation
class AppRoutes {
  AppRoutes._();

  static const home = '/';

  // Wortschatz
  static const wortschatz             = '/wortschatz';
  static const wortschatzList         = '/wortschatz/list';
  static const wortschatzFilter       = '/wortschatz/filter'; // فاز F.2
  static String wortschatzFilterSeite({String suche = '', String? buch}) {
    final q = [
      if (suche.isNotEmpty) 'suche=${Uri.encodeComponent(suche)}',
      if (buch != null) 'buch=${Uri.encodeQueryComponent(buch)}',
    ];
    return q.isEmpty ? wortschatzFilter : '$wortschatzFilter?${q.join('&')}';
  }
  static const wortschatzBooks        = '/wortschatz/books';
  static const wortschatzBookWords    = '/wortschatz/books/:bookId';
  static const wortschatzLevel        = '/wortschatz/level';
  static const wortschatzType         = '/wortschatz/type';
  static const wortschatzWordDetail   = '/wortschatz/word/:wordId';
  static const wortschatzAddWord      = '/wortschatz/add';
  static const wortschatzCategories   = '/wortschatz/categories';
  static const wortschatzCategoryDetail = '/wortschatz/categories/:categoryId';

  // Leitner
  static const leitner      = '/leitner';
  static const leitnerReview = '/leitner/review';
  static const leitnerStats  = '/leitner/stats';
  // X.4 (2026-11-17): eine Deck-Seite; Wiederholung eines Decks:
  // `/leitner/review?deck=<id>`.
  static String leitnerDeckSeite(String id) =>
      '$leitner/deck/${Uri.encodeComponent(id)}';
  // Lukas 2026-12-07: `art` = alles (Standard) · karten · uebungen.
  static String leitnerUeben(String? deckId, {String art = 'alles'}) {
    final q = [
      if (deckId != null) 'deck=${Uri.encodeQueryComponent(deckId)}',
      if (art != 'alles') 'art=${Uri.encodeQueryComponent(art)}',
    ];
    return q.isEmpty ? leitnerReview : '$leitnerReview?${q.join('&')}';
  }

  // Grammatik
  static const grammatik         = '/grammatik';
  static const grammatikLevel    = '/grammatik/:level';
  static const grammatikLesson   = '/grammatik/lesson/:lessonId';
  static const grammatikFilter   = '/grammatik/filter';

  /// Ein Ordner des Bereichs Grammatik (Lukas 2026-12-25), z. B. `thema`,
  /// [verben, reflexive_verben, a2]. ansicht = GrammatikAnsicht.name.
  static String grammatikOrdner(String ansicht, List<String> pfad) =>
      '/grammatik/ordner/$ansicht?pfad=${pfad.join('/')}';

  /// Startseite einer Lektion: Grammatik · Übungen · Prüfung (Lukas
  /// 2026-12-25). Hierhin führt jeder Link auf eine Grammatik, außer aus
  /// einem Deck ([grammatikAusDeck]).
  static String grammatikStart(String slug) => '/grammatik/start/$slug';

  /// Eine häufige Frage (docs/zukunft/HAEUFIGE_FRAGEN.md).
  static String grammatikFrage(String slug) => '/grammatik/frage/$slug';

  /// Nur der Text einer Lektion (G2)
  static String grammatikLektion(String slug) => '/grammatik/lektion/$slug';
  /// G7a: Übungen einer Lektion — seit Stufe 2 «alte Übungen ordnen»
  /// (Lukas 2026-12-17) nur noch eine Weiterleitung nach
  /// Prüfungen::Übungen ([uebungenGrammatik]); der Pfad bleibt für alte Links.
  static String grammatikLektionUebung(String slug) =>
      '/grammatik/lektion/$slug/uebung';

  // Lesen
  static const lesen      = '/lesen';
  static const lesenLevel = '/lesen/:level';
  static const lesenText  = '/lesen/text/:textId';
  static const lesenNews  = '/lesen/news';

  // Hören
  static const hoeren         = '/hoeren';
  static const hoerenLevel    = '/hoeren/:level';
  static const hoerenKaraoke  = '/hoeren/karaoke/:audioId';
  static const hoerenShadowing = '/hoeren/shadowing/:audioId';
  static const hoerenQuiz     = '/hoeren/quiz/:audioId';

  static const sprechen  = '/sprechen';
  static String sprechenOrdner(List<String> pfad) =>
      '/sprechen/ordner?pfad=${pfad.map(Uri.encodeQueryComponent).join('/')}';
  static String sprechenText(String slug) => '/sprechen/text/$slug';
  static const schreiben = '/schreiben';

  // Auswendiglernen
  static const auswendiglernen         = '/auswendiglernen';
  /// Startseite jedes Decks (Lukas 2026-12-22): Grammatik · Übung · Prüfung ·
  /// Liste. id aus features/auswendiglernen/data/auswendig_decks.dart.
  static const auswendiglernDeck       = '/auswendiglernen/deck/:deckId';
  static String auswendiglernDeckSeite(String id) => '/auswendiglernen/deck/$id';
  static const redewendungen           = '/auswendiglernen/0';
  static const redewendungenCloze      = '/auswendiglernen/0/cloze';
  static const auswendiglernCategory   = '/auswendiglernen/:categoryId';
  static const auswendiglernMemorize   = '/auswendiglernen/:categoryId/memorize';
  static const auswendiglernCloze      = '/auswendiglernen/:categoryId/cloze';

  // Prüfungen
  static const pruefungen           = '/pruefungen';
  static const pruefungenType       = '/pruefungen/:type';
  static const pruefungenSimulation = '/pruefungen/:type/:level/simulation';

  // Selbstlernen
  static const selbstlernen = '/selbstlernen';
  static const pomodoro     = '/selbstlernen/pomodoro';
  static const leitfaden    = '/selbstlernen/leitfaden';
  static const vorlagen     = '/selbstlernen/vorlagen';
  // Lukas 2026-12-07: Ergebnisse aller abgeschlossenen Prüfungen.
  static const pruefungsErgebnisse = '/selbstlernen/ergebnisse';

  // Lukas 2026-12-07: Prüfung nach Lektionen eines Buch-Decks
  // (aus Auswendiglernen und aus Prüfungen).
  // Lukas 2026-12-17: Prüfungen::Übungen — DER Ort aller Übungen;
  // Auswendiglernen und Grammatik verlinken nur hierher (mit Thema).
  static const uebungen       = '/pruefungen/uebungen';
  static const uebungenFilter = '/pruefungen/uebungen/filter';
  /// Ein Ordner von Prüfungen::Übungen (id wie das Leitner-Deck).
  static String uebungenOrdner(String id) =>
      '$uebungen/ordner?id=${Uri.encodeQueryComponent(id)}';
  /// «Prüfung» in Prüfungen: Prüfungen der Anbieter und nach Lektionen.
  static const pruefungenPruefung = '/pruefungen/pruefung';
  /// Grammatikprüfung (Lukas 2026-12-25): Liste und die Prüfung einer Lektion —
  /// dieselbe Adresse aus der Liste und vom Ende der Lektion.
  static const grammatikPruefungen = '/pruefungen/pruefung/grammatik';
  static String grammatikPruefung(String slug) => '$grammatikPruefungen/$slug';
  /// Niveau-Test mit Zufallsfragen (level = a1…c2) — steht nur in Prüfungen
  /// (Lukas 2026-12-27); `/grammatik/quiz-niveau/:level` leitet hierher.
  static String grammatikNiveauTest(String level) =>
      '$grammatikPruefungen/niveau/${level.toLowerCase()}';
  /// NVV in Prüfungen::Übungen (früher eigenes Quiz, Lukas 2026-12-17).
  static String get uebungenNvv => uebungenThema('nomen_verb_verbindungen');
  /// Grammatik-Seite, geöffnet von der Startseite eines Auswendiglernen-Decks:
  /// Links von dort zu weiteren Lektionen führen direkt zum Text, nicht zur
  /// Startseite der Lektion — Übung und Prüfung hat die Deck-Startseite schon
  /// (Lukas 2026-12-24/25). [niveau] = Ordner der Deck-Grammatik.
  static String grammatikAusDeck(String route, {String? niveau}) =>
      '$route?von=deck${niveau == null ? '' : '&niveau=$niveau'}';

  static String uebungenThema(String thema) =>
      '$uebungen?thema=${Uri.encodeQueryComponent(thema)}';
  /// Übungen einer Grammatik-Lektion (Stufe 2, 2026-12-17).
  static String uebungenGrammatik(String slug) =>
      '$uebungen?grammatik=${Uri.encodeQueryComponent(slug)}';

  static const lektionenPfad = '/lektionen';
  static String lektionen(String buchDeckId) =>
      '$lektionenPfad?deck=${Uri.encodeQueryComponent(buchDeckId)}';

  static const fragen      = '/fragen';
  /// Fragen › راهنمای اپ › راهنمای اشکال (Lukas 2026-12-28).
  static const appAnleitung    = '/fragen/anleitung';
  static const symbolAnleitung = '/fragen/anleitung/symbole';
  /// Dieselbe Seite, aufgeklappt bei einem Symbol (Katalog-id).
  static String symbolAnleitungBei(String eintragId) =>
      '$symbolAnleitung?symbol=${Uri.encodeQueryComponent(eintragId)}';
  static const sozialmedien = '/sozialmedien';

  // Search
  static const search = '/search';
  /// Filterseite der globalen Suche; [suche] = laufende Suche (für die Zahlen).
  static String suchFilter({String suche = ''}) => suche.isEmpty
      ? '/search/filter'
      : '/search/filter?suche=${Uri.encodeQueryComponent(suche)}';

  // More
  static const more          = '/more';
  static const settings      = '/more/settings';
  static const profil        = '/more/profil';
  static const privacyPolicy = '/more/privacy';

  // Import
  static const contentImport = '/import';

  // Konnektoren
  static const konnektoren        = '/konnektoren';
  static const konnektorenGrammar = '/konnektoren/grammar';

  // Dativ-Verben
  static const dativVerben        = '/dativ-verben';
  static const dativVerbenGrammar = '/dativ-verben/grammar';


  static bool isDativVerbenDetail(String location) =>
      RegExp(r'^/dativ-verben/\d+$').hasMatch(location);

  // NVV (Nomen-Verb-Verbindungen)
  static const nvv        = '/nvv';
  static const nvvQuiz    = '/nvv/quiz';
  static const nvvGrammar = '/nvv/grammar';


  // Präpositionen
  static const praepositionen         = '/praepositionen';
  static const praepositonenGrammar   = '/praepositionen/grammar';


  // Reflexivverben
  static const reflexiv        = '/reflexiv';
  static const reflexivGrammar = '/reflexiv/grammar';

  // Trennbare / Untrennbare Verben
  static const trennbar        = '/trennbar';
  static const trennbarGrammar = '/trennbar/grammar';


  // Verben mit Präpositionen
  static const verbPraep        = '/verb-praep';
  static const verbPraepGrammar = '/verb-praep/grammar';


  // Unregelmäßige Verben
  static const unregelVerben        = '/unregelm-verben';
  static const unregelVerbenGrammar = '/unregelm-verben/grammar';


  // Redemittel 1010
  static const redemittel1010       = '/redemittel-1010';
  static const redemittel1010Quiz   = '/redemittel-1010/quiz';
  static const redemittel1010Grammar = '/redemittel-1010/grammar';

  static String redemittel1010Detail(int id) => '/redemittel-1010/$id';

  // Redemittel — Prüfungsdecks (Goethe / ÖSD)
  static const redemittelGoetheB2     = '/redemittel-goethe-b2';
  static const redemittelGoetheB2Grammar = '/redemittel-goethe-b2/grammar';
  static const redemittelGoetheB2Quiz = '/redemittel-goethe-b2/quiz';

  static String redemittelGoetheB2Detail(int id) => '/redemittel-goethe-b2/$id';

  static const redemittelOesdB2     = '/redemittel-oesd-b2';
  static const redemittelOesdB2Grammar = '/redemittel-oesd-b2/grammar';
  static const redemittelOesdB2Quiz = '/redemittel-oesd-b2/quiz';

  static String redemittelOesdB2Detail(int id) => '/redemittel-oesd-b2/$id';

  static const redemittelOesdC1     = '/redemittel-oesd-c1';
  static const redemittelOesdC1Grammar = '/redemittel-oesd-c1/grammar';
  static const redemittelOesdC1Quiz = '/redemittel-oesd-c1/quiz';

  static String redemittelOesdC1Detail(int id) => '/redemittel-oesd-c1/$id';

  // Modalverben
  static const modalverben        = '/modalverben';
  static const modalverbenGrammar = '/modalverben/grammar';
  static const positionsverben        = '/positionsverben';
  static const positionsverbenGrammar = '/positionsverben/grammar';


  // Grammatik — eigenständige Themen (generisch, siehe grammar_topic.dart)
  static String grammatikThema(String topicId) => '/grammatik/thema/$topicId';

  // Wort-Seiten der Vokabular-Karten (فاز V) — Liste = «Alle Wörter»
  // (/wortschatz/list); das frühere Vokabular-Archiv wurde dorthin verschmolzen.
  static const vokabularWortDetail = '/vokabular/wort/:id';

  static String vokabularWort(String id) => '/vokabular/wort/$id';
}
