// Deck ② Verben mit Präposition — Übungen von Lukas (2026-12-19, «۴م»),
// lib/features/leitner/data/vp_fragen.dart (+ vier aus nva_fragen.dart).
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vox/features/leitner/data/uebung_fragen.dart';
import 'package:vox/features/vokabular/data/vokab_index.dart';

Map<String, dynamic> _verb(String id, String ohne, String praep,
        {String fa = 'منتظر بودن',
        String en = 'to wait for',
        bool trennbar = false,
        Map<String, dynamic>? vp,
        String kasus = 'akkusativ'}) =>
    {
      'id': id,
      'wort': '$ohne $praep',
      'wortart': 'verb',
      'uebersetzung': {
        'fa': [fa],
        'en': [en]
      },
      'details': {'trennbar': trennbar},
      'praep_karte': {
        'praeposition': praep,
        'kasus': kasus,
        'ohne_praeposition': ohne,
      },
      'vp': ?vp,
    };

Map<String, dynamic> _satz(String satz, String zeit) =>
    {'satz': satz, 'zeit': zeit, 'fa': 'ترجمه', 'en': 'translation'};

Map<String, Map<String, dynamic>> _deck() {
  final karten = [
    _verb('warten', 'warten', 'auf', vp: {
      'saetze': [
        _satz('Wir [[warten]] {{auf}} den Bus.', 'praesens'),
        _satz('Sie hat lange {{auf}} ihn [[gewartet]].', 'perfekt'),
        _satz('Ich [[warte]] schon lange {{darauf}}.', 'praesens'),
      ],
    }),
    _verb('freuen_auf', 'sich freuen', 'auf',
        fa: 'ذوق داشتن', en: 'to look forward to',
        vp: {
          'saetze': [
            _satz('Ich [[freue]] mich {{auf}} den Urlaub.', 'praesens'),
          ],
          'unterschied': true,
        }),
    _verb('freuen_ueber', 'sich freuen', 'über',
        fa: 'خوشحال بودن', en: 'to be pleased about', vp: const {}),
    _verb('kuemmern', 'sich kümmern', 'um',
        fa: 'رسیدگی کردن', en: 'to take care of',
        vp: {
          'saetze': [
            _satz('Er [[kümmert]] sich {{um}} die Katze.', 'praesens'),
          ],
          'fest': true,
        }),
    _verb('aufpassen', 'aufpassen', 'auf',
        fa: 'مراقب بودن', en: 'to look after', trennbar: true,
        vp: {
          'saetze': [
            _satz('Sie [[passte]] {{auf}} den Hund [[auf]].', 'praeteritum'),
          ],
        }),
    // Ablenker (Verben mit anderer Präposition, andere Bedeutung)
    for (final (i, p) in ['für', 'mit', 'von', 'nach', 'zu'].indexed)
      _verb('x$i', 'verbx$i', p, fa: 'معنی$i', en: 'meaning$i', vp: const {}),
    for (final (i, p) in ['für', 'mit', 'von'].indexed)
      _verb('r$i', 'sich verbr$i', p, fa: 'معنیر$i', en: 'reflmeaning$i',
          vp: const {}),
    for (final (i, p) in ['für', 'mit', 'von'].indexed)
      _verb('t$i', 'verbt$i', p, fa: 'معنیت$i', en: 'sepmeaning$i',
          trennbar: true, vp: const {}),
  ];
  return {for (final k in karten) k['id'] as String: k};
}

void main() {
  test('nur Verb-Karten von Deck ② (Feld vp)', () {
    final byId = _deck();
    final ohne = Map<String, dynamic>.of(byId['warten']!)..remove('vp');
    for (final u in uebungenVp) {
      expect(uebungPasst(u, ohne, byId), isFalse, reason: u);
    }
  });

  test('vp_wahl_verb: Satz mit Lücke, Verben ohne «auf» als Ablenker', () {
    final byId = _deck();
    final f = uebungKarte(uebungVpWahlVerb, byId['warten']!, byId)!;
    expect(f.frage, 'Wir ___ auf den Bus.');
    expect(f.antwort, 'warten');
    expect(f.optionen, hasLength(4));
    expect(f.optionen, isNot(contains('freuen')), reason: 'auch «auf»');
    expect(f.optionen.where(f.richtig), hasLength(1));
    // sich-Verb ⇒ nur sich-Verben als Ablenker (ohne «sich»)
    final g = uebungKarte(uebungVpWahlVerb, byId['freuen_auf']!, byId)!;
    expect(g.frage, 'Ich ___ mich auf den Urlaub.');
    for (final o in g.optionen.where((o) => o != 'freuen')) {
      expect({'verbr0', 'verbr1', 'verbr2', 'kümmern'}, contains(o));
    }
  });

  test('vp_satz: Verbform + Präposition getippt, Zeit im Hinweis', () {
    final byId = _deck();
    final f = uebungKarte(uebungVpSatz, byId['warten']!, byId)!;
    expect(f.frage, 'Sie hat lange ___ (1) ihn ___ (2).');
    expect(f.felder, ['(1) Präposition', '(2) Verb']);
    expect(f.teilAntworten, ['auf', 'gewartet']);
    expect(f.hinweis!['en'], contains('Perfekt'));
    expect(f.hinweis!['en'], contains('w…'));
    expect(f.richtig('auf\ngewartet'), isTrue);
    expect(uebungenImmerSchreiben, contains(uebungVpSatz));
    // trennbar: zwei Verbteile
    final t = uebungKarte(uebungVpSatz, byId['aufpassen']!, byId)!;
    expect(t.teilAntworten, ['passte', 'auf', 'auf']);
    expect(t.felder.first, '(1) Verb 1');
  });

  test('vp_da: da-Wort im Satz, keine Adverb-Ablenker', () {
    final byId = _deck();
    final f = uebungKarte(uebungVpDa, byId['warten']!, byId)!;
    expect(f.frage, 'Ich warte schon lange ___.');
    expect(f.antwort, 'darauf');
    expect(f.optionen.where(f.richtig), hasLength(1));
    for (final o in ['danach', 'dabei', 'damit', 'dazu', 'darum']) {
      expect(f.optionen, isNot(contains(o)));
    }
    expect(vpDaWort('über'), 'darüber');
    expect(vpDaWort('mit'), 'damit');
  });

  test('vp_unterschied: nur mit Daten-Freigabe, Optionen = Präp. des Verbs',
      () {
    final byId = _deck();
    final f = uebungKarte(uebungVpUnterschied, byId['freuen_auf']!, byId)!;
    expect(f.optionen.toSet(), {'auf', 'über'});
    expect(f.antwort, 'auf');
    expect(f.frage, 'Ich freue mich ___ den Urlaub.');
    expect(uebungPasst(uebungVpUnterschied, byId['freuen_ueber'], byId),
        isFalse,
        reason: 'ohne «unterschied» in den Daten');
  });

  test('vp_fest: feste Präposition aus den Daten, mehrere aus dem Index', () {
    final byId = _deck();
    final f = uebungKarte(uebungVpFest, byId['kuemmern']!, byId)!;
    expect(f.antwort, vpFestJa);
    final g = uebungKarte(uebungVpFest, byId['freuen_auf']!, byId)!;
    expect(g.antwort, vpFestNein);
    // dieselbe Frage nur einmal je Verb
    expect(uebungPasst(uebungVpFest, byId['freuen_ueber'], byId), isFalse);
    // ohne Daten und ohne Schwester ⇒ keine Frage (nie raten)
    expect(uebungPasst(uebungVpFest, byId['warten'], byId), isFalse);
  });

  test('Deck ② bekommt die vier gemeinsamen Übungen (ohne Wortfamilie)', () {
    final byId = _deck();
    final e = byId['warten']!;
    expect(uebungPasst(uebungNvaSchreiben, e, byId), isTrue);
    expect(uebungPasst(uebungNvaUmgekehrt, e, byId), isTrue);
    expect(uebungPasst(uebungNvaFormen, e, byId), isFalse);
    expect(uebungPasst(uebungNvaWahlWort, e, byId), isFalse);
  });

  test('echte Karten: jede Übungsart, genau eine Antwort, feste Form', () {
    final byId = <String, Map<String, dynamic>>{};
    for (final f in Directory(vokabIndexOrdner)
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
    expect(byId, isNotEmpty, reason: 'Wortindex fehlt (tool/vokab_index.dart)');
    final deck = [for (final e in byId.values) if (e['vp'] is Map) e];
    expect(deck.length, greaterThanOrEqualTo(70));
    final zaehl = <String, int>{};
    final fehler = <String>[];
    for (final e in deck) {
      for (final u in uebungenNeu) {
        final f = uebungKarte(u, e, byId);
        if (f == null) continue;
        zaehl[u] = (zaehl[u] ?? 0) + 1;
        if (f.optionen.isNotEmpty) {
          if (f.optionen.toSet().length != f.optionen.length) {
            fehler.add('$u doppelte Option ${e['id']}');
          }
          if (f.optionen.where(f.richtig).length != 1) {
            fehler.add('$u nicht genau eine Antwort ${e['id']}');
          }
        }
        final g = uebungKarte(u, e, byId)!;
        if (g.frage != f.frage || g.optionen.join() != f.optionen.join()) {
          fehler.add('$u nicht fest ${e['id']}');
        }
        if (f.frage.contains('[[') || f.frage.contains('{{')) {
          fehler.add('$u Markierung im Satz ${e['id']}');
        }
      }
    }
    expect(fehler.take(20), isEmpty);
    // Jede Übungsart des Decks kommt vor (Lukas: «keine Art fehlt»).
    for (final u in [
      uebungVpWahlVerb,
      uebungVpSatz,
      uebungVpDa,
      uebungNvaSchreiben,
      uebungNvaBedeutung,
      uebungNvaUmgekehrt,
      uebungNvaWahlPraep,
      uebungKasus,
    ]) {
      expect(zaehl[u] ?? 0, greaterThan(60), reason: u);
    }
    expect(zaehl[uebungVpUnterschied] ?? 0, greaterThan(10));
    expect(zaehl[uebungVpFest] ?? 0, greaterThan(10));
  });

  test('Daten: jeder Satz mit Verbteil und Präposition des Decks', () {
    final d = jsonDecode(File(vokabVpDatei).readAsStringSync()) as Map;
    final saetze = d['saetze'] as Map;
    expect(saetze.length, greaterThanOrEqualTo(70));
    for (final MapEntry(:key, :value) in saetze.entries) {
      final normal = [
        for (final s in value as List)
          if (!RegExp(r'\{\{da').hasMatch(s['satz'] as String)) s,
      ];
      expect(normal.length, greaterThanOrEqualTo(2), reason: '$key');
      for (final s in value) {
        final t = s['satz'] as String;
        expect(RegExp(r'\{\{.+?\}\}').allMatches(t).length, 1, reason: t);
        expect(t.startsWith('[['), isFalse, reason: t);
      }
    }
  });
}
