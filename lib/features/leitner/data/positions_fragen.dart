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
//          EINE richtige Antwort: die Übersetzung steht immer im Hinweis,
//          dazu bei Auswahl/Satz das Verbpaar; ein Verbteil, der wörtlich im
//          Ausgangssatz steht, ist nie Lücke. Rein —
//          test/positions_fragen_test.dart.
import 'dart:math';

import 'uebung_fragen.dart' show UebungFrage, uebungForm;

const uebungZvWahl = 'zv_wahl';
const uebungZvPartizip = 'zv_partizip';
const uebungZvHilfsverb = 'zv_hilfsverb';
const uebungZvKasus = 'zv_kasus';
const uebungZvSatz = 'zv_satz';
const uebungZvUmbau = 'zv_umbau';
const uebungZvFehler = 'zv_fehler';

/// In der Reihenfolge des Entwurfs (von Lukas freigegeben).
const uebungenZv = [
  uebungZvWahl,
  uebungZvPartizip,
  uebungZvHilfsverb,
  uebungZvKasus,
  uebungZvSatz,
  uebungZvUmbau,
  uebungZvFehler,
];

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

bool zvUebungPasst(
  String uebung,
  Map<String, dynamic> e,
  Map<String, Map<String, dynamic>> byId,
) {
  final z = _zv(e);
  if (z == null || !uebungenZv.contains(uebung)) return false;
  return switch (uebung) {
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
  final z = _zv(e)!;
  final id = e['id'] as String;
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

