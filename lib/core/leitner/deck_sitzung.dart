// FILE: lib/core/leitner/deck_sitzung.dart
// PHASE: X.4 (2026-11-17) — Leitner wie Anki (docs/zukunft/PHASE_X.md)
// PURPOSE: Was ein Deck HEUTE zu üben hat und wie weit es ist — EINE Stelle
//          für Deck-Seite, Wiederholung und (X.6) Statistik. Rein (ohne
//          Flutter, ohne Datenbank): bekommt Decks, Zuordnungen und den
//          Fortschritt einer Übung, rechnet daraus.
//
// Entscheidungen Lukas (PHASE_X.md):
//   · Nr. 5  — nur Decks mit Wiederholung werden geübt; ein Notizbuch-Deck
//              nie (seine Zähler zeigt es trotzdem);
//   · Nr. 6  — drei Zustände: neu (nie geübt) · lernt · gelernt;
//   · Nr. 11 — Tageslimit NEUER Wörter wie Anki: Standard 50 für ein Deck
//              der obersten Ebene, 10 für jedes Subdeck; ein Limit begrenzt
//              das Deck SAMT allen Subdecks. Beispiel aus der Entscheidung:
//              Deutsch (50) ⟵ A1 (10) ⟵ L1 (10), L2 (10); A2 (10)
//              ⇒ «Deutsch» = 10 aus A1 + 10 aus A2 = 20 · «A1» = 10.
//              Heute schon begonnene neue Wörter zählen gegen das Limit.
//   · Tageslimit FÄLLIGER Wörter (Wiederholungen) — Wunsch Lukas
//     2026-11-30, «wie bei neuen Wörtern»: ohne Eintrag KEINE Grenze (so
//     ändert sich für niemanden etwas); eingestellt begrenzt es das Deck
//     SAMT Subdecks, und das Limit eines Subdecks gilt in jedem Deck darüber
//     mit. Heute schon wiederholte Wörter zählen dagegen. Sind mehr Wörter
//     fällig als erlaubt, kommen die am längsten überfälligen zuerst
//     (Lukas 2026-11-30); der Rest bleibt fällig und kommt an den
//     nächsten Tagen.
//
// Gemischt (Wunsch Lukas 2026-11-22): beim Üben kommen die Wörter
// verschiedener Decks durcheinander, nicht erst alle aus einem Deck und
// dann das nächste —
//   · «alle üben»: die Decks der obersten Ebene abwechselnd;
//   · ein Deck: seine Subdecks abwechselnd (Reißverschluss) — auch beim
//     Auswählen der neuen Wörter unter dem Limit, sonst füllte das erste
//     Subdeck das ganze Limit;
//   · AUSNAHME Decks, die der Reihe nach gelernt werden
//     ([DeckDaten.nacheinander]): Lektionen/Teile der Standard-Decks (dafür
//     gibt es sie — feste Lektionen zu 20 Wörtern) und die Niveaus A1…C2
//     unter «Niveau» (Lukas 2026-11-22: «erst A1 Lektion 1 … bis zur letzten
//     Lektion von C2»);
//   · die Reihenfolge einer Sitzung ist zufällig, aber für einen Tag fest
//     ([_tagesRang]) — ein neu berechneter Stapel springt nicht.
// Ein Wort in mehreren Decks wird überall nur einmal gezählt und geübt.
import 'deck_baum.dart';
import 'leitner_regeln.dart';

/// Was die Rechnung von einem Deck braucht.
class DeckDaten {
  const DeckDaten({
    required this.id,
    this.eltern,
    this.modus = deckModusNotiz,
    this.neuProTag,
    this.wiederholungProTag,
    this.nacheinander = false,
  });

  final String id;
  final String? eltern;
  final String modus;
  final int? neuProTag;

  /// Höchstens so viele fällige Wörter pro Tag (samt Subdecks); null =
  /// ohne Grenze.
  final int? wiederholungProTag;

  /// Wird mit seinen Geschwistern der Reihe nach gelernt, nicht gemischt
  /// (Lektion/Teil eines Standard-Decks, Niveau A1…C2).
  final bool nacheinander;

  bool get wiederholen => modus == deckModusWiederholen;
}

/// Zahlen eines Decks samt Subdecks.
class DeckZaehler {
  const DeckZaehler({
    this.woerter = 0,
    this.neu = 0,
    this.lernt = 0,
    this.gelernt = 0,
    this.faellig = 0,
    this.neuHeute = 0,
  });

  /// Alle Wörter (jedes einmal), auch aus Notizbuch-Decks.
  final int woerter;
  final int neu;
  final int lernt;
  final int gelernt;

  /// Heute fällige Wörter in Lernphase (nur Decks mit Wiederholung) — nach
  /// dem Tageslimit für Wiederholungen.
  final int faellig;

  /// Neue Wörter, die heute noch dran sind (nach dem Tageslimit).
  final int neuHeute;

  /// Heute zu üben.
  int get heute => faellig + neuHeute;

  /// Anteil gelernt (0–1); leeres Deck ⇒ 0.
  double get anteilGelernt => woerter == 0 ? 0 : gelernt / woerter;
}

/// Tageslimit eines Decks: eigenes oder Standard (oberste Ebene 50,
/// Subdeck 10). [obersteEbene] = das Deck hat kein (vorhandenes) Eltern-Deck.
int deckLimit(DeckDaten d, {required bool obersteEbene}) =>
    d.neuProTag ?? (obersteEbene ? neuProTagDeck : neuProTagSubdeck);

bool _gleicherTag(DateTime a, DateTime b) {
  final x = a.toLocal(), y = b.toLocal();
  return x.year == y.year && x.month == y.month && x.day == y.day;
}

class DeckRechner {
  DeckRechner({
    required List<DeckDaten> decks,
    required Map<String, List<String>> woerterJeDeck,
    required Map<String, LeitnerStand> fortschritt,
    required DateTime jetzt,
  })  : _fortschritt = fortschritt,
        _jetzt = jetzt {
    for (final d in decks) {
      _decks[d.id] = d;
    }
    // Kinder aus dem BAUM (deck_baum.dart bricht Kreise auf, fehlende
    // Eltern ⇒ oberste Ebene) — so kann keine Rechnung im Kreis laufen.
    _baum = deckBaum<DeckDaten>(decks,
        id: (d) => d.id, eltern: (d) => d.eltern);
    final pfad = <String>[];
    for (final k in _baum) {
      pfad.length = k.tiefe;
      (_kinder[k.tiefe == 0 ? null : pfad.last] ??= []).add(k.deck.id);
      pfad.add(k.deck.id);
    }
    woerterJeDeck.forEach((k, v) => _woerter[k] = v);
  }

  final Map<String, DeckDaten> _decks = {};
  final Map<String?, List<String>> _kinder = {};
  final Map<String, List<String>> _woerter = {};
  final Map<String, LeitnerStand> _fortschritt;
  final DateTime _jetzt;
  late final List<DeckKnoten<DeckDaten>> _baum;

  final Map<String, List<String>> _schlangeCache = {};
  final Map<String, List<String>> _faelligCache = {};
  final Map<String, bool> _hatWiederholLimitCache = {};

  /// Decks in Baum-Reihenfolge.
  List<DeckKnoten<DeckDaten>> get baum => _baum;

  bool _obersteEbene(String id) => (_kinder[null] ?? const []).contains(id);

  // ── Teilbäume, gemerkt (X.4b: mit Lektionen ~2.800 Decks) ──────────────

  final Map<String, List<String>> _woerterCache = {};
  final Map<String, List<String>> _wiederholWoerterCache = {};
  final Map<String, bool> _hatWiederholungCache = {};

  /// Wörter eines Teilbaums, jedes einmal, in Baum-Reihenfolge.
  List<String> _woerterVon(String id, {bool nurWiederholen = false}) {
    final cache = nurWiederholen ? _wiederholWoerterCache : _woerterCache;
    return cache[id] ??= () {
      final gesehen = <String>{};
      final d = _decks[id];
      return [
        if (d != null && (!nurWiederholen || d.wiederholen))
          for (final w in _woerter[id] ?? const <String>[])
            if (gesehen.add(w)) w,
        for (final k in _kinder[id] ?? const <String>[])
          for (final w in _woerterVon(k, nurWiederholen: nurWiederholen))
            if (gesehen.add(w)) w,
      ];
    }();
  }

  /// Gibt es im Teilbaum ein Deck mit Wiederholung?
  bool _hatWiederholung(String id) => _hatWiederholungCache[id] ??=
      (_decks[id]?.wiederholen ?? false) ||
          (_kinder[id] ?? const <String>[]).any(_hatWiederholung);

  bool _faellig(String w) {
    final s = _fortschritt[w];
    return s != null && !s.gelernt && istFaellig(s, _jetzt);
  }

  bool _neu(String w) => _fortschritt[w] == null;

  /// Heute schon WIEDERHOLT (nicht zum ersten Mal geübt) — zählt gegen das
  /// Tageslimit für Wiederholungen.
  bool _heuteWiederholt(String w) {
    final letzte = _fortschritt[w]?.letzteWiederholung;
    return letzte != null &&
        _gleicherTag(letzte, _jetzt) &&
        !_heuteBegonnen(w);
  }

  /// Hat ein Deck im Teilbaum ein Limit für Wiederholungen?
  bool _hatWiederholLimit(String id) => _hatWiederholLimitCache[id] ??=
      _decks[id]?.wiederholungProTag != null ||
          (_kinder[id] ?? const <String>[]).any(_hatWiederholLimit);

  /// Am längsten überfällig zuerst (ohne Termin = sofort); gleich ⇒ fest
  /// für den Tag gemischt.
  int _frueherFaellig(String a, String b) {
    final ta = _fortschritt[a]?.naechsteWiederholung;
    final tb = _fortschritt[b]?.naechsteWiederholung;
    if (ta != tb) {
      if (ta == null) return -1;
      if (tb == null) return 1;
      final c = ta.compareTo(tb);
      if (c != 0) return c;
    }
    return _tagesRang(a).compareTo(_tagesRang(b));
  }

  /// Fällige Wörter, die heute aus [id] (samt Subdecks) dran sind — nach
  /// dem Tageslimit für Wiederholungen dieses Decks und aller Decks darunter.
  List<String> faelligeHeute(String id) => _faelligCache[id] ??= () {
        final d = _decks[id];
        if (d == null || !_hatWiederholung(id)) return const <String>[];
        // Kein Limit im ganzen Teilbaum ⇒ einfach alle fälligen (wie vor
        // dem 2026-11-30).
        if (!_hatWiederholLimit(id)) {
          return _woerterVon(id, nurWiederholen: true)
              .where(_faellig)
              .toList();
        }
        final gesehen = <String>{};
        final alle = <String>[
          if (d.wiederholen)
            for (final w in _woerter[id] ?? const <String>[])
              if (_faellig(w) && gesehen.add(w)) w,
          for (final k in _kinder[id] ?? const <String>[])
            for (final w in faelligeHeute(k))
              if (gesehen.add(w)) w,
        ];
        final limit = d.wiederholungProTag;
        if (limit == null) return alle;
        final frei = limit -
            _woerterVon(id, nurWiederholen: true)
                .where(_heuteWiederholt)
                .length;
        if (frei <= 0) return const <String>[];
        if (alle.length <= frei) return alle;
        return (alle..sort(_frueherFaellig)).take(frei).toList();
      }();

  bool _heuteBegonnen(String w) {
    final erste = _fortschritt[w]?.ersteWiederholung;
    return erste != null && _gleicherTag(erste, _jetzt);
  }

  /// Neue Wörter, die heute aus [id] (samt Subdecks) dran sind — nach den
  /// Limits dieses Decks und aller Decks darunter (Regel von Anki).
  List<String> neueHeute(String id) => _neue(id, eigenesLimit: true);

  /// [eigenesLimit] = false: das Deck wird als Teil einer Reihe
  /// ([DeckDaten.nacheinander]) über sein Eltern-Deck geübt und hat KEIN
  /// selbst eingestelltes Limit ⇒ es gilt nur das Limit des Eltern-Decks
  /// (Fehler gemeldet von Lukas 2026-11-22: stellte er «A1» von 10 auf 15,
  /// kam kein neues Wort mehr, weil Lektion 1 mit ihrem Standard-Limit 10
  /// schon voll war und die Reihe dort anhielt).
  List<String> _neue(String id, {required bool eigenesLimit}) =>
      _schlangeCache['$id|$eigenesLimit'] ??= () {
        final d = _decks[id];
        if (d == null || !_hatWiederholung(id)) return const <String>[];
        final begonnen = _woerterVon(id, nurWiederholen: true)
            .where(_heuteBegonnen)
            .length;
        final frei = eigenesLimit
            ? deckLimit(d, obersteEbene: _obersteEbene(id)) - begonnen
            : 1 << 30;
        if (frei <= 0) return const <String>[];
        final gesehen = <String>{};
        final kandidaten = <String>[];
        void dazu(String w) {
          if (kandidaten.length < frei && gesehen.add(w)) kandidaten.add(w);
        }

        final kinder = _kinder[id] ?? const <String>[];
        final eigene = [
          if (d.wiederholen)
            for (final w in _woerter[id] ?? const <String>[])
              if (_neu(w)) w,
        ];
        if (kinder.isNotEmpty &&
            kinder.every((k) => _decks[k]!.nacheinander)) {
          // Der Reihe nach (Lektion 1, 2 … · A1, A2 … C2): das nächste
          // Geschwister erst, wenn im vorigen KEIN neues Wort mehr übrig ist
          // — auch wenn dessen eigenes Limit für heute erreicht ist (sonst
          // kämen täglich je 10 aus A1, A2, … statt erst ganz A1).
          // Ein Glied der Reihe ohne eigenes Limit begrenzt nicht — sonst
          // hielte z. B. Lektion 1 (Standard 10 von 20 Wörtern) das ganze
          // Eltern-Deck an; ein von Hand eingestelltes Limit gilt weiter.
          eigene.forEach(dazu);
          for (final k in kinder) {
            if (kandidaten.length >= frei) break;
            final heute =
                _neue(k, eigenesLimit: _decks[k]!.neuProTag != null);
            heute.forEach(dazu);
            final uebrig = _woerterVon(k, nurWiederholen: true).where(_neu);
            if (uebrig.length > heute.length) break;
          }
        } else {
          // Subdecks abwechselnd (Wunsch Lukas 2026-11-22).
          _reissverschluss([eigene, for (final k in kinder) neueHeute(k)])
              .forEach(dazu);
        }
        return kandidaten;
      }();

  /// Abwechselnd aus jeder Liste eines: [a1, b1, c1, a2, b2, …].
  static List<String> _reissverschluss(List<List<String>> listen) {
    final aus = <String>[];
    for (var i = 0;; i++) {
      var noch = false;
      for (final l in listen) {
        if (i < l.length) {
          aus.add(l[i]);
          noch = true;
        }
      }
      if (!noch) return aus;
    }
  }

  /// Zufälliger, aber für einen Tag fester Rang eines Worts (FNV-1a über
  /// Datum + id): ordnet eine Sitzung durcheinander, ohne dass sich die
  /// Reihenfolge innerhalb eines Tages ändert.
  int _tagesRang(String w) {
    final t = _jetzt.toLocal();
    var h = 0x811c9dc5;
    for (final c in '${t.year}-${t.month}-${t.day}|$w'.codeUnits) {
      h = ((h ^ c) * 0x01000193) & 0xffffffff;
    }
    // Endmischung (MurmurHash3 fmix32): sonst bleiben Wörter mit gleichem
    // Anfang (aus demselben Deck) beieinander.
    h ^= h >> 16;
    h = (h * 0x85ebca6b) & 0xffffffff;
    h ^= h >> 13;
    h = (h * 0xc2b2ae35) & 0xffffffff;
    h ^= h >> 16;
    return h;
  }

  /// Das Deck der obersten Ebene, zu dem [id] gehört (das «Mutter-Deck»);
  /// [id] selbst, wenn es oben steht. Unbekannt ⇒ null.
  String? obersteVon(String id) {
    final pfad = <String>[];
    for (final k in _baum) {
      pfad.length = k.tiefe;
      pfad.add(k.deck.id);
      if (k.deck.id == id) return pfad.first;
    }
    return null;
  }

  /// Decks der obersten Ebene.
  List<String> get obersteDecks => List.unmodifiable(_kinder[null] ?? const []);

  /// Wie viele Wörter von [id] (samt Subdecks, nur Decks mit Wiederholung)
  /// heute ZUM ERSTEN MAL geübt wurden — für das Gesamtlimit aller Übungen
  /// (core/leitner/uebungen_gesamt.dart).
  int heuteBegonnenZahl(String id) =>
      _woerterVon(id, nurWiederholen: true).where(_heuteBegonnen).length;

  /// Wie viele Wörter von [id] (samt Subdecks) heute WIEDERHOLT wurden.
  int heuteWiederholtZahl(String id) =>
      _woerterVon(id, nurWiederholen: true).where(_heuteWiederholt).length;

  /// ALLE Wörter von [id] samt Subdecks — ohne Limit, ohne Fälligkeit und
  /// unabhängig vom Modus (Notiz/Wiederholen). Für die freie Übung in
  /// Auswendiglernen (Lukas 2026-12-07): dort gibt es keine Obergrenze.
  List<String> alleWoerter(String id) => List.unmodifiable(_woerterVon(id));

  /// Heute zu übende Wörter von [id] samt Subdecks — fällige und neue,
  /// gemischt (fest für den Tag).
  List<String> sitzung(String id) =>
      _sitzung(faelligeHeute(id), neueHeute(id));

  /// Heute zu übende Wörter aller Decks (jedes Deck der obersten Ebene mit
  /// seinem Limit).
  List<String> sitzungAlle() {
    final gesehen = <String>{};
    final oben = _kinder[null] ?? const <String>[];
    final faellige = [
      for (final r in oben)
        for (final w in faelligeHeute(r))
          if (gesehen.add(w)) w,
    ];
    return _sitzung(faellige, [
      for (final w in _reissverschluss([for (final r in oben) neueHeute(r)]))
        if (gesehen.add(w)) w,
    ]);
  }

  List<String> _sitzung(List<String> faellige, List<String> neue) {
    // Fällige und neue, aus allen Decks durcheinander (Lukas 2026-11-22).
    final rang = <String, int>{};
    return [...faellige, ...neue]
      ..sort((a, b) => (rang[a] ??= _tagesRang(a))
          .compareTo(rang[b] ??= _tagesRang(b)));
  }

  /// Zahlen von [id] samt Subdecks.
  DeckZaehler zaehler(String id) {
    final alle = _woerterVon(id);
    var neu = 0, lernt = 0, gelernt = 0;
    for (final w in alle) {
      switch (lernZustand(_fortschritt[w])) {
        case LernZustand.neu:
          neu++;
        case LernZustand.lernt:
          lernt++;
        case LernZustand.gelernt:
          gelernt++;
      }
    }
    return DeckZaehler(
      woerter: alle.length,
      neu: neu,
      lernt: lernt,
      gelernt: gelernt,
      faellig: faelligeHeute(id).length,
      neuHeute: neueHeute(id).length,
    );
  }
}
