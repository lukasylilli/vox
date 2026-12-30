// Prüfung aller Adjektiv- und Verbkarten auf mehrere Bedeutungen
// (Entscheidung Lukas 2026-12-03: «همه به ترتیب الفبا» — alle, alphabetisch,
// jede gegen Duden; mehrere Bedeutungen ⇒ eine Karte je Bedeutung, Regel 19).
//
//   dart tool/pruefung_adj_verb.dart [N]
//       die nächsten N (Standard 20) noch nicht geprüften Karten, alphabetisch
//   dart tool/pruefung_adj_verb.dart --erledigt <ergebnis> <id> [<id> …]
//       markiert Karten als geprüft; <ergebnis>: ok | geteilt | kein_duden
//
// Stand: tool/daten/pruefung_adj_verb.json (id → Ergebnis). Karten mit
// "homograph" (die neuen Bedeutungs-Karten) zählen nicht mit.
import 'dart:convert';
import 'dart:io';

import 'offene_teilung.dart' show kuerzeListen, ladeKarten;

const _standDatei = 'tool/daten/pruefung_adj_verb.json';
const _ergebnisse = {'ok', 'geteilt', 'kein_duden'};

String _sortKey(String wort) => wort
    .toLowerCase()
    .replaceAll('ä', 'a')
    .replaceAll('ö', 'o')
    .replaceAll('ü', 'u')
    .replaceAll('ß', 'ss');

Map<String, String> _ladeStand() {
  final f = File(_standDatei);
  if (!f.existsSync()) return {};
  final daten = jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
  return (daten['geprueft'] as Map<String, dynamic>).map(
    (k, v) => MapEntry(k, v as String),
  );
}

void _speichereStand(Map<String, String> stand) {
  final sortiert = Map.fromEntries(
    stand.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
  );
  File(_standDatei).writeAsStringSync(
    '${const JsonEncoder.withIndent('  ').convert({'geprueft': sortiert})}\n',
  );
}

List<Map<String, dynamic>> _ladeKarten() {
  final karten = <Map<String, dynamic>>[];
  for (final ordner in ['assets/vocab/adjektiv', 'assets/vocab/verb']) {
    for (final f in Directory(ordner).listSync().whereType<File>()) {
      if (!f.path.endsWith('.json')) continue;
      final k = jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
      if (k['homograph'] != null) continue;
      karten.add(k);
    }
  }
  karten.sort((a, b) {
    final c = _sortKey(
      a['wort'] as String,
    ).compareTo(_sortKey(b['wort'] as String));
    return c != 0 ? c : (a['id'] as String).compareTo(b['id'] as String);
  });
  return karten;
}

void main(List<String> args) {
  final stand = _ladeStand();
  if (args.isNotEmpty && args.first == '--erledigt') {
    if (args.length < 3 || !_ergebnisse.contains(args[1])) {
      stderr.writeln('Aufruf: --erledigt <ok|geteilt|kein_duden> <id> …');
      exit(2);
    }
    // Alle Wortarten: auch Nomen werden hier vermerkt (Lukas 2026-12-30,
    // Endprüfung mehrdeutiger Karten, tool/offene_teilung.dart).
    final alle = ladeKarten();
    final ids = alle.keys.toSet();
    for (final id in args.skip(2)) {
      if (!ids.contains(id)) {
        stderr.writeln('⛔ unbekannte id: $id');
        exit(1);
      }
      stand[id] = args[1];
    }
    _speichereStand(stand);
    kuerzeListen(alle);
    stdout.writeln('${args.length - 2} als «${args[1]}» markiert.');
  }
  final karten = _ladeKarten();
  final offen = karten.where((k) => !stand.containsKey(k['id'])).toList();
  final geteilt = karten.where((k) => stand[k['id']] == 'geteilt').length;
  stdout.writeln(
    'Adjektive + Verben: ${karten.length} · geprüft: '
    '${karten.length - offen.length} (geteilt: $geteilt) · offen: ${offen.length}',
  );
  // Zahl für Lukas nach jeder Runde (Lukas 2026-12-03: «عدد رو کامل بنویس»):
  // ungeprüfte Adjektive/Verben + offene zurückgestellte Wörter.
  final zurueck =
      (jsonDecode(
                File('tool/daten/zurueckgestellt.json').readAsStringSync(),
              )['eintraege']
              as List)
          .where((e) => e['erledigt'] != true)
          .length;
  stdout.writeln(
    'Für Lukas: ${offen.length + zurueck} کل کلمات باقی مانده '
    '(${offen.length} ungeprüft + $zurueck zurückgestellt)',
  );
  if (args.isNotEmpty && args.first == '--erledigt') return;
  final n = args.isNotEmpty ? int.tryParse(args.first) ?? 20 : 20;
  for (final k in offen.take(n)) {
    final fa = (k['uebersetzung']['fa'] as List).join(' · ');
    final en = (k['uebersetzung']['en'] as List).join(' · ');
    stdout.writeln('· ${k['id']}  ${k['wort']}  [${k['niveau']}]  $fa  |  $en');
  }
}
