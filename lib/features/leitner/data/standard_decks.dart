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

final _virtuell =
    RegExp(r'^std:[^:]+:[^:]+:[lt]\d+$|^std:uebungen:[^:]+:.+$');

/// Lektion oder Teil eines Standard-Decks, oder ein Deck-Ordner unter
/// «Übungen › Niveau» — ohne Zeile in der Datenbank, solange der Nutzer
/// nichts daran ändert.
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

/// «Übungen» — EINE Sammlung Übungen, im Leitner UND in Prüfungen::Übungen
/// in denselben Ordnern: immer zuerst das Niveau, darin die Bereiche (feste
/// Regel Lukas 2026-12-22 und 2026-12-25,
/// docs/zukunft/STRUKTUR_GRAMMATIK_UEBUNGEN.md):
///   Übungen › A1 … C2                           (genau diese sechs Ordner)
///     › Grammatik › <Ordner> › Lektion n · <Titel>
///                                               (Ordner und Nummer wie im
///                                                Bereich Grammatik)
///     › Auswendiglernen › <Deck> A2 › Lektion n (Wort-Übungen des Decks)
///                       › <Deck> A2 › Quiz · Lektion n (feste Übungen)
///     › Wörter › Verben mit Präfix › Lektion n  (Karten ohne Deck, nach
///                                               Gruppe: [uebungenWortGruppen])
/// Später dazu: Prüfungsübungen je Anbieter (ÖSD, Goethe …).
/// Hat ein Deck Übungen auf mehreren Niveaus, hat es in jedem Niveau einen
/// eigenen Ordner, und das Niveau steht im Namen; sonst nur den Namen (die
/// Prüfungs-Decks: [uebungenPruefungsDecks]). Eine
/// Karte, die zu zwei Decks gehört, liegt in beiden Ordnern (ein
/// Fortschritt). Geübt werden hier NUR Übungen, nie die Wortkarte
/// («Bedeutung») — leitner_controller.dart. Der Katalog
/// (pruefungen/data/uebungen_katalog.dart) liest die Lektionen hier ab.
/// Die ids der Ordner sind älter als die Bereiche und bleiben, damit die
/// Einstellungen der Nutzer gültig bleiben: `…:a2:<deck>` liegt unter
/// `…:a2:auswendiglernen`, «Wörter» hat die id `…:a2:weitere` und seine
/// Gruppen `…:a2:weitere_praefix` ….
const standardUebungenName = 'Übungen';
const standardUebungenSchluessel = 'uebungen';

/// Bereich «Wörter»: Übungskarten, die in keinem Deck (Buch) liegen.
const uebungenOhneDeck = 'weitere';
const uebungenOhneDeckName = 'Wörter';

/// Gruppen im Bereich «Wörter» (Struktur Stufe 4, 2026-12-27; Lukas: «تا جای
/// ممکن در لایتنر پوشه بندی باشه که همه چی قاطی نشه»): Ordner, Name und
/// die Familien der Übungsarten (`trenn_art` ⇒ `trenn`). Eine Karte liegt in
/// der ersten Gruppe, die passt. Der letzte Ordner fängt jede neue Familie
/// auf — keine Übung geht verloren; der Wächter (test/leitner_ordner_test.dart)
/// meldet, wenn dort etwas liegt und eine eigene Gruppe fehlt.
const uebungenWortGruppen = <String, ({String name, Set<String> familien})>{
  '${uebungenOhneDeck}_praefix': (
    name: standardPraefixName,
    familien: {'trenn', 'trenn2'},
  ),
  '${uebungenOhneDeck}_praeposition': (
    name: 'Wörter mit Präposition',
    familien: {'praep', 'familie', 'nva', 'vp'},
  ),
  '${uebungenOhneDeck}_kasus': (
    name: 'Verben mit Dativ und Akkusativ',
    familien: {'kasus', 'da', 'stammformen'},
  ),
  uebungenWortGruppeRest: (name: 'Weitere Übungen', familien: {}),
};
const uebungenWortGruppeRest = '${uebungenOhneDeck}_rest';

/// Gruppe einer Karte ohne Deck nach ihren Übungsarten.
String uebungenWortGruppe(Iterable<String> arten) {
  final familien = {for (final a in arten) a.split('_').first};
  for (final MapEntry(:key, :value) in uebungenWortGruppen.entries) {
    if (value.familien.any(familien.contains)) return key;
  }
  return uebungenWortGruppeRest;
}

/// Bereich «Auswendiglernen»: die Decks eines Niveaus.
const uebungenAuswendig = 'auswendiglernen';
const uebungenAuswendigName = 'Auswendiglernen';

/// Prüfungs-Decks: in ihrem eigenen Niveau heißt der Ordner kurz «ÖSD
/// Redemittel» (Lukas 2026-12-25 — nicht nur «ÖSD», so heißen später die
/// Prüfungsübungen); einzelne Karten anderer Niveaus liegen dort unter dem
/// vollen Deck-Namen («Goethe B2 Redemittel»).
const uebungenPruefungsDecks = <String, ({String niveau, String name})>{
  'redemittel_goethe_b2': (niveau: 'b2', name: 'Goethe Redemittel'),
  'redemittel_oesd_b2': (niveau: 'b2', name: 'ÖSD Redemittel'),
  'redemittel_oesd_c1': (niveau: 'c1', name: 'ÖSD Redemittel'),
};

/// Name des Ordners eines Decks im Niveau [niveau]; [mehrere] = das Deck hat
/// Übungen auf mehreren Niveaus.
String uebungenDeckOrdnerName(String deck, String name, String niveau,
    {required bool mehrere}) {
  final p = uebungenPruefungsDecks[deck];
  if (p != null) return p.niveau == niveau ? p.name : name;
  return mehrere ? '$name ${niveau.toUpperCase()}' : name;
}

/// id eines Grammatik-Ordners («Reflexive Verben») unter `…:a2:grammatik`.
/// Die Lektionen darin behalten ihre alte id (`…:a2:grammatik:<slug>`).
String uebungenGrammatikOrdnerId(String eltern, String ordner) =>
    '$eltern:ordner-$ordner';

/// «Lektion 3 · Nebensätze» — Ordner einer Grammatik-Lektion.
String uebungenGrammatikOrdnerName(int nummer, String titel) =>
    nummer > 0 ? 'Lektion $nummer · $titel' : titel;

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
  const StandardDecks(this.decks, this.woerter,
      [this.gruppen = const {}, this.uebungenJeNiveau = const {}]);

  /// In Baum-Reihenfolge: Gruppen («Niveau»), ihre Decks («A1»), darunter
  /// Teile und Lektionen (virtuell).
  final List<StandardDeck> decks;

  /// Lektion → ihre Wörter (Text-ids). Nur Lektionen haben Wörter; ein Deck
  /// darüber hat die seiner Lektionen.
  final Map<String, List<String>> woerter;

  /// Wort → Decks wie «A1», «Nomen», in denen es aus seinen Daten liegt
  /// (für den festen Haken in der Deck-Auswahl).
  final Map<String, Set<String>> gruppen;

  /// Niveau (a1 … c2) → alle Karten mit Übung in der festen Reihenfolge —
  /// so lagen sie bis 2026-12-22 zu je 20 in «Übungen › Niveau › Lektion».
  /// Nur für das Umräumen alter Einstellungen (uebungen_umzug.dart).
  final Map<String, List<String>> uebungenJeNiveau;

  /// Alle Wörter von [deck] samt seiner Teile und Lektionen, in Reihenfolge —
  /// allein aus den Daten, also auch ohne dass der Leitner je offen war.
  List<String> alleWoerter(String deck) => {
        for (final MapEntry(:key, :value) in woerter.entries)
          if (key == deck || key.startsWith('$deck:')) ...value,
      }.toList();

  static const leer = StandardDecks([], {});
}

/// Rechnet Standard-Decks und ihre Wörter aus.
///
/// [karten] = Einträge des Wortindex (`id`, `wortart`, `niveau`, `berufe`);
/// [altWoerter] = Wörter der Tabelle `Words`; [buecher] = VOX-Bücher.
/// Ein Subdeck ohne Wörter wird nicht angelegt — es entsteht von selbst,
/// sobald es Wörter hat. Ein Eltern-Deck gibt es, wenn es ein Subdeck gibt.
/// [mitUebung] = Karte → ihre Übungsarten (uebung_tabelle.dart).
StandardDecks standardDecksBerechnen({
  required Iterable<Map<String, dynamic>> karten,
  required Iterable<StandardAltwort> altWoerter,
  required Iterable<StandardBuch> buecher,
  Map<String, int> reihenfolge = const {},
  Map<String, List<String>> mitUebung = const {},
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
    if (_niveaus.contains(niveau) && mitUebung.containsKey(id)) {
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
  final uebungenJeNiveau = <String, List<String>>{};
  final uebungenWurzel = '$standardDeckPraefix$standardUebungenSchluessel';

  /// Teilt [geordnet] in Lektionen (und Teile) unter dem Deck [deckId].
  void lektionenAnlegen(String deckId, List<String> geordnet) {
    final anzahl = (geordnet.length + lektionGroesse - 1) ~/ lektionGroesse;
    final mitTeilen = anzahl > lektionenJeTeil;
    for (var l = 0; l < anzahl; l++) {
      String eltern = deckId;
      if (mitTeilen) {
        final t = l ~/ lektionenJeTeil;
        eltern = '$deckId:t${t + 1}';
        if (l % lektionenJeTeil == 0) {
          final bis = (t + 1) * lektionenJeTeil > anzahl
              ? anzahl
              : (t + 1) * lektionenJeTeil;
          mitLektionen.add(StandardDeck(
              eltern, 'Teil ${t + 1} (Lektion ${l + 1}–$bis)',
              eltern: deckId, ordnung: t, virtuell: true));
        }
      }
      final id = '$deckId:l${l + 1}';
      mitLektionen.add(StandardDeck(id, 'Lektion ${l + 1}',
          eltern: eltern, ordnung: l, virtuell: true));
      lektionWoerter[id] = geordnet.sublist(
          l * lektionGroesse,
          (l + 1) * lektionGroesse > geordnet.length
              ? geordnet.length
              : (l + 1) * lektionGroesse);
    }
  }

  for (final d in decks) {
    // «Übungen» hat eigene Ordner (Niveau › Deck › Lektion) — unten.
    if (d.id == uebungenWurzel) continue;
    if (!istUebungenDeck(d.id)) mitLektionen.add(d);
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
    if (istUebungenDeck(d.id)) {
      uebungenJeNiveau[d.id.substring(uebungenWurzel.length + 1)] = geordnet;
    } else {
      lektionenAnlegen(d.id, geordnet);
    }
  }
  _uebungenOrdner(
    jeNiveau: uebungenJeNiveau,
    buecher: [
      for (final b in buecher)
        (
          id: b.id,
          name: b.name,
          woerter: woerter['${standardDeckPraefix}buch:${b.id}'] ?? const [],
        ),
    ],
    feste: feste,
    arten: mitUebung,
    decks: mitLektionen,
    woerter: lektionWoerter,
    lektionen: lektionenAnlegen,
  );
  return StandardDecks(mitLektionen, lektionWoerter, gruppen, uebungenJeNiveau);
}

/// Baut «Übungen › Niveau › Bereich › Deck › Lektion» (Regel:
/// [standardUebungenName]).
/// Wurzel und Niveaus sind echte Decks (Zeile in der Datenbank), alles
/// darunter virtuell und «erben»: stellt der Nutzer A2 auf Wiederholung,
/// zählen alle Decks von A2.
void _uebungenOrdner({
  required Map<String, List<String>> jeNiveau,
  required List<StandardBuch> buecher,
  required Iterable<FesteUebungEingabe> feste,
  required Map<String, List<String>> arten,
  required List<StandardDeck> decks,
  required Map<String, List<String>> woerter,
  required void Function(String deckId, List<String> geordnet) lektionen,
}) {
  const wurzel = '$standardDeckPraefix$standardUebungenSchluessel';
  // Feste Übungen: Niveau → Gruppe → Unter-Deck (Schlüssel, Name) → Übungen.
  // Grammatik: ein Unter-Deck je Grammatik-Lektion; Deck-Quiz: 20 Einträge
  // des Decks je Lektion.
  final buchIds = {for (final b in buecher) b.id};
  final fest = <String, Map<String, Map<String, (String, List<String>)>>>{};
  final einheiten = <String, Map<String, int>>{};
  final gesehen = <String>{};
  // Grammatik-Lektion (slug) → ihr Ordner; '' = keiner.
  final ordnerVon = <String, ({String id, String name})>{};
  // Grammatik in der Reihenfolge des Katalogs.
  for (final f in festeGeordnet(feste)) {
    if (!festeGruppen.containsKey(f.gruppe) ||
        !_niveaus.contains(f.niveau) ||
        !gesehen.add(f.schluessel)) {
      continue;
    }
    final String unter;
    final String name;
    if (f.gruppe == festeGruppeGrammatik) {
      unter = f.unter;
      ordnerVon[unter] = (id: f.ordner, name: f.ordnerName);
      name = uebungenGrammatikOrdnerName(
          f.nummer, f.unterName.isEmpty ? f.unter : f.unterName);
    } else {
      final e = einheiten['${f.gruppe}|${f.niveau}'] ??= {};
      final n = e.putIfAbsent(f.einheit, () => e.length) ~/ lektionGroesse + 1;
      unter = 'q$n';
      // Hat das Deck auch Wort-Übungen, heißen seine festen Übungen «Quiz».
      name = buchIds.contains(f.gruppe) ? 'Quiz · Lektion $n' : 'Lektion $n';
    }
    final g = (fest[f.niveau] ??= {})[f.gruppe] ??= {};
    (g[unter] ??= (name, <String>[])).$2.add(f.schluessel);
  }

  // Wort-Übungen: Niveau → Deck → Karten (Reihenfolge des Decks).
  final wort = <String, Map<String, List<String>>>{};
  for (final MapEntry(key: n, value: alle) in jeNiveau.entries) {
    final hier = alle.toSet();
    final verteilt = <String>{};
    final m = wort[n] = {};
    for (final b in buecher) {
      final l = [for (final w in b.woerter) if (hier.contains(w)) w];
      if (l.isEmpty) continue;
      m[b.id] = l;
      verteilt.addAll(l);
    }
    for (final w in alle) {
      if (verteilt.contains(w)) continue;
      (m[uebungenWortGruppe(arten[w] ?? const [])] ??= []).add(w);
    }
  }
  if (wort.isEmpty && fest.isEmpty) return;

  // Bereiche in einem Niveau: Grammatik · Auswendiglernen (Decks: Bücher,
  // dann übrige Quiz) · Wörter.
  final deckNamen = <String, String>{
    for (final b in buecher) b.id: b.name,
    for (final MapEntry(:key, :value) in festeGruppen.entries)
      if (key != festeGruppeGrammatik && !buchIds.contains(key)) key: value,
  };
  bool gibtEs(String n, String thema) =>
      (wort[n]?.containsKey(thema) ?? false) ||
      (fest[n]?.containsKey(thema) ?? false);
  StandardDeck ordner(String id, String name, String eltern, int ordnung) =>
      StandardDeck(id, name, eltern: eltern, ordnung: ordnung, virtuell: true);

  final grammatikOrdner = <String>{};

  /// Inhalt eines Ordners: Lektionen der Wort-Übungen, dahinter die festen.
  void inhalt(String id, String n, String thema) {
    if (wort[n]?[thema] case final l?) lektionen(id, l);
    var q = 0;
    for (final e
        in (fest[n]?[thema] ?? const <String, (String, List<String>)>{})
            .entries) {
      final fid = '$id:${e.key}';
      var eltern = id;
      if (thema == festeGruppeGrammatik) {
        final o = ordnerVon[e.key]!;
        if (o.id.isNotEmpty) {
          eltern = uebungenGrammatikOrdnerId(id, o.id);
          if (grammatikOrdner.add(eltern)) {
            decks.add(ordner(eltern, o.name, id, 1000 + q++));
          }
        }
      }
      // Hinter Teilen und Lektionen des Decks.
      decks.add(ordner(fid, e.value.$1, eltern, 1000 + q++));
      woerter[fid] = e.value.$2;
    }
  }

  decks.add(const StandardDeck(wurzel, standardUebungenName, ordnung: 1006));
  for (final (i, n) in _niveaus.indexed) {
    final hier = [for (final d in deckNamen.keys) if (gibtEs(n, d)) d];
    final grammatik = gibtEs(n, festeGruppeGrammatik);
    final rest = [for (final g in uebungenWortGruppen.keys) if (gibtEs(n, g)) g];
    if (hier.isEmpty && !grammatik && rest.isEmpty) continue;
    final nid = '$wurzel:$n';
    decks.add(StandardDeck(nid, n.toUpperCase(), eltern: wurzel, ordnung: i));
    if (grammatik) {
      const g = festeGruppeGrammatik;
      decks.add(ordner('$nid:$g', festeGruppen[g]!, nid, 0));
      inhalt('$nid:$g', n, g);
    }
    if (hier.isNotEmpty) {
      final aid = '$nid:$uebungenAuswendig';
      decks.add(ordner(aid, uebungenAuswendigName, nid, 1));
      for (final (k, d) in hier.indexed) {
        final mehrere = _niveaus.where((x) => gibtEs(x, d)).length > 1;
        decks.add(ordner(
            '$nid:$d',
            uebungenDeckOrdnerName(d, deckNamen[d]!, n, mehrere: mehrere),
            aid,
            k));
        inhalt('$nid:$d', n, d);
      }
    }
    if (rest.isNotEmpty) {
      final wid = '$nid:$uebungenOhneDeck';
      decks.add(ordner(wid, uebungenOhneDeckName, nid, 9));
      for (final (k, g) in rest.indexed) {
        decks.add(ordner('$nid:$g', uebungenWortGruppen[g]!.name, wid, k));
        inhalt('$nid:$g', n, g);
      }
    }
  }
}
