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

  // ── Grundformen (shape-Enum → Geometrie) ─────────────────────
  // quadrat        ■  56 × 56, zentriert
  // raute          ◆  = Quadrat um 45° gedreht
  // dreieck_links  ◀  Höhe 56, Spitze zeigt nach links
  // ellipse        ⬬  rx 34, ry 22 (horizontal)
  // kreis          ○  r 28
  // kapsel             rx 45, ry 22 (Präpositions-Hülle)
  // blob_wellig        Kreis r 28 mit welligem Rand (unregelm. Verb)
  // blob_zahnrad       Kreis r 28 mit Zahnrad-Rand (Modalverb)
  // doppel_kreis       zwei konzentrische Kreise (trennbar regelm.)
  // doppel_blob        zwei konzentrische Blobs (trennbar unregelm.)
  // kurve_u        ‿   offene U-Kurve (Konjunktion)
  // kurve_welle    ~   Wellenlinie (Subjunktion)
  // kreis_mit_linie ○— Kreis mit horizontaler Linie (Konjunktionaladverb)
  // stern          *   (Partikel)
  // ── Verben, Entscheidung Lukas 2026-12-16 (bestehende Formen unverändert) ──
  // blob_halb          Kreis, rechte Hälfte wellig (gemischtes Verb)
  // blob_irregulaer    welliger Kreis mit dickem schwarzem Rand (unregelmäßig:
  //                    sein, haben, werden …; verbklasse "unregelmaessig")
  // innen ring_mitte   Ring in der Mitte = trennbar (wie doppel_*)
  // innen ring_rand    Ring klebt innen am linken Rand = untrennbar (Präfix fest)
  // ── Nur Etiketten auf Grammatikseiten (nie Wortsymbol) ──
  // wechsel_kreis      Ring links fest, rechts gestrichelt (Wechselpräfix)
  // hilfsverb_sein     Kreis mit Pfeil   · hilfsverb_haben  Kreis mit Punkt
  // dativ_akkusativ    ◀ ◆ nebeneinander (Kasus-Etikett)
  // kurve_u_doppel     ‿‿ (Doppelkonnektor) · kurve_welle_punkt  •~ (Relativsatz)
  // kapsel innen leer  (Konnektor «Präposition»)
  static const double quadratSeite   = 56;
  static const double dreieckHoehe   = 56;
  static const double ellipseRx      = 34, ellipseRy = 22;
  static const double kreisRadius    = 28;
  static const double kapselRx       = 45, kapselRy = 22;
  static const double ringRandAbstand = 2;  // ring_rand: Abstand zum Außenrand

  // ── Größenverhältnisse ───────────────────────────────────────
  static const double kleinFaktor        = 0.60; // size "klein" = 60 % der großen Form
  static const double doppelInnenFaktor  = 0.50; // Innenform bei doppel_* = 50 %, zentriert
  static const double kapselInnenFaktor  = 0.40; // innenform = 40 % der Kapsellänge, zentriert

  // ── Rahmen (Steigerung) ──────────────────────────────────────
  static const double rahmenNormal   = 2.5; // positiv
  static const double rahmenDick     = 5.0; // komparativ
  static const double rahmenSehrDick = 8.0; // superlativ

  /// rahmen-Enum ("normal"|"dick"|"sehr_dick") → Konturbreite.
  static double rahmenBreite(String? rahmen) => switch (rahmen) {
        'dick'      => rahmenDick,
        'sehr_dick' => rahmenSehrDick,
        _           => rahmenNormal,
      };

  // ── Streifen (Füllung streifen_* und Marker) ─────────────────
  static const int    streifenAnzahl  = 3;
  static const double streifenBreite  = 3;
  static const double streifenAbstand = 14;
  static const double diagonalGrad    = 135; // für streifen_diagonal

  // ── Füllungen (fuellung-Enum → Darstellung) ──────────────────
  // voll               : Form komplett in farbe_hex gefüllt
  // hohl               : nur Kontur, innen weiß/transparent
  // halb_unten         : horizontale Trennlinie in der Mitte,
  //                      untere Hälfte farbig, obere hohl
  // streifen_vertikal  : 3 vertikale Streifen (s. o.)
  // streifen_diagonal  : 3 Streifen, 135°
  // doppel_hohl        : Form-in-Form (50 %), beide hohl
  // doppel_voll        : Form-in-Form (50 %), beide farbig

  // ── Marker (marker-Enum → Glyphe, mittig auf dem Icon) ──────
  // strich_vertikal    |   Präsens
  // strich_diagonal    /   Präteritum
  // streifen_diagonal  ⑊⑊⑊ Partizip II
  // ausrufezeichen     !   Imperativ
}
