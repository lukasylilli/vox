// Wortschatz ۴ک — Deck ⑧ Konnektoren (Lukas 2026-12-16): die sieben Übungen
// konn_stellung, _bausteine, _umformung, _zweiteilig, _kasus, _verwechsel,
// _gruppe fragen aus Index-Daten (`konnektor` + Satzkarten des Decks).
// Dazu (Lukas 2026-12-17) konn_umgekehrt, _schreiben, _luecke, _satzbau,
// _verbstelle, _artikel — jede Frage mit genau EINER richtigen Antwort.
// Wächter an den echten Daten (der Wortindex wird vor den Tests gebaut).
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:vox/features/leitner/data/konnektor_fragen.dart'
    show
        konnStellungAntworten,
        konnGruppenName,
        konnMusterAnzeige,
        konnUmformungen;
import 'package:vox/features/leitner/data/lektion_pruefung.dart'
    show lektionsFragen;
import 'package:vox/features/leitner/data/uebung_fragen.dart';
import 'package:vox/features/vokabular/data/vokab_index.dart'
    show vokabKonnektorZeilen;

Map<String, Map<String, dynamic>> _index() {
  final byId = <String, Map<String, dynamic>>{};
  for (final f in Directory(
    'assets/vocab_index',
  ).listSync().whereType<File>().where((f) => f.path.endsWith('.json'))) {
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

/// Verschiedene Fragen (nach Frage + Antwort).
List<UebungFrage> _verschieden(List<UebungFrage> l) {
  final da = <String>{};
  return [
    for (final q in l)
      if (da.add('${q.frage}|${q.antwort}')) q,
  ];
}

List<UebungFrage> _alle(
  String u,
  Map<String, dynamic> e,
  Map<String, Map<String, dynamic>> byId,
) => [
  for (var s = 0; s < 12; s++)
    ?uebungFrage(u, e, byId, schreiben: true, zufall: Random(s)),
];

void main() {
  final byId = _index();
  final deck =
      jsonDecode(File('assets/data/konnektoren_data.json').readAsStringSync())
          as List;
  final karten = {for (final z in deck) (z as Map)['karte'] as String};
  Map<String, dynamic> karte(String id) => byId[id]!;

  test(
    'vokabKonnektorZeilen: Zeile an ihrer Karte, Verwechselbare mit Art',
    () {
      final z = vokabKonnektorZeilen([
        {
          'id': 1,
          'connector': 'aber',
          'karte': 'konjunktion_aber',
          'connector_type': 'nullposition',
          'word_order_effect': 'no_change',
          'semantic_role': 'adversative',
          'meaning_fa': 'اما',
          'meaning_en': 'but',
          'confusable_with': [5, 99],
        },
        {
          'id': 5,
          'connector': 'sondern',
          'karte': 'konjunktion_sondern',
          'connector_type': 'nullposition',
          'word_order_effect': 'no_change',
          'semantic_role': 'adversative',
          'meaning_fa': 'بلکه',
          'meaning_en': 'rather',
          'confusable_with': [],
        },
        {'id': 7, 'connector': 'ohne Karte'},
      ]);
      expect(z.keys, {'konjunktion_aber', 'konjunktion_sondern'});
      final aber = z['konjunktion_aber']!.single;
      expect(aber['stellung'], 'no_change');
      expect(aber['verwechsel'], [
        {
          'wort': 'sondern',
          'typ': 'nullposition',
          'fa': 'بلکه',
          'en': 'rather',
        },
      ]);
    },
  );

  test('Wortindex vorhanden, jede Deck-Karte trägt ihre Zeilen', () {
    expect(byId, isNotEmpty);
    for (final k in karten) {
      expect(byId[k]?['konnektor'], isA<List>(), reason: k);
    }
  });

  test('jede Frage: Antwort unter den Optionen bzw. Bausteine ergeben sie', () {
    for (final u in uebungenKonnektoren) {
      for (final k in karten) {
        for (final q in _alle(u, karte(k), byId)) {
          if (q.optionen.isNotEmpty) {
            expect(q.optionen, contains(q.antwort), reason: '$u $k');
            expect(
              q.optionen.toSet().length,
              q.optionen.length,
              reason: '$u $k doppelte Option',
            );
          }
          if (q.bausteine.isNotEmpty && u == uebungKonnSatzbau) {
            // Jedes Wort ein Baustein, zusammen genau die Antwort.
            expect(
              [...q.bausteine]..sort(),
              q.antwort.split(' ')..sort(),
              reason: '$u $k',
            );
            expect(q.bausteine.join(' '), isNot(q.antwort), reason: '$u $k');
          } else if (q.bausteine.isNotEmpty) {
            expect(q.bausteine.length, 2, reason: '$u $k');
            expect(
              {q.bausteine.join(' '), q.bausteine.reversed.join(' ')},
              contains(q.antwort),
              reason: '$u $k',
            );
          }
          // Die Antwort steht nie schon in der Frage (Regel Lukas 2026-12-07).
          expect(q.richtig(q.antwort), isTrue, reason: '$u $k');
          if (u != uebungKonnStellung &&
              u != uebungKonnKasus &&
              u != uebungKonnGruppe &&
              u != uebungKonnUmgekehrt) {
            expect(q.frage, contains('___'), reason: '$u $k');
          }
        }
      }
    }
  });

  test('konn_stellung: Antwort = Wortstellung der Deck-Zeile', () {
    final q = _alle(uebungKonnStellung, karte('konjunktion_weil'), byId);
    expect(q, isNotEmpty);
    expect(q.first.antwort, konnStellungAntworten['verb_end']);
    expect(
      _alle(uebungKonnStellung, karte('adverb_deshalb'), byId).first.antwort,
      konnStellungAntworten['inversion'],
    );
    expect(
      _alle(uebungKonnStellung, karte('konjunktion_aber'), byId).first.antwort,
      konnStellungAntworten['no_change'],
    );
    // Präpositionen und zweiteilige: keine Frage.
    expect(
      uebungPasst(uebungKonnStellung, karte('praeposition_wegen'), byId),
      isFalse,
    );
    expect(
      uebungPasst(uebungKonnStellung, karte('konjunktion_entweder_oder'), byId),
      isFalse,
    );
  });

  test('konn_bausteine: Verb am Ende bzw. direkt nach dem Konnektor', () {
    for (final q in _alle(
      uebungKonnBausteine,
      karte('konjunktion_weil'),
      byId,
    )) {
      expect(q.antwort.split(' ').last, isNot(isEmpty));
      expect(q.frage, contains('___ ___'));
    }
    final d = _alle(uebungKonnBausteine, karte('adverb_deshalb'), byId);
    expect(d, isNotEmpty);
    expect(d.map((q) => q.antwort), contains('lerne ich heute'));
    // «Vorausgesetzt, du hast Zeit, …»: keine Inversion ⇒ keine falsche Frage.
    for (final q in _alle(
      uebungKonnBausteine,
      karte('konjunktion_vorausgesetzt'),
      byId,
    )) {
      expect(q.antwort, isNot(startsWith('du ')));
      expect(q.antwort, isNot(startsWith('die ')));
    }
    // zu-Infinitiv ohne konjugiertes Verb.
    expect(
      uebungPasst(uebungKonnBausteine, karte('konjunktion_um_zu'), byId),
      isFalse,
    );
  });

  test('konn_umformung: weil · deshalb · wegen', () {
    final q = _alle(uebungKonnUmformung, karte('konjunktion_weil'), byId);
    expect(q, isNotEmpty);
    for (final x in q) {
      expect(x.optionen.map((o) => o.toLowerCase()).toSet(), {
        'weil',
        'deshalb',
        'wegen',
      });
    }
  });

  test('konn_umformung: jeder Dreier = Nebensatz · Adverb · Präposition', () {
    // EINE Antwort nur, weil die drei Arten nie denselben Satzbau haben
    // (Prüfung Deck ⑧ 2026-12-18): jedes Wort muss im Deck genau in seiner
    // Art stehen.
    final arten = <String, Set<String>>{};
    for (final z in deck) {
      final m = (z as Map).cast<String, dynamic>();
      arten
          .putIfAbsent((m['connector'] as String).toLowerCase(), () => {})
          .add(m['connector_type'] as String);
    }
    for (final g in konnUmformungen) {
      expect(g.length, 3, reason: '$g');
      expect(arten[g[0]], contains('nebensatz'), reason: '$g');
      expect(arten[g[1]], contains('adverbial'), reason: '$g');
      expect(arten[g[2]], contains('praeposition'), reason: '$g');
    }
    final dank = _alle(uebungKonnUmformung, karte('praeposition_dank'), byId);
    expect(dank, isNotEmpty);
    for (final x in dank) {
      expect(x.optionen.map((o) => o.toLowerCase()).toSet(), {
        'da',
        'darum',
        'dank',
      });
    }
  });

  test(
    'konn_verbstelle: nach Satzende und mit zu-Infinitiv (Deck ⑧ 2026-12-18)',
    () {
      // «Ich war beim Arzt. Danach bin ich …» — Satzteil beginnt nach Punkt.
      final danach = _alle(uebungKonnVerbstelle, karte('adverb_danach'), byId);
      expect(
        danach.map((q) => q.antwort),
        contains('Danach bin ich in die Apotheke gegangen'),
      );
      // um … zu: «zu + Infinitiv» am Ende, nie vor einer Präpositionalgruppe.
      final um = _alle(uebungKonnVerbstelle, karte('konjunktion_um_zu'), byId);
      expect(um, isNotEmpty);
      for (final q in um) {
        expect(q.antwort, matches(RegExp(r'zu \p{L}+$', unicode: true)));
        expect(q.optionen.where((o) => o == q.antwort).length, 1);
      }
    },
  );

  test('konn_bausteine: Position 0 — Pronomen, dann «Verb + Rest»', () {
    final q = _alle(uebungKonnBausteine, karte('konjunktion_aber'), byId);
    expect(q, isNotEmpty);
    for (final x in q) {
      expect(x.antwort, 'ich habe keine Zeit');
      expect(x.bausteine.toSet(), {'ich', 'habe keine Zeit'});
    }
  });

  test('konn_zweiteilig: zweiter Teil getippt, nie doppelt richtig', () {
    expect(uebungenImmerSchreiben, contains(uebungKonnZweiteilig));
    final q = _alle(
      uebungKonnZweiteilig,
      karte('konjunktion_nicht_nur_sondern_auch'),
      byId,
    );
    expect(q, isNotEmpty);
    expect(q.first.antwort, 'sondern auch');
    // je … desto / umso: beides richtig ⇒ keine Frage.
    expect(
      uebungPasst(uebungKonnZweiteilig, karte('konjunktion_je_desto'), byId),
      isFalse,
    );
    // teils … teils: Antwort stünde im Satz.
    expect(
      uebungPasst(uebungKonnZweiteilig, karte('konjunktion_teils_teils'), byId),
      isFalse,
    );
  });

  test('konn_kasus: Karte und Deck einig, entlang/binnen ohne Frage', () {
    expect(
      _alle(uebungKonnKasus, karte('praeposition_wegen'), byId).first.antwort,
      'Genitiv',
    );
    expect(
      _alle(uebungKonnKasus, karte('praeposition_laut'), byId).first.antwort,
      'Dativ',
    );
    expect(
      uebungPasst(uebungKonnKasus, karte('praeposition_binnen'), byId),
      isFalse,
    );
    expect(
      uebungPasst(uebungKonnKasus, karte('praeposition_entlang'), byId),
      isFalse,
    );
  });

  test('konn_verwechsel: nie gleiche Übersetzung, nie gleiche Art', () {
    // weil/da beide «چون», zumal gleiche Art ⇒ nie Ablenker für weil; seit
    // 2026-12-18 (Lukas) Ablenker aus ANDEREN Arten gleicher Bedeutung
    // (denn · daher · angesichts): der Satzbau entscheidet.
    final weil = _alle(uebungKonnVerwechsel, karte('konjunktion_weil'), byId);
    expect(weil, isNotEmpty);
    for (final x in weil) {
      final o = x.optionen.map((w) => w.toLowerCase()).toSet();
      expect(o.intersection({'da', 'zumal', 'weshalb', 'damit'}), isEmpty);
      expect(o, contains('denn'));
    }
    final q = _alle(uebungKonnVerwechsel, karte('konjunktion_aber'), byId);
    expect(q, isNotEmpty);
    expect(q.every((x) => x.optionen.contains('sondern')), isTrue);
    // Ellipse («…, ___ nur knapp»): «allerdings nur knapp» wäre auch
    // richtig ⇒ keine Ablenker aus anderer Art.
    for (final x in _alle(
      uebungKonnVerwechsel,
      karte('konjunktion_wenngleich'),
      byId,
    )) {
      expect(x.frage, isNot(contains('nur knapp')));
    }
    // Mitten im Satz nie Adverb/«aber» als Ablenker («wir haben es ___
    // versucht» ⇐ insofern).
    for (final x in _alle(
      uebungKonnVerwechsel,
      karte('adverb_jedenfalls'),
      byId,
    )) {
      expect(x.frage, isNot(contains('wir haben es ___ versucht')));
    }
    // Relativpronomen: das / welches beide richtig ⇒ keine Frage.
    expect(
      uebungPasst(uebungKonnVerwechsel, karte('pronomen_der'), byId),
      isFalse,
    );
  });

  test('konn_gruppe: Fachwort der Deck-Gruppe, ohne Übersetzung', () {
    final q = _alle(uebungKonnGruppe, karte('konjunktion_weil'), byId);
    expect(q.first.antwort, 'kausal');
    expect(q.first.hinweis, isNull);
    expect(q.first.optionen.every(konnGruppenName.values.contains), isTrue);
    expect(
      _alle(
        uebungKonnGruppe,
        karte('konjunktion_entweder_oder'),
        byId,
      ).first.frage,
      'entweder … oder',
    );
  });

  // ── Lukas 2026-12-17 ───────────────────────────────────────────────────

  test(
    'Vergleich: Leerzeichen und «…» zählen nicht, weitere Schreibweisen',
    () {
      const q = UebungFrage(
        wortId: 'x',
        uebung: 'u',
        frage: '___ … ___',
        antwort: 'entweder … oder',
        auchRichtig: ['entweder oder'],
      );
      expect(q.richtig('entweder oder'), isTrue);
      expect(q.richtig(' entweder   …  oder '), isTrue);
      expect(q.richtig('entweder noch'), isFalse);
      expect(konnMusterAnzeige('w__l'), 'w _ _ l');
    },
  );

  test('konn_umgekehrt: Karte zum Aufdecken, nie in der Prüfung', () {
    final q = _verschieden(
      _alle(uebungKonnUmgekehrt, karte('konjunktion_weil'), byId),
    );
    expect(q, isNotEmpty);
    expect(q.first.aufdecken, isTrue);
    expect(q.first.schreiben, isFalse);
    expect(q.first.hinweis!['fa'], contains('چون'));
    expect(q.first.frage, startsWith('Nebensatz'));
    expect(q.first.antwort, 'weil');
    expect(uebungenAufdecken, contains(uebungKonnUmgekehrt));
    final pruefung = lektionsFragen(
      ['konjunktion_weil', 'adverb_deshalb'],
      byId,
      zufall: Random(1),
    );
    expect(pruefung.where((f) => f.aufdecken), isEmpty);
    // Zwei Schreibweisen derselben Karte: beide auf der Rückseite.
    expect(
      _verschieden(
        _alle(uebungKonnUmgekehrt, karte('adverb_andernfalls'), byId),
      ).map((f) => f.antwort),
      everyElement(contains(' / ')),
    );
  });

  test('konn_schreiben: Bedeutung + Art ⇒ tippen; Muster nur wo nötig', () {
    expect(uebungenImmerSchreiben, contains(uebungKonnSchreiben));
    final weil = _verschieden(
      _alle(uebungKonnSchreiben, karte('konjunktion_weil'), byId),
    );
    expect(weil.single.frage, '___');
    // weil / wenn: beide Nebensatz, «w» und vier Buchstaben ⇒ Muster.
    expect(weil.single.hinweis!['fa'], contains('Nebensatz'));
    expect(weil.single.hinweis!['fa'], contains('w _ _ _'));
    // denn: einzige Nullposition mit «چون» ⇒ kein Muster nötig.
    expect(
      _verschieden(
        _alle(uebungKonnSchreiben, karte('konjunktion_denn'), byId),
      ).single.hinweis!['fa'],
      isNot(contains('_')),
    );
    // daher / darum: gleiche Art, gleiche Bedeutung, d + 5 ⇒ letzter
    // Buchstabe dazu.
    expect(
      _verschieden(
        _alle(uebungKonnSchreiben, karte('adverb_daher_3'), byId),
      ).single.hinweis!['fa'],
      contains('d _ _ _ r'),
    );
    final eo = _verschieden(
      _alle(uebungKonnSchreiben, karte('konjunktion_entweder_oder'), byId),
    );
    expect(eo.single.frage, '___ … ___');
    expect(eo.single.richtig('entweder oder'), isTrue);
    final so = _verschieden(
      _alle(uebungKonnSchreiben, karte('konjunktion_sodass'), byId),
    );
    expect(so.single.richtig('sodass'), isTrue);
    expect(so.single.richtig('so dass'), isTrue);
    final jd = _verschieden(
      _alle(uebungKonnSchreiben, karte('konjunktion_je_desto'), byId),
    );
    for (final q in jd) {
      expect(q.richtig('je desto') && q.richtig('je umso'), isTrue);
    }
    expect(
      _verschieden(
        _alle(uebungKonnSchreiben, karte('konjunktion_es_sei_denn_dass'), byId),
      ).single.richtig('es sei denn dass'),
      isTrue,
    );
  });

  test('konn_schreiben/_luecke: das Muster lässt nur EINEN Konnektor zu', () {
    // Alle Schreibweisen des Decks je Art.
    final jeArt = <String, Set<String>>{};
    for (final z in deck) {
      final m = (z as Map).cast<String, dynamic>();
      final w = (m['part_a'] ?? m['connector']) as String;
      jeArt
          .putIfAbsent(m['connector_type'] as String, () => {})
          .add(w.toLowerCase());
    }
    String roh(String hinweis) => hinweis
        .split(' · ')
        .last
        .replaceAll('   ', '\u0000')
        .replaceAll(' ', '')
        .replaceAll('\u0000', ' ');
    bool passt(String muster, String wort) {
      if (muster.length != wort.length) return false;
      for (var i = 0; i < muster.length; i++) {
        // «_» steht nur für einen Buchstaben, nie für Leerzeichen/Komma.
        if (muster[i] == '_'
            ? !RegExp(r'\p{L}', unicode: true).hasMatch(wort[i])
            : muster[i].toLowerCase() != wort[i]) {
          return false;
        }
      }
      return true;
    }

    for (final k in karten) {
      final e = karte(k);
      for (final q in _verschieden(_alle(uebungKonnLuecke, e, byId))) {
        // Ohne Übersetzung: der Hinweis ist nur das Muster.
        if (q.hinweis == null) continue;
        final m = roh(q.hinweis!['fa']!);
        expect(
          passt(m, q.antwort.toLowerCase()),
          isTrue,
          reason: '$k ${q.frage}',
        );
        final typ = ((e['konnektor'] as List).first as Map)['typ'] as String;
        final deckTyp = typ;
        final andere = [
          for (final w in jeArt[deckTyp] ?? const <String>{})
            if (passt(m, w) && w != q.antwort.toLowerCase()) w,
        ];
        // Formen derselben Karte (den/dem …) entscheidet die Grammatik.
        if (e['wortart'] == 'pronomen') continue;
        expect(andere, isEmpty, reason: '$k ${q.frage} $m');
      }
    }
  });

  test('konn_luecke: Satz ohne Übersetzung, groß/klein egal', () {
    expect(uebungenImmerSchreiben, contains(uebungKonnLuecke));
    final q = _verschieden(
      _alle(uebungKonnLuecke, karte('konjunktion_weil'), byId),
    );
    expect(q.length, 2);
    for (final x in q) {
      expect(x.hinweis!['fa'], isNot(contains('چون')));
      expect(x.richtig('weil') && x.richtig('Weil'), isTrue);
    }
    // Zweiteilig: Lücke im ersten Teil, der zweite steht im Satz.
    final eo = _verschieden(
      _alle(uebungKonnLuecke, karte('konjunktion_entweder_oder'), byId),
    );
    expect(eo.map((f) => f.antwort.toLowerCase()).toSet(), {'entweder'});
  });

  test('konn_luecke für JEDE Deck-Karte (Prüfung Deck ⑧, 2026-12-18)', () {
    // Lukas: Frage, die wegen mehrerer Antworten fehlte ⇒ neue Form mit
    // EINER Antwort. Muster wächst um den unterscheidenden Buchstaben.
    for (final k in karten) {
      expect(_alle(uebungKonnLuecke, karte(k), byId), isNotEmpty, reason: k);
    }
    String muster(UebungFrage q) => q.hinweis!['fa']!;
    // daher / dafür / darum: erst «d _ _ _ r» reicht nicht ⇒ «d _ h _ r».
    final daher = _verschieden(
      _alle(uebungKonnLuecke, karte('adverb_daher_3'), byId),
    );
    expect(daher.map(muster).toSet(), {'d _ h _ r'});
    // Nie das ganze Wort im Muster: mindestens ein Buchstabe verdeckt.
    for (final k in karten) {
      for (final q in _alle(uebungKonnLuecke, karte(k), byId)) {
        if (q.hinweis == null) continue;
        expect(muster(q), contains('_'), reason: '$k ${q.frage}');
      }
    }
    // Getrennt im Satz (um … zu): nur der erste Teil ist Lücke.
    for (final q in _alle(uebungKonnLuecke, karte('konjunktion_um_zu'), byId)) {
      expect(q.antwort, 'um');
      expect(q.frage, contains(' zu '));
      expect(muster(q), 'u _'); // ohne / statt / außer … zu passen nicht
    }
    // Gleiche Teile (teils … teils): beide Stellen Lücke, ein Wort tippen.
    for (final q in _alle(
      uebungKonnLuecke,
      karte('konjunktion_teils_teils'),
      byId,
    )) {
      expect('___'.allMatches(q.frage).length, 2);
      expect(q.frage, isNot(contains('teils')));
      expect(q.richtig('teils'), isTrue);
    }
    // Freies Relativpronomen am Satzanfang: «Wer zu spät kommt, …».
    final wer = _alle(uebungKonnLuecke, karte('pronomen_wer'), byId);
    expect(wer.every((q) => q.frage.startsWith('___ ')), isTrue);
    expect(wer.every((q) => q.richtig('wer') && q.richtig('Wer')), isTrue);
  });

  test('konn_satzbau: nur Satzteile mit EINER richtigen Reihenfolge', () {
    final weil = _verschieden(
      _alle(uebungKonnSatzbau, karte('konjunktion_weil'), byId),
    );
    expect(weil.map((q) => q.antwort), contains('weil sie krank ist'));
    // Nullposition (aber ich habe keine Zeit = aber keine Zeit habe ich),
    // zweiteilige: keine Frage. jedoch / trotzdem seit 2026-12-18 (Lukas)
    // wie das Deck: Position 1, Verb an Position 2.
    expect(
      _alle(uebungKonnSatzbau, karte('adverb_jedoch'), byId).first.antwort,
      'jedoch haben wir kein Geld',
    );
    for (final k in [
      'konjunktion_aber',
      'konjunktion_denn',
      'konjunktion_entweder_oder',
      'konjunktion_doch',
    ]) {
      expect(
        uebungPasst(uebungKonnSatzbau, karte(k), byId),
        isFalse,
        reason: k,
      );
    }
    // «Außerhalb der Öffnungszeiten ist niemand im Büro» = «… im Büro
    // niemand» ⇒ nicht gemischt.
    for (final q in _verschieden(
      _alle(uebungKonnSatzbau, karte('praeposition_ausserhalb'), byId),
    )) {
      expect(q.antwort, isNot(contains('im Büro')));
    }
  });

  test('konn_verbstelle: genau eine richtige Stelle, nur klare Fehler', () {
    final q = _verschieden(
      _alle(uebungKonnVerbstelle, karte('konjunktion_weil'), byId),
    );
    expect(q, isNotEmpty);
    for (final x in q) {
      expect(x.optionen.where((o) => o == x.antwort).length, 1);
      expect(x.optionen.length, greaterThanOrEqualTo(2));
    }
    // Ausklammerung («Als wir ankamen in Wien») ist kein Ablenker.
    for (final x in _verschieden(
      _alle(uebungKonnVerbstelle, karte('konjunktion_als'), byId),
    )) {
      expect(x.optionen, isNot(contains('Als wir ankamen in Wien')));
    }
    // jedoch / doch: die zweite richtige Stellung ist nie eine falsche Wahl.
    for (final x in _alle(uebungKonnVerbstelle, karte('adverb_jedoch'), byId)) {
      expect(x.optionen, isNot(contains('jedoch wir haben kein Geld')));
    }
    for (final x in _alle(
      uebungKonnVerbstelle,
      karte('konjunktion_doch'),
      byId,
    )) {
      expect(x.optionen, isNot(contains('doch hatte ich seine Nummer nicht')));
    }
    expect(
      uebungPasst(uebungKonnVerbstelle, karte('praeposition_wegen'), byId),
      isFalse,
    );
  });

  test('konn_artikel: Präposition + Kasus ⇒ Artikel tippen', () {
    expect(uebungenImmerSchreiben, contains(uebungKonnArtikel));
    final q = _verschieden(
      _alle(uebungKonnArtikel, karte('praeposition_wegen'), byId),
    );
    expect(q.map((f) => f.antwort).toSet(), {'des', 'einer'});
    for (final f in q) {
      expect(f.hinweis!['fa'], contains('Genitiv'));
      expect(f.optionen, isEmpty);
    }
    expect(
      uebungPasst(uebungKonnArtikel, karte('konjunktion_weil'), byId),
      isFalse,
    );
    // Zwei Kasus (entlang) ⇒ keine Frage.
    expect(
      uebungPasst(uebungKonnArtikel, karte('praeposition_entlang'), byId),
      isFalse,
    );
  });
}
