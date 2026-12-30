// FILE: lib/features/leitner/data/unregelm_satz_fragen.dart
// PHASE: Übungen je Deck — Deck ⑥ Unregelmäßige Verben, zweite Runde
//        (Lukas 2026-12-21, Liste und Entwurf in docs/zukunft/UEBUNGEN.md «۴ف»)
// PURPOSE: Zwölf Übungen nur dieses Decks. Seine Liste: املا · ترجمه ·
//          ترجمه‌ی برعکس · **صرف در زمان‌های مختلف** · **صرف برای ضمیرهای
//          مختلف** — dazu (Entwurf Claude, von Lukas freigegeben): ganze
//          Tabelle · welche Form ist richtig · Imperativ · Bausteine ordnen —
//          und (Lukas, Freigabe): das konjugierte Hilfsverb im Perfekt
//          (bin/bist/ist … · habe/hast/hat …), im Konjunktiv II (wäre/hätte —
//          Niveau mindestens B2) und im Konjunktiv I (sei/habe — mindestens C1).
//          Sätze: assets/data/unregelm_uebungen.json ⇒ Index-Feld `ur`:
//          [[H:…]] Hilfsverb (haben/sein/werden), [[V:…]] konjugiertes Verb,
//          [[P:…]] Partizip II, [[I:…]] Infinitiv, [[T:…]] abgetrennter
//          Verbzusatz. zeit = praesens · praeteritum · perfekt · plusquam ·
//          futur · k2 · k1; kern = derselbe Satz in den fünf Zeiten.
//          · unr2_schreiben   Bedeutung + erste Buchstaben ⇒ Infinitiv tippen
//          · unr2_bedeutung   Satz ⇒ vier Übersetzungen
//          · unr2_satz        nur Übersetzung + Zeit ⇒ Verbteile tippen
//          · unr2_zeit        Satz ⇒ derselbe Satz in anderer Zeit, Verbteile
//          · unr2_person      Verb + Zeit + Person ⇒ eine Form tippen
//          · unr2_hilfsverb   Perfekt/Plusquamperfekt: Hilfsverb tippen
//          · unr2_hilfs_k2    Konjunktiv II Vergangenheit: Hilfsverb tippen
//          · unr2_hilfs_k1    Konjunktiv I Vergangenheit: Hilfsverb tippen
//          · unr2_tabelle     ganze Präteritum-Tabelle (sechs Felder)
//          · unr2_falle       Präteritum oder Partizip II: welche Form?
//          · unr2_imperativ   du / ihr / Sie ⇒ Imperativ tippen
//          · unr2_ordnen      Bausteine ordnen (Nebensatz mit Perfekt)
//          Die sechs älteren Übungen des Decks (unregelm_fragen.dart) bleiben.
//          Konjunktiv-Sätze kommen NUR in unr2_hilfs_k2 / _k1 vor.
//          EINE richtige Antwort (Lukas 2026-12-07/17): die Zeit steht immer
//          im Hinweis; ein Teil, der wörtlich schon in der Frage steht, ist
//          nie Lücke; nur Hochdeutsch (hat gelegen, nie «ist gelegen»);
//          Doppelformen (du fandest / fandst) zählen als richtig.
//          Rein — test/unregelm_satz_fragen_test.dart.
import 'dart:math';

import 'uebung_fragen.dart' show UebungFrage, bausteineGemischt, uebungForm;

const uebungUnr2Schreiben = 'unr2_schreiben';
const uebungUnr2Bedeutung = 'unr2_bedeutung';
const uebungUnr2Satz = 'unr2_satz';
const uebungUnr2Zeit = 'unr2_zeit';
const uebungUnr2Person = 'unr2_person';
const uebungUnr2Hilfsverb = 'unr2_hilfsverb';
const uebungUnr2HilfsK2 = 'unr2_hilfs_k2';
const uebungUnr2HilfsK1 = 'unr2_hilfs_k1';
const uebungUnr2Tabelle = 'unr2_tabelle';
const uebungUnr2Falle = 'unr2_falle';
const uebungUnr2Imperativ = 'unr2_imperativ';
const uebungUnr2Ordnen = 'unr2_ordnen';

/// In der Reihenfolge der Liste von Lukas, dahinter die übrigen.
const uebungenUnr2 = [
  uebungUnr2Schreiben,
  uebungUnr2Bedeutung,
  uebungUnr2Satz,
  uebungUnr2Zeit,
  uebungUnr2Person,
  uebungUnr2Hilfsverb,
  uebungUnr2HilfsK2,
  uebungUnr2HilfsK1,
  uebungUnr2Tabelle,
  uebungUnr2Falle,
  uebungUnr2Imperativ,
  uebungUnr2Ordnen,
];

/// Mindestniveau einer Übungsart (Lukas 2026-12-21: «اگ konj 2 باشه، سطح
/// تمرین بالا حساب میشه»): Niveau der Übung = höheres von Wort und Art.
const unr2MindestNiveau = {
  uebungUnr2HilfsK2: 'b2',
  uebungUnr2HilfsK1: 'c1',
};

const _zeitName = {
  'praesens': 'Präsens',
  'praeteritum': 'Präteritum',
  'perfekt': 'Perfekt',
  'plusquam': 'Plusquamperfekt',
  'futur': 'Futur I',
  'k2': 'Konjunktiv II (Vergangenheit)',
  'k1': 'Konjunktiv I (Vergangenheit)',
};

const _personName = {
  'ich': 'ich',
  'du': 'du',
  'er': 'er / sie / es',
  'wir': 'wir',
  'ihr': 'ihr',
  'sie': 'sie / Sie',
};

const _teilName = {
  'H': 'Hilfsverb',
  'V': 'Verb',
  'P': 'Partizip II',
  'I': 'Infinitiv',
  'T': 'Verbzusatz',
};

// ── Sätze ────────────────────────────────────────────────────────────────

/// Ein Stück eines Satzes: art '' Text · H V P I T (siehe oben).
class UrTeil {
  const UrTeil(this.art, this.text);
  final String art;
  final String text;
  bool get istVerb => art.isNotEmpty;
}

final _re = RegExp(r'\[\[([HVPIT]):([^\]]+)\]\]');

List<UrTeil> urTeile(String satz) {
  final out = <UrTeil>[];
  var pos = 0;
  for (final m in _re.allMatches(satz)) {
    if (m.start > pos) out.add(UrTeil('', satz.substring(pos, m.start)));
    out.add(UrTeil(m.group(1)!, m.group(2)!));
    pos = m.end;
  }
  if (pos < satz.length) out.add(UrTeil('', satz.substring(pos)));
  return out;
}

class UrSatz {
  UrSatz(Map s)
    : teile = urTeile('${s['satz']}'),
      zeit = '${s['zeit']}',
      kern = s['kern'] == true,
      neben = s['bau'] == 'neben',
      ueb = {'fa': '${s['fa']}', 'en': '${s['en']}'},
      ordnen = s['ordnen'] is String ? '${s['ordnen']}' : null,
      ordnenAuch = [
        for (final a in (s['ordnen_auch'] as List?) ?? const []) '$a',
      ];

  final List<UrTeil> teile;
  final String zeit;
  final bool kern;
  final bool neben;
  final Map<String, String> ueb;
  final String? ordnen;
  final List<String> ordnenAuch;

  String get text => teile.map((t) => t.text).join();
  bool get konjunktiv => zeit == 'k2' || zeit == 'k1';
  UrTeil? get hilfsverb {
    for (final t in teile) {
      if (t.art == 'H') return t;
    }
    return null;
  }
}

/// Bausteine von «ordnen»: fester Anfang, Bausteine, festes Ende.
typedef UrOrdnen = ({String? vorn, List<String> teile});

UrOrdnen urOrdnen(String o) {
  final el = [for (final x in o.split('|')) x.trim()];
  final vorn = el.first.startsWith('^') ? el.first.substring(1) : null;
  return (
    vorn: vorn,
    teile: [
      for (final x in el)
        if (!x.startsWith('^')) x,
    ],
  );
}

Map<String, dynamic>? _ur(Map<String, dynamic>? e) {
  final u = e?['ur'];
  return u is Map ? u.cast<String, dynamic>() : null;
}

bool istUnr2Karte(Map<String, dynamic>? e) => _ur(e) != null;

final _satzCache = Expando<List<UrSatz>>();

List<UrSatz> urSaetze(Map<String, dynamic> e) {
  final u = _ur(e);
  final roh = u?['saetze'];
  if (roh is! List) return const [];
  return _satzCache[roh] ??= [
    for (final s in roh)
      if (s is Map && s['satz'] is String) UrSatz(s),
  ];
}

/// Tabelle (Personen ich · du · er · wir · ihr · sie) der Karte.
Map<String, String> urTabelle(Map<String, dynamic> e, String zeit) {
  final t = _ur(e)?[zeit];
  return t is Map ? t.cast<String, String>() : const {};
}

String urInfinitiv(Map<String, dynamic> e) => '${_ur(e)?['infinitiv'] ?? ''}';
bool _sich(Map<String, dynamic> e) => _ur(e)?['sich'] == true;
bool _modal(Map<String, dynamic> e) => _ur(e)?['modal'] == true;

/// Trennbarer Teil: Präfix der Karte oder das erste Wort eines
/// zweiteiligen Verbs («spazieren gehen» ⇒ «spazieren », mit Leerzeichen).
String? _praefix(Map<String, dynamic> e) {
  final p = _ur(e)?['praefix'] as String?;
  if (p != null) return p;
  final inf = urInfinitiv(e);
  final i = inf.indexOf(' ');
  return i > 0 ? inf.substring(0, i + 1) : null;
}
String? _untrennbar(Map<String, dynamic> e) =>
    _ur(e)?['untrennbar'] as String?;

RegExp _wort(String w) => RegExp(
  '(?<![\\p{L}])${RegExp.escape(w)}(?![\\p{L}])',
  unicode: true,
  caseSensitive: false,
);

/// Steht [antwort] (als ganzes Wort) schon in [text]?
bool _verraten(String text, String antwort) => _wort(antwort).hasMatch(text);

// ── Regionale Formen und Doppelformen (zählen ebenfalls als richtig) ─────

// Nur Hochdeutsch (Lukas 2026-12-21, docs/REGELN.md 5.8): «ist gelegen /
// gesessen / gestanden / gehangen» (süddeutsch/österreichisch) ist in
// keiner Übung richtig — es steht nur als Anmerkung auf der Wortkarte.

/// du/ihr im Präteritum starker Verben: «du fandest / fandst»,
/// «du lasest / last» (Duden) — beide richtig.
List<String> _praetAuch(Map<String, dynamic> e, String person, String form) {
  if (person != 'du') return const [];
  final ich = urTabelle(e, 'praeteritum')['ich'];
  if (ich == null) return const [];
  final w = form.split(' ');
  final kern = ich.split(' ').first;
  if (kern.endsWith('te')) return const []; // schwache Endung: nur -test
  final rest = w.length > 1 ? ' ${w.sublist(1).join(' ')}' : '';
  if (w.first == '${kern}est') return ['${kern}st$rest'];
  if (w.first == '${kern}st' && RegExp(r'[dtsßz]$').hasMatch(kern)) {
    return ['${kern}est$rest'];
  }
  return const [];
}

/// Doppelformen im Präsens (Duden: «du bäckst / backst»).
const _praesensAuch = {
  'verb_backen': {'du': 'backst', 'er': 'backt'},
};

/// Zwei richtige Formen in derselben Bedeutung (Duden: «sandte / sendete»,
/// «gewandt / gewendet»). Schlüssel und Wert: nur das Verb selbst.
const _doppelformen = {
  'verb_senden': {
    'sandte': 'sendete',
    'sandtest': 'sendetest',
    'sandten': 'sendeten',
    'sandtet': 'sendetet',
    'gesandt': 'gesendet',
  },
  'verb_wenden_4': {
    'wandte': 'wendete',
    'wandtest': 'wendetest',
    'wandten': 'wendeten',
    'wandtet': 'wendetet',
    'gewandt': 'gewendet',
  },
};

/// Zweite richtige Form von [form] («hat gesandt» ⇒ «hat gesendet») —
/// auch für die älteren Übungen des Decks (unregelm_fragen.dart).
List<String> unregelmDoppelform(Object? id, String form) {
  final d = _doppelformen[id];
  if (d == null) return const [];
  final w = form.split(' ');
  final neu = [for (final x in w) d[x] ?? x].join(' ');
  return neu == form ? const [] : [neu];
}

List<String> _formAuch(
  Map<String, dynamic> e,
  String zeit,
  String person,
  String form,
) => [
  ...unregelmDoppelform(e['id'], form),
  if (zeit == 'praeteritum') ..._praetAuch(e, person, form),
  if (zeit == 'praesens') ?_praesensAuch[e['id']]?[person],
];

// ── Ablenker aus anderen Karten des Decks ───────────────────────────────
final _deckCache = Expando<List<Map<String, dynamic>>>();

List<Map<String, dynamic>> _deck(Map<String, Map<String, dynamic>> byId) =>
    _deckCache[byId] ??= ([
      for (final g in byId.values)
        if (istUnr2Karte(g) && urSaetze(g).isNotEmpty) g,
    ]..sort((a, b) => '${a['id']}'.compareTo('${b['id']}')));

const _fuellwoerter = {
  'something', 'someone', 'somebody', 'oneself', 'about', 'with', 'from',
  'into', 'onto', 'over', 'again', 'sich', 'کسی', 'چیزی', 'کردن', 'بودن',
  'شدن', 'داشتن', 'دادن', 'برای', 'آمدن', 'رفتن', 'زدن', 'گرفتن', 'خود',
};

Set<String> _woerter(String s, int min) => {
  for (final w in s.toLowerCase().split(RegExp(r'[^\p{L}]+', unicode: true)))
    if (w.length >= min && !_fuellwoerter.contains(w)) w,
};

Set<String> _bedeutungsWoerter(Map<String, dynamic> e, String sprache) {
  final u = ((e['uebersetzung'] as Map?) ?? const {})[sprache];
  return {
    for (final b in u is List ? u : [u])
      if (b is String) ..._woerter(b, sprache == 'fa' ? 3 : 4),
  };
}

/// Ähnliche Bedeutung (gemeinsames Wort in fa oder en) oder dasselbe Verb
/// ⇒ nie Ablenker, und die Anfangsbuchstaben müssen sie trennen.
bool urAehnlich(Map<String, dynamic> a, Map<String, dynamic> b) =>
    urInfinitiv(a) == urInfinitiv(b) ||
    _bedeutungsWoerter(
      a,
      'fa',
    ).intersection(_bedeutungsWoerter(b, 'fa')).isNotEmpty ||
    _bedeutungsWoerter(
      a,
      'en',
    ).intersection(_bedeutungsWoerter(b, 'en')).isNotEmpty;

/// Erste Buchstaben des Infinitivs: so viele, dass keine Karte des Decks
/// mit ähnlicher Bedeutung dazu passt (eine Antwort).
String urAnfang(
  Map<String, dynamic> e,
  Map<String, Map<String, dynamic>> byId,
) {
  final w = urInfinitiv(e);
  final andere = [
    for (final g in _deck(byId))
      if (g['id'] != e['id'] && urInfinitiv(g) != w && urAehnlich(g, e))
        urInfinitiv(g),
  ];
  for (var n = 1; n < w.length; n++) {
    final a = w.substring(0, n).toLowerCase();
    if (!andere.any((x) => x.toLowerCase().startsWith(a))) {
      return w.substring(0, n);
    }
  }
  return w.substring(0, w.length - 1);
}

Map<String, String> _bedeutung(Map<String, dynamic> e) {
  final u = (e['uebersetzung'] as Map?) ?? const {};
  String erst(Object? x) =>
      x is List && x.isNotEmpty ? '${x.first}' : (x is String ? x : '');
  return {'fa': erst(u['fa']), 'en': erst(u['en'])};
}

/// Übersetzungen anderer Karten (gleiche Zeit), nie mit ähnlicher Bedeutung.
List<Map<String, String>> _bedeutungAblenker(
  Map<String, dynamic> e,
  UrSatz s,
  Map<String, Map<String, dynamic>> byId,
) => [
  for (final g in _deck(byId))
    if (g['id'] != e['id'] && !urAehnlich(g, e))
      for (final x in urSaetze(g))
        if (x.kern && x.zeit == s.zeit && x.ueb['fa'] != s.ueb['fa']) x.ueb,
];

// ── Welche Sätze passen zu welcher Übung ─────────────────────────────────

List<UrSatz> _ohneKonj(Map<String, dynamic> e) => [
  for (final s in urSaetze(e))
    if (!s.konjunktiv) s,
];

/// Sätze für das Hilfsverb: Zeiten von [zeiten], mit Hilfsverb, das nicht
/// noch einmal im Satz steht (sonst stünde die Antwort in der Frage).
List<UrSatz> _hilfsSaetze(Map<String, dynamic> e, Set<String> zeiten) => [
  for (final s in urSaetze(e))
    if (zeiten.contains(s.zeit))
      if (s.hilfsverb case final h?)
        if (!_verraten(
          [
            for (final t in s.teile)
              if (!identical(t, h)) t.text,
          ].join(' '),
          h.text,
        ))
          s,
];

/// Paare (Ausgangssatz, neuer Satz) von unr2_zeit: dieselbe Aussage (kern)
/// in zwei Zeiten; mindestens ein Verbteil, der nicht schon dasteht.
List<(UrSatz, UrSatz)> _zeitPaare(Map<String, dynamic> e) {
  final kern = [
    for (final s in urSaetze(e))
      if (s.kern) s,
  ];
  return [
    for (final a in kern)
      for (final b in kern)
        if (a.zeit != b.zeit && b.teile.any((t) => _zeitLuecke(t, a))) (a, b),
  ];
}

bool _zeitLuecke(UrTeil t, UrSatz a) => t.istVerb && !_verraten(a.text, t.text);

/// Verben dieser Bedeutung nur in der 3. Person («das Konzert findet
/// statt» — nie «du fandest statt»): unr2_person nur er/sie, keine Tabelle.
const _nurDrittePerson = {
  'verb_stattfinden',
  'verb_gelingen',
  'verb_hinzukommen_2',
  'verb_gefrieren',
  'verb_weitergehen_2',
  'verb_stehen_6',
  'verb_geschehen',
  'verb_einfallen',
  'verb_gelten',
  'verb_schmelzen',
  'verb_brennen',
  'verb_dringen',
  'verb_fliessen',
  'verb_verderben',
  'verb_schwellen',
};

/// Verben dieser Bedeutung ohne sinnvollen Imperativ (Dinge, Vorgänge,
/// Zustände: «Gefallt!», «Tut leid!», «Liegen Sie!») — Regel 3.
const _keinImperativ = {
  'verb_stattfinden', 'verb_gelingen', 'verb_hinzukommen_2', 'verb_gefrieren',
  'verb_weitergehen_2', 'verb_stehen_6', 'verb_gefallen', 'verb_leidtun',
  'verb_wehtun', 'verb_schwerfallen', 'verb_scheinen_2', 'verb_aussterben',
  'verb_versinken', 'verb_aufwachsen', 'verb_befinden', 'verb_liegen_2',
  'verb_haengen', 'verb_entbinden_2', 'verb_kaputtgehen', 'verb_riechen_2',
  'verb_beginnen_3', 'verb_sterben', 'verb_wachsen', 'verb_heissen',
  'verb_steigen', 'verb_bekommen', 'verb_kennen', 'verb_wissen',
  'verb_leiden', 'verb_weiterkommen_2', 'verb_zunehmen', 'verb_abnehmen_11',
  'verb_geschehen', 'verb_einfallen', 'verb_gelten', 'verb_schmelzen',
  'verb_sinken', 'verb_aussehen', 'verb_klingen_2', 'verb_anfangen_3',
  'verb_abfliegen', 'verb_zurechtkommen', 'verb_bewegen_3',
  'verb_brennen', 'verb_dringen', 'verb_fliessen', 'verb_verderben',
  'verb_frieren', 'verb_gleichen', 'verb_schwellen', 'verb_uebertragen_6',
};

/// Personen von unr2_person: Form ≠ Infinitiv (sonst stünde die Antwort in
/// der Frage — «wir fahren», «sie fahren»).
List<(String, String)> _personen(Map<String, dynamic> e) {
  final inf = urInfinitiv(e);
  return [
    for (final zeit in const ['praesens', 'praeteritum'])
      for (final MapEntry(:key, :value) in urTabelle(e, zeit).entries)
        if (!_verraten(inf, value) &&
            value.split(' ').first != inf &&
            (!_nurDrittePerson.contains(e['id']) || key == 'er' || key == 'sie'))
          (zeit, key),
  ];
}

// ── unr2_falle: falsche Formen nach festen Regeln ───────────────────────

/// Schwache Formen ebenfalls richtig (gleiche Bedeutung oder eine andere
/// Bedeutung desselben Verbs: hängte/gehängt, schaffte/geschafft,
/// wiegte/gewiegt): sie sind hier nie ein falscher Ablenker.
const _auchSchwach = {
  'verb_backen',
  'verb_haengen',
  'verb_schaffen',
  'verb_wiegen_2',
  'verb_bewegen_3',
  'verb_erschrecken',
  'verb_schleifen',
  'verb_schwellen',
  'verb_weichen',
};

String _ohnePraefix(String w, String? p) =>
    p != null && w.startsWith(p) ? w.substring(p.length) : w;

const _untrennbarePraefixe = [
  'hinter', 'wider', 'unter', 'über', 'miss', 'emp', 'ent', 'ver', 'zer',
  'be', 'er', 'ge',
];

/// Bausteine des Grundverbs: (Präfix, trennbar?, Stamm, Präteritum-Stamm,
/// Partizip ohne ge- und Präfix).
({String? p, bool trennbar, String stamm, String praet, String kern})?
_grund(Map<String, dynamic> e) {
  final inf = urInfinitiv(e);
  final trenn = _praefix(e);
  final p2roh = '${_ur(e)?['partizip2'] ?? ''}';
  // Untrennbares Präfix, auch wenn die Karte es nicht nennt: Infinitiv und
  // Partizip beginnen damit, das Partizip hat kein ge- davor (bekommen,
  // begreifen, gewinnen ⇒ gewonnen).
  var untr = _untrennbar(e);
  if (untr == null && trenn == null) {
    for (final v in _untrennbarePraefixe) {
      if (inf.startsWith(v) && p2roh.startsWith(v) && !p2roh.startsWith('ge$v')) {
        untr = v;
        break;
      }
    }
  }
  final p = trenn ?? untr;
  final basis = _ohnePraefix(inf, p);
  final stamm = basis.endsWith('en')
      ? basis.substring(0, basis.length - 2)
      : (basis.endsWith('n') ? basis.substring(0, basis.length - 1) : basis);
  final er = urTabelle(e, 'praeteritum')['er'];
  final p2 = '${_ur(e)?['partizip2'] ?? ''}';
  if (er == null || p2.isEmpty || stamm.isEmpty) return null;
  final praet = _ohnePraefix(er.split(' ').first, untr);
  var kern = _ohnePraefix(p2, p);
  if (untr == null && kern.startsWith('ge')) kern = kern.substring(2);
  return (p: p, trennbar: trenn != null, stamm: stamm, praet: praet, kern: kern);
}

/// Vier Formen, genau eine richtig — oder null (zu wenige sichere Ablenker).
({String richtig, List<String> falsch})? urFalle(
  Map<String, dynamic> e,
  String form,
) {
  final g = _grund(e);
  if (g == null) return null;
  final alleFormen = <String>{
    for (final z in const ['praesens', 'praeteritum', 'k2'])
      ...urTabelle(e, z).values,
    urInfinitiv(e),
    '${_ur(e)?['partizip2']}',
  };
  String voll(String basis, {required bool partizip}) {
    if (g.p == null) return basis;
    if (g.trennbar) {
      // Partizip: ab + gefahren; Präteritum: «fuhr ab».
      return partizip ? '${g.p}$basis' : '$basis ${g.p!.trim()}';
    }
    return '${g.p}$basis';
  }

  final String richtig;
  final List<String> kandidaten;
  if (form == 'partizip2') {
    richtig = '${_ur(e)?['partizip2']}';
    // «brachte» ⇒ bracht, «wurde» ⇒ wurd (schwache/gemischte Endung weg)
    final praetKern = g.praet.endsWith('te')
        ? g.praet.substring(0, g.praet.length - 2)
        : (g.praet.endsWith('e')
              ? g.praet.substring(0, g.praet.length - 1)
              : g.praet);
    final ohneGe = [
      if (!_auchSchwach.contains(e['id'])) '${g.stamm}t',
      '${praetKern}en',
      '${praetKern}t',
      '${g.stamm}en',
    ];
    // Partizip = Infinitiv (vergessen, bekommen …) ⇒ die Antwort stünde in
    // der Frage — keine Frage zum Partizip (Regel 🚫).
    if (richtig == urInfinitiv(e)) return null;
    // Untrennbar: alle Ablenker mit demselben Anfang (ver…, be…), sonst
    // wäre die einzige Option mit dem Wortstamm der Frage die richtige.
    final untrennbar = g.p != null && !g.trennbar;
    kandidaten = [
      for (final k in ohneGe) voll(untrennbar ? k : 'ge$k', partizip: true),
      if (untrennbar) ...[
        '${g.p}${praetKern}n',
        '${g.p}${g.stamm}et',
      ],
    ];
  } else {
    if (_modal(e)) return null; // könnte/möchte wären Konjunktiv II
    richtig = urTabelle(e, 'praeteritum')['er']!;
    final p2Vokal = g.kern.endsWith('en')
        ? g.kern.substring(0, g.kern.length - 2)
        : g.kern;
    kandidaten = [
      if (!_auchSchwach.contains(e['id'])) voll('${g.stamm}te', partizip: false),
      urTabelle(e, 'praesens')['er']!,
      voll('${g.praet}te', partizip: false),
      voll(p2Vokal, partizip: false),
      voll('${g.praet}e', partizip: false),
    ];
  }
  final falsch = <String>[];
  for (final k in kandidaten) {
    if (k == richtig || falsch.contains(k)) continue;
    // nie eine Form, die im Präteritum oder Konjunktiv II richtig wäre
    if (form != 'partizip2' &&
        (urTabelle(e, 'praeteritum').values.contains(k) ||
            urTabelle(e, 'k2').values.contains(k))) {
      continue;
    }
    if (form == 'partizip2' && alleFormen.contains(k)) continue;
    falsch.add(k);
  }
  if (falsch.length < 3) return null;
  return (richtig: richtig, falsch: falsch.take(3).toList());
}

// ── unr2_imperativ ───────────────────────────────────────────────────────

const _reflImperativ = {
  'akkusativ': {'du': 'dich', 'ihr': 'euch', 'Sie': 'sich'},
  'dativ': {'du': 'dir', 'ihr': 'euch', 'Sie': 'sich'},
};

/// Imperativ ohne «!», bei Reflexivverben mit Pronomen («Bewirb dich»,
/// «Bewerben Sie sich», «Find dich zurecht»); null ⇒ keine Frage (Modal-
/// verb, fehlende Form, Kasus des Pronomens unbekannt — Regel 3).
String? urImperativ(Map<String, dynamic> e, String person) {
  if (_modal(e) || _keinImperativ.contains(e['id'])) return null;
  final imp = _ur(e)?['imperativ'];
  if (imp is! Map) return null;
  final f = imp[person];
  if (f is! String) return null;
  final w = f.replaceAll('!', '').trim().split(RegExp(r'\s+'));
  if (_sich(e)) {
    final p = _reflImperativ[_ur(e)?['refl']]?[person];
    if (p == null) return null;
    // nach dem Verb (und nach «Sie»), vor dem Verbzusatz
    final nach = person == 'Sie' ? 2 : 1;
    if (w.length < nach) return null;
    w.insert(nach, p);
  }
  return w.join(' ');
}

/// «Fahr ab» ⇒ auch «Fahre ab» (Duden: du-Imperativ mit oder ohne -e),
/// nur wenn der Imperativ der Stamm selbst ist (nicht bei «Lies», «Nimm»).
List<String> _imperativAuch(Map<String, dynamic> e, String person, String a) {
  final out = <String>[];
  final w = a.split(' ');
  final g = _grund(e);
  if (person == 'du' &&
      g != null &&
      !RegExp(r'[aeiouäöü]$').hasMatch(g.stamm) &&
      w.first.toLowerCase() ==
          (g.trennbar || g.p == null ? g.stamm : '${g.p}${g.stamm}')) {
    out.add([('${w.first}e'), ...w.sublist(1)].join(' '));
  }
  // «Verzeihe» ⇒ auch «Verzeih»; nicht nach d/t («Biete») und nicht nach
  // Konsonant + m/n («Atme»), dort gehört das -e dazu.
  if (person == 'du' &&
      g != null &&
      !RegExp(r'([dt]|[^aeiouäöülrh][mn])$').hasMatch(g.stamm) &&
      w.first.toLowerCase() ==
          '${g.trennbar || g.p == null ? g.stamm : '${g.p}${g.stamm}'}e') {
    out.add(
      [w.first.substring(0, w.first.length - 1), ...w.sublist(1)].join(' '),
    );
  }
  // klein geschrieben am Anfang ebenfalls richtig
  for (final x in [a, ...out]) {
    final k = x[0].toLowerCase() + x.substring(1);
    if (k != x) out.add(k);
  }
  return out;
}

// ── Fragen ───────────────────────────────────────────────────────────────

List<UrSatz> _passend(String uebung, Map<String, dynamic> e) {
  final ohne = _ohneKonj(e);
  return switch (uebung) {
    uebungUnr2Bedeutung => ohne,
    uebungUnr2Satz => [
      for (final s in ohne)
        if (s.teile.any((t) => t.istVerb)) s,
    ],
    uebungUnr2Hilfsverb => _hilfsSaetze(e, const {'perfekt', 'plusquam'}),
    uebungUnr2HilfsK2 => _hilfsSaetze(e, const {'k2'}),
    uebungUnr2HilfsK1 => _hilfsSaetze(e, const {'k1'}),
    uebungUnr2Ordnen => [
      for (final s in ohne)
        if (s.ordnen != null) s,
    ],
    _ => ohne,
  };
}

bool unr2UebungPasst(
  String uebung,
  Map<String, dynamic> e,
  Map<String, Map<String, dynamic>> byId,
) {
  if (!istUnr2Karte(e) || !uebungenUnr2.contains(uebung)) return false;
  if (_passend(uebung, e).isEmpty) return false;
  return switch (uebung) {
    uebungUnr2Schreiben => _bedeutung(e)['fa']!.isNotEmpty,
    uebungUnr2Bedeutung =>
      _passend(uebung, e).any((s) => _bedeutungAblenker(e, s, byId).length >= 3),
    uebungUnr2Zeit => _zeitPaare(e).isNotEmpty,
    uebungUnr2Person => _personen(e).isNotEmpty,
    uebungUnr2Tabelle => _tabelleFelder(e) != null,
    uebungUnr2Falle =>
      urFalle(e, 'partizip2') != null || urFalle(e, 'praeteritum') != null,
    uebungUnr2Imperativ => _imperativPersonen(e).isNotEmpty,
    _ => true,
  };
}

/// Präteritum-Tabelle (sechs Felder) — nur wenn keine Form schon in der
/// Frage (dem Infinitiv) steht.
Map<String, String>? _tabelleFelder(Map<String, dynamic> e) {
  if (_nurDrittePerson.contains(e['id'])) return null;
  final t = urTabelle(e, 'praeteritum');
  if (t.length != 6) return null;
  final inf = urInfinitiv(e);
  for (final f in t.values) {
    if (f.split(' ').first == inf) return null;
  }
  return t;
}

List<String> _imperativPersonen(Map<String, dynamic> e) => [
  for (final p in const ['du', 'ihr', 'Sie'])
    if (urImperativ(e, p) != null) p,
];

/// Form der Antwort einer konjugierten Form: Verb (+ Verbzusatz).
Map<String, String> _formKonjugiert(String antwort) => uebungForm([
  'verb',
  if (antwort.trim().contains(' ')) 'zusatz',
]);

UebungFrage? unr2UebungFrage(
  String uebung,
  Map<String, dynamic> e,
  Map<String, Map<String, dynamic>> byId, {
  required Random zufall,
}) {
  if (!unr2UebungPasst(uebung, e, byId)) return null;
  final r = zufall;
  final id = e['id'] as String;
  final inf = urInfinitiv(e);
  final infSich = _sich(e) ? 'sich $inf' : inf;

  // Lücken mit mehreren Feldern: [wahl] wählt die Verbteile.
  UebungFrage felder(
    List<UrTeil> teile,
    bool Function(UrTeil t) wahl, {
    required Map<String, String> hinweis,
    String vorspann = '',
    List<String> Function(UrTeil t)? auch,
  }) {
    final namen = <String>[], antworten = <String>[];
    final teilAuch = <List<String>>[];
    final b = StringBuffer(vorspann);
    for (final t in teile) {
      if (!wahl(t)) {
        b.write(t.text);
        continue;
      }
      antworten.add(t.text);
      teilAuch.add(auch?.call(t) ?? const []);
      namen.add('(${antworten.length}) ${_teilName[t.art]}');
      b.write('___ (${antworten.length})');
    }
    return UebungFrage(
      wortId: id,
      uebung: uebung,
      frage: b.toString(),
      hinweis: hinweis,
      antwort: antworten.join(' · '),
      felder: namen,
      teilAntworten: antworten,
      teilAuchRichtig: teilAuch,
    );
  }

  UrSatz waehle(List<UrSatz> k) => k[r.nextInt(k.length)];

  switch (uebung) {
    case uebungUnr2Schreiben:
      final b = _bedeutung(e);
      final anfang = urAnfang(e, byId);
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: '___',
        form: uebungForm([if (_sich(e)) 'sich', 'infinitiv']),
        hinweis: {
          'fa': '${b['fa']} · با «$anfang» شروع می‌شود',
          'en': '${b['en']} · starts with «$anfang»',
        },
        antwort: infSich,
      );
    case uebungUnr2Bedeutung:
      final ks = [
        for (final s in _passend(uebung, e))
          if (_bedeutungAblenker(e, s, byId).length >= 3) s,
      ];
      final s = waehle(ks);
      final abl = _bedeutungAblenker(e, s, byId)..shuffle(r);
      final alle = [s.ueb, ...abl.take(3)]..shuffle(r);
      final text = <String, Map<String, String>>{
        for (final (i, u) in alle.indexed) '#$i': u,
      };
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: s.text,
        antwort: text.entries.firstWhere((x) => identical(x.value, s.ueb)).key,
        optionen: text.keys.toList(),
        optionenText: text,
      );
    case uebungUnr2Satz:
      final s = waehle(_passend(uebung, e));
      final zeit = _zeitName[s.zeit]!;
      final anfang = urAnfang(e, byId);
      return felder(
        s.teile,
        (t) => t.istVerb,
        auch: (t) => unregelmDoppelform(id, t.text),
        hinweis: {
          'fa': '${s.ueb['fa']} · زمان: $zeit · فعل با «$anfang» شروع می‌شود',
          'en': '${s.ueb['en']} · $zeit · the verb starts with «$anfang»',
        },
      );
    case uebungUnr2Zeit:
      final paare = _zeitPaare(e);
      final (a, b) = paare[r.nextInt(paare.length)];
      final zeit = _zeitName[b.zeit]!;
      return felder(
        b.teile,
        (t) => _zeitLuecke(t, a),
        auch: (t) => unregelmDoppelform(id, t.text),
        hinweis: {
          'fa': 'همین جمله در زمان $zeit · ${b.ueb['fa']}',
          'en': 'The same sentence in the $zeit · ${b.ueb['en']}',
        },
        vorspann: '${a.text}\n⇒ ',
      );
    case uebungUnr2Person:
      final ps = _personen(e);
      final (zeit, person) = ps[r.nextInt(ps.length)];
      final antwort = urTabelle(e, zeit)[person]!;
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: '$infSich — ${_zeitName[zeit]} — ${_personName[person]}: ___',
        form: _formKonjugiert(antwort),
        antwort: antwort,
        auchRichtig: _formAuch(e, zeit, person, antwort),
      );
    case uebungUnr2Hilfsverb:
    case uebungUnr2HilfsK2:
    case uebungUnr2HilfsK1:
      final s = waehle(_passend(uebung, e));
      final h = s.hilfsverb!;
      final zeit = _zeitName[s.zeit]!;
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: [
          for (final t in s.teile) identical(t, h) ? '___' : t.text,
        ].join(),
        // Regel 3.6: was genau getippt wird — nur die konjugierte Form.
        form: const {
          'fa': 'فقط شکل صرف‌شده‌ی haben یا sein — یک کلمه',
          'en': 'Only the conjugated form of haben or sein — one word',
        },
        hinweis: {
          'fa': '${s.ueb['fa']} · زمان: $zeit',
          'en': '${s.ueb['en']} · $zeit',
        },
        antwort: h.text,
      );
    case uebungUnr2Tabelle:
      final t = _tabelleFelder(e)!;
      final personen = t.keys.toList();
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: '$infSich — Präteritum',
        antwort: [for (final p in personen) t[p]!].join(' · '),
        // Trennbar: jedes Feld «Verb + Verbzusatz» («kam an»), Regel 3.6.
        felder: [
          for (final p in personen)
            t[p]!.contains(' ')
                ? '${_personName[p]} (Verb + Verbzusatz)'
                : _personName[p]!,
        ],
        teilAntworten: [for (final p in personen) t[p]!],
        teilAuchRichtig: [
          for (final p in personen) _formAuch(e, 'praeteritum', p, t[p]!),
        ],
      );
    case uebungUnr2Falle:
      final formen = [
        if (urFalle(e, 'praeteritum') != null) 'praeteritum',
        if (urFalle(e, 'partizip2') != null) 'partizip2',
      ];
      final form = formen[r.nextInt(formen.length)];
      final f = urFalle(e, form)!;
      final optionen = [f.richtig, ...f.falsch]..shuffle(r);
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: form == 'partizip2'
            ? '$infSich — Partizip II?'
            : '$infSich — Präteritum, er / sie / es?',
        antwort: f.richtig,
        optionen: optionen,
      );
    case uebungUnr2Imperativ:
      final ps = _imperativPersonen(e);
      final person = ps[r.nextInt(ps.length)];
      final antwort = urImperativ(e, person)!;
      final trenn = _praefix(e) != null;
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: '$infSich — Imperativ ($person): ___!',
        form: {
          'fa':
              'بنویس: فعل امری${person == 'Sie' ? ' + Sie' : ''}'
              '${_sich(e) ? ' + ضمیر انعکاسی' : ''}'
              '${trenn ? ' + تکه‌ی جداشده' : ''} — بدون «!»',
          'en':
              'Write: imperative verb${person == 'Sie' ? ' + Sie' : ''}'
              '${_sich(e) ? ' + reflexive pronoun' : ''}'
              '${trenn ? ' + separable part' : ''} — without «!»',
        },
        antwort: antwort,
        auchRichtig: _imperativAuch(e, person, antwort),
      );
    case uebungUnr2Ordnen:
      final s = waehle(_passend(uebung, e));
      final o = urOrdnen(s.ordnen!);
      final text = s.text;
      final ende = RegExp(r'[.?!]$').hasMatch(text)
          ? text.substring(text.length - 1)
          : '';
      final richtig = o.teile.join(' ');
      final auch = [for (final a in s.ordnenAuch) urOrdnen(a).teile.join(' ')];
      var gemischt = bausteineGemischt(o.teile, r);
      for (var i = 0; i < 8 && auch.contains(gemischt.join(' ')); i++) {
        gemischt = bausteineGemischt(o.teile, r);
      }
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: '${o.vorn == null ? '' : '${o.vorn} '}___$ende',
        hinweis: s.ueb,
        antwort: richtig,
        auchRichtig: auch,
        bausteine: gemischt,
      );
  }
  return null;
}
