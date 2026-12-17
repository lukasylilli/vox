// FILE: lib/features/pruefungen/data/uebungen_katalog.dart
// PHASE: Übungen — eine Sammlung, vier Orte (Lukas 2026-12-17,
//        docs/zukunft/UEBUNGEN.md «🗂️ قوانین Lukas (2026-12-17)»)
// PURPOSE: DIE Liste aller Übungen der App — EINE Stelle für
//          · Prüfungen::Übungen (Liste + Filter Niveau / Lektion / Thema /
//            Übungsart), der Hauptort;
//          · Auswendiglernen und Grammatik (nur Links dorthin, mit Thema);
//          · den Leitner (Decks «Übungen › Niveau › Lektion» und die
//            Reihenfolge der Übungen in einer Sitzung — [UebungenKatalog.rang]).
//          Eine Übung = (Karte, Übungsart). Niveau = Niveau der Karte
//          (Lukas: «سطح تمرین از سطح همون کلمه میاد»); Lektion = dieselbe
//          Lektion zu 20 Wörtern wie im Leitner-Deck «Übungen › Niveau»
//          (standard_decks.dart) — der Katalog liest sie DORT ab, damit die
//          Einteilung an beiden Orten nie auseinanderläuft.
//          Thema = Buch-Deck (Auswendiglernen) der Karte, z. B. konnektoren;
//          später auch Grammatik-Themen (Nebensatz …), sobald ihre Übungen in
//          diese Sammlung kommen (Plan, Schritt «alte Übungen ordnen»).
//
// ⚠️ Reines Dart (kein Flutter) — test/uebungen_katalog_test.dart.
import '../../leitner/data/standard_decks.dart';
import '../../leitner/data/uebung_fragen.dart';

/// Eine Übung der Sammlung.
typedef UebungEintrag = ({
  String wortId,
  String uebung,

  /// a1 … c2
  String niveau,

  /// ab 1, innerhalb des Niveaus
  int lektion,
});

/// Die Filterbereiche von Prüfungen::Übungen — in dieser Reihenfolge.
enum UebungenBereich { niveau, lektion, thema, art }

final _lektionId = RegExp(
    '^$standardDeckPraefix$standardUebungenSchluessel:([a-c][12]):l(\\d+)\$');

/// Die Sammlung in fester Reihenfolge: Niveau (A1 … C2), Lektion, Wort in der
/// Lektion, Übungsart (Reihenfolge von [uebungenNeu]).
class UebungenKatalog {
  UebungenKatalog._(this.eintraege, this.themenJeWort, this._rangJeWort);

  static final leer = UebungenKatalog._(const [], const {}, const {});

  final List<UebungEintrag> eintraege;

  /// Wort → Themen (Buch-Deck-ids ohne Präfix, z. B. `konnektoren`).
  final Map<String, Set<String>> themenJeWort;

  final Map<String, int> _rangJeWort;

  /// Platz eines Worts in der festen Reihenfolge (A1 Lektion 1 zuerst);
  /// Wörter außerhalb der Sammlung ganz hinten. Für den Leitner: Übungen
  /// kommen immer der Reihe nach nach Niveau und Lektion (Lukas 2026-12-17).
  int rang(String wortId) => _rangJeWort[wortId] ?? 1 << 30;

  /// Alle Themen, die mindestens eine Übung haben (Reihenfolge der Bücher).
  List<String> themen(List<String> buchReihenfolge) {
    final da = {for (final s in themenJeWort.values) ...s};
    return [for (final b in buchReihenfolge) if (da.contains(b)) b];
  }

  /// Höchste Lektionsnummer (in den gewählten Niveaus; leer = alle).
  int lektionenMax([Set<String> niveaus = const {}]) {
    var m = 0;
    for (final e in eintraege) {
      if (niveaus.isNotEmpty && !niveaus.contains(e.niveau)) continue;
      if (e.lektion > m) m = e.lektion;
    }
    return m;
  }
}

/// Rechnet die Sammlung aus den Standard-Decks ([std], Gruppe «Übungen»),
/// dem Wortindex ([byId]) und den Büchern ([buecher]; ids MIT Präfix `std:`
/// entfernt: `konnektoren`).
UebungenKatalog uebungenKatalogBerechnen({
  required StandardDecks std,
  required Map<String, Map<String, dynamic>> byId,
  Iterable<StandardBuch> buecher = const [],
}) {
  final eintraege = <UebungEintrag>[];
  final rang = <String, int>{};
  final niveauOrdnung = {
    for (final (i, n) in ['a1', 'a2', 'b1', 'b2', 'c1', 'c2'].indexed) n: i,
  };
  final lektionen = <({String niveau, int nummer, List<String> woerter})>[];
  for (final d in std.decks) {
    final m = _lektionId.firstMatch(d.id);
    if (m == null) continue;
    lektionen.add((
      niveau: m.group(1)!,
      nummer: int.parse(m.group(2)!),
      woerter: std.woerter[d.id] ?? const [],
    ));
  }
  lektionen.sort((a, b) {
    final n = niveauOrdnung[a.niveau]!.compareTo(niveauOrdnung[b.niveau]!);
    return n != 0 ? n : a.nummer.compareTo(b.nummer);
  });
  for (final l in lektionen) {
    for (final w in l.woerter) {
      final e = byId[w];
      if (e == null || rang.containsKey(w)) continue;
      rang[w] = rang.length;
      for (final u in uebungenNeu) {
        if (uebungPasst(u, e, byId)) {
          eintraege.add(
              (wortId: w, uebung: u, niveau: l.niveau, lektion: l.nummer));
        }
      }
    }
  }
  final themen = <String, Set<String>>{};
  for (final b in buecher) {
    for (final w in b.woerter) {
      if (rang.containsKey(w)) (themen[w] ??= {}).add(b.id);
    }
  }
  return UebungenKatalog._(eintraege, themen, rang);
}

/// Gewählte Filter von Prüfungen::Übungen. Innerhalb eines Bereichs ODER,
/// zwischen Bereichen UND (wie «Alle Wörter»).
class UebungenFilter {
  const UebungenFilter({
    this.niveaus = const {},
    this.lektionen = const {},
    this.themen = const {},
    this.arten = const {},
  });

  final Set<String> niveaus;

  /// Lektionsnummern als Text ('1', '2', …).
  final Set<String> lektionen;
  final Set<String> themen;
  final Set<String> arten;

  static const leer = UebungenFilter();

  Set<String> werte(UebungenBereich b) => switch (b) {
        UebungenBereich.niveau => niveaus,
        UebungenBereich.lektion => lektionen,
        UebungenBereich.thema => themen,
        UebungenBereich.art => arten,
      };

  bool get istLeer =>
      niveaus.isEmpty && lektionen.isEmpty && themen.isEmpty && arten.isEmpty;

  int get anzahlAktiv =>
      niveaus.length + lektionen.length + themen.length + arten.length;

  UebungenFilter mit(UebungenBereich b, Set<String> w) => UebungenFilter(
        niveaus: b == UebungenBereich.niveau ? w : niveaus,
        lektionen: b == UebungenBereich.lektion ? w : lektionen,
        themen: b == UebungenBereich.thema ? w : themen,
        arten: b == UebungenBereich.art ? w : arten,
      );

  UebungenFilter umschalten(UebungenBereich b, String wert) {
    final s = {...werte(b)};
    if (!s.remove(wert)) s.add(wert);
    return mit(b, s);
  }

  /// Passt [e]? [ohne] = diesen Bereich nicht prüfen (für die Zahl auf
  /// einem Knopf: «wie viele mit den ÜBRIGEN Filtern»).
  bool passt(UebungEintrag e, UebungenKatalog k, {UebungenBereich? ohne}) {
    if (ohne != UebungenBereich.niveau &&
        niveaus.isNotEmpty &&
        !niveaus.contains(e.niveau)) {
      return false;
    }
    if (ohne != UebungenBereich.lektion &&
        lektionen.isNotEmpty &&
        !lektionen.contains('${e.lektion}')) {
      return false;
    }
    if (ohne != UebungenBereich.art &&
        arten.isNotEmpty &&
        !arten.contains(e.uebung)) {
      return false;
    }
    if (ohne != UebungenBereich.thema && themen.isNotEmpty) {
      final t = k.themenJeWort[e.wortId] ?? const <String>{};
      if (!themen.any(t.contains)) return false;
    }
    return true;
  }
}

/// Wert eines Eintrags in einem Bereich (Thema: alle Themen des Worts).
Iterable<String> uebungWerte(
        UebungEintrag e, UebungenKatalog k, UebungenBereich b) =>
    switch (b) {
      UebungenBereich.niveau => [e.niveau],
      UebungenBereich.lektion => ['${e.lektion}'],
      UebungenBereich.thema => k.themenJeWort[e.wortId] ?? const <String>{},
      UebungenBereich.art => [e.uebung],
    };

/// Die gefilterten Übungen, in fester Reihenfolge. [suche] (klein) prüft das
/// Wort der Karte ([wortVon]).
List<UebungEintrag> uebungenFiltern(
  UebungenKatalog k,
  UebungenFilter f, {
  String suche = '',
  String Function(String wortId)? wortVon,
}) =>
    [
      for (final e in k.eintraege)
        if (f.passt(e, k) &&
            (suche.isEmpty ||
                (wortVon?.call(e.wortId) ?? '').toLowerCase().contains(suche)))
          e,
    ];

/// Zahl je Knopf: wie viele Übungen dieser Wert mit den übrigen Filtern
/// (und der Suche) zeigen würde.
Map<String, int> uebungenAnzahlJeWert(
  UebungenKatalog k,
  UebungenFilter f,
  UebungenBereich b, {
  String suche = '',
  String Function(String wortId)? wortVon,
}) {
  final z = <String, int>{};
  for (final e in k.eintraege) {
    if (!f.passt(e, k, ohne: b)) continue;
    if (suche.isNotEmpty &&
        !(wortVon?.call(e.wortId) ?? '').toLowerCase().contains(suche)) {
      continue;
    }
    for (final w in uebungWerte(e, k, b)) {
      z[w] = (z[w] ?? 0) + 1;
    }
  }
  return z;
}
