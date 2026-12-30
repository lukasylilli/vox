// Deck ③ Dativ und Akkusativ Verben — Übungen von Lukas (2026-12-19/20,
// «۴ن»), lib/features/leitner/data/da_fragen.dart.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vox/features/leitner/data/da_fragen.dart';
import 'package:vox/features/leitner/data/uebung_fragen.dart';
import 'package:vox/features/vokabular/data/vokab_index.dart';

Map<String, dynamic> _verb(
  String id,
  String wort,
  String typ, {
  required String fa,
  required String en,
  List<String>? saetze,
}) => {
  'id': id,
  'wort': wort,
  'wortart': 'verb',
  'uebersetzung': {
    'fa': [fa],
    'en': [en],
  },
  'kasus_karte': {'typ': typ},
  if (saetze != null)
    'da': {
      'saetze': [
        for (final (i, s) in saetze.indexed)
          {
            'satz': s,
            'zeit': i == 1 ? 'perfekt' : 'praesens',
            'fa': 'ترجمه $id $i',
            'en': 'translation $id $i',
          },
      ],
    },
};

Map<String, Map<String, dynamic>> _deck() {
  final karten = [
    _verb(
      'geben',
      'geben',
      'dativ_akkusativ',
      fa: 'دادن',
      en: 'to give',
      saetze: [
        '<N:m|Der freundliche Kellner> [[gibt]] <D:n|dem kleinen Kind> '
            '<A:m|einen bunten Ballon>.',
        '<N|Er> [[hat]] <D|mir> <A:f|seine alte Nummer> [[gegeben]].',
      ],
    ),
    _verb(
      'helfen',
      'helfen',
      'dativ',
      fa: 'کمک',
      en: 'to help',
      saetze: ['<N:m|Der junge Mann> [[hilft]] <D:f|der alten Nachbarin>.'],
    ),
    _verb(
      'zeigen',
      'zeigen',
      'dativ_akkusativ',
      fa: 'نشان',
      en: 'to show',
      saetze: [
        '<N|Ich> [[zeige]] <D:p|meinen Freunden> <A:f|die schöne Stadt>.',
      ],
    ),
    _verb(
      'kaufen',
      'kaufen',
      'dativ_akkusativ',
      fa: 'خریدن',
      en: 'to buy',
      saetze: ['<N|Wir> [[kaufen]] <D|dir> <A:n|ein neues Rad>.'],
    ),
    _verb(
      'schicken',
      'schicken',
      'dativ_akkusativ',
      fa: 'فرستادن',
      en: 'to send',
      saetze: ['<N|Du> [[schickst]] <D|uns> <A:m|einen Brief>.'],
    ),
    _verb(
      'senden',
      'senden',
      'dativ_akkusativ',
      fa: 'ارسال',
      en: 'to send (sb sth)',
      saetze: ['<N|Sie> [[senden]] <D|ihm> <A:f|eine Karte>.'],
    ),
    _verb(
      'danken',
      'danken',
      'dativ',
      fa: 'تشکر',
      en: 'to thank',
      saetze: ['<N|Wir> [[danken]] <D:p|allen Gästen>.'],
    ),
  ];
  return {for (final k in karten) k['id'] as String: k};
}

void main() {
  group('Grammatik', () {
    test('Begleiter erkennen und beugen', () {
      final mein = daBegleiter('meiner')!;
      expect(mein.lemma, 'mein');
      expect(daBegleiterForm(mein, 'D', 'f'), 'meiner');
      expect(daBegleiterForm(mein, 'N', 'm'), 'mein');
      final euer = daBegleiter('eurem')!;
      expect(euer.lemma, 'euer');
      expect(daBegleiterForm(euer, 'N', 'n'), 'euer');
      expect(daBegleiterForm(euer, 'A', 'm'), 'euren');
      expect(daBegleiter('Diese')!.lemma, 'dieser');
      expect(daBegleiterForm(daBegleiter('allen')!, 'N', 'p'), 'alle');
      expect(daBegleiter('Kellner'), isNull);
      expect(daBegleiterStamm(daBegleiter('dem')!), 'd…');
      expect(daBegleiterStamm(daBegleiter('jeden')!), 'jed…');
    });

    test('Adjektivendungen: schwach, gemischt, stark', () {
      final der = daBegleiter('der')!, ein = daBegleiter('ein')!;
      expect(daAdjektivEndung(der, 'N', 'm'), 'e');
      expect(daAdjektivEndung(ein, 'N', 'm'), 'er');
      expect(daAdjektivEndung(ein, 'A', 'n'), 'es');
      expect(daAdjektivEndung(ein, 'D', 'f'), 'en');
      expect(daAdjektivEndung(null, 'A', 'm'), 'en');
      expect(daAdjektivEndung(null, 'D', 'p'), 'en');
      expect(daAdjektivEndung(daBegleiter('meine')!, 'N', 'p'), 'en');
    });

    test('Satzteil in anderem Kasus (Nomen bleibt)', () {
      final t = daTeile('<D:m|dem alten Gast>').single;
      expect(t.inKasus('N'), 'der alte Gast');
      expect(t.inKasus('A'), 'den alten Gast');
      final u = daTeile('<A:n|ein neues Rad>').single;
      expect(u.inKasus('D'), 'einem neuen Rad');
      expect(u.adjektivBasis(1), 'neu');
    });
  });

  group('Fragen', () {
    test('nur Karten mit Feld da', () {
      final byId = _deck();
      final ohne = Map<String, dynamic>.of(byId['geben']!)..remove('da');
      for (final u in uebungenDa) {
        expect(uebungPasst(u, ohne, byId), isFalse, reason: u);
      }
    });

    test('da_begleiter: Grundform im Feld, Form als Antwort', () {
      final byId = _deck();
      final f = uebungKarte(uebungDaBegleiter, byId['zeigen']!, byId)!;
      expect(f.teilAntworten, ['meinen', 'die']);
      expect(f.felder, ['(1) mein…', '(2) d…']);
      expect(f.frage, 'Ich zeige ___ (1) Freunden ___ (2) schöne Stadt.');
      expect(f.richtig('meinen\ndie'), isTrue);
    });

    test('da_adjektiv und da_pronomen', () {
      final byId = _deck();
      final a = uebungKarte(uebungDaAdjektiv, byId['helfen']!, byId)!;
      expect(a.teilAntworten, ['junge', 'alten']);
      expect(a.felder, ['(1) jung', '(2) alt']);
      final p = uebungKarte(uebungDaPronomen, byId['helfen']!, byId)!;
      expect(p.teilAntworten, ['er', 'ihr']);
    });

    test('da_wahl_form: Satzteil als eine Lücke, eine richtige Form', () {
      final byId = _deck();
      final f = uebungKarte(uebungDaWahlForm, byId['helfen']!, byId)!;
      expect(f.frage.contains('___'), isTrue);
      expect(f.optionen.where(f.richtig).length, 1);
      expect(f.optionen.toSet().length, f.optionen.length);
      expect(f.frage.contains(f.antwort), isFalse);
    });

    test('da_wahl_verb: keine Verben mit ähnlicher Bedeutung', () {
      final byId = _deck();
      final f = uebungKarte(uebungDaWahlVerb, byId['schicken']!, byId)!;
      expect(f.antwort, 'schicken');
      expect(f.optionen, isNot(contains('senden')));
      expect(f.frage, 'Du ___ uns einen Brief.');
    });

    test('da_bedeutung und da_rolle: genau eine Antwort', () {
      final byId = _deck();
      final b = uebungKarte(uebungDaBedeutung, byId['geben']!, byId)!;
      expect(b.optionen.where(b.richtig).length, 1);
      expect(b.optionenText[b.antwort]!['en'], startsWith('translation geben'));
      final r = uebungKarte(uebungDaRolle, byId['geben']!, byId)!;
      expect(r.optionen.where(r.richtig).length, 1);
      expect(r.frage.contains('«'), isTrue);
      expect(r.frage.contains(r.antwort), isFalse);
    });

    test('da_satz: Begleiter, Adjektive und Verb in einem', () {
      final byId = _deck();
      final f = uebungKarte(uebungDaSatz, byId['zeigen']!, byId)!;
      expect(f.teilAntworten, ['zeige', 'meinen', 'die', 'schöne']);
    });
  });

  group('Doppelakkusativ (Lukas 2026-12-30)', () {
    final byId = {
      ..._deck(),
      'nennen': {
        ..._verb(
          'nennen',
          'nennen',
          'doppelakkusativ',
          fa: 'نامیدن',
          en: 'to call',
          saetze: ['<N:f|Die Frau> [[nennt]] <A|ihn> <A:m!|einen Lügner>.'],
        ),
        'kasus_karte': {
          'typ': 'doppelakkusativ',
          'fragen': ['wen', 'wie'],
        },
      },
    };
    test('da_akk_frage: Wen? für die Person, Wie? für den Namen', () {
      final f = uebungKarte(uebungDaAkkFrage, byId['nennen']!, byId)!;
      expect(
        f.antwort,
        f.frage.contains('«ihn»') ? 'Wen?' : 'Wie?',
        reason: f.frage,
      );
      expect(f.optionen, ['Wen?', 'Wem?', 'Was?', 'Wie?']);
      expect(uebungPasst(uebungDaAkkFrage, byId['geben']!, byId), isFalse);
    });
    test('kein Pronomen für den Namen, aber Endung und Rolle', () {
      final p = uebungKarte(uebungDaPronomen, byId['nennen']!, byId)!;
      expect(p.teilAntworten, ['sie']);
      final b = uebungKarte(uebungDaBegleiter, byId['nennen']!, byId)!;
      expect(b.teilAntworten, ['Die', 'einen']);
      expect(uebungPasst(uebungDaRolle, byId['nennen']!, byId), isTrue);
    });
  });

  test('Daten: Endungen stimmen mit der Grammatik, Rollen passen zum Verb', () {
    final d = jsonDecode(File(vokabDaDatei).readAsStringSync()) as Map;
    final deck =
        jsonDecode(
              File('assets/data/dativ_akkusativ_data.json').readAsStringSync(),
            )
            as List;
    final typ = {for (final z in deck) z['karte'] as String: z['case_type']};
    final saetze = d['saetze'] as Map;
    expect(
      saetze.keys.toSet(),
      typ.keys.toSet(),
      reason: 'jede Karte von Deck ③ hat Übungssätze',
    );
    final fehler = <String>[];
    for (final MapEntry(:key, :value) in saetze.entries) {
      final liste = value as List;
      if (liste.length < 3) fehler.add('$key: weniger als 3 Sätze');
      for (final s in liste) {
        final satz = s['satz'] as String;
        final teile = daTeile(satz);
        final rollen = {
          for (final t in teile)
            if (t.art == 2) t.rolle,
        };
        if (!teile.any((t) => t.art == 1)) fehler.add('kein Verb: $satz');
        if (!rollen.contains('N')) fehler.add('kein Nominativ: $satz');
        final ct = typ[key];
        if (!const {
              'akkusativ_only_confusable',
              'doppelakkusativ',
            }.contains(ct) &&
            !rollen.contains('D')) {
          fehler.add('kein Dativ: $satz');
        }
        if (ct != 'dativ_only' && !rollen.contains('A')) {
          fehler.add('kein Akkusativ: $satz');
        }
        if (ct == 'doppelakkusativ' &&
            teile.where((t) => t.rolle == 'A').length != 2) {
          fehler.add('nicht zwei Akkusative: $satz');
        }
        for (final t in teile) {
          if (t.art != 2 || t.genus == null) continue;
          final w = t.woerter;
          if (w.last[0] != w.last[0].toUpperCase()) {
            fehler.add('Nomen klein: ${t.text}');
          }
          final b = t.begleiter;
          if (b != null) {
            if (w.first.toLowerCase() !=
                daBegleiterForm(b, t.rolle!, t.genus!)) {
              fehler.add('Begleiter falsch: ${t.text} ($satz)');
            }
            if (b.lemma == 'ein' && t.genus == 'p') {
              fehler.add('ein + Plural: ${t.text}');
            }
            if (b.lemma == 'ihr' && satz.startsWith('<${t.rolle}')) {
              fehler.add('ihr/Ihr am Satzanfang: $satz');
            }
          } else if (w.length > 1 && w.first[0] != w.first[0].toLowerCase()) {
            fehler.add('Satzteil ohne Begleiter, großes erstes Wort: $satz');
          }
          for (final i in t.adjektive) {
            final e = daAdjektivEndung(b, t.rolle!, t.genus!);
            if (!w[i].endsWith(e)) {
              fehler.add('Adjektiv falsch: ${t.text} (-$e) ($satz)');
            }
          }
        }
      }
    }
    expect(fehler, isEmpty);
  });

  test('echte Karten: jede Übungsart, genau eine Antwort, feste Form', () {
    final byId = <String, Map<String, dynamic>>{};
    for (final f in Directory(
      vokabIndexOrdner,
    ).listSync().whereType<File>().where((f) => f.path.endsWith('.json'))) {
      final d = jsonDecode(f.readAsStringSync());
      if (d is Map && d['karten'] is List) {
        for (final k in d['karten'] as List) {
          final m = (k as Map).cast<String, dynamic>();
          byId[m['id'] as String] = m;
        }
      }
    }
    expect(byId, isNotEmpty, reason: 'Wortindex fehlt (tool/vokab_index.dart)');
    final deck = [
      for (final e in byId.values)
        if (istDaKarte(e)) e,
    ];
    expect(deck.length, 132);
    final zaehl = <String, int>{};
    final fehler = <String>[];
    for (final e in deck) {
      for (final u in uebungenDa) {
        final f = uebungKarte(u, e, byId);
        // «Wen? Was? Wie?» gibt es nur beim Doppelakkusativ.
        if (u == uebungDaAkkFrage &&
            (e['kasus_karte'] as Map)['typ'] != 'doppelakkusativ') {
          if (f != null) fehler.add('$u ohne Doppelakkusativ ${e['id']}');
          continue;
        }
        if (f == null) {
          fehler.add('$u fehlt ${e['id']}');
          continue;
        }
        zaehl[u] = (zaehl[u] ?? 0) + 1;
        if (f.optionen.isNotEmpty) {
          if (f.optionen.toSet().length != f.optionen.length) {
            fehler.add('$u doppelte Option ${e['id']}');
          }
          if (f.optionen.where(f.richtig).length != 1) {
            fehler.add('$u nicht genau eine Antwort ${e['id']}');
          }
        }
        if (f.teilAntworten.isNotEmpty &&
            !f.richtig(f.teilAntworten.join('\n'))) {
          fehler.add('$u Antwort nicht richtig ${e['id']}');
        }
        final g = uebungKarte(u, e, byId)!;
        if (g.frage != f.frage || g.optionen.join() != f.optionen.join()) {
          fehler.add('$u nicht fest ${e['id']}');
        }
        if (RegExp(r'\[\[|<[NDA]|\u0000').hasMatch(f.frage)) {
          fehler.add('$u Markierung im Satz ${e['id']}');
        }
      }
    }
    expect(fehler.take(20), isEmpty);
    // Lukas: für jedes Wort ALLE Übungsarten des Decks.
    for (final u in uebungenDa) {
      expect(zaehl[u], u == uebungDaAkkFrage ? 6 : 132, reason: u);
    }
  });
}
