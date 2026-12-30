// FILE: lib/features/leitner/data/kasus_fragen.dart
// PHASE: Wortschatz 4د — Deck ③ Dativ und Akkusativ Verben (Lukas 2026-12-07)
// PURPOSE: Die fünf Übungen des Decks, nur aus Index-Daten (Prinzip 7):
//          · kasus_typ       «helfen + ___» ⇒ Dativ / Akkusativ / Dativ + Akkusativ /
//                            Doppelakkusativ
//          · kasus_artikel   Artikel/Begleiter im Satz (der·die·das·Plural,
//                            Dativ UND Akkusativ — Lukas: alles üben)
//          · kasus_pronomen  ihm oder ihn? (Pronomen im Satz)
//          · kasus_stellung  Reihenfolge Dativ/Akkusativ (Bausteine ordnen)
//          · stammformen     gibt · gab · hat gegeben
//          Sätze: `kasus_saetze` der Karte + die Satzkarten des Decks, die auf
//          die Karte zeigen. Jede Übung eigener Stand (Prinzip 6); Stand
//          liegt auf der Verbkarte. Rein — test/kasus_fragen_test.dart.
import 'dart:math';

import '../../../core/constants/kasus_namen.dart';
import '../../vokabular/data/vokab_schema.dart' show vokabKasusKartenTypen;
import 'uebung_fragen.dart';

const uebungenKasus = {
  uebungKasusTyp,
  uebungKasusArtikel,
  uebungKasusPronomen,
  uebungKasusStellung,
  uebungStammformen,
};

/// Antworten von `kasus_typ` in fester Reihenfolge (Name: kasus_namen.dart).
final _typAntwort = {
  for (final t in vokabKasusKartenTypen) t: kasusTypNamen[t]!,
};

// ── Begleiter (Artikelwörter) und ihre Formen ──────────────────────────
const _bestimmt = ['der', 'die', 'das', 'dem', 'den', 'des'];
const _endungenEin = ['', 'e', 'en', 'em', 'er', 'es'];
const _stammEin = [
  'ein', 'kein', 'mein', 'dein', 'sein', 'ihr', 'unser', 'Ihr',
];
const _stammDies = ['dies', 'jed', 'welch', 'jen', 'manch', 'all'];
const _endungenDies = ['er', 'e', 'es', 'em', 'en'];
const _euer = ['euer', 'eure', 'euren', 'eurem', 'eurer', 'eures'];

/// Alle Formen der Familie, zu der [w] gehört (klein), sonst null.
List<String>? _begleiterFormen(String w) {
  final k = w.toLowerCase();
  if (_bestimmt.contains(k)) return _bestimmt.take(5).toList();
  if (_euer.contains(k)) return _euer.take(5).toList();
  for (final s in _stammEin) {
    final st = s.toLowerCase();
    for (final e in _endungenEin) {
      if (k == '$st$e') {
        return [for (final x in _endungenEin.take(5)) '$st$x'];
      }
    }
  }
  for (final s in _stammDies) {
    for (final e in _endungenDies) {
      if (k == '$s$e') return [for (final x in _endungenDies) '$s$x'];
    }
  }
  return null;
}

String _wieIm(String vorbild, String w) =>
    vorbild.isNotEmpty && vorbild[0] == vorbild[0].toUpperCase() &&
            vorbild[0] != vorbild[0].toLowerCase()
        ? '${w[0].toUpperCase()}${w.substring(1)}'
        : w;

// ── Pronomen: Dativ ⇄ Akkusativ (uns/euch sind gleich ⇒ keine Frage) ─────
const _pronomenAndere = {
  'mir': ['mich'],
  'dir': ['dich'],
  'ihm': ['ihn', 'es'],
  'ihr': ['sie'],
  'ihnen': ['sie'],
  'Ihnen': ['Sie'],
  'mich': ['mir'],
  'dich': ['dir'],
  'ihn': ['ihm'],
  'es': ['ihm'],
  'sie': ['ihr', 'ihnen'],
  'Sie': ['Ihnen'],
};

/// Ein Satz mit Kasusrollen: {satz, dativ, akkusativ}.
typedef KasusSatz = ({
  String satz,
  List<String> dativ,
  List<String> akkusativ,
});

KasusSatz? _satz(Map m) {
  final satz = m['satz'];
  if (satz is! String) return null;
  List<String> l(Object? x) =>
      [for (final t in (x as List?) ?? const []) if (t is String) t];
  return (satz: satz, dativ: l(m['dativ']), akkusativ: l(m['akkusativ']));
}

/// Sätze der Karte + Satzkarten (zusammenfassung.satz), die auf sie zeigen.
List<KasusSatz> kasusSaetze(
    Map<String, dynamic> e, Map<String, Map<String, dynamic>> byId) {
  final id = e['id'];
  final aus = <KasusSatz>[
    for (final m in (e['kasus_saetze'] as List?) ?? const [])
      if (m is Map) ?_satz(m),
  ];
  for (final z in _satzkartenVon(byId)[id] ?? const <Map>[]) {
    final r = (z['kasus_rollen'] as Map?) ?? const {};
    if (_satz({'satz': z['satz'], ...r}) case final s?) aus.add(s);
  }
  return aus;
}

final _satzkartenCache = Expando<Map<String, List<Map>>>();

/// Verbkarte → ihre Satzkarten (einmal je Index berechnet).
Map<String, List<Map>> _satzkartenVon(Map<String, Map<String, dynamic>> byId) =>
    _satzkartenCache[byId] ??= () {
      final m = <String, List<Map>>{};
      for (final e in byId.values) {
        final z = e['zusammenfassung'];
        if (z is! Map || z['satz'] is! String) continue;
        for (final k in (z['karten'] as List?) ?? const []) {
          m.putIfAbsent('$k', () => []).add(z);
        }
      }
      return m;
    }();

/// Wortgrenzen-Treffer von [teil] in [satz] (erstes Vorkommen).
int _finde(String satz, String teil) {
  final m = RegExp('(?<![\\p{L}])${RegExp.escape(teil)}(?![\\p{L}])',
          unicode: true)
      .firstMatch(satz);
  return m?.start ?? -1;
}

/// Wie oft steht [teil] als ganzes Wort im Satz — ohne Groß/klein
/// («Sie sieht sie»: das erste «Sie» kann «sie» sein).
int _anzahl(String satz, String teil) =>
    RegExp('(?<![\\p{L}])${RegExp.escape(teil)}(?![\\p{L}])',
            unicode: true, caseSensitive: false)
        .allMatches(satz)
        .length;

/// Mögliche Artikel-Lücken: (Satz, Position, Wort, Formen).
List<({String satz, int pos, String wort, List<String> formen})> _artikelLuecken(
    List<KasusSatz> saetze) => [
      for (final s in saetze)
        for (final teil in [...s.dativ, ...s.akkusativ])
          if (teil.split(' ') case final w when w.length >= 2)
            if (_begleiterFormen(w.first) case final f?)
              if (_finde(s.satz, teil) case final p when p >= 0)
                (satz: s.satz, pos: p, wort: w.first, formen: f),
    ];

/// Mögliche Pronomen-Lücken: (Satz, Position, Pronomen).
List<({String satz, int pos, String wort})> _pronomenLuecken(
    List<KasusSatz> saetze) => [
      for (final s in saetze)
        for (final teil in [...s.dativ, ...s.akkusativ])
          // nur wenn das Pronomen genau EINMAL im Satz steht (sonst könnte
          // das Subjekt gemeint sein: «Sie … sie»)
          if (_pronomenAndere.containsKey(teil) && _anzahl(s.satz, teil) == 1)
            if (_finde(s.satz, teil) case final p when p >= 0)
              (satz: s.satz, pos: p, wort: teil),
    ];

/// Sätze mit genau einem Dativ- und einem Akkusativ-Teil — oder zwei
/// Akkusativen (Doppelakkusativ: zuerst die Person) — direkt nebeneinander ⇒ (Satz mit «___ ___», Teile in richtiger Reihenfolge).
List<({String satz, List<String> teile})> _stellungen(List<KasusSatz> saetze) {
  final aus = <({String satz, List<String> teile})>[];
  for (final s in saetze) {
    final beide = [...s.dativ, ...s.akkusativ];
    if (beide.length != 2 || s.akkusativ.isEmpty) continue;
    final d = beide.first, a = beide.last;
    for (final teile in [
      [d, a],
      [a, d],
    ]) {
      final block = teile.join(' ');
      final p = _finde(s.satz, block);
      if (p < 0) continue;
      aus.add((
        satz: s.satz.replaceRange(p, p + block.length, '___ ___'),
        teile: teile,
      ));
      break;
    }
  }
  return aus;
}

Map<String, String>? _formen3(Map<String, dynamic> e) {
  final f = e['formen3'];
  if (f is! Map) return null;
  final p = f['praesens'], t = f['praeteritum'], k = f['perfekt'];
  if (p is! String || t is! String || k is! String) return null;
  return {'praesens': p, 'praeteritum': t, 'perfekt': k};
}

bool kasusUebungPasst(String uebung, Map<String, dynamic> e,
    Map<String, Map<String, dynamic>> byId) {
  final kk = e['kasus_karte'];
  if (kk is! Map) return false;
  return switch (uebung) {
    uebungKasusTyp => _typAntwort.containsKey(kk['typ']),
    uebungKasusArtikel => _artikelLuecken(kasusSaetze(e, byId)).isNotEmpty,
    uebungKasusPronomen => _pronomenLuecken(kasusSaetze(e, byId)).isNotEmpty,
    uebungKasusStellung => _stellungen(kasusSaetze(e, byId)).isNotEmpty,
    uebungStammformen => _formen3(e) != null,
    _ => false,
  };
}

Map<String, String> _bedeutung(Map<String, dynamic> e) {
  final u = (e['uebersetzung'] as Map?) ?? const {};
  String erst(Object? l) => l is List && l.isNotEmpty ? '${l.first}' : '';
  return {'fa': '${e['wort']} — ${erst(u['fa'])}', 'en': '${e['wort']} — ${erst(u['en'])}'};
}

List<String> _mischen(String richtig, Iterable<String> andere, Random r,
    {int max = 4}) {
  final rest = {...andere}..remove(richtig);
  final l = rest.toList()..shuffle(r);
  return [richtig, ...l.take(max - 1)]..shuffle(r);
}

/// Schwache (falsche) Formen als Ablenker für «Stammformen».
String _schwachPraet(String inf) {
  final teile = inf.split(' ');
  final stamm = teile.first.replaceFirst(RegExp(r'e?n$'), '');
  return '${stamm}te';
}

UebungFrage? kasusUebungFrage(
  String uebung,
  Map<String, dynamic> e,
  Map<String, Map<String, dynamic>> byId, {
  required bool schreiben,
  required Random zufall,
}) {
  final r = zufall;
  final id = e['id'] as String;
  final wort = e['wort'] as String;
  switch (uebung) {
    case uebungKasusTyp:
      final typ = (e['kasus_karte'] as Map)['typ'] as String;
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: '$wort + ___',
        hinweis: _bedeutung(e),
        antwort: _typAntwort[typ]!,
        // Erlaubt Duden auch andere Muster (lehren: jemandem etwas; etwas
        // lehren), stehen sie nicht zur Wahl — genau EINE richtige Antwort.
        optionen: [
          for (final MapEntry(:key, :value) in _typAntwort.entries)
            if (!((e['kasus_karte'] as Map)['auch'] as List? ?? const [])
                .contains(key))
              value,
        ],
      );
    case uebungKasusArtikel:
      final l = _artikelLuecken(kasusSaetze(e, byId));
      final x = l[r.nextInt(l.length)];
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: x.satz.replaceRange(x.pos, x.pos + x.wort.length, '___'),
        hinweis: _bedeutung(e),
        antwort: x.wort,
        optionen: schreiben
            ? const []
            : _mischen(x.wort, [for (final f in x.formen) _wieIm(x.wort, f)], r),
      );
    case uebungKasusPronomen:
      final l = _pronomenLuecken(kasusSaetze(e, byId));
      final x = l[r.nextInt(l.length)];
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: x.satz.replaceRange(x.pos, x.pos + x.wort.length, '___'),
        hinweis: _bedeutung(e),
        antwort: x.wort,
        optionen: schreiben
            ? const []
            : _mischen(x.wort, _pronomenAndere[x.wort]!, r),
      );
    case uebungKasusStellung:
      final l = _stellungen(kasusSaetze(e, byId));
      final x = l[r.nextInt(l.length)];
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: x.satz,
        hinweis: _bedeutung(e),
        antwort: x.teile.join(' '),
        bausteine: bausteineGemischt(x.teile, r),
      );
    case uebungStammformen:
      final f = _formen3(e)!;
      final slot = const ['praesens', 'praeteritum', 'perfekt'][r.nextInt(3)];
      final richtig = f[slot]!;
      final andere = <String>{};
      switch (slot) {
        case 'praesens':
          final teile = wort.split(' ');
          final stamm = teile.first.replaceFirst(RegExp(r'e?n$'), '');
          // Ablenker mit demselben Stamm (falsche Person/Endung) — sonst
          // wäre die Antwort als einzige «Präsens-ähnliche» offensichtlich.
          andere
            ..add('${stamm}t')
            ..add('${stamm}st')
            ..add('${stamm}et')
            ..add(f['praeteritum']!);
        case 'praeteritum':
          andere
            ..add(_schwachPraet(wort))
            ..add(f['praesens']!);
        case 'perfekt':
          final teile = richtig.split(' ');
          final hilfs = teile.first == 'hat' ? 'ist' : 'hat';
          final p2 = teile.sublist(1).join(' ');
          andere.add('$hilfs $p2');
          if (p2.endsWith('en')) {
            final schwach = '${p2.substring(0, p2.length - 2)}t';
            andere
              ..add('${teile.first} $schwach')
              ..add('$hilfs $schwach');
          }
      }
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: '$wort  ⇒  ${_slotName[slot]}',
        hinweis: {'fa': _slotFa[slot]!, 'en': _slotName[slot]!},
        antwort: richtig,
        optionen: schreiben ? const [] : _mischen(richtig, andere, r),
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
