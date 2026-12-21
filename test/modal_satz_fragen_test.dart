// Deck ⑦ Modalverben, zweite Runde (Lukas 2026-12-21, «۴ق») —
// lib/features/leitner/data/modal_satz_fragen.dart. Geprüft an den echten
// Satzkarten (assets/vocab/zusammenfassung/*_modal_*.json) und
// assets/data/modalverben_uebungen.json.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:vox/features/leitner/data/modal_satz_fragen.dart';
import 'package:vox/features/leitner/data/uebung_fragen.dart';
import 'package:vox/features/vokabular/data/vokab_index.dart';
import 'package:vox/features/wortschatz/data/vox_buecher.dart';

final _buch = voxBuecherLesen(File(voxBuecherAsset).readAsStringSync())
    .firstWhere((b) => b.id == 'modalverben');

Map<String, Map<String, dynamic>> _byId() {
  final md = vokabModalSatzZeilen(
    jsonDecode(File(vokabModalSatzDatei).readAsStringSync()),
  );
  final out = <String, Map<String, dynamic>>{};
  for (final id in _buch.karten) {
    if (!id.startsWith('zusammenfassung_')) continue;
    final k = (jsonDecode(
      File('assets/vocab/zusammenfassung/$id.json').readAsStringSync(),
    ) as Map).cast<String, dynamic>();
    out[id] = {
      'id': id,
      'wort': k['wort'],
      'wortart': k['wortart'],
      'niveau': k['niveau'],
      'uebersetzung': k['uebersetzung'],
      'zusammenfassung': k['details'],
      'md': ?md[id],
    };
  }
  return out;
}

void main() {
  final byId = _byId();
  final saetze = byId.values.toList();

  test('jede Satzkarte des Buchs hat Übungsdaten, Satz = Karte', () {
    expect(saetze.length, greaterThan(200));
    for (final e in saetze) {
      final z = e['md'] as Map?;
      expect(z, isNotNull, reason: '${e['id']}');
      expect(mdText('${z!['satz']}'), (e['zusammenfassung'] as Map)['satz'],
          reason: '${e['id']}');
    }
  });

  test('jede Übungsart; eine Antwort; nie in der Frage; Form angegeben', () {
    final zahl = <String, int>{};
    for (final e in saetze) {
      for (final u in uebungenMd) {
        if (!uebungPasst(u, e, byId)) continue;
        zahl[u] = (zahl[u] ?? 0) + 1;
        for (var seed = 0; seed < 3; seed++) {
          final f = mdUebungFrage(u, e, byId, zufall: Random(seed))!;
          final wo = '${e['id']} $u: ${f.frage} ⇒ ${f.antwort}';
          if (f.teilAntworten.isNotEmpty) {
            expect(f.richtig(f.teilAntworten.join('\n')), isTrue, reason: wo);
          } else {
            expect(f.richtig(f.antwort), isTrue, reason: wo);
          }
          if (f.optionen.isNotEmpty) {
            expect(f.optionen.toSet().length, f.optionen.length, reason: wo);
            expect(f.optionen, contains(f.antwort), reason: wo);
            expect(f.optionen.length, greaterThanOrEqualTo(2), reason: wo);
          }
          expect(f.frage.contains('[['), isFalse, reason: wo);
          if (f.felder.isEmpty && f.optionen.isEmpty && f.bausteine.isEmpty) {
            expect(f.frage, contains('___'), reason: wo);
          }
        }
      }
    }
    for (final u in uebungenMd) {
      expect(zahl[u] ?? 0, greaterThan(20), reason: u);
    }
  });

  test('Ersatzinfinitiv: «gekonnt» statt «können» ist nie richtig', () {
    for (final e in saetze) {
      if (!uebungPasst(uebungMdFehler, e, byId)) continue;
      final z = e['md'] as Map;
      for (final f in z['falsch'] as List) {
        expect(f, isNot(mdText('${z['satz']}')));
      }
    }
    final p = (byId['zusammenfassung_koennen_modal_21']!['md'] as Map)['falsch']
        as List;
    expect(p, contains('Ich habe gestern nicht kommen gekonnt.'));
  });

  test('zu: Modalverb ohne zu, brauchen/haben/sein mit zu', () {
    final mit = (byId['zusammenfassung_muessen_modal_32']!['md'] as Map)['zu']
        as Map;
    expect(mit['zu'], isTrue);
    final ohne = (byId['zusammenfassung_koennen_modal_10']!['md'] as Map)['zu']
        as Map;
    expect(ohne['zu'], isFalse);
  });

  test('Gebrauch: alle Gebrauchsweisen der Grammatik kommen vor', () {
    final da = {for (final e in saetze) '${(e['md'] as Map)['gebrauch']}'};
    for (final g in mdGebrauchText.keys) {
      expect(da, contains(g), reason: g);
    }
  });
}
