// Wortschatz 4ه — Deck ④ Reflexivverben (Lukas 2026-12-07/08): die Übungen
// refl_pronomen, refl_kasus, refl_mit_ohne, refl_stammformen fragen aus
// Index-Daten (Satzkarten des Decks, formen3). Synthetische Karten +
// Wächter an den echten Daten.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:vox/features/leitner/data/uebung_fragen.dart';
import 'package:vox/features/wortschatz/data/vox_buecher.dart';

Map<String, dynamic> _satz(String id, String karte, String satz,
        Map<String, List<String>> rollen,
        {String wort = 'sich waschen'}) =>
    {
      'id': id,
      'wort': wort,
      'wortart': 'zusammenfassung',
      'uebersetzung': {
        'fa': ['ترجمه'],
        'en': ['translation'],
      },
      'zusammenfassung': {
        'deck': 'reflexiv',
        'karten': [karte],
        'satz': satz,
        'kasus_rollen': rollen,
      },
    };

void main() {
  final waschen = <String, dynamic>{
    'id': 'verb_waschen_2',
    'wort': 'waschen',
    'wortart': 'verb',
    'formen3': {
      'praesens': 'wäscht',
      'praeteritum': 'wusch',
      'perfekt': 'hat gewaschen',
    },
  };
  final anziehen = <String, dynamic>{
    'id': 'verb_anziehen_4',
    'wort': 'anziehen',
    'wortart': 'verb',
    'formen3': {
      'praesens': 'zieht an',
      'praeteritum': 'zog an',
      'perfekt': 'hat angezogen',
    },
  };
  final scheiden = <String, dynamic>{
    'id': 'verb_scheiden',
    'wort': 'scheiden',
    'wortart': 'verb',
    'formen3': {
      'praesens': 'scheidet',
      'praeteritum': 'schied',
      'perfekt': 'hat geschieden',
    },
  };
  final byId = <String, Map<String, dynamic>>{
    for (final e in [
      waschen,
      anziehen,
      scheiden,
      _satz('zusammenfassung_waschen_reflexiv_1', 'verb_waschen_2',
          'Ich wasche mir die Hände.', {
        'dativ': ['mir'],
        'akkusativ': ['die Hände'],
      }),
      _satz('zusammenfassung_waschen_reflexiv_2', 'verb_waschen_2',
          'Wascht euch vor dem Essen!', {
        'akkusativ': ['euch'],
      }),
      // ohne «sich»: zeigt auf eine andere Karte, gehört über den id-Stamm
      // zu waschen_2
      _satz('zusammenfassung_waschen_reflexiv_3', 'verb_waschen',
          'Die Pflegerin wäscht den Patienten.', {
        'akkusativ': ['den Patienten'],
      }, wort: 'waschen'),
      // Pronomen zweimal ⇒ keine Lücke (die Antwort stünde in der Frage)
      _satz('zusammenfassung_anziehen_reflexiv_1', 'verb_anziehen_4',
          'Zieh dich an, sonst erkältest du dich!', {
        'akkusativ': ['dich'],
      }, wort: 'sich anziehen'),
      _satz('zusammenfassung_scheiden_reflexiv_1', 'verb_scheiden',
          'Meine Nachbarn lassen sich scheiden.', {
        'akkusativ': ['sich'],
      }, wort: 'sich scheiden lassen'),
    ])
      e['id'] as String: e,
  };

  test('refl_pronomen: getippt, Lücke statt Pronomen, kein Wortart-Hinweis',
      () {
    for (var s = 0; s < 10; s++) {
      final f = uebungFrage(uebungReflPronomen, waschen, byId,
          schreiben: false, zufall: Random(s))!;
      expect(f.schreiben, isTrue);
      expect(f.frage, contains('___'));
      expect(['mir', 'euch'], contains(f.antwort));
      expect(f.frage.contains(f.antwort), isFalse);
      expect(f.hinweis, {'fa': 'ترجمه', 'en': 'translation'});
      expect(uebungenImmerSchreiben, contains(uebungReflPronomen));
    }
  });

  test('refl_kasus: nur mich/mir/dich/dir', () {
    for (var s = 0; s < 10; s++) {
      final f = uebungFrage(uebungReflKasus, waschen, byId,
          schreiben: false, zufall: Random(s))!;
      expect(f.antwort, 'mir');
      expect(f.frage, 'Ich wasche ___ die Hände.');
    }
  });

  test('Pronomen zweimal im Satz ⇒ keine Frage', () {
    expect(uebungPasst(uebungReflPronomen, anziehen, byId), isFalse);
    expect(uebungPasst(uebungReflMitOhne, anziehen, byId), isFalse);
  });

  test('refl_mit_ohne: Satz ohne «sich» ⇒ —, drei Optionen', () {
    final gesehen = <String>{};
    for (var s = 0; s < 20; s++) {
      final f = uebungFrage(uebungReflMitOhne, waschen, byId,
          schreiben: true, zufall: Random(s))!;
      expect(f.optionen, hasLength(3));
      expect(f.optionen, contains(reflOhne));
      expect(f.optionen, contains(f.antwort));
      expect(f.optionen.toSet(), hasLength(3));
      if (f.antwort == reflOhne) {
        expect(f.frage, 'Die Pflegerin wäscht ___ den Patienten.');
      }
      gesehen.add(f.antwort);
    }
    expect(gesehen, contains(reflOhne));
    expect(gesehen.difference({reflOhne}), isNotEmpty);
  });

  test('refl_stammformen: «sich» an der richtigen Stelle', () {
    final antworten = <String>{};
    for (var s = 0; s < 30; s++) {
      final f = uebungFrage(uebungReflStammformen, waschen, byId,
          schreiben: false, zufall: Random(s))!;
      expect(f.frage, startsWith('sich waschen'));
      expect(f.optionen, contains(f.antwort));
      expect(f.optionen.where((o) => o.contains('sich')).length,
          greaterThanOrEqualTo(2));
      antworten.add(f.antwort);
    }
    expect(antworten, {'wäscht sich', 'wusch sich', 'hat sich gewaschen'});
    final a = <String>{};
    for (var s = 0; s < 30; s++) {
      a.add(uebungFrage(uebungReflStammformen, anziehen, byId,
              schreiben: true, zufall: Random(s))!
          .antwort);
    }
    expect(a, {'zieht sich an', 'zog sich an', 'hat sich angezogen'});
  });

  test('anderes Verb im Satz («sich scheiden lassen») ⇒ keine Stammformen',
      () {
    expect(uebungPasst(uebungReflStammformen, scheiden, byId), isFalse);
    expect(uebungPasst(uebungReflPronomen, scheiden, byId), isTrue);
  });

  // ── Wächter an den echten Daten ───────────────────────────────────────
  group('Deck ④ echte Daten', () {
    final deck = (jsonDecode(
            File('assets/data/reflexiv_data.json').readAsStringSync()) as List)
        .cast<Map<String, dynamic>>();
    Map<String, dynamic>? karte(String id) {
      for (final d in Directory('assets/vocab').listSync().whereType<Directory>()) {
        final f = File('${d.path}/$id.json');
        if (f.existsSync()) {
          return jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
        }
      }
      return null;
    }

    const refl = {'mich', 'dich', 'sich', 'uns', 'euch', 'mir', 'dir'};
    List<String> rollen(Map<String, dynamic> s) => [
          for (final l in ((s['details'] as Map)['kasus_rollen'] as Map).values)
            for (final t in l as List) t as String,
        ];

    test('jede Zeile: Wortkarte + alle Karten vorhanden, Buch = Zeilen', () {
      final buch = voxBuecherLesen(File(voxBuecherAsset).readAsStringSync())
          .firstWhere((b) => b.id == 'reflexivverben');
      final alle = <String>[];
      for (final z in deck) {
        final id = z['karte'] as String?;
        expect(id, isNotNull, reason: '${z['verb_infinitive']} ohne Karte');
        final karten = (z['karten'] as List).cast<String>();
        expect(karten, contains(id));
        for (final k in karten) {
          expect(karte(k), isNotNull, reason: k);
          if (!alle.contains(k)) alle.add(k);
        }
      }
      expect(buch.karten, alle);
    });

    test('Satzkarten: ≥2 mit «sich» je Zeile, ohne «sich» bei Doppelverben',
        () {
      for (final z in deck) {
        final saetze = [
          for (final k in (z['karten'] as List).cast<String>())
            if (k.startsWith('zusammenfassung_')) karte(k)!,
        ];
        final mit = saetze.where((s) =>
            rollen(s).where(refl.contains).length == 1 &&
            ((s['details'] as Map)['karten'] as List).first == z['karte']);
        final ohne = saetze.where((s) => !rollen(s).any(refl.contains));
        expect(mit.length, greaterThanOrEqualTo(2), reason: '${z['karte']}');
        if (z['non_reflexive_meaning_fa'] != null) {
          expect(ohne, isNotEmpty, reason: '${z['karte']}: Satz ohne sich');
        }
        for (final s in saetze) {
          final satz = (s['details'] as Map)['satz'] as String;
          for (final t in rollen(s)) {
            expect(satz.contains(t), isTrue, reason: s['id'] as String);
          }
        }
        // Sätze ohne «sich» enthalten kein Pronomen, das reflexiv aussähe.
        for (final s in ohne) {
          final w = ((s['details'] as Map)['satz'] as String)
              .split(RegExp(r'[^\p{L}]+', unicode: true));
          expect(w.where({'mich', 'dich', 'mir', 'dir', 'uns', 'euch'}.contains),
              isEmpty,
              reason: s['id'] as String);
        }
      }
    });

    // Lukas 2026-12-08 «ثابت یا حذف‌شدنی»: wo ein Satz ohne «sich» zeigt,
    // dass das Verb in DIESER Bedeutung auch mit anderem Objekt geht, ist
    // «sich» nie «fest». Ein Satz ohne «sich» mit anderer Bedeutung (eigene
    // Karte: jemanden anstellen ≠ sich anstellen) widerspricht «fest» nicht
    // (Lehre «spezial_fest_weg», Hinweis verlassen). Seit 2026-12-20 (Lukas:
    // alle Zeilen geprüft, Duden) hat jede Zeile ein Etikett.
    test('sich_fest: nie «fest», wenn ein Satz ohne «sich» dieselbe Bedeutung hat', () {
      var fest = 0, weg = 0;
      for (final z in deck) {
        final f = z['sich_fest'];
        expect(f, isA<bool>(), reason: '${z['karte']}');
        f == true ? fest++ : weg++;
        final ohne = [
          for (final k in (z['karten'] as List).cast<String>())
            if (k.startsWith('zusammenfassung_'))
              if (!rollen(karte(k)!).any(refl.contains))
                if ((karte(k)!['details'] as Map)['karten'] case [
                  final erste,
                  ...,
                ] when erste == z['karte'])
                  k,
        ];
        if (f == true) expect(ohne, isEmpty, reason: '${z['karte']}');
      }
      expect(fest, greaterThan(30));
      expect(weg, greaterThan(50));
      final g = jsonDecode(File('assets/data/reflexiv_grammar.json')
          .readAsStringSync()) as Map<String, dynamic>;
      expect([
        for (final x in (g['sections'] as List).take(2)) (x as Map)['section_id']
      ], ['spezial_mich_mir', 'spezial_fest_weg']);
    });

    test('alle Reflexivpronomen kommen vor (Lukas: alle Personen)', () {
      final p = <String>{};
      for (final f in Directory('assets/vocab/zusammenfassung')
          .listSync()
          .whereType<File>()
          .where((f) => f.path.contains('_reflexiv_'))) {
        p.addAll(rollen(jsonDecode(f.readAsStringSync()) as Map<String, dynamic>)
            .where(refl.contains));
      }
      expect(p, refl);
    });
  });
}
