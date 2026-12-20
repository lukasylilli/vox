// FILE: lib/features/leitner/data/trenn_satz_fragen.dart
// PHASE: Übungen je Deck — Deck ⑤ Trennbare und untrennbare Verben, zweite
//        Runde (Lukas 2026-12-20, Liste in docs/zukunft/UEBUNGEN.md «۴ع»)
// PURPOSE: Neun Übungen nur dieses Decks, alle im Satz (Lukas: «تمرین ها
//          بهتره در جمله باشن»). Seine Liste: Bedeutung · Bedeutung umgekehrt ·
//          Rechtschreibung · Konjugation · Stelle des Verbzusatzes in allen
//          Strukturen (Hauptsatz, Modalverb, dass/weil, zu …) · Satz aus
//          gemischten Wörtern (das Wichtigste). Dazu (Entwurf Claude, von
//          Lukas freigegeben): Struktur umbauen · richtig oder falsch ·
//          Doppelverben (übersetzen / übersetzen).
//          Sätze: assets/data/trennbar_uebungen.json ⇒ Index-Feld `tb`
//          ([[…]] Verbteile, {T:…} abgetrennter Verbzusatz; stelle = drei
//          falsche Anordnungen, falsch = ein falscher Satz, umbau = derselbe
//          Satz in anderer Struktur).
//          · trenn2_bedeutung  Bedeutung des Satzes (vier Übersetzungen)
//          · trenn2_satz       nur Übersetzung (+ Grundverb) ⇒ Verbteile und
//                              Verbzusatz tippen
//          · trenn2_schreiben  Bedeutung (+ erste Buchstaben, so viele wie
//                              nötig) ⇒ Infinitiv genau tippen
//          · trenn2_verbform   Infinitiv + Zeit gegeben ⇒ Verbteile tippen
//          · trenn2_stelle     derselbe Satz viermal, nur einer richtig
//          · trenn2_umbau      Satz + neue Struktur ⇒ Verbteile tippen
//          · trenn2_fehler     richtig oder falsch?
//          · trenn2_doppel     Doppelverb: welche Bedeutung hat dieser Satz?
//          · trenn2_ordnen     Bausteine ordnen
//          Die sechs älteren Übungen des Decks (trennbar_fragen.dart) bleiben.
//          EINE richtige Antwort (Lukas 2026-12-07/17): Verbteile, die im
//          Hinweis stehen, sind nie Lücke; Ablenker nie mit ähnlicher
//          Bedeutung; weitere richtige Reihenfolgen stehen in den Daten
//          (ordnen_auch). Rein — test/trenn_satz_fragen_test.dart.
import 'dart:math';

import 'uebung_fragen.dart' show UebungFrage, bausteineGemischt, uebungForm;

const uebungTrenn2Bedeutung = 'trenn2_bedeutung';
const uebungTrenn2Satz = 'trenn2_satz';
const uebungTrenn2Schreiben = 'trenn2_schreiben';
const uebungTrenn2Verbform = 'trenn2_verbform';
const uebungTrenn2Stelle = 'trenn2_stelle';
const uebungTrenn2Umbau = 'trenn2_umbau';
const uebungTrenn2Fehler = 'trenn2_fehler';
const uebungTrenn2Doppel = 'trenn2_doppel';
const uebungTrenn2Ordnen = 'trenn2_ordnen';

const uebungenTrenn2 = {
  uebungTrenn2Bedeutung,
  uebungTrenn2Satz,
  uebungTrenn2Schreiben,
  uebungTrenn2Verbform,
  uebungTrenn2Stelle,
  uebungTrenn2Umbau,
  uebungTrenn2Fehler,
  uebungTrenn2Doppel,
  uebungTrenn2Ordnen,
};

/// Antworten von trenn2_fehler (Zeichen statt Wörter, wie refl2_fehler).
const trenn2Richtig = '✓';
const trenn2Falsch = '✗';
const _fehlerText = {
  trenn2Richtig: {'fa': 'درست', 'en': 'Correct'},
  trenn2Falsch: {'fa': 'غلط', 'en': 'Wrong'},
};

const _zeitName = {
  'praesens': 'Präsens',
  'perfekt': 'Perfekt',
  'praeteritum': 'Präteritum',
  'futur': 'Futur I',
  'imperativ': 'Imperativ',
  'modal': 'Infinitiv',
  'zu': 'zu-Infinitiv',
};

/// Name der neuen Struktur in trenn2_umbau.
const _umbauName = {
  'praesens': {'fa': 'زمان حال (Präsens)', 'en': 'Präsens'},
  'perfekt': {'fa': 'Perfekt', 'en': 'Perfekt'},
  'praeteritum': {'fa': 'Präteritum', 'en': 'Präteritum'},
  'futur': {'fa': 'Futur I', 'en': 'Futur I'},
  'modal': {'fa': 'با فعل وجهی', 'en': 'with a modal verb'},
  'neben': {'fa': 'جمله‌ی فرعی', 'en': 'subordinate clause'},
  'zu': {'fa': 'با zu', 'en': 'with zu'},
};

// ── Sätze ────────────────────────────────────────────────────────────────

/// Ein Stück eines Satzes: art '' Text · 'X' Verbteil · 'T' Verbzusatz.
class TbTeil {
  const TbTeil(this.art, this.text);
  final String art;
  final String text;
}

final _re = RegExp(r'\[\[(.+?)\]\]|\{T:([^}]+)\}');

List<TbTeil> tbTeile(String satz) {
  final out = <TbTeil>[];
  var pos = 0;
  for (final m in _re.allMatches(satz)) {
    if (m.start > pos) out.add(TbTeil('', satz.substring(pos, m.start)));
    out.add(
      m.group(1) != null ? TbTeil('X', m.group(1)!) : TbTeil('T', m.group(2)!),
    );
    pos = m.end;
  }
  if (pos < satz.length) out.add(TbTeil('', satz.substring(pos)));
  return out;
}

String _sauber(List<TbTeil> t) => t.map((x) => x.text).join();

class TbUmbau {
  TbUmbau(Map u) : zeit = '${u['zeit']}', teile = tbTeile('${u['satz']}');
  final String zeit;
  final List<TbTeil> teile;
  String get text => _sauber(teile);
}

class TbSatz {
  TbSatz(Map s)
    : teile = tbTeile('${s['satz']}'),
      zeit = '${s['zeit']}',
      bau = '${s['bau']}',
      ueb = {'fa': '${s['fa']}', 'en': '${s['en']}'},
      doppel = s['art'] == 'doppel',
      ordnen = s['ordnen'] is String ? '${s['ordnen']}' : null,
      ordnenAuch = [
        for (final a in (s['ordnen_auch'] as List?) ?? const []) '$a',
      ],
      umbau = [
        for (final u in (s['umbau'] as List?) ?? const [])
          if (u is Map) TbUmbau(u),
      ],
      stelle = [for (final x in (s['stelle'] as List?) ?? const []) '$x'],
      falsch = s['falsch'] is String ? '${s['falsch']}' : null;

  final List<TbTeil> teile;
  final String zeit;
  final String bau;
  final Map<String, String> ueb;
  final bool doppel;
  final String? ordnen;
  final List<String> ordnenAuch;
  final List<TbUmbau> umbau;
  final List<String> stelle;
  final String? falsch;

  String get text => _sauber(teile);
  Iterable<TbTeil> von(String art) => teile.where((t) => t.art == art);
}

/// Bausteine von «ordnen»: fester Anfang, Bausteine, festes Ende.
typedef TbOrdnen = ({String? vorn, List<String> teile, String? hinten});

TbOrdnen tbOrdnen(String o) {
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
String tbOrdnenText(TbOrdnen o, String ende) {
  final b = StringBuffer();
  if (o.vorn != null) b.write('${o.vorn} ');
  b.write(o.teile.join(' '));
  final h = o.hinten;
  if (h != null) b.write(RegExp(r'^[,.;]').hasMatch(h) ? h : ' $h');
  b.write(ende);
  return b.toString();
}

/// Index-Feld `tb` einer Karte.
Map<String, dynamic>? _tb(Map<String, dynamic>? e) {
  final tb = e?['tb'];
  return tb is Map ? tb.cast<String, dynamic>() : null;
}

bool istTrenn2Karte(Map<String, dynamic>? e) => _tb(e) != null;

final _satzCache = Expando<List<TbSatz>>();

List<TbSatz> tbSaetze(Map<String, dynamic> e) {
  final tb = _tb(e);
  if (tb == null) return const [];
  final roh = tb['saetze'];
  if (roh is! List) return const [];
  return _satzCache[roh] ??= [
    for (final s in roh)
      if (s is Map && s['satz'] is String) TbSatz(s),
  ];
}

List<TbSatz> _eigene(Map<String, dynamic> e) => [
  for (final s in tbSaetze(e))
    if (!s.doppel) s,
];

/// Infinitiv (mit «sich»).
String tbInfinitiv(Map<String, dynamic> e) =>
    '${_tb(e)?['infinitiv'] ?? e['wort']}';

/// Infinitiv ohne «sich» — die Antwort von trenn2_schreiben.
String tbVerb(Map<String, dynamic> e) =>
    tbInfinitiv(e).replaceFirst(RegExp(r'^sich\s+'), '');

String _grund(Map<String, dynamic> e) => '${_tb(e)?['grund'] ?? tbVerb(e)}';

RegExp _wort(String w) => RegExp(
  '(?<![\\p{L}])${RegExp.escape(w)}(?![\\p{L}])',
  unicode: true,
  caseSensitive: false,
);

/// Verbteil, der wörtlich im Hinweis stünde ⇒ nie Lücke (Regel 🚫).
bool _imHinweis(TbTeil t, Set<String> hinweis) =>
    hinweis.contains(t.text.toLowerCase());

/// Lücken von trenn2_verbform: alle Verbteile außer dem Infinitiv selbst.
bool _verbformLuecke(TbTeil t, Map<String, dynamic> e) =>
    (t.art == 'X' && !_imHinweis(t, {tbVerb(e).toLowerCase()})) ||
    t.art == 'T';

/// Lücken von trenn2_satz: Verbteile und Verbzusatz außer dem Grundverb.
bool _satzLuecke(TbTeil t, Map<String, dynamic> e) =>
    (t.art == 'X' && !_imHinweis(t, {_grund(e).toLowerCase()})) ||
    t.art == 'T';

/// Lücken von trenn2_umbau: Verbteile des neuen Satzes, die nicht wörtlich
/// schon im Ausgangssatz stehen.
bool _umbauLuecke(TbTeil t, TbSatz s) =>
    (t.art == 'X' || t.art == 'T') && !_wort(t.text).hasMatch(s.text);

bool _hatDoppel(Map<String, dynamic> e) => tbSaetze(e).any((s) => s.doppel);

List<TbSatz> _passend(String uebung, Map<String, dynamic> e) {
  final mit = _eigene(e);
  return switch (uebung) {
    uebungTrenn2Bedeutung => mit,
    uebungTrenn2Satz => [
      for (final s in mit)
        if (s.teile.any((t) => _satzLuecke(t, e))) s,
    ],
    uebungTrenn2Verbform => [
      for (final s in mit)
        if (s.zeit != 'modal' && s.teile.any((t) => _verbformLuecke(t, e))) s,
    ],
    uebungTrenn2Stelle => [
      for (final s in mit)
        if (s.stelle.length >= 3) s,
    ],
    uebungTrenn2Umbau => [
      for (final s in mit)
        if (s.umbau.any((u) => u.teile.any((t) => _umbauLuecke(t, s)))) s,
    ],
    uebungTrenn2Fehler => [
      for (final s in mit)
        if (s.falsch != null) s,
    ],
    uebungTrenn2Doppel => _hatDoppel(e) ? tbSaetze(e) : const [],
    uebungTrenn2Ordnen => [
      for (final s in mit)
        if (s.ordnen != null) s,
    ],
    // Eine Frage je Karte, kein Satz nötig.
    uebungTrenn2Schreiben => mit.isEmpty ? const [] : [mit.first],
    _ => const [],
  };
}

// ── Ablenker aus anderen Karten des Decks ───────────────────────────────
final _deckCache = Expando<List<Map<String, dynamic>>>();

List<Map<String, dynamic>> _deck(Map<String, Map<String, dynamic>> byId) =>
    _deckCache[byId] ??= ([
      for (final g in byId.values)
        if (istTrenn2Karte(g) && _eigene(g).isNotEmpty) g,
    ]..sort((a, b) => '${a['id']}'.compareTo('${b['id']}')));

const _fuellwoerter = {
  'something',
  'someone',
  'somebody',
  'oneself',
  'about',
  'with',
  'from',
  'into',
  'onto',
  'over',
  'again',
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

/// Ähnliche Bedeutung (gemeinsames Wort in fa oder en) oder dasselbe
/// Grundverb ⇒ nie Ablenker.
bool tbAehnlich(Map<String, dynamic> a, Map<String, dynamic> b) =>
    _grund(a) == _grund(b) ||
    tbVerb(a) == tbVerb(b) ||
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
    if (g['id'] != e['id'] && !tbAehnlich(g, e)) _eigene(g).first.ueb,
];

/// Erste Buchstaben des Infinitivs für trenn2_schreiben: so viele, dass
/// keine Karte des Decks mit ähnlicher Bedeutung dazu passt (eine Antwort).
String tbAnfang(
  Map<String, dynamic> e,
  Map<String, Map<String, dynamic>> byId,
) {
  final w = tbVerb(e);
  final andere = [
    for (final g in _deck(byId))
      if (g['id'] != e['id'] && tbVerb(g) != w && tbAehnlich(g, e)) tbVerb(g),
  ];
  for (var n = 1; n < w.length; n++) {
    final a = w.substring(0, n).toLowerCase();
    if (!andere.any((x) => x.toLowerCase().startsWith(a))) {
      return w.substring(0, n);
    }
  }
  return w.substring(0, w.length - 1);
}

/// Bedeutung der Karte (erste Übersetzung).
Map<String, String> _bedeutung(Map<String, dynamic> e) {
  final u = (e['uebersetzung'] as Map?) ?? const {};
  String erst(Object? x) =>
      x is List && x.isNotEmpty ? '${x.first}' : (x is String ? x : '');
  return {'fa': erst(u['fa']), 'en': erst(u['en'])};
}

// ── Fragen ───────────────────────────────────────────────────────────────

bool trenn2UebungPasst(
  String uebung,
  Map<String, dynamic> e,
  Map<String, Map<String, dynamic>> byId,
) {
  if (!istTrenn2Karte(e) || !uebungenTrenn2.contains(uebung)) return false;
  if (_passend(uebung, e).isEmpty) return false;
  return switch (uebung) {
    uebungTrenn2Bedeutung => _bedeutungAblenker(e, byId).length >= 3,
    uebungTrenn2Schreiben => _bedeutung(e)['fa']!.isNotEmpty,
    _ => true,
  };
}

/// Übersetzung als Hinweis, optional mit Zusatz.
Map<String, String> _hinweis(TbSatz s, [String? fa, String? en]) => {
  'fa': fa == null ? s.ueb['fa']! : '${s.ueb['fa']} · $fa',
  'en': en == null ? s.ueb['en']! : '${s.ueb['en']} · $en',
};

UebungFrage? trenn2UebungFrage(
  String uebung,
  Map<String, dynamic> e,
  Map<String, Map<String, dynamic>> byId, {
  required Random zufall,
}) {
  if (!trenn2UebungPasst(uebung, e, byId)) return null;
  final r = zufall;
  final id = e['id'] as String;
  final kandidaten = _passend(uebung, e);
  final s = kandidaten[r.nextInt(kandidaten.length)];
  final zeit = _zeitName[s.zeit] ?? s.zeit;

  // Lücken mit mehreren Feldern in [teile]: [wahl] wählt die Stücke.
  UebungFrage felder(
    List<TbTeil> teile,
    bool Function(TbTeil t) wahl,
    String Function(TbTeil t) beschr, {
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

  UebungFrage auswahl(Map<String, String> richtig, List<Map<String, String>> abl,
      {required String frage}) {
    final alle = [richtig, ...abl]..shuffle(r);
    final text = <String, Map<String, String>>{
      for (final (i, u) in alle.indexed) '#$i': u,
    };
    return UebungFrage(
      wortId: id,
      uebung: uebung,
      frage: frage,
      antwort: text.entries.firstWhere((x) => identical(x.value, richtig)).key,
      optionen: text.keys.toList(),
      optionenText: text,
    );
  }

  switch (uebung) {
    case uebungTrenn2Bedeutung:
      final abl = _bedeutungAblenker(e, byId)..shuffle(r);
      return auswahl(s.ueb, abl.take(3).toList(), frage: s.text);
    case uebungTrenn2Satz:
      final grund = _grund(e);
      return felder(
        s.teile,
        (t) => _satzLuecke(t, e),
        (t) => t.art == 'T' ? 'Verbzusatz' : '$grund ($zeit)',
        hinweis: _hinweis(s, 'زمان: $zeit', zeit),
      );
    case uebungTrenn2Verbform:
      final inf = tbVerb(e);
      return felder(
        s.teile,
        (t) => _verbformLuecke(t, e),
        (t) => t.art == 'T' ? 'Verbzusatz' : 'Verb',
        hinweis: _hinweis(s, '$inf · زمان: $zeit', '$inf · $zeit'),
      );
    case uebungTrenn2Schreiben:
      final b = _bedeutung(e);
      final anfang = tbAnfang(e, byId);
      final sich = tbInfinitiv(e).startsWith('sich ');
      // Regel Lukas 2026-12-20: die Frage sagt, was genau getippt wird —
      // das ganze Verb (mit sich), nicht nur der Rest nach den Buchstaben.
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: '___',
        form: uebungForm([if (sich) 'sich', 'infinitiv']),
        hinweis: {
          'fa': '${b['fa']} · با «$anfang» شروع می‌شود',
          'en': '${b['en']} · starts with «$anfang»',
        },
        antwort: sich ? 'sich ${tbVerb(e)}' : tbVerb(e),
      );
    case uebungTrenn2Stelle:
      final optionen = [s.text, ...s.stelle.take(3)]..shuffle(r);
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: '${tbInfinitiv(e)} …',
        hinweis: s.ueb,
        antwort: s.text,
        optionen: optionen,
      );
    case uebungTrenn2Umbau:
      final us = [
        for (final u in s.umbau)
          if (u.teile.any((t) => _umbauLuecke(t, s))) u,
      ];
      final u = us[r.nextInt(us.length)];
      final name = _umbauName[u.zeit] ?? {'fa': u.zeit, 'en': u.zeit};
      return felder(
        u.teile,
        (t) => _umbauLuecke(t, s),
        (t) => t.art == 'T' ? 'Verbzusatz' : 'Verb',
        hinweis: {
          'fa': 'همین جمله: ${name['fa']} · ${s.ueb['fa']}',
          'en': 'The same sentence: ${name['en']} · ${s.ueb['en']}',
        },
        vorspann: '${s.text}\n⇒ ',
      );
    case uebungTrenn2Fehler:
      final zeigeFalsch = r.nextBool();
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: zeigeFalsch ? s.falsch! : s.text,
        hinweis: s.ueb,
        antwort: zeigeFalsch ? trenn2Falsch : trenn2Richtig,
        optionen: const [trenn2Richtig, trenn2Falsch],
        optionenText: _fehlerText,
      );
    case uebungTrenn2Doppel:
      // Satz der einen Form ⇒ seine Übersetzung oder die eines Satzes der
      // anderen Form desselben Verbs (trennbar ⇄ untrennbar).
      final andere = [
        for (final g in tbSaetze(e))
          if (g.doppel != s.doppel && g.ueb['fa'] != s.ueb['fa']) g.ueb,
      ];
      return auswahl(s.ueb, [andere[r.nextInt(andere.length)]], frage: s.text);
    case uebungTrenn2Ordnen:
      final o = tbOrdnen(s.ordnen!);
      final text = s.text;
      final ende = RegExp(r'[.?!]$').hasMatch(text)
          ? text.substring(text.length - 1)
          : '';
      final richtig = o.teile.join(' ');
      final auch = [for (final a in s.ordnenAuch) tbOrdnen(a).teile.join(' ')];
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
