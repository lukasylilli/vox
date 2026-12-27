// FILE: lib/features/pruefungen/data/uebungen_katalog.dart
// PHASE: Übungen — eine Sammlung, vier Orte (Lukas 2026-12-17,
//        docs/zukunft/UEBUNGEN.md «🗂️ قوانین Lukas (2026-12-17)»)
// PURPOSE: DIE Liste aller Übungen der App — EINE Stelle für
//          · Prüfungen::Übungen (Liste + Filter Niveau / Lektion / Thema /
//            Übungsart), der Hauptort;
//          · Auswendiglernen und Grammatik (nur Links dorthin, mit Thema);
//          · den Leitner (Decks «Übungen › Niveau › Deck › Lektion» und die
//            Reihenfolge der Übungen in einer Sitzung — [UebungenKatalog.rang]).
//          Eine Übung = (Karte, Übungsart). Niveau = Niveau der Karte
//          (Lukas: «سطح تمرین از سطح همون کلمه میاد»); Lektion = dieselbe
//          Lektion zu 20 Wörtern wie im Leitner-Ordner des Decks
//          (standard_decks.dart) — der Katalog liest sie DORT ab, damit die
//          Einteilung an beiden Orten nie auseinanderläuft. Liegt eine Karte
//          in zwei Decks, steht sie in der Sammlung einmal, beim ersten Deck;
//          mit dem Deck-Filter gilt die Lektion DIESES Decks
//          ([UebungenKatalog.ort]).
//          FESTE Übungen (Grammatik-Lektionen, frühere Quiz der Decks;
//          feste_uebungen.dart) haben keine Wortkarte: [UebungEintrag.fest] =
//          «<quelle>/<id>», Übungsart = `g_<art>`; Lektion = Nummer der
//          Grammatik-Lektion bzw. «Quiz · Lektion n» des Decks.
//          In jedem Niveau: erst die Wort-Übungen, dann Grammatik, dann die
//          Quiz (Reihenfolge von festeGruppen). [rang] gilt für alles (die
//          Reihenfolge im Leitner).
//          Filter (Lukas 2026-12-25): Niveau · Thema (Dativ, Nebensatz …) ·
//          Lektion · Übungsart · Prüfung (ÖSD …) · Bereich (Grammatik,
//          Auswendiglernen mit jedem Deck, Wörter) · Antwortform. Der
//          Deck-Filter zeigt auch die Übungen der Grammatik-Lektionen des
//          Decks (FesteUebungEingabe.decks). «Fertigkeit» (Lesen, Hören …)
//          kommt mit den Prüfungsübungen.
//
// ⚠️ Reines Dart (kein Flutter) — test/uebungen_katalog_test.dart.
import '../../leitner/data/standard_decks.dart';
import '../../leitner/data/uebung_fragen.dart';
import '../../leitner/data/uebung_tabelle.dart';
import 'feste_uebungen.dart';
import 'uebung_einordnung.dart';
import 'uebung_themen.dart';

/// Eine Übung der Sammlung.
typedef UebungEintrag = ({
  /// Karte der Wort-Übung ('' bei Grammatik-Übungen).
  String wortId,

  /// Übungsart: eine aus [uebungenNeu] oder `g_<UebungsArt>` (feste Übung).
  String uebung,

  /// a1 … c2
  String niveau,

  /// ab 1, innerhalb von Niveau und Deck (erstes Deck der Karte);
  /// Grammatik: Nummer der Lektion; 0 = unbekannt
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

/// Die Filter von Prüfungen::Übungen — in dieser Reihenfolge (Lukas
/// 2026-12-25). [grammatik] = EINE Grammatik-Lektion (slug): kein eigener
/// Drawer, nur der Link aus der Lektion («Übungen dieser Lektion»).
enum UebungenBereich {
  niveau,
  thema,
  lektion,
  art,
  pruefung,
  bereich,
  form,
  grammatik;

  /// Die Drawer der Filterseite.
  static const drawer = [niveau, thema, lektion, art, pruefung, bereich, form];
}

/// Themen und Prüfungen der Decks und Grammatik-Lektionen
/// (grammatik_katalog.json), Schlüssel: Buch-id bzw. slug.
class UebungenEinordnung {
  const UebungenEinordnung({
    this.deckThemen = const {},
    this.deckPruefungen = const {},
    this.lektionThemen = const {},
    this.lektionPruefungen = const {},
  });

  final Map<String, List<String>> deckThemen;
  final Map<String, List<String>> deckPruefungen;
  final Map<String, List<String>> lektionThemen;
  final Map<String, List<String>> lektionPruefungen;
}

final _lektionId = RegExp(
    '^$standardDeckPraefix$standardUebungenSchluessel:([a-c][12]):([^:]+):l(\\d+)\$');

final _quizId = RegExp(
    '^$standardDeckPraefix$standardUebungenSchluessel:[a-c][12]:[^:]+:q(\\d+)\$');

/// Die Sammlung in fester Reihenfolge: Niveau (A1 … C2), Lektion, Wort in der
/// Lektion, Übungsart (Reihenfolge von [uebungenNeu]).
class UebungenKatalog {
  UebungenKatalog._(this.eintraege, this.decksJeWort, this._rangJeWort,
      [this._rangJeUebung = const {},
      this._orte = const {},
      this._festeDecks = const {},
      this._themen = const {},
      this._pruefungen = const {}]);

  static final leer = UebungenKatalog._(const [], const {}, const {});

  final List<UebungEintrag> eintraege;

  /// Wort → Decks (Buch-ids ohne Präfix, z. B. `konnektoren`).
  final Map<String, Set<String>> decksJeWort;

  /// Feste Übung (Schlüssel) → Decks: ihr Deck bzw. die Decks ihrer
  /// Grammatik-Lektion.
  final Map<String, Set<String>> _festeDecks;

  /// Feste Übung bzw. `wortId|übung` → Themen (was die Übung übt —
  /// uebung_themen.dart); Karte bzw. feste Übung → Prüfungen.
  final Map<String, Set<String>> _themen;
  final Map<String, Set<String>> _pruefungen;

  /// Werte jedes Eintrags je Bereich (Index wie [eintraege] bzw.
  /// [UebungenBereich.values]) — EINMAL gerechnet: Filter und Zahlen laufen
  /// bei jedem Antippen über alle ~59.000 Übungen. Gleiche Werte teilen sich
  /// eine Liste.
  late final List<List<List<String>>> _werte = () {
    final je = <String, List<List<String>>>{}; // Schlüssel|Niveau
    final art = <String, ({List<String> art, List<String> form})>{};
    final themen = Map<Set<String>, List<String>>.identity();
    return [
      for (final e in eintraege)
        () {
          final kopf = je['${e.schluessel}|${e.niveau}'] ??= [
            for (final b in UebungenBereich.values)
              b == UebungenBereich.art ||
                      b == UebungenBereich.form ||
                      b == UebungenBereich.thema
                  ? const <String>[]
                  : uebungWerte(e, this, b).toList(growable: false),
          ];
          final a = art[e.uebung] ??= (
            art: [e.uebung],
            form: [uebungFormVon(e.uebung).name],
          );
          return [
            for (final b in UebungenBereich.values)
              switch (b) {
                UebungenBereich.art => a.art,
                UebungenBereich.form => a.form,
                UebungenBereich.thema =>
                  themen[themenVon(e)] ??=
                      themenVon(e).toList(growable: false),
                _ => kopf[b.index],
              },
          ];
        }(),
    ];
  }();

  /// Werte des Eintrags Nr. [i]; mit gewählten [decks] gilt die Lektion in
  /// diesen.
  List<String> _werteVon(int i, UebungenBereich b, Set<String> decks) =>
      b == UebungenBereich.lektion && decks.isNotEmpty
          ? uebungWerte(eintraege[i], this, b, decks).toList(growable: false)
          : _werte[i][b.index];

  /// Decks, deren Übungs-Knopf [e] zeigt.
  Set<String> decksVon(UebungEintrag e) =>
      (e.istFest ? _festeDecks[e.fest] : decksJeWort[e.wortId]) ?? const {};

  /// Themen (Dativ, Nebensatz …) von [e].
  Set<String> themenVon(UebungEintrag e) =>
      _themen[_themaSchluessel(e)] ?? const {};

  static String _themaSchluessel(UebungEintrag e) =>
      e.istFest ? e.fest : '${e.wortId}|${e.uebung}';

  /// Prüfungen (`oesd`, `goethe`) von [e].
  Set<String> pruefungenVon(UebungEintrag e) =>
      _pruefungen[e.schluessel] ?? const {};

  /// Bereich von [e] — derselbe wie sein Ordner im Niveau.
  String bereichVon(UebungEintrag e) => e.istGrammatik
      ? bereichGrammatik
      : decksVon(e).isEmpty
          ? bereichWoerter
          : bereichAuswendig;

  final Map<String, int> _rangJeWort;

  /// `wortId|übung` → Platz (Übungen mit Mindestniveau, z. B. Konjunktiv
  /// II ⇒ B2, stehen bei ihrem Niveau, nicht beim Wort — [uebungNiveau]).
  final Map<String, int> _rangJeUebung;

  /// `wortId|niveau` → Deck → (Lektion, Platz im Deck).
  final Map<String, Map<String, ({int lektion, int platz})>> _orte;

  /// Decks (Ordner im Leitner) einer Wort-Übung mit Lektion und Platz.
  Map<String, ({int lektion, int platz})> orte(UebungEintrag e) =>
      _orte['${e.wortId}|${e.niveau}'] ?? const {};

  /// Wo [e] steht: im ersten Deck aus [decks], sonst im ersten Deck der
  /// Karte. null = feste Übung.
  ({String deck, int lektion, int platz})? ort(UebungEintrag e,
      [Set<String> decks = const {}]) {
    final o = orte(e);
    if (o.isEmpty) return null;
    final d = o.keys.firstWhere(decks.contains, orElse: () => o.keys.first);
    return (deck: d, lektion: o[d]!.lektion, platz: o[d]!.platz);
  }

  /// Lektionen von [e] in den gewählten Decks (leer = in allen).
  Set<int> lektionenVon(UebungEintrag e, [Set<String> decks = const {}]) =>
      e.istFest
          ? {if (e.lektion > 0) e.lektion}
          : {
              for (final o in orte(e).entries)
                if (decks.isEmpty || decks.contains(o.key)) o.value.lektion,
            };

  /// Platz EINER Übung in der festen Reihenfolge (für den Leitner).
  int rangUebung(String wortId, String uebung) =>
      _rangJeUebung['$wortId|$uebung'] ?? rang(wortId);

  /// Platz eines Worts in der festen Reihenfolge (A1 Lektion 1 zuerst);
  /// Wörter außerhalb der Sammlung ganz hinten. Für den Leitner: Übungen
  /// kommen immer der Reihe nach nach Niveau und Lektion (Lukas 2026-12-17).
  int rang(String wortId) => _rangJeWort[wortId] ?? 1 << 30;

  /// Deck-Gruppen fester Übungen (Quiz) mit mindestens einer Übung — in der
  /// Reihenfolge von [festeGruppen].
  List<String> get festeDecks {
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

  /// Alle Decks, die mindestens eine Übung haben: Bücher (Reihenfolge der
  /// Bücher), dahinter die Decks fester Übungen, die kein Buch sind.
  List<String> decks(List<String> buchReihenfolge) {
    final da = {for (final s in decksJeWort.values) ...s, ...festeDecks};
    return [
      for (final b in buchReihenfolge) if (da.contains(b)) b,
      for (final g in festeDecks)
        if (!buchReihenfolge.contains(g)) g,
    ];
  }

  /// Höchste Lektionsnummer (in den gewählten Niveaus und Decks; leer =
  /// alle).
  int lektionenMax(
      [Set<String> niveaus = const {}, Set<String> decks = const {}]) {
    var m = 0;
    for (final e in eintraege) {
      if (niveaus.isNotEmpty && !niveaus.contains(e.niveau)) continue;
      for (final l in lektionenVon(e, decks)) {
        if (l > m) m = l;
      }
    }
    return m;
  }
}

/// Rechnet die Sammlung aus den Standard-Decks ([std], Gruppe «Übungen»),
/// dem Wortindex ([byId]), den Büchern ([buecher]; ids MIT Präfix `std:`
/// entfernt: `konnektoren`) und den festen Übungen ([feste], in der
/// Reihenfolge ihrer Quellen).
/// [tabelle] = beim Bauen berechnete Übungsarten (uebung_tabelle.dart);
/// ohne sie wird je Karte gerechnet (Tests, Werkzeuge). [frageThemen] aus
/// derselben Datei.
UebungenKatalog uebungenKatalogBerechnen({
  required StandardDecks std,
  required Map<String, Map<String, dynamic>> byId,
  Iterable<StandardBuch> buecher = const [],
  Iterable<FesteUebungEingabe> feste = const [],
  UebungTabelle? tabelle,
  UebungFrageThemen frageThemen = const {},
  UebungenEinordnung einordnung = const UebungenEinordnung(),
}) {
  final woerter = <UebungEintrag>[];
  final rang = <String, int>{};
  final niveauOrdnung = {
    for (final (i, n) in ['a1', 'a2', 'b1', 'b2', 'c1', 'c2'].indexed) n: i,
  };
  final lektionen =
      <({String niveau, String deck, int nummer, List<String> woerter})>[];
  final deckOrdnung = <String, int>{};
  final orte = <String, Map<String, ({int lektion, int platz})>>{};
  for (final d in std.decks) {
    final m = _lektionId.firstMatch(d.id);
    if (m == null) continue;
    final l = (
      niveau: m.group(1)!,
      deck: m.group(2)!,
      nummer: int.parse(m.group(3)!),
      woerter: std.woerter[d.id] ?? const <String>[],
    );
    lektionen.add(l);
    deckOrdnung.putIfAbsent('${l.niveau}|${l.deck}', () => deckOrdnung.length);
  }
  lektionen.sort((a, b) {
    final n = niveauOrdnung[a.niveau]!.compareTo(niveauOrdnung[b.niveau]!);
    if (n != 0) return n;
    final d = deckOrdnung['${a.niveau}|${a.deck}']!
        .compareTo(deckOrdnung['${b.niveau}|${b.deck}']!);
    return d != 0 ? d : a.nummer.compareTo(b.nummer);
  });
  for (final l in lektionen) {
    for (final (i, w) in l.woerter.indexed) {
      (orte['$w|${l.niveau}'] ??= {})[l.deck] =
          (lektion: l.nummer, platz: l.nummer * 1000 + i);
    }
  }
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
  final festeDecks = <String, Set<String>>{};
  final themen = <String, Set<String>>{};
  final pruefungen = <String, Set<String>>{};
  // «Quiz · Lektion n» eines Decks: dieselbe Nummer wie der Ordner.
  final quizLektion = <String, int>{
    for (final MapEntry(:key, :value) in std.woerter.entries)
      if (_quizId.firstMatch(key) case final m?)
        for (final w in value) w: int.parse(m.group(1)!),
  };
  for (final g in festeGeordnet(feste)) {
    if (!niveauOrdnung.containsKey(g.niveau) ||
        !festeGruppen.containsKey(g.gruppe) ||
        !gesehen.add(g.schluessel)) {
      continue;
    }
    (festJe['${g.niveau}|${g.gruppe}'] ??= []).add((
      wortId: '',
      uebung: '$grammatikUebungPraefix${g.art}',
      niveau: g.niveau,
      lektion: g.gruppe == festeGruppeGrammatik
          ? g.nummer
          : quizLektion[g.schluessel] ?? 0,
      fest: g.schluessel,
      gruppe: g.gruppe,
      unter: g.gruppe == festeGruppeGrammatik ? g.unter : '',
    ));
    if (g.gruppe == festeGruppeGrammatik) {
      festeDecks[g.schluessel] = {...g.decks};
      themen[g.schluessel] = {...?einordnung.lektionThemen[g.unter]};
      pruefungen[g.schluessel] = {...?einordnung.lektionPruefungen[g.unter]};
    } else {
      festeDecks[g.schluessel] = {g.gruppe};
      themen[g.schluessel] = {...?einordnung.deckThemen[g.gruppe]};
      pruefungen[g.schluessel] = {...?einordnung.deckPruefungen[g.gruppe]};
    }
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
  final decks = <String, Set<String>>{};
  for (final b in buecher) {
    for (final w in b.woerter) {
      if (rang.containsKey(w)) (decks[w] ??= {}).add(b.id);
    }
  }
  // Gleiche Themen teilen sich eine Menge (~59.000 Wort-Übungen).
  final gleich = <String, Set<String>>{};
  for (final e in woerter) {
    final t = uebungThemen(e.uebung, byId[e.wortId],
        frageThemen[e.wortId]?[e.uebung] ?? const []);
    themen['${e.wortId}|${e.uebung}'] = gleich[t.join(',')] ??= t;
    if (pruefungen.containsKey(e.wortId)) continue;
    final d = decks[e.wortId] ?? const <String>{};
    pruefungen[e.wortId] = {
      for (final x in d) ...?einordnung.deckPruefungen[x],
    };
  }
  return UebungenKatalog._(eintraege, decks, rang, rangUebung, orte,
      festeDecks, themen, pruefungen);
}

/// Gewählte Filter von Prüfungen::Übungen. Innerhalb eines Bereichs ODER,
/// zwischen Bereichen UND (wie «Alle Wörter»).
class UebungenFilter {
  const UebungenFilter({
    this.niveaus = const {},
    this.themen = const {},
    this.lektionen = const {},
    this.arten = const {},
    this.pruefungen = const {},
    this.bereiche = const {},
    this.formen = const {},
    this.grammatik = const {},
  });

  final Set<String> niveaus;

  /// ids aus `schlagwoerter` (grammatik_katalog.json): `dativ` …
  final Set<String> themen;

  /// Lektionsnummern als Text ('1', '2', …).
  final Set<String> lektionen;
  final Set<String> arten;

  /// `oesd`, `goethe`
  final Set<String> pruefungen;

  /// [bereichGrammatik] …, einzelne Decks mit [bereichDeck].
  final Set<String> bereiche;

  /// Namen aus [UebungForm].
  final Set<String> formen;

  /// Grammatik-Lektionen (slug) — nur der Link aus der Lektion.
  final Set<String> grammatik;

  static const leer = UebungenFilter();

  /// Einzeln gewählte Decks (Buch-ids).
  Set<String> get decks => {
        for (final b in bereiche)
          if (b.startsWith(bereichDeckPraefix))
            b.substring(bereichDeckPraefix.length),
      };

  Set<String> werte(UebungenBereich b) => switch (b) {
        UebungenBereich.niveau => niveaus,
        UebungenBereich.thema => themen,
        UebungenBereich.lektion => lektionen,
        UebungenBereich.art => arten,
        UebungenBereich.pruefung => pruefungen,
        UebungenBereich.bereich => bereiche,
        UebungenBereich.form => formen,
        UebungenBereich.grammatik => grammatik,
      };

  bool get istLeer => anzahlAktiv == 0;

  int get anzahlAktiv => UebungenBereich.values
      .fold(0, (summe, b) => summe + werte(b).length);

  UebungenFilter mit(UebungenBereich b, Set<String> w) => UebungenFilter(
        niveaus: b == UebungenBereich.niveau ? w : niveaus,
        themen: b == UebungenBereich.thema ? w : themen,
        lektionen: b == UebungenBereich.lektion ? w : lektionen,
        arten: b == UebungenBereich.art ? w : arten,
        pruefungen: b == UebungenBereich.pruefung ? w : pruefungen,
        bereiche: b == UebungenBereich.bereich ? w : bereiche,
        formen: b == UebungenBereich.form ? w : formen,
        grammatik: b == UebungenBereich.grammatik ? w : grammatik,
      );

  UebungenFilter umschalten(UebungenBereich b, String wert) {
    final s = {...werte(b)};
    if (!s.remove(wert)) s.add(wert);
    return mit(b, s);
  }

  /// Bereiche mit gewählten Werten.
  List<(UebungenBereich, Set<String>)> get _aktiv => [
        for (final b in UebungenBereich.values)
          if (werte(b).isNotEmpty) (b, werte(b)),
      ];
}

/// Werte eines Eintrags in einem Bereich ([decks] = gewählte Decks: dann
/// gilt die Lektion in diesen).
Iterable<String> uebungWerte(
        UebungEintrag e, UebungenKatalog k, UebungenBereich b,
        [Set<String> decks = const {}]) =>
    switch (b) {
      UebungenBereich.niveau => [e.niveau],
      UebungenBereich.thema => k.themenVon(e),
      UebungenBereich.lektion => [
          for (final l in k.lektionenVon(e, decks)) '$l',
        ],
      UebungenBereich.art => [e.uebung],
      UebungenBereich.pruefung => k.pruefungenVon(e),
      UebungenBereich.bereich => [
          k.bereichVon(e),
          for (final d in k.decksVon(e)) bereichDeck(d),
        ],
      UebungenBereich.form => [uebungFormVon(e.uebung).name],
      UebungenBereich.grammatik => [if (e.istGrammatik) e.grammatikLektion],
    };

bool _suchePasst(UebungEintrag e, String suche,
        String Function(UebungEintrag e)? textVon) =>
    suche.isEmpty || (textVon?.call(e) ?? '').toLowerCase().contains(suche);

/// Die gefilterten Übungen, in fester Reihenfolge — bei EINEM gewählten
/// Deck in der Reihenfolge dieses Decks (Niveau, Lektion, Karte). [suche]
/// (klein) prüft den Text der Zeile ([textVon]: Wort der Karte bzw. Titel
/// der Grammatik-Lektion).
List<UebungEintrag> uebungenFiltern(
  UebungenKatalog k,
  UebungenFilter f, {
  String suche = '',
  String Function(UebungEintrag e)? textVon,
}) {
  final decks = f.decks;
  final aktiv = f._aktiv;
  final liste = [
    for (final (i, e) in k.eintraege.indexed)
      if (aktiv.every((a) => k._werteVon(i, a.$1, decks).any(a.$2.contains)) &&
          _suchePasst(e, suche, textVon))
        e,
  ];
  if (decks.length != 1 || f.bereiche.length != 1) return liste;
  const niveaus = ['a1', 'a2', 'b1', 'b2', 'c1', 'c2'];
  final mit = [
    for (final (i, e) in liste.indexed)
      (
        n: niveaus.indexOf(e.niveau),
        // Feste Übungen (Quiz, Grammatik) hinter den Wort-Übungen.
        p: k.ort(e, decks)?.platz ?? 1 << 30,
        i: i,
        e: e,
      ),
  ]..sort((a, b) {
      if (a.n != b.n) return a.n.compareTo(b.n);
      if (a.p != b.p) return a.p.compareTo(b.p);
      return a.i.compareTo(b.i);
    });
  return [for (final x in mit) x.e];
}

/// Zahl je Knopf ALLER Bereiche in einem Durchgang: wie viele Übungen
/// dieser Wert mit den übrigen Filtern (und der Suche) zeigen würde.
Map<UebungenBereich, Map<String, int>> uebungenAnzahlen(
  UebungenKatalog k,
  UebungenFilter f, {
  String suche = '',
  String Function(UebungEintrag e)? textVon,
}) {
  final z = {for (final b in UebungenBereich.values) b: <String, int>{}};
  final decks = f.decks;
  final aktiv = f._aktiv;
  void zaehlen(int i, UebungenBereich b) {
    final m = z[b]!;
    for (final w in k._werteVon(i, b, decks)) {
      m[w] = (m[w] ?? 0) + 1;
    }
  }

  for (final (i, e) in k.eintraege.indexed) {
    // Scheitert nur EIN Bereich, zählt der Eintrag genau dort.
    UebungenBereich? nicht;
    var mehrere = false;
    for (final (b, w) in aktiv) {
      if (k._werteVon(i, b, decks).any(w.contains)) continue;
      if (nicht != null) {
        mehrere = true;
        break;
      }
      nicht = b;
    }
    if (mehrere || !_suchePasst(e, suche, textVon)) continue;
    if (nicht != null) {
      zaehlen(i, nicht);
    } else {
      for (final b in UebungenBereich.values) {
        zaehlen(i, b);
      }
    }
  }
  return z;
}

/// [uebungenAnzahlen] für einen Bereich.
Map<String, int> uebungenAnzahlJeWert(
  UebungenKatalog k,
  UebungenFilter f,
  UebungenBereich b, {
  String suche = '',
  String Function(UebungEintrag e)? textVon,
}) =>
    uebungenAnzahlen(k, f, suche: suche, textVon: textVon)[b]!;

// ── Ordner (Prüfungen::Übungen ohne Filter, Lukas 2026-12-25) ───────────────

/// Die Ordner von «Übungen» — derselbe Baum wie im Leitner
/// (standard_decks.dart), hier nur gelesen, ohne Fortschritt.
class UebungenOrdner {
  UebungenOrdner._(this._decks, this._kinder, this._inhalt, this._eintraege);

  factory UebungenOrdner.berechnen(StandardDecks std, UebungenKatalog k) {
    final decks = <String, StandardDeck>{
      for (final d in std.decks)
        if (istUebungenDeck(d.id)) d.id: d,
    };
    final kinder = <String, List<StandardDeck>>{};
    for (final d in decks.values) {
      if (d.eltern case final e?) (kinder[e] ??= []).add(d);
    }
    for (final l in kinder.values) {
      l.sort((a, b) => a.ordnung.compareTo(b.ordnung));
    }
    // Schlüssel|Niveau → Plätze der Übungen in der Sammlung.
    final je = <String, List<int>>{};
    for (final (i, e) in k.eintraege.indexed) {
      (je['${e.schluessel}|${e.niveau}'] ??= []).add(i);
    }
    final inhalt = <String, Set<int>>{};
    Set<int> fuellen(String id) {
      final niveau = uebungenDeckNiveau(id);
      final alle = <int>{
        for (final d in kinder[id] ?? const <StandardDeck>[])
          ...fuellen(d.id),
        if (niveau != null)
          for (final w in std.woerter[id] ?? const <String>[])
            ...?je['$w|$niveau'],
      };
      return inhalt[id] = alle;
    }

    if (decks.containsKey(wurzel)) fuellen(wurzel);
    return UebungenOrdner._(decks, kinder, inhalt, k.eintraege);
  }

  static const wurzel = '$standardDeckPraefix$standardUebungenSchluessel';

  final Map<String, StandardDeck> _decks;
  final Map<String, List<StandardDeck>> _kinder;
  /// Ordner → Plätze in [_eintraege].
  final Map<String, Set<int>> _inhalt;
  final List<UebungEintrag> _eintraege;

  StandardDeck? deck(String id) => _decks[id];

  /// Ordner direkt in [id], in fester Reihenfolge.
  List<StandardDeck> kinder(String id) => _kinder[id] ?? const [];

  /// Alle Übungen in [id] samt Unterordnern, jede einmal.
  List<UebungEintrag> uebungen(String id) =>
      [for (final i in _inhalt[id] ?? const <int>{}) _eintraege[i]];

  int anzahl(String id) => _inhalt[id]?.length ?? 0;

  /// Weg von der Wurzel (ohne sie) bis [id].
  List<StandardDeck> pfad(String id) => [
        if (_decks[id] case final d? when id != wurzel) ...[
          if (d.eltern case final e?) ...pfad(e),
          d,
        ],
      ];
}
