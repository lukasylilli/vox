// FILE: test/grammatikon_wortschatz_test.dart
// PURPOSE: Symbole der Wortschatz-Wörter, Stufe 2 (Lukas 2026-12-28,
//          docs/zukunft/SYMBOLE.md): Verb/Adjektiv/Partizip als Nomen,
//          deshalb & Co., Genus der Pronomen — an den echten Karten; dazu das
//          Antippen des Symbols auf der Wort-Seite.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:vox/core/constants/app_routes.dart';
import 'package:vox/core/grammatikon/grammatikon_katalog.dart';
import 'package:vox/core/grammatikon/grammatikon_resolver.dart';
import 'package:vox/core/grammatikon/grammatikon_spec.dart';
import 'package:vox/core/grammatikon/wortgruppen.dart';
import 'package:vox/core/l10n/app_l10n.dart';
import 'package:vox/features/fragen/screens/symbol_anleitung_screen.dart';
import 'package:vox/features/vokabular/data/vokab_index.dart';
import 'package:vox/features/vokabular/widgets/wort_karte_inhalt.dart';

final Map<String, Map<String, dynamic>> _index = {
  for (final f in Directory(vokabIndexOrdner).listSync().whereType<File>())
    if (!f.path.endsWith('stuecke.json'))
      for (final e in vokabIndexStueckLesen(f.readAsStringSync()))
        e['id'] as String: e,
};

GrammatikonDescriptor _symbol(String id) {
  expect(_index[id], isNotNull, reason: '$id fehlt');
  return GrammatikonResolver.resolve(_index[id]!);
}

void main() {
  test('Verb als Nomen: das + Infinitiv einer Verbkarte', () {
    for (final id in ['nomen_leben', 'nomen_leben_2', 'nomen_verhalten',
        'nomen_treffen', 'nomen_unternehmen_2']) {
      expect(_symbol(id).fuellung, 'verb_innen', reason: id);
      expect(_symbol(id).color, GrammatikonSpec.neutral, reason: id);
    }
    // Keine Verben: Ortsname ohne Artikel, zusammengesetztes Nomen.
    for (final id in ['nomen_baden_2', 'nomen_abendessen', 'nomen_kissen']) {
      expect(_symbol(id).fuellung, 'voll', reason: id);
    }
    final verbNomen = _index.values
        .where((e) => e['wortbildung'] == 'verb')
        .toList();
    expect(verbNomen.length, greaterThanOrEqualTo(77));
    for (final e in verbNomen) {
      expect(e['details']['genus'], 'das', reason: '${e['id']}');
    }
  });

  test('Adjektiv und Partizip als Nomen', () {
    expect(_symbol('nomen_besondere').fuellung, 'halb_unten');
    expect(_symbol('nomen_beamte').fuellung, 'halb_unten');
    expect(_symbol('nomen_beamte').color, GrammatikonSpec.maskulin);
    expect(_symbol('nomen_abgeordnete').fuellung, 'halb_unten');
    expect(_symbol('nomen_reisende').fuellung, 'streifen_vertikal');
    expect(_symbol('nomen_studierende').fuellung, 'streifen_vertikal');
    expect(_symbol('nomen_laufende').color, GrammatikonSpec.neutral);
    expect(_symbol('nomen_angestellte').fuellung, 'streifen_diagonal');
    expect(_symbol('nomen_angestellte').color, GrammatikonSpec.beideGenera);
  });

  test('Partizip als Adjektiv: Linien im leeren Quadrat', () {
    final karten = _index.values.where((e) => e['wortart'] == 'adjektiv');
    String fuellung(String wort) => _symbol(
            karten.firstWhere((e) => e['wort'] == wort)['id'] as String)
        .fuellung;
    for (final w in ['spannend', 'wütend', 'anstrengend']) {
      expect(fuellung(w), 'streifen_vertikal', reason: w);
    }
    for (final w in ['interessiert an', 'verliebt', 'begeistert']) {
      expect(fuellung(w), 'streifen_diagonal', reason: w);
    }
    // Kein Partizip dieser Bedeutung: normales Adjektiv.
    for (final w in ['gewohnt', 'klein', 'leicht']) {
      expect(fuellung(w), 'hohl', reason: w);
    }
  });

  test('deshalb und Verwandte: jede Karte gibt es, je Bedeutung getrennt', () {
    for (final id in konjunktionaladverbKarten) {
      expect(_symbol(id).shape, 'kreis_mit_linie', reason: id);
    }
    for (final id in ['adverb_daher', 'adverb_danach_3', 'adverb_heute',
        'adverb_naemlich', 'adverb_dagegen']) {
      expect(_symbol(id).shape, 'kreis', reason: id);
    }
  });

  test('Deck Satzkonnektoren und Symbol sagen dasselbe', () {
    final deck = jsonDecode(
            File('assets/data/konnektoren_data.json').readAsStringSync())
        as List;
    final fehlt = {
      for (final z in deck.cast<Map>())
        if (z['connector_type'] == 'adverbial' &&
            z['word_order_effect'] == 'inversion' &&
            '${z['karte']}'.startsWith('adverb_') &&
            z['karte'] != 'adverb_naemlich' && // nie am Satzanfang
            !konjunktionaladverbKarten.contains(z['karte']))
          z['karte'],
    };
    expect(fehlt, isEmpty);
  });

  test('Pronomen: Genus nur, wo das Wort es zeigt', () {
    expect(_symbol('pronomen_er').fuellung, 'doppel_voll');
    expect(_symbol('pronomen_er').color, GrammatikonSpec.maskulin);
    expect(_symbol('pronomen_dieser').fuellung, 'doppel_innen');
    expect(_symbol('pronomen_alles').color, GrammatikonSpec.neutral);
    for (final id in ['pronomen_ich', 'pronomen_man', 'pronomen_wer',
        'pronomen_kein', 'pronomen_alle']) {
      expect(_symbol(id).fuellung, 'doppel_hohl', reason: id);
    }
    expect(_symbol('artikel_der').color, GrammatikonSpec.maskulin);
    expect(_symbol('artikel_der').groesse, 'klein');
  });

  test('Erklärung zum Symbol: die richtige', () {
    String? id(String karte) => grammatikonEintragFuer(_symbol(karte))?.id;
    expect(id('nomen_leben'), 'verb_als_nomen');
    expect(id('nomen_besondere'), 'adjektiv_als_nomen');
    expect(id('nomen_abgeordnete'), 'beide_genera');
    expect(id('nomen_reisende'), 'partizip1_als_nomen');
    expect(id('nomen_angestellte'), 'partizip2_als_nomen');
    expect(id('adverb_deshalb'), 'konnektor_adverb');
    expect(id('pronomen_dieser'), 'pronomen_endung_nominativ');
    expect(id('artikel_der'), 'artikel_bestimmt_nominativ');
  });

  for (final sprache in const ['fa', 'en']) {
    testWidgets('Symbol antippen öffnet genau seine Erklärung ($sprache)',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      final router = GoRouter(routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => Scaffold(
              body: WortKarteKopf(card: _index['adverb_deshalb']!)),
        ),
        GoRoute(
          path: AppRoutes.symbolAnleitung,
          builder: (_, s) => SymbolAnleitungScreen(
              eintragId: s.uri.queryParameters['symbol']),
        ),
      ]);
      await tester.pumpWidget(ProviderScope(
        child: MaterialApp.router(
          routerConfig: router,
          locale: Locale(sprache),
          supportedLocales: AppL10n.supportedLocales,
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
        ),
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('wortsymbol_erklaeren')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      // «Konjunktionaladverb» steht jetzt im sichtbaren Teil der Seite.
      final name = find.text('Konjunktionaladverb');
      expect(name, findsOneWidget);
      expect(tester.getRect(name).top, inInclusiveRange(0, 844));
      expect(name.hitTestable(), findsOneWidget);
    });
  }
}
