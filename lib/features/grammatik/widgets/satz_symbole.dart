// FILE: lib/features/grammatik/widgets/satz_symbole.dart
// PURPOSE: Wortsymbole unter einem deutschen Satz — in der Erklärung, am
//          Beispiel und nach der Antwort einer Übung (Lukas 2026-12-28,
//          docs/zukunft/SYMBOLE.md Punkt 6). Gezeichnet wird nur mit dem
//          Grammatikon; Antippen öffnet die Anleitung bei diesem Symbol.
//
// Daten (`symbole` in assets/data/grammatik/*.json): Liste aus «Wort=Code».
// «Wort» steht so im Satz; « … » = zwei Teile (rufe … an). Code, mehrere mit
// «+» verbunden:
//   · Katalog-id (grammatikon_katalog.dart): weil=konnektor_unterordnend;
//     mit Genus: zum Bahnhof=praep_artikel_dativ:m+mDn
//   · Verb  v.<Umriss>[.<Zusatz>]: k glatt · w wellig · h halb, dahinter
//     l Hilfsverb · o Modalverb; Zusatz t trennbar · u untrennbar ·
//     pr pt k1 k2 im p1 p2 (Zeitform, Partizip): ging=v.w.pt
//   · Nomengruppe <Genus><Kasus><Teile>: Genus m f n p (Plural) oder -
//     (zeigt keins); Kasus N A D G; je Teil ein Symbol:
//       a der/die/das · u ein, mein, kein · q dieser, meiner (Endung)
//       e Adjektiv mit Endung · E im Komparativ · S im Superlativ
//       x Partizip I · y Partizip II als Adjektiv mit Endung
//       n Nomen · v Verb als Nomen · s Adjektiv als Nomen
//       i Partizip I · j Partizip II als Nomen
//       p Pronomen mit Genus (ihn) · o ohne Genus (mich)
//     den neuen Tisch=mAaen
// Fehlt etwas oder ist es unsicher, steht dort nichts — nie raten.
// Wächter: test/grammatik_symbole_test.dart.
import 'package:flutter/material.dart';

import '../../../core/constants/app_sizes.dart';
import '../../../core/grammatikon/grammatikon_katalog.dart';
import '../../../core/grammatikon/grammatikon_resolver.dart';
import '../../../core/grammatikon/grammatikon_spec.dart';
import '../../../core/widgets/deutsch_text.dart';
import '../../vokabular/widgets/wort_symbol_knopf.dart';

const _genus = {
  'm': GrammatikonSpec.maskulin,
  'f': GrammatikonSpec.feminin,
  'n': GrammatikonSpec.neutral,
  'p': GrammatikonSpec.plural,
};
const _kasus = {
  'N': 'quadrat',
  'A': 'raute',
  'D': 'dreieck_links',
  'G': 'ellipse',
};

/// Teil → (Füllung, Größe, Rahmen, mit Genusfarbe).
const _teile = {
  'a': ('voll_rand', 'klein', 'normal', true),
  'u': ('hohl', 'klein', 'normal', false),
  'q': ('doppel_innen', 'gross', 'normal', true),
  'e': ('endung', 'mittel', 'normal', true),
  'E': ('endung', 'mittel', 'dick', true),
  'S': ('endung', 'mittel', 'sehr_dick', true),
  'x': ('streifen_vertikal_endung', 'mittel', 'normal', true),
  'y': ('streifen_diagonal_endung', 'mittel', 'normal', true),
  'n': ('voll', 'gross', 'normal', true),
  'v': ('verb_innen', 'gross', 'normal', true),
  's': ('halb_unten', 'gross', 'normal', true),
  'i': ('streifen_vertikal', 'gross', 'normal', true),
  'j': ('streifen_diagonal', 'gross', 'normal', true),
  'p': ('doppel_voll', 'gross', 'normal', true),
  'o': ('doppel_hohl', 'gross', 'normal', false),
};
const _umriss = {'k': 'kreis', 'w': 'blob_wellig', 'h': 'blob_halb'};
const _marker = {
  'pr': 'praesens',
  'pt': 'praeteritum',
  'k1': 'konjunktiv1',
  'k2': 'konjunktiv2',
  'im': 'ausrufezeichen',
};

/// «Wort=Code» → (Wort, Symbole); null bei unbekanntem Code.
(String, List<GrammatikonDescriptor>)? satzSymbol(String eintrag) {
  final i = eintrag.lastIndexOf('=');
  if (i < 1) return null;
  final symbole = <GrammatikonDescriptor>[];
  for (final code in eintrag.substring(i + 1).split('+')) {
    final s = _einCode(code);
    if (s == null) return null;
    symbole.addAll(s);
  }
  return (eintrag.substring(0, i), symbole);
}

List<GrammatikonDescriptor>? _einCode(String code) {
  if (code.startsWith('v.')) return _verb(code.split('.').sublist(1));
  final gruppe = RegExp(r'^([mfnp-])([NADG])([a-zES]+)$').firstMatch(code);
  if (gruppe != null) {
    final farbe = _genus[gruppe[1]];
    final teile = [for (final t in gruppe[3]!.split('')) _teile[t]];
    if (teile.contains(null)) return null;
    // Ohne Genus gibt es nur leere Symbole — nie eine geratene Farbe.
    if (farbe == null && teile.any((t) => t!.$4)) return null;
    return [
      for (final (fuellung, groesse, rahmen, farbig) in teile.nonNulls)
        GrammatikonDescriptor(
          shape: _kasus[gruppe[2]]!,
          fuellung: fuellung,
          color: farbig ? farbe! : GrammatikonSpec.kontur,
          groesse: groesse,
          rahmen: rahmen,
        ),
    ];
  }
  final [id, ...genus] = code.split(':');
  for (final g in grammatikonKatalog) {
    for (final e in g.eintraege) {
      if (e.id != id) continue;
      if (genus.isEmpty) return [e.symbol];
      final farbe = _genus[genus.single];
      if (farbe == null) return null;
      return [
        GrammatikonDescriptor(
          shape: e.symbol.shape,
          fuellung: e.symbol.fuellung,
          color: farbe,
          innen: e.symbol.innen,
          groesse: e.symbol.groesse,
        ),
      ];
    }
  }
  return null;
}

List<GrammatikonDescriptor>? _verb(List<String> teile) {
  final umriss = _umriss[teile.first[0]];
  final art = teile.first.substring(1);
  final zusatz = teile.length > 1 ? teile[1] : null;
  if (umriss == null || teile.length > 2 || !const ['', 'l', 'o'].contains(art)) {
    return null;
  }
  const praefix = {'t': 'praefix_aussen', 'u': 'praefix_innen'};
  const partizip = {'p1': 'streifen_vertikal', 'p2': 'streifen_diagonal'};
  if (zusatz != null &&
      !praefix.containsKey(zusatz) &&
      !partizip.containsKey(zusatz) &&
      !_marker.containsKey(zusatz)) {
    return null;
  }
  return [
    GrammatikonDescriptor(
      shape: umriss,
      fuellung: partizip[zusatz] ??
          switch (art) { 'l' => 'leer', 'o' => 'loch', _ => 'voll' },
      color: GrammatikonSpec.verb,
      marker: _marker[zusatz],
      innen: praefix[zusatz],
    ),
  ];
}

class SatzSymbole extends StatelessWidget {
  const SatzSymbole(this.eintraege, {super.key});
  final List<String> eintraege;

  @override
  Widget build(BuildContext context) {
    final teile = [for (final e in eintraege) satzSymbol(e)].nonNulls.toList();
    if (teile.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 6, bottom: 2),
      // Deutsch: die Reihe beginnt links, wie der Satz darüber.
      child: SizedBox(
        width: double.infinity,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Wrap(
            spacing: AppSizes.md,
            runSpacing: 6,
            children: [
              for (final (wort, symbole) in teile)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final s in symbole)
                      Padding(
                        padding: const EdgeInsets.only(right: 3),
                        child: WortSymbolKnopf(s, size: 26),
                      ),
                    Flexible(
                      child: DeutschText(wort,
                          ganzeZeile: false, style: theme.textTheme.bodySmall),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
