// Wortschatz ۴ک — Deck ⑧ Konnektoren (Lukas 2026-12-16): die sieben Übungen
// konn_stellung, _bausteine, _umformung, _zweiteilig, _kasus, _verwechsel,
// _gruppe fragen aus Index-Daten (`konnektor` + Satzkarten des Decks).
// Wächter an den echten Daten (der Wortindex wird vor den Tests gebaut).
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:vox/features/leitner/data/konnektor_fragen.dart'
    show konnStellungAntworten, konnGruppenName;
import 'package:vox/features/leitner/data/uebung_fragen.dart';
import 'package:vox/features/vokabular/data/vokab_index.dart'
    show vokabKonnektorZeilen;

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
  for (var s = 0; s < 12; s++)
    ?uebungFrage(u, e, byId, schreiben: true, zufall: Random(s)),
];

void main() {
  final byId = _index();
  final deck = jsonDecode(
    File('assets/data/konnektoren_data.json').readAsStringSync(),
  ) as List;
  final karten = {for (final z in deck) (z as Map)['karte'] as String};
  Map<String, dynamic> karte(String id) => byId[id]!;

  test('vokabKonnektorZeilen: Zeile an ihrer Karte, Verwechselbare mit Art', () {
    final z = vokabKonnektorZeilen([
      {
        'id': 1, 'connector': 'aber', 'karte': 'konjunktion_aber',
        'connector_type': 'nullposition', 'word_order_effect': 'no_change',
        'semantic_role': 'adversative', 'meaning_fa': 'اما',
        'meaning_en': 'but', 'confusable_with': [5, 99],
      },
      {
        'id': 5, 'connector': 'sondern', 'karte': 'konjunktion_sondern',
        'connector_type': 'nullposition', 'word_order_effect': 'no_change',
        'semantic_role': 'adversative', 'meaning_fa': 'بلکه',
        'meaning_en': 'rather', 'confusable_with': [],
      },
      {'id': 7, 'connector': 'ohne Karte'},
    ]);
    expect(z.keys, {'konjunktion_aber', 'konjunktion_sondern'});
    final aber = z['konjunktion_aber']!.single;
    expect(aber['stellung'], 'no_change');
    expect(aber['verwechsel'], [
      {'wort': 'sondern', 'typ': 'nullposition', 'fa': 'بلکه', 'en': 'rather'},
    ]);
  });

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
            expect(q.optionen.toSet().length, q.optionen.length,
                reason: '$u $k doppelte Option');
          }
          if (q.bausteine.isNotEmpty) {
            expect(q.bausteine.length, 2, reason: '$u $k');
            expect({
              q.bausteine.join(' '),
              q.bausteine.reversed.join(' '),
            }, contains(q.antwort), reason: '$u $k');
          }
          // Die Antwort steht nie schon in der Frage (Regel Lukas 2026-12-07).
          if (u != uebungKonnStellung &&
              u != uebungKonnKasus &&
              u != uebungKonnGruppe) {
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
    expect(_alle(uebungKonnStellung, karte('adverb_deshalb'), byId).first.antwort,
        konnStellungAntworten['inversion']);
    expect(_alle(uebungKonnStellung, karte('konjunktion_aber'), byId).first.antwort,
        konnStellungAntworten['no_change']);
    // Präpositionen und zweiteilige: keine Frage.
    expect(uebungPasst(uebungKonnStellung, karte('praeposition_wegen'), byId),
        isFalse);
    expect(uebungPasst(uebungKonnStellung,
        karte('konjunktion_entweder_oder'), byId), isFalse);
  });

  test('konn_bausteine: Verb am Ende bzw. direkt nach dem Konnektor', () {
    for (final q in _alle(uebungKonnBausteine, karte('konjunktion_weil'), byId)) {
      expect(q.antwort.split(' ').last, isNot(isEmpty));
      expect(q.frage, contains('___ ___'));
    }
    final d = _alle(uebungKonnBausteine, karte('adverb_deshalb'), byId);
    expect(d, isNotEmpty);
    expect(d.map((q) => q.antwort), contains('lerne ich heute'));
    // «Vorausgesetzt, du hast Zeit, …»: keine Inversion ⇒ keine falsche Frage.
    for (final q in _alle(uebungKonnBausteine,
        karte('konjunktion_vorausgesetzt'), byId)) {
      expect(q.antwort, isNot(startsWith('du ')));
      expect(q.antwort, isNot(startsWith('die ')));
    }
    // zu-Infinitiv ohne konjugiertes Verb.
    expect(uebungPasst(uebungKonnBausteine, karte('konjunktion_um_zu'), byId),
        isFalse);
  });

  test('konn_umformung: weil · deshalb · wegen', () {
    final q = _alle(uebungKonnUmformung, karte('konjunktion_weil'), byId);
    expect(q, isNotEmpty);
    for (final x in q) {
      expect(x.optionen.map((o) => o.toLowerCase()).toSet(),
          {'weil', 'deshalb', 'wegen'});
    }
  });

  test('konn_zweiteilig: zweiter Teil getippt, nie doppelt richtig', () {
    expect(uebungenImmerSchreiben, contains(uebungKonnZweiteilig));
    final q = _alle(uebungKonnZweiteilig,
        karte('konjunktion_nicht_nur_sondern_auch'), byId);
    expect(q, isNotEmpty);
    expect(q.first.antwort, 'sondern auch');
    // je … desto / umso: beides richtig ⇒ keine Frage.
    expect(uebungPasst(uebungKonnZweiteilig, karte('konjunktion_je_desto'),
        byId), isFalse);
    // teils … teils: Antwort stünde im Satz.
    expect(uebungPasst(uebungKonnZweiteilig, karte('konjunktion_teils_teils'),
        byId), isFalse);
  });

  test('konn_kasus: Karte und Deck einig, entlang/binnen ohne Frage', () {
    expect(_alle(uebungKonnKasus, karte('praeposition_wegen'), byId).first
        .antwort, 'Genitiv');
    expect(_alle(uebungKonnKasus, karte('praeposition_laut'), byId).first
        .antwort, 'Dativ');
    expect(uebungPasst(uebungKonnKasus, karte('praeposition_binnen'), byId),
        isFalse);
    expect(uebungPasst(uebungKonnKasus, karte('praeposition_entlang'), byId),
        isFalse);
  });

  test('konn_verwechsel: nie gleiche Übersetzung, nie gleiche Art', () {
    // weil/da beide «چون»; zumal gleiche Art ⇒ für weil keine Ablenker.
    expect(uebungPasst(uebungKonnVerwechsel, karte('konjunktion_weil'), byId),
        isFalse);
    final q = _alle(uebungKonnVerwechsel, karte('konjunktion_aber'), byId);
    expect(q, isNotEmpty);
    expect(q.first.optionen.toSet(), {'aber', 'sondern'});
    // Relativpronomen: das / welches beide richtig ⇒ keine Frage.
    expect(uebungPasst(uebungKonnVerwechsel, karte('pronomen_der'), byId),
        isFalse);
  });

  test('konn_gruppe: Fachwort der Deck-Gruppe, ohne Übersetzung', () {
    final q = _alle(uebungKonnGruppe, karte('konjunktion_weil'), byId);
    expect(q.first.antwort, 'kausal');
    expect(q.first.hinweis, isNull);
    expect(q.first.optionen.every(konnGruppenName.values.contains), isTrue);
    expect(_alle(uebungKonnGruppe, karte('konjunktion_entweder_oder'), byId)
        .first.frage, 'entweder … oder');
  });
}
