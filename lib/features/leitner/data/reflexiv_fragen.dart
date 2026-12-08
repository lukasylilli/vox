// FILE: lib/features/leitner/data/reflexiv_fragen.dart
// PHASE: Wortschatz 4ه — Deck ④ Reflexivverben (Lukas 2026-12-07/08)
// PURPOSE: Die Übungen des Decks, nur aus Index-Daten (Prinzip 7):
//          · refl_pronomen    «Ich wasche ___ die Hände.» ⇒ mir — getippt,
//                             OHNE Hinweis auf die Wortart (Lukas: die Lücke
//                             ist eine Falle — wer nicht weiß, dass hier ein
//                             Pronomen fehlt, schreibt vielleicht «an»)
//          · refl_kasus       dasselbe nur mit mich/mir/dich/dir — dort zeigt
//                             das Pronomen den Kasus (Akkusativ / Dativ)
//          · refl_mit_ohne    mit oder ohne Pronomen? («Ich wasche ___ das
//                             Auto.» ⇒ —), auch die Sätze ohne «sich»
//          · refl_stammformen wäscht sich · wusch sich · hat sich gewaschen
//          Die Präposition übt die Präpositionskarte (praep_praeposition).
//          Sätze: die Satzkarten des Decks (deck «reflexiv», Regel 29). Der
//          Stand liegt auf der Wortkarte der Deck-Bedeutung (wie Deck ③).
//          Jede Übung eigener Stand (Prinzip 6). Rein —
//          test/reflexiv_fragen_test.dart.
import 'dart:math';

import 'uebung_fragen.dart';

const uebungReflPronomen = 'refl_pronomen';
const uebungReflKasus = 'refl_kasus';
const uebungReflMitOhne = 'refl_mit_ohne';
const uebungReflStammformen = 'refl_stammformen';

const uebungenReflexiv = {
  uebungReflPronomen,
  uebungReflKasus,
  uebungReflMitOhne,
  uebungReflStammformen,
};

/// Antwort «kein Pronomen» in «mit oder ohne».
const reflOhne = '—';

const _reflPronomen = {'mich', 'dich', 'sich', 'uns', 'euch', 'mir', 'dir'};

/// Pronomen, an denen man den Kasus sieht (Lukas: «mich oder mir»).
const _reflKasusPronomen = {'mich', 'mir', 'dich', 'dir'};

const _zwilling = {'mich': 'mir', 'mir': 'mich', 'dich': 'dir', 'dir': 'dich'};

/// Ein Satz des Decks mit Lücke: Satz mit «___», Antwort (Pronomen oder
/// [reflOhne]), Übersetzung als Hinweis.
typedef ReflLuecke = ({String frage, String antwort, Map<String, String> hinweis});

/// Satzkarten des Decks für eine Wortkarte: die mit «sich» zeigen auf sie;
/// die ohne «sich» zeigen auf die Karte ihrer eigenen Bedeutung und gehören
/// über den gemeinsamen id-Stamm (zusammenfassung_<verb>_reflexiv_) dazu.
typedef _Saetze = ({List<Map<String, dynamic>> mit, List<Map<String, dynamic>> ohne});

final _cache = Expando<Map<String, _Saetze>>();

String? _stamm(String id) {
  final m = RegExp(r'^(zusammenfassung_.+_reflexiv_)\d+$').firstMatch(id);
  return m?.group(1);
}

Map<String, dynamic>? _z(Map<String, dynamic> e) {
  final z = e['zusammenfassung'];
  return z is Map && z['deck'] == 'reflexiv' && z['satz'] is String
      ? z.cast<String, dynamic>()
      : null;
}

/// Reflexivpronomen des Satzes (aus `kasus_rollen`) oder null.
String? _pronomen(Map<String, dynamic> z) {
  final r = (z['kasus_rollen'] as Map?) ?? const {};
  final p = [
    for (final l in r.values)
      for (final t in (l as List?) ?? const [])
        if (_reflPronomen.contains(t)) t as String,
  ];
  return p.length == 1 ? p.single : null;
}

Map<String, _Saetze> _alle(Map<String, Map<String, dynamic>> byId) =>
    _cache[byId] ??= () {
      final mit = <String, List<Map<String, dynamic>>>{};
      final stammZuKarte = <String, String>{};
      final ohne = <String, List<Map<String, dynamic>>>{};
      final ids = byId.keys.toList()..sort();
      for (final id in ids) {
        final e = byId[id]!;
        final z = _z(e);
        if (z == null) continue;
        final st = _stamm(id);
        final karten = (z['karten'] as List?) ?? const [];
        if (karten.isEmpty) continue;
        if (_pronomen(z) != null) {
          final k = '${karten.first}';
          mit.putIfAbsent(k, () => []).add(e);
          if (st != null) stammZuKarte[st] ??= k;
        } else {
          ohne.putIfAbsent('$id', () => []).add(e);
        }
      }
      final aus = <String, _Saetze>{};
      for (final MapEntry(key: k, value: l) in mit.entries) {
        aus[k] = (mit: l, ohne: <Map<String, dynamic>>[]);
      }
      // Satz ohne «sich»: zur Karte, auf die er zeigt, wenn sie selbst
      // Sätze mit «sich» hat (vorstellen: «sich vorstellen» ⇄ «jemanden
      // vorstellen» — dieselbe Karte); sonst über den id-Stamm zur Karte
      // der Sätze mit «sich» desselben Verbs.
      for (final MapEntry(key: sid, value: l) in ohne.entries) {
        final z = _z(l.first)!;
        final eigen = '${(z['karten'] as List).first}';
        final st = _stamm(sid);
        final k = aus.containsKey(eigen)
            ? eigen
            : (st == null ? null : stammZuKarte[st]);
        if (k != null) aus[k]!.ohne.addAll(l);
      }
      return aus;
    }();

_Saetze _saetze(Map<String, dynamic> e, Map<String, Map<String, dynamic>> byId) =>
    _alle(byId)[e['id']] ?? (mit: const [], ohne: const []);

RegExp _wortGrenze(String t) => RegExp(
    '(?<![\\p{L}])${RegExp.escape(t)}(?![\\p{L}])',
    unicode: true,
    caseSensitive: false);

Map<String, String> _hinweis(Map<String, dynamic> satzkarte) {
  final u = (satzkarte['uebersetzung'] as Map?) ?? const {};
  String erst(Object? l) =>
      l is List && l.isNotEmpty ? '${l.first}' : (l is String ? l : '');
  return {'fa': erst(u['fa']), 'en': erst(u['en'])};
}

/// Lücken für das Pronomen — nur wenn es genau EINMAL im Satz steht (sonst
/// stünde die Antwort in der Frage).
List<ReflLuecke> _pronomenLuecken(List<Map<String, dynamic>> saetze,
    {bool nurKasus = false}) => [
      for (final e in saetze)
        if (_z(e) case final z?)
          if (_pronomen(z) case final p?)
            if (!nurKasus || _reflKasusPronomen.contains(p))
              if (_wortGrenze(p).allMatches(z['satz'] as String).toList()
                  case final t when t.length == 1)
                (
                  frage: (z['satz'] as String)
                      .replaceRange(t.single.start, t.single.end, '___'),
                  antwort: (z['satz'] as String)
                      .substring(t.single.start, t.single.end),
                  hinweis: _hinweis(e),
                ),
    ];

/// Lücke im Satz OHNE «sich»: dort, wo das Pronomen stehen würde — direkt
/// vor dem ersten Objekt («Ich wasche ___ das Auto.»).
List<ReflLuecke> _ohneLuecken(List<Map<String, dynamic>> saetze) {
  final aus = <ReflLuecke>[];
  for (final e in saetze) {
    final z = _z(e);
    if (z == null) continue;
    final satz = z['satz'] as String;
    final r = (z['kasus_rollen'] as Map?) ?? const {};
    var pos = -1;
    for (final l in r.values) {
      for (final t in (l as List?) ?? const []) {
        final m = RegExp('(?<![\\p{L}])${RegExp.escape('$t')}(?![\\p{L}])',
                unicode: true)
            .firstMatch(satz);
        if (m != null && (pos < 0 || m.start < pos)) pos = m.start;
      }
    }
    if (pos <= 0) continue;
    aus.add((
      frage: satz.replaceRange(pos, pos, '___ '),
      antwort: reflOhne,
      hinweis: _hinweis(e),
    ));
  }
  return aus;
}

/// Die drei Stammformen MIT «sich» — nur wenn das Verb der Satzkarten
/// genau das Verb der Karte ist («sich scheiden lassen» ≠ «scheiden» ⇒
/// keine Frage; nie raten). Gibt auch den Infinitiv der Frage zurück.
({String wort, Map<String, String> mitSich, Map<String, String> ohneSich})?
    _formen(Map<String, dynamic> e, List<Map<String, dynamic>> mit) {
  final f = e['formen3'];
  if (f is! Map || mit.isEmpty) return null;
  final satzWort = '${mit.first['wort']}';
  String kern(String w) => w
      .replaceAll(RegExp(r'\bsich\b'), '')
      .replaceAll(RegExp(r'\betw\.'), '')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  var kartenWort = '${e['wort']}';
  final pk = e['praep_karte'];
  if (pk is Map && pk['ohne_praeposition'] is String) {
    kartenWort = pk['ohne_praeposition'] as String;
  }
  if (kern(satzWort) != kern(kartenWort)) return null;
  final ohne = <String, String>{};
  final mitS = <String, String>{};
  for (final slot in const ['praesens', 'praeteritum', 'perfekt']) {
    final x = f[slot];
    if (x is! String || x.isEmpty) return null;
    final teile = x.split(' ');
    ohne[slot] = x;
    mitS[slot] = [teile.first, 'sich', ...teile.skip(1)].join(' ');
  }
  return (wort: satzWort, mitSich: mitS, ohneSich: ohne);
}

bool reflUebungPasst(String uebung, Map<String, dynamic> e,
    Map<String, Map<String, dynamic>> byId) {
  final s = _saetze(e, byId);
  if (s.mit.isEmpty) return false;
  return switch (uebung) {
    uebungReflPronomen => _pronomenLuecken(s.mit).isNotEmpty,
    uebungReflKasus => _pronomenLuecken(s.mit, nurKasus: true).isNotEmpty,
    uebungReflMitOhne => _ohneLuecken(s.ohne).isNotEmpty &&
        _pronomenLuecken(s.mit).isNotEmpty,
    uebungReflStammformen => _formen(e, s.mit) != null,
    _ => false,
  };
}

List<String> _mischen(String richtig, Iterable<String> andere, Random r,
    {int max = 4}) {
  final rest = {...andere}..remove(richtig);
  final l = rest.toList()..shuffle(r);
  return [richtig, ...l.take(max - 1)]..shuffle(r);
}

UebungFrage? reflUebungFrage(
  String uebung,
  Map<String, dynamic> e,
  Map<String, Map<String, dynamic>> byId, {
  required bool schreiben,
  required Random zufall,
}) {
  final r = zufall;
  final id = e['id'] as String;
  final s = _saetze(e, byId);
  switch (uebung) {
    case uebungReflPronomen:
    case uebungReflKasus:
      // Immer getippt (uebungenImmerSchreiben), kein Wortart-Hinweis.
      final l =
          _pronomenLuecken(s.mit, nurKasus: uebung == uebungReflKasus);
      final x = l[r.nextInt(l.length)];
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: x.frage,
        hinweis: x.hinweis,
        antwort: x.antwort,
      );
    case uebungReflMitOhne:
      final mit = _pronomenLuecken(s.mit), ohne = _ohneLuecken(s.ohne);
      final x = r.nextBool()
          ? mit[r.nextInt(mit.length)]
          : ohne[r.nextInt(ohne.length)];
      // Immer drei Optionen: «—» und zwei Pronomen.
      final pronomen = x.antwort == reflOhne
          ? (['mich', 'mir', 'dich', 'dir', 'uns', 'euch']..shuffle(r))
              .take(1)
              .followedBy(const ['sich'])
          : [
              x.antwort,
              _zwilling[x.antwort.toLowerCase()] ??
                  ({'sich', 'uns', 'euch'}..remove(x.antwort.toLowerCase()))
                      .elementAt(r.nextInt(2)),
            ];
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: x.frage,
        hinweis: x.hinweis,
        antwort: x.antwort,
        optionen: [reflOhne, ...pronomen]..shuffle(r),
      );
    case uebungReflStammformen:
      final f = _formen(e, s.mit)!;
      const slots = ['praesens', 'praeteritum', 'perfekt'];
      final slot = slots[r.nextInt(3)];
      final richtig = f.mitSich[slot]!;
      final ohneSich = f.ohneSich[slot]!;
      final teile = ohneSich.split(' ');
      // Ablenker: ohne «sich», «sich» an falscher Stelle, andere Zeit /
      // anderes Hilfsverb — immer mindestens zwei mit «sich».
      final andere = <String>{
        ohneSich,
        'sich $ohneSich',
        if (slot == 'perfekt')
          [teile.first == 'hat' ? 'ist' : 'hat', 'sich', ...teile.skip(1)]
              .join(' ')
        else
          f.mitSich[slot == 'praesens' ? 'praeteritum' : 'praesens']!,
      };
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: '${f.wort}  ⇒  ${_slotName[slot]}',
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
