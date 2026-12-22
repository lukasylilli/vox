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
//          Stufe 2 «alte Übungen ordnen» (2026-12-17): auch die FESTEN
//          Übungen gehören in DIESE Sammlung (Lukas: «هیچ تمرین جداگانه‌ای در
//          هیچ جای اپ») — die Übungen der Grammatik-Lektionen und die früheren
//          Quiz der Decks NVV/Redemittel (feste_uebungen.dart). Eine feste
//          Übung hat keine Wortkarte: [UebungEintrag.fest] = ihr Schlüssel
//          «<quelle>/<id>», Lektion = 0 (die Lektionen zu 20 Wörtern gelten
//          nur für Wort-Übungen), Übungsart = `g_<art>`. Grammatik: Filter
//          «Grammatik» = Lektion (slug); Deck-Quiz: Filter «Thema» = Deck.
//          In jedem Niveau: erst die Wort-Übungen, dann Grammatik, dann die
//          Decks (Reihenfolge von festeGruppen). [rang] gilt für alles (die
//          Reihenfolge im Leitner).
//
// ⚠️ Reines Dart (kein Flutter) — test/uebungen_katalog_test.dart.
import '../../leitner/data/standard_decks.dart';
import '../../leitner/data/uebung_fragen.dart';
import '../../leitner/data/uebung_tabelle.dart';
import 'feste_uebungen.dart';

/// Eine Übung der Sammlung.
typedef UebungEintrag = ({
  /// Karte der Wort-Übung ('' bei Grammatik-Übungen).
  String wortId,

  /// Übungsart: eine aus [uebungenNeu] oder `g_<UebungsArt>` (feste Übung).
  String uebung,

  /// a1 … c2
  String niveau,

  /// ab 1, innerhalb des Niveaus; 0 = feste Übung (keine Wort-Lektion)
  int lektion,

  /// Feste Übung: «<quelle>/<id>» (GrammatikUebung.schluessel), sonst ''.
  String fest,

  /// Feste Übung: Gruppe aus [festeGruppen] (`grammatik`, Deck-id), sonst ''.
  String gruppe,

  /// Grammatik-Übung: Lektion (slug), sonst ''.
  String unter,
});

/// Präfix der Übungsart einer festen Übung (`g_multipleChoice` …).
const grammatikUebungPraefix = 'g_';

extension UebungEintragX on UebungEintrag {
  bool get istFest => fest.isNotEmpty;
  bool get istGrammatik => gruppe == festeGruppeGrammatik;

  /// Grammatik-Lektion (slug) — '' sonst.
  String get grammatikLektion => istGrammatik ? unter : '';

  /// Schlüssel für Leitner und Reihenfolge: Karte bzw. feste Übung.
  String get schluessel => istFest ? fest : wortId;
}

/// Die Filterbereiche von Prüfungen::Übungen — in dieser Reihenfolge.
/// [grammatik] = Grammatik-Lektion (Stufe 2, 2026-12-17).
enum UebungenBereich { niveau, lektion, thema, grammatik, art }

final _lektionId = RegExp(
    '^$standardDeckPraefix$standardUebungenSchluessel:([a-c][12]):l(\\d+)\$');

/// Die Sammlung in fester Reihenfolge: Niveau (A1 … C2), Lektion, Wort in der
/// Lektion, Übungsart (Reihenfolge von [uebungenNeu]).
class UebungenKatalog {
  UebungenKatalog._(this.eintraege, this.themenJeWort, this._rangJeWort,
      [this._rangJeUebung = const {}]);

  static final leer = UebungenKatalog._(const [], const {}, const {});

  final List<UebungEintrag> eintraege;

  /// Wort → Themen (Buch-Deck-ids ohne Präfix, z. B. `konnektoren`).
  final Map<String, Set<String>> themenJeWort;

  final Map<String, int> _rangJeWort;

  /// `wortId|übung` → Platz (Übungen mit Mindestniveau, z. B. Konjunktiv
  /// II ⇒ B2, stehen bei ihrem Niveau, nicht beim Wort — [uebungNiveau]).
  final Map<String, int> _rangJeUebung;

  /// Platz EINER Übung in der festen Reihenfolge (für den Leitner).
  int rangUebung(String wortId, String uebung) =>
      _rangJeUebung['$wortId|$uebung'] ?? rang(wortId);

  /// Platz eines Worts in der festen Reihenfolge (A1 Lektion 1 zuerst);
  /// Wörter außerhalb der Sammlung ganz hinten. Für den Leitner: Übungen
  /// kommen immer der Reihe nach nach Niveau und Lektion (Lukas 2026-12-17).
  int rang(String wortId) => _rangJeWort[wortId] ?? 1 << 30;

  /// Deck-Gruppen fester Übungen (Quiz) mit mindestens einer Übung — in der
  /// Reihenfolge von [festeGruppen]; Thema = Deck.
  List<String> get festeThemen {
    final da = {
      for (final e in eintraege)
        if (e.istFest && !e.istGrammatik) e.gruppe,
    };
    return [for (final g in festeGruppen.keys) if (da.contains(g)) g];
  }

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
          if (e.istFest) e.uebung,
      },
    ];
  }

  /// Alle Themen, die mindestens eine Übung haben: Bücher (Reihenfolge der
  /// Bücher), dahinter die Decks fester Übungen, die kein Buch sind.
  List<String> themen(List<String> buchReihenfolge) {
    final da = {for (final s in themenJeWort.values) ...s, ...festeThemen};
    return [
      for (final b in buchReihenfolge) if (da.contains(b)) b,
      for (final g in festeThemen)
        if (!buchReihenfolge.contains(g)) g,
    ];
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
/// entfernt: `konnektoren`) und den festen Übungen ([feste], in der
/// Reihenfolge ihrer Quellen).
/// [tabelle] = beim Bauen berechnete Übungsarten (uebung_tabelle.dart);
/// ohne sie wird je Karte gerechnet (Tests, Werkzeuge).
UebungenKatalog uebungenKatalogBerechnen({
  required StandardDecks std,
  required Map<String, Map<String, dynamic>> byId,
  Iterable<StandardBuch> buecher = const [],
  Iterable<FesteUebungEingabe> feste = const [],
  UebungTabelle? tabelle,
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
  // Ein Wort kann in Lektionen zweier Niveaus liegen: in seinem eigenen und
  // in dem einer Übung mit Mindestniveau (uebungMindestNiveau — Lukas
  // 2026-12-21). Jede Übung steht nur beim Niveau, das [uebungNiveau] sagt.
  final gesehenWort = <String>{};
  for (final l in lektionen) {
    for (final w in l.woerter) {
      final e = byId[w];
      if (e == null || !gesehenWort.add('$w|${l.niveau}')) continue;
      rang.putIfAbsent(w, () => rang.length);
      final wortNiveau = '${e['niveau'] ?? ''}'.toLowerCase();
      for (final u in tabelle == null
          ? uebungArtenVon(e, byId)
          : tabelle[w] ?? const <String>[]) {
        if (uebungNiveau(u, wortNiveau) != l.niveau &&
            niveauOrdnung.containsKey(wortNiveau)) {
          continue;
        }
        woerter.add((
          wortId: w,
          uebung: u,
          niveau: l.niveau,
          lektion: l.nummer,
          fest: '',
          gruppe: '',
          unter: '',
        ));
      }
    }
  }
  // Je Niveau: erst die Wort-Übungen, dann die festen Übungen in der
  // Reihenfolge der Gruppen (Grammatik, dann die Decks).
  final festJe = <String, List<UebungEintrag>>{}; // '<niveau>|<gruppe>'
  final gesehen = <String>{};
  for (final g in feste) {
    if (!niveauOrdnung.containsKey(g.niveau) ||
        !festeGruppen.containsKey(g.gruppe) ||
        !gesehen.add(g.schluessel)) {
      continue;
    }
    (festJe['${g.niveau}|${g.gruppe}'] ??= []).add((
      wortId: '',
      uebung: '$grammatikUebungPraefix${g.art}',
      niveau: g.niveau,
      lektion: 0,
      fest: g.schluessel,
      gruppe: g.gruppe,
      unter: g.gruppe == festeGruppeGrammatik ? g.unter : '',
    ));
  }
  final eintraege = <UebungEintrag>[];
  for (final n in niveauOrdnung.keys) {
    eintraege.addAll(woerter.where((e) => e.niveau == n));
    for (final g in festeGruppen.keys) {
      eintraege.addAll(festJe['$n|$g'] ?? const []);
    }
  }
  // Reihenfolge im Leitner = Reihenfolge der Sammlung (Niveau zuerst).
  rang.clear();
  final rangUebung = <String, int>{};
  for (final e in eintraege) {
    rang.putIfAbsent(e.schluessel, () => rang.length);
    if (!e.istFest) {
      rangUebung.putIfAbsent('${e.wortId}|${e.uebung}', () => rangUebung.length);
    }
  }
  final themen = <String, Set<String>>{};
  for (final b in buecher) {
    for (final w in b.woerter) {
      if (rang.containsKey(w)) (themen[w] ??= {}).add(b.id);
    }
  }
  return UebungenKatalog._(eintraege, themen, rang, rangUebung);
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
      if (e.istFest) {
        if (e.istGrammatik || !themen.contains(e.gruppe)) return false;
      } else {
        final t = k.themenJeWort[e.wortId] ?? const <String>{};
        if (!themen.any(t.contains)) return false;
      }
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
      UebungenBereich.thema => e.istFest
          ? [if (!e.istGrammatik) e.gruppe]
          : k.themenJeWort[e.wortId] ?? const <String>{},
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
