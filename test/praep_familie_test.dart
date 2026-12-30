// Lukas 2026-12-06 und 2026-12-30: Ein Wort mit fester Präposition hat je
// Präposition eine EIGENE Karte, dazu eine Mutterkarte, und alle stehen im
// passenden Auswendiglernen-Deck. Wächter für alle Karten (REGELN §5).
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vox/features/wortschatz/data/vox_buecher.dart';

const _decks = {
  'verben_mit_praepositionen': 'verb_praep',
  'nomen_verb_adjektiv_praeposition': 'praepositionen',
};

/// Karten mit mehreren Präpositionen, die noch nicht aufgeteilt sind. Die
/// Liste darf nur kürzer werden; eine neue Karte muss gleich geteilt sein.
const _offenDatei = 'tool/daten/praep_offen.json';

final _muster = RegExp(
  r'(?<![\p{L}])(an|auf|aus|bei|durch|für|gegen|in|mit|nach|über|um|unter|'
  r'von|vor|zu|zwischen)(?=(?:/\p{L}+)? \+ (?:Akkusativ|Dativ))',
  unicode: true,
);

Map<String, Map<String, dynamic>> _karten() => {
  for (final o in ['verb', 'nomen', 'adjektiv', 'zusammenfassung'])
    for (final f in Directory('assets/vocab/$o').listSync().whereType<File>())
      f.uri.pathSegments.last.replaceAll('.json', ''):
          (jsonDecode(f.readAsStringSync()) as Map).cast<String, dynamic>(),
};

void main() {
  final karten = _karten();
  final praep = {
    for (final e in karten.entries)
      if (e.value['praep_karte'] is Map) e.key: e.value,
  };

  test('jede Präpositionskarte: Mutterkarte, Deck, Zusammenfassung', () {
    final buecher = {
      for (final b in voxBuecherLesen(File(voxBuecherAsset).readAsStringSync()))
        if (_decks.containsKey(b.id)) b.id: b.karten.toSet(),
    };
    final inZus = <String>{
      for (final z in karten.values)
        if (z['wortart'] == 'zusammenfassung')
          for (final k in ((z['details'] as Map)['karten'] as List))
            '${(z['details'] as Map)['deck']}|$k',
    };
    final fehler = <String>[];
    expect(praep.length, greaterThan(450));
    for (final MapEntry(key: id, value: k) in praep.entries) {
      if (!karten.containsKey(k['mutter'])) fehler.add('$id: keine Mutterkarte');
      final decks = [
        for (final e in buecher.entries)
          if (e.value.contains(id)) e.key,
      ];
      if (decks.isEmpty) fehler.add('$id: in keinem Deck mit Präpositionen');
      for (final d in decks) {
        if (!inZus.contains('${_decks[d]}|$id')) {
          fehler.add('$id: keine Zusammenfassung in $d');
        }
      }
    }
    expect(fehler, isEmpty, reason: fehler.join('\n'));
  });

  test('gleiche Vorderseite ⇒ jede Karte hat einen Hinweis vorne', () {
    final gruppen = <String, List<String>>{};
    for (final MapEntry(key: id, value: k) in praep.entries) {
      final vorne = (k['praep_karte'] as Map)['ohne_praeposition'];
      (gruppen['${k['wortart']}|$vorne'] ??= []).add(id);
    }
    final fehler = [
      for (final g in gruppen.values)
        if (g.length > 1)
          for (final id in g)
            if (praep[id]!['hinweis_vorne'] is! Map) id,
    ];
    expect(fehler, isEmpty);
  });

  test('mehrere Präpositionen ⇒ geteilt (offene Liste wird nur kürzer)', () {
    final geteilt = {
      for (final k in praep.values)
        '${k['mutter']}|${(k['praep_karte'] as Map)['praeposition']}',
    };
    final offen = <String>{};
    for (final MapEntry(key: id, value: k) in karten.entries) {
      if (praep.containsKey(id) || k['wortart'] == 'zusammenfassung') continue;
      final d = k['details'] as Map;
      final ps = <String>{
        for (final feld in ['rektion', 'mit_praeposition'])
          for (final m in (d[feld] as List?) ?? const [])
            if (m is Map)
              for (final t in _muster.allMatches('${m['muster']}')) t[1]!,
      };
      if (ps.length < 2) continue;
      final grund = id.replaceFirst(RegExp(r'_\d+$'), '');
      if (ps.any((p) => !geteilt.contains('$grund|$p'))) offen.add(id);
    }
    final datei = File(_offenDatei);
    if (Platform.environment['PRAEP_OFFEN'] == 'schreiben') {
      datei.writeAsStringSync(
        '${const JsonEncoder.withIndent(' ').convert({
          'hinweis': 'Karten mit mehreren Präpositionen, noch nicht geteilt. '
              'Darf nur kürzer werden (test/praep_familie_test.dart).',
          'offen': offen.toList()..sort(),
        })}\n',
      );
    }
    final bekannt = {
      for (final x in (jsonDecode(datei.readAsStringSync()) as Map)['offen'])
        x as String,
    };
    expect(
      offen.difference(bekannt),
      isEmpty,
      reason: 'je Präposition eine eigene Karte + Mutter + Deck (Regel 28)',
    );
    expect(
      bekannt.difference(offen),
      isEmpty,
      reason: 'schon geteilt ⇒ aus $_offenDatei streichen',
    );
  });
}
