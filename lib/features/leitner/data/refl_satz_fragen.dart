// FILE: lib/features/leitner/data/refl_satz_fragen.dart
// PHASE: Übungen je Deck — Deck ④ Reflexivverben, zweite Runde
//        (Lukas 2026-12-20, Liste in docs/zukunft/UEBUNGEN.md «۴س»)
// PURPOSE: Elf Übungen nur dieses Decks, alle im Satz. Größen (Lukas):
//          Reflexivpronomen (alle Personen, Akk/Dat) · Verbform (Zeiten,
//          Personen) · Präposition · Verbzusatz (sich mit etwas AUS kennen) ·
//          mit oder ohne sich · Bedeutung und Bedeutung umgekehrt. Dazu
//          (Lukas): Sätze aus gemischten Wörtern (Stelle von «sich») und der
//          Unterschied «Er hat sich gewaschen» / «Er hat ihn gewaschen».
//          Sätze: assets/data/reflexiv_uebungen.json ⇒ Index-Feld `rf`
//          ([[…]] Verbteile, {P:…} Pronomen, {V:…} Präposition, {T:…}
//          Verbzusatz, {O:…} Objekt statt «sich»).
//          · refl2_pronomen  Reflexivpronomen tippen, kein Wortart-Hinweis
//          · refl2_verbform  Verbteile tippen (Infinitiv + Zeit gegeben)
//          · refl2_praep     Präposition tippen (nur Übersetzung)
//          · refl2_teil      Verbzusatz tippen (aus, an, vor …)
//          · refl2_mit_ohne  Satz mit / ohne «sich» ⇒ welche Bedeutung?
//          · refl2_kontrast  sich oder ihn/ihm/sie/ihr? (Übersetzung)
//          · refl2_bedeutung Bedeutung des Satzes (vier Übersetzungen)
//          · refl2_satz      nur Übersetzung ⇒ Pronomen, Präposition,
//                            Verbzusatz und Verbteile tippen
//          · refl2_person    derselbe Satz mit anderem Subjekt
//          · refl2_fehler    richtig oder falsch?
//          · refl2_ordnen    Bausteine ordnen
//          Die fünf älteren Übungen des Decks (reflexiv_fragen.dart) bleiben.
//          EINE richtige Antwort (Lukas 2026-12-07/17): Lücken nur, wo die
//          Übersetzung sie eindeutig macht; bei «sich» in der 3. Person ohne
//          festes «sich» nur, wenn die Übersetzung «خود» sagt; Ablenker nie
//          mit ähnlicher Bedeutung; weitere richtige Reihenfolgen stehen in
//          den Daten (ordnen_auch). Rein — test/refl_satz_fragen_test.dart.
import 'dart:math';

import 'uebung_fragen.dart' show UebungFrage, bausteineGemischt;

const uebungRefl2Pronomen = 'refl2_pronomen';
const uebungRefl2Verbform = 'refl2_verbform';
const uebungRefl2Praep = 'refl2_praep';
const uebungRefl2Teil = 'refl2_teil';
const uebungRefl2MitOhne = 'refl2_mit_ohne';
const uebungRefl2Kontrast = 'refl2_kontrast';
const uebungRefl2Bedeutung = 'refl2_bedeutung';
const uebungRefl2Satz = 'refl2_satz';
const uebungRefl2Person = 'refl2_person';
const uebungRefl2Fehler = 'refl2_fehler';
const uebungRefl2Ordnen = 'refl2_ordnen';

const uebungenRefl2 = {
  uebungRefl2Pronomen,
  uebungRefl2Verbform,
  uebungRefl2Praep,
  uebungRefl2Teil,
  uebungRefl2MitOhne,
  uebungRefl2Kontrast,
  uebungRefl2Bedeutung,
  uebungRefl2Satz,
  uebungRefl2Person,
  uebungRefl2Fehler,
  uebungRefl2Ordnen,
};

/// Antworten von refl2_fehler (Zeichen statt Wörter: «richtig» teilte
/// sonst den Wortstamm mit «richtet» im Satz — uebung_offensichtlich_test).
const refl2Richtig = '✓';
const refl2Falsch = '✗';
const _fehlerText = {
  refl2Richtig: {'fa': 'درست', 'en': 'Correct'},
  refl2Falsch: {'fa': 'غلط', 'en': 'Wrong'},
};

const _zeitName = {
  'praesens': 'Präsens',
  'perfekt': 'Perfekt',
  'praeteritum': 'Präteritum',
  'futur': 'Futur I',
  'imperativ': 'Imperativ',
};

/// Pronomen der 1./2. Person — mit «sich» an ihrer Stelle ist der Satz
/// immer falsch (refl2_fehler).
const _ersteZweite = {'mich', 'mir', 'dich', 'dir', 'uns', 'euch'};

/// Objektpronomen für refl2_kontrast und ihr Gegenstück im anderen Kasus
/// (nie ihn UND sie zusammen: «او» sagt im Persischen kein Geschlecht).
const _zwilling = {
  'ihn': 'ihm',
  'ihm': 'ihn',
  'sie': 'ihr',
  'ihr': 'sie',
  'ihnen': 'sie',
  'es': 'ihm',
};

// ── Sätze ────────────────────────────────────────────────────────────────

/// Ein Stück eines Satzes: art '' Text · 'X' Verbteil · 'P' Pronomen ·
/// 'V' Präposition · 'T' Verbzusatz · 'O' Objekt statt «sich».
class RflTeil {
  const RflTeil(this.art, this.text);
  final String art;
  final String text;
  bool get feld => art.isNotEmpty;
}

final _re = RegExp(r'\[\[(.+?)\]\]|\{([PVTO]):([^}]+)\}');

List<RflTeil> rflTeile(String satz) {
  final out = <RflTeil>[];
  var pos = 0;
  for (final m in _re.allMatches(satz)) {
    if (m.start > pos) out.add(RflTeil('', satz.substring(pos, m.start)));
    out.add(
      m.group(1) != null
          ? RflTeil('X', m.group(1)!)
          : RflTeil(m.group(2)!, m.group(3)!),
    );
    pos = m.end;
  }
  if (pos < satz.length) out.add(RflTeil('', satz.substring(pos)));
  return out;
}

String _sauber(List<RflTeil> t) => t.map((x) => x.text).join();

class RflSatz {
  RflSatz(Map s)
    : teile = rflTeile('${s['satz']}'),
      zeit = '${s['zeit']}',
      ueb = {'fa': '${s['fa']}', 'en': '${s['en']}'},
      ohne = s['art'] == 'ohne',
      ordnen = s['ordnen'] is String ? '${s['ordnen']}' : null,
      ordnenAuch = [
        for (final a in (s['ordnen_auch'] as List?) ?? const []) '$a',
      ],
      personSubjekt = s['person'] is Map
          ? '${(s['person'] as Map)['subjekt']}'
          : null,
      personTeile = s['person'] is Map
          ? rflTeile('${(s['person'] as Map)['satz']}')
          : null,
      falsch = s['falsch'] is String ? '${s['falsch']}' : null;

  final List<RflTeil> teile;
  final String zeit;
  final Map<String, String> ueb;
  final bool ohne;
  final String? ordnen;
  final List<String> ordnenAuch;
  final String? personSubjekt;
  final List<RflTeil>? personTeile;
  final String? falsch;

  String get text => _sauber(teile);
  Iterable<RflTeil> von(String art) => teile.where((t) => t.art == art);
  RflTeil? get pronomen => von('P').firstOrNull;
  RflTeil? get objekt => von('O').firstOrNull;
}

/// Bausteine von «ordnen»: fester Anfang, Bausteine, festes Ende.
typedef RflOrdnen = ({String? vorn, List<String> teile, String? hinten});

RflOrdnen rflOrdnen(String o) {
  final el = [for (final x in o.split('|')) x.trim()];
  final vorn = el.first.startsWith('^') ? el.first.substring(1) : null;
  final hinten = el.length > 1 && el.last.startsWith('^')
      ? el.last.substring(1)
      : null;
  return (
    vorn: vorn,
    teile: [
      for (final x in el)
        if (!x.startsWith('^')) x,
    ],
    hinten: hinten,
  );
}

/// Satz aus [o] (für den Test: muss den Satz selbst ergeben).
String rflOrdnenText(RflOrdnen o, String ende) {
  final b = StringBuffer();
  if (o.vorn != null) b.write('${o.vorn} ');
  b.write(o.teile.join(' '));
  final h = o.hinten;
  if (h != null) b.write(RegExp(r'^[,.;]').hasMatch(h) ? h : ' $h');
  b.write(ende);
  return b.toString();
}

/// Index-Feld `rf` einer Karte.
Map<String, dynamic>? _rf(Map<String, dynamic>? e) {
  final rf = e?['rf'];
  return rf is Map ? rf.cast<String, dynamic>() : null;
}

bool istRefl2Karte(Map<String, dynamic>? e) => _rf(e) != null;

final _satzCache = Expando<List<RflSatz>>();

List<RflSatz> rflSaetze(Map<String, dynamic> e) {
  final rf = _rf(e);
  if (rf == null) return const [];
  final roh = rf['saetze'];
  if (roh is! List) return const [];
  return _satzCache[roh] ??= [
    for (final s in roh)
      if (s is Map && s['satz'] is String) RflSatz(s),
  ];
}

String _infinitiv(Map<String, dynamic> e) =>
    '${_rf(e)?['infinitiv'] ?? e['wort']}';

/// Grundverb für die Felder von refl2_satz: ohne sich/etw., letztes Wort,
/// ohne Verbzusatz («sich auskennen» + aus ⇒ kennen).
String _grundverb(Map<String, dynamic> e) {
  final w = _infinitiv(e)
      .replaceAll(RegExp(r'\bsich\b'), '')
      .replaceAll(RegExp(r'\betw\.'), '')
      .trim()
      .split(RegExp(r'\s+'))
      .last;
  for (final s in rflSaetze(e)) {
    for (final t in s.von('T')) {
      if (w.startsWith(t.text) && w.length > t.text.length) {
        return w.substring(t.text.length);
      }
    }
  }
  return w;
}

RegExp _wort(String w) => RegExp(
  '(?<![\\p{L}])${RegExp.escape(w)}(?![\\p{L}])',
  unicode: true,
  caseSensitive: false,
);

/// Satz mit «sich», dessen Pronomen eindeutig ist: genau einmal im Satz;
/// «sich» bei einem Verb, das auch ohne «sich» vorkommt (Sätze «ohne» der
/// Karte), nur wenn die Übersetzung «خود» sagt.
bool _pronomenEindeutig(RflSatz s, bool auchOhne) {
  final p = s.pronomen;
  if (s.ohne || p == null) return false;
  if (_wort(p.text).allMatches(s.text).length != 1) return false;
  if (auchOhne && p.text.toLowerCase() == 'sich') {
    return s.ueb['fa']!.contains('خود');
  }
  return true;
}

/// Verbteil, der wörtlich im Hinweis stünde (Infinitiv «sich auskennen» ⇒
/// «auskennen», Grundverb «kennen») — bleibt sichtbar, nie Lücke (Regel 🚫).
bool _verbImHinweis(RflTeil t, Map<String, dynamic> e) {
  final w = t.text.toLowerCase();
  return w == _grundverb(e).toLowerCase() ||
      _infinitiv(e).toLowerCase().split(RegExp(r'\s+')).contains(w);
}

/// Felder von refl2_satz: Pronomen, Präposition, Verbzusatz, Verbteile.
bool _satzLuecke(RflTeil t, Map<String, dynamic> e) =>
    t.art == 'P' || t.art == 'V' || t.art == 'T' || _verbLuecke(t, e);

/// Verbteile als Lücke für refl2_verbform / refl2_satz.
bool _verbLuecke(RflTeil t, Map<String, dynamic> e) =>
    t.art == 'X' && !_verbImHinweis(t, e);

/// Felder von refl2_person: Pronomen und nur die Verbteile, die sich mit
/// dem Subjekt ändern (der Ausgangssatz steht in der Frage).
bool _personLuecke(RflTeil t, RflSatz s) =>
    t.art == 'P' || (t.art == 'X' && !_wort(t.text).hasMatch(s.text));

bool _einmal(RflSatz s, String art) =>
    s.von(art).length == 1 &&
    _wort(s.von(art).single.text).allMatches(s.text).length == 1;

bool _hatOhne(Map<String, dynamic> e) => rflSaetze(e).any((s) => s.ohne);

/// Objekt (ein Pronomen) eines Satzes ohne «sich» für refl2_kontrast.
bool _kontrastObjekt(RflSatz s) =>
    s.ohne &&
    s.objekt != null &&
    _zwilling.containsKey(s.objekt!.text) &&
    _wort(s.objekt!.text).allMatches(s.text).length == 1;

/// Satz für refl2_fehler mit «sich» statt eines Pronomens der 1./2. Person.
String? _autoFalsch(RflSatz s) {
  final p = s.pronomen;
  if (s.ohne || p == null || !_ersteZweite.contains(p.text.toLowerCase())) {
    return null;
  }
  return _sauber([
    for (final t in s.teile) identical(t, p) ? const RflTeil('P', 'sich') : t,
  ]);
}

List<RflSatz> _passend(String uebung, Map<String, dynamic> e) {
  final alle = rflSaetze(e);
  final mit = [
    for (final s in alle)
      if (!s.ohne) s,
  ];
  final auchOhne = _hatOhne(e);
  return switch (uebung) {
    uebungRefl2Pronomen => [
      for (final s in mit)
        if (_pronomenEindeutig(s, auchOhne)) s,
    ],
    uebungRefl2Verbform => [
      for (final s in mit)
        if (s.zeit != 'modal' && s.teile.any((t) => _verbLuecke(t, e))) s,
    ],
    // Präposition / Verbzusatz genau einmal im Satz (sonst stünde die
    // Antwort schon in der Frage).
    uebungRefl2Praep => [
      for (final s in mit)
        if (_einmal(s, 'V')) s,
    ],
    uebungRefl2Teil => [
      for (final s in mit)
        if (_einmal(s, 'T')) s,
    ],
    uebungRefl2MitOhne => alle.any((s) => s.ohne) ? alle : const [],
    uebungRefl2Kontrast =>
      alle.any(_kontrastObjekt)
          ? [
              for (final s in alle)
                if (_kontrastObjekt(s) ||
                    (_pronomenEindeutig(s, true) && s.pronomen!.text == 'sich'))
                  s,
            ]
          : const [],
    uebungRefl2Bedeutung => mit,
    uebungRefl2Satz => [
      for (final s in mit)
        if (s.zeit != 'modal' &&
            s.teile.any((t) => _verbLuecke(t, e)) &&
            s.teile.where((t) => _satzLuecke(t, e)).length >= 2)
          s,
    ],
    uebungRefl2Person => [
      for (final s in mit)
        // Das Pronomen ändert sich immer (Test) ⇒ mindestens ein Feld.
        if (s.personTeile != null) s,
    ],
    uebungRefl2Fehler => [
      for (final s in mit)
        if (s.falsch != null || _autoFalsch(s) != null) s,
    ],
    uebungRefl2Ordnen => [
      for (final s in alle)
        if (s.ordnen != null) s,
    ],
    _ => const [],
  };
}

// ── Ablenker aus anderen Karten des Decks ───────────────────────────────
final _deckCache = Expando<List<Map<String, dynamic>>>();

List<Map<String, dynamic>> _deck(Map<String, Map<String, dynamic>> byId) =>
    _deckCache[byId] ??= ([
      for (final g in byId.values)
        if (istRefl2Karte(g) && rflSaetze(g).any((s) => !s.ohne)) g,
    ]..sort((a, b) => '${a['id']}'.compareTo('${b['id']}')));

const _fuellwoerter = {
  'something',
  'someone',
  'somebody',
  'oneself',
  'yourself',
  'about',
  'with',
  'from',
  'into',
  'onto',
  'over',
  'sich',
  'کسی',
  'چیزی',
  'کردن',
  'بودن',
  'شدن',
  'داشتن',
  'دادن',
  'برای',
  'آمدن',
  'رفتن',
  'زدن',
  'گرفتن',
  'خود',
  'خودش',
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
/// ⇒ nie Ablenker.
bool _aehnlich(Map<String, dynamic> a, Map<String, dynamic> b) =>
    _grundverb(a) == _grundverb(b) ||
    _bedeutungsWoerter(
      a,
      'fa',
    ).intersection(_bedeutungsWoerter(b, 'fa')).isNotEmpty ||
    _bedeutungsWoerter(
      a,
      'en',
    ).intersection(_bedeutungsWoerter(b, 'en')).isNotEmpty;

List<Map<String, String>> _bedeutungAblenker(
  Map<String, dynamic> e,
  Map<String, Map<String, dynamic>> byId,
) => [
  for (final g in _deck(byId))
    if (g['id'] != e['id'] && !_aehnlich(g, e))
      rflSaetze(g).firstWhere((s) => !s.ohne).ueb,
];

// ── Fragen ───────────────────────────────────────────────────────────────

bool refl2UebungPasst(
  String uebung,
  Map<String, dynamic> e,
  Map<String, Map<String, dynamic>> byId,
) {
  if (!istRefl2Karte(e) || !uebungenRefl2.contains(uebung)) return false;
  if (_passend(uebung, e).isEmpty) return false;
  return switch (uebung) {
    uebungRefl2Bedeutung => _bedeutungAblenker(e, byId).length >= 3,
    _ => true,
  };
}

/// Übersetzung als Hinweis, optional mit Zusatz.
Map<String, String> _hinweis(RflSatz s, [String? fa, String? en]) => {
  'fa': fa == null ? s.ueb['fa']! : '${s.ueb['fa']} · $fa',
  'en': en == null ? s.ueb['en']! : '${s.ueb['en']} · $en',
};

UebungFrage? refl2UebungFrage(
  String uebung,
  Map<String, dynamic> e,
  Map<String, Map<String, dynamic>> byId, {
  required Random zufall,
}) {
  if (!refl2UebungPasst(uebung, e, byId)) return null;
  final r = zufall;
  final id = e['id'] as String;
  final kandidaten = _passend(uebung, e);
  final s = kandidaten[r.nextInt(kandidaten.length)];
  final zeit = _zeitName[s.zeit] ?? s.zeit;

  // Lücken mit mehreren Feldern in [teile]: [wahl] wählt die Stücke.
  UebungFrage felder(
    List<RflTeil> teile,
    bool Function(RflTeil t) wahl,
    String Function(RflTeil t) beschr, {
    required Map<String, String> hinweis,
    String vorspann = '',
  }) {
    final namen = <String>[], antworten = <String>[];
    final b = StringBuffer(vorspann);
    for (final t in teile) {
      if (!wahl(t)) {
        b.write(t.text);
        continue;
      }
      antworten.add(t.text);
      namen.add('(${antworten.length}) ${beschr(t)}');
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
    );
  }

  UebungFrage eineLuecke(RflTeil ziel, {List<String> optionen = const []}) =>
      UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: _sauber([
          for (final t in s.teile)
            identical(t, ziel) ? const RflTeil('', '___') : t,
        ]),
        hinweis: s.ueb,
        antwort: ziel.text,
        optionen: optionen,
      );

  switch (uebung) {
    case uebungRefl2Pronomen:
      // Getippt, kein Hinweis auf die Wortart (Falle wie refl_pronomen).
      return eineLuecke(s.pronomen!);
    case uebungRefl2Praep:
      return eineLuecke(s.von('V').single);
    case uebungRefl2Teil:
      return eineLuecke(s.von('T').single);
    case uebungRefl2Verbform:
      final inf = _infinitiv(e);
      return felder(
        s.teile,
        (t) => _verbLuecke(t, e) || t.art == 'T',
        (t) => t.art == 'X' ? 'Verb' : 'Verbzusatz',
        hinweis: _hinweis(s, '$inf · زمان: $zeit', '$inf · $zeit'),
      );
    case uebungRefl2Satz:
      final verb = _grundverb(e);
      return felder(
        s.teile,
        (t) => _satzLuecke(t, e),
        (t) => switch (t.art) {
          'P' => 'Pronomen',
          'V' => 'Präposition',
          'T' => 'Verbzusatz',
          _ => s.zeit == 'futur' ? 'werden ($zeit)' : '$verb ($zeit)',
        },
        hinweis: _hinweis(s, 'زمان: $zeit', zeit),
      );
    case uebungRefl2Person:
      final ziel = s.personSubjekt!;
      return felder(
        s.personTeile!,
        (t) => _personLuecke(t, s),
        (t) => t.art == 'P' ? 'Pronomen' : 'Verb',
        hinweis: {
          'fa': 'همین جمله با فاعل «$ziel» · ${s.ueb['fa']}',
          'en': 'The same sentence with «$ziel» · ${s.ueb['en']}',
        },
        vorspann: '${s.text}\n⇒ ',
      );
    case uebungRefl2Kontrast:
      final ziel = s.ohne ? s.objekt! : s.pronomen!;
      final String andere;
      if (s.ohne) {
        andere = _zwilling[ziel.text]!;
      } else {
        // «sich»: Objekt (und sein Gegenstück) aus den Sätzen ohne «sich».
        final o = rflSaetze(e).firstWhere(_kontrastObjekt).objekt!.text;
        return eineLuecke(
          ziel,
          optionen: ['sich', o, _zwilling[o]!]..shuffle(r),
        );
      }
      return eineLuecke(
        ziel,
        optionen: [ziel.text, 'sich', andere]..shuffle(r),
      );
    case uebungRefl2MitOhne:
      // Satz der einen Art ⇒ seine Übersetzung oder die eines Satzes der
      // anderen Art desselben Verbs (mit ⇄ ohne «sich»).
      final andere = [
        for (final g in rflSaetze(e))
          if (g.ohne != s.ohne && g.ueb['fa'] != s.ueb['fa']) g.ueb,
      ];
      final alle = [s.ueb, andere[r.nextInt(andere.length)]]..shuffle(r);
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
    case uebungRefl2Bedeutung:
      final abl = _bedeutungAblenker(e, byId)..shuffle(r);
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
    case uebungRefl2Fehler:
      final fehler = s.falsch ?? _autoFalsch(s)!;
      final zeigeFalsch = r.nextBool();
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: zeigeFalsch ? fehler : s.text,
        hinweis: s.ueb,
        antwort: zeigeFalsch ? refl2Falsch : refl2Richtig,
        optionen: const [refl2Richtig, refl2Falsch],
        optionenText: _fehlerText,
      );
    case uebungRefl2Ordnen:
      final o = rflOrdnen(s.ordnen!);
      final text = s.text;
      final ende = RegExp(r'[.?!]$').hasMatch(text)
          ? text.substring(text.length - 1)
          : '';
      final richtig = o.teile.join(' ');
      final auch = [for (final a in s.ordnenAuch) rflOrdnen(a).teile.join(' ')];
      var gemischt = bausteineGemischt(o.teile, r);
      for (var i = 0; i < 8 && auch.contains(gemischt.join(' ')); i++) {
        gemischt = bausteineGemischt(o.teile, r);
      }
      final h = o.hinten;
      final hinten = h == null
          ? ''
          : (RegExp(r'^[,.;]').hasMatch(h) ? h : ' $h');
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: '${o.vorn == null ? '' : '${o.vorn} '}___$hinten$ende',
        hinweis: s.ueb,
        antwort: richtig,
        auchRichtig: auch,
        bausteine: gemischt,
      );
  }
  return null;
}
