// FILE: lib/features/leitner/data/konnektor_fragen.dart
// PHASE: Wortschatz ۴ک — Deck ⑧ Konnektoren
//        (Lukas 2026-12-16, Plan in docs/zukunft/UEBUNGEN.md ۴ک)
// PURPOSE: Die sieben Übungen des Decks, nur aus Index-Daten (Prinzip 7):
//          · konn_stellung   Wo steht das konjugierte Verb nach dem
//                            Konnektor? (am Ende · direkt danach · bleibt)
//          · konn_bausteine  Satzkarte: der Satzteil nach dem Konnektor als
//                            zwei Bausteine — das konjugierte Verb und der
//                            Rest — in die richtige Reihenfolge (Verb am
//                            Ende bzw. direkt nach dem Konnektor). Nur zwei
//                            Teile: das Mittelfeld ist frei (heute/morgen …),
//                            eine längere Reihenfolge hätte mehrere richtige
//                            Lösungen.
//          · konn_umformung  weil ⇔ deshalb ⇔ wegen: drei Konnektoren
//                            derselben Bedeutung, nur einer passt in den Satz
//          · konn_zweiteilig zweiter Teil eines zweiteiligen Konnektors
//                            getippt («nicht nur … ___» ⇒ sondern auch)
//          · konn_kasus      Kasus nach der Präposition (Genitiv/Dativ/
//                            Akkusativ)
//          · konn_verwechsel Lücke im Satz, Auswahl aus den verwechselbaren
//                            Konnektoren der Zeile — nur andere Art (der Satzbau
//                            entscheidet; Ausnahme aber/sondern), nie gleiche
//                            Übersetzung, nie zweiteilig
//          · konn_gruppe     Bedeutungsgruppe (kausal, konzessiv …)
//          Daten: Index-Feld `konnektor` (vokabKonnektorZeilen — die Zeilen
//          von assets/data/konnektoren_data.json an ihrer Karte) und die
//          Satzkarten des Decks (deck «konnektoren», Regel 29).
//          Gleiche persische Bedeutung (weil/da «چون») ⇒ nie Ablenker
//          füreinander. Fehlt etwas oder ist die Antwort schon in der Frage
//          ⇒ keine Frage (Regel 3). Jede Übung eigener Stand (Prinzip 6).
//          Rein — test/konnektor_fragen_test.dart.
import 'dart:math';

import 'uebung_fragen.dart';

const uebungKonnStellung = 'konn_stellung';
const uebungKonnBausteine = 'konn_bausteine';
const uebungKonnUmformung = 'konn_umformung';
const uebungKonnZweiteilig = 'konn_zweiteilig';
const uebungKonnKasus = 'konn_kasus';
const uebungKonnVerwechsel = 'konn_verwechsel';
const uebungKonnGruppe = 'konn_gruppe';

const uebungenKonnektoren = {
  uebungKonnStellung,
  uebungKonnBausteine,
  uebungKonnUmformung,
  uebungKonnZweiteilig,
  uebungKonnKasus,
  uebungKonnVerwechsel,
  uebungKonnGruppe,
};

/// Antworten von konn_stellung (Wortstellung der Deck-Zeile).
const konnStellungAntworten = {
  'verb_end': 'Verb am Ende',
  'inversion': 'Verb direkt nach dem Konnektor',
  'no_change': 'Wortstellung bleibt (Position 0)',
};

const _kasusName = {
  'genitiv': 'Genitiv',
  'dativ': 'Dativ',
  'akkusativ': 'Akkusativ',
};

/// Präpositionen mit zwei gleich üblichen Kasus (entlang: nachgestellt
/// Akkusativ, vorangestellt Genitiv) ⇒ keine Kasusfrage (Regel 3).
const _zweiKasus = {'entlang'};

/// Bedeutungsgruppen (Deck-Feld `semantic_role`) ⇒ Fachwort.
const konnGruppenName = {
  'causal': 'kausal',
  'concessive': 'konzessiv',
  'temporal': 'temporal',
  'conditional': 'konditional',
  'consecutive': 'konsekutiv',
  'adversative': 'adversativ',
  'additive': 'additiv',
  'alternative': 'alternativ',
  'modal': 'modal',
};

/// Gleiche Bedeutung, drei Satzbauten (Nebensatz · Adverb · Präposition) —
/// je Teil der Konnektor einer Deck-Zeile in genau dieser Bedeutung.
const konnUmformungen = [
  ['weil', 'deshalb', 'wegen'],
  ['da', 'daher', 'aufgrund'],
  ['obwohl', 'trotzdem', 'trotz'],
  ['statt dass', 'stattdessen', 'statt'],
  ['indem', 'dadurch', 'mittels'],
  ['so dass', 'folglich', 'infolge'],
];

// ── Daten ──────────────────────────────────────────────────────────────────

List<Map<String, dynamic>> _zeilen(Map<String, dynamic>? e) => [
  for (final z in (e?['konnektor'] as List?) ?? const [])
    if (z is Map && z['wort'] is String) z.cast<String, dynamic>(),
];

String _norm(String s) => s
    .replaceAll('…', ' ')
    .replaceAll(RegExp(r'\(.*?\)'), ' ')
    .trim()
    .toLowerCase()
    .replaceAll(RegExp(r'\s+'), ' ');

final _saetzeCache = Expando<Map<String, List<Map<String, dynamic>>>>();

Map<String, List<Map<String, dynamic>>> _alleSaetze(
  Map<String, Map<String, dynamic>> byId,
) => _saetzeCache[byId] ??= () {
  final aus = <String, List<Map<String, dynamic>>>{};
  final ids = byId.keys.toList()..sort();
  for (final id in ids) {
    final e = byId[id]!;
    final z = e['zusammenfassung'];
    if (z is! Map || z['deck'] != 'konnektoren' || z['satz'] is! String) {
      continue;
    }
    final karten = (z['karten'] as List?) ?? const [];
    if (karten.isEmpty) continue;
    aus.putIfAbsent('${karten.first}', () => []).add(e);
  }
  return aus;
}();

final _wortMuster = RegExp(r'\p{L}+', unicode: true);

typedef _Satz = ({
  String satz,
  List<RegExpMatch> woerter,
  Map<String, String> hinweis,
  Map<String, dynamic> zeile,
});

/// Satzkarten der Karte, jede mit IHRER Deck-Zeile (gleicher Konnektor).
List<_Satz> _saetze(
  Map<String, dynamic> e,
  Map<String, Map<String, dynamic>> byId,
) {
  final zeilen = _zeilen(e);
  final aus = <_Satz>[];
  for (final s in _alleSaetze(byId)[e['id']] ?? const <Map<String, dynamic>>[]) {
    final wort = _norm('${s['wort'] ?? ''}');
    final zeile = zeilen.where((z) => _norm(z['wort'] as String) == wort);
    if (zeile.isEmpty) continue;
    final satz = (s['zusammenfassung'] as Map)['satz'] as String;
    final u = (s['uebersetzung'] as Map?) ?? const {};
    String erst(Object? l) => l is List && l.isNotEmpty ? '${l.first}' : '';
    aus.add((
      satz: satz,
      woerter: _wortMuster.allMatches(satz).toList(),
      hinweis: {'fa': erst(u['fa']), 'en': erst(u['en'])},
      zeile: zeile.first,
    ));
  }
  return aus;
}

/// Wortfolge [teile] im Satz: Index des ersten Worts je Fundstelle.
List<int> _fundstellen(_Satz s, List<String> teile, {int ab = 0}) {
  final w = s.woerter;
  return [
    for (var i = ab; i + teile.length <= w.length; i++)
      if (Iterable<int>.generate(teile.length)
          .every((k) => w[i + k][0]!.toLowerCase() == teile[k]))
        i,
  ];
}

List<String> _teile(String text) =>
    _wortMuster.allMatches(_norm(text)).map((m) => m[0]!).toList();

/// Die eine Stelle des Konnektors im Satz — bei Relativpronomen die nach
/// einem Komma (der Mann, der …); sonst muss sie eindeutig sein.
int? _stelle(_Satz s, List<String> teile) {
  if (teile.isEmpty) return null;
  var f = _fundstellen(s, teile);
  if (s.zeile['typ'] == 'relativsatz') {
    f = [
      for (final i in f)
        if (i > 0 &&
            s.satz.substring(s.woerter[i - 1].end, s.woerter[i].start)
                .contains(','))
          i,
    ];
  }
  return f.length == 1 ? f.single : null;
}

String _wieIm(String vorbild, String form) =>
    vorbild.isNotEmpty && vorbild[0] != vorbild[0].toLowerCase()
        ? form[0].toUpperCase() + form.substring(1)
        : form;

/// Satz mit EINER Lücke von Wort [von] bis Wort [bis] (einschließlich).
String _luecke(_Satz s, int von, int bis) => s.satz.replaceRange(
  s.woerter[von].start,
  s.woerter[bis].end,
  '___',
);

/// Steht zwischen den Wörtern [von]…[bis] nur Leerraum (kein Komma)?
bool _zusammenhaengend(_Satz s, int von, int bis) {
  for (var i = von; i < bis; i++) {
    if (s.satz.substring(s.woerter[i].end, s.woerter[i + 1].start).trim()
        .isNotEmpty) {
      return false;
    }
  }
  return true;
}

/// Persische Bedeutungswörter ohne Klammern und ohne «که» am Ende
/// («چونکه» = «چون»، «از آنجا که» = «از آنجا»).
Set<String> _bedeutungsWoerter(Object? fa) => {
  for (final t in '${fa ?? ''}'
      .replaceAll(RegExp(r'\(.*?\)'), ' ')
      .split(RegExp(r'[،,;/…]')))
    if (t.trim() case final roh when roh.isNotEmpty)
      // «که» allein (Relativpronomen) bleibt «که».
      switch (roh.replaceFirst(RegExp(r'\s*که$'), '').trim()) {
        '' => roh,
        final k => k,
      },
};

/// Gleiche Art (beide Nebensatz, beide Adverb …) ⇒ beide passen meist in
/// denselben Satz — nur das klassische Paar aber/sondern trennt der Satz
/// selbst (sondern nur nach Verneinung) und die Übersetzung (اما / بلکه).
const _gleicheArtErlaubt = {
  {'aber', 'sondern'},
};

bool _passtAlsAblenker(Map<String, dynamic> zeile, Map v) {
  if (v['typ'] == 'doppelkonnektor') return false;
  if (_gleicheBedeutung(v['fa'], zeile['fa'])) return false;
  if (v['typ'] != zeile['typ']) return true;
  final paar = {_norm(zeile['wort'] as String), _norm(v['wort'] as String)};
  return _gleicheArtErlaubt.any((p) => p.containsAll(paar));
}

/// Gleiche persische Bedeutung ⇒ die Übersetzung trennt sie nicht.
bool _gleicheBedeutung(Object? a, Object? b) =>
    _bedeutungsWoerter(a).intersection(_bedeutungsWoerter(b)).isNotEmpty;

/// Name der Zeile, zweiteilig mit «…» (nicht nur … sondern auch).
String _name(Map<String, dynamic> z) =>
    z['teil_a'] is String && z['teil_b'] is String
        ? '${z['teil_a']} … ${_norm(z['teil_b'] as String)}'
        : '${z['wort']}';

Map<String, String> _bedeutung(Map<String, dynamic> z) =>
    {'fa': '${z['fa'] ?? ''}', 'en': '${z['en'] ?? ''}'};

// ── konn_stellung ──────────────────────────────────────────────────────────

List<Map<String, dynamic>> _stellungZeilen(Map<String, dynamic> e) => [
  for (final z in _zeilen(e))
    if (z['typ'] != 'praeposition' &&
        z['typ'] != 'doppelkonnektor' &&
        konnStellungAntworten.containsKey(z['stellung']))
      z,
];

// ── konn_bausteine ─────────────────────────────────────────────────────────

typedef _Ordnen = ({String frage, List<String> teile,
    Map<String, String> hinweis});

/// Wörter, die nie das konjugierte Verb sind (Pronomen, Artikel,
/// Verneinung …) — steht eines an der Verbstelle, ist der Satz anders
/// gebaut (z. B. «vorausgesetzt, du hast Zeit») ⇒ keine Frage.
const _keinVerb = {
  'ich', 'du', 'er', 'sie', 'es', 'wir', 'ihr', 'man', 'mich', 'dich',
  'sich', 'uns', 'euch', 'ihn', 'ihm', 'ihnen',
  'der', 'die', 'das', 'den', 'dem', 'des', 'ein', 'eine', 'einen',
  'einem', 'einer', 'eines', 'kein', 'keine', 'keinen', 'nicht', 'noch',
  'auch', 'sehr', 'nur', 'schon', 'mein', 'dein', 'sein', 'unser',
  'euer', 'alle', 'alles', 'nichts', 'niemand', 'jemand',
};

List<_Ordnen> _bausteine(
  Map<String, dynamic> e,
  Map<String, Map<String, dynamic>> byId,
) {
  final aus = <_Ordnen>[];
  for (final s in _saetze(e, byId)) {
    final typ = s.zeile['typ'];
    final stellung = s.zeile['stellung'];
    if (typ == 'praeposition' || typ == 'doppelkonnektor') continue;
    if (stellung != 'verb_end' && stellung != 'inversion') continue;
    final teile = _teile(s.zeile['wort'] as String);
    final i = _stelle(s, teile);
    if (i == null) continue;
    final w = s.woerter;
    // Inversion nur, wenn der Konnektor den Satzteil beginnt (Satzanfang
    // oder nach Komma) — sonst steht das Verb schon vor ihm.
    if (stellung == 'inversion' &&
        i > 0 &&
        !s.satz.substring(w[i - 1].end, w[i].start).contains(',')) {
      continue;
    }
    // zu-Infinitiv (um zu, ohne zu …): kein konjugiertes Verb.
    if (teile.contains('zu')) continue;
    final start = i + teile.length;
    // Komma direkt nach dem Konnektor (je nachdem, ob …) ⇒ der Satzbau
    // kommt von einem anderen Wort.
    if (start >= w.length ||
        s.satz.substring(w[start - 1].end, w[start].start).contains(',')) {
      continue;
    }
    // Bis zum nächsten Satzzeichen (Komma, Punkt …) oder Satzende.
    var ende = start;
    while (ende < w.length) {
      if (ende > start &&
          RegExp(r'[,.;:!?]').hasMatch(
              s.satz.substring(w[ende - 1].end, w[ende].start))) {
        break;
      }
      ende++;
    }
    if (ende - start < 2) continue;
    // Verb am Ende: letztes Wort; Inversion: erstes Wort nach dem Konnektor.
    final verbIndex = stellung == 'verb_end' ? ende - 1 : start;
    final rest = [
      for (var k = start; k < ende; k++)
        if (k != verbIndex) k,
    ];
    if (!_zusammenhaengend(s, rest.first, rest.last)) continue;
    final verb = w[verbIndex][0]!;
    if (verb != verb.toLowerCase() || _keinVerb.contains(verb)) continue;
    final restText =
        s.satz.substring(w[rest.first].start, w[rest.last].end);
    if (verb.toLowerCase() == restText.toLowerCase()) continue;
    final frage = s.satz.replaceRange(w[start].start, w[ende - 1].end, '___ ___');
    aus.add((
      frage: frage,
      teile: stellung == 'verb_end' ? [restText, verb] : [verb, restText],
      hinweis: s.hinweis,
    ));
  }
  return aus;
}

// ── konn_umformung / konn_verwechsel ───────────────────────────────────────

typedef _Wahl = ({String frage, String antwort, List<String> andere,
    Map<String, String> hinweis});

/// Lücke für den Konnektor der Satzkarte (zusammenhängend, eindeutig).
({String frage, String original})? _konnektorLuecke(_Satz s) {
  final teile = _teile(s.zeile['wort'] as String);
  if (s.zeile['typ'] == 'doppelkonnektor') return null;
  final i = _stelle(s, teile);
  if (i == null) return null;
  final bis = i + teile.length - 1;
  if (!_zusammenhaengend(s, i, bis)) return null;
  return (
    frage: _luecke(s, i, bis),
    original: s.satz.substring(s.woerter[i].start, s.woerter[bis].end),
  );
}

List<_Wahl> _umformungen(
  Map<String, dynamic> e,
  Map<String, Map<String, dynamic>> byId,
) {
  final aus = <_Wahl>[];
  for (final s in _saetze(e, byId)) {
    final wort = _norm(s.zeile['wort'] as String);
    final gruppe = konnUmformungen.where((g) => g.contains(wort));
    if (gruppe.isEmpty) continue;
    final l = _konnektorLuecke(s);
    if (l == null) continue;
    aus.add((
      frage: l.frage,
      antwort: l.original,
      andere: [
        for (final a in gruppe.first)
          if (a != wort) _wieIm(l.original, a),
      ],
      hinweis: s.hinweis,
    ));
  }
  return aus;
}

List<_Wahl> _verwechsel(
  Map<String, dynamic> e,
  Map<String, Map<String, dynamic>> byId,
) {
  final aus = <_Wahl>[];
  for (final s in _saetze(e, byId)) {
    final l = _konnektorLuecke(s);
    if (l == null) continue;
    final eigen = _norm(s.zeile['wort'] as String);
    final andere = <String>{
      for (final v in (s.zeile['verwechsel'] as List?) ?? const [])
        if (v is Map && v['wort'] is String)
          if (_norm(v['wort'] as String) != eigen &&
              _passtAlsAblenker(s.zeile, v))
            _wieIm(l.original, _norm(v['wort'] as String)),
    }.toList();
    if (andere.isEmpty) continue;
    aus.add((
      frage: l.frage,
      antwort: l.original,
      andere: andere,
      hinweis: s.hinweis,
    ));
  }
  return aus;
}

// ── konn_zweiteilig ────────────────────────────────────────────────────────

typedef _Tippen = ({String frage, String antwort, Map<String, String> hinweis});

List<_Tippen> _zweiteilig(
  Map<String, dynamic> e,
  Map<String, Map<String, dynamic>> byId,
) {
  final aus = <_Tippen>[];
  for (final s in _saetze(e, byId)) {
    final z = s.zeile;
    if (z['teil_a'] is! String || z['teil_b'] is! String) continue;
    final a = _teile(z['teil_a'] as String);
    final b = _teile(z['teil_b'] as String);
    // Gleiche Teile (teils … teils) ⇒ die Antwort stünde schon im Satz.
    if (a.isEmpty || b.isEmpty || a.join(' ') == b.join(' ')) continue;
    // Zwei richtige zweite Teile derselben Karte (je … desto / umso) ⇒
    // getippt wäre auch der andere richtig.
    if (_zeilen(e).any((y) =>
        y['teil_a'] is String &&
        y['teil_b'] is String &&
        _norm(y['teil_a'] as String) == a.join(' ') &&
        _teile(y['teil_b'] as String).join(' ') != b.join(' '))) {
      continue;
    }
    final fa = _fundstellen(s, a);
    if (fa.length != 1) continue;
    final fb = _fundstellen(s, b, ab: fa.single + a.length);
    if (fb.length != 1 || _fundstellen(s, b).length != 1) continue;
    final bis = fb.single + b.length - 1;
    if (!_zusammenhaengend(s, fb.single, bis)) continue;
    aus.add((
      frage: _luecke(s, fb.single, bis),
      antwort: s.satz.substring(s.woerter[fb.single].start, s.woerter[bis].end),
      hinweis: s.hinweis,
    ));
  }
  return aus;
}

// ── konn_kasus ─────────────────────────────────────────────────────────────

String? _kasus(Map<String, dynamic> e) {
  if (e['wortart'] != 'praeposition') return null;
  final k = (e['details'] as Map?)?['kasus'];
  if (k is! String || !_kasusName.containsKey(k)) return null;
  final zeilen = _zeilen(e);
  if (zeilen.isEmpty) return null;
  // Deck und Karte (Duden) müssen übereinstimmen — sonst nicht sicher.
  if (zeilen.any((z) => z['kasus'] != k)) return null;
  if (zeilen.any((z) => _zweiKasus.contains(_norm(z['wort'] as String)))) {
    return null;
  }
  return k;
}

// ── konn_gruppe ────────────────────────────────────────────────────────────

List<Map<String, dynamic>> _gruppenZeilen(Map<String, dynamic> e) => [
  for (final z in _zeilen(e))
    if (konnGruppenName.containsKey(z['rolle'])) z,
];

// ── öffentliche Schnittstelle ──────────────────────────────────────────────

bool konnektorUebungPasst(
  String uebung,
  Map<String, dynamic> e,
  Map<String, Map<String, dynamic>> byId,
) {
  if (_zeilen(e).isEmpty) return false;
  return switch (uebung) {
    uebungKonnStellung => _stellungZeilen(e).isNotEmpty,
    uebungKonnBausteine => _bausteine(e, byId).isNotEmpty,
    uebungKonnUmformung => _umformungen(e, byId).isNotEmpty,
    uebungKonnZweiteilig => _zweiteilig(e, byId).isNotEmpty,
    uebungKonnKasus => _kasus(e) != null,
    uebungKonnVerwechsel => _verwechsel(e, byId).isNotEmpty,
    uebungKonnGruppe => _gruppenZeilen(e).isNotEmpty,
    _ => false,
  };
}

UebungFrage? konnektorUebungFrage(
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
    case uebungKonnStellung:
      final l = _stellungZeilen(e);
      if (l.isEmpty) return null;
      final z = zufaellig(l);
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: '${_name(z)} …',
        hinweis: _bedeutung(z),
        antwort: konnStellungAntworten[z['stellung']]!,
        optionen: [...konnStellungAntworten.values]..shuffle(r),
      );
    case uebungKonnBausteine:
      final l = _bausteine(e, byId);
      if (l.isEmpty) return null;
      final x = zufaellig(l);
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: x.frage,
        hinweis: x.hinweis,
        antwort: x.teile.join(' '),
        bausteine: [...x.teile]..shuffle(r),
      );
    case uebungKonnUmformung:
    case uebungKonnVerwechsel:
      final l = uebung == uebungKonnUmformung
          ? _umformungen(e, byId)
          : _verwechsel(e, byId);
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
    case uebungKonnZweiteilig:
      // Immer getippt (uebungenImmerSchreiben).
      final l = _zweiteilig(e, byId);
      if (l.isEmpty) return null;
      final x = zufaellig(l);
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: x.frage,
        hinweis: x.hinweis,
        antwort: x.antwort,
      );
    case uebungKonnKasus:
      final k = _kasus(e);
      if (k == null) return null;
      final z = _zeilen(e).first;
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: '${e['wort']} + ___',
        hinweis: _bedeutung(z),
        antwort: _kasusName[k]!,
        optionen: [..._kasusName.values]..shuffle(r),
      );
    case uebungKonnGruppe:
      final l = _gruppenZeilen(e);
      if (l.isEmpty) return null;
      final z = zufaellig(l);
      final antwort = konnGruppenName[z['rolle']]!;
      final andere = [
        for (final g in konnGruppenName.values)
          if (g != antwort) g,
      ]..shuffle(r);
      // Ohne Übersetzung: sie verriete die Gruppe.
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: _name(z),
        antwort: antwort,
        optionen: [antwort, ...andere.take(3)]..shuffle(r),
      );
  }
  return null;
}
