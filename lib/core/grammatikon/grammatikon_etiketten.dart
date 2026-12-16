// FILE: lib/core/grammatikon/grammatikon_etiketten.dart
// PURPOSE: Formen für die Etiketten der Grammatikseiten (Verbtyp, Hilfsverb,
//          Kasus, Präpositionsgruppe, Konnektor-Typ) — Entscheidung Lukas
//          2026-12-16. Eine Quelle: Seiten fragen hier nach der Form und malen
//          sie mit GrammatikonFormSymbol. Verbtyp-Formen sind dieselben wie
//          auf den Wortsymbolen (GrammatikonResolver.verbForm); Kasus-Etiketten
//          sind neutral (VoxColors.etikett), nie in einer Artikelfarbe.
//          Unbekannter Schlüssel ⇒ null ⇒ kein Symbol (Regel 3: lieber keins
//          als ein falsches), z. B. Hilfsverb «haben_oder_sein».
import 'package:flutter/material.dart';

import '../constants/vox_colors.dart';
import 'grammatikon_painter.dart';
import 'grammatikon_resolver.dart';
import 'grammatikon_spec.dart';

class GrammatikonEtiketten {
  const GrammatikonEtiketten._();

  static GrammatikonDescriptor _verb(String shape, [String? innen]) =>
      GrammatikonDescriptor(
          shape: shape, fuellung: 'voll', color: GrammatikonSpec.verb, innen: innen);

  static GrammatikonDescriptor _schwarz(String shape, {String? innen}) =>
      GrammatikonDescriptor(
          shape: shape, fuellung: 'hohl', color: GrammatikonSpec.kontur, innen: innen);

  static GrammatikonDescriptor _kasus(String shape) => GrammatikonDescriptor(
      shape: shape, fuellung: 'voll', color: VoxColors.etikett);

  /// Verbtyp: 'regelmaessig' | 'stark' | 'gemischt' | 'irregular' |
  /// 'modal' | 'trennbar' | 'untrennbar' | 'wechselpraefix'.
  static GrammatikonDescriptor? verbTyp(String typ) => switch (typ) {
        'regelmaessig' || 'schwach' => _verb('kreis'),
        'stark' => _verb('blob_wellig'),
        'gemischt' => _verb('blob_halb'),
        'irregular' || 'unregelmaessig' => _verb('blob_irregulaer'),
        'modal' => _schwarz('blob_zahnrad'),
        'trennbar' => _verb('doppel_kreis'),
        'untrennbar' => _verb('kreis', 'ring_rand'),
        'wechselpraefix' => _verb('wechsel_kreis'),
        _ => null,
      };

  /// Perfekt-Hilfsverb: 'sein' | 'haben'.
  static GrammatikonDescriptor? hilfsverb(String aux) => switch (aux) {
        'sein' => _verb('hilfsverb_sein'),
        'haben' => _verb('hilfsverb_haben'),
        _ => null,
      };

  /// Kasus-Etikett: 'dativ' | 'akkusativ' | 'dativ_akkusativ'.
  static GrammatikonDescriptor? kasus(String k) => switch (k) {
        'dativ' => _kasus('dreieck_links'),
        'akkusativ' => _kasus('raute'),
        'dativ_akkusativ' => _kasus('dativ_akkusativ'),
        _ => null,
      };

  /// Präpositionsgruppe (Verb + Präposition): 'always_akkusativ' |
  /// 'always_dativ' | 'two_way' — die Präpositions-Kapsel des Grammatikons.
  static GrammatikonDescriptor? praepGruppe(String id) => switch (id) {
        'always_akkusativ' => _schwarz('kapsel', innen: 'raute'),
        'always_dativ' => _schwarz('kapsel', innen: 'dreieck_links'),
        'two_way' => _schwarz('kapsel', innen: 'beide'),
        _ => null,
      };

  /// Konnektor-Typ (ConnectorType.name).
  static GrammatikonDescriptor? konnektor(String typ) => switch (typ) {
        'nullposition' => _schwarz('kurve_u'),
        'nebensatz' => _schwarz('kurve_welle'),
        'adverbial' => _schwarz('kreis_mit_linie'),
        'doppelkonnektor' => _schwarz('kurve_u_doppel'),
        'praeposition' => _schwarz('kapsel', innen: 'leer'),
        'relativsatz' => _schwarz('kurve_welle_punkt'),
        _ => null,
      };
}

/// Symbol + Abstand vor einem Etikett-Text; nichts, wenn es keine Form gibt.
class EtikettSymbol extends StatelessWidget {
  const EtikettSymbol(this.descriptor, {super.key, this.size = 18, this.abstand = 6});

  final GrammatikonDescriptor? descriptor;
  final double size;
  final double abstand;

  @override
  Widget build(BuildContext context) {
    final d = descriptor;
    if (d == null) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsetsDirectional.only(end: abstand),
      child: GrammatikonFormSymbol(d, size: size),
    );
  }
}
