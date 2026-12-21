// Deck ⑨ Positionsverben (Lukas 2026-12-21, «۴ص»): liegen ⇄ legen ·
// sitzen ⇄ sich setzen / setzen · stehen ⇄ stellen · hängen ⇄ hängen —
// lib/features/leitner/data/positions_fragen.dart. Geprüft an den echten
// Satzkarten (assets/vocab/zusammenfassung/*_position_*.json) und
// assets/data/positionsverben_uebungen.json.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:vox/features/leitner/data/positions_fragen.dart';
import 'package:vox/features/leitner/data/uebung_fragen.dart';
import 'package:vox/features/vokabular/data/vokab_index.dart';
import 'package:vox/features/wortschatz/data/vox_buecher.dart';

final _buch = voxBuecherLesen(File(voxBuecherAsset).readAsStringSync())
    .firstWhere((b) => b.id == 'positionsverben');

Map<String, Map<String, dynamic>> _byId() {
  final zv = vokabPositionZeilen(
    jsonDecode(File(vokabPositionDatei).readAsStringSync()),
  );
  final out = <String, Map<String, dynamic>>{};
  for (final id in _buch.karten) {
    final ordner = id.startsWith('zusammenfassung_') ? 'zusammenfassung' : 'verb';
    final k = (jsonDecode(File('assets/vocab/$ordner/$id.json').readAsStringSync())
            as Map)
        .cast<String, dynamic>();
    out[id] = {
      'id': id,
      'wort': k['wort'],
      'wortart': k['wortart'],
      'niveau': k['niveau'],
      'uebersetzung': k['uebersetzung'],
      'zv': ?zv[id],
      'formen3': ?vokabFormen3(k),
      'unregelm': ?vokabUnregelmEintrag(k),
    };
  }
  return out;
}

const _dativ = {'dem', 'der'};
const _akk = {'den', 'die', 'das'};

void main() {
  final byId = _byId();
  final satzKarten = [
    for (final e in byId.values)
      if ('${e['id']}'.startsWith('zusammenfassung_')) e,
  ];

  test('Buch: zehn Wortkarten + 128 Satzkarten, jede mit Übungsdaten', () {
    expect(byId.length - satzKarten.length, 10);
    expect(satzKarten.length, 128);
    for (final e in satzKarten) {
      expect(e['zv'], isNotNull, reason: '${e['id']}');
    }
  });

  test('Wo + Dativ beim Zustand, Wohin + Akkusativ bei der Veränderung', () {
    for (final e in satzKarten) {
      final z = e['zv'] as Map;
      final a = zvTeile('${z['satz']}').firstWhere((t) => t.art == 'A').text;
      expect(z['zustand'] == true ? _dativ : _akk, contains(a),
          reason: '${e['id']}');
      // Gegenstück zeigt zurück, andere Art (Zustand ⇄ Veränderung).
      final g = byId['${z['gegen']}']!['zv'] as Map;
      expect(g['gegen'], e['id']);
      expect(g['zustand'], isNot(z['zustand']));
      // nur Hochdeutsch: Perfekt immer mit haben
      for (final t in zvTeile('${z['satz']}')) {
        if (t.art == 'H') {
          expect(t.text, startsWith('h'), reason: '${e['id']}');
        }
      }
    }
  });

  test('jede Übungsart; eine Antwort; nie in der Frage; Form angegeben', () {
    final zahl = <String, int>{};
    for (final e in byId.values) {
      for (final u in uebungenZv) {
        if (!uebungPasst(u, e, byId)) continue;
        zahl[u] = (zahl[u] ?? 0) + 1;
        final f = uebungKarte(u, e, byId)!;
        final wo = '${e['id']} $u: ${f.frage} ⇒ ${f.antwort}';
        if (f.teilAntworten.isNotEmpty) {
          expect(f.richtig(f.teilAntworten.join('\n')), isTrue, reason: wo);
        } else {
          expect(f.richtig(f.antwort), isTrue, reason: wo);
        }
        if (f.schreiben) expect(f.antwortForm, isNotNull, reason: wo);
        if (f.optionen.isNotEmpty) {
          expect(f.optionen.toSet().length, f.optionen.length, reason: wo);
          expect(f.optionen, contains(f.antwort), reason: wo);
        }
        expect(f.frage.contains('[['), isFalse, reason: wo);
      }
    }
    // hängen (hängt) ⇄ hängen (hängt): im Präsens gleich ⇒ keine Auswahl.
    expect(zahl[uebungZvWahl], 128 - 10);
    expect(zahl[uebungZvKasus], 128);
    expect(zahl[uebungZvSatz], 128);
    expect(zahl[uebungZvUmbau], 128);
    expect(zahl[uebungZvFehler], 128);
    expect(zahl[uebungZvPartizip], greaterThan(50));
    expect(zahl[uebungZvHilfsverb], zahl[uebungZvPartizip]);
    // Nachtrag 2026-12-21 (wie Deck ④–⑥).
    expect(zahl[uebungZvBedeutung], 128);
    expect(zahl[uebungZvOrdnen], 128);
    expect(zahl[uebungZvFormen], 10);
    expect(zahl[uebungZvSchreiben], greaterThan(4));
  });

  test('Bausteine: ergeben den Satz; Bedeutung: Gegenstück unter den Optionen',
      () {
    for (final e in satzKarten) {
      final z = e['zv'] as Map;
      final satz = zvText('${z['satz']}');
      final f = uebungKarte(uebungZvOrdnen, e, byId)!;
      expect('${f.antwort}.', satz, reason: '${e['id']}');
      expect(f.bausteine.join(' '), isNot(f.antwort));
      final b = uebungKarte(uebungZvBedeutung, e, byId)!;
      final texte = [for (final o in b.optionen) b.optionenText![o]!['fa']];
      final g = byId['${z['gegen']}']!['zv'] as Map;
      expect(texte, containsAll([z['fa'], g['fa']]), reason: '${e['id']}');
      expect(texte.toSet().length, 4);
    }
  });

  test('Verbkarten: hing ⇄ hängte, gehangen ⇄ gehängt, sich gesetzt', () {
    String formen(String id) =>
        uebungKarte(uebungZvFormen, byId[id]!, byId)!.antwort;
    expect(formen('verb_haengen'), 'hängt · hing · hat gehangen');
    expect(formen('verb_haengen_5'), 'hängt · hängte · hat gehängt');
    expect(formen('verb_setzen'), 'setzt sich · setzte sich · hat sich gesetzt');
    expect(formen('verb_liegen'), 'liegt · lag · hat gelegen');
    // Satzkarten bekommen keine Verbkarten-Übung und umgekehrt.
    for (final e in satzKarten) {
      expect(uebungPasst(uebungZvFormen, e, byId), isFalse);
    }
    expect(uebungPasst(uebungZvOrdnen, byId['verb_legen']!, byId), isFalse);
  });

  test('richtig oder falsch: die falschen Fassungen sind nie der Satz', () {
    for (final e in satzKarten) {
      final z = e['zv'] as Map;
      for (final f in z['falsch'] as List) {
        expect(zvText('$f'), isNot(zvText('${z['satz']}')));
      }
      for (var seed = 0; seed < 4; seed++) {
        final f = zvUebungFrage(uebungZvFehler, e, byId,
            zufall: Random(seed))!;
        final echt = f.frage == zvText('${z['satz']}');
        expect(f.antwort, echt ? zvRichtig : zvFalsch);
      }
    }
  });

  test('Hochdeutsch: «ist gelegen» ist im Hilfsverb nie richtig', () {
    for (final e in satzKarten) {
      if (!uebungPasst(uebungZvHilfsverb, e, byId)) continue;
      final f = uebungKarte(uebungZvHilfsverb, e, byId)!;
      for (final x in const ['ist', 'sind', 'war', 'waren', 'bin', 'bist']) {
        expect(f.richtig(x), isFalse);
      }
    }
  });
}
