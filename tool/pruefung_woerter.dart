// Endprüfung ALLER Wörter gegen Duden, alphabetisch (Lukas 2026-12-03: «همه به
// ترتیب الفبا» für Adjektive und Verben; 2026-12-30: «هم اسم، هم صفت، هم فعل …
// همه کلمات در بازبینی نهایی چک و کنترل شوند»). Mehrere Bedeutungen ⇒ eine
// Karte je Bedeutung (Regel 19), mehrere feste Präpositionen ⇒ Regel 28.
//
//   dart tool/pruefung_woerter.dart [N]
//       die nächsten N (Standard 20) noch nicht geprüften Wörter, alphabetisch
//       (⭐ = deutlich mehrdeutig, 🔗 = mehrere Präpositionen ungeteilt)
//   dart tool/pruefung_woerter.dart --erledigt <ergebnis> <id> [<id> …]
//       markiert Wörter als geprüft; <ergebnis>: ok | geteilt | kein_duden
//
// Stand: tool/daten/pruefung_woerter.json (id → Ergebnis). Ein Wort = seine
// Grundkarte: die weiteren Bedeutungen (homograph) und Präpositionskarten
// werden mit ihr geprüft. Wendungen und Zusammenfassungen sind keine Wörter.
// Wächter: test/offene_teilung_test.dart (kein Wort fehlt).
import 'dart:convert';
import 'dart:io';

import 'offene_teilung.dart' show Karten, kuerzeListen, ladeKarten, mehrdeutig, praepUngeteilt;

const _standDatei = 'tool/daten/pruefung_woerter.json';
const _ergebnisse = {'ok', 'geteilt', 'kein_duden'};

/// Alphabetisch ohne Artikel («der/die Abgeordnete» ⇒ abgeordnete) und «sich».
String _sortKey(String wort) => wort
    .toLowerCase()
    .replaceFirst(RegExp(r'^((der|die|das)(/(der|die|das))*|sich) '), '')
    .replaceAll('ä', 'a')
    .replaceAll('ö', 'o')
    .replaceAll('ü', 'u')
    .replaceAll('ß', 'ss');

/// Wendung, Zusammenfassung oder Präpositionskarte (gehört zur Grundkarte).
bool keinWort(Map<String, dynamic> k) =>
    k['wortart'] == 'zusammenfassung' ||
    k['wortart'] == 'ausdruck' ||
    k['praep_karte'] is Map;

Map<String, String> ladePruefStand() {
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

/// Alle Wörter der Endprüfung (Grundkarten aller Wortarten), alphabetisch.
/// Hat ein Wort nur Karten mit homograph, zählt die erste davon.
List<Map<String, dynamic>> pruefListe(Karten alle) {
  final karten = <Map<String, dynamic>>[];
  for (final MapEntry(key: id, value: k) in alle.entries) {
    if (keinWort(k)) continue;
    if (k['homograph'] != null) {
      final grund = id.replaceFirst(RegExp(r'_[^_]+$'), '');
      if (alle.containsKey(grund)) continue;
      final erste = alle.keys.where((x) => x.startsWith('${grund}_')).where(
        (x) => alle[x]!['homograph'] != null && alle[x]!['wort'] == k['wort'],
      );
      if (erste.reduce((a, b) => a.compareTo(b) < 0 ? a : b) != id) continue;
    }
    karten.add(k);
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
  final alle = ladeKarten();
  final stand = ladePruefStand();
  if (args.isNotEmpty && args.first == '--erledigt') {
    if (args.length < 3 || !_ergebnisse.contains(args[1])) {
      stderr.writeln('Aufruf: --erledigt <ok|geteilt|kein_duden> <id> …');
      exit(2);
    }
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
  final karten = pruefListe(alle);
  final offen = karten.where((k) => !stand.containsKey(k['id'])).toList();
  final geteilt = karten.where((k) => stand[k['id']] == 'geteilt').length;
  stdout.writeln(
    'Alle Wörter: ${karten.length} · geprüft: '
    '${karten.length - offen.length} (geteilt: $geteilt) · offen: ${offen.length}',
  );
  // Zahl für Lukas nach jeder Runde (Lukas 2026-12-03: «عدد رو کامل بنویس»):
  // ungeprüfte Wörter + offene zurückgestellte Wörter.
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
  final arten = <String, int>{};
  for (final k in offen) {
    arten.update('${k['wortart']}', (x) => x + 1, ifAbsent: () => 1);
  }
  stdout.writeln('Offen je Wortart: $arten');
  final praep = praepUngeteilt(alle);
  for (final k in offen.take(n)) {
    final zeichen =
        '${mehrdeutig(k) == true ? '⭐' : ''}'
        '${praep.contains(k['id']) ? '🔗' : ''}';
    final fa = (k['uebersetzung']['fa'] as List).join(' · ');
    final en = (k['uebersetzung']['en'] as List).join(' · ');
    stdout.writeln('· ${k['id']}  ${k['wort']}  [${k['niveau']}]$zeichen  $fa  |  $en');
  }
}
