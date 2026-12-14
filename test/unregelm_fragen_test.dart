// Wortschatz 4ط — Deck ⑥ Unregelmäßige Verben (Lukas 2026-12-09): die
// Übungen unregelm_formen, _infinitiv, _hilfsverb, _praesens, _ablaut,
// _satz fragen aus Index-Daten (`unregelm`, `formen3`, Satzkarten des
// Decks). Synthetische Karten + Wächter an den echten Daten.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:vox/features/leitner/data/uebung_fragen.dart';
import 'package:vox/features/vokabular/data/vokab_index.dart';

Map<String, dynamic> _verb(
  String id,
  String inf, {
  required String du,
  required String er,
  required List<String> praet,
  required String p2,
  required String hilfs,
  String? klasse,
  String? ablaut,
  bool sich = false,
}) => {
  'id': id,
  'wort': sich ? 'sich $inf' : inf,
  'wortart': 'verb',
  'uebersetzung': {
    'fa': ['معنی'],
    'en': ['meaning'],
  },
  'unregelm': {
    'infinitiv': inf,
    'du': du,
    'er': er,
    'praeteritum': praet,
    'partizip2': p2,
    'hilfs': hilfs,
    'klasse': ?klasse,
    'ablaut': ?ablaut,
    if (sich) 'sich': true,
  },
  'formen3': {
    'praesens': er,
    'praeteritum': praet.first,
    'perfekt': '$hilfs $p2',
  },
};

Map<String, dynamic> _satz(String id, String karte, String satz) => {
  'id': id,
  'wort': 'x',
  'wortart': 'zusammenfassung',
  'uebersetzung': {
    'fa': ['ترجمه'],
    'en': ['translation'],
  },
  'zusammenfassung': {
    'deck': 'unregelm_verben',
    'karten': [karte],
    'satz': satz,
    'kasus_rollen': {
      'akkusativ': ['letzte Woche'],
    },
  },
};

void main() {
  final fahren = _verb(
    'verb_fahren',
    'fahren',
    du: 'fährst',
    er: 'fährt',
    praet: ['fuhr', 'fuhrst', 'fuhren', 'fuhrt'],
    p2: 'gefahren',
    hilfs: 'ist',
    klasse: 'stark',
    ablaut: 'a-u-a',
  );
  final bekommen = _verb(
    'verb_bekommen',
    'bekommen',
    du: 'bekommst',
    er: 'bekommt',
    praet: ['bekam', 'bekamst', 'bekamen', 'bekamt'],
    p2: 'bekommen',
    hilfs: 'hat',
    klasse: 'stark',
    ablaut: 'o-a-o',
  );
  final bringen = _verb(
    'verb_bringen',
    'bringen',
    du: 'bringst',
    er: 'bringt',
    praet: ['brachte', 'brachtest', 'brachten', 'brachtet'],
    p2: 'gebracht',
    hilfs: 'hat',
    klasse: 'gemischt',
    ablaut: 'i-a-a',
  );
  final befinden = _verb(
    'verb_befinden',
    'befinden',
    du: 'befindest',
    er: 'befindet',
    praet: ['befand', 'befandest', 'befanden', 'befandet'],
    p2: 'befunden',
    hilfs: 'hat',
    klasse: 'stark',
    ablaut: 'i-a-u',
    sich: true,
  );
  final abfahren = _verb(
    'verb_abfahren',
    'abfahren',
    du: 'fährst ab',
    er: 'fährt ab',
    praet: ['fuhr ab', 'fuhrst ab', 'fuhren ab', 'fuhrt ab'],
    p2: 'abgefahren',
    hilfs: 'ist',
    klasse: 'stark',
    ablaut: 'a-u-a',
  );
  final byId = {
    for (final e in [
      fahren,
      bekommen,
      bringen,
      befinden,
      abfahren,
      _satz('s1', 'verb_fahren', 'Wir fuhren letzte Woche nach Wien.'),
      _satz('s2', 'verb_fahren', 'Ich bin letzte Woche nach Wien gefahren.'),
      _satz('s3', 'verb_abfahren', 'Der Bus fuhr jeden Morgen ab.'),
      _satz(
        's4',
        'verb_bringen',
        'Er hat es gebracht, dann hat er es wieder gebracht.',
      ),
    ])
      e['id'] as String: e,
  };

  UebungFrage frage(
    String u,
    Map<String, dynamic> e,
    int seed, {
    bool schreiben = false,
  }) => uebungFrage(u, e, byId, schreiben: schreiben, zufall: Random(seed))!;

  test('unregelm_formen: getippt, nie die Antwort in der Frage', () {
    expect(uebungenImmerSchreiben, contains(uebungUnregelmFormen));
    for (var s = 0; s < 20; s++) {
      final f = frage(uebungUnregelmFormen, fahren, s);
      expect(f.optionen, isEmpty);
      expect(['fährt', 'fuhr', 'ist gefahren'], contains(f.antwort));
      expect(f.frage.contains(f.antwort), isFalse, reason: f.frage);
    }
    // reflexiv (sich obligatorisch) ⇒ refl_stammformen übt das.
    expect(uebungPasst(uebungUnregelmFormen, befinden, byId), isFalse);
  });

  test('unregelm_infinitiv: Partizip ⇒ Infinitiv; nicht wenn gleich', () {
    final f = frage(uebungUnregelmInfinitiv, fahren, 1);
    expect(f.frage, startsWith('ist gefahren'));
    expect(f.antwort, 'fahren');
    // «hat bekommen» ⇒ «bekommen» stünde schon in der Frage.
    expect(uebungPasst(uebungUnregelmInfinitiv, bekommen, byId), isFalse);
  });

  test('unregelm_hilfsverb: hat / ist, immer Auswahl', () {
    final f = frage(uebungUnregelmHilfsverb, fahren, 1, schreiben: true);
    expect(f.antwort, 'ist');
    expect(f.optionen, unorderedEquals(['hat', 'ist']));
    expect(frage(uebungUnregelmHilfsverb, bringen, 1).antwort, 'hat');
  });

  test('unregelm_praesens: du / er, getippt, auch trennbar', () {
    final antworten = {
      for (var s = 0; s < 20; s++)
        frage(uebungUnregelmPraesens, abfahren, s).antwort,
    };
    expect(antworten, {'fährst ab', 'fährt ab'});
    expect(uebungPasst(uebungUnregelmPraesens, befinden, byId), isFalse);
  });

  test('unregelm_ablaut: nur starke Verben, vier Gruppen zur Auswahl', () {
    final f = frage(uebungUnregelmAblaut, fahren, 3, schreiben: true);
    expect(f.antwort, 'a-u-a');
    expect(f.optionen.length, 4);
    expect(f.optionen.toSet().length, 4);
    expect(f.optionen, contains('a-u-a'));
    // gemischt (bringen – brachte – gebracht) ⇒ keine Frage (Regel 3).
    expect(uebungPasst(uebungUnregelmAblaut, bringen, byId), isFalse);
  });

  test('unregelm_satz: Präteritum- oder Partizip-Lücke, nur eindeutig', () {
    final antworten = <String>{};
    for (var s = 0; s < 20; s++) {
      final f = frage(uebungUnregelmSatz, fahren, s);
      expect(f.frage, contains('___'));
      expect(f.hinweis, {'fa': 'ترجمه', 'en': 'translation'});
      antworten.add(f.antwort);
    }
    expect(antworten, {'fuhren', 'gefahren'});
    // trennbar: nur «fuhr», die Vorsilbe bleibt stehen.
    final t = frage(uebungUnregelmSatz, abfahren, 1);
    expect(t.frage, 'Der Bus ___ jeden Morgen ab.');
    expect(t.antwort, 'fuhr');
    // das Partizip steht zweimal im Satz ⇒ keine Lücke.
    expect(uebungPasst(uebungUnregelmSatz, bringen, byId), isFalse);
  });

  test('Index: unregelm nur auf der Karte mit Deck-Satz', () {
    final karte =
        jsonDecode(
              File('assets/vocab/verb/verb_fahren.json').readAsStringSync(),
            )
            as Map<String, dynamic>;
    final e = vokabUnregelmEintrag(karte);
    expect(e, isNotNull);
    expect(e!['du'], 'fährst');
    expect(e['hilfs'], 'ist');
    expect(e['praeteritum'], contains('fuhr'));
    final ohne = Map<String, dynamic>.from(karte)..remove('weitere_beispiele');
    expect(vokabUnregelmEintrag(ohne), isNull);
  });

  test('Wächter: alle 170 Deck-Karten haben Formen, Hilfsverb und Satz', () {
    final idx = <String, Map<String, dynamic>>{};
    for (final f in Directory(
      'assets/vocab_index',
    ).listSync().whereType<File>().where((f) => f.path.endsWith('.json'))) {
      final d = jsonDecode(f.readAsStringSync());
      if (d is Map && d['karten'] is List) {
        for (final k in d['karten'] as List) {
          final m = (k as Map).cast<String, dynamic>();
          idx[m['id'] as String] = m;
        }
      }
    }
    final deck =
        (jsonDecode(
                  File(
                    'assets/data/unregelm_verb_data.json',
                  ).readAsStringSync(),
                )
                as List)
            .cast<Map<String, dynamic>>();
    expect(deck.length, 170);
    var ablaut = 0;
    for (final z in deck) {
      final e = idx[z['karte']];
      expect(e, isNotNull, reason: z['karte']);
      expect(e!['unregelm'], isNotNull, reason: z['karte']);
      for (final u in [uebungUnregelmHilfsverb, uebungUnregelmSatz]) {
        expect(uebungPasst(u, e, idx), isTrue, reason: '$u ${z['karte']}');
      }
      // Hilfsverb kommt von der Karte (Duden); liegen/sitzen/stehen stehen
      // im Deck mit «sein» (süddeutsch/österreichisch), auf der Karte mit
      // «haben» — die Karte gilt.
      expect(
        ['hat', 'ist'],
        contains((e['unregelm'] as Map)['hilfs']),
        reason: z['karte'],
      );
      if (uebungPasst(uebungUnregelmAblaut, e, idx)) ablaut++;
    }
    expect(ablaut, greaterThan(120));
  });

  // Lukas 2026-12-09 (آموزش ویژه, Deck ⑥ (ه)): zwei Lektionen oben in der
  // Grammatik; Mini-Quiz = Lautgruppe der Deck-Karte (die Karte gilt).
  test('آموزش ویژه: zwei Lektionen, Mini-Quiz stimmt mit den Karten', () {
    final g =
        jsonDecode(
              File('assets/data/unregelm_verb_grammar.json').readAsStringSync(),
            )
            as Map<String, dynamic>;
    final l = (g['spezial_lektionen'] as List).cast<Map<String, dynamic>>();
    expect([for (final x in l) x['section_id']], [
      'spezial_ablaut',
      'spezial_perfekt_sein',
    ]);
    for (final x in l) {
      for (final f in ['title', 'explanation', 'important_note']) {
        expect(x['${f}_fa'], isNotEmpty, reason: '${x['section_id']} $f');
        expect(x['${f}_en'], isNotEmpty, reason: '${x['section_id']} $f');
      }
    }
    final pfad = <String, String>{
      for (final f in Directory('assets/vocab')
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.json')))
        f.uri.pathSegments.last.replaceAll('.json', ''): f.path,
    };
    final deck =
        (jsonDecode(
                  File('assets/data/unregelm_verb_data.json').readAsStringSync(),
                )
                as List)
            .cast<Map<String, dynamic>>();
    final gruppe = <String, String?>{};
    for (final z in deck) {
      final k =
          jsonDecode(File(pfad[z['karte']]!).readAsStringSync())
              as Map<String, dynamic>;
      final d = k['details'] as Map;
      gruppe['${k['wort']}'] = d['verbklasse'] == 'stark'
          ? d['ablaut'] as String?
          : null;
    }
    final quiz = (l.first['quiz'] as List).cast<Map<String, dynamic>>();
    expect(quiz.length, greaterThanOrEqualTo(8));
    for (final q in quiz) {
      expect(gruppe[q['de']], isNotNull, reason: q['de']);
      expect(q['antwort'], gruppe[q['de']], reason: q['de']);
      final o = (q['optionen'] as List).cast<String>();
      expect(o.toSet().length, 4, reason: q['de']);
      expect(o, contains(q['antwort']), reason: q['de']);
      for (final x in o) {
        expect(unregelmAblautGruppen, contains(x), reason: '${q['de']} $x');
      }
      expect(q['fa'], isNotEmpty);
      expect(q['en'], isNotEmpty);
    }
  });

  test('Etikett = Lautgruppe der Karte, nur starke Verben', () {
    Map<String, dynamic> e(String? klasse, String? ablaut) => {
      'unregelm': {
        'infinitiv': 'x',
        'du': 'x',
        'er': 'x',
        'praeteritum': ['x'],
        'partizip2': 'x',
        'hilfs': 'hat',
        'klasse': ?klasse,
        'ablaut': ?ablaut,
      },
    };
    expect(unregelmAblautEtikett(e('stark', 'o-a-o')), 'o-a-o');
    expect(unregelmAblautEtikett(e('gemischt', 'e-a-a')), isNull);
    expect(unregelmAblautEtikett(e('stark', null)), isNull);
    expect(unregelmAblautEtikett(e('stark', 'mixed')), isNull);
    expect(unregelmAblautEtikett(const {}), isNull);
  });
}
