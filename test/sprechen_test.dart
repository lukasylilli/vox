// FILE: test/sprechen_test.dart
// PURPOSE: Wächter des Bereichs Sprechen (docs/zukunft/SPRECHEN.md): Katalog
//          und Textdateien passen zusammen, ids gibt es im Grammatik-Katalog,
//          jeder Text liegt in einem Ordner und ist über Hashtags zu finden,
//          und die Seiten lassen sich bauen.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vox/features/grammatik/models/grammar_catalog.dart';
import 'package:vox/features/grammatik/models/grammatik_ordner.dart';
import 'package:vox/features/sprechen/controllers/sprechen_controller.dart';
import 'package:vox/features/sprechen/models/sprech_katalog.dart';
import 'package:vox/features/sprechen/models/sprech_text.dart';
import 'package:vox/features/sprechen/screens/sprech_text_screen.dart';
import 'package:vox/features/sprechen/screens/sprechen_home_screen.dart';
import 'package:vox/features/sprechen/widgets/sprech_blase.dart';

Map<String, dynamic> _json(String pfad) =>
    jsonDecode(File(pfad).readAsStringSync()) as Map<String, dynamic>;

/// Zeilen der Partnerseiten in den Büchern (SPRECHEN.md Abschnitt 3): so
/// viele hat jeder Text mindestens — Inhalt geht nie verloren.
const _mindestens = {
  'wir-lernen-uns-kennen': 36,
  'fragen-im-zug': 40,
  'das-paar-von-nebenan': 21,
  'was-hast-du-gemacht': 46,
  'das-neue-buero': 20,
  'koffer-am-flughafen': 32,
  'neugierig-auf-die-leute': 36,
  'alles-wird-erledigt': 36,
  'fundstuecke-im-verein': 32,
  'wer-gehoert-zu-wem': 48,
  'im-stadtpark': 28,
  'rede-zur-eroeffnung': 65,
  'was-waere-wenn': 37,
  'was-muss-gemacht-werden': 67,
  'anruf-aus-dem-urlaub': 38,
  'nacht-in-der-berghuette': 21,
  'auf-dem-flohmarkt': 38,
  'das-merkwuerdige-bild': 30,
  'die-verschwundene-geige': 28,
  'zwei-arten-es-zu-sagen': 38,
  // Sprechtraining Buch A (S. 190–211): Satz und Antwort = 2 Zeilen.
  'training-verben-im-praesens': 32,
  'training-sein-und-haben': 16,
  'training-verben-mit-neuem-vokal': 18,
  'training-modalverben': 16,
  'training-trennbare-verben': 36,
  'training-w-fragen': 20,
  'training-ja-nein-fragen': 16,
  'training-zeit-am-anfang': 16,
  'training-ein-und-der': 18,
  'training-nicht-oder-kein': 18,
  'training-akkusativ': 62,
  'training-mit-dativ': 16,
  'training-mein-dein-sein-ihr': 36,
  'training-welcher': 18,
  'training-ihn-sie-es-ihm-ihr': 40,
  'training-gefallen': 16,
  'training-frueher-war-ich': 16,
  'training-perfekt-mit-haben': 54,
  'training-perfekt-mit-sein': 36,
  'training-partizip-schnell': 42,
  'training-modalverben-gestern': 18,
  'training-reflexive-verben': 20,
  'training-bei-zu-von': 36,
  'training-ins-kino-im-kino': 40,
  'training-wo-wohin-woher': 18,
  'training-der-nette-ein-netter': 36,
  'training-mit-einem-netten': 18,
  'training-komparativ': 20,
  'training-superlativ': 16,
  'training-dass-weil-wenn': 68,
  'training-oben-nach-unten': 20,
  'training-an-aus-auf-zu': 16,
  'training-praeteritum': 152,
  'training-reflexiv-dativ': 16,
  'training-trennbar-oder-nicht': 16,
  'training-worauf-auf-wen': 16,
  'training-darauf-auf-ihn': 16,
  'training-ich-haette-gern': 32,
  'training-passiv-praesens': 30,
  'training-passiv-vergangenheit': 18,
  'training-futur-vermutung': 16,
  'training-lassen': 30,
  'training-gelegt-und-liegt': 32,
  'training-genitiv': 16,
  'training-etwas-schoenes': 16,
  'training-indirekte-fragen': 32,
  'training-infinitiv-mit-zu': 16,
  'training-mit-oder-ohne-zu': 16,
  'training-relativsatz-nominativ': 16,
  'training-relativsatz-praeposition': 16,
  'training-wenn-und-als': 16,
  'training-um-zu': 16,
  'training-adjektiv-ohne-artikel': 16,
  'training-partizip-eins': 16,
  // Sprechtraining Buch B (S. 232–244).
  'training-gern-am-sonntag': 16,
  'training-nebensatz-nach-vorn': 16,
  'training-ich-gebe-sie-ihm': 16,
  'training-erst-wann-dann-wo': 16,
  'training-wo-steht-nicht': 16,
  'training-ich-auch': 16,
  'training-das-haette-ich-sollen': 16,
  'training-wenn-ich-geld-haette': 16,
  'training-als-ob-und-fast': 32,
  'training-schon-erledigt-worden': 16,
  'training-musste-gemacht-werden': 16,
  'training-das-laesst-sich-machen': 16,
  'training-hier-wird-gelacht': 16,
  'training-noch-nicht-da': 16,
  'training-darauf-dass': 40,
  'training-welche-praeposition': 84,
  'training-er-wird-wohl': 16,
  'training-ich-habe-einen': 16,
  'training-ein-ganz-anderer': 66,
  'training-einer-der-besten': 18,
  'training-er-soll-reich-sein': 16,
  'training-das-ist-der-mit-dem': 34,
  'training-etwas-worauf': 16,
  'training-je-mehr-desto': 12,
  'training-noch-nie-nicht-mehr': 16,
  'training-raus-rein-rauf': 32,
  'training-ich-sage-es-ihr': 16,
  'training-keine-entscheidung': 14,
  'training-da-oder-dahin': 16,
};

void main() {
  final grammatik =
      GrammatikKatalog.fromJson(_json('assets/data/grammatik_katalog.json'));
  final roh = _json('assets/data/sprechen_katalog.json');
  final k = SprechKatalog.fromJson(roh, grammatik);
  final texte = {
    for (final t in k.texte)
      t.slug: SprechText.fromJson(_json('assets/data/sprechen/${t.slug}.json')),
  };

  test('Katalog und Textdateien sind dieselben, jeder slug einmal', () {
    final dateien = {
      for (final f in Directory('assets/data/sprechen').listSync())
        f.uri.pathSegments.last.replaceAll('.json', ''),
    };
    expect(texte.keys.toSet(), dateien);
    expect(texte.length, k.texte.length);
  });

  test('Kein Text wird kürzer als seine Vorlage', () {
    for (final MapEntry(key: slug, value: n) in _mindestens.entries) {
      final zeilen =
          texte[slug]?.abschnitte.expand((a) => a.zeilen).length ?? 0;
      expect(zeilen, greaterThanOrEqualTo(n), reason: slug);
    }
  });

  test('ids stehen im Grammatik-Katalog, der Grammatik-Ordner ist nicht leer',
      () {
    for (final t in k.texte) {
      expect(t.niveaus, isNotEmpty, reason: t.slug);
      expect(katalogNiveaus, containsAll(t.niveaus), reason: t.slug);
      expect(grammatik.teile.map((x) => x.id), contains(t.teil));
      expect(grammatik.kapitel.map((x) => x.id), containsAll(t.kapitel),
          reason: t.slug);
      expect(grammatik.schlagwoerter.map((x) => x.id),
          containsAll(t.schlagwoerter),
          reason: t.slug);
      final inhalt = ansichtInhalt(grammatik, GrammatikAnsicht.geruest,
          [t.niveaus.first, t.teil]);
      expect(inhalt.kinder, isNotEmpty, reason: t.slug);
    }
  });

  test('Jede Zeile: beide Sprachen, Sternchen paarweise, Punkt am Ende', () {
    for (final MapEntry(key: slug, value: text) in texte.entries) {
      for (final z in text.abschnitte.expand((a) => a.zeilen)) {
        expect(z.fa.trim(), isNotEmpty, reason: '$slug: ${z.de}');
        expect(z.en.trim(), isNotEmpty, reason: '$slug: ${z.de}');
        expect('**'.allMatches(z.de).length.isEven, isTrue,
            reason: '$slug: ${z.de}');
        expect(z.gesprochen, matches(RegExp(r'[.!?:…“]$')),
            reason: '$slug: ${z.de}');
        // Übersetzung ohne deutsche Sätze (REGELN 3.12).
        expect(z.fa, isNot(contains('**')));
        expect(RegExp(r'[A-Za-zäöüß]{3,}').hasMatch(z.fa), isFalse,
            reason: '$slug: ${z.fa}');
      }
      // Beide Rollen sprechen in jedem Abschnitt.
      for (final a in text.abschnitte) {
        expect(a.zeilen.map((z) => z.istA).toSet(), hasLength(2),
            reason: '$slug: ${a.de}');
      }
    }
  });

  test('Ordner: jeder Text ist auf jeder möglichen Ordnung erreichbar', () {
    for (final ebenen in [
      k.ordner,
      for (final e in SprechEbene.values) [e],
      [SprechEbene.form, SprechEbene.situation, SprechEbene.niveau],
    ]) {
      final kk =
          SprechKatalog(ordner: ebenen, texte: k.texte, grammatik: grammatik);
      final gefunden = <String>{};
      void lauf(List<String> pfad) {
        final o = kk.unterordner(pfad);
        if (o.isEmpty) gefunden.addAll(kk.texteIn(pfad).map((t) => t.slug));
        for (final x in o) {
          expect(x.anzahl, kk.texteIn([...pfad, x.id]).length);
          lauf([...pfad, x.id]);
        }
      }

      lauf(const []);
      expect(gefunden, texte.keys.toSet(), reason: '$ebenen');
    }
  });

  test('Hashtags: viele je Text, und die Suche findet damit', () {
    for (final t in k.texte) {
      final tags = k.hashtags(t);
      expect(tags.length, greaterThanOrEqualTo(12), reason: t.slug);
      expect(tags.toSet(), hasLength(tags.length));
      expect(k.suchen(tags.join(' ')).map((x) => x.slug), contains(t.slug));
    }
    expect(k.suchen('#a2 #reise').map((t) => t.slug),
        containsAll(['was-hast-du-gemacht', 'koffer-am-flughafen']));
    expect(k.suchen('Zug').map((t) => t.slug), contains('fragen-im-zug'));
    expect(k.suchen('#gibtsnicht'), isEmpty);
  });

  Future<void> zeigen(WidgetTester tester, Widget seite, String slug) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('flutter_tts'), (_) async => 1);
    tester.view
      ..physicalSize = const Size(400, 12000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        sprechKatalogProvider.overrideWith((ref) => k),
        sprechTextProvider(slug).overrideWith((ref) => texte[slug]!),
      ],
      child: MaterialApp(home: seite),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('Startseite: Niveaus als Ordner, Suche zeigt Texte',
      (tester) async {
    await zeigen(tester, const SprechenHomeScreen(), k.texte.first.slug);
    for (final n in ['a1', 'a2', 'b1', 'b2', 'c1']) {
      expect(find.byKey(ValueKey('ordner_$n')), findsOneWidget);
    }
    await tester.enterText(find.byType(TextField), '#passiv #krankenhaus');
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('sprechtext_was-muss-gemacht-werden')),
        findsOneWidget);
  });

  testWidgets('Text: alle Zeilen, Übersetzung lässt sich ausblenden',
      (tester) async {
    const slug = 'das-paar-von-nebenan';
    await zeigen(tester, const SprechTextScreen(slug: slug), slug);
    final zeilen =
        texte[slug]!.abschnitte.expand((a) => a.zeilen).toList();
    expect(find.byType(SprechBlase), findsNWidgets(zeilen.length));
    final bedeutung = find.textContaining(zeilen.first.en);
    final fa = find.textContaining(zeilen.first.fa);
    expect(bedeutung.evaluate().length + fa.evaluate().length, 1);
    await tester.tap(find.byKey(const ValueKey('sprechen_uebersetzung')));
    await tester.pumpAndSettle();
    expect(bedeutung.evaluate().length + fa.evaluate().length, 0);
  });
}
