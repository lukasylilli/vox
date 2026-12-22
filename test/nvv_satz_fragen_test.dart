// Nomen-Verb-Verbindungen (Lukas 2026-12-22, UEBUNGEN «۴ر») — Ausdruck-
// Karten, Satzkarten und die fünfzehn Übungen von nvv_satz_fragen.dart,
// geprüft an den echten Dateien: jede Deck-Zeile hat ihre Karte, die
// Übungssätze sind wörtlich die Sätze der Karten, jede Variable (Nomen,
// Verb, jede Präposition, sich) ist ein eigenes Feld, genau eine Antwort.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vox/features/leitner/data/nvv_satz_fragen.dart';
import 'package:vox/features/leitner/data/uebung_fragen.dart' hide uebungenNvv;
import 'package:vox/features/vokabular/data/vokab_index.dart';
import 'package:vox/features/vokabular/data/vokab_schema.dart';
import 'package:vox/features/wortschatz/data/vox_buecher.dart';

Map<String, dynamic> _karte(String id) => (jsonDecode(File(
            'assets/vocab/${id.substring(0, id.indexOf('_'))}/$id.json')
        .readAsStringSync()) as Map)
    .cast<String, dynamic>();

void main() {
  final buch = voxBuecherLesen(File(voxBuecherAsset).readAsStringSync())
      .firstWhere((b) => b.id == 'nomen_verb_verbindungen');
  final nv = vokabNvvZeilen(jsonDecode(File(vokabNvvDatei).readAsStringSync()));
  final karten = {for (final id in buch.karten) id: _karte(id)};
  final byId = <String, Map<String, dynamic>>{
    for (final MapEntry(key: id, value: k) in karten.entries)
      id: {
        'id': id,
        'wort': k['wort'],
        'wortart': k['wortart'],
        'niveau': k['niveau'],
        'uebersetzung': k['uebersetzung'],
        'nv': ?nv[id],
      },
  };
  final wendungen = [
    for (final id in buch.karten) if (id.startsWith('ausdruck_')) id,
  ];
  final satzkarten = [
    for (final id in buch.karten) if (id.startsWith('zusammenfassung_')) id,
  ];
  final deck = (jsonDecode(File('assets/data/nvv_data.json').readAsStringSync())
          as List)
      .cast<Map<String, dynamic>>();

  test('jede Deck-Zeile hat ihre Karte; Buch vollständig', () {
    expect(deck.length, 346);
    expect({for (final d in deck) d['karte']}, wendungen.toSet());
    expect(satzkarten.length, wendungen.length);
    expect(nv.keys.toSet(), buch.karten.toSet());
  });

  test('Karten gültig ohne Warnung; Deck-Satz wörtlich auf der Karte', () {
    final warnungen = <String>[];
    for (final k in karten.values) {
      final p = vokabPruefeKarte(k);
      expect(p.fehler, isEmpty, reason: '${k['id']}');
      warnungen.addAll(p.warnungen);
    }
    expect(warnungen, isEmpty);
    for (final d in deck) {
      final k = karten[d['karte']]!;
      expect([for (final w in k['weitere_beispiele'] as List) w['satz']],
          contains(d['example_de']));
      // 342/343 = doppelte Zeilen (Rat geben, Rede halten): dieselbe
      // Bedeutung, nur anders gereiht ⇒ eine Karte.
      if (d['id'] == 342 || d['id'] == 343) continue;
      expect((k['uebersetzung'] as Map)['fa'], contains(d['meaning_fa']));
    }
  });

  test('Übungssätze = Sätze der Karten; Markierung sauber', () {
    for (final MapEntry(key: id, value: z) in nv.entries) {
      final k = karten[id]!;
      final eigene = id.startsWith('ausdruck_')
          ? [for (final b in k['beispiele'] as List) b['satz']]
          : [(k['details'] as Map)['satz']];
      final saetze = [for (final s in z['saetze'] as List) s as Map];
      expect([for (final s in saetze) nvvText('${s['satz']}')], eigene,
          reason: id);
      for (final s in saetze) {
        final t = nvvTeile('${s['satz']}');
        expect(t.any((x) => x.art == 'V'), isTrue, reason: '$id ${s['satz']}');
        expect(nvvText('${s['satz']}'), isNot(matches(r'[\[\]#*^~]| {2}')),
            reason: id);
      }
      if (z['ordnen'] case final List o?) {
        final ganz = nvvText('${saetze.last['satz']}');
        expect(ganz.replaceFirst(RegExp(r'[.?!]$'), ''), o.join(' '),
            reason: id);
      }
    }
  });

  test('jede Übung: Antwort richtig, falsche Eingabe falsch, keine '
      'doppelten Optionen', () {
    final zahl = <String, int>{};
    for (final e in byId.values) {
      for (final u in uebungenNvv) {
        if (!nvvUebungPasst(u, e, byId)) continue;
        final f = uebungKarte(u, e, byId);
        final wo = '${e['id']} $u';
        expect(f, isNotNull, reason: wo);
        zahl[u] = (zahl[u] ?? 0) + 1;
        expect(f!.antwort.trim(), isNotEmpty, reason: wo);
        expect(f.hinweis ?? f.optionenText, isNotEmpty, reason: wo);
        expect(uebungenNvvSchreiben.contains(u), f.schreiben, reason: wo);
        if (f.optionen.isNotEmpty) {
          expect(f.optionen.toSet().length, f.optionen.length, reason: wo);
          expect(f.optionen, contains(f.antwort), reason: wo);
        }
        if (f.teilAntworten.isNotEmpty) {
          expect('___'.allMatches(f.frage).length, f.teilAntworten.length,
              reason: wo);
          expect(f.richtig(f.teilAntworten.join('\n')), isTrue, reason: wo);
          expect(f.richtig(f.teilAntworten.map((_) => 'x').join('\n')), isFalse,
              reason: wo);
        } else {
          expect(f.richtig(f.antwort), isTrue, reason: wo);
          expect(f.frage.contains('___') || u == uebungNvvBedeutung ||
              u == uebungNvvFehler, isTrue, reason: '$wo ${f.frage}');
        }
      }
    }
    // Lukas 2026-12-17: keine Art fehlt.
    expect(zahl.keys.toSet(), uebungenNvv.toSet());
    for (final id in wendungen) {
      final da = {
        for (final u in uebungenNvv) if (nvvUebungPasst(u, byId[id]!, byId)) u,
      };
      expect(da, containsAll([uebungNvvBedeutung, uebungNvvSatz,
        uebungNvvSchreiben, uebungNvvWahlVerb, uebungNvvFehler]), reason: id);
    }
  });

  test('Lukas: jede Präposition und sich ist eine eigene Variable', () {
    final e = byId['ausdruck_sich_in_acht_nehmen_vor']!;
    final f = uebungKarte(uebungNvvPraep, e, byId)!;
    expect(f.teilAntworten, ['vor', 'in']);
    expect(uebungKarte(uebungNvvSich, e, byId)!.teilAntworten, ['sich']);
    final n = uebungKarte(uebungNvvNomen, e, byId)!;
    expect(n.frage, contains('Acht'));
    expect(n.teilAntworten, ['Nimm', 'dich', 'vor', 'in']);
  });

  test('gegebene Variable steht im Satz, gefragte nicht als Hinweis', () {
    for (final e in byId.values) {
      final z = nv[e['id']]!;
      if (nvvUebungPasst(uebungNvvNomen, e, byId)) {
        final f = uebungKarte(uebungNvvNomen, e, byId)!;
        final n = nvvTeile('${((z['saetze'] as List).first as Map)['satz']}')
            .firstWhere((t) => t.art == 'N');
        expect(f.frage, contains(n.text), reason: '${e['id']}');
      }
    }
  });

  test('zwei Präpositionen richtig: sich Mühe geben bei / mit', () {
    final e = byId['ausdruck_sich_muehe_geben_bei_mit']!;
    final f = uebungKarte(uebungNvvPraep, e, byId)!;
    expect(f.teilAntworten, ['bei']);
    expect(f.richtig('mit'), isTrue);
    expect(f.richtig('auf'), isFalse);
  });
}
