// FILE: tool/offene_teilung.dart
// Offene Teilungen für die ENDPRÜFUNG des Wortschatzes (Lukas 2026-12-30:
// «ثبت کن تا در پایان هنگام بازبینی نهایی بخش کلمات … چندتا کارت و کارت مادر
// بسازیم · از الان به بعد هم رعایت کن · هم تست بگذار»).
//
// Zwei Listen, beide dürfen nur KÜRZER werden:
//  · tool/daten/praep_offen.json — Karten mit mehreren Präpositionen, die noch
//    nicht je Präposition eine Karte haben (Prompt Regel 28).
//    `kein_festes` = geprüft: nur Ort/Richtung, keine feste Präposition.
//  · tool/daten/mehrdeutig_offen.json — Karten mit mehreren Übersetzungen, die
//    noch nicht gegen Duden geprüft und nicht geteilt sind (Regel 19). Ob es
//    verschiedene BEDEUTUNGEN oder nur Synonyme sind, sagt erst Duden.
//    `deutlich` = Zeichen für verschiedene Bedeutungen ⇒ zuerst prüfen;
//    `pruefen` = der Rest.
//    Geprüft wird nur an EINER Stelle vermerkt: pruefung_woerter.json
//    (dart tool/pruefung_woerter.dart --erledigt ok|geteilt|kein_duden <id>).
//
//   dart tool/offene_teilung.dart            prüfen (wie der Test) + Zahlen
//   dart tool/offene_teilung.dart --kuerzen  Erledigtes aus den Listen streichen
//
// Neue Karten kommen NIE in die Listen: Sie werden gleich geteilt oder nach
// Duden als «ok» vermerkt. Wächter: test/offene_teilung_test.dart.
import 'dart:convert';
import 'dart:io';

const praepOffenDatei = 'tool/daten/praep_offen.json';
const mehrdeutigDatei = 'tool/daten/mehrdeutig_offen.json';
const geprueftDatei = 'tool/daten/pruefung_woerter.json';

typedef Karten = Map<String, Map<String, dynamic>>;

Karten ladeKarten() => {
  for (final o in Directory('assets/vocab').listSync().whereType<Directory>())
    for (final f in o.listSync().whereType<File>())
      if (f.path.endsWith('.json'))
        f.uri.pathSegments.last.replaceAll('.json', ''):
            (jsonDecode(f.readAsStringSync()) as Map).cast<String, dynamic>(),
};

Map<String, dynamic> _json(String pfad) =>
    (jsonDecode(File(pfad).readAsStringSync()) as Map).cast<String, dynamic>();

Set<String> _menge(Object? x) => {for (final e in (x as List?) ?? []) '$e'};

bool _zaehlt(Map<String, dynamic> k) =>
    k['wortart'] != 'zusammenfassung' &&
    k['wortart'] != 'ausdruck' &&
    k['praep_karte'] is! Map &&
    (k['details'] as Map?)?['eigenname'] != true;

// ── Präpositionen ────────────────────────────────────────────────────────

final _praepMuster = RegExp(
  r'(?<![\p{L}])(an|auf|aus|bei|durch|für|gegen|in|mit|nach|über|um|unter|'
  r'von|vor|zu|zwischen)(?=(?:/\p{L}+)? \+ (?:Akkusativ|Dativ))',
  unicode: true,
);

/// Karten mit mindestens zwei Präpositionen im Muster, von denen eine noch
/// keine eigene Karte hat.
Set<String> praepUngeteilt(Karten karten) {
  // Schlüssel = Wort + Präposition, nicht die Mutterkarte: «die Wut» hat die
  // Mutter wütend, ihre Karten «die Wut auf / über» ebenso (2026-12-30).
  String wort(Object? w) => '$w'.replaceFirst('sich ', '');
  final geteilt = {
    for (final k in karten.values)
      if (k['praep_karte'] case final Map p)
        '${k['wortart']}|${wort(p['ohne_praeposition'])}|${p['praeposition']}',
  };
  return {
    for (final MapEntry(key: id, value: k) in karten.entries)
      if (_zaehlt(k))
        if (praepositionenDerKarte(k) case final ps when ps.length > 1)
          if (ps.any(
            (p) => !geteilt.contains('${k['wortart']}|${wort(k['wort'])}|$p'),
          ))
            id,
  };
}

Set<String> praepositionenDerKarte(Map<String, dynamic> k) => {
  for (final feld in const ['rektion', 'mit_praeposition'])
    for (final m in ((k['details'] as Map?)?[feld] as List?) ?? const [])
      if (m is Map)
        for (final t in _praepMuster.allMatches('${m['muster']}')) t[1]!,
};

// ── Bedeutungen ──────────────────────────────────────────────────────────

final _klammer = RegExp(r'\(.+?\)');

/// null = eine Bedeutung; sonst true = deutlich verschieden, false = prüfen.
bool? mehrdeutig(Map<String, dynamic> k) {
  final u = (k['uebersetzung'] as Map?) ?? const {};
  final fa = [for (final x in (u['fa'] as List?) ?? const []) '$x'];
  final en = [for (final x in (u['en'] as List?) ?? const []) '$x'];
  if (fa.length < 2 && en.length < 2) return null;
  // Zusatz in Klammern («(هندسه)», «(a secret)») grenzt eine Bedeutung ab.
  final zusatz =
      fa.length > 1 && fa.any(_klammer.hasMatch) ||
      en.length > 1 && en.any(_klammer.hasMatch);
  if (zusatz || fa.length > 2 && en.length > 2) return true;
  return fa.length > 1 && en.length > 1 ? false : null;
}

/// id ⇒ deutlich? — ungeteilte, noch nicht gegen Duden geprüfte Karten.
Map<String, bool> mehrdeutigUngeteilt(Karten karten) {
  final geprueft = (_json(geprueftDatei)['geprueft'] as Map).keys.toSet();
  final familie = <String, int>{};
  String grund(String id, Map<String, dynamic> k) =>
      k['homograph'] != null || RegExp(r'_\d+$').hasMatch(id)
      ? id.replaceFirst(RegExp(r'_(\d+|der|die|das)$'), '')
      : id;
  for (final MapEntry(key: id, value: k) in karten.entries) {
    if (_zaehlt(k))
      familie.update(grund(id, k), (n) => n + 1, ifAbsent: () => 1);
  }
  return {
    for (final MapEntry(key: id, value: k) in karten.entries)
      if (_zaehlt(k) && !geprueft.contains(id) && familie[grund(id, k)]! < 2)
        if (mehrdeutig(k) case final d?) id: d,
  };
}

// ── Vergleich mit den Listen ─────────────────────────────────────────────

/// `neu` = muss gleich geteilt/geprüft werden · `erledigt` = aus der Liste
/// streichen.
typedef Stand = ({Set<String> neu, Set<String> erledigt});

Stand praepStand(Karten karten) {
  final d = _json(praepOffenDatei);
  final offen = praepUngeteilt(karten)..removeAll(_menge(d['kein_festes']));
  final liste = _menge(d['offen']);
  return (neu: offen.difference(liste), erledigt: liste.difference(offen));
}

Stand mehrdeutigStand(Karten karten) {
  final d = _json(mehrdeutigDatei);
  final offen = mehrdeutigUngeteilt(karten).keys.toSet();
  final liste = {..._menge(d['deutlich']), ..._menge(d['pruefen'])};
  return (neu: offen.difference(liste), erledigt: liste.difference(offen));
}

void _schreibe(String pfad, Map<String, dynamic> d) => File(
  pfad,
).writeAsStringSync('${const JsonEncoder.withIndent(' ').convert(d)}\n');

/// Streicht Erledigtes aus beiden Listen (auch von pruefung_woerter.dart
/// nach jedem --erledigt aufgerufen). Neues wird nie aufgenommen.
void kuerzeListen(Karten karten) {
  for (final (pfad, weg) in [
    (praepOffenDatei, praepStand(karten).erledigt),
    (mehrdeutigDatei, mehrdeutigStand(karten).erledigt),
  ]) {
    if (weg.isEmpty) continue;
    final d = _json(pfad);
    for (final feld in const ['offen', 'deutlich', 'pruefen']) {
      if (d[feld] case final List l) {
        d[feld] = [
          for (final x in l)
            if (!weg.contains(x)) x,
        ];
      }
    }
    _schreibe(pfad, d);
    stdout.writeln('$pfad: ${weg.length} erledigt, gestrichen.');
  }
}

void main(List<String> args) {
  final karten = ladeKarten();
  if (args.contains('--kuerzen')) kuerzeListen(karten);
  final p = praepStand(karten), m = mehrdeutigStand(karten);
  {
    for (final x in {...p.erledigt, ...m.erledigt}) {
      stdout.writeln('· erledigt, noch in der Liste: $x  (--kuerzen)');
    }
  }
  final dp = _json(praepOffenDatei), dm = _json(mehrdeutigDatei);
  stdout.writeln(
    'Endprüfung offen: ${(dp['offen'] as List).length} mit mehreren '
    'Präpositionen · ${(dm['deutlich'] as List).length} deutlich mehrdeutig · '
    '${(dm['pruefen'] as List).length} zu prüfen',
  );
  for (final x in p.neu) {
    stdout.writeln('⛔ $x: mehrere Präpositionen ⇒ teilen (Regel 28)');
  }
  for (final x in m.neu) {
    stdout.writeln(
      '⛔ $x: mehrere Bedeutungen? Duden ⇒ teilen (Regel 19) oder '
      'dart tool/pruefung_woerter.dart --erledigt ok $x',
    );
  }
  if (p.neu.isNotEmpty || m.neu.isNotEmpty) exit(1);
}
