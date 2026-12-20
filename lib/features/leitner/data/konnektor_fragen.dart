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
//          Sechs weitere (Lukas 2026-12-17, für alle sechs Arten —
//          Nullposition, Nebensatz, Adverbial, Doppelkonnektor, Präposition,
//          Relativsatz — soweit die Art es zulässt):
//          · konn_umgekehrt  Karte zum Aufdecken: Bedeutung + Art ⇒ Konnektor
//                            (selbst bewertet «بلدم / بلد نیستم»; die Karte
//                            «Bedeutung» ist die normale Leitner-Karte)
//          · konn_schreiben  Bedeutung + Art ⇒ Konnektor tippen
//          · konn_luecke     Satzkarte mit Lücke, ohne Übersetzung ⇒ tippen
//          · konn_satzbau    der Satzteil des Konnektors, Wörter gemischt
//          · konn_verbstelle derselbe Satzteil, das Verb an jeder Stelle —
//                            welche ist richtig?
//          · konn_artikel    Präposition: Artikel danach tippen
//          EINE richtige Antwort (Lukas 2026-12-07): wo mehrere Konnektoren
//          passen würden, zeigt ein Buchstabenmuster («w _ _ l») den
//          gemeinten — nur so viel wie nötig; reicht auch das nicht ⇒ keine
//          Frage. Der Satzbau nur, wo die Reihenfolge fest ist (siehe
//          [_satzbauEindeutig]).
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

const uebungKonnUmgekehrt = 'konn_umgekehrt';
const uebungKonnSchreiben = 'konn_schreiben';
const uebungKonnLuecke = 'konn_luecke';
const uebungKonnSatzbau = 'konn_satzbau';
const uebungKonnVerbstelle = 'konn_verbstelle';
const uebungKonnArtikel = 'konn_artikel';

const uebungenKonnektoren = {
  uebungKonnUmgekehrt,
  uebungKonnSchreiben,
  uebungKonnLuecke,
  uebungKonnSatzbau,
  uebungKonnVerbstelle,
  uebungKonnArtikel,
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
  // je … desto / umso (Proportionalsatz) — Prüfung Deck ⑧ 2026-12-18:
  // vorher ohne Gruppe und darum ohne Frage.
  'correlative': 'proportional',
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
  // Prüfung Deck ⑧ 2026-12-18 (Lukas: «سؤال تازه بساز»): weitere Dreier
  // mit gleicher Bedeutung. EINE Antwort, weil die drei Arten nie denselben
  // Satzbau haben (Verb am Ende · Verb direkt danach · Nomen). Ein Wort in
  // mehreren Dreiern nimmt immer den ersten.
  ['da', 'darum', 'dank'],
  ['weil', 'deswegen', 'wegen'],
  ['obgleich', 'dennoch', 'ungeachtet'],
  ['obschon', 'dennoch', 'ungeachtet'],
  ['wenngleich', 'nichtsdestotrotz', 'trotz'],
  ['anstatt dass', 'stattdessen', 'anstatt'],
  ['statt dass', 'stattdessen', 'anstelle'],
  ['indem', 'dadurch', 'mithilfe'],
  ['so dass', 'infolgedessen', 'infolge'],
  ['so dass', 'somit', 'infolge'],
  ['so dass', 'also', 'infolge'],
  ['so dass', 'demzufolge', 'infolge'],
  ['so dass', 'mithin', 'infolge'],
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
  for (final s
      in _alleSaetze(byId)[e['id']] ?? const <Map<String, dynamic>>[]) {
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
      if (Iterable<int>.generate(
        teile.length,
      ).every((k) => w[i + k][0]!.toLowerCase() == teile[k]))
        i,
  ];
}

List<String> _teile(String text) =>
    _wortMuster.allMatches(_norm(text)).map((m) => m[0]!).toList();

const _freieRelative = {'wer', 'was'};

/// Die eine Stelle des Konnektors im Satz — bei Relativpronomen die nach
/// einem Komma (der Mann, der …); sonst muss sie eindeutig sein.
int? _stelle(_Satz s, List<String> teile) {
  if (teile.isEmpty) return null;
  var f = _fundstellen(s, teile);
  if (s.zeile['typ'] == 'relativsatz') {
    // Freie Relativpronomen (wer/was) stehen auch am Satzanfang: «Wer zu
    // spät kommt, muss warten.» — anders als der/die/das (dort Artikel).
    final frei = _freieRelative.contains(teile.join(' '));
    f = [
      for (final i in f)
        if ((frei && i == 0) ||
            i > 0 &&
                s.satz
                    .substring(s.woerter[i - 1].end, s.woerter[i].start)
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
String _luecke(_Satz s, int von, int bis) =>
    s.satz.replaceRange(s.woerter[von].start, s.woerter[bis].end, '___');

/// Steht zwischen den Wörtern [von]…[bis] nur Leerraum (kein Komma)?
bool _zusammenhaengend(_Satz s, int von, int bis) {
  for (var i = von; i < bis; i++) {
    if (s.satz
        .substring(s.woerter[i].end, s.woerter[i + 1].start)
        .trim()
        .isNotEmpty) {
      return false;
    }
  }
  return true;
}

/// Persische Bedeutungswörter ohne Klammern und ohne «که» am Ende
/// («چونکه» = «چون»، «از آنجا که» = «از آنجا»).
Set<String> _bedeutungsWoerter(Object? fa) => {
  for (final t
      in '${fa ?? ''}'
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

Map<String, String> _bedeutung(Map<String, dynamic> z) => {
  'fa': '${z['fa'] ?? ''}',
  'en': '${z['en'] ?? ''}',
};

/// Konnektoren mit ZWEI richtigen Wortstellungen (Duden / Anmerkung der
/// Karte): als Adverb mit Inversion UND als Konjunktion ohne Umstellung
/// bzw. mit Verb am Ende — «…, jedoch haben wir …» = «…, jedoch wir
/// haben …». Seit 2026-12-18 (Lukas) üben sie die Stellung des Decks
/// (Position 1, Verb an Position 2); die zweite Stellung wird nie als falsch
/// angeboten, und sie sind nie Ablenker aus einer anderen Art.
const _zweiStellungen = {
  'doch',
  'jedoch',
  'trotzdem',
  'währenddessen',
  'währenddem',
  'indessen',
  'indes',
  'ansonsten',
  'gleichwohl',
  'vielmehr',
  'hingegen',
};

/// Entscheidung Lukas 2026-12-18 (Prüfung Deck ⑧): auch diese Wörter
/// bekommen alle Übungen — so, wie das Deck sie führt (jedoch, trotzdem …:
/// Position 1, Verb an Position 2). Bei «انتخاب جای فعل» wird die zweite
/// richtige Stellung trotzdem nie als falsche Wahl gezeigt (siehe
/// _verbstellen); als Ablenker anderer Fragen kommen sie nie vor.
bool _stellungFest(Map<String, dynamic> z) => true;

// ── konn_stellung ──────────────────────────────────────────────────────────

List<Map<String, dynamic>> _stellungZeilen(Map<String, dynamic> e) => [
  for (final z in _zeilen(e))
    if (z['typ'] != 'praeposition' &&
        z['typ'] != 'doppelkonnektor' &&
        _stellungFest(z) &&
        konnStellungAntworten.containsKey(z['stellung']))
      z,
];

// ── konn_bausteine ─────────────────────────────────────────────────────────

typedef _Ordnen = ({
  String frage,
  List<String> teile,
  Map<String, String> hinweis,
});

/// Wörter, die nie das konjugierte Verb sind (Pronomen, Artikel,
/// Verneinung …) — steht eines an der Verbstelle, ist der Satz anders
/// gebaut (z. B. «vorausgesetzt, du hast Zeit») ⇒ keine Frage.
const _keinVerb = {
  'ich',
  'du',
  'er',
  'sie',
  'es',
  'wir',
  'ihr',
  'man',
  'mich',
  'dich',
  'sich',
  'uns',
  'euch',
  'ihn',
  'ihm',
  'ihnen',
  'der',
  'die',
  'das',
  'den',
  'dem',
  'des',
  'ein',
  'eine',
  'einen',
  'einem',
  'einer',
  'eines',
  'kein',
  'keine',
  'keinen',
  'nicht',
  'noch',
  'auch',
  'sehr',
  'nur',
  'schon',
  'mein',
  'dein',
  'sein',
  'unser',
  'euer',
  'alle',
  'alles',
  'nichts',
  'niemand',
  'jemand',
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
    if (!_stellungFest(s.zeile)) continue;
    final teile = _teile(s.zeile['wort'] as String);
    final i = _stelle(s, teile);
    if (i == null) continue;
    final w = s.woerter;
    if (stellung == 'no_change' && typ == 'nullposition') {
      if (_nullpositionBausteine(s, i, teile.length) case final b?) aus.add(b);
      continue;
    }
    if (stellung != 'verb_end' && stellung != 'inversion') continue;
    // Inversion nur, wenn der Konnektor den Satzteil beginnt (Satzanfang
    // oder nach Komma) — sonst steht das Verb schon vor ihm.
    if (stellung == 'inversion' && !_beginntSatzteil(s, i)) {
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
          RegExp(
            r'[,.;:!?]',
          ).hasMatch(s.satz.substring(w[ende - 1].end, w[ende].start))) {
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
    final restText = s.satz.substring(w[rest.first].start, w[rest.last].end);
    if (verb.toLowerCase() == restText.toLowerCase()) continue;
    final frage = s.satz.replaceRange(
      w[start].start,
      w[ende - 1].end,
      '___ ___',
    );
    aus.add((
      frage: frage,
      teile: stellung == 'verb_end' ? [restText, verb] : [verb, restText],
      hinweis: s.hinweis,
    ));
  }
  return aus;
}

/// Position 0 (aber, denn, und …): nach dem Konnektor ändert sich nichts —
/// Subjekt, dann Verb. Zwei Bausteine: das Pronomen und «Verb + Rest»; die
/// andere Reihenfolge («habe keine Zeit ich») ist nie richtig ⇒ EINE
/// Antwort. Nur wenn ein Personalpronomen direkt nach dem Konnektor steht
/// (sonst könnte ein anderes Satzglied vorne stehen). Prüfung Deck ⑧
/// 2026-12-18 (Lukas: «سؤال تازه بساز»).
_Ordnen? _nullpositionBausteine(_Satz s, int i, int laenge) {
  const pronomen = {'ich', 'du', 'er', 'sie', 'es', 'wir', 'ihr', 'man'};
  final w = s.woerter;
  final start = i + laenge;
  if (start + 2 >= w.length) return null;
  // Der Konnektor beginnt den Satzteil (Satzanfang oder nach Komma).
  if (!_beginntSatzteil(s, i)) return null;
  if (s.satz.substring(w[start - 1].end, w[start].start).trim().isNotEmpty) {
    return null;
  }
  final subjekt = w[start][0]!;
  final verb = w[start + 1][0]!;
  if (!pronomen.contains(subjekt.toLowerCase())) return null;
  if (verb != verb.toLowerCase() || _keinVerb.contains(verb)) return null;
  var ende = start;
  while (ende < w.length) {
    if (ende > start &&
        RegExp(
          r'[,.;:!?]',
        ).hasMatch(s.satz.substring(w[ende - 1].end, w[ende].start))) {
      break;
    }
    ende++;
  }
  if (ende - start < 3) return null;
  if (!_zusammenhaengend(s, start, ende - 1)) return null;
  final subjektText = s.satz.substring(w[start].start, w[start].end);
  final restText = s.satz.substring(w[start + 1].start, w[ende - 1].end);
  return (
    frage: s.satz.replaceRange(w[start].start, w[ende - 1].end, '___ ___'),
    teile: [subjektText, restText],
    hinweis: s.hinweis,
  );
}

// ── konn_umformung / konn_verwechsel ───────────────────────────────────────

typedef _Wahl = ({
  String frage,
  String antwort,
  List<String> andere,
  Map<String, String> hinweis,
});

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

/// Lücke für einen Konnektor, dessen Wörter im Satz getrennt stehen
/// (um … zu, um … willen, es sei denn, dass): nur der erste zusammenhängende
/// Teil wird Lücke, der Rest bleibt stehen («___ ein Auto zu kaufen» ⇒ um).
/// Prüfung Deck ⑧ 2026-12-18 (Lukas: «سؤال تازه بساز»).
({String frage, String original})? _ersterTeilLuecke(_Satz s) {
  if (s.zeile['typ'] == 'doppelkonnektor') return null;
  final teile = _teile(s.zeile['wort'] as String);
  if (teile.length < 2) return null;
  final erste = _fundstellen(s, [teile.first]);
  if (erste.length != 1) return null;
  final i = erste.single;
  var bis = i;
  while (bis - i + 1 < teile.length &&
      bis + 1 < s.woerter.length &&
      s.woerter[bis + 1][0]!.toLowerCase() == teile[bis - i + 1] &&
      _zusammenhaengend(s, bis, bis + 1)) {
    bis++;
  }
  final n = bis - i + 1;
  if (n >= teile.length) return null; // zusammenhängend ⇒ _konnektorLuecke
  // Der Rest muss danach (in dieser Reihenfolge) im Satz stehen.
  var ab = bis + 1;
  for (final t in teile.sublist(n)) {
    final f = _fundstellen(s, [t], ab: ab);
    if (f.isEmpty) return null;
    ab = f.first + 1;
  }
  return (
    frage: _luecke(s, i, bis),
    original: s.satz.substring(s.woerter[i].start, s.woerter[bis].end),
  );
}

/// Zweiteilig mit gleichen Teilen (teils … teils, mal … mal): beide Stellen
/// werden Lücke, die Antwort ist das eine Wort.
({String frage, String original})? _gleicheTeileLuecke(_Satz s) {
  final z = s.zeile;
  if (z['teil_a'] is! String || z['teil_b'] is! String) return null;
  final a = _teile(z['teil_a'] as String);
  if (a.isEmpty || a.join(' ') != _teile(z['teil_b'] as String).join(' ')) {
    return null;
  }
  final f = _fundstellen(s, a);
  if (f.length != 2) return null;
  final bis1 = f[0] + a.length - 1, bis2 = f[1] + a.length - 1;
  if (bis1 >= f[1] ||
      !_zusammenhaengend(s, f[0], bis1) ||
      !_zusammenhaengend(s, f[1], bis2)) {
    return null;
  }
  final original = s.satz.substring(s.woerter[f[0]].start, s.woerter[bis1].end);
  final frage = s.satz
      .replaceRange(s.woerter[f[1]].start, s.woerter[bis2].end, '___')
      .replaceRange(s.woerter[f[0]].start, s.woerter[bis1].end, '___');
  return (frage: frage, original: original);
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
    // Mitten im Satz (nicht Satzteil-Anfang) passen Adverbien und «aber /
    // doch / denn» als Partikel oft auch («wir haben es insofern versucht»)
    // ⇒ dort nur Ablenker, die einen Nebensatz oder ein Nomen verlangen.
    final i = _stelle(s, _teile(s.zeile['wort'] as String));
    final mitte = i == null || !_beginntSatzteil(s, i);
    final andere = <String>{
      for (final v in (s.zeile['verwechsel'] as List?) ?? const [])
        if (v is Map && v['wort'] is String)
          if (_norm(v['wort'] as String) != eigen &&
              _passtAlsAblenker(s.zeile, v) &&
              !_keinArtAblenker.contains(_norm(v['wort'] as String)) &&
              !(mitte &&
                  (v['typ'] == 'nullposition' || v['typ'] == 'adverbial')))
            _wieIm(l.original, _norm(v['wort'] as String)),
    }.toList();
    if (andere.length < 2) {
      for (final a in _artFremdeAblenker(s, byId)) {
        final w = _wieIm(l.original, a);
        if (andere.length < 3 && !andere.contains(w)) andere.add(w);
      }
    }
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

/// Wörter, die auch als anderes Wort in den Satz passen könnten («da fahren
/// wir» = dort; «damit fahren wir» = mit ihm; «laut» = Adjektiv) oder zwei
/// Arten haben — nie Ablenker aus einer anderen Art.
const _keinArtAblenker = {
  'da',
  'damit',
  'seitdem',
  'solange',
  'sowie',
  'laut',
  'so',
  'als',
  'wie',
  'während',
  'doch',
  'nach',
  'ob',
  'bis',
  'außer',
  'statt',
  'anstatt',
  'insofern',
  'soweit',
  'soviel',
  'sooft',
};

/// Erste Wörter eines Satzglieds, das Subjekt sein kann.
const _subjektAnfang = {
  'ich',
  'du',
  'er',
  'sie',
  'es',
  'wir',
  'ihr',
  'man',
  'der',
  'die',
  'das',
  'ein',
  'eine',
  'mein',
  'meine',
  'dein',
  'deine',
  'sein',
  'seine',
  'ihre',
  'unser',
  'unsere',
  'euer',
  'eure',
  'kein',
  'keine',
  'alle',
  'viele',
  'niemand',
  'jemand',
  'nichts',
  'alles',
  'jeder',
  'jede',
  'jedes',
};

bool _subjektartig(String w) =>
    _subjektAnfang.contains(w.toLowerCase()) ||
    (w.isNotEmpty && w[0] != w[0].toLowerCase());

/// Ein ganzer Satzteil nach dem Konnektor (kein «…, allerdings nur
/// knapp»): nur dann entscheidet der Satzbau allein zwischen den Arten.
/// Präposition mitten im Satz: Artikel im Genitiv/Dativ direkt danach —
/// «Wasser ___ Cola»
/// oder «800 Euro ___ Heizung» ließe auch «und» zu.
bool _vollerSatzteil(_Satz s, int i, int laenge) {
  final w = s.woerter;
  final start = i + laenge;
  if (start + 1 >= w.length) return false;
  if (s.satz.substring(w[start - 1].end, w[start].start).trim().isNotEmpty) {
    return false;
  }
  final a = w[start][0]!, b = w[start + 1][0]!;
  bool verb(String x) =>
      x == x.toLowerCase() &&
      !_keinVerb.contains(x) &&
      !_frei.contains(x) &&
      !_praepWoerter.contains(x);
  switch ((s.zeile['typ'], s.zeile['stellung'])) {
    case ('praeposition', _):
      // Am Satzanfang folgt sowieso das Verb nach dem Nomen ⇒ jede Form.
      if (_beginntSatzteil(s, i)) return true;
      return const {
        'des',
        'eines',
        'dem',
        'einem',
        'einer',
        'meines',
        'meinem',
        'seines',
        'seinem',
        'ihres',
        'ihrem',
        'unseres',
        'unserem',
        'dieses',
        'diesem',
      }.contains(a.toLowerCase());
    case ('adverbial', 'inversion'):
      return verb(a) && _subjektartig(b);
    case ('nullposition', 'no_change'):
      return _subjektartig(a) && verb(b);
    case ('nebensatz', 'verb_end'):
      return _subjektartig(a);
    default:
      return false;
  }
}

/// Ablenker aus einer ANDEREN Art mit gleicher Bedeutungsgruppe (denn ·
/// weil · deshalb): je Art einer. EINE richtige Antwort, weil jede Art einen
/// anderen Satzbau verlangt — Verb am Ende, Verb direkt danach, Position 0,
/// Nomen. Antwort Lukas 2026-12-18 (Prüfung Deck ⑧): «بله، این‌طوری بساز».
/// Nur wenn der Konnektor den Satzteil beginnt (Präposition: überall) —
/// mitten im Satz passt «aber» auch als Partikel («ich aber bin …»).
List<String> _artFremdeAblenker(
  _Satz s,
  Map<String, Map<String, dynamic>> byId,
) {
  final z = s.zeile;
  final typ = z['typ'], rolle = z['rolle'];
  const arten = {'nullposition', 'nebensatz', 'adverbial', 'praeposition'};
  if (!arten.contains(typ) || rolle is! String || rolle.isEmpty) {
    return const [];
  }
  final teile = _teile(z['wort'] as String);
  final i = _stelle(s, teile);
  if (i == null) return const [];
  if (typ != 'praeposition' && !_beginntSatzteil(s, i)) return const [];
  if (!_vollerSatzteil(s, i, teile.length)) return const [];
  // Jedes Wort mit allen seinen Arten im Deck.
  final artenJe = <String, Set<String>>{};
  for (final y in _alleZeilen(byId)) {
    artenJe
        .putIfAbsent(_norm(y.z['wort'] as String), () => {})
        .add('${y.z['typ']}');
  }
  final eigen = _norm(z['wort'] as String);
  final jeArt = <String, String>{};
  for (final y in _alleZeilen(byId)) {
    final w = _norm(y.z['wort'] as String);
    final t = '${y.z['typ']}';
    if (t == typ || !arten.contains(t) || jeArt.containsKey(t)) continue;
    if (y.z['rolle'] != rolle || w == eigen) continue;
    if (artenJe[w]!.length != 1 ||
        _keinArtAblenker.contains(w) ||
        _zweiStellungen.contains(w) ||
        w.contains(' ')) {
      continue;
    }
    jeArt[t] = w;
  }
  return [for (final t in arten) ?jeArt[t]];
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
    if (_zeilen(e).any(
      (y) =>
          y['teil_a'] is String &&
          y['teil_b'] is String &&
          _norm(y['teil_a'] as String) == a.join(' ') &&
          _teile(y['teil_b'] as String).join(' ') != b.join(' '),
    )) {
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

// ── Arten und Buchstabenmuster (Lukas 2026-12-17) ──────────────────────────

/// Fachwort der Art — wie unter den Karten der Deck-Liste.
const konnArtName = {
  'nullposition': 'Nullposition',
  'nebensatz': 'Nebensatz',
  'adverbial': 'Adverbial',
  'doppelkonnektor': 'Doppelkonnektor',
  'praeposition': 'Präposition',
  'relativsatz': 'Relativsatz',
};

typedef _Zeile = ({String karte, String wortart, Map<String, dynamic> z});

final _zeilenCache = Expando<List<_Zeile>>();

/// Alle Deck-Zeilen aller Karten (für die Frage «passt ein anderer?»).
List<_Zeile> _alleZeilen(Map<String, Map<String, dynamic>> byId) =>
    _zeilenCache[byId] ??= [
      for (final id in byId.keys.toList()..sort())
        for (final z in _zeilen(byId[id]))
          (karte: id, wortart: '${byId[id]!['wortart']}', z: z),
    ];

/// Vergleichsform: klein, ohne «…», Komma, Klammern, doppelte Leerzeichen.
String _vergleich(String s) => _norm(s.replaceAll(',', ' '));

/// So wird der Konnektor einer Zeile geschrieben: zweiteilig mit «…»
/// (entweder … oder), sonst wie die Karte (es sei denn, dass · um … willen),
/// sonst wie die Zeile (die, den … an der Karte «der»).
String _schreibweise(Map<String, dynamic> z, Map<String, dynamic> e) {
  if (z['teil_a'] is String && z['teil_b'] is String) return _name(z);
  final w = '${e['wort']}';
  if (_vergleich(w) == _vergleich(z['wort'] as String)) return w;
  return z['wort'] as String;
}

/// Weitere richtige Schreibweisen derselben Karte mit derselben persischen
/// Bedeutung (andernfalls / anderenfalls, je … desto / umso) und ohne Komma.
List<String> _auchRichtig(Map<String, dynamic> z, Map<String, dynamic> e) {
  final eigen = _schreibweise(z, e);
  final aus = <String>{
    for (final y in _zeilen(e))
      if (y['fa'] == z['fa']) _schreibweise(y, e),
    if ('${e['wort']}' case final w
        when _vergleich(w) == _vergleich(z['wort'] as String) ||
            (z['teil_a'] == null &&
                w.replaceAll(' ', '') ==
                    (z['wort'] as String).replaceAll(' ', '')))
      w,
  };
  for (final a in [...aus, eigen]) {
    if (a.contains(',')) aus.add(a.replaceAll(',', '').replaceAll('  ', ' '));
  }
  aus.removeWhere((a) => _vergleich(a) == _vergleich(eigen) && a == eigen);
  return aus.toList();
}

Set<String> _enWoerter(Object? en) => {
  for (final t
      in '${en ?? ''}'
          .replaceAll(RegExp(r'\(.*?\)'), ' ')
          .split(RegExp(r'[,;/…]|\.\.\.')))
    if (t.trim().toLowerCase() case final k when k.isNotEmpty) k,
};

final _buchstabe = RegExp(r'\p{L}', unicode: true);

/// Muster eines Worts: nur die Buchstaben an den Stellen [sichtbar] (Index im
/// Text) stehen da, die übrigen sind «_». Leerzeichen, «…» und Komma bleiben.
String _maske(String text, Set<int> sichtbar) {
  final t = text.trim();
  return [
    for (var i = 0; i < t.length; i++)
      _buchstabe.hasMatch(t[i]) && !sichtbar.contains(i) ? '_' : t[i],
  ].join();
}

/// Stellen der Buchstaben im (getrimmten) Text.
List<int> _buchstabenStellen(String text) {
  final t = text.trim();
  return [
    for (var i = 0; i < t.length; i++)
      if (_buchstabe.hasMatch(t[i])) i,
  ];
}

/// Muster zum Anzeigen: «w _ _ l», Wörter mit drei Leerzeichen getrennt.
String konnMusterAnzeige(String roh) => roh
    .split(' ')
    .where((w) => w.isNotEmpty)
    .map((w) => w.split('').join(' '))
    .join('   ');

/// Wie viel Muster braucht [ziel], damit keiner der [andere] mehr passt?
/// null = keine Hilfe nötig (niemand passt); '' = kein Muster reicht ⇒ keine
/// Frage (Lukas: eine Frage, eine richtige Antwort); sonst das rohe Muster.
/// Erst erster Buchstabe, dann + letzter; reicht das nicht (daher/dafür,
/// mangels/mittels — Prüfung Deck ⑧ 2026-12-18, Lukas: «سؤال تازه بساز»),
/// kommt je ein Buchstabe dazu, und zwar der erste, der das Wort von einem
/// noch passenden anderen unterscheidet — nur so viel wie nötig. Mindestens
/// ein Buchstabe bleibt verdeckt, sonst stünde die Antwort im Muster.
String? _muster(String ziel, Iterable<String> andere) {
  final z = _vergleich(ziel);
  var rest = {
    for (final a in andere)
      if (_vergleich(a) != z) a.trim(),
  };
  if (rest.isEmpty) return null;
  final t = ziel.trim();
  final b = _buchstabenStellen(t);
  if (b.isEmpty) return '';
  final sichtbar = <int>{b.first};
  bool passt(String a) =>
      _maske(a, sichtbar).toLowerCase() == _maske(t, sichtbar).toLowerCase();
  rest = {
    for (final a in rest)
      if (passt(a)) a,
  };
  if (rest.isEmpty) return _maske(t, sichtbar);
  sichtbar.add(b.last);
  rest = {
    for (final a in rest)
      if (passt(a)) a,
  };
  while (rest.isNotEmpty) {
    final unterscheidet = b.where(
      (i) =>
          !sichtbar.contains(i) &&
          rest.any(
            (a) => a.length > i && a[i].toLowerCase() != t[i].toLowerCase(),
          ),
    );
    if (unterscheidet.isEmpty) return '';
    sichtbar.add(unterscheidet.first);
    rest = {
      for (final a in rest)
        if (passt(a)) a,
    };
  }
  if (b.length - sichtbar.length < 1) return '';
  return _maske(t, sichtbar);
}

// ── konn_umgekehrt / konn_schreiben ────────────────────────────────────────

typedef _Bedeutung = ({
  String antwort,
  List<String> auch,
  String art,
  String? muster,
  Map<String, String> bedeutung,
});

/// Je Zeile der Karte: Bedeutung + Art ⇒ Schreibweise. Andere Konnektoren
/// gleicher Art mit gleicher Bedeutung oder gleicher Bedeutungsgruppe
/// wären auch «richtig» ⇒ so viel Muster, bis nur einer bleibt.
List<_Bedeutung> _bedeutungen(
  Map<String, dynamic> e,
  Map<String, Map<String, dynamic>> byId,
) {
  final aus = <_Bedeutung>[];
  final gesehen = <String>{};
  for (final z in _zeilen(e)) {
    final art = konnArtName[z['typ']];
    if (art == null) continue;
    final fa = '${z['fa'] ?? ''}', en = '${z['en'] ?? ''}';
    if (fa.isEmpty || en.isEmpty) continue;
    final antwort = _schreibweise(z, e);
    if (!gesehen.add('${_vergleich(antwort)}|$fa|${z['typ']}')) continue;
    final auch = _auchRichtig(z, e);
    final eigen = {_vergleich(antwort), for (final a in auch) _vergleich(a)};
    final andere = [
      for (final y in _alleZeilen(byId))
        if (y.z['typ'] == z['typ'])
          if (_schreibweise(y.z, byId[y.karte]!) case final w
              when !eigen.contains(_vergleich(w)) &&
                  (_gleicheBedeutung(y.z['fa'], fa) ||
                      _enWoerter(
                        y.z['en'],
                      ).intersection(_enWoerter(en)).isNotEmpty ||
                      (y.z['rolle'] != null && y.z['rolle'] == z['rolle'])))
            w,
    ];
    final muster = _muster(antwort, andere);
    if (muster == '') continue;
    aus.add((
      antwort: antwort,
      auch: auch,
      art: art,
      muster: muster == null ? null : konnMusterAnzeige(muster),
      bedeutung: {'fa': fa, 'en': en},
    ));
  }
  return aus;
}

// ── konn_luecke ────────────────────────────────────────────────────────────

/// Lücke einer Satzkarte, OHNE Übersetzung (Lukas 2026-12-17). Jeder andere
/// Konnektor derselben Art könnte vom Satzbau her passen ⇒ Muster, bis nur
/// dieser bleibt. Formen derselben Karte (den/dem/des …) entscheidet die
/// Grammatik, nicht das Muster. Zweiteilig: Lücke im ersten Teil.
List<_Tippen> _luecken(
  Map<String, dynamic> e,
  Map<String, Map<String, dynamic>> byId,
) {
  final aus = <_Tippen>[];
  for (final s in _saetze(e, byId)) {
    final z = s.zeile;
    String frage, original;
    var ersterTeil = false;
    if (_gleicheTeileLuecke(s) case final g?) {
      frage = g.frage;
      original = g.original;
    } else if (z['typ'] == 'doppelkonnektor') {
      if (z['teil_a'] is! String || z['teil_b'] is! String) continue;
      final a = _teile(z['teil_a'] as String);
      final b = _teile(z['teil_b'] as String);
      if (a.isEmpty || a.join(' ') == b.join(' ')) continue;
      final fa = _fundstellen(s, a);
      if (fa.length != 1) continue;
      final bis = fa.single + a.length - 1;
      if (!_zusammenhaengend(s, fa.single, bis)) continue;
      if (_fundstellen(s, b, ab: bis + 1).isEmpty) continue;
      frage = _luecke(s, fa.single, bis);
      original = s.satz.substring(
        s.woerter[fa.single].start,
        s.woerter[bis].end,
      );
    } else {
      final l = _konnektorLuecke(s) ?? _ersterTeilLuecke(s);
      if (l == null) continue;
      ersterTeil = _konnektorLuecke(s) == null;
      frage = l.frage;
      original = l.original;
    }
    final formen = e['wortart'] == 'pronomen';
    final eigen = _auchRichtig(z, e).map(_vergleich).toSet()
      ..add(_vergleich(original));
    final andere = [
      for (final y in _alleZeilen(byId))
        if (y.z['typ'] == z['typ'] && !(formen && y.karte == e['id']))
          if ((z['typ'] == 'doppelkonnektor'
                  ? (y.z['teil_a'] as String?)
                  : _schreibweise(y.z, byId[y.karte]!))
              case final String w when !eigen.contains(_vergleich(w)))
            w,
      // Nur der erste Teil ist Lücke ⇒ auch die ersten Wörter der anderen
      // (ohne … zu, statt … zu) könnten passen.
      if (ersterTeil)
        for (final y in _alleZeilen(byId))
          if (y.z['typ'] == z['typ'] && y.karte != e['id'])
            if (_teile(_schreibweise(y.z, byId[y.karte]!)) case final t
                when t.isNotEmpty && !eigen.contains(t.first))
              t.first,
    ];
    final roh = _muster(original, andere);
    if (roh == '') continue;
    final muster = roh == null ? null : konnMusterAnzeige(roh);
    aus.add((
      frage: frage,
      antwort: original,
      hinweis: {'fa': muster ?? '', 'en': muster ?? ''},
    ));
  }
  return aus;
}

/// Gleiche Antwort, anders groß geschrieben (Satzanfang) + Schreibweisen.
List<String> _lueckeAuch(String original, Map<String, dynamic> e) {
  final klein = original[0].toLowerCase() + original.substring(1);
  final gross = original[0].toUpperCase() + original.substring(1);
  return {
    if (klein != original) klein,
    if (gross != original) gross,
    for (final z in _zeilen(e))
      if (_vergleich(_schreibweise(z, e)) == _vergleich(original))
        for (final a in _auchRichtig(z, e)) _wieIm(original, a),
  }.toList();
}

// ── konn_satzbau / konn_verbstelle ─────────────────────────────────────────

/// Der Satzteil des Konnektors: vom Konnektor bis zum nächsten Satzzeichen,
/// als Wörter (Zahlen bleiben mit, «25 Tage»). [anzahl] = Wörter des
/// Konnektors am Anfang.
typedef _Teil = ({
  List<String> woerter,
  int anzahl,
  int von,
  int bis,
  _Satz satz,
});

/// Beginnt der Konnektor an Stelle [i] einen Satzteil? Satzanfang, nach
/// Komma oder nach Satzende («Ich war beim Arzt. Danach bin ich …» —
/// Prüfung Deck ⑧ 2026-12-18: vorher nur Komma).
bool _beginntSatzteil(_Satz s, int i) =>
    i == 0 ||
    RegExp(
      r'[,.;:!?]',
    ).hasMatch(s.satz.substring(s.woerter[i - 1].end, s.woerter[i].start));

_Teil? _satzteil(_Satz s) {
  final z = s.zeile;
  if (z['typ'] == 'doppelkonnektor' || !_stellungFest(z)) return null;
  final teile = _teile(z['wort'] as String);
  if (teile.isEmpty || teile.contains('zu')) return null;
  final i = _stelle(s, teile);
  if (i == null) return null;
  final w = s.woerter;
  final ende0 = i + teile.length - 1;
  if (!_zusammenhaengend(s, i, ende0)) return null;
  // Der Konnektor beginnt den Satzteil: Satzanfang oder nach Komma;
  // Präposition nur am Satzanfang (sonst ist ihr Platz frei).
  if (!_beginntSatzteil(s, i)) return null;
  if (z['typ'] == 'praeposition' &&
      i > 0 &&
      !RegExp(
        r'[.;:!?]',
      ).hasMatch(s.satz.substring(w[i - 1].end, w[i].start))) {
    return null;
  }
  final start = ende0 + 1;
  if (start >= w.length ||
      s.satz.substring(w[ende0].end, w[start].start).contains(',')) {
    return null;
  }
  var ende = start;
  while (ende < w.length) {
    if (ende > start &&
        RegExp(
          r'[,.;:!?]',
        ).hasMatch(s.satz.substring(w[ende - 1].end, w[ende].start))) {
      break;
    }
    ende++;
  }
  final text = s.satz.substring(w[i].start, w[ende - 1].end);
  final woerter = text.split(' ');
  if (woerter.any((x) => x.isEmpty || RegExp(r'[,.;:!?"«»()]').hasMatch(x))) {
    return null;
  }
  final anzahl = s.satz.substring(w[i].start, w[ende0].end).split(' ').length;
  return (
    woerter: woerter,
    anzahl: anzahl,
    von: w[i].start,
    bis: w[ende - 1].end,
    satz: s,
  );
}

String _ohneTeil(_Teil t) => t.satz.satz.replaceRange(t.von, t.bis, '___');

/// Wörter, deren Platz im Satz frei ist (heute, auch, nicht, dort …) — mit
/// ihnen gäbe es mehrere richtige Reihenfolgen.
const _frei = {
  'nicht',
  'auch',
  'noch',
  'schon',
  'sehr',
  'gern',
  'gerne',
  'immer',
  'oft',
  'heute',
  'morgen',
  'gestern',
  'jetzt',
  'dann',
  'hier',
  'dort',
  'da',
  'wieder',
  'bald',
  'doch',
  'ja',
  'mal',
  'sofort',
  'endlich',
  'zusammen',
  'allein',
  'leider',
  'vielleicht',
  'wirklich',
  'natürlich',
  'sicher',
  'früh',
  'spät',
  'lange',
  'mehr',
  'nie',
  'selten',
  'manchmal',
  'zuerst',
  'später',
  'gleich',
  'genau',
  'fast',
  'kaum',
  'besonders',
  'wohl',
  'eben',
  'einfach',
  'trotzdem',
  'deshalb',
  'dabei',
  'darum',
  'also',
  'so',
  'ganz',
  'etwas',
  'gut',
  'lieber',
  'nur',
  'draußen',
  'drinnen',
  'oben',
  'unten',
  'davon',
  'dafür',
  'dagegen',
  'darüber',
  'daran',
  'darauf',
  'dazu',
  'damit',
  'danach',
  'dorthin',
  'heim',
  'weg',
  'zurück',
  'überall',
  'bereits',
  'erst',
  'wenigstens',
  'mindestens',
  'zumindest',
  'ebenfalls',
  'ebenso',
  'außerdem',
  'stets',
  'niemals',
  'öfter',
  'abends',
  'morgens',
  'nachts',
  'mittags',
  'täglich',
  'gerade',
  'jemals',
  'bisher',
  'sonst',
  'trotz',
  'deswegen',
  'daher',
  'nun',
  'neulich',
  'plötzlich',
  'schnell',
  'langsam',
  'laut',
  'leise',
  'gemeinsam',
  'pünktlich',
  'rechtzeitig',
};

/// Sicher im Nominativ (Subjekt) — «es» / «sie» können auch Objekt sein.
const _nomSicher = {'ich', 'du', 'er', 'wir', 'ihr', 'man'};

const _nominal = {
  'ich',
  'du',
  'er',
  'sie',
  'es',
  'wir',
  'ihr',
  'man',
  'mich',
  'dich',
  'ihn',
  'uns',
  'euch',
  'mir',
  'dir',
  'ihm',
  'ihnen',
  'sich',
  'der',
  'die',
  'das',
  'den',
  'dem',
  'des',
  'ein',
  'eine',
  'einen',
  'einem',
  'einer',
  'eines',
  'kein',
  'keine',
  'keinen',
  'keinem',
  'keiner',
  'keines',
  'mein',
  'meine',
  'meinen',
  'meinem',
  'meiner',
  'meines',
  'dein',
  'deine',
  'deinen',
  'deinem',
  'deiner',
  'sein',
  'seine',
  'seinen',
  'seinem',
  'seiner',
  'ihre',
  'ihren',
  'ihrem',
  'ihrer',
  'unser',
  'unsere',
  'unseren',
  'unserem',
  'euer',
  'eure',
  'jeder',
  'jede',
  'jeden',
  'jedem',
  'jedes',
  'dieser',
  'diese',
  'diesen',
  'diesem',
  'dieses',
  'alle',
  'viele',
  'einige',
  'jemand',
  'niemand',
  'alles',
  'nichts',
};

const _praepWoerter = {
  'in',
  'im',
  'ins',
  'an',
  'am',
  'ans',
  'auf',
  'aus',
  'bei',
  'beim',
  'mit',
  'nach',
  'seit',
  'von',
  'vom',
  'zu',
  'zum',
  'zur',
  'vor',
  'hinter',
  'über',
  'unter',
  'neben',
  'zwischen',
  'durch',
  'für',
  'gegen',
  'ohne',
  'um',
  'bis',
};

/// Verbstelle im Satzteil (Index in [_Teil.woerter]) — nur, wo sie sicher
/// ist: Verb am Ende (Nebensatz, Relativsatz), direkt nach dem Konnektor
/// (Adverbial mit Inversion), nach einem Pronomen-Subjekt (Nullposition).
int? _verbStelle(_Teil t) {
  final z = t.satz.zeile;
  final w = t.woerter;
  final n = t.anzahl;
  bool verbWort(String x) =>
      x == x.toLowerCase() &&
      RegExp(r'^\p{L}+$', unicode: true).hasMatch(x) &&
      !_keinVerb.contains(x) &&
      !_praepWoerter.contains(x);
  int? stelle;
  switch ((z['typ'], z['stellung'])) {
    case ('nebensatz' || 'relativsatz', 'verb_end'):
      stelle = w.length - 1;
    case ('adverbial', 'inversion'):
      stelle = n;
    case ('nullposition', 'no_change'):
      if (w.length > n + 1 &&
          {..._nomSicher, 'sie', 'es'}.contains(w[n].toLowerCase())) {
        stelle = n + 1;
      }
    default:
      return null;
  }
  if (stelle == null || stelle >= w.length || stelle < n) return null;
  return verbWort(w[stelle]) ? stelle : null;
}

/// Gibt es für diesen Satzteil nur EINE richtige Reihenfolge? Nur dann
/// wird er gemischt (Lukas: eine Frage, eine Antwort). Nie Nullposition
/// (aber ich habe keine Zeit = aber keine Zeit habe ich), nie zweiteilig.
bool _satzbauEindeutig(_Teil t) {
  final z = t.satz.zeile;
  final rest = [for (final x in t.woerter.skip(t.anzahl)) x.toLowerCase()];
  if (rest.length < 2 || rest.length > 6) return false;
  if (rest.any(_frei.contains)) return false;
  final nominale = rest.where(_nominal.contains).length;
  if (z['typ'] == 'praeposition') {
    // «Außerhalb der Öffnungszeiten ist niemand im Büro» = «… ist im Büro
    // niemand» ⇒ keine zweite Präpositionalgruppe.
    return nominale <= 2 &&
        !rest.any(_praepWoerter.contains) &&
        rest
            .where(
              (x) =>
                  _nominal.contains(x) &&
                  const {
                    'mich',
                    'dich',
                    'ihn',
                    'uns',
                    'euch',
                    'mir',
                    'dir',
                    'ihm',
                    'ihnen',
                    'sich',
                  }.contains(x),
            )
            .isEmpty;
  }
  final verb = _verbStelle(t);
  if (verb == null) return false;
  if (z['typ'] == 'nullposition') return false;
  // Subjekt: erstes Wort nach Konnektor (Verb am Ende) bzw. nach dem Verb.
  final subjekt = z['stellung'] == 'inversion'
      ? (rest.length > 1 ? rest[1] : '')
      : rest.first;
  final sicher =
      _nomSicher.contains(subjekt) ||
      (nominale == 1 && (subjekt == 'es' || subjekt == 'sie'));
  if (!sicher && nominale >= 2) return false;
  if (!sicher && rest.any(_praepWoerter.contains)) return false;
  return true;
}

List<_Teil> _satzteile(
  Map<String, dynamic> e,
  Map<String, Map<String, dynamic>> byId,
) => [
  for (final s in _saetze(e, byId))
    if (_satzteil(s) case final t?) t,
];

typedef _VerbWahl = ({
  String frage,
  String antwort,
  List<String> falsch,
  Map<String, String> hinweis,
});

List<_VerbWahl> _verbstellen(
  Map<String, dynamic> e,
  Map<String, Map<String, dynamic>> byId,
) {
  final aus = <_VerbWahl>[];
  for (final t in _satzteile(e, byId)) {
    final v = _verbStelle(t);
    if (v == null) continue;
    final verb = t.woerter[v];
    final ohne = [...t.woerter]..removeAt(v);
    final n = t.anzahl;
    if (ohne.length - n < 2) continue;
    String mit(int p) => ([...ohne]..insert(p, verb)).join(' ');
    final richtig = mit(v);
    // Verb am Ende: nur Stellen, die sicher falsch sind — direkt nach dem
    // Konnektor (weil ist er …), nach einem Pronomen-Subjekt (weil er ist
    // …) und mitten in einer Wortgruppe (nach Artikel/Präposition). Nie
    // zwischen zwei ganzen Satzgliedern: «als wir ankamen in Wien» sagt
    // man umgangssprachlich — ein strittiger «Fehler».
    final ende = t.satz.zeile['stellung'] == 'verb_end';
    bool klarFalsch(int p) {
      if (!ende) return true;
      if (p < ohne.length && _praepWoerter.contains(ohne[p].toLowerCase())) {
        return false;
      }
      if (p == n) return true;
      final vorher = ohne[p - 1].toLowerCase();
      if (p == n + 1 && _nominal.contains(vorher)) return true;
      return _praepWoerter.contains(vorher) ||
          (_nominal.contains(vorher) &&
              !const {
                'ich',
                'du',
                'er',
                'sie',
                'es',
                'wir',
                'ihr',
                'man',
                'mich',
                'dich',
                'ihn',
                'uns',
                'euch',
                'mir',
                'dir',
                'ihm',
                'ihnen',
                'sich',
                'alle',
                'alles',
                'nichts',
                'jemand',
                'niemand',
                'viele',
                'einige',
              }.contains(vorher));
    }

    // jedoch, doch, trotzdem …: Verb direkt danach, nach dem Subjekt und (als
    // Konjunktion) am Ende können alle richtig sein ⇒ nie als falsche Wahl.
    final zwei = _zweiStellungen.contains(
      _norm(t.satz.zeile['wort'] as String),
    );
    final falsch = <String>{
      for (var p = n; p <= ohne.length; p++)
        if (p != v &&
            mit(p) != richtig &&
            klarFalsch(p) &&
            !(zwei && (p == n || p == n + 1 || p == ohne.length)))
          mit(p),
    }.toList();
    if (falsch.isEmpty) continue;
    aus.add((
      frage: _ohneTeil(t),
      antwort: richtig,
      falsch: falsch,
      hinweis: t.satz.hinweis,
    ));
  }
  for (final s in _saetze(e, byId)) {
    if (_zuInfinitivStelle(s) case final x?) aus.add(x);
  }
  return aus;
}

/// zu-Infinitiv (um … zu, ohne … zu, statt … zu): «zu + Infinitiv» steht am
/// Ende. Falsch sind nur Stellen, die sicher falsch sind — direkt nach dem
/// Konnektor und mitten in einer Wortgruppe (nach Artikel/Präposition); nie
/// vor einer Präpositionalgruppe («um zu arbeiten am Wochenende» sagt man
/// umgangssprachlich). Prüfung Deck ⑧ 2026-12-18 (Lukas: «سؤال تازه بساز»).
_VerbWahl? _zuInfinitivStelle(_Satz s) {
  final z = s.zeile;
  if (z['typ'] != 'nebensatz') return null;
  final teile = _teile(z['wort'] as String);
  if (teile.length != 2 || teile.last != 'zu') return null;
  final f = _fundstellen(s, [teile.first]);
  if (f.length != 1) return null;
  final i = f.single;
  if (!_beginntSatzteil(s, i)) return null;
  final w = s.woerter;
  var ende = i + 1;
  while (ende < w.length &&
      !RegExp(
        r'[,.;:!?]',
      ).hasMatch(s.satz.substring(w[ende - 1].end, w[ende].start))) {
    ende++;
  }
  final von = w[i].start, bis = w[ende - 1].end;
  final woerter = s.satz.substring(von, bis).split(' ');
  if (woerter.any((x) => x.isEmpty || RegExp(r'[,.;:!?"«»()]').hasMatch(x))) {
    return null;
  }
  // Genau ein «zu» im Satzteil, und es steht vor dem letzten Wort.
  if (woerter.where((x) => x.toLowerCase() == 'zu').length != 1 ||
      woerter.length < 5 ||
      woerter[woerter.length - 2].toLowerCase() != 'zu') {
    return null;
  }
  final inf = woerter.last;
  if (inf != inf.toLowerCase() || _keinVerb.contains(inf)) return null;
  final block = '${woerter[woerter.length - 2]} $inf';
  final ohne = woerter.sublist(0, woerter.length - 2);
  String mit(int p) => ([...ohne]..insert(p, block)).join(' ');
  final richtig = mit(ohne.length);
  final falsch = <String>{
    for (var p = 1; p < ohne.length; p++)
      if (!_praepWoerter.contains(ohne[p].toLowerCase()) &&
          (p == 1 ||
              _praepWoerter.contains(ohne[p - 1].toLowerCase()) ||
              const {
                'der',
                'die',
                'das',
                'den',
                'dem',
                'des',
                'ein',
                'eine',
                'einen',
                'einem',
                'einer',
                'eines',
                'kein',
                'keine',
                'keinen',
                'keinem',
                'keiner',
              }.contains(ohne[p - 1].toLowerCase())))
        mit(p),
  }..remove(richtig);
  if (falsch.isEmpty) return null;
  return (
    frage: s.satz.replaceRange(von, bis, '___'),
    antwort: richtig,
    falsch: falsch.toList(),
    hinweis: s.hinweis,
  );
}

// ── konn_artikel ───────────────────────────────────────────────────────────

const _artikelFormen = {
  'genitiv': (bestimmt: {'des', 'der'}, unbestimmt: {'eines', 'einer'}),
  'dativ': (bestimmt: {'dem', 'der', 'den'}, unbestimmt: {'einem', 'einer'}),
  'akkusativ': (
    bestimmt: {'den', 'die', 'das'},
    unbestimmt: {'einen', 'eine', 'ein'},
  ),
};

/// Präposition + Artikel: «wegen ___ Regens» (Genitiv · bestimmt) ⇒ des.
/// Kasus und bestimmt/unbestimmt stehen im Hinweis — das Nomen im Satz
/// entscheidet dann über genau eine Form.
List<_Tippen> _artikel(
  Map<String, dynamic> e,
  Map<String, Map<String, dynamic>> byId,
) {
  final k = _kasus(e);
  final formen = _artikelFormen[k];
  if (k == null || formen == null) return const [];
  final aus = <_Tippen>[];
  for (final s in _saetze(e, byId)) {
    final teile = _teile(s.zeile['wort'] as String);
    if (teile.isEmpty) continue;
    final f = _fundstellen(s, [teile.first]);
    if (f.length != 1) continue;
    final i = f.single;
    if (teile.length > 1 &&
        _fundstellen(s, teile.sublist(1), ab: i + 1).isEmpty) {
      continue;
    }
    final w = s.woerter;
    if (i + 2 >= w.length || !_zusammenhaengend(s, i, i + 2)) continue;
    final art = w[i + 1][0]!;
    final bestimmt = formen.bestimmt.contains(art);
    if (!bestimmt && !formen.unbestimmt.contains(art)) continue;
    final kasus = _kasusName[k]!;
    aus.add((
      frage: _luecke(s, i + 1, i + 1),
      antwort: art,
      // Mit Übersetzung: «anhand der Fotos» / «des Fotos» unterscheidet nur
      // die Zahl (عکس‌ها / عکس).
      hinweis: {
        'fa':
            '${s.hinweis['fa']}\n$kasus · '
            '${bestimmt ? 'حرف تعریف معین (der/die/das)' : 'حرف تعریف نامعین (ein/eine)'}',
        'en':
            '${s.hinweis['en']}\n$kasus · '
            '${bestimmt ? 'definite article' : 'indefinite article'}',
      },
    ));
  }
  return aus;
}

// ── öffentliche Schnittstelle ──────────────────────────────────────────────

bool konnektorUebungPasst(
  String uebung,
  Map<String, dynamic> e,
  Map<String, Map<String, dynamic>> byId,
) {
  if (_zeilen(e).isEmpty) return false;
  return switch (uebung) {
    uebungKonnUmgekehrt ||
    uebungKonnSchreiben => _bedeutungen(e, byId).isNotEmpty,
    uebungKonnLuecke => _luecken(e, byId).isNotEmpty,
    uebungKonnSatzbau => _satzteile(e, byId).any(_satzbauEindeutig),
    uebungKonnVerbstelle => _verbstellen(e, byId).isNotEmpty,
    uebungKonnArtikel => _artikel(e, byId).isNotEmpty,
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
    case uebungKonnUmgekehrt:
    case uebungKonnSchreiben:
      final l = _bedeutungen(e, byId);
      if (l.isEmpty) return null;
      final x = zufaellig(l);
      final zweiteilig = x.antwort.contains('…');
      final kopf = [x.art, ?x.muster].join(' · ');
      if (uebung == uebungKonnUmgekehrt) {
        // Vorderseite: Bedeutung (+ Art, Muster); Rückseite: Konnektor.
        return UebungFrage(
          wortId: id,
          uebung: uebung,
          frage: kopf,
          hinweis: x.bedeutung,
          antwort: [
            x.antwort,
            for (final a in x.auch)
              if (_vergleich(a) != _vergleich(x.antwort)) a,
          ].join(' / '),
          aufdecken: true,
        );
      }
      // Immer getippt (uebungenImmerSchreiben).
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: zweiteilig ? '___ … ___' : '___',
        hinweis: {
          'fa': '${x.bedeutung['fa']} · $kopf',
          'en': '${x.bedeutung['en']} · $kopf',
        },
        antwort: x.antwort,
        auchRichtig: x.auch,
        // Regel Lukas 2026-12-20: was genau getippt wird.
        form: zweiteilig
            ? const {
                'fa': 'بنویس: کلمه‌ی ربط دوقسمتی (هر دو قسمت، با …)',
                'en': 'Write: the two-part connector (both parts, with …)',
              }
            : _konnForm(x.antwort),
      );
    case uebungKonnLuecke:
      // Immer getippt, ohne Übersetzung (Lukas 2026-12-17).
      final l = _luecken(e, byId);
      if (l.isEmpty) return null;
      final x = zufaellig(l);
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: x.frage,
        hinweis: x.hinweis['fa']!.isEmpty ? null : x.hinweis,
        antwort: x.antwort,
        auchRichtig: _lueckeAuch(x.antwort, e),
      );
    case uebungKonnSatzbau:
      final l = _satzteile(e, byId).where(_satzbauEindeutig).toList();
      if (l.isEmpty) return null;
      final t = zufaellig(l);
      List<String> gemischt;
      do {
        gemischt = [...t.woerter]..shuffle(r);
      } while (gemischt.join(' ') == t.woerter.join(' '));
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: _ohneTeil(t),
        hinweis: t.satz.hinweis,
        antwort: t.woerter.join(' '),
        bausteine: gemischt,
      );
    case uebungKonnVerbstelle:
      final l = _verbstellen(e, byId);
      if (l.isEmpty) return null;
      final x = zufaellig(l);
      final falsch = [...x.falsch]..shuffle(r);
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: x.frage,
        hinweis: x.hinweis,
        antwort: x.antwort,
        optionen: [x.antwort, ...falsch.take(3)]..shuffle(r),
      );
    case uebungKonnArtikel:
      // Immer getippt (Lukas 2026-12-17: «آرتیکل را املا کند»).
      final l = _artikel(e, byId);
      if (l.isEmpty) return null;
      final x = zufaellig(l);
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: x.frage,
        hinweis: x.hinweis,
        antwort: x.antwort,
      );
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
        bausteine: bausteineGemischt(x.teile, r),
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

/// Form von konn_schreiben: «فقط کلمه‌ی ربط» + Zahl der Wörter, wenn mehr
/// als eins («außer zu» ⇒ ۲ کلمه) — Regel Lukas 2026-12-20.
Map<String, String> _konnForm(String antwort) {
  final n = antwort.trim().split(RegExp(r'\s+')).length;
  if (n == 1) return uebungForm(['konnektor']);
  const z = '۰۱۲۳۴۵۶۷۸۹';
  final fa = '$n'.split('').map((c) => z[int.parse(c)]).join();
  return {
    'fa': 'فقط کلمه‌ی ربط — $fa کلمه',
    'en': 'Only the connector — $n words',
  };
}
