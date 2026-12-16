// FILE: lib/core/grammatikon/grammatikon_resolver.dart
// PURPOSE: Das "Gehirn" des Grammatikon-Systems (فاز V, Stufe ۱).
//          Nimmt eine Wort-Karte (SUPER-PROMPT Schema 2.0) + optionalen Kontext
//          (Kasus, Genus, Numerus, Form) und entscheidet AUTOMATISCH, welches
//          grammatische Symbol angezeigt wird. Das Symbol wird NIRGENDS in den
//          Daten gespeichert — immer zur Laufzeit aus wortart + details berechnet.
//          Design ändern = nur GrammatikonSpec / diese Datei, nie die ۲۵٬۰۰۰ JSONs.
//          (Port des früheren symbolResolver.js — React Native → Flutter.)
import 'package:flutter/material.dart';
import 'grammatikon_spec.dart';

/// Rendering-Kontext: in welcher flektierten Form soll das Symbol gezeigt werden?
/// Alle Felder optional — Standard ist die Grundform (Nominativ, Singular).
class GrammatikonContext {
  final String kasus; // 'nominativ' | 'akkusativ' | 'dativ' | 'genitiv'
  final String numerus; // 'singular' | 'plural'
  final String? genus; // 'maskulin'|'feminin'|'neutral' — für Artikel/Pronomen/Adjektiv
  final String? form; // 'partizip1' | 'partizip2' | 'imperativ' | null
  final bool attributiv; // Adjektiv attributiv (dekliniert) vs. prädikativ (Grundform)

  const GrammatikonContext({
    this.kasus = 'nominativ',
    this.numerus = 'singular',
    this.genus,
    this.form,
    this.attributiv = false,
  });
}

/// Ergebnis des Resolvers: alles, was der Painter zum Zeichnen braucht.
/// shape/fuellung/marker/innen sind Enum-Strings aus GrammatikonSpec.
class GrammatikonDescriptor {
  /// Form ohne Zeichnung: der Painter malt nichts (Ausdruck-Karten).
  static const keinSymbol = 'keins';

  final String shape; // z. B. 'quadrat', 'raute', 'kapsel', 'blob_wellig'
  final String fuellung; // 'voll'|'hohl'|'halb_unten'|'streifen_vertikal'|'streifen_diagonal'|'doppel_voll'|'doppel_hohl'
  final Color color; // Genus-/Verb-Farbe
  final String? marker; // 'ausrufezeichen' | null (mittige Glyphe)
  final String? innen; // Kapsel: 'raute'|'dreieck_links'|'ellipse'|'beide'|'leer'; Verb: 'ring_mitte'|'ring_rand'; sonst null

  const GrammatikonDescriptor({
    required this.shape,
    required this.fuellung,
    required this.color,
    this.marker,
    this.innen,
  });
}

class GrammatikonResolver {
  const GrammatikonResolver._();

  static const _genusMap = {'der': 'maskulin', 'die': 'feminin', 'das': 'neutral'};

  /// Kasus → Grundform (Farbe = Genus, FORM = Kasus).
  static const _kasusForm = {
    'nominativ': 'quadrat',
    'akkusativ': 'raute',
    'dativ': 'dreieck_links',
    'genitiv': 'ellipse',
  };

  static String _formFuerKasus(String? kasus) => _kasusForm[kasus] ?? 'quadrat';

  /// Verbsymbol aus den Kartendaten → (shape, innen). Entscheidung Lukas
  /// 2026-12-16; die bisherigen Formen bleiben unverändert:
  ///   modalverb                       ⇒ blob_zahnrad (wie bisher)
  ///   Umriss: regelmaessig ⇒ glatt (kreis), sonst wellig (wie bisher);
  ///           NUR wenn die Karte verbklasse trägt zusätzlich
  ///           "gemischt" ⇒ blob_halb, "unregelmaessig" ⇒ blob_irregulaer
  ///   trennbar                        ⇒ Ring in der Mitte (doppel_kreis /
  ///                                     doppel_blob wie bisher)
  ///   untrennbar = trennbar false UND details.praefix.praefix nicht leer
  ///                                   ⇒ Ring am Rand
  /// Fehlt eine Angabe, bleibt die bisherige Form — nie raten (Regel 3).
  /// Wechselpräfix und Hilfsverb sind nur Etiketten: eine Karte hat EIN
  /// Symbol, und bei Wechselpräfix sagt `trennbar` schon, welche Lesart sie ist.
  static (String, String?) verbForm(Map<String, dynamic> details) {
    if (details['modalverb'] == true) return ('blob_zahnrad', null);
    final regelmaessig = details['regelmaessig'] == true;
    final trennbar = details['trennbar'] == true;
    final praefix = details['praefix'];
    final praefixText = praefix is Map ? praefix['praefix'] : null;
    final untrennbar =
        !trennbar && praefixText is String && praefixText.trim().isNotEmpty;

    final umriss = switch (details['verbklasse']) {
      'gemischt' => 'blob_halb',
      'unregelmaessig' => 'blob_irregulaer',
      _ => regelmaessig ? 'kreis' : 'blob_wellig',
    };

    if (trennbar) {
      return switch (umriss) {
        'kreis' => ('doppel_kreis', null),
        'blob_wellig' => ('doppel_blob', null),
        _ => (umriss, 'ring_mitte'),
      };
    }
    return (umriss, untrennbar ? 'ring_rand' : null);
  }

  /// Farbe EINES bestimmten Artikels («der» → maskulin …), sonst null.
  /// Für «der/die Abgeordnete» (Prompt-Regel 21) färbt die Zeile jeden
  /// Artikel einzeln — beide Farben sind richtig, keine wird geraten.
  static Color? artikelFarbe(String artikel) =>
      GrammatikonSpec.genusFarbe(_genusMap[artikel.trim().toLowerCase()]);

  /// Zentrale Entscheidung: Karte (+ Kontext) → Descriptor.
  static GrammatikonDescriptor resolve(
    Map<String, dynamic> card, [
    GrammatikonContext ctx = const GrammatikonContext(),
  ]) {
    final wortart = card['wortart'] as String?;
    final details = (card['details'] as Map?)?.cast<String, dynamic>() ?? const {};
    final kontur = GrammatikonSpec.kontur;

    switch (wortart) {
      case 'nomen':
        {
          // Regel 21: «der/die» (substantiviertes Adjektiv für beide
          // Geschlechter) hat KEIN einzelnes Genus ⇒ keine Genusfarbe wird
          // geraten. Statt des leeren Umrisses (sah aus wie ein Adjektiv)
          // gefüllt wie jedes Nomen, in der eigenen Farbe «beideGenera»
          // (Lukas 2026-11-15). Die Artikel färbt die Wortzeile einzeln.
          if (ctx.numerus != 'plural' &&
              ((details['genus'] as String?)?.contains('/') ?? false)) {
            return GrammatikonDescriptor(
              shape: _formFuerKasus(ctx.kasus),
              fuellung: 'voll',
              color: GrammatikonSpec.beideGenera,
            );
          }
          final genus = ctx.numerus == 'plural'
              ? 'plural'
              : _genusMap[details['genus'] as String?];
          return GrammatikonDescriptor(
            shape: _formFuerKasus(ctx.kasus),
            fuellung: 'voll',
            color: GrammatikonSpec.genusFarbe(genus) ?? GrammatikonSpec.verb,
          );
        }

      case 'artikel':
        {
          final bestimmt = details['typ'] == 'bestimmt';
          return GrammatikonDescriptor(
            shape: _formFuerKasus(ctx.kasus),
            fuellung: bestimmt ? 'voll' : 'hohl',
            color: GrammatikonSpec.genusFarbe(ctx.genus) ?? GrammatikonSpec.neutral,
          );
        }

      case 'pronomen':
        return GrammatikonDescriptor(
          shape: _formFuerKasus(ctx.kasus),
          fuellung: 'doppel_voll', // Form-in-Form
          color: GrammatikonSpec.genusFarbe(ctx.genus) ?? GrammatikonSpec.neutral,
        );

      case 'adjektiv':
        {
          // attributiv/dekliniert = Kasusform in Genusfarbe; sonst Grundform (Umriss)
          if (ctx.attributiv) {
            return GrammatikonDescriptor(
              shape: _formFuerKasus(ctx.kasus),
              fuellung: 'voll',
              color: GrammatikonSpec.genusFarbe(ctx.genus) ?? GrammatikonSpec.neutral,
            );
          }
          return GrammatikonDescriptor(shape: 'quadrat', fuellung: 'hohl', color: kontur);
        }

      case 'verb':
        {
          final (shape, innen) = verbForm(details);

          // Form-Marker: Partizip I/II als Streifen, Imperativ als Ausrufezeichen.
          if (ctx.form == 'partizip1') {
            return GrammatikonDescriptor(
                shape: shape, fuellung: 'streifen_vertikal', color: GrammatikonSpec.verb,
                innen: innen);
          }
          if (ctx.form == 'partizip2') {
            return GrammatikonDescriptor(
                shape: shape, fuellung: 'streifen_diagonal', color: GrammatikonSpec.verb,
                innen: innen);
          }
          if (ctx.form == 'imperativ') {
            return GrammatikonDescriptor(
                shape: shape,
                fuellung: 'voll',
                color: GrammatikonSpec.verb,
                marker: 'ausrufezeichen',
                innen: innen);
          }
          return GrammatikonDescriptor(
              shape: shape, fuellung: 'voll', color: GrammatikonSpec.verb, innen: innen);
        }

      case 'praeposition':
        {
          final kasus = details['kasus'] as String?;
          final innen = switch (kasus) {
            'wechsel' => 'beide',
            'akkusativ' => 'raute',
            'genitiv' => 'ellipse',
            _ => 'dreieck_links', // dativ (Standard)
          };
          return GrammatikonDescriptor(
              shape: 'kapsel', fuellung: 'hohl', color: kontur, innen: innen);
        }

      case 'konjunktion':
        {
          final untertyp = details['untertyp'] as String?;
          final shape = switch (untertyp) {
            'konjunktionaladverb' => 'kreis_mit_linie',
            'subordinierend' => 'kurve_welle',
            _ => 'kurve_u',
          };
          return GrammatikonDescriptor(shape: shape, fuellung: 'hohl', color: kontur);
        }

      case 'adverb':
        return GrammatikonDescriptor(shape: 'kreis', fuellung: 'hohl', color: kontur);

      case 'numerale':
        return GrammatikonDescriptor(shape: 'quadrat', fuellung: 'halb_unten', color: kontur);

      case 'partikel':
        return GrammatikonDescriptor(shape: 'stern', fuellung: 'voll', color: kontur);

      // Ausdruck (NVV, Redewendung, Redemittel — Lukas 2026-12-06): KEIN
      // Symbol («kein Symbol ist besser als ein falsches»); Textfarbe neutral.
      case 'ausdruck':
      case 'zusammenfassung':
        return GrammatikonDescriptor(
            shape: GrammatikonDescriptor.keinSymbol, fuellung: 'hohl', color: kontur);

      default:
        return GrammatikonDescriptor(shape: 'kreis', fuellung: 'hohl', color: GrammatikonSpec.verb);
    }
  }
}
