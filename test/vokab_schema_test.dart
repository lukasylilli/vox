// Tests فاز V Stufe ۵: vokabParseBatch (Fences/Einzelobjekt/kaputt) und
// vokabPruefeKarte (fatal vs. normalisiert+Warnung) — die eine Quelle,
// die auch tool/vokabular_import.dart benutzt.
import 'package:flutter_test/flutter_test.dart';
import 'package:vox/features/vokabular/data/vokab_schema.dart';

Map<String, dynamic> gueltigesVerb() => {
      'schema': '3.0',
      'id': 'verb_lernen',
      'wort': 'lernen',
      'wortart': 'verb',
      'uebersetzung': {
        'fa': ['یاد گرفتن'],
        'en': ['to learn'],
      },
      'niveau': 'A1',
      'beispiele': [
        {'niveau': 'A1', 'satz': 'Ich lerne Deutsch.'},
        {'niveau': 'B1', 'satz': 'Er lernt jeden Tag.'},
      ],
      'details': {
        'trennbar': false,
        'regelmaessig': true,
        'hilfsverb': 'haben',
        'reflexiv': 'nein',
        'stammformen': {'infinitiv': 'lernen'},
        'modalverb': false,
        'konjugation': {
          'praesens': {},
          'praeteritum': {},
          'konjunktiv1': {},
          'konjunktiv2': {},
          'imperativ': {},
        },
      },
      'wortnetz': {
        'grundwort': 'lernen',
        'woerter': [
          for (final w in ['üben', 'lehren', 'kennen', 'wissen', 'merken'])
            {'wort': w, 'wortart': 'verb', 'id_ref': 'verb_${w == 'üben' ? 'ueben' : w}'},
        ],
      },
      'box': 1,
      'nextReviewDate': null,
    };

void main() {
  group('vokabParseBatch', () {
    test('Array, Einzelobjekt und Code-Fences', () {
      expect(vokabParseBatch('[{"a":1},{"b":2}]').length, 2);
      expect(vokabParseBatch('{"a":1}').length, 1); // Einzelobjekt → Liste
      expect(
          vokabParseBatch('```json\n[{"a":1}]\n```').single['a'], 1); // Fences
    });
    test('kaputtes JSON → FormatException', () {
      expect(() => vokabParseBatch('[{'), throwsFormatException);
    });
  });

  group('vokabPruefeKarte', () {
    test('gültige Karte → ok, keine Fehler', () {
      final p = vokabPruefeKarte(gueltigesVerb());
      expect(p.ok, isTrue);
      expect(p.fehler, isEmpty);
    });

    test('fatal: wortart/niveau/uebersetzung fehlerhaft → keine Karte', () {
      expect(vokabPruefeKarte(gueltigesVerb()..['wortart'] = 'quatsch').ok,
          isFalse);
      expect(
          vokabPruefeKarte(gueltigesVerb()..['niveau'] = 'Z9').ok, isFalse);
      expect(
          vokabPruefeKarte(gueltigesVerb()..['uebersetzung'] = {'fa': []}).ok,
          isFalse);
    });

    test('id-Typo wird korrigiert (Regel 5) + Warnung', () {
      final p = vokabPruefeKarte(gueltigesVerb()..['id'] = 'verb_Lernen!');
      expect(p.ok, isTrue);
      expect(p.karte!['id'], 'verb_lernen');
      expect(p.warnungen.join(), contains('korrigiert'));
    });

    test('gespeichertes Perfekt wird entfernt (Regel 7)', () {
      final roh = gueltigesVerb();
      (roh['details'] as Map)['konjugation']['perfekt'] = {'ich': 'habe gelernt'};
      final p = vokabPruefeKarte(roh);
      expect(
          ((p.karte!['details'] as Map)['konjugation'] as Map)
              .containsKey('perfekt'),
          isFalse);
      expect(p.warnungen.join(), contains('perfekt'));
    });

    test('box/nextReviewDate werden normalisiert', () {
      final p = vokabPruefeKarte(gueltigesVerb()
        ..['box'] = 4
        ..['nextReviewDate'] = '2026-01-01');
      expect(p.karte!['box'], 1);
      expect(p.karte!['nextReviewDate'], isNull);
    });

    test('Regel 9: Zielwort fehlt im Beispielsatz → Warnung', () {
      final roh = gueltigesVerb();
      (roh['beispiele'] as List)[0] = {'niveau': 'A1', 'satz': 'Das ist gut.'};
      final p = vokabPruefeKarte(roh);
      expect(p.warnungen.join(), contains('Lückentext'));
    });

    test('Regel 9: mehr als 2 Beispiele erlaubt (nur erweitern), weniger → Warnung',
        () {
      final mehr = gueltigesVerb();
      (mehr['beispiele'] as List)
          .add({'niveau': 'C1', 'satz': 'Wir lernen gemeinsam.'});
      expect(vokabPruefeKarte(mehr).warnungen, isEmpty);

      final weniger = gueltigesVerb();
      (weniger['beispiele'] as List).removeLast();
      expect(vokabPruefeKarte(weniger).warnungen.join(),
          contains('1 Beispiele statt 2'));
    });

    test('Regel 12: etymologie muss {fa, en} sein — String/kaputt → Warnung',
        () {
      // zweisprachig → ok
      final ok = vokabPruefeKarte(gueltigesVerb()
        ..['etymologie'] = {'fa': 'lern- (ریشه)', 'en': 'lern- (stem)'});
      expect(ok.warnungen.join(), isNot(contains('etymologie')));

      // altes Format (String mit FA-Glossen) → Warnung
      final legacy = vokabPruefeKarte(
          gueltigesVerb()..['etymologie'] = 'lern- (ریشه) + -en');
      expect(legacy.warnungen.join(), contains('etymologie einsprachig'));

      // kaputt (en fehlt) → Warnung; null → keine Warnung
      final kaputt = vokabPruefeKarte(
          gueltigesVerb()..['etymologie'] = {'fa': 'nur fa'});
      expect(kaputt.warnungen.join(), contains('etymologie ungültig'));
      final ohne = vokabPruefeKarte(gueltigesVerb()..['etymologie'] = null);
      expect(ohne.warnungen.join(), isNot(contains('etymologie')));
    });

    test('wortnetz: falsches id_ref korrigiert; null nur bei partikel ok', () {
      final roh = gueltigesVerb();
      ((roh['wortnetz'] as Map)['woerter'] as List)[0]['id_ref'] = 'FALSCH';
      final p = vokabPruefeKarte(roh);
      expect(((p.karte!['wortnetz'] as Map)['woerter'] as List)[0]['id_ref'],
          'verb_ueben');

      final ohneNetz = vokabPruefeKarte(gueltigesVerb()..['wortnetz'] = null);
      expect(ohneNetz.warnungen.join(), contains('wortnetz'));

      final partikel = gueltigesVerb()
        ..['wortart'] = 'partikel'
        ..['wortnetz'] = null
        ..['details'] = {'untertyp': 'modalpartikel', 'funktion': 'x', 'register': 'neutral'};
      expect(vokabPruefeKarte(partikel).warnungen.join(),
          isNot(contains('wortnetz')));
    });
  });

  // Regel 22 (Lukas 2026-12-06, Wortschatz Schritt 3): neue optionale Felder.
  group('Regel 22', () {
    test('gültige neue Verbfelder → keine Warnung', () {
      final k = gueltigesVerb();
      k['details'] = <String, dynamic>{...(k['details'] as Map)};
      (k['details'] as Map).addAll(<String, dynamic>{
        'praefix': {'praefix': 'ab', 'grundverb': 'fahren', 'wechselpraefix': false},
        'verbklasse': 'stark',
        'ablaut': 'a-u-a',
        'reflexivpronomen_kasus': null,
      });
      final p = vokabPruefeKarte(k);
      expect(p.ok, isTrue);
      expect(p.warnungen.where((w) => w.contains('praefix') ||
          w.contains('verbklasse') || w.contains('ablaut')), isEmpty);
    });
    test('falsche Verbfelder → Warnungen, Karte bleibt ok', () {
      final k = gueltigesVerb();
      k['details'] = <String, dynamic>{...(k['details'] as Map)};
      (k['details'] as Map).addAll(<String, dynamic>{
        'praefix': 'ab',
        'verbklasse': 'komisch',
        'ablaut': 'trinken',
        'reflexivpronomen_kasus': 'dativ', // reflexiv = nein
      });
      final p = vokabPruefeKarte(k);
      expect(p.ok, isTrue);
      final w = p.warnungen.join('\n');
      expect(w, contains('details.praefix'));
      expect(w, contains('verbklasse'));
      expect(w, contains('ablaut'));
      expect(w, contains('reflexiv = nein'));
    });
    test('reflexiv: nur nein | optional | obligatorisch', () {
      List<String> warnungen(String wert) {
        final k = gueltigesVerb();
        k['details'] = <String, dynamic>{
          ...(k['details'] as Map),
          'reflexiv': wert,
        };
        return vokabPruefeKarte(k)
            .warnungen
            .where((w) => w.contains('reflexiv «'))
            .toList();
      }

      for (final ok in vokabReflexivWerte) {
        expect(warnungen(ok), isEmpty);
      }
      expect(warnungen('echt'), hasLength(1));
    });
    test('kasus_rollen: Teil muss im Satz stehen', () {
      final k = gueltigesVerb();
      k['beispiele'] = <Map<String, dynamic>>[
        {
          'niveau': 'A1',
          'satz': 'Ich lerne Deutsch.',
          'kasus_rollen': <String, dynamic>{
            'akkusativ': ['Deutsch'],
            'dativ': ['dir'],
          },
        },
        {'niveau': 'B1', 'satz': 'Er lernt jeden Tag.'},
      ];
      final w = vokabPruefeKarte(k).warnungen.join('\n');
      expect(w, contains('kasus_rollen.dativ «dir»'));
      expect(w, isNot(contains('«Deutsch»')));
    });
    test('Konjunktion: Kategorie, zweiteilig, register', () {
      expect(vokabBedeutungskategorien, containsAll(['modal', 'konsekutiv', 'additiv']));
      expect(vokabRegister, ['formell', 'neutral', 'umgangssprachlich']);
      expect(vokabAblautMuster.hasMatch('ei-ie-ie'), isTrue);
      expect(vokabAblautMuster.hasMatch('i–a–u'), isFalse); // Gedankenstrich
    });
  });

  // Regel 23 (Lukas 2026-12-06): Ausdruck-Karten.
  group('Regel 23 Ausdruck', () {
    Map<String, dynamic> nvv() => {
          'schema': '3.0',
          'id': 'ausdruck_abschied_nehmen_von',
          'wort': 'Abschied nehmen von',
          'homograph': null,
          'wortart': 'ausdruck',
          'uebersetzung': {
            'fa': ['خداحافظی کردن از'],
            'en': ['to say goodbye to'],
          },
          'niveau': 'B1',
          'beispiele': <Map<String, dynamic>>[
            {'niveau': 'A2', 'satz': 'Wir nehmen Abschied von Oma.'},
            {'niveau': 'B1', 'satz': 'Er nahm Abschied von seinen Freunden.'},
          ],
          'details': <String, dynamic>{
            'typ': 'nomen_verb_verbindung',
            'bestandteile': [
              <String, dynamic>{'wort': 'der Abschied', 'wortart': 'nomen', 'id_ref': 'nomen_abschied'},
              <String, dynamic>{'wort': 'nehmen', 'wortart': 'verb', 'id_ref': 'falsch'},
            ],
            'praeposition': 'von + Dativ',
            'verb_synonym': 'sich verabschieden',
            'woertlich': null,
            'funktion': null,
            'struktur_danach': null,
            'register': 'neutral',
          },
          'wortnetz': null,
          'box': 1,
          'nextReviewDate': null,
        };
    test('gültig, wortnetz darf fehlen, bestandteil.id_ref wird korrigiert', () {
      final p = vokabPruefeKarte(nvv());
      expect(p.ok, isTrue);
      final w = p.warnungen.join('\n');
      expect(w, isNot(contains('wortnetz')));
      expect(w, isNot(contains('Lückentext')));
      expect(w, contains('bestandteil.id_ref "falsch" → "verb_nehmen"'));
    });
    test('id: nur a–z, 0–9, _', () {
      expect(vokabId('ausdruck', 'Ich bin der Meinung/Ansicht, dass …'),
          'ausdruck_ich_bin_der_meinung_ansicht_dass');
      expect(vokabId('ausdruck', 'Öl ins Feuer gießen'), 'ausdruck_oel_ins_feuer_giessen');
      // Zweiteilige Konjunktion (Regel 22, Deck ⑧ 2026-12-16): ohne «…».
      expect(vokabId('konjunktion', 'entweder … oder'),
          'konjunktion_entweder_oder');
      expect(vokabId('praeposition', 'um … willen'),
          'praeposition_um_willen');
      expect(vokabId('praeposition', 'nach', homograph: '2'),
          'praeposition_nach_2');
      expect(vokabId('konjunktion', 'nicht nur … sondern auch'),
          'konjunktion_nicht_nur_sondern_auch');
      expect(vokabId('konjunktion', 'als ob'), 'konjunktion_als_ob');
      expect(vokabId('nomen', 'der Kühlschrank'), 'nomen_kuehlschrank'); // unverändert
    });
    test('unbekannter typ ⇒ Warnung', () {
      final k = nvv();
      (k['details'] as Map)['typ'] = 'sprichwort';
      expect(vokabPruefeKarte(k).warnungen.join(), contains('typ «sprichwort»'));
    });
  });

  // Regel 24 (Lukas 2026-12-06): Deck-Sätze in «weitere_beispiele».
  group('Regel 24 weitere_beispiele', () {
    Map<String, dynamic> karte(Object? weitere) => {
          'schema': '3.0',
          'wort': 'abhängen',
          'wortart': 'verb',
          'uebersetzung': {'fa': ['بستگی داشتن'], 'en': ['to depend']},
          'niveau': 'A2',
          'beispiele': <Map<String, dynamic>>[
            {'niveau': 'A1', 'satz': 'Das hängt vom Wetter ab.'},
            {'niveau': 'B1', 'satz': 'Es hängt davon ab, ob ich Zeit habe.'},
          ],
          'details': <String, dynamic>{'trennbar': true},
          'weitere_beispiele': weitere,
        };

    test('gültig, Quelle bekannt ⇒ keine Warnung', () {
      final r = vokabPruefeKarte(karte([
        {
          'satz': 'Es hängt von dir ab, ob wir gehen.',
          'uebersetzung': {'fa': 'این بستگی به تو دارد.', 'en': 'It depends on you.'},
          'quelle': 'praepositionen',
        }
      ]));
      expect(r.ok, isTrue);
      expect(r.warnungen.where((w) => w.contains('weitere_beispiele')), isEmpty);
      expect(r.karte!['weitere_beispiele'], hasLength(1));
    });

    test('unbekannte Quelle ⇒ Warnung', () {
      final r = vokabPruefeKarte(karte([
        {'satz': 'Satz.', 'quelle': 'erfunden'}
      ]));
      expect(r.warnungen.any((w) => w.contains('quelle «erfunden»')), isTrue);
    });

    test('Eintrag ohne Satz / keine Liste ⇒ Fehler', () {
      expect(vokabPruefeKarte(karte([{'quelle': 'nvv'}])).fehler, isNotEmpty);
      expect(vokabPruefeKarte(karte('x')).fehler, isNotEmpty);
    });
  });

  // Regel 25/26 (Lukas 2026-12-06): Fragewörter bei fester Präposition und
  // Hinweise aus Auswendiglernen.
  group('Regel 25 Fragewörter, Regel 26 deck_hinweise', () {
    Map<String, dynamic> karte(
            {Map<String, dynamic>? muster, Object? hinweise}) =>
        {
          'schema': '3.0',
          'wort': 'warten',
          'wortart': 'verb',
          'uebersetzung': {'fa': ['منتظر بودن'], 'en': ['to wait']},
          'niveau': 'A1',
          'beispiele': <Map<String, dynamic>>[
            {'niveau': 'A1', 'satz': 'Ich warte auf den Bus.'},
            {'niveau': 'B1', 'satz': 'Wir warten darauf, dass er kommt.'},
          ],
          'details': <String, dynamic>{
            'trennbar': false,
            'rektion': [
              {'muster': 'warten auf + Akkusativ', ...?muster}
            ],
          },
          if (hinweise != null) 'deck_hinweise': hinweise,
        };

    test('gültige Fragewörter und Stilebene ⇒ keine Warnung', () {
      final r = vokabPruefeKarte(karte(muster: {
        'frage_sache': 'worauf',
        'frage_person': 'auf wen',
        'register': 'neutral',
      }));
      expect(r.ok, isTrue);
      expect(r.warnungen.where((w) => w.contains('frage_') || w.contains('register')),
          isEmpty);
    });

    test('frage_person null ist erlaubt', () {
      final r = vokabPruefeKarte(karte(muster: {'frage_sache': 'worauf', 'frage_person': null}));
      expect(r.warnungen.where((w) => w.contains('frage_')), isEmpty);
    });

    test('falsche Werte ⇒ Warnung', () {
      final r = vokabPruefeKarte(karte(muster: {
        'frage_sache': 'Worauf?',
        'frage_person': 'wen',
        'register': 'formal',
      }));
      expect(r.warnungen.any((w) => w.contains('frage_sache «Worauf?»')), isTrue);
      expect(r.warnungen.any((w) => w.contains('frage_person «wen»')), isTrue);
      expect(r.warnungen.any((w) => w.contains('register «formal»')), isTrue);
    });

    test('Hinweis gültig ⇒ bleibt auf der Karte', () {
      final r = vokabPruefeKarte(karte(hinweise: [
        {
          'text': {'fa': 'نکته', 'en': 'note'},
          'quelle': 'verb_praep',
          'muster': 'warten auf + Akkusativ',
        }
      ]));
      expect(r.ok, isTrue);
      expect(r.warnungen.where((w) => w.contains('deck_hinweise')), isEmpty);
      expect(r.karte!['deck_hinweise'], hasLength(1));
    });

    test('Hinweis ohne zweite Sprache / keine Liste ⇒ Fehler', () {
      expect(
          vokabPruefeKarte(karte(hinweise: [
            {'text': {'fa': 'نکته'}, 'quelle': 'verb_praep'}
          ])).fehler,
          isNotEmpty);
      expect(vokabPruefeKarte(karte(hinweise: 'x')).fehler, isNotEmpty);
    });

    test('unbekannte Quelle ⇒ Warnung', () {
      final r = vokabPruefeKarte(karte(hinweise: [
        {'text': {'fa': 'ن', 'en': 'n'}, 'quelle': 'erfunden', 'muster': null}
      ]));
      expect(r.warnungen.any((w) => w.contains('quelle «erfunden»')), isTrue);
    });
  });

  // Regel 27 (Lukas 2026-12-06): Mutterkarte.
  group('Regel 27 mutter', () {
    Map<String, dynamic> karte(Object? mutter) => {
          'schema': '3.0',
          'wort': 'froh',
          'wortart': 'adjektiv',
          'uebersetzung': {'fa': ['شاد'], 'en': ['glad']},
          'niveau': 'A2',
          'beispiele': <Map<String, dynamic>>[
            {'niveau': 'A1', 'satz': 'Ich bin froh.'},
            {'niveau': 'B1', 'satz': 'Wir sind froh, dass du da bist.'},
          ],
          'details': <String, dynamic>{},
          'mutter': mutter,
        };
    test('Grund-id ⇒ gültig', () {
      final r = vokabPruefeKarte(karte('verb_freuen'));
      expect(r.fehler.where((f) => f.contains('mutter')), isEmpty);
    });
    test('keine Grund-id ⇒ Fehler', () {
      for (final falsch in ['freuen', 'verb_freuen__alle', 'Verb_Freuen', 3]) {
        expect(vokabPruefeKarte(karte(falsch)).fehler.join(),
            contains('mutter'), reason: '$falsch');
      }
    });
  });

  test('zweiteilige Konjunktion: erster Teil im Beispiel genügt (Regel 22)',
      () {
    final k = <String, dynamic>{
      'schema': '3.0',
      'id': 'konjunktion_entweder_oder',
      'wort': 'entweder … oder',
      'wortart': 'konjunktion',
      'uebersetzung': {'fa': ['یا … یا'], 'en': ['either … or']},
      'niveau': 'A2',
      'beispiele': [
        {'niveau': 'A2', 'satz': 'Entweder du kommst, oder du bleibst.',
          'uebersetzung': {'fa': 'یا می‌آیی یا می‌مانی.', 'en': 'Either you come or you stay.'}},
        {'niveau': 'B1', 'satz': 'Wir fahren entweder mit dem Zug oder mit dem Bus.',
          'uebersetzung': {'fa': 'یا با قطار می‌رویم یا با اتوبوس.', 'en': 'We go either by train or by bus.'}},
      ],
      'details': {'untertyp': 'koordinierend', 'wortstellung': 'position_0_normal',
        'bedeutungskategorie': 'alternativ',
        'zweiteilig': {'teil1': 'entweder', 'teil2': 'oder'}},
    };
    final p = vokabPruefeKarte(k);
    expect(p.warnungen.where((w) => w.contains('Zielwort')), isEmpty);
  });

  group('Satzkarte Deck ⑧ Konnektoren (2026-12-17)', () {
    Map<String, dynamic> satz(String deck, {Map? rollen}) => {
          'schema': '3.0',
          'id': 'zusammenfassung_weil_konnektoren_1',
          'wort': 'weil',
          'wortart': 'zusammenfassung',
          'uebersetzung': {
            'fa': ['خانه می‌مانم، چون بیمارم.'],
            'en': ["I'm staying at home because I'm ill."],
          },
          'niveau': 'A2',
          'details': {
            'deck': deck,
            'karten': ['konjunktion_weil'],
            'satz': 'Ich bleibe zu Hause, weil ich krank bin.',
            'kasus_rollen': ?rollen,
          },
        };

    test('ohne kasus_rollen gültig', () {
      final p = vokabPruefeKarte(satz('konnektoren'));
      expect(p.fehler, isEmpty);
      expect(p.ok, isTrue);
    });

    test('andere Decks brauchen kasus_rollen weiterhin', () {
      final p = vokabPruefeKarte(satz('positionsverben'));
      expect(p.fehler.join(), contains('kasus_rollen'));
    });

    // Deck ⑦ Modalverben (2026-12-21, «۴ق»): viele Sätze ohne Objekt.
    test('Modalverben: ohne kasus_rollen gültig', () {
      final p = vokabPruefeKarte(satz('modalverben'));
      expect(p.fehler, isEmpty);
    });

    test('falsche kasus_rollen bleiben auch bei Konnektoren ein Fehler', () {
      final p = vokabPruefeKarte(satz('konnektoren', rollen: {
        'dativ': ['niemand'],
      }));
      expect(p.fehler.join(), contains('kasus_rollen'));
    });
  });
}
