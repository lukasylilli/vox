// FILE: lib/features/leitner/data/unregelm_fragen.dart
// PHASE: Wortschatz 4ط — Deck ⑥ Unregelmäßige Verben
//        (Lukas 2026-12-09, Plan in docs/zukunft/UEBUNGEN.md ۴ط)
// PURPOSE: Die sechs Übungen des Decks, nur aus Index-Daten (Prinzip 7):
//          · unregelm_formen     eine Form gezeigt, eine andere getippt
//                                («fuhr (Präteritum) ⇒ Perfekt» ⇒ ist gefahren)
//          · unregelm_infinitiv  «ist gegangen ⇒ Infinitiv» ⇒ gehen (getippt)
//          · unregelm_hilfsverb  «fahren ⇒ ___ gefahren» ⇒ hat / ist
//          · unregelm_praesens   «fahren ⇒ du ___» ⇒ fährst (getippt)
//          · unregelm_ablaut     «schreiben ⇒ Lautgruppe?» ⇒ ei-ie-ie — nur
//                                starke Verben mit Ablaut auf der Karte;
//                                gemischte, unregelmäßige und Modalverben
//                                nicht (Regel 3, nie raten)
//          · unregelm_satz       Satzkarte des Decks, die Vergangenheitsform
//                                als Lücke (getippt), nur die Übersetzung des
//                                Satzes als Hinweis
//          Daten: Index-Feld `unregelm` (vokabUnregelmEintrag — nur die Karte
//          der Deck-Bedeutung), `formen3` und die Satzkarten des Decks
//          (deck «unregelm_verben», Regel 29). Fehlt etwas oder ist die
//          Antwort schon in der Frage ⇒ keine Frage. Jede Übung eigener
//          Stand (Prinzip 6). Rein — test/unregelm_fragen_test.dart.
import 'dart:math';

import 'uebung_fragen.dart';
import 'unregelm_satz_fragen.dart' show unregelmDoppelform;

const uebungUnregelmFormen = 'unregelm_formen';
const uebungUnregelmInfinitiv = 'unregelm_infinitiv';
const uebungUnregelmHilfsverb = 'unregelm_hilfsverb';
const uebungUnregelmPraesens = 'unregelm_praesens';
const uebungUnregelmAblaut = 'unregelm_ablaut';
const uebungUnregelmSatz = 'unregelm_satz';

const uebungenUnregelm = {
  uebungUnregelmFormen,
  uebungUnregelmInfinitiv,
  uebungUnregelmHilfsverb,
  uebungUnregelmPraesens,
  uebungUnregelmAblaut,
  uebungUnregelmSatz,
};

/// Lautgruppen als Ablenker (die häufigen Reihen der starken Verben).
const unregelmAblautGruppen = [
  'i-a-u',
  'i-a-o',
  'ei-ie-ie',
  'ei-i-i',
  'ie-o-o',
  'e-a-o',
  'e-a-e',
  'a-u-a',
  'a-ie-a',
  'e-o-o',
  'o-a-o',
  'e-i-a',
  'ie-a-e',
  'e-a-a',
];

typedef _U = ({
  String infinitiv,
  String du,
  String er,
  List<String> praeteritum,
  String partizip2,
  String hilfs,
  String? klasse,
  String? ablaut,
  bool sich,
});

_U? _u(Map<String, dynamic> e) {
  final u = e['unregelm'];
  if (u is! Map) return null;
  final inf = u['infinitiv'], du = u['du'], er = u['er'], p2 = u['partizip2'];
  final hilfs = u['hilfs'];
  final praet = [
    for (final f in (u['praeteritum'] as List?) ?? const [])
      if (f is String && f.isNotEmpty) f,
  ];
  if (inf is! String ||
      du is! String ||
      er is! String ||
      p2 is! String ||
      (hilfs != 'hat' && hilfs != 'ist') ||
      praet.isEmpty) {
    return null;
  }
  return (
    infinitiv: inf,
    du: du,
    er: er,
    praeteritum: praet,
    partizip2: p2,
    hilfs: hilfs as String,
    klasse: u['klasse'] as String?,
    ablaut: u['ablaut'] as String?,
    sich: u['sich'] == true,
  );
}

/// Lautgruppe einer Deck-⑥-Karte (Index-Eintrag), z. B. «ei-ie-ie» — nur
/// starke Verben mit eindeutigem Muster, sonst null (Regel 3). Eine Quelle
/// für die Übung unregelm_ablaut und das Etikett in der Deck-Liste
/// (Lukas 2026-12-14, (ه)): die Karte gilt, nicht `ablaut_pattern` der
/// alten Deck-Daten.
String? unregelmAblautEtikett(Map<String, dynamic> e) {
  final u = _u(e);
  if (u == null || u.klasse != 'stark') return null;
  final a = u.ablaut;
  return a != null && RegExp(r'^[a-zäöü]+-[a-zäöü]+-[a-zäöü]+$').hasMatch(a)
      ? a
      : null;
}

Map<String, String>? _formen3(Map<String, dynamic> e) {
  final f = e['formen3'];
  if (f is! Map) return null;
  final p = f['praesens'], t = f['praeteritum'], k = f['perfekt'];
  if (p is! String || t is! String || k is! String) return null;
  return {'praesens': p, 'praeteritum': t, 'perfekt': k};
}

Map<String, String> _bedeutung(Map<String, dynamic> e) {
  final u = (e['uebersetzung'] as Map?) ?? const {};
  String erst(Object? l) => l is List && l.isNotEmpty ? '${l.first}' : '';
  return {'fa': erst(u['fa']), 'en': erst(u['en'])};
}

/// Steht die Antwort (als ganzes Wort) schon in der Frage?
bool _verraten(String frage, String antwort) => RegExp(
  '(?<![\\p{L}])${RegExp.escape(antwort.toLowerCase())}(?![\\p{L}])',
  unicode: true,
).hasMatch(frage.toLowerCase());

// ── unregelm_formen ───────────────────────────────────────────────────────

const _slots = ['praesens', 'praeteritum', 'perfekt'];

/// Paare (gezeigt, gefragt), bei denen die Antwort nicht in der Frage steht.
List<(String, String)> _formenPaare(Map<String, dynamic> e) {
  final u = _u(e);
  final f = _formen3(e);
  if (u == null || f == null || u.sich) return const [];
  return [
    for (final g in _slots)
      for (final a in _slots)
        if (g != a && f[g] != f[a] && !_verraten(f[g]!, f[a]!)) (g, a),
  ];
}

// ── unregelm_satz: Satzkarten des Decks je Wortkarte ──────────────────────

final _cache = Expando<Map<String, List<Map<String, dynamic>>>>();

Map<String, List<Map<String, dynamic>>> _saetze(
  Map<String, Map<String, dynamic>> byId,
) => _cache[byId] ??= () {
  final aus = <String, List<Map<String, dynamic>>>{};
  final ids = byId.keys.toList()..sort();
  for (final id in ids) {
    final e = byId[id]!;
    final z = e['zusammenfassung'];
    if (z is! Map || z['deck'] != 'unregelm_verben' || z['satz'] is! String) {
      continue;
    }
    final karten = (z['karten'] as List?) ?? const [];
    if (karten.isEmpty) continue;
    aus.putIfAbsent('${karten.first}', () => []).add(e);
  }
  return aus;
}();

typedef _Luecke = ({String frage, String antwort, Map<String, String> hinweis});

/// Lücke für die Vergangenheitsform: das Partizip II (Perfekt-Satz) oder
/// das erste Wort einer Präteritumform («lud» aus «lud ein») — nur wenn
/// das Wort genau EINMAL im Satz steht.
List<_Luecke> _satzLuecken(
  Map<String, dynamic> e,
  Map<String, Map<String, dynamic>> byId,
) {
  final u = _u(e);
  if (u == null) return const [];
  final kandidaten = <String>{
    u.partizip2,
    for (final f in u.praeteritum) f.split(' ').first,
  };
  final aus = <_Luecke>[];
  for (final s in _saetze(byId)[e['id']] ?? const <Map<String, dynamic>>[]) {
    final satz = (s['zusammenfassung'] as Map)['satz'] as String;
    RegExpMatch? treffer;
    for (final k in kandidaten) {
      final t = RegExp(
        '(?<![\\p{L}])${RegExp.escape(k)}(?![\\p{L}])',
        unicode: true,
      ).allMatches(satz).toList();
      if (t.length == 1) {
        treffer = t.single;
        break;
      }
    }
    if (treffer == null) continue;
    final uu = (s['uebersetzung'] as Map?) ?? const {};
    String erst(Object? l) => l is List && l.isNotEmpty ? '${l.first}' : '';
    aus.add((
      frage: satz.replaceRange(treffer.start, treffer.end, '___'),
      antwort: satz.substring(treffer.start, treffer.end),
      hinweis: {'fa': erst(uu['fa']), 'en': erst(uu['en'])},
    ));
  }
  return aus;
}

bool unregelmUebungPasst(
  String uebung,
  Map<String, dynamic> e,
  Map<String, Map<String, dynamic>> byId,
) {
  final u = _u(e);
  if (u == null) return false;
  return switch (uebung) {
    uebungUnregelmFormen => _formenPaare(e).isNotEmpty,
    uebungUnregelmInfinitiv =>
      !u.sich && !_verraten('${u.hilfs} ${u.partizip2}', u.infinitiv),
    uebungUnregelmHilfsverb => true,
    uebungUnregelmPraesens => !u.sich,
    uebungUnregelmAblaut => unregelmAblautEtikett(e) != null,
    uebungUnregelmSatz => _satzLuecken(e, byId).isNotEmpty,
    _ => false,
  };
}

List<String> _mischen(
  String richtig,
  Iterable<String> andere,
  Random r, {
  int max = 4,
}) {
  final rest = {...andere}..remove(richtig);
  final l = rest.toList()..shuffle(r);
  return [richtig, ...l.take(max - 1)]..shuffle(r);
}

UebungFrage? unregelmUebungFrage(
  String uebung,
  Map<String, dynamic> e,
  Map<String, Map<String, dynamic>> byId, {
  required bool schreiben,
  required Random zufall,
}) {
  final r = zufall;
  final id = e['id'] as String;
  final u = _u(e)!;
  final bedeutung = _bedeutung(e);
  switch (uebung) {
    case uebungUnregelmFormen:
      // Immer getippt (uebungenImmerSchreiben).
      final f = _formen3(e)!;
      final paare = _formenPaare(e);
      final (g, a) = paare[r.nextInt(paare.length)];
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: '${f[g]} (${_slotKurz[g]})  ⇒  ${_slotName[a]}',
        hinweis: bedeutung,
        antwort: f[a]!,
        auchRichtig: unregelmDoppelform(id, f[a]!),
        form: formVerb(f[a]!),
      );
    case uebungUnregelmInfinitiv:
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: '${u.hilfs} ${u.partizip2}  ⇒  Infinitiv',
        hinweis: bedeutung,
        antwort: u.infinitiv,
        form: uebungForm(['infinitiv']),
      );
    case uebungUnregelmHilfsverb:
      // Zwei gleich plausible Antworten ⇒ immer Auswahl.
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage:
            '${u.sich ? 'sich ' : ''}${u.infinitiv}  ⇒  er ___ ${u.partizip2}',
        hinweis: bedeutung,
        antwort: u.hilfs,
        optionen: const ['hat', 'ist'],
      );
    case uebungUnregelmPraesens:
      final du = r.nextBool();
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: '${u.infinitiv}  ⇒  ${du ? 'du' : 'er/sie/es'} ___',
        hinweis: bedeutung,
        antwort: du ? u.du : u.er,
        form: formVerb(du ? u.du : u.er),
      );
    case uebungUnregelmAblaut:
      // Alle Lautgruppen gleich plausibel ⇒ immer Auswahl.
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage:
            '${u.sich ? 'sich ' : ''}${u.infinitiv}  ⇒  Infinitiv – Präteritum – Partizip II',
        hinweis: bedeutung,
        antwort: u.ablaut!,
        optionen: _mischen(u.ablaut!, unregelmAblautGruppen, r),
      );
    case uebungUnregelmSatz:
      // Immer getippt, nur die Übersetzung als Hinweis.
      final l = _satzLuecken(e, byId);
      final x = l[r.nextInt(l.length)];
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: x.frage,
        hinweis: x.hinweis,
        antwort: x.antwort,
        auchRichtig: unregelmDoppelform(id, x.antwort),
      );
  }
  return null;
}

const _slotName = {
  'praesens': 'Präsens (er/sie/es)',
  'praeteritum': 'Präteritum (er/sie/es)',
  'perfekt': 'Perfekt (er/sie/es)',
};
const _slotKurz = {
  'praesens': 'Präsens',
  'praeteritum': 'Präteritum',
  'perfekt': 'Perfekt',
};
