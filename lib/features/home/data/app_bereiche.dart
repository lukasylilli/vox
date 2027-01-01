// FILE: lib/features/home/data/app_bereiche.dart
// PHASE: Globale Suche findet auch die Bereiche der App (Lukas 2027-01-01:
//        «بخش های مهم داخل اپ هم سرچ کنه … لایتنر، دک های مختلف»)
// PURPOSE: Seiten der App für die globale Suche: die Bereiche der Startseite,
//          ihre wichtigen Unterseiten und jedes Auswendiglernen-Deck
//          (auswendig_decks.dart — neue Decks kommen von selbst dazu).
//          Neue Seite, die man suchen können soll ⇒ eine Zeile hier.
//          Wächter: test/start_suche_test.dart (Startseite vollständig),
//          test/globale_suche_test.dart (jede Adresse führt auf eine Seite).
import '../../../core/constants/app_routes.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/services/feature_flags.dart';
import '../../auswendiglernen/data/auswendig_decks.dart';
import 'such_index.dart';

typedef _Seite = ({
  String de,
  String fa,
  String en,
  String route,
  List<String> auch,
});

/// [auch]: andere Namen, unter denen man die Seite sucht.
_Seite _s(String de, String fa, String en, String route,
        [List<String> auch = const []]) =>
    (de: de, fa: fa, en: en, route: route, auch: auch);

final List<_Seite> _seiten = [
  // ── Startseite ──
  _s('Wortschatz', 'واژگان', 'Vocabulary', AppRoutes.wortschatz,
      ['کلمه‌ها', 'لغت', 'words']),
  _s('Grammatik', 'گرامر', 'Grammar', AppRoutes.grammatik, ['دستور زبان']),
  _s('Lesen', 'خواندن', 'Reading', AppRoutes.lesen, ['متن', 'texts']),
  _s('Hören', 'شنیداری', 'Listening', AppRoutes.hoeren,
      ['گوش دادن', 'hoeren', 'audio']),
  _s('Sprechen', 'مکالمه', 'Speaking', AppRoutes.sprechen,
      ['گفت‌وگو', 'صحبت', 'dialogues']),
  if (FeatureFlags.isLive('feature.schreiben'))
    _s('Schreiben', 'نوشتن', 'Writing', AppRoutes.schreiben),
  _s('Auswendiglernen', 'حفظیات', 'Memorising', AppRoutes.auswendiglernen,
      ['حفظ کردن', 'دک‌ها', 'decks']),
  _s('Prüfungen', 'آزمون‌ها', 'Exams', AppRoutes.pruefungen,
      ['امتحان', 'pruefungen', 'tests']),
  _s('Selbstlernen', 'خودیادگیری', 'Self-study', AppRoutes.selbstlernen),
  _s('Fragen & Antworten', 'سوالات متداول', 'FAQ', AppRoutes.fragen,
      ['پرسش', 'questions']),
  _s('Soziale Medien', 'شبکه‌های اجتماعی', 'Social media',
      AppRoutes.sozialmedien, ['Telegram', 'YouTube', 'تلگرام', 'یوتیوب']),
  _s('More', 'بیشتر', 'More', AppRoutes.more, ['Mehr']),
  // ── Wortschatz und Leitner ──
  _s('Leitner', 'لایتنر', 'Leitner boxes', AppRoutes.leitner,
      ['جعبه‌های لایتنر', 'مرور', 'Karteikarten', 'flashcards']),
  _s('Leitner: Statistik', 'آمار لایتنر', 'Leitner stats',
      AppRoutes.leitnerStats, ['پیشرفت', 'progress']),
  _s('Alle Wörter', 'همه‌ی کلمه‌ها', 'All words', AppRoutes.wortschatzList,
      ['دیکشنری', 'woerter', 'dictionary']),
  _s('Wort anfragen', 'درخواست کلمه', 'Request a word',
      AppRoutes.wortschatzAddWord, ['کلمه اضافه کن', 'add word']),
  // ── Prüfungen ──
  _s('Übungen', 'تمرین‌ها', 'Exercises', AppRoutes.uebungen,
      ['uebungen', 'practice']),
  _s('Prüfung', 'آزمون', 'Exam', AppRoutes.pruefungenPruefung,
      ['Goethe', 'telc', 'ÖSD', 'pruefung', 'test']),
  _s('Grammatikprüfung', 'آزمون گرامری', 'Grammar test',
      AppRoutes.grammatikPruefungen, ['آزمون گرامر']),
  // ── Selbstlernen ──
  _s('Routine', 'روتین', 'Routine', AppRoutes.selbstlernen,
      ['عادت', 'habits', 'Root-in']),
  _s('Pomodoro', 'تایمر تمرکز', 'Focus timer', AppRoutes.pomodoro,
      ['پومودورو']),
  _s('Lernpfad', 'مسیر یادگیری', 'Learning path', AppRoutes.leitfaden),
  _s('Vorlagen', 'قالب‌های تمرین', 'Practice templates', AppRoutes.vorlagen,
      ['نمونه']),
  _s('Ergebnisse', 'نتیجه‌ی آزمون‌ها', 'Test results',
      AppRoutes.pruefungsErgebnisse, ['نمره', 'scores']),
  // ── Hilfe und Einstellungen ──
  _s('App-Anleitung', 'راهنمای اپ', 'App guide', AppRoutes.appAnleitung,
      ['Hilfe', 'کمک', 'help']),
  _s('Symbole', 'راهنمای اشکال', 'Guide to the symbols',
      AppRoutes.symbolAnleitung, ['علامت‌ها', 'رنگ‌ها', 'colours']),
  _s('Profil & Konto', 'پروفایل و حساب', 'Profile and account',
      AppRoutes.profil, ['پشتیبان', 'backup', 'login']),
  _s('Einstellungen', 'تنظیمات', 'Settings', AppRoutes.settings,
      ['زبان', 'language', 'dark mode']),
  _s('Datenschutz', 'حریم خصوصی', 'Privacy', AppRoutes.privacyPolicy),
];

/// Alle Seiten und alle Decks mit Inhalt.
List<SuchEintrag> appBereiche() => [
      for (final s in _seiten)
        SuchEintrag(
          bereich: SuchBereich.seiten,
          titel: s.de,
          fa: s.fa,
          en: s.en,
          route: s.route,
          formen: s.auch,
        ),
      for (final d in [...lernDecks, ...pruefungsDecks])
        if (FeatureFlags.isLive(d.flag))
          SuchEintrag(
            bereich: SuchBereich.seiten,
            titel: d.titleDe,
            fa: AppL10n.inSprache('fa', d.titel),
            en: AppL10n.inSprache('en', d.titel),
            route: AppRoutes.auswendiglernDeckSeite(d.id),
            formen: const ['Deck', 'دک', 'Auswendiglernen'],
          ),
    ];
