// Wächter: die früheren Quiz der Decks NVV und Redemittel als FESTE Übungen
// der einen Sammlung (Lukas 2026-12-17, «همه Quiz ها وارد مجموعه تمرین
// بشن»; pruefungen/data/deck_uebungen.dart). Echte Daten: jede Übung hat
// genau eine richtige Antwort, eine feste Form und einen eindeutigen
// Schlüssel; die Ansicht im Leitner/Prüfungen (UebungFrageAnsicht) zeigt sie.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vox/core/l10n/app_l10n.dart';
import 'package:vox/features/grammatik/models/grammatik_uebung.dart';
import 'package:vox/features/grammatik/widgets/uebung_karte.dart';
import 'package:vox/features/grammatik/widgets/uebungs_sitzung.dart'
    show uebungWeiterKey;
import 'package:vox/features/leitner/data/uebung_fragen.dart';
import 'package:vox/features/leitner/screens/uebung_sitzung_screen.dart'
    show UebungFrageAnsicht;
import 'package:vox/features/nvv/models/nvv_phrase.dart';
import 'package:vox/features/pruefungen/data/deck_uebungen.dart';
import 'package:vox/features/pruefungen/data/feste_uebungen.dart';
import 'package:vox/features/redemittel/models/redemittel_item.dart';

List<Map<String, dynamic>> lies(String p) =>
    (jsonDecode(File(p).readAsStringSync()) as List).cast<Map<String, dynamic>>();

DeckEintrag redemittel(RedemittelItem r) => (
      id: r.id,
      de: r.phraseDe,
      fa: r.phraseFa,
      en: r.phraseEn,
      niveau: r.cefrLevel,
      beispielDe: r.exampleDe,
      beispielFa: r.exampleFa,
      beispielEn: r.exampleEn,
      luecke: r.fillBlankTarget,
      lueckeAblenker: r.distractors,
    );

void main() {
  final decks = <String, List<({GrammatikUebung uebung, FesteUebungEingabe eingabe})>>{
    'nomen_verb_verbindungen': deckUebungen(
      'nomen_verb_verbindungen',
      [
        for (final p in lies('assets/data/nvv_data.json').map(NvvPhrase.fromJson))
          (
            id: p.id,
            de: p.phraseDe,
            fa: p.meaningFa,
            en: p.meaningEn,
            niveau: p.cefrLevel,
            beispielDe: p.exampleDe,
            beispielFa: p.exampleFa,
            beispielEn: p.exampleEn,
            luecke: '',
            lueckeAblenker: const <String>[],
          ),
      ],
      nvvUebungsArten,
    ),
    for (final g in [
      'redemittel_goethe_b2',
      'redemittel_oesd_b2',
      'redemittel_oesd_c1',
      'redemittel_1010',
    ])
      g: deckUebungen(
          g,
          [for (final r in lies('assets/data/$g.json').map(RedemittelItem.fromJson)) redemittel(r)],
          redemittelUebungsArten),
  };

  test('jedes Deck hat Übungen; Gruppen und Niveaus stimmen', () {
    for (final MapEntry(key: g, value: l) in decks.entries) {
      expect(l, isNotEmpty, reason: g);
      expect(festeGruppen.containsKey(g), isTrue, reason: g);
      for (final f in l) {
        expect(f.eingabe.gruppe, g);
        expect(festesNiveau(f.eingabe.niveau), f.eingabe.niveau);
        expect(f.eingabe.schluessel, f.uebung.schluessel);
        expect(f.eingabe.art, f.uebung.art.name);
      }
    }
    // NVV: jeder Ausdruck bekommt die Art des alten Quiz.
    expect(decks['nomen_verb_verbindungen']!.length, 346);
    // Redemittel: alle vier alten Arten kommen vor.
    expect(
        {for (final f in decks['redemittel_1010']!) f.uebung.art},
        containsAll(redemittelUebungsArten));
  });

  test('Schlüssel eindeutig, feste Form', () {
    final alle = [for (final l in decks.values) ...l];
    expect({for (final f in alle) f.eingabe.schluessel}.length, alle.length);
    final zweiter = deckUebungen('redemittel_goethe_b2', [
      for (final r in lies('assets/data/redemittel_goethe_b2.json').map(RedemittelItem.fromJson))
        redemittel(r)
    ], redemittelUebungsArten);
    final erster = decks['redemittel_goethe_b2']!;
    expect(zweiter.length, erster.length);
    for (var i = 0; i < erster.length; i++) {
      expect(zweiter[i].uebung.schluessel, erster[i].uebung.schluessel);
      expect(zweiter[i].uebung.optionen, erster[i].uebung.optionen);
      expect(zweiter[i].uebung.woerter, erster[i].uebung.woerter);
    }
  });

  test('genau eine richtige Antwort', () {
    for (final l in decks.values) {
      for (final f in l) {
        final u = f.uebung;
        final grund = u.schluessel;
        switch (u.art) {
          case UebungsArt.bedeutung:
          case UebungsArt.satzWahl:
            expect(u.optionen.length, 4, reason: grund);
            expect(u.optionen.toSet().length, 4, reason: grund);
            expect(u.optionen.where((o) => o == u.loesung).length, 1, reason: grund);
            if (u.art == UebungsArt.bedeutung) {
              expect(u.optionenFa.toSet().length, 4, reason: grund);
              expect(u.optionenEn.toSet().length, 4, reason: grund);
            }
          case UebungsArt.fillBlank:
            expect('___'.allMatches(u.satz).length, 1, reason: grund);
            expect(u.optionen.toSet().length, u.optionen.length, reason: grund);
            expect(u.optionen.where((o) => o == u.loesung).length, 1, reason: grund);
            expect(u.satz.replaceFirst('___', u.loesung), u.beispielDe, reason: grund);
            expect(u.aufgabeFa, isNotEmpty, reason: grund);
          case UebungsArt.wordOrder:
            expect(u.vorgabe, isNotEmpty, reason: grund);
            final teile = [u.vorgabe, ...u.woerter];
            expect(teile.length, GrammatikUebung.satzWoerter(u.loesung).length,
                reason: grund);
          default:
            fail('unerwartete Art ${u.art} in $grund');
        }
      }
    }
  });

  testWidgets('UebungFrageAnsicht zeigt eine feste Übung und bewertet sie',
      (tester) async {
    tester.view.physicalSize = const Size(1200, 3200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final u = decks['nomen_verb_verbindungen']!.first.uebung;
    bool? ergebnis;
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('en'),
      supportedLocales: AppL10n.supportedLocales,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: Scaffold(
        body: UebungFrageAnsicht(
          frage: festeUebungFrage(u.schluessel, u),
          onFertig: (ok) async => ergebnis = ok,
        ),
      ),
    ));
    await tester.pump();
    expect(find.byType(UebungKarte), findsOneWidget);
    final i = u.optionen.indexOf(u.loesung);
    await tester.tap(find
        .descendant(
            of: find.byType(OutlinedButton),
            matching: find.text(u.optionenEn[i]))
        .first);
    await tester.pump();
    await tester.tap(find.byKey(uebungWeiterKey));
    await tester.pump();
    expect(ergebnis, isTrue);
    expect(tester.takeException(), isNull);
  });
}
