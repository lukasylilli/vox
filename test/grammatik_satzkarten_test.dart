// FILE: test/grammatik_satzkarten_test.dart
// PURPOSE: Feste Regel Lukas 2026-12-26 (docs/REGELN.md 3.12): Ein deutscher
//          Satz steht nie mitten im persischen oder englischen Text, sondern
//          immer auf einer eigenen Karte (Feld `teile`, SatzKarte). Im Text
//          selbst nur einzelne Wörter oder kurze Verbindungen (warten auf).
//
//   · jede Lektion, die nicht in [_offen] steht, hält die Regel ein — eine
//     NEUE Lektion also von Anfang an;
//   · [_offen] = noch nicht umgestellt; die Liste darf nur kürzer werden;
//   · Karte: Deutsch links mit Punkt rechts, Persisch rechts-nach-links;
//   · die deutsche Erklärung kommt erst auf Knopfdruck.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vox/core/l10n/app_l10n.dart';
import 'package:vox/features/grammatik/controllers/grammar_catalog_controller.dart';
import 'package:vox/features/grammatik/controllers/grammatik_lektion_controller.dart';
import 'package:vox/features/grammatik/models/grammar_catalog.dart';
import 'package:vox/features/grammatik/models/grammatik_lektion.dart';
import 'package:vox/features/grammatik/screens/grammatik_lektion_screen.dart';
import 'package:vox/features/grammatik/widgets/erklaerung_teile.dart';

const _offen = <String>{
  'adjektivdeklination',
  'komparativ-superlativ',
  'partizipien-als-adjektive',
  'zahlwoerter',
  'lokaladverbien',
  'temporaladverbien',
  'modaladverbien',
  'partikeln',
  'bestimmter-unbestimmter-artikel',
  'nullartikel',
  'possessivartikel',
  'demonstrativartikel',
  'indefinitartikel',
  'interrogativartikel',
  'dass-saetze',
  'infinitivsaetze',
  'indirekte-fragesaetze',
  'konjunktiv-2-gegenwart',
  'konjunktiv-2-vergangenheit',
  'hoeflichkeit-konjunktiv',
  'wunschsaetze',
  'irreale-bedingungssaetze',
  'irreale-vergleichssaetze',
  'konjunktiv-1',
  'kausalsaetze',
  'konzessivsaetze',
  'finalsaetze',
  'adversativsaetze',
  'modalsaetze',
  'konditionalsaetze',
  'konsekutivsaetze',
  'genusbestimmung',
  'pluralbildung',
  'komposita',
  'n-deklination',
  'genitiv',
  'nominalisierung',
  'adjektive-als-nomen',
  'vorgangspassiv',
  'zustandspassiv',
  'passiversatz',
  'nicht-passivfaehige-verben',
  'praepositionen-akkusativ',
  'praepositionen-dativ',
  'wechselpraepositionen',
  'praepositionen-genitiv',
  'lokale-temporale-praepositionen',
  'wechselpraepositionen-sonderfaelle',
  'adjektiv-praep-erste',
  'nomen-praep-erste',
  'wortfamilie-praep-gleich',
  'wortfamilie-praep-anders',
  'adjektiv-praep-gruppen',
  'nomen-praep-gruppen',
  'nomen-adjektiv-praep-dass',
  'nomen-adjektiv-praep-fehler',
  'adjektiv-praep-stellung',
  'nomen-praep-objekt',
  'nomen-praep-nominalstil',
  'nomen-adjektiv-praep-gehoben',
  'personalpronomen',
  'demonstrativpronomen',
  'indefinitpronomen',
  'relativpronomen-relativsaetze',
  'pronomen-es',
  'satzarten',
  'konjunktionen',
  'satzverbindende-adverbien',
  'angaben',
  'nebensaetze-einfuehrung',
  'fragewoerter',
  'die-vier-faelle',
  'negation-verneinung',
  'attribute',
  'wenn-als',
  'waehrend-temporal',
  'bevor-nachdem',
  'seitdem-sobald',
  'solange-bis',
  'perfekt',
  'praeteritum',
  'plusquamperfekt',
  'futur-1',
  'futur-2',
  'unregelmaessige-verben',
  'trennbare-verben',
  'reflexive-verben',
  'modalverben',
  'modalverben-vertiefung',
  'imperativ',
  'reflexiv-mit-ohne-sich',
  'reflexivpronomen-dativ',
  'reflexiv-perfekt-modalverb',
  'reflexiv-praepositionen',
  'reflexiv-stellung',
  'reziproke-verben',
  'reflexiv-bedeutungswechsel',
  'reflexiv-statt-passiv',
  'reflexiv-gehoben',
  'trennbar-oder-untrennbar',
  'trennbar-perfekt',
  'trennbar-nebensatz-zu',
  'vorsilben-bedeutung-trennbar',
  'vorsilben-bedeutung-untrennbar',
  'wechselpraefixe',
  'doppelte-vorsilben',
  'unregelmaessig-praesens',
  'partizip-unregelmaessig',
  'perfekt-haben-oder-sein',
  'sein-haben-werden-wissen',
  'wissen-oder-kennen',
  'praeteritum-unregelmaessig',
  'ablaut-gruppen',
  'gemischte-verben',
  'verbfamilien',
  'zwei-partizipien',
  'perfekt-haben-und-sein',
  'stark-oder-schwach',
  'moechten-wollen-moegen',
  'modalverben-bedeutungen',
  'muessen-oder-sollen',
  'nicht-muessen-nicht-duerfen',
  'modalverben-ohne-verb',
  'modalverben-praeteritum',
  'modalverben-nebensatz',
  'modalverben-rat-konjunktiv',
  'brauchen-statt-muessen',
  'infinitiv-ohne-zu',
  'haette-sollen',
  'passiv-mit-modalverb',
  'modalverben-indirekte-rede',
  'modalverben-vermutung',
  'sollen-wollen-behauptung',
  'modalverben-ersatzformen',
  'modalverben-verbalkomplex',
  'positionsverben',
  'positionsverben-wohin',
  'liegen-oder-legen',
  'liegen-oder-stehen',
  'positionsverben-perfekt',
  'positionsverben-praeteritum',
  'haengen-gehangen-gehaengt',
  'positionsverben-fehler',
  'positionsverben-vorsilben',
  'positionsverben-uebertragen',
  'konjugation-praesens',
  'verb-sein',
  'verb-haben',
  'regelmaessige-verben',
  'nominativergaenzung',
  'akkusativergaenzung',
  'dativergaenzung',
  'dativ-akkusativ-ergaenzung',
  'praepositionalergaenzung',
  'dativ-erste-verben',
  'dativ-oder-akkusativ',
  'stellung-dativ-akkusativ',
  'verbpaare-dativ-akkusativ',
  'dativverben-mit-praefix',
  'freier-dativ',
  'akkusativ-dativ-im-passiv',
  'zwei-akkusative',
  'verb-praep-akkusativ',
  'verb-praep-dativ',
  'verb-praep-fragen',
  'verb-praep-darauf',
  'verb-praep-gruppen-akkusativ',
  'verb-praep-gruppen-dativ',
  'verb-praep-person-und-sache',
  'verb-praep-satzstellung',
  'verb-praep-dass-zu',
  'verb-praep-fehler',
  'verb-praep-bedeutung',
  'verb-praep-relativsatz',
  'verb-praep-passiv',
  'verb-praep-gehoben',
};

final _persisch = RegExp('[\u0600-\u06FF]');

/// Deutsche Stellen im persischen Text, die zu lang für «ein Wort oder eine
/// kurze Verbindung» sind: ein Satz (Großbuchstabe … Satzzeichen) oder mehr
/// als vier Wörter ohne Komma.
List<String> saetzeImPersischen(String text) => [
      for (final m in RegExp('[A-Za-zÄÖÜäöüß][^\u0600-\u06FF،؛:()«»]*')
          .allMatches(text))
        for (final s in RegExp(r'[^,.!?·]+[.!?]?').allMatches(m[0]!))
          if (_woerter(s[0]!) > 4 ||
              (_woerter(s[0]!) >= 3 && RegExp(r'^\s*[A-ZÄÖÜ].*[.!?]$').hasMatch(s[0]!)))
            s[0]!.trim(),
    ];

int _woerter(String s) =>
    RegExp(r"[A-Za-zÄÖÜäöüß][A-Za-zÄÖÜäöüß'’-]*").allMatches(s).length;

const _deutsch = {
  'ich', 'du', 'er', 'sie', 'es', 'wir', 'ihr', 'mich', 'dich', 'mir', 'dir', //
  'uns', 'euch', 'ihn', 'ihm', 'ihnen', 'der', 'das', 'den', 'dem', 'ein',
  'eine', 'einen', 'einem', 'einer', 'ist', 'sind', 'habe', 'hat', 'haben',
  'wird', 'werden', 'nicht', 'und', 'oder', 'auf', 'für', 'mit', 'von', 'zu',
  'bei', 'nach', 'über', 'um', 'vor', 'aus', 'sehr', 'mein', 'meine', 'dein',
  'deine', 'sein', 'im', 'am', 'zum', 'zur', 'dass', 'weil', 'kein', 'keine',
};
const _englisch = {
  'the', 'is', 'and', 'or', 'of', 'to', 'takes', 'take', 'with', 'after', //
  'you', 'it', 'a', 'are', 'for', 'but', 'not', 'becomes', 'means', 'use',
  'comes', 'always', 'also', 'here', 'only', 'before', 'have', 'has',
};

/// Dasselbe im englischen Text: ein Stück ohne ein englisches Wort, das zu
/// mindestens zwei Fünfteln aus deutschen Funktionswörtern besteht.
List<String> saetzeImEnglischen(String text) => [
      for (final s in text.split(RegExp(r'[.!?,:;()·+→]')))
        if (_istDeutsch(s)) s.trim(),
    ];

bool _istDeutsch(String s) {
  final w = [
    for (final x in s.toLowerCase().split(RegExp(r'\s+')))
      if (x.isNotEmpty) x,
  ];
  if (w.length < 3 || w.any(_englisch.contains)) return false;
  return w.where(_deutsch.contains).length * 5 >= w.length * 2;
}

void main() {
  final lektionen = <String, GrammatikLektion>{
    for (final f in grammatikContentFiles)
      for (final l in (jsonDecode(File(f).readAsStringSync())
          as Map)['lessons'] as List)
        (l as Map<String, dynamic>)['slug'] as String:
            GrammatikLektion.fromJson(l),
  };
  final roh = <String, Map<String, dynamic>>{
    for (final f in grammatikContentFiles)
      for (final l in (jsonDecode(File(f).readAsStringSync())
          as Map)['lessons'] as List)
        (l as Map<String, dynamic>)['slug'] as String: l,
  };

  test('der Wächter erkennt vermischten Text', () {
    expect(saetzeImPersischen('در جمله Ich bin müde. کلمه bin فعل است.'),
        ['Ich bin müde.']);
    expect(saetzeImPersischen('سؤال: Worauf wartest du? جواب'),
        ['Worauf wartest du?']);
    expect(saetzeImPersischen('در warten auf و sich freuen auf هم'), isEmpty);
    expect(saetzeImPersischen('بعد از mit، von، zu، bei و nach'), isEmpty);
    expect(saetzeImEnglischen('In Ich warte auf den Bus. the verb is first.'),
        ['In Ich warte auf den Bus']);
    expect(saetzeImEnglischen('Example: Ich warte auf den Bus.'),
        ['Ich warte auf den Bus']);
    expect(saetzeImEnglischen('mit, von and zu always take the dative.'),
        isEmpty);
  });

  test('jede umgestellte (und jede neue) Lektion trennt die Sprachen', () {
    for (final MapEntry(key: slug, value: l) in roh.entries) {
      if (_offen.contains(slug)) continue;
      for (final b in (l['explanationBlocks'] as List)
          .cast<Map<String, dynamic>>()) {
        final ort = '$slug ${b['id']}';
        expect(b.keys, isNot(anyOf(contains('bodyFA'), contains('bodyEN'))),
            reason: '$ort: Text nur in teile');
        expect(b['teile'], isNotEmpty, reason: ort);
      }
      final lek = lektionen[slug]!;
      // Auch Titel und Überschriften: der deutsche Titel steht schon oben.
      for (final (fa, en) in [
        (lek.titleFa, lek.titleEn),
        for (final b in lek.explanationBlocks)
          (b.headingFa ?? '', b.headingEn ?? ''),
      ]) {
        expect(saetzeImPersischen(fa), isEmpty, reason: '$slug: $fa');
        expect(saetzeImEnglischen(en), isEmpty, reason: '$slug: $en');
      }
      for (final b in lek.explanationBlocks) {
        for (final t in b.teile) {
          final ort = '$slug: ${t.de} ${t.fa}';
          for (final fa in [t.fa, for (final a in t.analyse) a.fa]) {
            expect(saetzeImPersischen(fa), isEmpty, reason: ort);
          }
          for (final en in [t.en, for (final a in t.analyse) a.en]) {
            expect(saetzeImEnglischen(en), isEmpty, reason: ort);
            expect(en, isNot(contains(_persisch)), reason: ort);
          }
          if (!t.istSatz) {
            expect(t.fa, contains(_persisch), reason: ort);
            expect(t.en, isNotEmpty, reason: ort);
            continue;
          }
          expect(t.de, isNot(contains(_persisch)), reason: ort);
          expect('**'.allMatches(t.de).length.isEven, isTrue, reason: ort);
          // Das Satzzeichen gehört zum deutschen Satz.
          expect(t.de.replaceAll('*', ''), matches(r'[.!?…]$'), reason: ort);
          if (t.richtig != false) {
            expect(t.fa, contains(_persisch), reason: ort);
            expect(t.fa, matches(r'[.!؟…]$'), reason: ort);
            expect(t.en, matches(r'[.!?…]$'), reason: ort);
          }
        }
      }
    }
  });

  test('offene Liste: nur vorhandene, wirklich noch offene Lektionen', () {
    for (final slug in _offen) {
      expect(roh, contains(slug));
      expect(
          (roh[slug]!['explanationBlocks'] as List)
              .every((b) => (b as Map).containsKey('teile')),
          isFalse,
          reason: '$slug ist umgestellt ⇒ aus _offen streichen');
    }
  });

  for (final sprache in const ['fa', 'en']) {
    testWidgets('Richtung, Rand und Punkt; Deutsch auf Knopfdruck ($sprache)',
        (tester) async {
      const slug = 'verb-praep-erste';
      final lek = lektionen[slug]!;
      tester.view.physicalSize = const Size(390, 6000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(ProviderScope(
        overrides: [
          grammatikLektionenProvider.overrideWith((ref) => lektionen),
          grammatikKatalogProvider.overrideWith((ref) =>
              GrammatikKatalog.fromJson(jsonDecode(
                  File('assets/data/grammatik_katalog.json')
                      .readAsStringSync()) as Map<String, dynamic>)),
        ],
        child: MaterialApp(
          locale: Locale(sprache),
          supportedLocales: AppL10n.supportedLocales,
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: const GrammatikLektionScreen(slug: slug),
        ),
      ));
      await tester.pumpAndSettle();

      final karten = find.byType(SatzKarte);
      expect(karten, findsWidgets);
      final karte = tester.getRect(karten.first);
      final satz = lek.explanationBlocks.first.teile[1];
      RenderParagraphInfo zeile(String text) {
        final f = find.descendant(
            of: karten.first,
            matching: find.byWidgetPredicate((w) =>
                w is RichText &&
                w.text
                        .toPlainText()
                        .replaceAll(RegExp('[\u2066\u2069]'), '') ==
                    text));
        return (
          rect: tester.getRect(f),
          richtung: tester.widget<RichText>(f).textDirection ??
              Directionality.of(tester.element(f)),
        );
      }

      // Deutsch: LTR, am linken Rand, ohne Sternchen.
      final de = zeile(satz.de.replaceAll('*', ''));
      expect(de.richtung, TextDirection.ltr);
      expect(de.rect.left - karte.left, lessThan(60));
      // Übersetzung: Persisch RTL (Punkt links), Englisch LTR (Punkt rechts).
      final ue = zeile(sprache == 'fa' ? satz.fa : satz.en);
      expect(ue.richtung,
          sprache == 'fa' ? TextDirection.rtl : TextDirection.ltr);

      final deutsch = find.byKey(const ValueKey('erklaerung_deutsch'));
      expect(deutsch, findsNothing);
      await tester.tap(find.byKey(const ValueKey('knopf_erklaerung_deutsch')));
      await tester.pumpAndSettle();
      expect(deutsch, findsNWidgets(lek.explanationBlocks.length));
      expect(tester.takeException(), isNull);
    });
  }
}

typedef RenderParagraphInfo = ({Rect rect, TextDirection richtung});
