// FILE: lib/features/leitner/data/trennbar_fragen.dart
// PHASE: Wortschatz 4و — Deck ⑤ Trennbare und untrennbare Verben
//        (Lukas 2026-12-08/09, Plan in docs/zukunft/UEBUNGEN.md ۴و)
// PURPOSE: Die Übungen des Decks, nur aus Index-Daten (Prinzip 7):
//          · trenn_art         «abholen» ⇒ trennbar / untrennbar (die
//                              Bedeutung steht als Hinweis dabei — bei
//                              Doppelverben wie «übersetzen» entscheidet sie)
//          · trenn_satz        «Ich hole euch um acht am Bahnhof ___.» ⇒ ab
//                              — getippt, nur die Übersetzung als Hinweis
//          · trenn_partizip    «er fährt ab ⇒ er ist ___» ⇒ abgefahren
//                              (geabfahren / abfahren; verstanden /
//                              geverstanden / vergestanden)
//          · trenn_zu          zu-Infinitiv: anzufangen / zu anfangen ·
//                              zu verstehen / verzustehen
//          · trenn_grundverb   «kommen ⇒ ___kommen» (رسیدن) ⇒ an
//          · trenn_stammformen fährt ab · fuhr ab · ist abgefahren
//                              (Ablenker: abfährt, abfuhr, hat …)
//          Daten: `praefix` (vokabPraefixEintrag) und `formen3` der
//          Wortkarte, die Satzkarten des Decks (deck «trennbar», Regel 29).
//          Fehlt etwas oder passt es nicht genau ⇒ keine Frage (Regel 3).
//          Jede Übung eigener Stand (Prinzip 6). Rein —
//          test/trennbar_fragen_test.dart.
import 'dart:math';

import 'uebung_fragen.dart';

const uebungTrennArt = 'trenn_art';
const uebungTrennSatz = 'trenn_satz';
const uebungTrennPartizip = 'trenn_partizip';
const uebungTrennZu = 'trenn_zu';
const uebungTrennGrundverb = 'trenn_grundverb';
const uebungTrennStammformen = 'trenn_stammformen';

const uebungenTrennbar = {
  uebungTrennArt,
  uebungTrennSatz,
  uebungTrennPartizip,
  uebungTrennZu,
  uebungTrennGrundverb,
  uebungTrennStammformen,
};

/// Antworten von trenn_art (so auf den Knöpfen).
const trennJa = 'trennbar';
const trennNein = 'untrennbar';

/// Vorsilben als Ablenker für trenn_grundverb.
const _trennbarePraefixe = [
  'ab', 'an', 'auf', 'aus', 'ein', 'mit', 'nach', 'vor', 'weg', 'zu',
  'zurück', 'her', 'hin', 'los', 'fest', 'weiter', 'zusammen',
];
const _untrennbarePraefixe = ['be', 'ver', 'ent', 'er', 'zer', 'miss', 'emp'];

typedef _Praefix = ({
  String praefix,
  String grundverb,
  bool trennbar,
  bool sich,
  String wort, // Infinitiv ohne «sich»
  String rest, // Infinitiv ohne Vorsilbe
});

_Praefix? _praefix(Map<String, dynamic> e) {
  final p = e['praefix'];
  if (p is! Map) return null;
  final praefix = p['praefix'], grund = p['grundverb'], art = p['art'];
  if (praefix is! String || grund is! String) return null;
  if (art != trennJa && art != trennNein) return null;
  final wort = '${e['wort']}'.replaceFirst(RegExp(r'^sich\s+'), '');
  if (wort.contains(' ') ||
      !wort.toLowerCase().startsWith(praefix.toLowerCase()) ||
      wort.length <= praefix.length) {
    return null;
  }
  return (
    praefix: praefix,
    grundverb: grund,
    trennbar: art == trennJa,
    sich: p['sich'] == true,
    wort: wort,
    rest: wort.substring(praefix.length),
  );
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

String _sich(_Praefix p, String s) => p.sich ? 'sich $s' : s;

// ── trenn_satz: Satzkarten des Decks je Wortkarte ─────────────────────────

final _cache = Expando<Map<String, List<Map<String, dynamic>>>>();

Map<String, List<Map<String, dynamic>>> _saetze(
        Map<String, Map<String, dynamic>> byId) =>
    _cache[byId] ??= () {
      final aus = <String, List<Map<String, dynamic>>>{};
      final ids = byId.keys.toList()..sort();
      for (final id in ids) {
        final e = byId[id]!;
        final z = e['zusammenfassung'];
        if (z is! Map || z['deck'] != 'trennbar' || z['satz'] is! String) {
          continue;
        }
        final karten = (z['karten'] as List?) ?? const [];
        if (karten.isEmpty) continue;
        aus.putIfAbsent('${karten.first}', () => []).add(e);
      }
      return aus;
    }();

typedef _Luecke = ({String frage, String antwort, Map<String, String> hinweis});

/// Lücke für die abgetrennte Vorsilbe — nur trennbare Verben, nur wenn
/// die Vorsilbe genau EINMAL als eigenes Wort im Satz steht (sonst stünde
/// die Antwort in der Frage, «Ich passe … auf meine Schwester auf.»).
List<_Luecke> _satzLuecken(
    Map<String, dynamic> e, Map<String, Map<String, dynamic>> byId) {
  final p = _praefix(e);
  if (p == null || !p.trennbar) return const [];
  final aus = <_Luecke>[];
  for (final s in _saetze(byId)[e['id']] ?? const <Map<String, dynamic>>[]) {
    final satz = (s['zusammenfassung'] as Map)['satz'] as String;
    final t = RegExp('(?<![\\p{L}])${RegExp.escape(p.praefix)}(?![\\p{L}])',
            unicode: true, caseSensitive: false)
        .allMatches(satz)
        .toList();
    if (t.length != 1) continue;
    final u = (s['uebersetzung'] as Map?) ?? const {};
    String erst(Object? l) => l is List && l.isNotEmpty ? '${l.first}' : '';
    aus.add((
      frage: satz.replaceRange(t.single.start, t.single.end, '___'),
      antwort: satz.substring(t.single.start, t.single.end),
      hinweis: {'fa': erst(u['fa']), 'en': erst(u['en'])},
    ));
  }
  return aus;
}

// ── trenn_partizip ────────────────────────────────────────────────────────

/// Partizip II mit Ablenkern: richtig, «ge» an falscher Stelle, ohne «ge»
/// (trennbar) bzw. «ge» davor / in der Mitte (untrennbar) — dazu der
/// Infinitiv, wenn er anders aussieht, und die falsche Endung. Mindestens drei verschiedene
/// Optionen, sonst keine Frage.
({String hilfs, String p2, List<String> falsch})? _partizip(
    Map<String, dynamic> e) {
  final p = _praefix(e);
  final f = _formen3(e);
  if (p == null || f == null) return null;
  final teile = f['perfekt']!.split(' ');
  if (teile.length != 2) return null;
  final hilfs = teile.first, p2 = teile.last;
  final v = p.praefix.toLowerCase();
  final falsch = <String>{};
  if (p.trennbar) {
    // ab·ge·fahren — sonst (vorbereitet, anerkannt) keine Frage.
    if (!p2.toLowerCase().startsWith('${v}ge')) return null;
    final ohneGe = p2.substring(0, v.length) + p2.substring(v.length + 2);
    falsch
      ..add('ge$ohneGe')
      ..add(ohneGe);
  } else {
    if (!p2.toLowerCase().startsWith(v) || p2.toLowerCase().startsWith('ge')) {
      return null;
    }
    falsch
      ..add('ge$p2')
      ..add('${p2.substring(0, v.length)}ge${p2.substring(v.length)}');
  }
  if (p.wort != p2) falsch.add(p.wort);
  // Falsche Endung (abgefahrt / verratet) — häufiger Fehler.
  if (p2.endsWith('en')) {
    falsch.add('${p2.substring(0, p2.length - 2)}t');
  } else if (p2.endsWith('t')) {
    falsch.add('${p2.substring(0, p2.length - 1)}en');
  }
  falsch.remove(p2);
  if (falsch.length < 2) return null;
  return (hilfs: hilfs, p2: p2, falsch: falsch.toList());
}

// ── trenn_zu ──────────────────────────────────────────────────────────────

({String richtig, List<String> falsch})? _zu(Map<String, dynamic> e) {
  final p = _praefix(e);
  if (p == null) return null;
  final vs = p.wort.substring(0, p.praefix.length);
  if (p.trennbar) {
    return (
      richtig: _sich(p, '${vs}zu${p.rest}'),
      falsch: [
        _sich(p, 'zu ${p.wort}'),
        _sich(p, '$vs zu ${p.rest}'),
      ],
    );
  }
  return (
    richtig: _sich(p, 'zu ${p.wort}'),
    falsch: [
      _sich(p, '${vs}zu${p.rest}'),
      _sich(p, p.wort),
    ],
  );
}

// ── trenn_stammformen ─────────────────────────────────────────────────────

/// Ablenker je Zeitform: trennbar «fährt ab» ⇒ «abfährt»; untrennbar
/// «versteht» ⇒ «steht ver»; Perfekt mit dem anderen Hilfsverb. Reflexive
/// Verben (sich obligatorisch) übt refl_stammformen.
Map<String, List<String>>? _stammformen(Map<String, dynamic> e) {
  final p = _praefix(e);
  final f = _formen3(e);
  if (p == null || f == null || p.sich) return null;
  final v = p.praefix.toLowerCase();
  final aus = <String, List<String>>{};
  for (final slot in const ['praesens', 'praeteritum']) {
    final x = f[slot]!;
    final t = x.split(' ');
    if (p.trennbar) {
      if (t.length != 2 || t.last.toLowerCase() != v) return null;
      aus[slot] = ['${t.last}${t.first}'];
    } else {
      if (t.length != 1 || !x.toLowerCase().startsWith(v) ||
          x.length <= v.length) {
        return null;
      }
      aus[slot] = ['${x.substring(v.length)} ${x.substring(0, v.length)}'];
    }
  }
  final perf = f['perfekt']!.split(' ');
  if (perf.length != 2) return null;
  aus['perfekt'] = ['${perf.first == 'hat' ? 'ist' : 'hat'} ${perf.last}'];
  // Die anderen Zeitformen und die du-Form als weitere Ablenker.
  aus['praesens']!.add(f['praeteritum']!);
  final pt = f['praesens']!.split(' ');
  if (pt.first.endsWith('t')) {
    pt[0] = '${pt.first.substring(0, pt.first.length - 1)}st';
    aus['praesens']!.add(pt.join(' '));
  }
  aus['praeteritum']!.add(f['praesens']!);
  final part = _partizip(e);
  if (part != null) aus['perfekt']!.add('${perf.first} ${part.falsch.first}');
  return aus;
}

bool trennUebungPasst(String uebung, Map<String, dynamic> e,
    Map<String, Map<String, dynamic>> byId) {
  final p = _praefix(e);
  if (p == null) return false;
  return switch (uebung) {
    uebungTrennArt => true,
    uebungTrennSatz => _satzLuecken(e, byId).isNotEmpty,
    uebungTrennPartizip => _partizip(e) != null,
    uebungTrennZu => _zu(e) != null,
    uebungTrennGrundverb => p.rest.isNotEmpty,
    uebungTrennStammformen => _stammformen(e) != null,
    _ => false,
  };
}

List<String> _mischen(String richtig, Iterable<String> andere, Random r,
    {int max = 4}) {
  final rest = {...andere}..remove(richtig);
  final l = rest.toList()..shuffle(r);
  return [richtig, ...l.take(max - 1)]..shuffle(r);
}

UebungFrage? trennUebungFrage(
  String uebung,
  Map<String, dynamic> e,
  Map<String, Map<String, dynamic>> byId, {
  required bool schreiben,
  required Random zufall,
}) {
  final r = zufall;
  final id = e['id'] as String;
  final p = _praefix(e)!;
  final bedeutung = _bedeutung(e);
  switch (uebung) {
    case uebungTrennArt:
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: _sich(p, p.wort),
        hinweis: bedeutung,
        antwort: p.trennbar ? trennJa : trennNein,
        optionen: const [trennJa, trennNein],
      );
    case uebungTrennSatz:
      // Immer getippt (uebungenImmerSchreiben), kein Hinweis auf die Wortart.
      final l = _satzLuecken(e, byId);
      final x = l[r.nextInt(l.length)];
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: x.frage,
        hinweis: x.hinweis,
        antwort: x.antwort,
      );
    case uebungTrennPartizip:
      final x = _partizip(e)!;
      // Vorne die Präsensform — außer sie ist schon das Partizip («er
      // erklärt»): dann der Infinitiv (sonst stünde die Antwort da).
      final praes = _formen3(e)!['praesens']!;
      final vorne = praes == x.p2 ? _sich(p, p.wort) : 'er $praes';
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: '$vorne  ⇒  er ${x.hilfs} ___',
        hinweis: bedeutung,
        antwort: x.p2,
        optionen: schreiben ? const [] : _mischen(x.p2, x.falsch, r),
      );
    case uebungTrennZu:
      final x = _zu(e)!;
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: '${_sich(p, p.wort)}  ⇒  zu + Infinitiv',
        hinweis: bedeutung,
        antwort: x.richtig,
        optionen: schreiben ? const [] : _mischen(x.richtig, x.falsch, r),
      );
    case uebungTrennGrundverb:
      final andereArt =
          p.trennbar ? _untrennbarePraefixe : _trennbarePraefixe;
      final gleicheArt = [
        for (final v in p.trennbar ? _trennbarePraefixe : _untrennbarePraefixe)
          if (v != p.praefix.toLowerCase()) v
      ]..shuffle(r);
      final andere = [...gleicheArt.take(2), andereArt[r.nextInt(andereArt.length)]];
      final richtig = p.wort.substring(0, p.praefix.length);
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: '${p.grundverb}  ⇒  ${_sich(p, '___${p.rest}')}',
        hinweis: bedeutung,
        antwort: richtig,
        optionen: schreiben ? const [] : _mischen(richtig, andere, r),
      );
    case uebungTrennStammformen:
      final f = _formen3(e)!;
      final falsch = _stammformen(e)!;
      final slot = const ['praesens', 'praeteritum', 'perfekt'][r.nextInt(3)];
      final richtig = f[slot]!;
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: '${p.wort}  ⇒  ${_slotName[slot]}',
        hinweis: {'fa': _slotFa[slot]!, 'en': _slotName[slot]!},
        antwort: richtig,
        optionen: schreiben ? const [] : _mischen(richtig, falsch[slot]!, r),
      );
  }
  return null;
}

const _slotName = {
  'praesens': 'Präsens (er/sie/es)',
  'praeteritum': 'Präteritum (er/sie/es)',
  'perfekt': 'Perfekt (er/sie/es)',
};
const _slotFa = {
  'praesens': 'زمان حال (او)',
  'praeteritum': 'گذشته‌ی ساده (او)',
  'perfekt': 'گذشته‌ی نقلی (او)',
};
