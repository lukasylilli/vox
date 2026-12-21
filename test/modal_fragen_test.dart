// Wortschatz ۴ی — Deck ⑦ Modalverben (Lukas 2026-12-14): die Übungen
// modal_wahl, _konjugation, _bedeutung, _stellung, _perfekt, _hoeflich
// fragen aus Index-Daten (`modal` + Satzkarten des Decks). Wächter an den
// echten Daten (der Wortindex wird vor den Tests gebaut).
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:vox/features/leitner/data/uebung_fragen.dart';

Map<String, Map<String, dynamic>> _index() {
  final byId = <String, Map<String, dynamic>>{};
  for (final f in Directory('assets/vocab_index')
      .listSync()
      .whereType<File>()
      .where((f) => f.path.endsWith('.json'))) {
    final d = jsonDecode(f.readAsStringSync());
    if (d is Map && d['karten'] is List) {
      for (final k in d['karten'] as List) {
        final m = (k as Map).cast<String, dynamic>();
        byId[m['id'] as String] = m;
      }
    }
  }
  return byId;
}

List<UebungFrage> _alle(
  String u,
  Map<String, dynamic> e,
  Map<String, Map<String, dynamic>> byId,
) => [
  for (var s = 0; s < 20; s++)
    ?uebungFrage(u, e, byId, schreiben: true, zufall: Random(s)),
];

void main() {
  final byId = _index();
  final deck = (jsonDecode(
    File('assets/data/modalverben_data.json').readAsStringSync(),
  ) as Map)['verbs'] as List;
  Map<String, dynamic> karte(String id) => byId[id]!;

  test('Wortindex vorhanden', () => expect(byId, isNotEmpty));

  test('jede Deck-Zeile: Karte mit Modal-Tabellen, wahl + konjugation', () {
    for (final z in deck) {
      final e = byId[(z as Map)['karte']];
      expect(e, isNotNull, reason: z['karte']);
      expect(e!['modal'], isA<Map>(), reason: z['karte']);
      expect(uebungPasst(uebungModalWahl, e, byId), isTrue,
          reason: z['karte']);
      expect(uebungPasst(uebungModalKonjugation, e, byId), isTrue,
          reason: z['karte']);
    }
    // Nur Karten der Deck-Zeilen (moegen_3 trägt nur einen Deck-Satz).
    expect(byId['verb_moegen_3']?['modal'], isNull);
  });

  test('konjugation: getippt, Antwort nie Infinitiv; möchten = möchte …', () {
    for (final f in _alle(uebungModalKonjugation, karte('verb_duerfen'), byId)) {
      expect(f.optionen, isEmpty);
      expect(f.antwort, isNot('dürfen'));
    }
    final m = _alle(uebungModalKonjugation, karte('verb_moegen_2'), byId);
    expect(m, isNotEmpty);
    for (final f in m) {
      expect(f.frage, startsWith('möchten'));
      expect(f.antwort, startsWith('möcht'));
      expect(f.frage, isNot(contains('Präteritum')));
    }
  });

  test('wahl: Antwort unter den Optionen, keine verwechselbaren Paare', () {
    for (final z in deck) {
      for (final f in _alle(uebungModalWahl, karte((z as Map)['karte']), byId)) {
        expect(f.optionen, contains(f.antwort));
        expect(f.optionen.toSet().length, f.optionen.length);
        expect(f.frage, contains('___'));
        // Die Antwort hat nie ihren «Zwilling» neben sich (auf Persisch
        // gleich übersetzt): muss/soll, will/möchte.
        final o = f.optionen.map((x) => x.toLowerCase()).toSet();
        const zwilling = {'muss': 'soll', 'soll': 'muss', 'musst': 'sollst',
            'müsst': 'sollt', 'will': 'möchte', 'willst': 'möchtest'};
        final z = zwilling[f.antwort.toLowerCase()];
        if (z != null) expect(o, isNot(contains(z)), reason: f.frage);
      }
    }
  });

  test('bedeutung: nur verneint, nur müssen ↔ dürfen', () {
    for (final id in ['verb_muessen', 'verb_duerfen']) {
      final l = _alle(uebungModalBedeutung, karte(id), byId);
      expect(l, isNotEmpty, reason: id);
      for (final f in l) {
        expect(f.optionen, hasLength(2));
        expect(f.frage, matches(RegExp(r'\b(nicht|kein\w*)\b')));
      }
    }
    for (final id in ['verb_sollen', 'verb_wollen', 'verb_koennen']) {
      expect(uebungPasst(uebungModalBedeutung, karte(id), byId), isFalse,
          reason: id);
    }
  });

  test('stellung: Bausteine ergeben die Antwort, Perfekt mit drei Teilen', () {
    var drei = 0;
    for (final z in deck) {
      for (final f
          in _alle(uebungModalStellung, karte((z as Map)['karte']), byId)) {
        expect(f.bausteine.join(' ').split(' ')..sort(),
            f.antwort.split(' ')..sort());
        expect('___'.allMatches(f.frage).length, f.bausteine.length);
        if (f.bausteine.length == 3) drei++;
      }
    }
    expect(drei, greaterThan(0));
    // Seit Deck ⑦ zweite Runde (2026-12-21) hat jede Karte viele Sätze —
    // die Perfekt-Form mit drei Teilen kommt bei können weiter vor.
    final k = _alle(uebungModalStellung, karte('verb_koennen'), byId);
    expect(k.map((f) => f.antwort.split(' ').length), contains(3));
  });

  test('perfekt: letzter Infinitiv getippt (können, nicht gekonnt)', () {
    for (final id in ['verb_koennen', 'verb_muessen', 'verb_duerfen',
        'verb_wollen']) {
      final l = _alle(uebungModalPerfekt, karte(id), byId);
      expect(l, isNotEmpty, reason: id);
      for (final f in l) {
        expect(f.antwort, isNot(startsWith('ge')));
        expect(f.frage, endsWith('___.'));
      }
    }
  });

  test('höflich: Konjunktiv II, nie eine Präteritumform', () {
    expect(
      _alle(uebungModalHoeflich, karte('verb_koennen'), byId)
          .map((f) => f.antwort),
      contains('Könnten'),
    );
    expect(uebungPasst(uebungModalHoeflich, karte('verb_moegen_2'), byId),
        isTrue);
    // wollte/sollte = Präteritum ⇒ dem Satz nicht anzusehen ⇒ keine Frage.
    expect(uebungPasst(uebungModalHoeflich, karte('verb_wollen'), byId),
        isFalse);
  });

  test('آموزش ویژه (د): zwei Lektionen, jede Quizantwort unter den Optionen',
      () {
    final g = jsonDecode(
      File('assets/data/modalverben_grammar.json').readAsStringSync(),
    ) as Map;
    final l = (g['spezial_lektionen'] as List).cast<Map>();
    expect(l.map((x) => x['section_id']), [
      'spezial_muessen_sollen_duerfen',
      'spezial_perfekt_satzstellung',
    ]);
    for (final x in l) {
      for (final k in ['title', 'explanation', 'important_note', 'quiz_titel']) {
        expect(x['${k}_fa'], isNotEmpty, reason: '$k fa');
        expect(x['${k}_en'], isNotEmpty, reason: '$k en');
      }
      final quiz = (x['quiz'] as List).cast<Map>();
      expect(quiz.length, greaterThanOrEqualTo(5));
      for (final q in quiz) {
        expect(q['optionen'], contains(q['antwort']), reason: q['de']);
        expect('___'.allMatches(q['de'] as String).length, 1);
        expect(q['hinweis_fa'], isNotEmpty, reason: q['de']);
        expect(q['fa'], isNotEmpty);
        expect(q['en'], isNotEmpty);
      }
    }
  });

  test('Grammatik vervollständigt (Lukas-Skripte 2026-12-14): alle Bereiche, A1→C2',
      () {
    final g = jsonDecode(
      File('assets/data/modalverben_grammar.json').readAsStringSync(),
    ) as Map;
    final s = (g['sections'] as List).cast<Map>();
    final ids = s.map((x) => x['section_id']).toList();
    for (final id in [
      'a2_bedeutungen', 'a2_ohne_vollverb', 'b1_alle_zeiten', 'b1_ohne_zu',
      'b2_indirekte_rede', 'c1_ersatzformen', 'c2_verbalkomplex',
      // die früheren neun bleiben (nur ergänzt, nie gelöscht)
      'a1_grundlagen', 'a1_praesens', 'a2_praeteritum', 'a2_moechten',
      'b1_perfekt', 'b1_negation', 'b2_passiv', 'c1_subjektiv', 'c2_feinheiten',
    ]) {
      expect(ids, contains(id));
    }
    final stufen = s.map((x) => x['level'] as String).toList();
    expect(stufen, [...stufen]..sort());
    for (final x in s) {
      expect(x['explanation_fa'], isNotEmpty, reason: x['section_id']);
      expect(x['explanation_en'], isNotEmpty, reason: x['section_id']);
      expect((x['examples'] as List), isNotEmpty, reason: x['section_id']);
    }
  });

  test('Übungen aus Lukas\' PDF (2026-12-15): Lektion modalverben, verlinkt', () {
    final g = jsonDecode(
      File('assets/data/modalverben_grammar.json').readAsStringSync(),
    ) as Map;
    expect((g['uebungen_lektionen'] as List).map((x) => (x as Map)['lektion']),
        ['modalverben', 'modalverben-vertiefung']);
    final v = jsonDecode(
      File('assets/data/grammatik/verben-erweitert.json').readAsStringSync(),
    ) as Map;
    Map lek(String s) => (v['lessons'] as List).cast<Map>()
        .firstWhere((x) => x['slug'] == s);
    // A1–A2 in «modalverben», B1+ in «modalverben-vertiefung» (der
    // Niveautest zieht Fragen nach dem Niveau der Lektion).
    expect((lek('modalverben')['exerciseSlugs'] as List).length, 4 + 17);
    expect((lek('modalverben-vertiefung')['exerciseSlugs'] as List).length, 16);
    expect(lek('modalverben-vertiefung')['levels'], ['B1', 'B2', 'C1']);
    // «Du hast dürfen» aus der Vorlage ist korrigiert: gedurft.
    final texte = jsonEncode(v['exercises']);
    expect(texte, contains('gedurft'));
    expect(texte, isNot(contains('Du hast dürfen')));
  });
}
