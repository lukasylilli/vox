// FILE: lib/features/pruefungen/data/deck_uebungen.dart
// PHASE: Übungen Stufe 2 «alte Übungen ordnen» (Lukas 2026-12-17)
// PURPOSE: Die früheren Quiz der Decks NVV und Redemittel als FESTE Übungen
//          der einen Sammlung (Lukas: «همه Quiz ها وارد مجموعه تمرین بشن»).
//          Die alten Quiz-Seiten würfelten bei jedem Öffnen neue Fragen;
//          jetzt hat jede Übung eine feste Form (Lukas: «هر تمرین مثل کارت
//          لایتنر، همیشه ثابت») und jeder Eintrag bekommt JEDE Art, die das
//          alte Quiz hatte und die für ihn genau eine richtige Antwort hat:
//          · NVV (altes Quiz: Ausdruck → Bedeutung): bedeutung.
//          · Redemittel (altes Quiz: vier Arten): bedeutung (Redemittel →
//            Bedeutung) · satzWahl (Bedeutung → Redemittel) · fillBlank
//            (Lücke im Beispielsatz, die Bedeutung als Hilfe, Ablenker aus den
//            Daten) · wordOrder (Beispielsatz legen, nur einfache Sätze).
//          Ablenker kommen aus demselben Deck und müssen sich in DE, FA und EN
//          unterscheiden — sonst gibt es diese Art für den Eintrag nicht.
//          Schlüssel: «<deck>/bsp-<id>-<art>» bzw. «<deck>/luecke-<id>».
import 'dart:math';

import '../../grammatik/models/beispiel_uebungen.dart';
import '../../grammatik/models/grammatik_lektion.dart' show GrammatikExample;
import '../../grammatik/models/grammatik_uebung.dart';
import 'feste_uebungen.dart';

/// Ein Eintrag eines Decks, so wie die Übungen ihn brauchen.
typedef DeckEintrag = ({
  int id,
  String de,
  String fa,
  String en,
  String niveau,
  String beispielDe,
  String beispielFa,
  String beispielEn,

  /// Teil des Beispielsatzes, der zur Lücke wird ('' ⇒ keine Lücke).
  String luecke,

  /// Falsche Wahlmöglichkeiten für die Lücke (aus den Daten).
  List<String> lueckeAblenker,
});

/// Arten des alten NVV-Quiz.
const nvvUebungsArten = [UebungsArt.bedeutung];

/// Arten des alten Redemittel-Quiz.
const redemittelUebungsArten = [
  UebungsArt.bedeutung,
  UebungsArt.satzWahl,
  UebungsArt.fillBlank,
  UebungsArt.wordOrder,
];

/// Die festen Übungen eines Decks, in der Reihenfolge der Einträge.
List<({GrammatikUebung uebung, FesteUebungEingabe eingabe})> deckUebungen(
  String gruppe,
  List<DeckEintrag> eintraege,
  List<UebungsArt> arten,
) {
  final out = <({GrammatikUebung uebung, FesteUebungEingabe eingabe})>[];
  final alle = [
    for (final e in eintraege)
      GrammatikExample(german: e.de, meaningFa: e.fa, meaningEn: e.en),
  ];
  for (var i = 0; i < eintraege.length; i++) {
    final e = eintraege[i];
    final niveau = festesNiveau(e.niveau);
    if (niveau.isEmpty) continue;
    final b = alle[i];
    final zufall = Random(festerSamen('$gruppe/${e.id}'));
    final ablenker = _ablenker(alle, i, 3, Random(festerSamen('$gruppe/${e.id}/a')));
    void dazu(GrammatikUebung u) => out.add((
          uebung: u,
          eingabe: (
            schluessel: u.schluessel,
            gruppe: gruppe,
            unter: '',
            unterName: '',
            art: u.art.name,
            niveau: niveau,
            einheit: '${e.id}',
            nummer: 0,
            platz: 0,
            ordner: '',
            ordnerName: '',
            decks: const [],
          ),
        ));
    for (final art in arten) {
      switch (art) {
        case UebungsArt.bedeutung:
        case UebungsArt.satzWahl:
          if (ablenker.length >= 3 && BeispielUebungen.vollstaendig(b)) {
            dazu(BeispielUebungen.baue(
                gruppe, e.id - 1, b, art, ablenker, zufall));
          }
        case UebungsArt.fillBlank:
          if (_luecke(gruppe, e) case final u?) dazu(u);
        case UebungsArt.wordOrder:
          final satz = GrammatikExample(
              german: e.beispielDe,
              meaningFa: e.beispielFa,
              meaningEn: e.beispielEn);
          if (BeispielUebungen.vollstaendig(satz) &&
              BeispielUebungen.istEinfach(satz.german)) {
            dazu(BeispielUebungen.baue(
                gruppe, e.id - 1, satz, art, const [], zufall));
          }
        default:
          break;
      }
    }
  }
  return out;
}

/// Bis zu [n] Ablenker für Eintrag [i]: aus demselben Deck, untereinander und
/// vom Eintrag unterscheidbar — in fester (zufälliger) Reihenfolge.
List<GrammatikExample> _ablenker(
    List<GrammatikExample> alle, int i, int n, Random zufall) {
  final b = alle[i];
  final kandidaten = [for (var k = 0; k < alle.length; k++) if (k != i) k]
    ..shuffle(zufall);
  final out = <GrammatikExample>[];
  for (final k in kandidaten) {
    final c = alle[k];
    if (!BeispielUebungen.unterscheidbar(b, c)) continue;
    if (!out.every((o) => BeispielUebungen.unterscheidbar(o, c))) continue;
    out.add(c);
    if (out.length >= n) break;
  }
  return out;
}

/// Lücke im Beispielsatz: [DeckEintrag.luecke] kommt genau einmal vor; die
/// Bedeutung des Redemittels steht als Hilfe dabei (sie macht die eine
/// Antwort eindeutig).
GrammatikUebung? _luecke(String gruppe, DeckEintrag e) {
  final l = e.luecke.trim();
  final satz = e.beispielDe;
  if (l.isEmpty || satz.isEmpty || e.fa.trim().isEmpty || e.en.trim().isEmpty) {
    return null;
  }
  final i = satz.indexOf(l);
  if (i < 0 || satz.indexOf(l, i + 1) >= 0) return null;
  final falsch = <String>[];
  for (final a in e.lueckeAblenker) {
    final t = a.trim();
    if (t.isEmpty || t == l || falsch.contains(t)) continue;
    falsch.add(t);
    if (falsch.length >= 3) break;
  }
  if (falsch.isEmpty) return null;
  return GrammatikUebung(
    id: 'luecke-${e.id}',
    lektionSlug: gruppe,
    art: UebungsArt.fillBlank,
    aufgabeDe: 'Ergänze die Lücke.',
    aufgabeFa: 'جای خالی را کامل کنید — «${e.fa.trim()}»',
    aufgabeEn: 'Fill in the gap — “${e.en.trim()}”',
    erklaerungDe: '',
    erklaerungFa: '',
    erklaerungEn: '',
    satz: '${satz.substring(0, i)}___${satz.substring(i + l.length)}',
    // Lösung vorn — UebungKarte mischt fillBlank mit festem Samen.
    optionen: [l, ...falsch],
    loesung: l,
    beispielDe: satz,
    beispielFa: e.beispielFa,
    beispielEn: e.beispielEn,
  );
}
