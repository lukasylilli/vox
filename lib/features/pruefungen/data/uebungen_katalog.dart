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
//          Thema = Buch-Deck (Auswendiglernen) der Karte, z. B. konnektoren.
//
//          Stufe 2 «alte Übungen ordnen» (2026-12-17): auch die Übungen der
//          Grammatik-Lektionen gehören in DIESE Sammlung (Lukas: «هیچ تمرین
//          جداگانه‌ای در هیچ جای اپ»). Eine Grammatik-Übung hat keine Karte:
//          [UebungEintrag.grammatik] = ihr Schlüssel «<lektion>/<id>»
//          (GrammatikUebung.schluessel), Niveau = erstes Niveau der Lektion,
//          Lektion = 0 (die Lektionen zu 20 Wörtern gelten nur für Wörter),
//          Filter «Grammatik» = Lektion (slug), Übungsart = `g_<art>`.
//          In jedem Niveau stehen erst die Wort-Übungen, dann die
//          Grammatik-Übungen (Lektionsreihenfolge der Grammatik).
//          Grammatik-Übungen sind (noch) NICHT im Leitner — Frage an Lukas
//          (PLAN.md), deshalb kommen sie nicht in [rang].
//
// ⚠️ Reines Dart (kein Flutter) — test/uebungen_katalog_test.dart.
import '../../leitner/data/standard_decks.dart';
import '../../leitner/data/uebung_fragen.dart';

/// Eine Übung der Sammlung.
typedef UebungEintrag = ({
  /// Karte der Wort-Übung ('' bei Grammatik-Übungen).
  String wortId,

  /// Übungsart: eine aus [uebungenNeu] oder `g_<UebungsArt>` (Grammatik).
  String uebung,

  /// a1 … c2
  String niveau,

  /// ab 1, innerhalb des Niveaus; 0 = Grammatik-Übung (keine Wort-Lektion)
  int lektion,

  /// Grammatik-Übung: «<lektion-slug>/<id>» (GrammatikUebung.schluessel),
  /// sonst ''.
  String grammatik,
});

/// Eine Grammatik-Übung als Eingabe für [uebungenKatalogBerechnen] — in der
/// Reihenfolge der Grammatik-Lektionen.
typedef GrammatikUebungEingabe = ({
  /// GrammatikUebung.schluessel («<slug>/<id>»)
  String schluessel,

  /// Lektion (slug)
  String lektion,

  /// UebungsArt.name
  String art,

  /// a1 … c2 (erstes Niveau der Lektion)
  String niveau,
});

/// Präfix der Übungsart einer Grammatik-Übung (`g_multipleChoice` …).
const grammatikUebungPraefix = 'g_';

extension UebungEintragX on UebungEintrag {
  bool get istGrammatik => grammatik.isNotEmpty;

  /// Grammatik-Lektion (slug) — '' bei Wort-Übungen.
  String get grammatikLektion {
    final i = grammatik.indexOf('/');
    return i < 0 ? grammatik : grammatik.substring(0, i);
  }
}

/// Die Filterbereiche von Prüfungen::Übungen — in dieser Reihenfolge.
/// [grammatik] = Grammatik-Lektion (Stufe 2, 2026-12-17).
enum UebungenBereich { niveau, lektion, thema, grammatik, art }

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

  /// Grammatik-Lektionen mit mindestens einer Übung (Reihenfolge der
  /// Sammlung = Reihenfolge der Grammatik).
  List<String> get grammatikLektionen => [
        ...{
          for (final e in eintraege)
            if (e.istGrammatik) e.grammatikLektion,
        },
      ];

  /// Übungsarten, die vorkommen: erst die Wort-Übungen (Reihenfolge von
  /// [uebungenNeu]), dann die Grammatik-Arten (erste Vorkommen).
  List<String> get arten {
    final da = {for (final e in eintraege) e.uebung};
    return [
      for (final u in uebungenNeu)
        if (da.contains(u)) u,
      ...{
        for (final e in eintraege)
          if (e.istGrammatik) e.uebung,
      },
    ];
  }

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
/// dem Wortindex ([byId]), den Büchern ([buecher]; ids MIT Präfix `std:`
/// entfernt: `konnektoren`) und den Grammatik-Übungen ([grammatik], in der
/// Reihenfolge der Grammatik).
UebungenKatalog uebungenKatalogBerechnen({
  required StandardDecks std,
  required Map<String, Map<String, dynamic>> byId,
  Iterable<StandardBuch> buecher = const [],
  Iterable<GrammatikUebungEingabe> grammatik = const [],
}) {
  final woerter = <UebungEintrag>[];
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
          woerter.add((
            wortId: w,
            uebung: u,
            niveau: l.niveau,
            lektion: l.nummer,
            grammatik: '',
          ));
        }
      }
    }
  }
  // Je Niveau: erst die Wort-Übungen, dann die Grammatik-Übungen.
  final grammatikJeNiveau = <String, List<UebungEintrag>>{};
  final gesehen = <String>{};
  for (final g in grammatik) {
    if (!niveauOrdnung.containsKey(g.niveau) || !gesehen.add(g.schluessel)) {
      continue;
    }
    (grammatikJeNiveau[g.niveau] ??= []).add((
      wortId: '',
      uebung: '$grammatikUebungPraefix${g.art}',
      niveau: g.niveau,
      lektion: 0,
      grammatik: g.schluessel,
    ));
  }
  final eintraege = <UebungEintrag>[];
  for (final n in niveauOrdnung.keys) {
    eintraege
      ..addAll(woerter.where((e) => e.niveau == n))
      ..addAll(grammatikJeNiveau[n] ?? const []);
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
    this.grammatik = const {},
    this.arten = const {},
  });

  final Set<String> niveaus;

  /// Lektionsnummern als Text ('1', '2', …).
  final Set<String> lektionen;
  final Set<String> themen;

  /// Grammatik-Lektionen (slug).
  final Set<String> grammatik;
  final Set<String> arten;

  static const leer = UebungenFilter();

  Set<String> werte(UebungenBereich b) => switch (b) {
        UebungenBereich.niveau => niveaus,
        UebungenBereich.lektion => lektionen,
        UebungenBereich.thema => themen,
        UebungenBereich.grammatik => grammatik,
        UebungenBereich.art => arten,
      };

  bool get istLeer =>
      niveaus.isEmpty &&
      lektionen.isEmpty &&
      themen.isEmpty &&
      grammatik.isEmpty &&
      arten.isEmpty;

  int get anzahlAktiv =>
      niveaus.length +
      lektionen.length +
      themen.length +
      grammatik.length +
      arten.length;

  UebungenFilter mit(UebungenBereich b, Set<String> w) => UebungenFilter(
        niveaus: b == UebungenBereich.niveau ? w : niveaus,
        lektionen: b == UebungenBereich.lektion ? w : lektionen,
        themen: b == UebungenBereich.thema ? w : themen,
        grammatik: b == UebungenBereich.grammatik ? w : grammatik,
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
    if (ohne != UebungenBereich.grammatik &&
        grammatik.isNotEmpty &&
        !grammatik.contains(e.grammatikLektion)) {
      return false;
    }
    return true;
  }
}

/// Wert eines Eintrags in einem Bereich (Thema: alle Themen des Worts).
Iterable<String> uebungWerte(
        UebungEintrag e, UebungenKatalog k, UebungenBereich b) =>
    switch (b) {
      UebungenBereich.niveau => [e.niveau],
      UebungenBereich.lektion => [if (e.lektion > 0) '${e.lektion}'],
      UebungenBereich.thema => k.themenJeWort[e.wortId] ?? const <String>{},
      UebungenBereich.grammatik => [if (e.istGrammatik) e.grammatikLektion],
      UebungenBereich.art => [e.uebung],
    };

/// Die gefilterten Übungen, in fester Reihenfolge. [suche] (klein) prüft den
/// Text der Zeile ([textVon]: Wort der Karte bzw. Titel der
/// Grammatik-Lektion).
List<UebungEintrag> uebungenFiltern(
  UebungenKatalog k,
  UebungenFilter f, {
  String suche = '',
  String Function(UebungEintrag e)? textVon,
}) =>
    [
      for (final e in k.eintraege)
        if (f.passt(e, k) &&
            (suche.isEmpty ||
                (textVon?.call(e) ?? '').toLowerCase().contains(suche)))
          e,
    ];

/// Zahl je Knopf: wie viele Übungen dieser Wert mit den übrigen Filtern
/// (und der Suche) zeigen würde.
Map<String, int> uebungenAnzahlJeWert(
  UebungenKatalog k,
  UebungenFilter f,
  UebungenBereich b, {
  String suche = '',
  String Function(UebungEintrag e)? textVon,
}) {
  final z = <String, int>{};
  for (final e in k.eintraege) {
    if (!f.passt(e, k, ohne: b)) continue;
    if (suche.isNotEmpty &&
        !(textVon?.call(e) ?? '').toLowerCase().contains(suche)) {
      continue;
    }
    for (final w in uebungWerte(e, k, b)) {
      z[w] = (z[w] ?? 0) + 1;
    }
  }
  return z;
}
