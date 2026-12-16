// FILE: lib/core/constants/vox_colors.dart
// STATUS: [x] LIVE (B1 — 2026-07-04)
// PURPOSE: Unified color tokens — the single import point for every semantic
//          color in the app. Brand/section colors delegate to AppColors,
//          article colors to ArticleColors (no divergence). Screens use ONLY
//          VoxColors.* — never inline Color(0x...) switches.
import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'article_colors.dart';

abstract final class VoxColors {
  // ── Brand / status (delegates — one source of truth) ──────────────────────
  static const primary     = AppColors.primary;
  static const primaryDark = AppColors.primaryDark;
  static const secondary   = AppColors.secondary;
  static const success     = AppColors.success;
  static const error       = AppColors.error;
  static const warning     = AppColors.warning;

  // ── Etiketten: eine neutrale Farbe (Lukas 2026-12-16) ──────────────────
  // Niveau (A1–C2), Register, Wortart, Verbtyp und Kasus-Etiketten tragen
  // KEINE eigene Farbe mehr: Blau/Rot/Grün/Orange/Lila gehören allein den
  // Artikeln (GrammatikonSpec). Unterschieden wird nur durch den Text (und,
  // wo Lukas sie freigibt, durch die Grammatikon-Formen).
  static const etikett = Color(0xFF607D8B); // blau-grau

  // Die Namen bleiben, damit Aufrufer sich nicht ändern — alle = [etikett].
  static const cefrA1       = etikett;
  static const cefrA2       = etikett;
  static const cefrB1       = etikett;
  static const cefrB2       = etikett;
  static const cefrC1       = etikett;
  static const cefrC2       = etikett;
  static const cefrFallback = etikett;

  static Color cefr(String level) => etikett;

  // ── Article colors (delegates) ─────────────────────────────────────────────
  static const der = ArticleColors.der;
  static const die = ArticleColors.die;
  static const das = ArticleColors.das;

  static Color article(String? a) => ArticleColors.forString(a);

  // ── Register (formal / neutral / colloquial / informal) ─────────────────
  // Neutral wie alle Etiketten; der Unterschied steht als Text da
  // ([registerEtikett], VoxRegisterLabel).
  static const registerFormal     = etikett;
  static const registerNeutral    = etikett;
  static const registerColloquial = etikett;
  static const registerInformal   = etikett;

  static Color register(String r) => etikett;

  /// Kurzer deutscher Text für das Register (ersetzt den früheren Farbpunkt).
  static String registerEtikett(String r) => switch (r.toLowerCase()) {
        'formal'     => 'Formell',
        'colloquial' => 'Umgangssprachlich',
        'informal'   => 'Informell',
        _            => 'Neutral',
      };

  // ── Wortart ───────────────────────────────────────────────────────────────
  static const typeNomen     = etikett;
  static const typeVerb      = etikett;
  static const typeAdjektiv  = etikett;
  static const typeAdverb    = etikett;
  static const typeKonnektor = etikett;
  static const typeFallback  = etikett;

  static Color wordType(String t) => etikett;

  // ── Quiz feedback colors ───────────────────────────────────────────────────
  static const quizCorrect  = AppColors.success;
  static const quizWrong    = AppColors.error;
  static const quizSelected = AppColors.primary;
  static const quizNeutral  = Color(0xFF78909C);

  // ── Kasus im Beispielsatz (einzige Quelle — Audit 2026-11-11) ─────────────
  // Seit 2026-12-16 (Lukas) OHNE Farbe — Blau/Lila gehören den Artikeln:
  // Dativ = durchgezogene Unterstreichung, Akkusativ = gepunktete, beide in
  // der normalen Textfarbe und fett.
  static TextStyle kasusDativStil(TextStyle basis) => basis.copyWith(
        fontWeight         : FontWeight.w700,
        decoration         : TextDecoration.underline,
        decorationStyle    : TextDecorationStyle.solid,
        decorationThickness: 2,
      );
  static TextStyle kasusAkkusativStil(TextStyle basis) => basis.copyWith(
        fontWeight         : FontWeight.w700,
        decoration         : TextDecoration.underline,
        decorationStyle    : TextDecorationStyle.dotted,
        decorationThickness: 2.5,
      );
}
