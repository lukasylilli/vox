// FILE: lib/features/leitner/data/positions_fragen.dart
// PHASE: Übungen je Deck — Deck ⑨ Positionsverben (Lukas 2026-12-21,
//        docs/zukunft/UEBUNGEN.md «۴ص»)
// PURPOSE: Zustand ⇄ Veränderung: liegen ⇄ legen · sitzen ⇄ sich setzen /
//          setzen · stehen ⇄ stellen · hängen (hing, gehangen) ⇄ hängen
//          (hängte, gehängt) — Lukas: «حتما این تمرین هارو تعدادشون رو خیلی
//          بیشتر کن چون خیلی مهم اند». Jede Satzkarte des Decks ist eine Übung
//          je Art (128 Satzkarten). Nur Hochdeutsch (REGELN 5.8): Perfekt mit
//          haben, nie «ist gelegen».
//          Sätze: assets/data/positionsverben_uebungen.json ⇒ Index-Feld `zv`:
//          [[V:…]] konjugiertes Verb, [[H:…]] Hilfsverb, [[P:…]] Partizip II,
//          [[A:…/g]] Artikel nach der Wechselpräposition (g = m · f · n);
//          gegen = Satzkarte des Gegenstücks, wahl = falsche Optionen,
//          falsch = falsche Fassungen des Satzes.
//          · zv_wahl       welches Verb / welches Partizip? (Auswahl)
//          · zv_partizip   Partizip II tippen (gelegen ⇄ gelegt …)
//          · zv_hilfsverb  Hilfsverb tippen (hat, nie ist)
//          · zv_kasus      Artikel tippen — Wo? + Dativ / Wohin? + Akkusativ
//          · zv_satz       nur Übersetzung + Zeit ⇒ Verbteile tippen
//          · zv_umbau      Zustand ⇒ Veränderung (und umgekehrt): Verbteile
//                          und Artikel des Gegenstücks tippen
//          · zv_fehler     richtig oder falsch?
//          Nachtrag 2026-12-21 (Lukas: «با بقیه دک ها مقایسه کن … اگ چیزی
//          هست ک بقیه دک ها دارن و این نداره، اضافه کن») — wie Deck ④–⑥:
//          · zv_bedeutung  Bedeutung des Satzes (vier Übersetzungen, eine
//                          davon das Gegenstück)
//          · zv_ordnen     Bausteine ordnen (Feld `ordnen`, weitere richtige
//                          Reihenfolgen in `ordnen_auch`)
//          · zv_schreiben  Verbkarte: Bedeutung + Wo?/Wohin? ⇒ Infinitiv
//                          (nicht auf Karten mit Deck-⑥-Rechtschreibung)
//          · zv_formen     Verbkarte: Präsens · Präteritum · Perfekt tippen
//                          (hing ⇄ hängte, gehangen ⇄ gehängt)
//          EINE richtige Antwort: die Übersetzung steht immer im Hinweis,
//          dazu bei Auswahl/Satz das Verbpaar; ein Verbteil, der wörtlich im
//          Ausgangssatz steht, ist nie Lücke. Rein —
//          test/positions_fragen_test.dart.
import 'dart:math';

import 'uebung_fragen.dart' show UebungFrage, bausteineGemischt, uebungForm;

const uebungZvWahl = 'zv_wahl';
const uebungZvPartizip = 'zv_partizip';
const uebungZvHilfsverb = 'zv_hilfsverb';
const uebungZvKasus = 'zv_kasus';
const uebungZvSatz = 'zv_satz';
const uebungZvUmbau = 'zv_umbau';
const uebungZvFehler = 'zv_fehler';
const uebungZvBedeutung = 'zv_bedeutung';
const uebungZvOrdnen = 'zv_ordnen';
const uebungZvSchreiben = 'zv_schreiben';
const uebungZvFormen = 'zv_formen';

/// In der Reihenfolge des Entwurfs (von Lukas freigegeben).
const uebungenZv = [
  uebungZvWahl,
  uebungZvPartizip,
  uebungZvHilfsverb,
  uebungZvKasus,
  uebungZvSatz,
  uebungZvUmbau,
  uebungZvFehler,
  // Nachtrag 2026-12-21 (Vergleich mit den anderen Decks).
  uebungZvBedeutung,
  uebungZvOrdnen,
  uebungZvSchreiben,
  uebungZvFormen,
];

/// Übungen auf den zehn Verbkarten (nicht auf den Satzkarten).
const _aufVerbkarte = {uebungZvSchreiben, uebungZvFormen};

const zvRichtig = '✓';
const zvFalsch = '✗';
const _fehlerText = {
  zvRichtig: {'fa': 'درست', 'en': 'Correct'},
  zvFalsch: {'fa': 'غلط', 'en': 'Wrong'},
};

const _zeitName = {
  'praesens': 'Präsens',
  'praeteritum': 'Präteritum',
  'perfekt': 'Perfekt',
  'plusquam': 'Plusquamperfekt',
};

const _teilName = {
  'V': 'Verb',
  'H': 'Hilfsverb',
  'P': 'Partizip II',
  'A': 'Artikel',
};

/// Verbpaar je Karte (Hinweis «liegen oder legen?»).
const _paar = {
  'verb_liegen': 'liegen / legen',
  'verb_liegen_2': 'liegen / legen',
  'verb_legen': 'liegen / legen',
  'verb_sitzen': 'sitzen / sich setzen / setzen',
  'verb_setzen': 'sitzen / sich setzen / setzen',
  'verb_setzen_2': 'sitzen / sich setzen / setzen',
  'verb_stehen': 'stehen / stellen',
  'verb_stellen': 'stehen / stellen',
  'verb_haengen': 'hängen (hing) / hängen (hängte)',
  'verb_haengen_5': 'hängen (hing) / hängen (hängte)',
};

/// Zustand (Wo? + Dativ) oder Veränderung (Wohin? + Akkusativ) je Karte.
const _zustandKarte = {
  'verb_liegen': true,
  'verb_liegen_2': true,
  'verb_legen': false,
  'verb_sitzen': true,
  'verb_setzen': false,
  'verb_setzen_2': false,
  'verb_stehen': true,
  'verb_stellen': false,
  'verb_haengen': true,
  'verb_haengen_5': false,
};

/// In der Deck-Bedeutung reflexiv (sich setzen).
const _sich = {'verb_setzen'};

const _woWohin = {
  true: {'fa': 'حالت — Wo? + Dativ', 'en': 'state — Wo? + dative'},
  false: {'fa': 'تغییر حالت — Wohin? + Akkusativ', 'en': 'change — Wohin? + accusative'},
};

class ZvTeil {
  const ZvTeil(this.art, this.text);
  final String art;
  final String text;
  bool get istVerb => art == 'V' || art == 'H' || art == 'P';
}

final _re = RegExp(r'\[\[([VHPA]):([^\]/]+)(?:/[mfn])?\]\]');

List<ZvTeil> zvTeile(String satz) {
  final out = <ZvTeil>[];
  var pos = 0;
  for (final m in _re.allMatches(satz)) {
    if (m.start > pos) out.add(ZvTeil('', satz.substring(pos, m.start)));
    out.add(ZvTeil(m.group(1)!, m.group(2)!));
    pos = m.end;
  }
  if (pos < satz.length) out.add(ZvTeil('', satz.substring(pos)));
  return out;
}

String zvText(String satz) => zvTeile(satz).map((t) => t.text).join();

Map<String, dynamic>? _zv(Map<String, dynamic>? e) {
  final z = e?['zv'];
  return z is Map ? z.cast<String, dynamic>() : null;
}

bool istZvKarte(Map<String, dynamic>? e) => _zv(e) != null;

bool _perfekt(Map<String, dynamic> z) =>
    z['zeit'] == 'perfekt' || z['zeit'] == 'plusquam';

RegExp _wort(String w) => RegExp(
  '(?<![\\p{L}])${RegExp.escape(w)}(?![\\p{L}])',
  unicode: true,
  caseSensitive: false,
);

/// Gegenstück (Satzkarte) im Index.
Map<String, dynamic>? _gegen(
  Map<String, dynamic> e,
  Map<String, Map<String, dynamic>> byId,
) => _zv(byId['${_zv(e)?['gegen']}']);

/// Lücken von zv_umbau: Verbteile, die nicht wörtlich schon im
/// Ausgangssatz stehen, und der Artikel.
bool _umbauLuecke(ZvTeil t, String ausgang) =>
    t.art == 'A' || (t.istVerb && !_wort(t.text).hasMatch(ausgang));

Map<String, String>? _formen(Map<String, dynamic> e) {
  final f = e['formen3'];
  if (f is! Map) return null;
  final p = f['praesens'], t = f['praeteritum'], k = f['perfekt'];
  if (p is! String || t is! String || k is! String) return null;
  if (!_sich.contains(e['id'])) {
    return {'praesens': p, 'praeteritum': t, 'perfekt': k};
  }
  final teile = k.split(' ');
  return {
    'praesens': '$p sich',
    'praeteritum': '$t sich',
    'perfekt': [teile.first, 'sich', ...teile.skip(1)].join(' '),
  };
}

/// Erste Übersetzung der Verbkarte.
Map<String, String> _bedeutungKarte(Map<String, dynamic> e) {
  final u = (e['uebersetzung'] as Map?) ?? const {};
  String erst(Object? l) => l is List && l.isNotEmpty ? '${l.first}' : '';
  return {'fa': erst(u['fa']), 'en': erst(u['en'])};
}

String _infinitiv(Map<String, dynamic> e) =>
    '${_sich.contains(e['id']) ? 'sich ' : ''}${e['wort']}';

/// Satzkarten derselben Verbfamilie (für die Ablenker von zv_bedeutung):
/// `zusammenfassung_<verb>_position_<n>` — das Verb und sein Gegenstück.
List<Map<String, dynamic>> _familie(
  Map<String, dynamic> e,
  Map<String, Map<String, dynamic>> byId,
) {
  final z = _zv(e)!;
  final stamm = <String>{
    for (final id in ['${e['id']}', '${z['gegen']}'])
      id.replaceFirst(RegExp(r'_\d+$'), ''),
  };
  return [
    for (final s in stamm)
      for (var n = 1; byId.containsKey('${s}_$n'); n++)
        if (_zv(byId['${s}_$n']) case final g?) g,
  ];
}

List<Map<String, String>> _bedeutungAblenker(
  Map<String, dynamic> e,
  Map<String, Map<String, dynamic>> byId,
) {
  final z = _zv(e)!;
  final gesehen = <String>{'${z['fa']}'};
  final aus = <Map<String, String>>[];
  void dazu(Map<String, dynamic>? g) {
    if (g == null || !gesehen.add('${g['fa']}')) return;
    aus.add({'fa': '${g['fa']}', 'en': '${g['en']}'});
  }
  dazu(_gegen(e, byId)); // das Gegenstück immer zuerst
  for (final g in _familie(e, byId)) {
    dazu(g);
  }
  return aus;
}

bool zvUebungPasst(
  String uebung,
  Map<String, dynamic> e,
  Map<String, Map<String, dynamic>> byId,
) {
  if (!uebungenZv.contains(uebung)) return false;
  if (_aufVerbkarte.contains(uebung)) {
    if (!_zustandKarte.containsKey(e['id'])) return false;
    return switch (uebung) {
      uebungZvFormen => _formen(e) != null,
      // Deck ⑥ fragt die Rechtschreibung dieser Verben schon (unr_*).
      _ => e['unregelm'] == null && _bedeutungKarte(e)['fa']!.isNotEmpty,
    };
  }
  final z = _zv(e);
  if (z == null) return false;
  return switch (uebung) {
    uebungZvOrdnen => z['ordnen'] is String,
    uebungZvBedeutung => _gegen(e, byId) != null &&
        _bedeutungAblenker(e, byId).length >= 3,
    uebungZvPartizip || uebungZvHilfsverb => _perfekt(z),
    uebungZvUmbau => _gegen(e, byId) != null,
    uebungZvFehler => (z['falsch'] as List).isNotEmpty,
    uebungZvWahl => (z['wahl'] as List).isNotEmpty,
    _ => true,
  };
}

UebungFrage? zvUebungFrage(
  String uebung,
  Map<String, dynamic> e,
  Map<String, Map<String, dynamic>> byId, {
  required Random zufall,
}) {
  if (!zvUebungPasst(uebung, e, byId)) return null;
  final r = zufall;
  final id = e['id'] as String;
  if (_aufVerbkarte.contains(uebung)) {
    final zustand = _zustandKarte[id]!;
    final b = _bedeutungKarte(e);
    final art = _woWohin[zustand]!;
    if (uebung == uebungZvFormen) {
      final f = _formen(e)!;
      const namen = [
        '(1) Präsens (er/sie/es)',
        '(2) Präteritum (er/sie/es)',
        '(3) Perfekt (er/sie/es)',
      ];
      final antworten = [f['praesens']!, f['praeteritum']!, f['perfekt']!];
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: '${_infinitiv(e)}  ⇒  ___ (1) · ___ (2) · ___ (3)',
        hinweis: {
          'fa': '${b['fa']} · ${art['fa']}',
          'en': '${b['en']} · ${art['en']}',
        },
        antwort: antworten.join(' · '),
        felder: namen,
        teilAntworten: antworten,
      );
    }
    final wort = '${e['wort']}';
    final anfang = wort.substring(0, min(2, wort.length));
    return UebungFrage(
      wortId: id,
      uebung: uebung,
      frage: '___',
      form: uebungForm([if (_sich.contains(id)) 'sich', 'infinitiv']),
      hinweis: {
        'fa': '${b['fa']} · ${art['fa']} · با «$anfang» شروع می‌شود',
        'en': '${b['en']} · ${art['en']} · starts with «$anfang»',
      },
      antwort: _infinitiv(e),
    );
  }
  final z = _zv(e)!;
  final teile = zvTeile('${z['satz']}');
  final zeit = _zeitName[z['zeit']] ?? '${z['zeit']}';
  final ueb = {'fa': '${z['fa']}', 'en': '${z['en']}'};
  final paar = _paar['${z['karte']}'] ?? '';

  String mitLuecke(String art) => [
    for (final t in teile) t.art == art ? '___' : t.text,
  ].join();

  UebungFrage felder(
    List<ZvTeil> t,
    bool Function(ZvTeil t) wahl, {
    required Map<String, String> hinweis,
    String vorspann = '',
  }) {
    final namen = <String>[], antworten = <String>[];
    final b = StringBuffer(vorspann);
    for (final x in t) {
      if (!wahl(x)) {
        b.write(x.text);
        continue;
      }
      antworten.add(x.text);
      namen.add('(${antworten.length}) ${_teilName[x.art]}');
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

  String teil(String art) => teile.firstWhere((t) => t.art == art).text;

  switch (uebung) {
    case uebungZvWahl:
      final art = _perfekt(z) ? 'P' : 'V';
      final richtig = teil(art);
      final optionen = [
        richtig,
        for (final w in z['wahl'] as List) '$w',
      ]..shuffle(r);
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: mitLuecke(art),
        hinweis: {
          'fa': '${ueb['fa']} · $paar',
          'en': '${ueb['en']} · $paar',
        },
        antwort: richtig,
        optionen: optionen,
      );
    case uebungZvPartizip:
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: mitLuecke('P'),
        form: const {
          'fa': 'فقط Partizip II — یک کلمه',
          'en': 'Only the Partizip II — one word',
        },
        hinweis: ueb,
        antwort: teil('P'),
      );
    case uebungZvHilfsverb:
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: mitLuecke('H'),
        // Regel 3.6 — wie unr2_hilfsverb (nur Hochdeutsch: hat, nie ist).
        form: const {
          'fa': 'فقط شکل صرف‌شده‌ی haben یا sein — یک کلمه',
          'en': 'Only the conjugated form of haben or sein — one word',
        },
        hinweis: {
          'fa': '${ueb['fa']} · زمان: $zeit',
          'en': '${ueb['en']} · $zeit',
        },
        antwort: teil('H'),
      );
    case uebungZvKasus:
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: mitLuecke('A'),
        form: uebungForm(['artikel']),
        hinweis: ueb,
        antwort: teil('A'),
      );
    case uebungZvSatz:
      return felder(
        teile,
        (t) => t.istVerb,
        hinweis: {
          'fa': '${ueb['fa']} · زمان: $zeit · $paar',
          'en': '${ueb['en']} · $zeit · $paar',
        },
      );
    case uebungZvUmbau:
      final g = _gegen(e, byId)!;
      final ausgang = zvText('${g['satz']}');
      final name = z['zustand'] == true
          ? {'fa': 'حالت (Wo?)', 'en': 'state (Wo?)'}
          : {'fa': 'تغییر حالت (Wohin?)', 'en': 'change (Wohin?)'};
      return felder(
        teile,
        (t) => _umbauLuecke(t, ausgang),
        hinweis: {
          'fa': 'همین موقعیت: ${name['fa']} · ${ueb['fa']}',
          'en': 'The same situation: ${name['en']} · ${ueb['en']}',
        },
        vorspann: '$ausgang\n⇒ ',
      );
    case uebungZvBedeutung:
      final abl = _bedeutungAblenker(e, byId);
      // Gegenstück immer dabei, dazu zwei andere Sätze der Familie.
      final rest = abl.skip(1).toList()..shuffle(r);
      final alle = [ueb, abl.first, ...rest.take(2)]..shuffle(r);
      final text = <String, Map<String, String>>{
        for (final (i, u) in alle.indexed) '#$i': u,
      };
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: zvText('${z['satz']}'),
        antwort: text.entries.firstWhere((x) => identical(x.value, ueb)).key,
        optionen: text.keys.toList(),
        optionenText: text,
      );
    case uebungZvOrdnen:
      List<String> teileVon(String o) => [
        for (final x in o.split('|')) x.trim(),
      ];
      final richtig = teileVon('${z['ordnen']}');
      final auch = [
        for (final a in (z['ordnen_auch'] as List?) ?? const [])
          teileVon('$a').join(' '),
      ];
      var gemischt = bausteineGemischt(richtig, r);
      for (var i = 0; i < 8 && auch.contains(gemischt.join(' ')); i++) {
        gemischt = bausteineGemischt(richtig, r);
      }
      final satz = zvText('${z['satz']}');
      final ende = RegExp(r'[.?!]$').hasMatch(satz)
          ? satz.substring(satz.length - 1)
          : '';
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: '___$ende',
        hinweis: ueb,
        antwort: richtig.join(' '),
        auchRichtig: auch,
        bausteine: gemischt,
      );
    case uebungZvFehler:
      final falsch = [for (final f in z['falsch'] as List) '$f'];
      final zeigeFalsch = r.nextBool();
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: zeigeFalsch
            ? zvText(falsch[r.nextInt(falsch.length)])
            : zvText('${z['satz']}'),
        hinweis: ueb,
        antwort: zeigeFalsch ? zvFalsch : zvRichtig,
        optionen: const [zvRichtig, zvFalsch],
        optionenText: _fehlerText,
      );
  }
  return null;
}

