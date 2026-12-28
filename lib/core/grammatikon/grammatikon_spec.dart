// FILE: lib/core/grammatikon/grammatikon_spec.dart
// PURPOSE: Zentrale Render-Spezifikation des Grammatikon-Icon-Systems (فاز V).
//          Prinzip wie vox_button.dart (Puzzling): das gespeicherte Wort-JSON
//          trägt nur die BEDEUTUNG (shape: "raute"), diese Spec die DARSTELLUNG
//          (wie eine Raute aussieht). Design ändern = nur diese Datei anfassen,
//          nie tausende JSONs. Entspricht render_tokens aus SUPER-PROMPT v1.0.
import 'package:flutter/material.dart';

/// Zentrale Render-Spezifikation des Grammatikon-Icon-Systems.
class GrammatikonSpec {
  GrammatikonSpec._();

  // ── Zeichenfläche ────────────────────────────────────────────
  static const double viewBox = 100;        // "0 0 100 100", Icon zentriert

  // ── Farben (fix) ─────────────────────────────────────────────
  // Entscheidung Lukas 2026-12-16: maskulin blau, feminin rot, neutral grün
  // (vorher grün/orange/lila). Plural wich deshalb von Rot auf Orange-Bernstein
  // aus, «der/die» von Türkis (lag zwischen dem neuen Blau und Grün) auf Lila.
  // Grün ist bewusst bläulich-dunkel und Rot heller gewählt, damit sich die
  // beiden auch bei Rot-Grün-Schwäche wenigstens in der Helligkeit trennen.
  static const Color maskulin = Color(0xFF2F6FDB); // blau
  static const Color feminin  = Color(0xFFD64541); // rot
  static const Color neutral  = Color(0xFF2E9E5B); // grün
  static const Color plural   = Color(0xFFE8912D); // orange-bernstein
  static const Color verb     = Color(0xFFBEB8B0); // grau
  static const Color kontur   = Color(0xFF1A1A1A); // schwarz
  static const Color weiss    = Color(0xFFFFFFFF);

  /// Substantiviertes Adjektiv für beide Geschlechter («der/die Abgeordnete»,
  /// Prompt-Regel 21): eigene Farbe, die sonst NIRGENDS als Wortfarbe vorkommt
  /// (Entscheidung Lukas 2026-11-15: das leere Quadrat wurde mit Adjektiven
  /// verwechselt). Seit 2026-12-16 Lila: blau (der) + rot (die) = lila.
  static const Color beideGenera = Color(0xFF8E5BB5); // lila

  /// Symbolfarbe → Farbe für den WORT-Text. Schwarz (Umriss) wäre im Dark
  /// Mode unlesbar, und [beideGenera] gehört nur dem Symbol (das Wort bleibt
  /// ungefärbt, die Artikel färbt die Zeile einzeln) ⇒ beide null = Theme.
  static Color? textFarbe(Color symbolFarbe) =>
      symbolFarbe == kontur || symbolFarbe == beideGenera ? null : symbolFarbe;

  /// Genus/Numerus-Enum ("maskulin"|"feminin"|"neutral"|"plural") → Farbe.
  static Color? genusFarbe(String? genus) => switch (genus) {
        'maskulin' => maskulin,
        'feminin'  => feminin,
        'neutral'  => neutral,
        'plural'   => plural,
        _          => null,
      };

  // ── Kachel (Entscheidung Lukas 2026-12-28) ───────────────────
  // Jedes Symbol liegt auf einer kleinen weißen Kachel. Dadurch sieht es im
  // hellen und im dunklen Modus genau gleich aus — keine Linie wechselt je
  // ihre Farbe.
  static const Color  kachelRand       = Color(0xFFD9D9E0);
  static const double kachelRadius     = 20;
  static const double kachelRandBreite = 1.5;
  static const double symbolAnteil     = 0.88; // Symbol auf der Kachel

  // ── Formen ───────────────────────────────────────────────────
  // Die ganze Liste mit Logik und Beispielen: grammatikon_katalog.dart;
  // Entscheidung und Stufen: docs/zukunft/SYMBOLE.md.
  // quadrat ■ Nominativ · raute ◆ Akkusativ · dreieck_links ◀ Dativ ·
  // ellipse (Auge) Genitiv · kreis · blob_wellig (unregelmäßig) ·
  // blob_halb (gemischt) · kapsel (Präposition) · linie_mitte (denn) ·
  // linie_ende (weil) · linie_doppel (weder … noch) ·
  // kreis_mit_linie (deshalb) · stern (Partikel)
  static const double nomenRadius    = 30; // halbe Seite: Nomen, Pronomen
  static const double adjektivRadius = 24; // Adjektiv: mittel
  static const double artikelRadius  = 15; // Artikel: klein
  static const double zahlRadius     = 28;
  static const double verbRadius     = 30;
  static const double adverbRadius   = 25;
  static const double doppelRadius   = 15; // innere Form im Pronomen

  // ── Linien ───────────────────────────────────────────────────
  static const double rahmenNormal   = 3.5; // Grundform
  static const double rahmenDick     = 6.5; // Komparativ
  static const double rahmenSehrDick = 10;  // Superlativ
  static const double hilfsverbRand  = 6;
  static const double linienBreite   = 4.5; // Konnektoren
  static const double streifenBreite = 3.5;

  /// rahmen-Enum ("normal"|"dick"|"sehr_dick") → Konturbreite.
  static double rahmenBreite(String? rahmen) => switch (rahmen) {
        'dick'      => rahmenDick,
        'sehr_dick' => rahmenSehrDick,
        _           => rahmenNormal,
      };
}
