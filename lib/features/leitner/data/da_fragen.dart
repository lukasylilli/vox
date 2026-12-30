// FILE: lib/features/leitner/data/da_fragen.dart
// PHASE: Übungen je Deck — Deck ③ Dativ und Akkusativ Verben
//        (Lukas 2026-12-19/20, Liste in docs/zukunft/UEBUNGEN.md «۴ن»)
// PURPOSE: Neun Übungen nur dieses Decks. Größen (Lukas): Nominativ ·
//          Dativ · Akkusativ (Pronomen, bestimmter/unbestimmter Artikel,
//          andere Begleiter wie dies-/jed-/solch-/mein-/kein-) · Adjektiv
//          zwischen Begleiter und Nomen · Verb · Bedeutung · Zeiten und
//          Pronomen. Eine Größe gegeben, die übrigen gefragt; getippt (املا)
//          oder Auswahl. Sätze: assets/data/dativ_akkusativ_uebungen.json ⇒
//          Index-Feld `da` ([[…]] Verbteile, <R:g|…> Satzteil mit Rolle).
//          · da_begleiter  Begleiter im Satz tippen (Grundform gegeben)
//          · da_adjektiv   Adjektiv mit Endung tippen (Grundform gegeben)
//          · da_pronomen   Satzteile ⇒ Pronomen (er/ihn/ihm/sie/ihr/es/ihnen)
//          · da_rolle      markierter Satzteil: Nominativ, Dativ oder
//                          Akkusativ? (Reihenfolge im Satz ≠ Kasus)
//          · da_verbform   Verbform tippen (Infinitiv + Zeit gegeben)
//          · da_wahl_form  ganzer Satzteil in der richtigen Form (Auswahl)
//          · da_wahl_verb  welches Verb? (Übersetzung gegeben, Auswahl)
//          · da_bedeutung  Bedeutung des Satzes (Auswahl)
//          · da_satz       nur Bedeutung + Grundformen gegeben ⇒ alle
//                          Begleiter, Adjektive und Verbteile tippen
//          · da_akk_frage  nur Doppelakkusativ (Lukas 2026-12-30): ein Akkusativ
//                          ist markiert ⇒ Wen? · Was? · Wie? (jemanden etwas
//                          lehren, jemanden einen Lügner nennen)
//          Die fünf älteren Übungen des Decks (kasus_fragen.dart) bleiben.
//          EINE richtige Antwort (Lukas 2026-12-07/17): Endungen rechnet der
//          Code aus der Grammatik (Kasus + Genus + Begleiter), die Sätze
//          werden im Test gegen dieselbe Rechnung geprüft; Ablenker nie mit
//          ähnlicher Bedeutung. Rein — test/da_fragen_test.dart.
import 'dart:math';

import 'uebung_fragen.dart' show UebungFrage;

const uebungDaBegleiter = 'da_begleiter';
const uebungDaAdjektiv = 'da_adjektiv';
const uebungDaPronomen = 'da_pronomen';
const uebungDaRolle = 'da_rolle';
const uebungDaVerbform = 'da_verbform';
const uebungDaWahlForm = 'da_wahl_form';
const uebungDaWahlVerb = 'da_wahl_verb';
const uebungDaBedeutung = 'da_bedeutung';
const uebungDaSatz = 'da_satz';

const uebungDaAkkFrage = 'da_akk_frage';

const uebungenDa = {
  uebungDaBegleiter,
  uebungDaAdjektiv,
  uebungDaPronomen,
  uebungDaRolle,
  uebungDaVerbform,
  uebungDaWahlForm,
  uebungDaWahlVerb,
  uebungDaBedeutung,
  uebungDaSatz,
  uebungDaAkkFrage,
};

const _zeitName = {
  'praesens': 'Präsens',
  'perfekt': 'Perfekt',
  'praeteritum': 'Präteritum',
  'futur': 'Futur I',
};

const _kasusName = {'N': 'Nominativ', 'D': 'Dativ', 'A': 'Akkusativ'};

// ── Grammatik: Begleiter und Adjektivendungen ───────────────────────────
// Genus/Numerus: m · f · n · p (Plural). Kasus: N · A · D.

const _bestimmt = {
  'N': {'m': 'der', 'f': 'die', 'n': 'das', 'p': 'die'},
  'A': {'m': 'den', 'f': 'die', 'n': 'das', 'p': 'die'},
  'D': {'m': 'dem', 'f': 'der', 'n': 'dem', 'p': 'den'},
};

/// Endungen der der-Wörter (dies-, jed- …) = starke Adjektivendungen.
const _stark = {
  'N': {'m': 'er', 'f': 'e', 'n': 'es', 'p': 'e'},
  'A': {'m': 'en', 'f': 'e', 'n': 'es', 'p': 'e'},
  'D': {'m': 'em', 'f': 'er', 'n': 'em', 'p': 'en'},
};

/// Endungen der ein-Wörter (ein, kein, mein …).
const _einEndung = {
  'N': {'m': '', 'f': 'e', 'n': '', 'p': 'e'},
  'A': {'m': 'en', 'f': 'e', 'n': '', 'p': 'e'},
  'D': {'m': 'em', 'f': 'er', 'n': 'em', 'p': 'en'},
};

const _schwach = {
  'N': {'m': 'e', 'f': 'e', 'n': 'e', 'p': 'en'},
  'A': {'m': 'en', 'f': 'e', 'n': 'e', 'p': 'en'},
  'D': {'m': 'en', 'f': 'en', 'n': 'en', 'p': 'en'},
};

const _pronomen = {
  'N': {'m': 'er', 'f': 'sie', 'n': 'es', 'p': 'sie'},
  'A': {'m': 'ihn', 'f': 'sie', 'n': 'es', 'p': 'sie'},
  'D': {'m': 'ihm', 'f': 'ihr', 'n': 'ihm', 'p': 'ihnen'},
};

const _einStaemme = [
  'ein',
  'kein',
  'mein',
  'dein',
  'sein',
  'ihr',
  'unser',
  'euer',
];
const _derStaemme = ['dies', 'jed', 'jen', 'welch', 'solch', 'manch', 'all'];
const _endungen = ['e', 'em', 'en', 'er', 'es'];

/// Begleiter: Grundform (der, dieser, alle, mein …) und Art.
typedef DaBegleiter = ({String lemma, String art}); // art: def · der · ein

/// Erkennt einen Begleiter (unabhängig von Groß/klein), sonst null.
DaBegleiter? daBegleiter(String wort) {
  final w = wort.toLowerCase();
  if (const ['der', 'die', 'das', 'dem', 'den'].contains(w)) {
    return (lemma: 'der', art: 'def');
  }
  for (final s in _derStaemme) {
    if (w.startsWith(s) && _endungen.contains(w.substring(s.length))) {
      return (lemma: s == 'all' ? 'alle' : '${s}er', art: 'der');
    }
  }
  for (final s in _einStaemme) {
    final st = s == 'euer' ? 'eur' : s;
    if (w == s ||
        (w.startsWith(st) && _endungen.contains(w.substring(st.length)))) {
      return (lemma: s, art: 'ein');
    }
  }
  return null;
}

/// Form des Begleiters [b] in Kasus [k] und Genus [g] (klein).
String daBegleiterForm(DaBegleiter b, String k, String g) {
  switch (b.art) {
    case 'def':
      return _bestimmt[k]![g]!;
    case 'der':
      final stamm = b.lemma == 'alle'
          ? 'all'
          : b.lemma.substring(0, b.lemma.length - 2);
      return '$stamm${_stark[k]![g]!}';
    default:
      final e = _einEndung[k]![g]!;
      if (e.isEmpty) return b.lemma;
      return '${b.lemma == 'euer' ? 'eur' : b.lemma}$e';
  }
}

/// Hinweis für die Lücke eines Begleiters: Stamm + «…» (d…, dies…, all…,
/// mein…, euer…) — nie die fertige Form.
String daBegleiterStamm(DaBegleiter b) => switch (b.art) {
  'def' => 'd…',
  'der' =>
    b.lemma == 'alle' ? 'all…' : '${b.lemma.substring(0, b.lemma.length - 2)}…',
  _ => '${b.lemma}…',
};

/// Adjektivendung nach Begleiter [b] (null = ohne Begleiter ⇒ stark).
String daAdjektivEndung(DaBegleiter? b, String k, String g) {
  if (b == null) return _stark[k]![g]!;
  if (b.art == 'ein' && g != 'p' && _einEndung[k]![g]!.isEmpty) {
    return _stark[k]![g]!; // ein alter Mann, ein neues Buch
  }
  return _schwach[k]![g]!;
}

// ── Sätze ────────────────────────────────────────────────────────────────

/// Ein Stück eines Satzes: Text, Verbteil oder Satzteil mit Rolle.
class DaTeil {
  DaTeil.text(this.text)
    : art = 0,
      rolle = null,
      genus = null,
      ohnePronomen = true;
  DaTeil.verb(this.text)
    : art = 1,
      rolle = null,
      genus = null,
      ohnePronomen = true;
  DaTeil.rolle(this.text, this.rolle, this.genus, {this.ohnePronomen = false})
    : art = 2;

  final String text;
  final int art; // 0 Text · 1 Verb · 2 Rolle
  final String? rolle; // N · D · A
  final String? genus; // m · f · n · p, null = Pronomen/ohne Übung

  /// «<A:m!|einen Lügner>»: Endungen üben, aber kein Pronomen — nach nennen,
  /// taufen … und bei Maßangaben (kosten) passt «ihn/es» nicht.
  final bool ohnePronomen;

  List<String> get woerter => text.split(' ');

  /// Begleiter (erstes Wort, nur bei mehr als einem Wort).
  DaBegleiter? get begleiter {
    if (art != 2 || genus == null) return null;
    final w = woerter;
    return w.length > 1 ? daBegleiter(w.first) : null;
  }

  /// Indizes der Adjektive (zwischen Begleiter und Nomen, klein geschrieben).
  List<int> get adjektive {
    if (art != 2 || genus == null) return const [];
    final w = woerter;
    final start = begleiter == null ? 0 : 1;
    return [
      for (var i = start; i < w.length - 1; i++)
        if (w[i].isNotEmpty && w[i][0] != w[i][0].toUpperCase()) i,
    ];
  }

  /// Adjektiv ohne Endung (alten ⇒ alt).
  String adjektivBasis(int i) {
    final e = daAdjektivEndung(begleiter, rolle!, genus!);
    final a = woerter[i];
    return a.endsWith(e) ? a.substring(0, a.length - e.length) : a;
  }

  /// Satzteil in Kasus [k] (Nomen unverändert) — für da_wahl_form.
  String inKasus(String k) {
    final w = [...woerter];
    final b = begleiter;
    if (b != null) w[0] = daBegleiterForm(b, k, genus!);
    final e = daAdjektivEndung(b, k, genus!);
    for (final i in adjektive) {
      w[i] = '${adjektivBasis(i)}$e';
    }
    return w.join(' ');
  }
}

typedef DaSatz = ({List<DaTeil> teile, String zeit, Map<String, String> ueb});

final _re = RegExp(r'\[\[(.+?)\]\]|<([NDA])(?::([mfnp])(!)?)?\|([^>]+)>');

List<DaTeil> daTeile(String satz) {
  final out = <DaTeil>[];
  var pos = 0;
  for (final m in _re.allMatches(satz)) {
    if (m.start > pos) out.add(DaTeil.text(satz.substring(pos, m.start)));
    out.add(
      m.group(1) != null
          ? DaTeil.verb(m.group(1)!)
          : DaTeil.rolle(
              m.group(5)!,
              m.group(2),
              m.group(3),
              ohnePronomen: m.group(4) != null,
            ),
    );
    pos = m.end;
  }
  if (pos < satz.length) out.add(DaTeil.text(satz.substring(pos)));
  return out;
}

/// Übungssätze der Karte (Index-Feld `da`).
List<DaSatz> daSaetze(Map<String, dynamic> e) {
  final da = e['da'];
  final roh = da is Map ? da['saetze'] : null;
  if (roh is! List) return const [];
  return [
    for (final s in roh)
      if (s is Map && s['satz'] is String)
        (
          teile: daTeile(s['satz'] as String),
          zeit: '${s['zeit']}',
          ueb: {'fa': '${s['fa']}', 'en': '${s['en']}'},
        ),
  ];
}

/// Karte von Deck ③ mit Übungssätzen.
bool istDaKarte(Map<String, dynamic>? e) =>
    e != null && e['da'] is Map && e['kasus_karte'] is Map;

/// Satz als Text; [luecke] gibt für ein Wort (Teil, Wortindex) die Lücke
/// zurück oder null (Wort bleibt). Verbteile: Wortindex -1.
String _text(DaSatz s, String? Function(DaTeil t, int i) luecke) {
  final b = StringBuffer();
  for (final t in s.teile) {
    if (t.art == 0) {
      b.write(t.text);
    } else if (t.art == 1) {
      b.write(luecke(t, -1) ?? t.text);
    } else {
      final w = t.woerter;
      b.write(
        [for (var i = 0; i < w.length; i++) luecke(t, i) ?? w[i]].join(' '),
      );
    }
  }
  return b.toString();
}

String _sauber(DaSatz s) => _text(s, (_, _) => null);

/// Satz, in dem nur [ziel] mit «…» markiert ist.
String _markiert(DaSatz s, DaTeil ziel) => _text(s, (t, i) {
  if (!identical(t, ziel)) return null;
  final w = t.woerter;
  if (w.length == 1) return '«${w.single}»';
  return i == 0
      ? '«${w[i]}'
      : i == w.length - 1
      ? '${w[i]}»'
      : null;
});

const _frageWort = {'wen': 'Wen?', 'wem': 'Wem?', 'was': 'Was?', 'wie': 'Wie?'};

/// Wort am Satzanfang groß wie im Satz (Lemma «der» ⇒ «Der»).
String _wieIm(String vorbild, String w) =>
    vorbild.isNotEmpty && vorbild[0] != vorbild[0].toLowerCase() && w.isNotEmpty
    ? '${w[0].toUpperCase()}${w.substring(1)}'
    : w;

Iterable<DaTeil> _rollen(DaSatz s) => s.teile.where((t) => t.art == 2);
Iterable<DaTeil> _mitGenus(DaSatz s) =>
    _rollen(s).where((t) => t.genus != null);

/// Teile, für die ein Pronomen stehen kann (da_pronomen).
Iterable<DaTeil> _mitPronomen(DaSatz s) =>
    _mitGenus(s).where((t) => !t.ohnePronomen);

/// Die zwei Akkusative eines Satzes (Person zuerst), sonst leer.
List<DaTeil> _zweiAkkusative(DaSatz s) {
  final a = [
    for (final t in _rollen(s))
      if (t.rolle == 'A') t,
  ];
  return a.length == 2 ? a : const [];
}

int _begleiterZahl(DaSatz s) =>
    _mitGenus(s).where((t) => t.begleiter != null).length;
int _adjektivZahl(DaSatz s) =>
    _mitGenus(s).fold(0, (n, t) => n + t.adjektive.length);
bool _hatVerb(DaSatz s) => s.teile.any((t) => t.art == 1);

/// Teil, dessen Form in N/A/D sich unterscheidet (da_wahl_form).
List<DaTeil> _formTeile(DaSatz s) => [
  for (final t in _mitGenus(s))
    if ((t.begleiter != null || t.adjektive.isNotEmpty) &&
        {
              for (final k in const ['N', 'A', 'D']) t.inKasus(k),
            }.length >=
            2)
      t,
];

/// Satzteile mit verschiedenem Text und mindestens zwei Rollen (da_rolle);
/// zwei Akkusative im Satz sind erlaubt (Doppelakkusativ).
bool _rollenEindeutig(DaSatz s) {
  final r = _rollen(s).toList();
  return r.length >= 2 &&
      {for (final t in r) t.text.toLowerCase()}.length == r.length &&
      {for (final t in r) t.rolle}.length >= 2;
}

int _satzFelder(DaSatz s) =>
    _begleiterZahl(s) +
    _adjektivZahl(s) +
    s.teile.where((t) => t.art == 1).length;

List<DaSatz> _passend(String uebung, Map<String, dynamic> e) {
  final alle = daSaetze(e);
  return switch (uebung) {
    uebungDaBegleiter => [
      for (final s in alle)
        if (_begleiterZahl(s) > 0) s,
    ],
    uebungDaAdjektiv => [
      for (final s in alle)
        if (_adjektivZahl(s) > 0) s,
    ],
    uebungDaPronomen => [
      for (final s in alle)
        if (_mitPronomen(s).isNotEmpty) s,
    ],
    uebungDaRolle => [
      for (final s in alle)
        if (_rollenEindeutig(s)) s,
    ],
    uebungDaVerbform => [
      for (final s in alle)
        if (_hatVerb(s)) s,
    ],
    uebungDaWahlForm => [
      for (final s in alle)
        if (_formTeile(s).isNotEmpty) s,
    ],
    // Futur: nur «werden» ist Lücke, der Infinitiv stünde im Satz.
    uebungDaWahlVerb => [
      for (final s in alle)
        if (_hatVerb(s) && s.zeit != 'futur') s,
    ],
    uebungDaBedeutung => alle,
    uebungDaSatz => [
      for (final s in alle)
        if (_satzFelder(s) >= 3) s,
    ],
    uebungDaAkkFrage => [
      if (_typ(e) == 'doppelakkusativ' && _fragen(e).length == 2)
        for (final s in alle)
          if (_zweiAkkusative(s).isNotEmpty) s,
    ],
    _ => const [],
  };
}

// ── Ablenker aus anderen Karten des Decks ───────────────────────────────
final _deckCache = Expando<List<Map<String, dynamic>>>();

List<Map<String, dynamic>> _deck(Map<String, Map<String, dynamic>> byId) =>
    _deckCache[byId] ??= ([
      for (final g in byId.values)
        if (istDaKarte(g) && daSaetze(g).isNotEmpty) g,
    ]..sort((a, b) => '${a['id']}'.compareTo('${b['id']}')));

const _fuellwoerter = {
  'something',
  'someone',
  'somebody',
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

/// Ähnliche Bedeutung (ein gemeinsames Wort in fa oder en) oder dasselbe
/// Verb (zwei Bedeutungskarten von geben) ⇒ nie Ablenker.
bool _aehnlich(Map<String, dynamic> a, Map<String, dynamic> b) =>
    '${a['wort']}'.toLowerCase() == '${b['wort']}'.toLowerCase() ||
    _bedeutungsWoerter(
      a,
      'fa',
    ).intersection(_bedeutungsWoerter(b, 'fa')).isNotEmpty ||
    _bedeutungsWoerter(
      a,
      'en',
    ).intersection(_bedeutungsWoerter(b, 'en')).isNotEmpty;

/// Das Verb der Karte («Bescheid geben» ⇒ «geben»).
String _verbWort(Map<String, dynamic> e) => '${e['wort']}'.split(' ').last;

/// Fragewörter der beiden Akkusative (Regel 30): [wen, was] · [wen, wie].
List<String> _fragen(Map<String, dynamic> e) => [
  for (final f in ((e['kasus_karte'] as Map?)?['fragen'] as List?) ?? const [])
    '$f',
];

String _typ(Map<String, dynamic> e) => '${(e['kasus_karte'] as Map?)?['typ']}';

/// Verben für da_wahl_verb: anderes Verb des Decks, gleicher Kasus-Typ
/// (zuerst), nie ähnliche Bedeutung, ein Wort.
({List<String> gleich, List<String> rest}) _verbAblenker(
  Map<String, dynamic> e,
  Map<String, Map<String, dynamic>> byId,
) {
  final gleich = <String>{}, rest = <String>{};
  for (final g in _deck(byId)) {
    if (g['id'] == e['id'] || _aehnlich(g, e)) continue;
    final w = '${g['wort']}';
    if (w.contains(' ') || w == _verbWort(e)) continue;
    (_typ(g) == _typ(e) ? gleich : rest).add(w);
  }
  rest.removeAll(gleich);
  return (gleich: gleich.toList(), rest: rest.toList());
}

/// Übersetzungen anderer Karten (je der erste Satz) für da_bedeutung.
List<Map<String, String>> _bedeutungAblenker(
  Map<String, dynamic> e,
  Map<String, Map<String, dynamic>> byId,
) => [
  for (final g in _deck(byId))
    if (g['id'] != e['id'] && !_aehnlich(g, e)) daSaetze(g).first.ueb,
];

// ── Fragen ───────────────────────────────────────────────────────────────

bool daUebungPasst(
  String uebung,
  Map<String, dynamic> e,
  Map<String, Map<String, dynamic>> byId,
) {
  if (!istDaKarte(e) || !uebungenDa.contains(uebung)) return false;
  if (_passend(uebung, e).isEmpty) return false;
  return switch (uebung) {
    uebungDaWahlVerb => () {
      final a = _verbAblenker(e, byId);
      return a.gleich.length + a.rest.length >= 3;
    }(),
    uebungDaBedeutung => _bedeutungAblenker(e, byId).length >= 3,
    _ => true,
  };
}

Map<String, String> _hinweis(DaSatz s, [String? fa, String? en]) => {
  'fa': fa == null ? s.ueb['fa']! : '${s.ueb['fa']} · $fa',
  'en': en == null ? s.ueb['en']! : '${s.ueb['en']} · $en',
};

List<T> _gemischt<T>(T richtig, List<T> andere, Random r, {int max = 4}) {
  final l = [...andere]..shuffle(r);
  return [richtig, ...l.take(max - 1)]..shuffle(r);
}

UebungFrage? daUebungFrage(
  String uebung,
  Map<String, dynamic> e,
  Map<String, Map<String, dynamic>> byId, {
  required Random zufall,
}) {
  if (!daUebungPasst(uebung, e, byId)) return null;
  final r = zufall;
  final id = e['id'] as String;
  final kandidaten = _passend(uebung, e);
  final s = kandidaten[r.nextInt(kandidaten.length)];

  // Lücken-Frage mit mehreren Feldern: [wahl] wählt die Wörter.
  UebungFrage felderFrage(
    bool Function(DaTeil t, int i) wahl,
    String Function(DaTeil t, int i) beschr, {
    Map<String, String>? hinweis,
  }) {
    final felder = <String>[], teile = <String>[];
    var nr = 0;
    final frage = _text(s, (t, i) {
      if (!wahl(t, i)) return null;
      nr++;
      felder.add('($nr) ${beschr(t, i)}');
      teile.add(i < 0 ? t.text : t.woerter[i]);
      return '___ ($nr)';
    });
    return UebungFrage(
      wortId: id,
      uebung: uebung,
      frage: frage,
      hinweis: hinweis ?? s.ueb,
      antwort: teile.join(' · '),
      felder: felder,
      teilAntworten: teile,
    );
  }

  bool istBegleiter(DaTeil t, int i) =>
      i == 0 && t.art == 2 && t.begleiter != null;
  bool istAdjektiv(DaTeil t, int i) =>
      i >= 0 && t.art == 2 && t.adjektive.contains(i);
  // Stamm mit «…» statt Grundform (Regel 🚫): «der» als Hinweis stünde
  // sonst bei «Der Mann» / «der Frau» schon als Antwort in der Frage.
  String begleiterLemma(DaTeil t) =>
      _wieIm(t.woerter[0], daBegleiterStamm(t.begleiter!));
  final infinitiv = '${e['wort']}';
  final zeit = _zeitName[s.zeit] ?? s.zeit;

  switch (uebung) {
    case uebungDaBegleiter:
      return felderFrage(istBegleiter, (t, _) => begleiterLemma(t));
    case uebungDaAdjektiv:
      return felderFrage(istAdjektiv, (t, i) => t.adjektivBasis(i));
    case uebungDaVerbform:
      return felderFrage(
        (t, i) => i < 0,
        (_, _) => 'Verb',
        hinweis: _hinweis(s, '$infinitiv · زمان: $zeit', '$infinitiv · $zeit'),
      );
    case uebungDaSatz:
      return felderFrage(
        (t, i) => i < 0 || istBegleiter(t, i) || istAdjektiv(t, i),
        (t, i) => i < 0
            ? '$infinitiv ($zeit)'
            : i == 0 && t.begleiter != null
            ? begleiterLemma(t)
            : t.adjektivBasis(i),
        hinweis: _hinweis(s, 'زمان: $zeit', zeit),
      );
    case uebungDaPronomen:
      final felder = <String>[], teile = <String>[];
      for (final t in _mitPronomen(s)) {
        felder.add('${t.text} ⇒');
        teile.add(_pronomen[t.rolle]![t.genus]!);
      }
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: _sauber(s),
        hinweis: s.ueb,
        antwort: teile.join(' · '),
        felder: felder,
        teilAntworten: teile,
      );
    case uebungDaRolle:
      // Ein Satzteil ist markiert ⇒ welcher Kasus? (Die Antwort steht so nie
      // in der Frage — Regel 🚫; die Reihenfolge im Satz verrät ihn nicht.)
      final rollen = _rollen(s).toList();
      // Dativ/Akkusativ zuerst (das Thema des Decks), Nominativ seltener.
      final oa = [
        for (final t in rollen)
          if (t.rolle != 'N') t,
      ];
      final ziel = oa.isNotEmpty && r.nextInt(4) != 0
          ? oa[r.nextInt(oa.length)]
          : rollen[r.nextInt(rollen.length)];
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: _markiert(s, ziel),
        hinweis: s.ueb,
        antwort: _kasusName[ziel.rolle]!,
        optionen: const ['Nominativ', 'Dativ', 'Akkusativ'],
      );
    case uebungDaAkkFrage:
      final zwei = _zweiAkkusative(s);
      final nr = r.nextInt(2);
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: _markiert(s, zwei[nr]),
        hinweis: s.ueb,
        antwort: _frageWort[_fragen(e)[nr]]!,
        optionen: _frageWort.values.toList(),
      );
    case uebungDaWahlForm:
      final ft = _formTeile(s);
      final ziel = ft[r.nextInt(ft.length)];
      final formen = <String>{
        for (final k in const ['N', 'A', 'D'])
          _wieIm(ziel.text, ziel.inKasus(k)),
      }..remove(ziel.text);
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        // der ganze Satzteil wird EINE Lücke
        frage: _text(
          s,
          (t, i) => identical(t, ziel) ? (i == 0 ? '___' : '\u0000') : null,
        ).replaceAll(' \u0000', ''),
        hinweis: s.ueb,
        antwort: ziel.text,
        optionen: _gemischt(ziel.text, formen.toList(), r),
      );
    case uebungDaWahlVerb:
      // «Bescheid geben»: das Nomen steht im Satz ⇒ gefragt ist nur «geben».
      final verb = _verbWort(e);
      // Zuerst Verben mit demselben Kasus-Typ (sonst verriete die Zahl der
      // Objekte die Antwort), erst wenn es zu wenige sind, die übrigen.
      final abl = _verbAblenker(e, byId);
      final gleich = [...abl.gleich]..shuffle(r);
      final rest = [...abl.rest]..shuffle(r);
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: _text(s, (t, i) => i < 0 ? '___' : null),
        hinweis: s.ueb,
        antwort: verb,
        optionen: [
          verb,
          ...[...gleich, ...rest].take(3),
        ]..shuffle(r),
      );
    case uebungDaBedeutung:
      final abl = _bedeutungAblenker(e, byId)..shuffle(r);
      final alle = [s.ueb, ...abl.take(3)]..shuffle(r);
      final text = <String, Map<String, String>>{
        for (final (i, u) in alle.indexed) '#$i': u,
      };
      final richtig = text.entries.firstWhere((x) => identical(x.value, s.ueb));
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: _sauber(s),
        antwort: richtig.key,
        optionen: text.keys.toList(),
        optionenText: text,
      );
  }
  return null;
}
