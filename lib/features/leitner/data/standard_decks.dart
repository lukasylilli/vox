// FILE: lib/features/leitner/data/standard_decks.dart
// PHASE: X.4b (2026-11-17) — Deckهای پیش‌فرض (Entscheidung Lukas Nr. 16,
//        docs/zukunft/PHASE_X.md)
// PURPOSE: Welche Standard-Decks es gibt und welche Wörter darin liegen —
//          EINE Stelle, rein (ohne Flutter, ohne Datenbank).
//
// Entscheidung Nr. 16 (Lukas 2026-11-03):
//   · beim ersten Öffnen des Leitners hat der Nutzer OHNE eigenes Zutun
//     Decks nach den Filtern von «Alle Wörter» — alle außer «anstößig» und
//     «zeitlich»: Niveau (A1…C2) · VOX-Bücher (je Buch ein Subdeck) ·
//     Wortart · Berufe;
//   · alle beginnen als «nur Notizbuch» (kein Ansturm neuer Wörter);
//   · die Wörter werden AUS DENSELBEN DATEN wie der Filter berechnet, nicht
//     kopiert ⇒ trägt Lukas ein neues A1-Wort ein, wächst «A1» von selbst;
//     der Fortschritt hängt am Wort und geht nie verloren;
//   · ein gelöschtes Standard-Deck bleibt gelöscht (Ereignis `liste` in der
//     Sicherung) und kann über «Standard-Decks» zurückgeholt werden.
//
// «Wörter mit mehreren Bedeutungen» (Wunsch Lukas 2026-11-22, X.4c): eine
// weitere Gruppe nach dem Filter «چندمعنایی» von «Alle Wörter» — die
// Übersicht «الف» UND jede Bedeutungskarte (Antwort Lukas: «beide»), mit
// Subdecks nach Niveau (A1…C2; Antwort Lukas). Dieselbe Regel wie der
// Filter (wortschatzIstMehrdeutig) ⇒ jede neue mehrdeutige Karte einer
// Wortrunde landet von selbst im passenden Subdeck.
//
// Lektionen (Lukas 2026-11-22): ein Deck mit Wörtern (z. B. «A1») wird in
// Lektionen zu je [lektionGroesse] Wörtern geteilt, damit nicht alle Wörter
// auf einmal im Leitner sind — jede Lektion lässt sich einzeln lernen und
// wiederholen. Mehr als [lektionenJeTeil] Lektionen ⇒ zusätzlich «Teile» zu
// je 10 Lektionen. Die Lektionen sind FEST: Reihenfolge aus
// assets/leitner/reihenfolge.json (wort_reihenfolge.dart), die nur verlängert
// wird ⇒ ein neues Wort kommt in die letzte Lektion oder eine neue dahinter,
// frühere Lektionen ändern sich nie. Lektionen und Teile sind «virtuell»:
// sie stehen nicht in der Datenbank, solange der Nutzer an ihnen nichts
// ändert (sonst hätte jeder Nutzer ~2.500 Zeilen mehr in Ablage und
// Sicherung).
//
// Die Zugehörigkeit hier ist dieselbe Regel wie in wortschatz_filter.dart
// (Niveau aus `niveau`, Wortart über [altwortTypZuWortart], Berufe aus
// `berufe`, Bücher aus buecher.json) — test/standard_decks_test.dart prüft
// das gegen den Filter selbst.
import '../../../core/models/word_model.dart' show WordType;
import '../../vokabular/data/vokab_schema.dart' show vokabBerufe;
import '../../wortschatz/data/altwort_karte.dart' show altwortTypZuWortart;
import '../../pruefungen/data/feste_uebungen.dart';
import '../../wortschatz/data/wortschatz_filter.dart'
    show wortschatzIstMehrdeutig, wortschatzPraefixGruppen, wortschatzPraefixWerte;

/// Präfix aller Standard-Decks. Ein Nutzer-Deck hat es nie
/// (`eigen:#…`, `eigen:<Name>`, `kat_…`, `deck:leitner`).
const String standardDeckPraefix = 'std:';

bool istStandardDeck(String id) => id.startsWith(standardDeckPraefix);

/// Wörter je Lektion (Lukas 2026-11-22).
const int lektionGroesse = 20;

/// Lektionen je «Teil», wenn ein Deck mehr Lektionen hat (Lukas 2026-11-22).
const int lektionenJeTeil = 10;

final _virtuell = RegExp(r'^std:[^:]+:[^:]+:[lt]\d+$');

/// Lektion oder Teil eines Standard-Decks — ohne Zeile in der Datenbank,
/// solange der Nutzer nichts daran ändert.
bool istStandardLektion(String id) => _virtuell.hasMatch(id);

const _niveaus = ['a1', 'a2', 'b1', 'b2', 'c1', 'c2'];


/// Deutsche Namen der Berufe (wie in der Wortliste; Reihenfolge = vokabBerufe).
const standardBerufNamen = {
  'pflege_medizin': 'Medizin und Pflege',
  'it': 'IT',
  'technik': 'Elektro, Mechanik, Haustechnik',
  'bau': 'Bau',
  'gastro_hotel': 'Gastronomie und Hotel',
  'logistik': 'Transport und Lager',
  'kinder_bildung': 'Kita und Bildung',
  'reinigung': 'Reinigung',
  'buero': 'Büro',
};

/// Name der Gruppe «کلمات با چند معنی مختلف» (Lukas 2026-11-22) — deutsch
/// wie die anderen Gruppen (Niveau, Wortart, Berufe).
const standardMehrdeutigName = 'Wörter mit mehreren Bedeutungen';

/// «Verben mit Präfix» (Lukas 2026-12-07): drei Subdecks wie die drei Werte
/// des Filters — Trennbar · Untrennbar · Doppelformen. Wie alle Standard-
/// Decks zuerst «nur Notizbuch», umschaltbar auf Wiederholung.
const standardPraefixName = 'Verben mit Präfix';
const standardPraefixSubdecks = {
  'trennbar': 'Trennbar',
  'untrennbar': 'Untrennbar',
  'doppelform': 'Doppelformen',
};

/// «Übungen» (Lukas 2026-12-17, docs/zukunft/UEBUNGEN.md «🗂️»): EINE Sammlung
/// Übungen, im Leitner als Decks «Übungen › Niveau › Lektion» (A1…C2,
/// Lektionen zu 20 Wörtern, immer der Reihe nach) — dieselbe Einteilung ist
/// in Prüfungen::Übungen der Filter Niveau/Lektion
/// (pruefungen/data/uebungen_katalog.dart). In diesen Decks liegen die
/// Wörter, die mindestens eine Übung haben; geübt werden dort NUR ihre
/// Übungen, nie die Wortkarte («Bedeutung») — leitner_controller.dart.
const standardUebungenName = 'Übungen';
const standardUebungenSchluessel = 'uebungen';

/// Gehört das Deck (samt Lektionen/Teilen) zu «Übungen»?
bool istUebungenDeck(String id) =>
    id == '$standardDeckPraefix$standardUebungenSchluessel' ||
    id.startsWith('$standardDeckPraefix$standardUebungenSchluessel:');

/// Ein Standard-Deck: feste id, Name, Eltern-Deck, Platz unter Geschwistern.
class StandardDeck {
  const StandardDeck(this.id, this.name,
      {this.eltern, this.ordnung = 0, this.virtuell = false});

  final String id;
  final String name;
  final String? eltern;
  final int ordnung;

  /// Lektion oder Teil ([istStandardLektion]).
  final bool virtuell;
}

/// Ein Wort der alten Tabelle `Words` — nur was die Zuordnung braucht.
/// [ausApp] = mit der App geliefert (feste Menge) — steht in den Lektionen
/// vorn; eigene Wörter des Nutzers stehen hinten.
typedef StandardAltwort = ({
  String wortId,
  String? niveau,
  String wortart,
  bool ausApp,
});

/// Ein VOX-Buch mit allen seinen Wörtern (Karten und alte Wörter, Text-ids).
typedef StandardBuch = ({String id, String name, List<String> woerter});

/// Ergebnis: welche Standard-Decks es gibt und ihre Wörter.
class StandardDecks {
  const StandardDecks(this.decks, this.woerter, [this.gruppen = const {}]);

  /// In Baum-Reihenfolge: Gruppen («Niveau»), ihre Decks («A1»), darunter
  /// Teile und Lektionen (virtuell).
  final List<StandardDeck> decks;

  /// Lektion → ihre Wörter (Text-ids). Nur Lektionen haben Wörter; ein Deck
  /// darüber hat die seiner Lektionen.
  final Map<String, List<String>> woerter;

  /// Wort → Decks wie «A1», «Nomen», in denen es aus seinen Daten liegt
  /// (für den festen Haken in der Deck-Auswahl).
  final Map<String, Set<String>> gruppen;

  static const leer = StandardDecks([], {});
}

/// Rechnet Standard-Decks und ihre Wörter aus.
///
/// [karten] = Einträge des Wortindex (`id`, `wortart`, `niveau`, `berufe`);
/// [altWoerter] = Wörter der Tabelle `Words`; [buecher] = VOX-Bücher.
/// Ein Subdeck ohne Wörter wird nicht angelegt — es entsteht von selbst,
/// sobald es Wörter hat. Ein Eltern-Deck gibt es, wenn es ein Subdeck gibt.
StandardDecks standardDecksBerechnen({
  required Iterable<Map<String, dynamic>> karten,
  required Iterable<StandardAltwort> altWoerter,
  required Iterable<StandardBuch> buecher,
  Map<String, int> reihenfolge = const {},
  Set<String> mitUebung = const {},
  Map<String, Set<String>> uebungZusatzNiveaus = const {},
  Iterable<FesteUebungEingabe> feste = const [],
}) {
  final woerter = <String, List<String>>{};
  void dazu(String deck, String wort) => (woerter[deck] ??= []).add(wort);

  // Wortart der Karte ⇒ Wortart der Liste (dieselbe Tabelle wie der Filter).
  final kartenArtZuTyp = <String, List<String>>{};
  for (final e in altwortTypZuWortart.entries) {
    for (final a in e.value) {
      (kartenArtZuTyp[a] ??= []).add(e.key);
    }
  }

  for (final k in karten) {
    final id = k['id'] as String? ?? '';
    if (id.isEmpty) continue;
    final niveau = (k['niveau'] as String? ?? '').toLowerCase();
    if (_niveaus.contains(niveau))
      dazu('${standardDeckPraefix}niveau:$niveau', id);
    for (final t in kartenArtZuTyp[k['wortart']] ?? const <String>[]) {
      dazu('${standardDeckPraefix}wortart:$t', id);
    }
    if (_niveaus.contains(niveau) && mitUebung.contains(id)) {
      dazu('$standardDeckPraefix$standardUebungenSchluessel:$niveau', id);
    }
    // Übungen mit Mindestniveau (Lukas 2026-12-21: Konjunktiv II ⇒ B2):
    // das Wort liegt zusätzlich in «Übungen › <dieses Niveau>»; dort zählen
    // nur diese Übungen (leitner_controller.dart, uebungNiveau).
    for (final n in uebungZusatzNiveaus[id] ?? const <String>{}) {
      if (_niveaus.contains(n) && n != niveau) {
        dazu('$standardDeckPraefix$standardUebungenSchluessel:$n', id);
      }
    }
    if (_niveaus.contains(niveau) && wortschatzIstMehrdeutig(k)) {
      dazu('${standardDeckPraefix}mehrdeutig:$niveau', id);
    }
    for (final g in wortschatzPraefixGruppen(k)) {
      dazu('${standardDeckPraefix}praefix:$g', id);
    }
    final berufe = k['berufe'];
    if (berufe is List) {
      for (final b in berufe) {
        if (b is String && standardBerufNamen.containsKey(b)) {
          dazu('${standardDeckPraefix}beruf:$b', id);
        }
      }
    }
  }
  for (final w in altWoerter) {
    final niveau = (w.niveau ?? '').toLowerCase();
    if (_niveaus.contains(niveau))
      dazu('${standardDeckPraefix}niveau:$niveau', w.wortId);
    dazu('${standardDeckPraefix}wortart:${w.wortart}', w.wortId);
  }
  // Prinzip 9 (Lukas 2026-12-06): im Buch-Deck steht — wie in der Liste des
  // Decks — vor den Karten einer Familie EINMAL ihre Mutterkarte.
  final mutterVon = <String, String>{
    for (final k in karten)
      if (k['uebersicht_id'] case final String u when u.isNotEmpty)
        k['id'] as String? ?? '': u,
  };
  for (final b in buecher) {
    final schon = <String>{};
    for (final w in b.woerter) {
      final m = mutterVon[w];
      if (m != null && schon.add(m)) {
        dazu('${standardDeckPraefix}buch:${b.id}', m);
      }
      dazu('${standardDeckPraefix}buch:${b.id}', w);
    }
  }

  // Wörter je Deck nur einmal (eine Karte kann über zwei Wortarten passen).
  woerter.updateAll((_, l) => {...l}.toList());

  final decks = <StandardDeck>[];
  void gruppe(
    String schluessel,
    String name,
    int ordnung,
    List<(String, String)> kinder,
  ) {
    final vorhanden = [
      for (final (wert, kname) in kinder)
        if (woerter['$standardDeckPraefix$schluessel:$wert']?.isNotEmpty ??
            false)
          (wert, kname),
    ];
    if (vorhanden.isEmpty) return;
    final eltern = '$standardDeckPraefix$schluessel';
    decks.add(StandardDeck(eltern, name, ordnung: ordnung));
    var i = 0;
    for (final (wert, kname) in vorhanden) {
      decks.add(
        StandardDeck('$eltern:$wert', kname, eltern: eltern, ordnung: i++),
      );
    }
  }

  // Ordnung weit hinten (1000+): eigene Decks des Nutzers (Ordnung 0)
  // stehen immer oben.
  gruppe('niveau', 'Niveau', 1000, [
    for (final n in _niveaus) (n, n.toUpperCase()),
  ]);
  gruppe('buch', 'VOX-Bücher', 1001, [for (final b in buecher) (b.id, b.name)]);
  gruppe('wortart', 'Wortart', 1002, [
    for (final t in WordType.values) (t.name, t.label),
  ]);
  gruppe('beruf', 'Berufe', 1003, [
    for (final b in vokabBerufe) (b, standardBerufNamen[b] ?? b),
  ]);
  gruppe('mehrdeutig', standardMehrdeutigName, 1004, [
    for (final n in _niveaus) (n, n.toUpperCase()),
  ]);
  gruppe('praefix', standardPraefixName, 1005, [
    for (final w in wortschatzPraefixWerte) (w, standardPraefixSubdecks[w]!),
  ]);
  gruppe(standardUebungenSchluessel, standardUebungenName, 1006, [
    for (final n in _niveaus) (n, n.toUpperCase()),
  ]);

  final ids = {for (final d in decks) d.id};
  woerter.removeWhere((k, _) => !ids.contains(k));

  // ── Lektionen ──────────────────────────────────────────────────────────
  // Feste Reihenfolge: mitgelieferte alte Wörter (feste Menge, alphabetisch)
  // · Karten nach reihenfolge.json (unbekannte — nur zwischen zwei Runden
  // denkbar — dahinter nach id) · eigene Wörter des Nutzers. Bücher behalten
  // die Reihenfolge ihrer Wortliste.
  final ausApp = {
    for (final w in altWoerter)
      if (w.ausApp) w.wortId,
  };
  int rang(String w) => w.startsWith('eigen:')
      ? (ausApp.contains(w) ? 0 : 3)
      : (reihenfolge.containsKey(w) ? 1 : 2);
  final buchIds = {for (final b in buecher) '${standardDeckPraefix}buch:${b.id}'};

  final gruppen = <String, Set<String>>{};
  final lektionWoerter = <String, List<String>>{};
  final mitLektionen = <StandardDeck>[];
  for (final d in decks) {
    mitLektionen.add(d);
    final liste = woerter[d.id];
    if (liste == null || liste.isEmpty) continue;
    // «Übungen» ist keine Wort-Zugehörigkeit (kein fester Haken in der
    // Deck-Auswahl einer Wortkarte).
    if (!istUebungenDeck(d.id)) {
      for (final w in liste) {
        (gruppen[w] ??= {}).add(d.id);
      }
    }
    final geordnet = buchIds.contains(d.id)
        ? liste
        : ([...liste]..sort((a, b) {
            final r = rang(a).compareTo(rang(b));
            if (r != 0) return r;
            final ra = reihenfolge[a], rb = reihenfolge[b];
            if (ra != null && rb != null) return ra.compareTo(rb);
            return a.compareTo(b);
          }));
    final anzahl = (geordnet.length + lektionGroesse - 1) ~/ lektionGroesse;
    final mitTeilen = anzahl > lektionenJeTeil;
    for (var l = 0; l < anzahl; l++) {
      String eltern = d.id;
      if (mitTeilen) {
        final t = l ~/ lektionenJeTeil;
        eltern = '${d.id}:t${t + 1}';
        if (l % lektionenJeTeil == 0) {
          final bis = (t + 1) * lektionenJeTeil > anzahl
              ? anzahl
              : (t + 1) * lektionenJeTeil;
          mitLektionen.add(StandardDeck(
              eltern, 'Teil ${t + 1} (Lektion ${l + 1}–$bis)',
              eltern: d.id, ordnung: t, virtuell: true));
        }
      }
      final id = '${d.id}:l${l + 1}';
      mitLektionen.add(StandardDeck(id, 'Lektion ${l + 1}',
          eltern: eltern, ordnung: l, virtuell: true));
      lektionWoerter[id] = geordnet.sublist(
          l * lektionGroesse,
          (l + 1) * lektionGroesse > geordnet.length
              ? geordnet.length
              : (l + 1) * lektionGroesse);
    }
  }
  _festeDecks(feste, mitLektionen, lektionWoerter);
  return StandardDecks(mitLektionen, lektionWoerter, gruppen);
}

/// Feste Übungen (Grammatik, frühere Deck-Quiz — Lukas 2026-12-17) im
/// Leitner, unter «Übungen»:
///   Übungen › Grammatik › B1 › <Lektion>     (eine Grammatik-Lektion)
///   Übungen › <Deck> › B1 › Lektion n        (20 Einträge des Decks)
/// Gruppe und Niveau sind echte Decks (Notizbuch/Wiederholung wie jedes
/// Standard-Deck), darunter virtuell. In diesen Decks liegen die Schlüssel
/// der Übungen («<quelle>/<id>»), geübt mit der Übung `fest`.
void _festeDecks(
  Iterable<FesteUebungEingabe> feste,
  List<StandardDeck> decks,
  Map<String, List<String>> woerter,
) {
  final uebungen = '$standardDeckPraefix$standardUebungenSchluessel';
  // Gruppe → Niveau → Unter-Deck (Schlüssel, Name) → Übungen
  final baum = <String, Map<String, Map<String, (String, List<String>)>>>{};
  final einheiten = <String, List<String>>{}; // '<gruppe>|<niveau>' → Einheiten
  final gesehen = <String>{};
  for (final f in feste) {
    if (!festeGruppen.containsKey(f.gruppe) ||
        !_niveaus.contains(f.niveau) ||
        !gesehen.add(f.schluessel)) {
      continue;
    }
    final String unter;
    final String name;
    if (f.gruppe == festeGruppeGrammatik) {
      unter = f.unter;
      name = f.unterName.isEmpty ? f.unter : f.unterName;
    } else {
      final l = einheiten['${f.gruppe}|${f.niveau}'] ??= [];
      if (!l.contains(f.einheit)) l.add(f.einheit);
      final n = (l.indexOf(f.einheit) ~/ lektionGroesse) + 1;
      unter = 'l$n';
      name = 'Lektion $n';
    }
    final u = (baum[f.gruppe] ??= {})[f.niveau] ??= {};
    (u[unter] ??= (name, <String>[])).$2.add(f.schluessel);
  }
  if (baum.isEmpty) return;
  if (!decks.any((d) => d.id == uebungen)) {
    decks.add(const StandardDeck(
        '$standardDeckPraefix$standardUebungenSchluessel', standardUebungenName,
        ordnung: 1006));
  }
  var g = 0;
  for (final gruppe in festeGruppen.keys) {
    final niveaus = baum[gruppe];
    if (niveaus == null) continue;
    final gid = '$uebungen:$gruppe';
    // Hinter den Niveaus der Wort-Übungen (A1 … C2 = 0 … 5).
    decks.add(StandardDeck(gid, festeGruppen[gruppe]!,
        eltern: uebungen, ordnung: 100 + g++));
    var n = 0;
    for (final niveau in _niveaus) {
      final unterDecks = niveaus[niveau];
      if (unterDecks == null) continue;
      final nid = '$gid:$niveau';
      decks.add(StandardDeck(nid, niveau.toUpperCase(),
          eltern: gid, ordnung: n++));
      var k = 0;
      for (final e in unterDecks.entries) {
        final id = '$nid:${e.key}';
        decks.add(StandardDeck(id, e.value.$1,
            eltern: nid, ordnung: k++, virtuell: true));
        woerter[id] = e.value.$2;
      }
    }
  }
}
