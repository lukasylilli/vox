// FILE: lib/core/router/app_router.dart
// DEPS: app_routes.dart + all screen files
// PURPOSE: GoRouter — all app routes. Replace PlaceholderSectionScreen per phase.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/home/screens/home_screen.dart';
import '../../features/leitner/screens/deck_screen.dart';
import '../../features/grammatik/screens/deck_grammatik_screen.dart';
import '../../features/grammatik/screens/grammar_exercise_screen.dart';
import '../../features/grammatik/screens/grammar_quiz_screen.dart';
import '../../features/grammatik/screens/grammatik_filter_screen.dart';
import '../../features/grammatik/screens/grammatik_frage_screen.dart';
import '../../features/grammatik/screens/grammatik_home_screen.dart';
import '../../features/grammatik/screens/grammatik_ordner_screen.dart';
import '../../features/grammatik/screens/grammatik_start_screen.dart';
import '../../features/grammatik/screens/grammatik_lektion_screen.dart';
import '../../features/grammatik/screens/grammatik_niveautest_screen.dart';
import '../../features/grammatik/screens/grammatik_pruefung_screen.dart';
import '../../features/grammatik/models/grammar_topic.dart';
import '../../features/grammatik/models/grammatik_ordner.dart';
import '../../features/grammatik/screens/lesson_detail_screen.dart';
import '../../features/grammatik/screens/level_lessons_screen.dart';
import '../../features/leitner/screens/leitner_home_screen.dart';
import '../../features/auswendiglernen/screens/auswendiglernen_home_screen.dart';
import '../../features/pruefungen/screens/exam_simulation_screen.dart';
import '../../features/pruefungen/screens/exam_type_screen.dart';
import '../../features/pruefungen/screens/pruefungen_home_screen.dart';
import '../../features/pruefungen/screens/pruefungen_pruefung_screen.dart';
import '../../features/pruefungen/screens/uebungen_filter_screen.dart';
import '../../features/pruefungen/screens/uebungen_screen.dart';
import '../../features/selbstlernen/screens/leitfaden_screen.dart';
import '../../features/selbstlernen/screens/pomodoro_screen.dart';
import '../../features/selbstlernen/screens/selbstlernen_home_screen.dart';
import '../../features/selbstlernen/screens/vorlagen_screen.dart';
import '../../features/fragen/screens/app_anleitung_screen.dart';
import '../../features/fragen/screens/fragen_screen.dart';
import '../../features/fragen/screens/symbol_anleitung_screen.dart';
import '../../features/more/screens/more_home_screen.dart';
import '../../features/more/screens/profil_screen.dart';
import '../../features/more/screens/settings_screen.dart';
import '../../features/more/screens/privacy_policy_screen.dart';
import '../../features/sozialmedien/screens/sozialmedien_screen.dart';
import '../../features/home/screens/search_results_screen.dart';
import '../../features/home/screens/such_filter_screen.dart';
import '../../features/more/screens/import_screen.dart';
import '../../features/sprechen/screens/sprech_text_screen.dart';
import '../../features/sprechen/screens/sprechen_home_screen.dart';
import '../../features/schreiben/screens/schreiben_home_screen.dart';
import '../../features/auswendiglernen/data/auswendig_decks.dart';
import '../../features/auswendiglernen/screens/category_items_screen.dart';
import '../../features/auswendiglernen/screens/deck_start_screen.dart';
import '../../features/auswendiglernen/screens/cloze_practice_screen.dart';
import '../../features/auswendiglernen/screens/memorize_card_screen.dart';
import '../../features/hoeren/screens/hoeren_home_screen.dart';
import '../../features/hoeren/screens/hoeren_quiz_screen.dart';
import '../../features/hoeren/screens/karaoke_screen.dart';
import '../../features/hoeren/screens/level_audio_list_screen.dart';
import '../../features/hoeren/screens/shadowing_screen.dart';
import '../../features/lesen/screens/lesen_home_screen.dart';
import '../../features/lesen/screens/level_texts_screen.dart';
import '../../features/lesen/screens/news_screen.dart';
import '../../features/lesen/screens/text_reader_screen.dart';
import '../../features/leitner/screens/leitner_review_screen.dart';
import '../../features/leitner/screens/lektion_pruefung_screen.dart';
import '../../features/selbstlernen/screens/pruefungs_ergebnisse_screen.dart';
import '../../features/leitner/screens/leitner_stats_screen.dart';
import '../../features/wortschatz/screens/add_word_screen.dart';
import '../../features/wortschatz/screens/book_list_screen.dart';
import '../../features/wortschatz/screens/book_words_screen.dart';
import '../../features/wortschatz/screens/level_words_screen.dart';
import '../../features/wortschatz/screens/wortschatz_filter_screen.dart';
import '../../features/wortschatz/screens/wortschatz_list_screen.dart';
import '../../features/wortschatz/screens/type_words_screen.dart';
import '../../features/wortschatz/screens/word_detail_screen.dart';
import '../../features/wortschatz/screens/wortschatz_home_screen.dart';
import '../../features/grammatik/screens/grammar_topic_screen.dart';
import '../../features/vokabular/screens/wort_seite_screen.dart';
import '../constants/app_routes.dart';
import '../services/feature_flags.dart';

/// Liste eines Buch-Decks = Wortschatz mit dem Filter dieses Decks, nie mehr
/// (feste Regel Lukas 2026-12-22).
Widget _deckListe(String id) {
  final deck = auswendigDeck(id)!;
  return WortschatzListScreen(buch: deck.thema, titel: deck.titleDe);
}

final appRouter = GoRouter(
  initialLocation: AppRoutes.home,
  routes: [
    GoRoute(
      path   : AppRoutes.home,
      builder: (ctx, _) => const HomeScreen(),
    ),

    // ── Wortschatz (فاز ۱ — LIVE) ────────────────────────────
    GoRoute(
      path   : AppRoutes.wortschatz,
      builder: (ctx, _) => const WortschatzHomeScreen(),
      routes : [
        GoRoute(
          path   : 'list',
          builder: (ctx, state) => WortschatzListScreen(
            initialQuery: state.uri.queryParameters['suche'] ?? '',
          ),
        ),
        GoRoute(
          path   : 'filter', // فاز F.2 — Filterseite von «Alle Wörter»
          builder: (ctx, state) => WortschatzFilterScreen(
            query: state.uri.queryParameters['suche'] ?? '',
            buch : state.uri.queryParameters['buch'],
          ),
        ),
        GoRoute(
          path   : 'add',
          builder: (ctx, _) => const AddWordScreen(),
        ),
        GoRoute(
          path   : 'level',
          builder: (ctx, state) {
            final level = state.uri.queryParameters['level'] ?? 'a1';
            return LevelWordsScreen(level: level);
          },
        ),
        GoRoute(
          path   : 'type',
          builder: (ctx, state) {
            final type = state.uri.queryParameters['type'] ?? 'nomen';
            return TypeWordsScreen(type: type);
          },
        ),
        GoRoute(
          path   : 'books',
          builder: (ctx, _) => const BookListScreen(),
          routes : [
            GoRoute(
              path   : ':bookId',
              builder: (ctx, state) {
                final id   = int.parse(state.pathParameters['bookId']!);
                final name = state.uri.queryParameters['name'];
                return BookWordsScreen(bookId: id, bookName: name);
              },
            ),
          ],
        ),
        GoRoute(
          path   : 'word/:wordId',
          builder: (ctx, state) {
            final id = int.parse(state.pathParameters['wordId']!);
            return WordDetailScreen(wordId: id);
          },
        ),
        // X.4 (2026-11-17): «Meine Kategorien» sind Decks im Leitner-Bereich.
        // Die alten Adressen leiten weiter (Lesezeichen, alte Links).
        GoRoute(
          path    : 'categories',
          redirect: (ctx, _) => AppRoutes.leitner,
          routes  : [
            GoRoute(
              path    : ':categoryId',
              redirect: (ctx, state) => AppRoutes.leitnerDeckSeite(
                  state.pathParameters['categoryId']!),
            ),
          ],
        ),
      ],
    ),

    // ── Leitner (فاز ۲ — LIVE) ───────────────────────────────
    GoRoute(
      path   : AppRoutes.leitner,
      builder: (ctx, _) => const LeitnerHomeScreen(),
      routes : [
        GoRoute(
          path   : 'review',
          builder: (ctx, state) => LeitnerReviewScreen(
              deckId: state.uri.queryParameters['deck'],
              art: LeitnerArt.ausText(state.uri.queryParameters['art'])),
        ),
        GoRoute(
          path   : 'stats',
          builder: (ctx, _) => const LeitnerStatsScreen(),
        ),
        // X.4 (2026-11-17): Seite eines Decks.
        GoRoute(
          path   : 'deck/:deckId',
          builder: (ctx, state) =>
              DeckScreen(deckId: state.pathParameters['deckId']!),
        ),
      ],
    ),

    // ── Grammatik (فاز ۴ — LIVE) ─────────────────────────────
    GoRoute(
      path   : AppRoutes.grammatik,
      builder: (ctx, _) => const GrammatikHomeScreen(),
      routes : [
        GoRoute(
          path   : 'lesson/:lessonId',
          builder: (ctx, state) {
            final id = int.parse(state.pathParameters['lessonId']!);
            return LessonDetailScreen(lessonId: id);
          },
          routes : [
            GoRoute(
              path   : 'exercise',
              builder: (ctx, state) {
                final id = int.parse(state.pathParameters['lessonId']!);
                return GrammarExerciseScreen(lessonId: id);
              },
            ),
            GoRoute(
              path   : 'quiz',
              builder: (ctx, state) {
                final id = int.parse(state.pathParameters['lessonId']!);
                return GrammarQuizScreen(lessonId: id);
              },
            ),
          ],
        ),
        GoRoute(
          path   : 'filter',
          builder: (ctx, state) => GrammatikFilterScreen(
              suche: state.uri.queryParameters['suche'] ?? ''),
        ),
        GoRoute(
          path   : 'ordner/:ansicht',
          builder: (ctx, state) => GrammatikOrdnerScreen(
            ansicht: GrammatikAnsicht.values
                    .asNameMap()[state.pathParameters['ansicht']] ??
                GrammatikAnsicht.standard,
            pfad: [
              for (final t
                  in (state.uri.queryParameters['pfad'] ?? '').split('/'))
                if (t.isNotEmpty) t,
            ],
          ),
        ),
        GoRoute(
          path   : 'start/:slug',
          builder: (ctx, state) =>
              GrammatikStartScreen(slug: state.pathParameters['slug']!),
        ),
        GoRoute(
          path   : 'frage/:slug',
          builder: (ctx, state) =>
              GrammatikFrageScreen(slug: state.pathParameters['slug']!),
        ),
        // Adresse bis 2026-12-25 (view = niveau|thema|satzglied).
        GoRoute(
          path    : 'katalog/:view/:key',
          redirect: (ctx, state) => AppRoutes.grammatikOrdner(
              state.pathParameters['view'] == 'satzglied'
                  ? GrammatikAnsicht.satzglieder.name
                  : state.pathParameters['view']!,
              [state.pathParameters['key']!]),
        ),
        GoRoute(
          path    : 'thema/:topicId',
          redirect: (ctx, state) {
            final slug = grammarTopicZuLektion[state.pathParameters['topicId']];
            return slug == null ? null : AppRoutes.grammatikLektion(slug);
          },
          builder : (ctx, state) => GrammarTopicScreen(
              topicId: state.pathParameters['topicId']!),
        ),
        GoRoute(
          path   : 'lektion/:slug',
          builder: (ctx, state) => GrammatikLektionScreen(
              slug: state.pathParameters['slug']!),
          routes : [
            // G7a: Übungen der Lektion — seit Stufe 2 «alte Übungen
            // ordnen» (Lukas 2026-12-17) keine eigene Seite mehr: dieselben
            // Übungen in Prüfungen::Übungen (nur Link, Pfad für alte Links).
            GoRoute(
              path    : 'uebung',
              redirect: (ctx, state) => AppRoutes.uebungenGrammatik(
                  state.pathParameters['slug']!),
            ),
          ],
        ),
        // Alte Adresse des Niveau-Tests (seit 2026-12-27 in Prüfungen);
        // vor ':level' registrieren.
        GoRoute(
          path    : 'quiz-niveau/:level',
          redirect: (ctx, state) =>
              AppRoutes.grammatikNiveauTest(state.pathParameters['level']!),
        ),
        GoRoute(
          path   : ':level',
          builder: (ctx, state) {
            final level = state.pathParameters['level']!;
            return LevelLessonsScreen(level: level);
          },
        ),
      ],
    ),

    // ── Lesen (فاز ۵ — LIVE) ─────────────────────────────────
    GoRoute(
      path   : AppRoutes.lesen,
      builder: (ctx, _) => const LesenHomeScreen(),
      routes : [
        GoRoute(
          path   : 'news',
          builder: (ctx, _) => const NewsScreen(),
        ),
        GoRoute(
          path   : 'text/:textId',
          builder: (ctx, state) {
            final id = int.parse(state.pathParameters['textId']!);
            return TextReaderScreen(textId: id);
          },
        ),
        GoRoute(
          path   : ':level',
          builder: (ctx, state) {
            final level = state.pathParameters['level']!;
            return LevelTextsScreen(level: level);
          },
        ),
      ],
    ),

    // ── Hören (فاز ۶ — LIVE) ─────────────────────────────────
    GoRoute(
      path   : AppRoutes.hoeren,
      builder: (ctx, _) => const HoerenHomeScreen(),
      routes : [
        GoRoute(
          path   : 'karaoke/:audioId',
          builder: (ctx, state) {
            final id = int.parse(state.pathParameters['audioId']!);
            return KaraokeScreen(audioId: id);
          },
        ),
        GoRoute(
          path   : 'shadowing/:audioId',
          builder: (ctx, state) {
            final id = int.parse(state.pathParameters['audioId']!);
            return ShadowingScreen(audioId: id);
          },
        ),
        GoRoute(
          path   : 'quiz/:audioId',
          builder: (ctx, state) {
            final id = int.parse(state.pathParameters['audioId']!);
            return HoerenQuizScreen(audioId: id);
          },
        ),
        GoRoute(
          path   : ':level',
          builder: (ctx, state) {
            final level = state.pathParameters['level']!;
            return LevelAudioListScreen(level: level);
          },
        ),
      ],
    ),

    // ── Sprechen ─────────────────────────────────────────────
    GoRoute(
      path   : AppRoutes.sprechen,
      builder: (ctx, _) => const SprechenHomeScreen(),
      routes : [
        GoRoute(
          path   : 'ordner',
          builder: (ctx, state) => SprechenHomeScreen(pfad: [
            for (final t in (state.uri.queryParameters['pfad'] ?? '').split('/'))
              if (t.isNotEmpty) t,
          ]),
        ),
        GoRoute(
          path   : 'text/:slug',
          builder: (ctx, state) =>
              SprechTextScreen(slug: state.pathParameters['slug']!),
        ),
      ],
    ),

    // ── Schreiben (فاز ۱۳ — stub LIVE) ──────────────────────
    GoRoute(
      path   : AppRoutes.schreiben,
      builder: (ctx, _) => const SchreibenHomeScreen(),
    ),

    // ── Search (فاز ۱۱ — LIVE) ───────────────────────────────
    GoRoute(
      path   : AppRoutes.search,
      builder: (ctx, state) {
        final q = state.uri.queryParameters['q'] ?? '';
        return SearchResultsScreen(initialQuery: q);
      },
      routes : [
        GoRoute(
          path   : 'filter',
          builder: (ctx, state) => SuchFilterScreen(
              suche: state.uri.queryParameters['suche'] ?? ''),
        ),
      ],
    ),

    // ── Import (فاز ۱۲ — LIVE) ───────────────────────────────
    GoRoute(
      path   : AppRoutes.contentImport,
      builder: (ctx, _) => const ImportScreen(),
    ),

    // ── Auswendiglernen (فاز ۷ — LIVE) ──────────────────────
    GoRoute(
      path   : AppRoutes.auswendiglernen,
      builder: (ctx, _) => const AuswendiglernHomeScreen(),
      routes : [
        // Startseite eines Decks (Lukas 2026-12-22) — vor ':categoryId'.
        // Unbekannt oder noch ohne Inhalt ⇒ zurück zur Deck-Liste.
        GoRoute(
          path    : 'deck/:deckId',
          redirect: (ctx, state) {
            final deck = auswendigDeck(state.pathParameters['deckId']!);
            return deck != null && FeatureFlags.isLive(deck.flag)
                ? null
                : AppRoutes.auswendiglernen;
          },
          builder: (ctx, state) => DeckStartScreen(
              deck: auswendigDeck(state.pathParameters['deckId']!)!),
        ),
        GoRoute(
          path   : ':categoryId',
          builder: (ctx, state) {
            final idx = int.parse(state.pathParameters['categoryId']!);
            return CategoryItemsScreen(categoryIndex: idx);
          },
          routes: [
            GoRoute(
              path   : 'memorize',
              builder: (ctx, state) {
                final idx = int.parse(state.pathParameters['categoryId']!);
                return MemorizeCardScreen(categoryIndex: idx);
              },
            ),
            GoRoute(
              path   : 'cloze',
              builder: (ctx, state) {
                final idx = int.parse(state.pathParameters['categoryId']!);
                return ClozePracticeScreen(categoryIndex: idx);
              },
            ),
          ],
        ),
      ],
    ),

    // ── Prüfungen (فاز ۸ — LIVE) ─────────────────────────────
    GoRoute(
      path   : AppRoutes.pruefungen,
      builder: (ctx, _) => const PruefungenHomeScreen(),
      routes : [
        // Prüfungen::Übungen (Lukas 2026-12-17) — vor ':type'.
        GoRoute(
          path   : 'uebungen',
          builder: (ctx, state) => UebungenScreen(
              thema    : state.uri.queryParameters['thema'],
              grammatik: state.uri.queryParameters['grammatik']),
          routes : [
            GoRoute(
              path   : 'filter',
              builder: (ctx, state) => UebungenFilterScreen(
                  suche: state.uri.queryParameters['suche'] ?? ''),
            ),
            GoRoute(
              path   : 'ordner',
              builder: (ctx, state) => UebungenOrdnerScreen(
                  id: state.uri.queryParameters['id'] ?? ''),
            ),
          ],
        ),
        GoRoute(
          path   : 'pruefung',
          builder: (ctx, _) => const PruefungenPruefungScreen(),
          routes : [
            GoRoute(
              path   : 'grammatik',
              builder: (ctx, _) => const GrammatikPruefungenScreen(),
              routes : [
                GoRoute(
                  path   : 'niveau/:level',
                  builder: (ctx, state) => GrammatikNiveauTestScreen(
                      level: state.pathParameters['level']!),
                ),
                GoRoute(
                  path   : ':slug',
                  builder: (ctx, state) => GrammatikPruefungScreen(
                      slug: state.pathParameters['slug']!),
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          path   : ':type',
          builder: (ctx, state) {
            final org = state.pathParameters['type']!;
            return ExamTypeScreen(orgKey: org);
          },
          routes: [
            GoRoute(
              path   : ':level/simulation',
              builder: (ctx, state) {
                final org   = state.pathParameters['type']!;
                final level = state.pathParameters['level']!;
                return ExamSimulationScreen(orgKey: org, level: level);
              },
            ),
          ],
        ),
      ],
    ),

    // ── Selbstlernen (فاز ۹ — LIVE) ─────────────────────────
    GoRoute(
      path   : AppRoutes.selbstlernen,
      builder: (ctx, _) => const SelbstlernenHomeScreen(),
      routes : [
        GoRoute(
          path   : 'pomodoro',
          builder: (ctx, _) => const PomodoroScreen(),
        ),
        GoRoute(
          path   : 'leitfaden',
          builder: (ctx, _) => const LeitfadenScreen(),
        ),
        GoRoute(
          path   : 'vorlagen',
          builder: (ctx, _) => const VorlagenScreen(),
        ),
        // Lukas 2026-12-07: Ergebnisse aller abgeschlossenen Prüfungen.
        GoRoute(
          path   : 'ergebnisse',
          builder: (ctx, _) => const PruefungsErgebnisseScreen(),
        ),
      ],
    ),

    // ── Fragen (فاز ۱۰ — LIVE) ──────────────────────────────
    GoRoute(
      path   : AppRoutes.fragen,
      builder: (ctx, _) => const FragenScreen(),
      routes: [
        GoRoute(
          path   : 'anleitung',
          builder: (ctx, _) => const AppAnleitungScreen(),
          routes: [
            GoRoute(
              path   : 'symbole',
              builder: (ctx, state) => SymbolAnleitungScreen(
                  eintragId: state.uri.queryParameters['symbol']),
            ),
          ],
        ),
      ],
    ),

    // ── Sozialmedien (فاز ۱۰ — LIVE) ────────────────────────
    GoRoute(
      path   : AppRoutes.sozialmedien,
      builder: (ctx, _) => const SozialmedienScreen(),
    ),

    // ── Konnektoren ───────────────────────────────────────────
    GoRoute(
      path   : AppRoutes.konnektoren,
      builder: (ctx, _) => _deckListe('konnektoren'),
      routes : [
        GoRoute(
          path   : 'grammar',
          builder: (ctx, state) => DeckGrammatikScreen(
              deckId: 'konnektoren',
              niveau: state.uri.queryParameters['niveau']),
        ),
        // Lukas 2026-12-16 (Deck ⑧, ۴ک (ج)): altes Quiz und alte Detailseite
        // ersetzt durch Wortkarte, freie Übung und Prüfung nach Lektionen.
      ],
    ),

    // ── More (فاز ۱۰ — LIVE) ─────────────────────────────────
    // ── Dativ-Verben ──────────────────────────────────────────
    GoRoute(
      path   : AppRoutes.dativVerben,
      builder: (ctx, _) => _deckListe('dativ_verben'),
      routes : [
        GoRoute(
          path   : 'grammar',
          builder: (ctx, state) => DeckGrammatikScreen(
              deckId: 'dativ_verben',
              niveau: state.uri.queryParameters['niveau']),
        ),
      ],
    ),

    // ── NVV (Nomen-Verb-Verbindungen) ────────────────────────
    GoRoute(
      path   : AppRoutes.nvv,
      builder: (ctx, _) => _deckListe('nvv'),
      routes : [
        GoRoute(
          path   : 'grammar',
          builder: (ctx, state) => DeckGrammatikScreen(
              deckId: 'nvv',
              niveau: state.uri.queryParameters['niveau']),
        ),
        GoRoute(
          // Lukas 2026-12-17: das alte Quiz ist in der EINEN Sammlung
          // Prüfungen::Übungen (feste Übungen, Thema = Deck) — Pfad nur für
          // alte Links.
          path    : 'quiz',
          redirect: (ctx, _) => AppRoutes.uebungenThema('nomen_verb_verbindungen'),
        ),
        GoRoute(
          // Prinzip 9 (Lukas 2026-12-22): die Deck-Zeile ist die Wortkarte,
          // eine eigene Detailseite gibt es nicht mehr — Pfad nur für alte
          // Links.
          path    : ':phraseId',
          redirect: (ctx, _) => AppRoutes.nvv,
        ),
      ],
    ),

    // ── Präpositionen ─────────────────────────────────────────
    GoRoute(
      path   : AppRoutes.praepositionen,
      builder: (ctx, _) => _deckListe('praepositionen'),
      routes : [
        GoRoute(
          path   : 'grammar',
          builder: (ctx, state) => DeckGrammatikScreen(
              deckId: 'praepositionen',
              niveau: state.uri.queryParameters['niveau']),
        ),
        // Lukas 2026-12-07: das alte Quiz ist ersetzt durch die Prüfung nach
        // Lektionen (AppRoutes.lektionen).
      ],
    ),

    // ── Reflexivverben ────────────────────────────────────────
    GoRoute(
      path   : AppRoutes.reflexiv,
      builder: (ctx, _) => _deckListe('reflexiv_verben'),
      routes : [
        GoRoute(
          path   : 'grammar',
          builder: (ctx, state) => DeckGrammatikScreen(
              deckId: 'reflexiv_verben',
              niveau: state.uri.queryParameters['niveau']),
        ),
        // Lukas 2026-12-08: das alte Quiz ist ersetzt durch die Prüfung nach
        // Lektionen (AppRoutes.lektionen), die Detailseite durch die Wortkarte.
      ],
    ),

    // ── Trennbare / Untrennbare Verben ────────────────────────
    GoRoute(
      path   : AppRoutes.trennbar,
      builder: (ctx, _) => _deckListe('trennbar_verben'),
      routes : [
        GoRoute(
          path   : 'grammar',
          builder: (ctx, state) => DeckGrammatikScreen(
              deckId: 'trennbar_verben',
              niveau: state.uri.queryParameters['niveau']),
        ),
        // Lukas 2026-12-09 (Deck ⑤, 4و): das alte Quiz ist ersetzt durch die
        // Prüfung nach Lektionen, die Detailseite durch die Wortkarte.
      ],
    ),

    // ── Verben mit Präpositionen ──────────────────────────────
    GoRoute(
      path   : AppRoutes.verbPraep,
      builder: (ctx, _) => _deckListe('verb_praep'),
      routes : [
        GoRoute(
          path   : 'grammar',
          builder: (ctx, state) => DeckGrammatikScreen(
              deckId: 'verb_praep',
              niveau: state.uri.queryParameters['niveau']),
        ),
        // Lukas 2026-12-07: das alte Quiz ist ersetzt durch die Prüfung nach
        // Lektionen (AppRoutes.lektionen).
      ],
    ),

    // ── Prüfung nach Lektionen (Buch-Decks, Lukas 2026-12-07) ──
    GoRoute(
      path   : AppRoutes.lektionenPfad,
      builder: (ctx, state) => LektionenScreen(
          buchDeckId: state.uri.queryParameters['deck'] ?? ''),
    ),

    // ── Redemittel 1010 ───────────────────────────────────────
    GoRoute(
      path   : AppRoutes.redemittel1010,
      builder: (ctx, _) => _deckListe('redemittel_1010'),
      routes : [
        GoRoute(
          path   : 'grammar',
          builder: (ctx, state) => DeckGrammatikScreen(
              deckId: 'redemittel_1010',
              niveau: state.uri.queryParameters['niveau']),
        ),
        GoRoute(
          // Lukas 2026-12-17: das alte Quiz ist in der EINEN Sammlung
          // Prüfungen::Übungen (feste Übungen, Thema = Deck) — Pfad nur für
          // alte Links.
          path    : 'quiz',
          redirect: (ctx, _) => AppRoutes.uebungenThema('redemittel_1010'),
        ),
        GoRoute(
          // Prinzip 9 (wie ÖSD B2/C1): die Deck-Zeile ist die Karte — Pfad
          // nur für alte Links.
          path    : ':phraseId',
          redirect: (ctx, _) => AppRoutes.redemittel1010,
        ),
      ],
    ),

    // ── Redemittel — Goethe B2 (Prüfungsdeck) ─────────────────
    GoRoute(
      path   : AppRoutes.redemittelGoetheB2,
      builder: (ctx, _) => _deckListe('goethe_b2'),
      routes : [
        GoRoute(
          path   : 'grammar',
          builder: (ctx, state) => DeckGrammatikScreen(
              deckId: 'goethe_b2',
              niveau: state.uri.queryParameters['niveau']),
        ),
        GoRoute(
          // Lukas 2026-12-17: das alte Quiz ist in der EINEN Sammlung
          // Prüfungen::Übungen (feste Übungen, Thema = Deck) — Pfad nur für
          // alte Links.
          path    : 'quiz',
          redirect: (ctx, _) => AppRoutes.uebungenThema('redemittel_goethe_b2'),
        ),
        GoRoute(
          // Prinzip 9 (wie ÖSD B2/C1 und 1010): die Deck-Zeile ist die
          // Karte — Pfad nur für alte Links.
          path    : ':phraseId',
          redirect: (ctx, _) => AppRoutes.redemittelGoetheB2,
        ),
      ],
    ),

    // ── Redemittel — ÖSD B2 (Prüfungsdeck) ────────────────────
    GoRoute(
      path   : AppRoutes.redemittelOesdB2,
      builder: (ctx, _) => _deckListe('oesd_b2'),
      routes : [
        GoRoute(
          path   : 'grammar',
          builder: (ctx, state) => DeckGrammatikScreen(
              deckId: 'oesd_b2',
              niveau: state.uri.queryParameters['niveau']),
        ),
        GoRoute(
          // Lukas 2026-12-17: das alte Quiz ist in der EINEN Sammlung
          // Prüfungen::Übungen (feste Übungen, Thema = Deck) — Pfad nur für
          // alte Links.
          path    : 'quiz',
          redirect: (ctx, _) => AppRoutes.uebungenThema('redemittel_oesd_b2'),
        ),
        GoRoute(
          // Prinzip 9 (Lukas 2026-12-22): die Deck-Zeile ist die Karte,
          // eine eigene Detailseite gibt es nicht mehr — Pfad nur für alte
          // Links.
          path    : ':phraseId',
          redirect: (ctx, _) => AppRoutes.redemittelOesdB2,
        ),
      ],
    ),

    // ── Redemittel — ÖSD C1 (Prüfungsdeck) ────────────────────
    GoRoute(
      path   : AppRoutes.redemittelOesdC1,
      builder: (ctx, _) => _deckListe('oesd_c1'),
      routes : [
        GoRoute(
          path   : 'grammar',
          builder: (ctx, state) => DeckGrammatikScreen(
              deckId: 'oesd_c1',
              niveau: state.uri.queryParameters['niveau']),
        ),
        GoRoute(
          // Lukas 2026-12-17: das alte Quiz ist in der EINEN Sammlung
          // Prüfungen::Übungen (feste Übungen, Thema = Deck) — Pfad nur für
          // alte Links.
          path    : 'quiz',
          redirect: (ctx, _) => AppRoutes.uebungenThema('redemittel_oesd_c1'),
        ),
        GoRoute(
          // Prinzip 9 (wie ÖSD B2): die Deck-Zeile ist die Karte — Pfad nur
          // für alte Links.
          path    : ':phraseId',
          redirect: (ctx, _) => AppRoutes.redemittelOesdC1,
        ),
      ],
    ),

    // ── Modalverben ───────────────────────────────────────────
    GoRoute(
      path   : AppRoutes.modalverben,
      builder: (ctx, _) => _deckListe('modalverben'),
      routes : [
        GoRoute(
          path   : 'grammar',
          builder: (ctx, state) => DeckGrammatikScreen(
              deckId: 'modalverben',
              niveau: state.uri.queryParameters['niveau']),
        ),
        // Lukas 2026-12-14 (Deck ⑦, ۴ی): die alte Detailseite ist ersetzt
        // durch die Wortkarte (Prinzip 9).
      ],
    ),

    // ── Positionsverben (Deck ⑨, Lukas 2026-12-21) ────────────
    GoRoute(
      path   : AppRoutes.positionsverben,
      builder: (ctx, _) => _deckListe('positionsverben'),
      routes : [
        GoRoute(
          path   : 'grammar',
          builder: (ctx, state) => DeckGrammatikScreen(
              deckId: 'positionsverben',
              niveau: state.uri.queryParameters['niveau']),
        ),
      ],
    ),

    // ── Unregelmäßige Verben ──────────────────────────────────
    GoRoute(
      path   : AppRoutes.unregelVerben,
      builder: (ctx, _) => _deckListe('unregelm_verben'),
      routes : [
        GoRoute(
          path   : 'grammar',
          builder: (ctx, state) => DeckGrammatikScreen(
              deckId: 'unregelm_verben',
              niveau: state.uri.queryParameters['niveau']),
        ),
        // Lukas 2026-12-09 (Deck ⑥, 4ط): das alte Quiz ist ersetzt durch die
        // Prüfung nach Lektionen, die Detailseite durch die Wortkarte.
      ],
    ),

    // ── Wort-Seite der Vokabular-Karten (فاز V) — Liste: «Alle Wörter» ──
    GoRoute(
      path   : AppRoutes.vokabularWortDetail,
      builder: (ctx, state) =>
          WortSeiteScreen(wortId: state.pathParameters['id']!),
    ),

    GoRoute(
      path   : AppRoutes.more,
      builder: (ctx, _) => const MoreHomeScreen(),
      routes : [
        GoRoute(
          path   : 'settings',
          builder: (ctx, _) => const SettingsScreen(),
        ),
        GoRoute(
          path   : 'profil',
          builder: (ctx, _) => const ProfilScreen(),
        ),
        GoRoute(
          path   : 'privacy',
          builder: (ctx, _) => const PrivacyPolicyScreen(),
        ),
      ],
    ),
  ],
);
