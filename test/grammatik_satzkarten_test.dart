// FILE: test/grammatik_satzkarten_test.dart
// PURPOSE: Feste Regel Lukas 2026-12-26 (docs/REGELN.md 3.12): Ein deutscher
//          Satz steht nie mitten im persischen oder englischen Text, sondern
//          immer auf einer eigenen Karte (Feld `teile`, SatzKarte). Im Text
//          selbst nur einzelne Wörter oder kurze Verbindungen (warten auf).
//
//   · Muster ist die Lektion `verb-praep-erste` (A1). ALLE Lektionen jedes
//     Niveaus und Decks sehen so aus, neue von Anfang an: keine Ausnahmeliste;
//   · dieselbe Regel für jede Übung (`erklaerung`, Aufträge) und jeden Hinweis
//     zu einem Beispiel (`note`);
//   · dieselbe Regel für die kurze Einleitung auf der Grammatik-Seite eines
//     Decks (`einleitung` im Katalog);
//   · Schlussprüfung: jede Lektion und jede Einleitung wird fa/en auf einem
//     schmalen Handy gezeichnet, nichts ragt hinaus;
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

/// Formenreihe (fahren – fuhr) oder drei übersetzte Wörter hintereinander:
/// gehört auf eine Wortliste, nicht in den Text.
final _reihe = RegExp('[A-Za-zäöüß] [–=] [A-Za-zäöüß]|'
    '(?:[A-Za-zäöüß] \\([^()]*[\u0600-\u06FF][^()]*\\)[^()]*){3}');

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

/// Die Regel für ein Stück Erklärung — Lektion und Deck-Einleitung gleich.
void _pruefeTeile(String wo, List<GrammatikTeil> teile) {
  expect(teile, isNotEmpty, reason: wo);
  for (final t in teile) {
    final ort = '$wo: ${t.de} ${t.fa}';
    for (final fa in [t.fa, for (final a in t.analyse) a.fa]) {
      expect(saetzeImPersischen(fa), isEmpty, reason: ort);
    }
    for (final en in [t.en, for (final a in t.analyse) a.en]) {
      expect(saetzeImEnglischen(en), isEmpty, reason: ort);
      expect(en, isNot(contains(_persisch)), reason: ort);
    }
    for (final a in t.analyse) {
      expect(a.de.trim(), isNotEmpty, reason: ort);
      expect(a.de, isNot(contains(_persisch)), reason: ort);
      expect(a.fa, isNotEmpty, reason: '$ort ${a.de}');
      expect(a.en, isNotEmpty, reason: '$ort ${a.de}');
    }
    if (t.istListe) {
      expect(t.fa + t.en, isEmpty, reason: ort);
      continue;
    }
    if (!t.istSatz) {
      expect(t.fa, contains(_persisch), reason: ort);
      expect(t.en, isNotEmpty, reason: ort);
      expect(t.fa + t.en, isNot(contains('**')), reason: ort);
      expect(t.fa, isNot(matches(_reihe)), reason: '$ort ⇒ Wortliste');
      expect(t.fa, isNot(matches('[⇐⇒→↔]')), reason: '$ort ⇒ in Worten');
      continue;
    }
    expect(t.de, isNot(contains(_persisch)), reason: ort);
    expect('**'.allMatches(t.de).length.isEven, isTrue, reason: ort);
    // Das Satzzeichen gehört zum deutschen Satz (auch vor einem “).
    expect(t.de.replaceAll('*', ''), matches(r'[.!?…]“?$'), reason: ort);
    if (t.richtig != false) {
      expect(t.fa, contains(_persisch), reason: ort);
      expect(t.fa, matches(r'[.!؟…]»?$'), reason: ort);
      expect(t.en, matches(r'[.!?…]"?$'), reason: ort);
    }
  }
}

Widget _app(String sprache, Widget home) => MaterialApp(
      locale: Locale(sprache),
      supportedLocales: AppL10n.supportedLocales,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: home,
    );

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

  final uebungenRoh = [
    for (final f in grammatikContentFiles)
      ...((jsonDecode(File(f).readAsStringSync()) as Map)['exercises'] as List)
          .cast<Map<String, dynamic>>(),
  ];
  final katalog = GrammatikKatalog.fromJson(
      jsonDecode(File('assets/data/grammatik_katalog.json').readAsStringSync())
          as Map<String, dynamic>);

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

  test('jede Lektion trennt die Sprachen', () {
    for (final MapEntry(key: slug, value: l) in roh.entries) {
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
        _pruefeTeile(slug, b.teile);
      }
      expect(
          [for (final b in lek.explanationBlocks) ...b.teile]
              .where((t) => t.istSatz || t.istListe),
          isNotEmpty,
          reason: '$slug: keine Karte');
    }
  });

  test('jede Übung und jeder Hinweis zu einem Beispiel: dieselbe Regel', () {
    for (final x in uebungenRoh) {
      final id = '${x['lessonSlug']}/${x['id']}';
      expect(
          x.keys,
          isNot(anyOf(contains('explanationAfterAnswerFA'),
              contains('explanationAfterAnswerEN'))),
          reason: '$id: Erklärung nur in `erklaerung`');
      _pruefeTeile(id, GrammatikTeil.liste(x['erklaerung']));
      final p = x['payload'] as Map<String, dynamic>;
      for (final fa in [x['promptFA'], p['instructionFA'] ?? '']) {
        expect(saetzeImPersischen(fa as String), isEmpty, reason: '$id: $fa');
        expect(fa, isNot(matches(_reihe)), reason: '$id: $fa');
        if (fa.isNotEmpty) expect(fa, contains(_persisch), reason: id);
      }
      for (final en in [x['promptEN'], p['instructionEN'] ?? '']) {
        expect(saetzeImEnglischen(en as String), isEmpty, reason: '$id: $en');
      }
    }
    for (final l in roh.values) {
      for (final e in (l['examples'] as List).cast<Map<String, dynamic>>()) {
        expect(e.keys, isNot(anyOf(contains('noteFA'), contains('noteEN'))),
            reason: '${l['slug']}: Hinweis nur in `note`');
        if (e['note'] != null) {
          _pruefeTeile('${l['slug']} ${e['id']}', GrammatikTeil.liste(e['note']));
        }
      }
    }
  });

  test('Einleitung jedes Decks mit eigenen Lektionen: dieselbe Regel', () {
    var n = 0;
    for (final d in katalog.decks) {
      if (katalog.byDeck(d.id).isEmpty) {
        continue;
      }
      n++;
      _pruefeTeile(d.id, d.einleitung);
      expect(d.einleitung.where((t) => t.istSatz || t.istListe), isNotEmpty,
          reason: '${d.id}: Einleitung ohne Karte');
    }
    expect(n, greaterThanOrEqualTo(14));
  });

  test('häufige Fragen: dieselbe Regel', () {
    for (final f in katalog.fragen) {
      expect(saetzeImPersischen(f.fa), isEmpty, reason: f.slug);
      expect(saetzeImEnglischen(f.en), isEmpty, reason: f.slug);
      _pruefeTeile('Frage ${f.slug}', f.teile);
    }
  });

  for (final sprache in const ['fa', 'en']) {
    testWidgets('Schlussprüfung: alles wird gezeichnet ($sprache)',
        (tester) async {
      tester.view.physicalSize = const Size(320, 20000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final alles = <String, List<GrammatikTeil>>{
        for (final l in lektionen.values)
          l.slug: [for (final b in l.explanationBlocks) ...b.teile],
        for (final d in katalog.decks)
          if (d.einleitung.isNotEmpty) 'Deck ${d.id}': d.einleitung,
      };
      for (final MapEntry(key: ort, value: teile) in alles.entries) {
        await tester.pumpWidget(ProviderScope(
          child: _app(
              sprache,
              Scaffold(
                body: SingleChildScrollView(child: ErklaerungTeile(teile)),
              )),
        ));
        await tester.pump();
        expect(tester.takeException(), isNull, reason: ort);
        expect(find.byType(SatzKarte),
            findsNWidgets(teile.where((t) => t.istKarte).length),
            reason: ort);
      }
      // Erklärungen der Übungen und Hinweise der Beispiele.
      final kurz = <String, List<GrammatikTeil>>{
        for (final x in uebungenRoh)
          '${x['lessonSlug']}/${x['id']}': GrammatikTeil.liste(x['erklaerung']),
        for (final l in lektionen.values)
          for (final e in l.examples)
            if (e.note.isNotEmpty) '${l.slug}: ${e.german}': e.note,
      };
      for (final MapEntry(key: ort, value: teile) in kurz.entries) {
        await tester.pumpWidget(_app(
            sprache,
            Scaffold(
              body: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: ErklaerungTeile(teile, inKarte: true),
                ),
              ),
            )));
        expect(tester.takeException(), isNull, reason: ort);
      }
    });
  }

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
          grammatikKatalogProvider.overrideWith((ref) => katalog),
        ],
        child: _app(sprache, const GrammatikLektionScreen(slug: slug)),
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
