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
import 'wortgruppen.dart';

/// Rendering-Kontext: in welcher flektierten Form soll das Symbol gezeigt werden?
/// Alle Felder optional — Standard ist die Grundform (Nominativ, Singular).
class GrammatikonContext {
  final String kasus; // 'nominativ' | 'akkusativ' | 'dativ' | 'genitiv'
  final String numerus; // 'singular' | 'plural'
  final String? genus; // 'maskulin'|'feminin'|'neutral' — für Artikel/Pronomen/Adjektiv
  final String? form; // 'partizip1' | 'partizip2' | 'imperativ' | 'praesens' | 'praeteritum' | 'konjunktiv1' | 'konjunktiv2' | null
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
/// Welche Verbindungen es gibt und was sie bedeuten: grammatikon_katalog.dart.
class GrammatikonDescriptor {
  /// Form ohne Zeichnung: der Painter malt nichts (Ausdruck-Karten).
  static const keinSymbol = 'keins';

  /// 'quadrat'|'raute'|'dreieck_links'|'ellipse'|'kreis'|'blob_wellig'|
  /// 'blob_halb'|'kapsel'|'linie_mitte'|'linie_ende'|'linie_doppel'|
  /// 'kreis_mit_linie'|'stern'|[keinSymbol]
  final String shape;

  /// 'voll' (Farbe ohne Rand) · 'voll_rand' (Farbe mit schwarzem Rand) ·
  /// 'hohl' · 'halb_unten' (Adjektiv als Nomen) · 'endung' (nur rechts
  /// farbig) · 'streifen_vertikal'/'streifen_diagonal' (Partizip I/II) ·
  /// 'streifen_*_endung' · 'doppel_hohl'/'doppel_voll'/'doppel_innen'
  /// (Pronomen) · 'verb_innen' (Verb als Nomen) · 'wuerfel' (Zahl) ·
  /// 'loch' (Modalverb) · 'leer' (Hilfsverb)
  final String fuellung;
  final Color color; // Genus-/Verb-Farbe

  /// Zeitform am Verb: 'praesens'|'praeteritum'|'konjunktiv1'|'konjunktiv2'|
  /// 'ausrufezeichen' (Imperativ) | null
  final String? marker;

  /// Kapsel: 'raute'|'dreieck_links'|'ellipse'|'beide';
  /// Verb: 'praefix_aussen' (trennbar) | 'praefix_innen' (untrennbar) |
  /// 'praefix_beides' (umfahren); sonst null
  final String? innen;

  /// 'gross' (Nomen, Pronomen) | 'mittel' (Adjektiv) | 'klein' (Artikel)
  final String groesse;

  /// 'normal' | 'dick' (Komparativ) | 'sehr_dick' (Superlativ)
  final String rahmen;

  const GrammatikonDescriptor({
    required this.shape,
    required this.fuellung,
    required this.color,
    this.marker,
    this.innen,
    this.groesse = 'gross',
    this.rahmen = 'normal',
  });

  @override
  bool operator ==(Object other) =>
      other is GrammatikonDescriptor &&
      other.shape == shape &&
      other.fuellung == fuellung &&
      other.color == color &&
      other.marker == marker &&
      other.innen == innen &&
      other.groesse == groesse &&
      other.rahmen == rahmen;

  @override
  int get hashCode =>
      Object.hash(shape, fuellung, color, marker, innen, groesse, rahmen);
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

  /// Hilfsverben: leer, weil sie ein anderes Verb tragen.
  static const _hilfsverben = {'sein', 'haben', 'werden'};

  /// Verbsymbol aus den Kartendaten → (shape, fuellung, innen).
  /// Entscheidung Lukas 2026-12-28 (docs/zukunft/SYMBOLE.md):
  ///   Umriss  glatt = regelmäßig, wellig = unregelmäßig,
  ///           halb = gemischt (wortgruppen.dart → istGemischtesVerb)
  ///   Füllung voll, mit Loch = Modalverb, leer = Hilfsverb
  ///   Präfix  außen = trennbar, innen = untrennbar
  ///           (wortgruppen.dart → hatUntrennbareVorsilbe)
  /// Fehlt eine Angabe, bleibt die einfache Form — nie raten (Regel 3).
  static (String, String, String?) verbForm(Map<String, dynamic> details,
      {String? wort}) {
    if (details['modalverb'] == true) return ('blob_wellig', 'loch', null);
    if (_hilfsverben.contains(verbAllein(wort ?? ''))) {
      return ('blob_wellig', 'leer', null);
    }
    final umriss = istGemischtesVerb(wort ?? '', details)
        ? 'blob_halb'
        : details['regelmaessig'] == true
            ? 'kreis'
            : 'blob_wellig';
    if (details['trennbar'] == true) return (umriss, 'voll', 'praefix_aussen');
    final untrennbar = hatUntrennbareVorsilbe(wort ?? '', details);
    return (umriss, 'voll', untrennbar ? 'praefix_innen' : null);
  }

  /// Mutterkarte eines Doppelverbs (umfahren: trennbar UND untrennbar) aus
  /// ihren Verbkarten [glieder]: das Präfix liegt am Rand. null, wenn es kein
  /// Doppelverb ist oder die Bedeutungen verschieden konjugiert werden.
  static GrammatikonDescriptor? doppelverb(
      Iterable<Map<String, dynamic>> glieder) {
    final umrisse = <String>{}, praefixe = <String?>{};
    for (final k in glieder) {
      if (k['wortart'] != 'verb') continue;
      final (umriss, _, innen) = verbForm(
          (k['details'] as Map?)?.cast<String, dynamic>() ?? const {},
          wort: k['wort'] as String?);
      umrisse.add(umriss);
      praefixe.add(innen);
    }
    if (umrisse.length != 1 ||
        !praefixe.contains('praefix_aussen') ||
        !praefixe.contains('praefix_innen')) {
      return null;
    }
    return GrammatikonDescriptor(
      shape: umrisse.single,
      fuellung: 'voll',
      color: GrammatikonSpec.verb,
      innen: 'praefix_beides',
    );
  }

  /// Füllung eines Nomens nach seiner Herkunft (`wortbildung`, berechnet beim
  /// Bau des Wortindex: vokab_index.dart → vokabWortbildung). Eine volle Karte
  /// ohne dieses Feld kennt nur die Adjektiv-Deklination.
  static String _nomenFuellung(
      Map<String, dynamic> card, Map<String, dynamic> details) {
    switch (card['wortbildung']) {
      case 'verb':
        return 'verb_innen';
      case 'partizip1':
        return 'streifen_vertikal';
      case 'partizip2':
        return 'streifen_diagonal';
    }
    final adjektivisch = card['wortbildung'] == 'adjektiv' ||
        details['deklinationstyp'] == 'adjektivisch' ||
        ((details['genus'] as String?)?.contains('/') ?? false);
    return adjektivisch ? 'halb_unten' : 'voll';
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
          // geraten, sondern die eigene Farbe «beideGenera» (2026-11-15).
          // Die Artikel färbt die Wortzeile einzeln.
          final fuellung = _nomenFuellung(card, details);
          if (ctx.numerus != 'plural' &&
              ((details['genus'] as String?)?.contains('/') ?? false)) {
            return GrammatikonDescriptor(
              shape: _formFuerKasus(ctx.kasus),
              fuellung: fuellung,
              color: GrammatikonSpec.beideGenera,
            );
          }
          final genus = ctx.numerus == 'plural'
              ? 'plural'
              : _genusMap[details['genus'] as String?];
          return GrammatikonDescriptor(
            shape: _formFuerKasus(ctx.kasus),
            fuellung: fuellung,
            color: GrammatikonSpec.genusFarbe(genus) ?? GrammatikonSpec.verb,
          );
        }

      case 'artikel':
        {
          // Genus aus dem Kontext, sonst aus dem Artikel selbst (der ⇒
          // maskulin). Ohne Genus nur der Umriss — nie eine geratene Farbe.
          final farbe = GrammatikonSpec.genusFarbe(ctx.numerus == 'plural'
                  ? 'plural'
                  : ctx.genus) ??
              artikelFarbe(card['wort'] as String? ?? '');
          final voll = details['typ'] == 'bestimmt' && farbe != null;
          return GrammatikonDescriptor(
            shape: _formFuerKasus(ctx.kasus),
            fuellung: voll ? 'voll_rand' : 'hohl',
            color: voll ? farbe : kontur,
            groesse: 'klein',
          );
        }

      case 'pronomen':
        {
          // Form in der Form. Genus aus dem Kontext, sonst aus dem Wort
          // selbst (er, dieser); ohne bekanntes Genus leer (wie «ich»).
          final wort = (card['wort'] as String? ?? '').trim();
          final inEndung = pronomenEndungGenus[wort];
          final farbe = GrammatikonSpec.genusFarbe(
              ctx.genus ?? inEndung ?? pronomenGenus[wort]);
          return GrammatikonDescriptor(
            shape: _formFuerKasus(ctx.kasus),
            fuellung: farbe == null
                ? 'doppel_hohl'
                : inEndung != null
                    ? 'doppel_innen'
                    : 'doppel_voll',
            color: farbe ?? kontur,
          );
        }

      case 'adjektiv':
        {
          // Grundform leer; dekliniert trägt nur die Endung die Genusfarbe.
          final farbe = ctx.attributiv
              ? GrammatikonSpec.genusFarbe(
                  ctx.numerus == 'plural' ? 'plural' : ctx.genus)
              : null;
          return GrammatikonDescriptor(
            shape: farbe == null ? 'quadrat' : _formFuerKasus(ctx.kasus),
            // Partizip als Adjektiv (interessiert, spannend — Lukas
            // 2026-12-28): dieselben Linien wie überall beim Partizip.
            fuellung: switch (card['wortbildung']) {
              'partizip1' => farbe == null
                  ? 'streifen_vertikal'
                  : 'streifen_vertikal_endung',
              'partizip2' => farbe == null
                  ? 'streifen_diagonal'
                  : 'streifen_diagonal_endung',
              _ => farbe == null ? 'hohl' : 'endung',
            },
            color: farbe ?? kontur,
            groesse: 'mittel',
          );
        }

      case 'verb':
        {
          final (shape, fuellung, innen) =
              verbForm(details, wort: card['wort'] as String?);
          return GrammatikonDescriptor(
            shape: shape,
            // Formen des Verbs (Partizip, Zeitform) stehen auf dem vollen Verb.
            fuellung: switch (ctx.form) {
              'partizip1' => 'streifen_vertikal',
              'partizip2' => 'streifen_diagonal',
              null => fuellung,
              _ => 'voll',
            },
            color: GrammatikonSpec.verb,
            marker: switch (ctx.form) {
              'imperativ' => 'ausrufezeichen',
              'praesens' ||
              'praeteritum' ||
              'konjunktiv1' ||
              'konjunktiv2' =>
                ctx.form,
              _ => null,
            },
            innen: ctx.form == null ? innen : null,
          );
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
          // «weder … noch»: zwei Teile, zwei Mulden — egal welcher Untertyp.
          final zweiteilig = (card['wort'] as String? ?? '').contains(' … ');
          final shape = switch (untertyp) {
            _ when zweiteilig => 'linie_doppel',
            'konjunktionaladverb' => 'kreis_mit_linie',
            'subordinierend' => 'linie_ende',
            _ => 'linie_mitte',
          };
          return GrammatikonDescriptor(shape: shape, fuellung: 'hohl', color: kontur);
        }

      case 'adverb':
        return GrammatikonDescriptor(
          shape: konjunktionaladverbKarten.contains(card['id'])
              ? 'kreis_mit_linie'
              : 'kreis',
          fuellung: 'hohl',
          color: kontur,
        );

      case 'numerale':
        return GrammatikonDescriptor(shape: 'quadrat', fuellung: 'wuerfel', color: kontur);

      case 'partikel':
        return GrammatikonDescriptor(shape: 'stern', fuellung: 'hohl', color: kontur);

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
