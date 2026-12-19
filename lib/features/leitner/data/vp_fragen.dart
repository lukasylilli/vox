// FILE: lib/features/leitner/data/vp_fragen.dart
// PHASE: Übungen je Deck — Deck ② Verben mit Präposition
//        (Lukas 2026-12-19, Liste in docs/zukunft/UEBUNGEN.md «۴م»)
// PURPOSE: Fünf Übungen nur dieses Decks. Drei Größen (Lukas): Verb ·
//          Präposition · Bedeutung — meist ist eine gegeben, zwei sind
//          gefragt; immer im Satz, mit verschiedenen Pronomen und Zeiten
//          (Sätze: assets/data/verb_praep_uebungen.json ⇒ Index-Feld `vp`).
//          · vp_wahl_verb    Präposition + Bedeutung gegeben ⇒ welches Verb?
//                            Satz mit Lücke(n) für das Verb, vier Verben
//          · vp_satz         Bedeutung gegeben ⇒ Verbform UND Präposition
//                            tippen (mehrere Felder; Zeit + erster Buchstabe
//                            des Verbs im Hinweis)
//          · vp_da           da-Wort im Satz (darauf, daran …), vier
//          · vp_unterschied  Verb mit mehreren Präpositionen (sich freuen
//                            auf / über): welche passt in DIESEN Satz?
//          · vp_fest         feste Präposition oder mehrere? (Lukas:
//                            «آیا فعل و حرف اضافه همیشه با هم‌اند یا نه»)
//          Dazu für Deck ② aus nva_fragen.dart: املا، معنی در جمله، معنی
//          برعکس، حرف اضافه در جای خالی — und aus uebung_fragen.dart:
//          Akk/Dat (praep_kasus), Präposition, Fragewort.
//          EINE richtige Antwort (Lukas 2026-12-07/17): Ablenker nie mit
//          derselben Präposition, nie mit ähnlicher Bedeutung; gleiche
//          Bedeutung bei Schwesterkarten (sich bewerben um/auf) ⇒ erster
//          Buchstabe als Hinweis bzw. keine Frage (Regel 3). Antwort nie in
//          der Frage (Regel 🚫). Rein — test/vp_fragen_test.dart.
import 'dart:math';

import 'uebung_fragen.dart' show UebungFrage;

const uebungVpWahlVerb = 'vp_wahl_verb';
const uebungVpSatz = 'vp_satz';
const uebungVpDa = 'vp_da';
const uebungVpUnterschied = 'vp_unterschied';
const uebungVpFest = 'vp_fest';

const uebungenVp = {
  uebungVpWahlVerb,
  uebungVpSatz,
  uebungVpDa,
  uebungVpUnterschied,
  uebungVpFest,
};

/// Optionen von vp_fest (Anzeige über [UebungFrage.optionenText]).
const vpFestJa = 'fest';
const vpFestNein = 'mehrere';

const _zeitName = {
  'praesens': 'Präsens',
  'perfekt': 'Perfekt',
  'praeteritum': 'Präteritum',
  'futur': 'Futur I',
  'modal': 'Modalverb + Infinitiv',
  'imperativ': 'Imperativ',
};

/// Ablenker von vp_da — nur da-Wörter, die NICHT auch als Adverb im Satz
/// stehen können (danach «später», dabei «dabei», damit «so dass», dazu
/// «außerdem», darum «deshalb», dagegen «hingegen», davor «vorher»): sonst
/// passte mehr als eine Antwort (Lukas 2026-12-07).
const _daAblenker = ['an', 'auf', 'aus', 'für', 'über', 'von'];

/// darauf, daran, dafür … (r vor Vokal).
String vpDaWort(String praep) =>
    'da${RegExp('^[aeiouäöü]').hasMatch(praep) ? 'r' : ''}$praep';

Map<String, dynamic>? _pk(Map<String, dynamic>? e) {
  final pk = e?['praep_karte'];
  return pk is Map ? pk.cast<String, dynamic>() : null;
}

/// Verb-Karte von Deck ② (Index-Feld `vp`).
bool istVpKarte(Map<String, dynamic>? e) =>
    e != null &&
    e['vp'] is Map &&
    e['wortart'] == 'verb' &&
    _pk(e)?['praeposition'] is String &&
    _pk(e)?['ohne_praeposition'] is String;

/// «sich freuen» ⇒ «freuen».
String _kern(String s) => s.replaceFirst(RegExp(r'^sich '), '').trim();

String _ohne(Map<String, dynamic> e) => '${_pk(e)!['ohne_praeposition']}';
String _praep(Map<String, dynamic> e) => '${_pk(e)!['praeposition']}';
bool _reflexiv(Map<String, dynamic> e) => _ohne(e).startsWith('sich ');

// ── Sätze ────────────────────────────────────────────────────────────────

/// Ein Stück eines Satzes: Text, Verbteil ([[…]]) oder Präposition ({{…}}).
typedef _Stueck = ({String text, int art}); // 0 Text · 1 Verb · 2 Präp.

List<_Stueck> _stuecke(String satz) {
  final out = <_Stueck>[];
  final re = RegExp(r'\[\[(.+?)\]\]|\{\{(.+?)\}\}');
  var pos = 0;
  for (final m in re.allMatches(satz)) {
    if (m.start > pos) out.add((text: satz.substring(pos, m.start), art: 0));
    out.add(m.group(1) != null
        ? (text: m.group(1)!, art: 1)
        : (text: m.group(2)!, art: 2));
    pos = m.end;
  }
  if (pos < satz.length) out.add((text: satz.substring(pos), art: 0));
  return out;
}

typedef _Satz = ({
  List<_Stueck> stuecke,
  String zeit,
  Map<String, String> ueb,
});

List<_Satz> _saetze(Map<String, dynamic> e) {
  final vp = e['vp'];
  final roh = vp is Map ? vp['saetze'] : null;
  if (roh is! List) return const [];
  return [
    for (final s in roh)
      if (s is Map && s['satz'] is String)
        (
          stuecke: _stuecke(s['satz'] as String),
          zeit: '${s['zeit']}',
          ueb: {'fa': '${s['fa']}', 'en': '${s['en']}'},
        ),
  ];
}

/// Präposition des Satzes (genau ein {{…}}).
String? _satzPraep(_Satz s) {
  final p = [for (final t in s.stuecke) if (t.art == 2) t.text];
  return p.length == 1 ? p.single : null;
}

/// Sätze mit der Präposition selbst (mindestens ein Verbteil).
List<_Satz> _normaleSaetze(Map<String, dynamic> e) => [
      for (final s in _saetze(e))
        if (_satzPraep(s) == _praep(e) && s.stuecke.any((t) => t.art == 1))
          s,
    ];

/// Satz mit da-Wort (vp_da).
_Satz? _daSatz(Map<String, dynamic> e) {
  final da = vpDaWort(_praep(e));
  for (final s in _saetze(e)) {
    if (_satzPraep(s) == da) return s;
  }
  return null;
}

/// Satz als Text; [luecke] entscheidet je Stück, ob es «___» wird.
String _text(_Satz s, bool Function(_Stueck) luecke) =>
    [for (final t in s.stuecke) luecke(t) ? '___' : t.text].join();

// ── Zwischenspeicher je Index (byId) ─────────────────────────────────────
final _verbPoolCache = Expando<List<Map<String, dynamic>>>();
final _praepJeKernCache = Expando<Map<String, Set<String>>>();

/// Alle Verb-Karten mit Präposition im Index (nicht nur Deck ②) —
/// Ablenker für vp_wahl_verb.
List<Map<String, dynamic>> _verbPool(Map<String, Map<String, dynamic>> byId) =>
    _verbPoolCache[byId] ??= [
      for (final g in byId.values)
        if (g['wortart'] == 'verb' &&
            _pk(g)?['praeposition'] is String &&
            _pk(g)?['ohne_praeposition'] is String)
          g,
    ];

/// Kern des Verbs ⇒ alle seine Präpositionen (über alle Karten).
Map<String, Set<String>> _praepJeKern(Map<String, Map<String, dynamic>> byId) =>
    _praepJeKernCache[byId] ??= () {
      final m = <String, Set<String>>{};
      for (final g in _verbPool(byId)) {
        (m[_kern(_ohne(g)).toLowerCase()] ??= {}).add(_praep(g));
      }
      return m;
    }();

/// Schwesterkarten: gleiches Verb (mit/ohne sich gleich), andere Präposition.
List<Map<String, dynamic>> _schwestern(
        Map<String, dynamic> e, Map<String, Map<String, dynamic>> byId) =>
    [
      for (final g in _verbPool(byId))
        if (g['id'] != e['id'] &&
            _ohne(g) == _ohne(e) &&
            _praep(g) != _praep(e))
          g,
    ];

const _fuellwoerter = {
  'something', 'someone', 'somebody', 'about', 'with', 'from', 'into',
  'onto', 'over', 'sich', 'کسی', 'چیزی', 'کردن', 'بودن', 'شدن', 'داشتن',
  'دادن', 'برای', 'درباره', 'درباره‌ی',
};

Set<String> _woerter(String s, int min) => {
      for (final w in s
          .toLowerCase()
          .split(RegExp(r'[^\p{L}]+', unicode: true)))
        if (w.length >= min && !_fuellwoerter.contains(w)) w,
    };

/// Wörter ALLER Bedeutungen einer Karte in einer Sprache.
Set<String> _alleWoerter(Map<String, dynamic> e, String sprache, int min) {
  final u = ((e['uebersetzung'] as Map?) ?? const {})[sprache];
  return {
    for (final b in u is List ? u : [u])
      if (b is String) ..._woerter(b, min),
  };
}

/// Ähnliche Bedeutung (ein gemeinsames Wort in fa oder en)?
bool _aehnlich(Map<String, dynamic> a, Map<String, dynamic> b) =>
    _alleWoerter(a, 'fa', 3).intersection(_alleWoerter(b, 'fa', 3)).isNotEmpty ||
    _alleWoerter(a, 'en', 4).intersection(_alleWoerter(b, 'en', 4)).isNotEmpty;

bool _trennbar(Map<String, dynamic> e) =>
    ((e['details'] as Map?) ?? const {})['trennbar'] == true;

/// Ablenker von vp_wahl_verb: Kerne anderer Verben gleicher Art (sich /
/// trennbar), die die Präposition des Satzes NIE haben und keine ähnliche
/// Bedeutung — so passt nur das eigene Verb. Zuerst Verben desselben Decks
/// (der Lernende unterscheidet die Verben des Decks), erst wenn es zu
/// wenige sind, weitere Verben mit Präposition aus dem Index.
List<String> _verbAblenker(
    Map<String, dynamic> e, Map<String, Map<String, dynamic>> byId) {
  // nurDeck: false enthält die Deck-Verben schon.
  return _verbAblenkerAus(e, byId, nurDeck: false);
}

List<String> _verbAblenkerAus(
    Map<String, dynamic> e, Map<String, Map<String, dynamic>> byId,
    {required bool nurDeck}) {
  final kern = _kern(_ohne(e));
  final praep = _praep(e);
  final jeKern = _praepJeKern(byId);
  final out = <String>{};
  for (final g in _verbPool(byId)) {
    if (nurDeck && g['vp'] is! Map) continue;
    final k = _kern(_ohne(g));
    if (k.contains(' ') || k.toLowerCase() == kern.toLowerCase()) continue;
    if (_reflexiv(g) != _reflexiv(e) || _trennbar(g) != _trennbar(e)) {
      continue;
    }
    if (jeKern[k.toLowerCase()]?.contains(praep) ?? false) continue;
    if (_aehnlich(g, e)) continue;
    out.add(k);
  }
  return out.toList()..sort();
}

/// Erste Buchstaben des Verbs, gerade so viele, dass kein anderes Verb mit
/// derselben Präposition und ähnlicher Bedeutung passt (mindestens einer).
String _verbAnfang(
    Map<String, dynamic> e, Map<String, Map<String, dynamic>> byId) {
  final kern = _kern(_ohne(e));
  final andere = [
    for (final g in _verbPool(byId))
      if (_praep(g) == _praep(e) &&
          _kern(_ohne(g)).toLowerCase() != kern.toLowerCase() &&
          _aehnlich(g, e))
        _kern(_ohne(g)).toLowerCase(),
  ];
  for (var n = 1; n < kern.length; n++) {
    final p = kern.substring(0, n).toLowerCase();
    if (andere.every((a) => !a.startsWith(p))) return '${kern.substring(0, n)}…';
  }
  return '$kern…';
}

/// Satz von vp_unterschied: der Lücken-Satz der Karte mit der Präposition
/// als Lücke (genau einmal, nicht am Satzanfang), sonst der erste
/// Übungssatz. Keine Präposition der Schwestern sonst im Satz.
({String satz, Map<String, String> ueb})? _unterschiedSatz(
    Map<String, dynamic> e, List<String> praeps) {
  final praep = _praep(e);
  final l = e['luecke'];
  if (l is Map &&
      l['satz'] is String &&
      l['antwort'] is String &&
      l['uebersetzung'] is Map) {
    final voll =
        (l['satz'] as String).replaceFirst('___', l['antwort'] as String);
    final re = RegExp('(?<![\\p{L}])${RegExp.escape(praep)}(?![\\p{L}])',
        caseSensitive: false, unicode: true);
    final treffer = re.allMatches(voll).toList();
    if (treffer.length == 1 && treffer.single.group(0) == praep) {
      final satz = voll.replaceRange(treffer.single.start, treffer.single.end,
          '___');
      if (!praeps.any((p) => p != praep && _hat(satz, p))) {
        final u = l['uebersetzung'] as Map;
        if (u['fa'] is String && u['en'] is String) {
          return (
            satz: satz,
            ueb: {'fa': u['fa'] as String, 'en': u['en'] as String},
          );
        }
      }
    }
  }
  final n = _normaleSaetze(e);
  if (n.isEmpty) return null;
  final satz = _text(n.first, (t) => t.art == 2)
      .replaceAll(RegExp(r'\[\[|\]\]'), '');
  if (praeps.any((p) => p != praep && _hat(satz, p))) return null;
  return (satz: satz, ueb: n.first.ueb);
}

bool _hat(String text, String wort) =>
    RegExp('(?<![\\p{L}])${RegExp.escape(wort)}(?![\\p{L}])',
            caseSensitive: false, unicode: true)
        .hasMatch(text);

/// vp_unterschied: alle Präpositionen des Verbs (eigene zuerst) — nur für
/// Karten mit `unterschied` in den Daten: die Bedeutungen der Karten sagen
/// es nicht sicher (alle tragen die allgemeine Bedeutung des Verbs), und
/// bei kämpfen für / um passten beide (Regel 3: nie raten).
List<String>? _unterschiedPraep(
    Map<String, dynamic> e, Map<String, Map<String, dynamic>> byId) {
  if ((e['vp'] as Map)['unterschied'] != true) return null;
  final s = _schwestern(e, byId);
  if (s.isEmpty) return null;
  final p = {_praep(e), for (final g in s) _praep(g)};
  return p.length >= 2 ? p.toList() : null;
}

/// vp_fest: true = feste Präposition (Daten, nur sichere Fälle), false =
/// mehrere (Schwesterkarten im Index), null = keine Frage. Bei mehreren
/// Schwestern nur die erste Karte (id) — sonst stünde dieselbe Frage
/// zweimal im Deck.
bool? _fest(Map<String, dynamic> e, Map<String, Map<String, dynamic>> byId) {
  final festDaten = (e['vp'] as Map)['fest'] == true;
  final s = _schwestern(e, byId);
  if (festDaten) return s.isEmpty ? true : null;
  if (s.isEmpty) return null;
  final ids = [
    e['id'] as String,
    for (final g in s)
      if (istVpKarte(g)) g['id'] as String,
  ]..sort();
  return ids.first == e['id'] ? false : null;
}

/// Gibt es für diese Karte eine Frage dieser Übung?
bool vpUebungPasst(String uebung, Map<String, dynamic> e,
    Map<String, Map<String, dynamic>> byId) {
  if (!istVpKarte(e)) return false;
  return switch (uebung) {
    uebungVpWahlVerb =>
      _normaleSaetze(e).isNotEmpty && _verbAblenker(e, byId).length >= 3,
    uebungVpSatz => _normaleSaetze(e).isNotEmpty,
    uebungVpDa => _daSatz(e) != null,
    uebungVpUnterschied => () {
        final p = _unterschiedPraep(e, byId);
        return p != null && _unterschiedSatz(e, p) != null;
      }(),
    uebungVpFest => _fest(e, byId) != null,
    _ => false,
  };
}

UebungFrage? vpUebungFrage(
  String uebung,
  Map<String, dynamic> e,
  Map<String, Map<String, dynamic>> byId, {
  required Random zufall,
}) {
  if (!vpUebungPasst(uebung, e, byId)) return null;
  final r = zufall;
  final id = e['id'] as String;
  final praep = _praep(e);

  switch (uebung) {
    case uebungVpWahlVerb:
      final s = _normaleSaetze(e).first;
      final kern = _kern(_ohne(e));
      final deck = _verbAblenkerAus(e, byId, nurDeck: true)..shuffle(r);
      final rest = [
        for (final k in _verbAblenkerAus(e, byId, nurDeck: false))
          if (!deck.contains(k)) k
      ]..shuffle(r);
      final abl = [...deck, ...rest].take(3);
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: _text(s, (t) => t.art == 1),
        hinweis: s.ueb,
        antwort: kern,
        optionen: [kern, ...abl]..shuffle(r),
      );
    case uebungVpSatz:
      final n = _normaleSaetze(e);
      final s = n.length > 1 ? n[1] : n.first;
      final luecken = [for (final t in s.stuecke) if (t.art != 0) t];
      final verbZahl = luecken.where((t) => t.art == 1).length;
      final felder = <String>[];
      final teile = <String>[];
      var nr = 0, v = 0;
      final frage = [
        for (final t in s.stuecke)
          if (t.art == 0) t.text else '___ (${++nr})',
      ].join();
      nr = 0;
      for (final t in luecken) {
        nr++;
        if (t.art == 1) {
          v++;
          felder.add(verbZahl > 1 ? '($nr) Verb $v' : '($nr) Verb');
        } else {
          felder.add('($nr) Präposition');
        }
        teile.add(t.text);
      }
      final zeit = _zeitName[s.zeit] ?? s.zeit;
      final anfang = _verbAnfang(e, byId);
      var fa = '${s.ueb['fa']} · زمان: $zeit · شروع فعل: $anfang';
      var en = '${s.ueb['en']} · $zeit · verb starts with: $anfang';
      // Verb mit mehreren Präpositionen (sich bewerben um / auf, kämpfen
      // für / um) ⇒ auch der erste Buchstabe der Präposition, sonst passte
      // mehr als eine Antwort.
      if (_schwestern(e, byId).isNotEmpty) {
        fa = '$fa · حرف اضافه: ${praep[0]}…';
        en = '$en · preposition: ${praep[0]}…';
      }
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: frage,
        hinweis: {'fa': fa, 'en': en},
        antwort: teile.join(' · '),
        felder: felder,
        teilAntworten: teile,
      );
    case uebungVpDa:
      final s = _daSatz(e)!;
      final richtig = vpDaWort(praep);
      final verboten = {
        for (final g in _schwestern(e, byId)) vpDaWort(_praep(g)),
      };
      final kand = [
        for (final p in _daAblenker)
          if (vpDaWort(p) != richtig && !verboten.contains(vpDaWort(p)))
            vpDaWort(p),
      ]..shuffle(r);
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: _text(s, (t) => t.art == 2),
        hinweis: s.ueb,
        antwort: richtig,
        optionen: [richtig, ...kand.take(3)]..shuffle(r),
      );
    case uebungVpUnterschied:
      final praeps = _unterschiedPraep(e, byId)!;
      final s = _unterschiedSatz(e, praeps)!;
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: s.satz,
        hinweis: s.ueb,
        antwort: praep,
        optionen: [...praeps]..shuffle(r),
      );
    case uebungVpFest:
      final fest = _fest(e, byId)!;
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: '${_ohne(e)} + ?',
        antwort: fest ? vpFestJa : vpFestNein,
        optionen: const [vpFestJa, vpFestNein],
        optionenText: const {
          vpFestJa: {
            'fa': 'فقط یک حرف اضافه‌ی ثابت (feste Präposition)',
            'en': 'only one fixed preposition (feste Präposition)',
          },
          vpFestNein: {
            'fa': 'با چند حرف اضافه‌ی مختلف',
            'en': 'with several different prepositions',
          },
        },
      );
  }
  return null;
}
