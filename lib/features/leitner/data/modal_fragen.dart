// FILE: lib/features/leitner/data/modal_fragen.dart
// PHASE: Wortschatz ۴ی — Deck ⑦ Modalverben
//        (Lukas 2026-12-14, Plan in docs/zukunft/UEBUNGEN.md ۴ی)
// PURPOSE: Die sechs Übungen des Decks, nur aus Index-Daten (Prinzip 7):
//          · modal_wahl        Satzkarte, das Modalverb als Lücke, Auswahl
//                              aus anderen Modalverben in derselben Person
//                              und Zeit («Ich ___ heute arbeiten.» ⇒ muss)
//          · modal_konjugation «dürfen ⇒ du ___ (Präsens)» ⇒ darfst (getippt)
//          · modal_bedeutung   zwei Antworten: nicht müssen ↔ nicht dürfen
//                              (nur verneinte Sätze dieser beiden; müssen ↔
//                              sollen nicht: auf Persisch beide «باید» ⇒
//                              die Übersetzung entschiede nicht)
//          · modal_stellung    Satzklammer: Modalverb (bzw. «haben») und
//                              Infinitiv(e) als Bausteine in die Lücken
//          · modal_perfekt     Perfekt mit zwei Infinitiven: das letzte Wort
//                              getippt («… nicht kommen ___» ⇒ können)
//          · modal_hoeflich    Konjunktiv II im Satz getippt
//                              («___ Sie das Fenster … (können, Konjunktiv II)»)
//          Daten: Index-Feld `modal` (vokabModalEintrag — nur Karten der
//          Deck-Zeilen) und die Satzkarten des Decks (deck «modalverben»,
//          Regel 29). Die Deck-Zeile «möchten» ist die Karte verb_moegen_2:
//          ihr Name kommt aus ihren Satzkarten («wort»), ihr Präsens ist der
//          Konjunktiv II von mögen, ein eigenes Präteritum hat sie nicht.
//          Fehlt etwas oder ist die Antwort schon in der Frage ⇒ keine Frage
//          (Regel 3). Jede Übung eigener Stand (Prinzip 6).
//          Rein — test/modal_fragen_test.dart.
import 'dart:math';

import '../../vokabular/data/vokab_schema.dart' show vokabId;
import 'uebung_fragen.dart';

const uebungModalWahl = 'modal_wahl';
const uebungModalKonjugation = 'modal_konjugation';
const uebungModalBedeutung = 'modal_bedeutung';
const uebungModalStellung = 'modal_stellung';
const uebungModalPerfekt = 'modal_perfekt';
const uebungModalHoeflich = 'modal_hoeflich';

const uebungenModal = {
  uebungModalWahl,
  uebungModalKonjugation,
  uebungModalBedeutung,
  uebungModalStellung,
  uebungModalPerfekt,
  uebungModalHoeflich,
};

const _zeiten = ['praesens', 'praeteritum', 'konjunktiv2'];
const _personen = ['ich', 'du', 'er_sie_es', 'wir', 'ihr', 'sie_Sie'];
const _personName = {
  'ich': 'ich',
  'du': 'du',
  'er_sie_es': 'er/sie/es',
  'wir': 'wir',
  'ihr': 'ihr',
  'sie_Sie': 'sie/Sie',
};
const _zeitName = {
  'praesens': 'Präsens',
  'praeteritum': 'Präteritum',
  'konjunktiv2': 'Konjunktiv II',
};

/// Formen von «haben» vor dem doppelten Infinitiv (Perfekt/Plusquamperfekt).
const _haben = {
  'habe', 'hast', 'hat', 'haben', 'habt',
  'hatte', 'hattest', 'hatten', 'hattet',
};

typedef _Tabellen = Map<String, Map<String, String>>;

/// Index-Feld `modal` ⇒ Infinitiv der Karte + Tabellen (Zeit ⇒ Person ⇒ Form).
({String infinitiv, _Tabellen tabellen})? _m(Map<String, dynamic>? e) {
  final m = e?['modal'];
  if (m is! Map || m['infinitiv'] is! String) return null;
  final t = <String, Map<String, String>>{};
  for (final z in _zeiten) {
    final roh = m[z];
    if (roh is! Map) return null;
    final tab = <String, String>{};
    for (final p in _personen) {
      final f = roh[p];
      if (f is! String || f.isEmpty) return null;
      tab[p] = f;
    }
    t[z] = tab;
  }
  return (infinitiv: m['infinitiv'] as String, tabellen: t);
}

// ── Satzkarten des Decks je Wortkarte + alle Deck-Zeilen ───────────────────

final _saetzeCache = Expando<Map<String, List<Map<String, dynamic>>>>();

Map<String, List<Map<String, dynamic>>> _saetze(
  Map<String, Map<String, dynamic>> byId,
) => _saetzeCache[byId] ??= () {
  final aus = <String, List<Map<String, dynamic>>>{};
  final ids = byId.keys.toList()..sort();
  for (final id in ids) {
    final e = byId[id]!;
    final z = e['zusammenfassung'];
    if (z is! Map || z['deck'] != 'modalverben' || z['satz'] is! String) {
      continue;
    }
    final karten = (z['karten'] as List?) ?? const [];
    if (karten.isEmpty) continue;
    aus.putIfAbsent('${karten.first}', () => []).add(e);
  }
  return aus;
}();

typedef _Zeile = ({
  String id,
  String name,
  String infinitiv,
  bool moechten,
  _Tabellen tabellen,
});

/// Deck-Zeile einer Karte: Name aus den Satzkarten («möchten»), sonst der
/// Infinitiv der Karte. «möchten»: Präsens = Konjunktiv II von mögen, kein
/// eigenes Präteritum.
_Zeile? _zeile(
  Map<String, dynamic>? e,
  Map<String, Map<String, dynamic>> byId,
) {
  final m = _m(e);
  if (m == null) return null;
  final s = _saetze(byId)[e!['id']];
  final name = s == null || s.isEmpty
      ? m.infinitiv
      : '${s.first['wort'] ?? m.infinitiv}';
  final moechten = name != m.infinitiv &&
      m.tabellen['konjunktiv2']!.values.contains(name);
  return (
    id: e['id'] as String,
    name: name,
    infinitiv: m.infinitiv,
    moechten: moechten,
    tabellen: moechten
        ? {
            'praesens': m.tabellen['konjunktiv2']!,
            'konjunktiv2': m.tabellen['konjunktiv2']!,
          }
        : m.tabellen,
  );
}

final _zeilenCache = Expando<List<_Zeile>>();

/// Alle Deck-Zeilen (eine je Name, id-Reihenfolge) — Ablenker kommen daher.
List<_Zeile> _alleZeilen(Map<String, Map<String, dynamic>> byId) =>
    _zeilenCache[byId] ??= () {
      final aus = <String, _Zeile>{};
      final ids = byId.keys.toList()..sort();
      for (final id in ids) {
        if (byId[id]!['modal'] is! Map) continue;
        final z = _zeile(byId[id], byId);
        if (z != null) aus.putIfAbsent(z.name, () => z);
      }
      return aus.values.toList();
    }();

// ── Sätze zerlegen ─────────────────────────────────────────────────────────

final _wortMuster = RegExp(r'\p{L}+', unicode: true);

typedef _Satz = ({
  Map<String, dynamic> karte,
  String satz,
  List<RegExpMatch> woerter,
  Map<String, String> hinweis,
});

List<_Satz> _saetzeVon(
  Map<String, dynamic> e,
  Map<String, Map<String, dynamic>> byId,
) => [
  for (final s in _saetze(byId)[e['id']] ?? const <Map<String, dynamic>>[])
    () {
      final satz = (s['zusammenfassung'] as Map)['satz'] as String;
      final u = (s['uebersetzung'] as Map?) ?? const {};
      String erst(Object? l) => l is List && l.isNotEmpty ? '${l.first}' : '';
      return (
        karte: s,
        satz: satz,
        woerter: _wortMuster.allMatches(satz).toList(),
        hinweis: {'fa': erst(u['fa']), 'en': erst(u['en'])},
      );
    }(),
];

/// Wo steht das Modalverb der Zeile im Satz?
/// · ersatz: letztes Wort = Infinitiv der Zeile, davor «haben» ⇒ Perfekt mit
///   zwei Infinitiven (Index des letzten Worts, Zeit null)
/// · sonst: das erste Wort, das in einer Tabelle der Zeile steht
///   (Präsens vor Präteritum vor Konjunktiv II) — mit Zeit und Person.
typedef _Fund = ({int index, String? zeit, String? person, bool ersatz});

_Fund? _finden(_Satz s, _Zeile z) {
  final w = s.woerter;
  if (w.isEmpty) return null;
  final letzt = w.last[0]!;
  if (!z.moechten &&
      letzt.toLowerCase() == z.infinitiv.toLowerCase() &&
      w.length >= 3 &&
      w.take(w.length - 2).any((x) => _haben.contains(x[0]!.toLowerCase()))) {
    return (index: w.length - 1, zeit: null, person: null, ersatz: true);
  }
  for (var i = 0; i < w.length; i++) {
    final t = w[i][0]!.toLowerCase();
    for (final zeit in _zeiten) {
      final tab = z.tabellen[zeit];
      if (tab == null) continue;
      for (final p in _personen) {
        if (tab[p]!.toLowerCase() == t) {
          return (index: i, zeit: zeit, person: p, ersatz: false);
        }
      }
    }
  }
  return null;
}

/// Kommt [wort] im Satz genau einmal vor (als ganzes Wort)?
bool _einmal(_Satz s, String wort) =>
    s.woerter.where((x) => x[0]!.toLowerCase() == wort.toLowerCase()).length ==
    1;

String _luecke(_Satz s, Iterable<int> indizes) {
  final sortiert = indizes.toList()..sort();
  var satz = s.satz;
  for (final i in sortiert.reversed) {
    final w = s.woerter[i];
    satz = satz.replaceRange(w.start, w.end, '___');
  }
  return satz;
}

String _wieIm(String vorbild, String form) =>
    vorbild.isNotEmpty && vorbild[0] != vorbild[0].toLowerCase()
        ? form[0].toUpperCase() + form.substring(1)
        : form;

/// Form einer anderen Zeile an derselben Stelle (Zeit + Person bzw.
/// Infinitiv beim Perfekt mit zwei Infinitiven) — null, wenn sie fehlt.
String? _gleicheStelle(_Zeile andere, _Fund f) {
  if (f.ersatz) return andere.moechten ? null : andere.infinitiv;
  return andere.tabellen[f.zeit]?[f.person];
}

// ── modal_wahl / modal_bedeutung ───────────────────────────────────────────

/// Paare, die die persische Übersetzung nicht trennt (müssen/sollen beide
/// «باید», wollen/möchten beide «می‌خواهم») — nie Ablenker füreinander.
const _verwechselbar = {
  'müssen': 'sollen',
  'sollen': 'müssen',
  'wollen': 'möchten',
  'möchten': 'wollen',
};

typedef _Wahl = ({String frage, String antwort, List<String> andere,
    Map<String, String> hinweis});

List<_Wahl> _wahlen(
  Map<String, dynamic> e,
  Map<String, Map<String, dynamic>> byId, {
  bool nurPaar = false,
}) {
  final z = _zeile(e, byId);
  if (z == null) return const [];
  final aus = <_Wahl>[];
  for (final s in _saetzeVon(e, byId)) {
    final f = _finden(s, z);
    if (f == null) continue;
    final original = s.woerter[f.index][0]!;
    if (!_einmal(s, original)) continue;
    final Iterable<_Zeile> kandidaten;
    if (nurPaar) {
      final verneint = s.woerter.any((x) {
        final t = x[0]!.toLowerCase();
        return t == 'nicht' || t.startsWith('kein');
      });
      if (!verneint) continue;
      final partner = switch (z.name) {
        'müssen' => 'dürfen',
        'dürfen' => 'müssen',
        _ => null,
      };
      if (partner == null) continue;
      kandidaten = _alleZeilen(byId).where((x) => x.name == partner);
    } else {
      kandidaten = _alleZeilen(byId).where(
        (x) => x.name != z.name && x.name != _verwechselbar[z.name],
      );
    }
    final andere = <String>{
      for (final k in kandidaten)
        if (_gleicheStelle(k, f) case final form?)
          if (form.toLowerCase() != original.toLowerCase())
            _wieIm(original, form),
    }.toList();
    if (andere.isEmpty) continue;
    aus.add((
      frage: _luecke(s, [f.index]),
      antwort: original,
      andere: andere,
      hinweis: s.hinweis,
    ));
  }
  return aus;
}

// ── modal_konjugation ──────────────────────────────────────────────────────

typedef _Konj = ({String zeit, String person, String form});

List<_Konj> _konjugation(
  Map<String, dynamic> e,
  Map<String, Map<String, dynamic>> byId,
) {
  final z = _zeile(e, byId);
  if (z == null) return const [];
  return [
    for (final zeit in const ['praesens', 'praeteritum'])
      if (z.tabellen[zeit] case final tab?)
        for (final p in _personen)
          // wir/sie = Infinitiv ⇒ die Antwort stünde schon in der Frage.
          if (tab[p]!.toLowerCase() != z.name.toLowerCase() &&
              tab[p]!.toLowerCase() != z.infinitiv.toLowerCase())
            (zeit: zeit, person: p, form: tab[p]!),
  ];
}

// ── modal_stellung / modal_perfekt ─────────────────────────────────────────

/// Ist [wort] der Infinitiv eines Verbs mit Karte?
bool _infinitiv(String wort, Map<String, Map<String, dynamic>> byId) =>
    wort == wort.toLowerCase() && byId.containsKey(vokabId('verb', wort));

typedef _Stellung = ({String frage, List<String> teile,
    Map<String, String> hinweis});

List<_Stellung> _stellungen(
  Map<String, dynamic> e,
  Map<String, Map<String, dynamic>> byId,
) {
  final z = _zeile(e, byId);
  if (z == null) return const [];
  final aus = <_Stellung>[];
  for (final s in _saetzeVon(e, byId)) {
    final f = _finden(s, z);
    if (f == null) continue;
    final w = s.woerter;
    final n = w.length;
    final List<int> indizes;
    if (f.ersatz) {
      final hilfs = [
        for (var i = 1; i < n - 2; i++)
          if (_haben.contains(w[i][0]!.toLowerCase())) i,
      ];
      if (hilfs.length != 1 || !_infinitiv(w[n - 2][0]!, byId)) continue;
      indizes = [hilfs.single, n - 2, n - 1];
    } else {
      // Modalverb nicht am Satzanfang (sonst verrät der Großbuchstabe den
      // Platz), Infinitiv am Ende.
      if (f.index == 0 || f.index >= n - 1) continue;
      if (!_infinitiv(w[n - 1][0]!, byId)) continue;
      indizes = [f.index, n - 1];
    }
    final teile = [for (final i in indizes) w[i][0]!];
    if (teile.toSet().length != teile.length) continue;
    aus.add((frage: _luecke(s, indizes), teile: teile, hinweis: s.hinweis));
  }
  return aus;
}

typedef _Luecke = ({String frage, String antwort, Map<String, String> hinweis});

List<_Luecke> _perfekte(
  Map<String, dynamic> e,
  Map<String, Map<String, dynamic>> byId,
) {
  final z = _zeile(e, byId);
  if (z == null) return const [];
  return [
    for (final s in _saetzeVon(e, byId))
      if (_finden(s, z) case final f? when f.ersatz)
        if (_einmal(s, s.woerter[f.index][0]!))
          (
            frage: _luecke(s, [f.index]),
            antwort: s.woerter[f.index][0]!,
            hinweis: s.hinweis,
          ),
  ];
}

// ── modal_hoeflich ─────────────────────────────────────────────────────────

/// Konjunktiv-II-Formen der KARTE (bei «möchten»: möchte …), die sich vom
/// Präsens, Präteritum und Infinitiv unterscheiden — als Lücke im Satz.
List<_Luecke> _hoeflich(
  Map<String, dynamic> e,
  Map<String, Map<String, dynamic>> byId,
) {
  final m = _m(e);
  if (m == null) return const [];
  // Präteritum gleich (wollte, sollte) ⇒ man sieht es dem Satz nicht an
  // ⇒ keine Frage (Regel 3).
  final praes = {
    for (final zeit in const ['praesens', 'praeteritum'])
      for (final f in m.tabellen[zeit]!.values) f.toLowerCase(),
  };
  final konj = {
    for (final f in m.tabellen['konjunktiv2']!.values)
      if (!praes.contains(f.toLowerCase()) &&
          f.toLowerCase() != m.infinitiv.toLowerCase())
        f.toLowerCase(),
  };
  final aus = <_Luecke>[];
  for (final s in _saetzeVon(e, byId)) {
    final i = s.woerter.indexWhere((x) => konj.contains(x[0]!.toLowerCase()));
    if (i < 0 || !_einmal(s, s.woerter[i][0]!)) continue;
    aus.add((
      frage: '${_luecke(s, [i])}  (${m.infinitiv}, Konjunktiv II)',
      antwort: s.woerter[i][0]!,
      hinweis: s.hinweis,
    ));
  }
  return aus;
}

// ── öffentliche Schnittstelle ──────────────────────────────────────────────

bool modalUebungPasst(
  String uebung,
  Map<String, dynamic> e,
  Map<String, Map<String, dynamic>> byId,
) {
  if (_m(e) == null) return false;
  return switch (uebung) {
    uebungModalWahl => _wahlen(e, byId).isNotEmpty,
    uebungModalKonjugation => _konjugation(e, byId).isNotEmpty,
    uebungModalBedeutung => _wahlen(e, byId, nurPaar: true).isNotEmpty,
    uebungModalStellung => _stellungen(e, byId).isNotEmpty,
    uebungModalPerfekt => _perfekte(e, byId).isNotEmpty,
    uebungModalHoeflich => _hoeflich(e, byId).isNotEmpty,
    _ => false,
  };
}

Map<String, String> _bedeutung(Map<String, dynamic> e) {
  final u = (e['uebersetzung'] as Map?) ?? const {};
  String erst(Object? l) => l is List && l.isNotEmpty ? '${l.first}' : '';
  return {'fa': erst(u['fa']), 'en': erst(u['en'])};
}

UebungFrage? modalUebungFrage(
  String uebung,
  Map<String, dynamic> e,
  Map<String, Map<String, dynamic>> byId, {
  required bool schreiben,
  required Random zufall,
}) {
  final r = zufall;
  final id = e['id'] as String;
  T zufaellig<T>(List<T> l) => l[r.nextInt(l.length)];
  switch (uebung) {
    case uebungModalWahl:
    case uebungModalBedeutung:
      // Alle Antworten gleich plausibel, die Übersetzung entscheidet ⇒
      // immer Auswahl.
      final l = _wahlen(e, byId, nurPaar: uebung == uebungModalBedeutung);
      if (l.isEmpty) return null;
      final x = zufaellig(l);
      final andere = [...x.andere]..shuffle(r);
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: x.frage,
        hinweis: x.hinweis,
        antwort: x.antwort,
        optionen: [x.antwort, ...andere.take(3)]..shuffle(r),
      );
    case uebungModalKonjugation:
      // Immer getippt (uebungenImmerSchreiben).
      final z = _zeile(e, byId)!;
      final l = _konjugation(e, byId);
      if (l.isEmpty) return null;
      final x = zufaellig(l);
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: '${z.name}  ⇒  ${_personName[x.person]} ___  '
            '(${_zeitName[x.zeit]})',
        hinweis: _bedeutung(e),
        antwort: x.form,
      );
    case uebungModalStellung:
      final l = _stellungen(e, byId);
      if (l.isEmpty) return null;
      final x = zufaellig(l);
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: x.frage,
        hinweis: x.hinweis,
        antwort: x.teile.join(' '),
        bausteine: bausteineGemischt(x.teile, r),
      );
    case uebungModalPerfekt:
    case uebungModalHoeflich:
      // Immer getippt, nur die Übersetzung als Hinweis.
      final l = uebung == uebungModalPerfekt
          ? _perfekte(e, byId)
          : _hoeflich(e, byId);
      if (l.isEmpty) return null;
      final x = zufaellig(l);
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: x.frage,
        hinweis: x.hinweis,
        antwort: x.antwort,
      );
  }
  return null;
}
