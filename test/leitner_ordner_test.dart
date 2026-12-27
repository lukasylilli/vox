// FILE: test/leitner_ordner_test.dart
// PHASE: Struktur Grammatik/Übungen, Stufe 4 «بقیه‌ی تمرین‌های لایتنر: کنترل و
//        پوشه» (docs/zukunft/STRUKTUR_GRAMMATIK_UEBUNGEN.md)
//
// Wächter an den ECHTEN Daten:
//   · JEDE Übung der App liegt im Leitner UND in Prüfungen::Übungen, und
//     jeder Ordner zeigt an beiden Orten genau dieselben Übungen;
//   · «Wörter» ist nach Gruppen geordnet, nichts liegt lose oder ohne Gruppe;
//   · eine Einstellung an «Wörter › Lektion n» (bis 2026-12-27) zieht um, der
//     Fortschritt bleibt;
//   · «eine bestimmte Übung» und «Limit je Übung» zeigen nur, was das Deck
//     hat, und passen auf ein schmales Telefon.
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vox/core/database/app_database.dart';
import 'package:vox/core/l10n/app_l10n.dart';
import 'package:vox/core/leitner/leitner_regeln.dart';
import 'package:vox/features/leitner/controllers/leitner_controller.dart';
import 'package:vox/features/leitner/data/standard_decks.dart';
import 'package:vox/features/leitner/data/uebung_fragen.dart';
import 'package:vox/features/leitner/data/uebungen_umzug.dart';
import 'package:vox/features/leitner/screens/deck_uebung_limits_screen.dart';
import 'package:vox/features/leitner/screens/uebung_sitzung_screen.dart';
import 'package:vox/features/pruefungen/controllers/feste_uebungen_controller.dart';
import 'package:vox/features/pruefungen/controllers/uebungen_controller.dart';
import 'package:vox/features/pruefungen/data/uebungen_katalog.dart';
import 'package:vox/features/wortschatz/controllers/word_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late ProviderContainer c;
  late StandardDecks std;
  late UebungenOrdner ordner;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase.forTesting(NativeDatabase.memory());
    c = ProviderContainer(
        overrides: [databaseProvider.overrideWithValue(db)]);
    std = await c.read(standardDecksProvider.future);
    ordner = await c.read(uebungenOrdnerProvider.future);
    await c.read(standardDecksEinrichtenProvider.future);
    c.listen(deckListeProvider, (_, _) {});
    c.listen(uebungenJeDeckProvider, (_, _) {});
    // Die Deck-Zeilen kommen als Strom aus der Datenbank.
    for (var i = 0; i < 100; i++) {
      final d = await c.read(deckListeProvider.future);
      if (d.any((x) => x.id == 'std:uebungen:b2:weitere_praefix:l1')) break;
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
  });
  tearDownAll(() async {
    c.dispose();
    await db.close();
  });

  String schluessel(UebungEintrag e) =>
      e.istFest ? '$uebungFest|${e.fest}' : '${e.uebung}|${e.wortId}';

  test('jede Übung im Leitner und in Prüfungen, jeder Ordner gleich', () async {
    final tabelle = await c.read(uebungTabelleProvider.future);
    final fest = await c.read(festeUebungenProvider.future);
    final alle = {
      for (final e in tabelle.entries)
        for (final u in e.value) '$u|${e.key}',
      for (final f in fest.keys) '$uebungFest|$f',
    };
    final leitner = await c.read(uebungenJeDeckProvider.future);
    expect(leitner[UebungenOrdner.wurzel], alle);
    expect(leitner.length, greaterThan(1000));
    for (final MapEntry(key: id, value: hier) in leitner.entries) {
      final dort = {for (final e in ordner.uebungen(id)) schluessel(e)};
      expect(dort.length == hier.length && hier.containsAll(dort), isTrue,
          reason: '$id: Leitner ${hier.length}, Prüfungen ${dort.length}');
    }
  });

  test('«Wörter»: nur Gruppen, keine ohne Namen, nichts Fremdes darin', () async {
    final tabelle = await c.read(uebungTabelleProvider.future);
    var gruppen = 0;
    for (final n in const ['a1', 'a2', 'b1', 'b2', 'c1', 'c2']) {
      final wid = 'std:uebungen:$n:$uebungenOhneDeck';
      expect(ordner.deck(wid)!.name, 'Wörter');
      expect(std.woerter[wid], isNull);
      for (final g in ordner.kinder(wid)) {
        gruppen++;
        final id = g.id.split(':').last;
        final gruppe = uebungenWortGruppen[id]!;
        expect(g.name, gruppe.name);
        // Fremde Familie ⇒ in standard_decks.dart eine Gruppe anlegen.
        expect(id, isNot(uebungenWortGruppeRest),
            reason: '$n: ${std.alleWoerter(g.id).take(5)}');
        expect(ordner.kinder(g.id), isNotEmpty);
        for (final w in std.alleWoerter(g.id)) {
          expect(uebungenWortGruppe(tabelle[w]!), id, reason: w);
        }
      }
    }
    expect(gruppen, greaterThanOrEqualTo(6));
  });

  test('Umzug: «Wörter › Lektion 2» ⇒ Gruppe; Fortschritt bleibt', () async {
    // So lagen die Karten bis 2026-12-27: alle Gruppen in einer Reihe.
    final alt = [
      for (final w in std.uebungenJeNiveau['b2']!)
        if (uebungenWortGruppen.keys.any(
            (g) => std.alleWoerter('std:uebungen:b2:$g').contains(w)))
          w,
    ];
    final wort = alt[25];
    const id = 'std:uebungen:b2:weitere:l2';
    expect(istAltesUebungenDeck(id), isTrue);
    expect(istAltesUebungenDeck('std:uebungen:b2:weitere'), isFalse);
    for (final d in std.decks) {
      expect(istAltesUebungenDeck(d.id), isFalse, reason: d.id);
    }
    final db2 = AppDatabase.forTesting(NativeDatabase.memory());
    final c2 = ProviderContainer(
        overrides: [databaseProvider.overrideWithValue(db2)]);
    addTearDown(() async {
      c2.dispose();
      await db2.close();
    });
    final dao = c2.read(leitnerDaoProvider);
    await dao.deckSicherstellen(const Deck(
      id: id,
      name: 'Lektion 2',
      elternId: 'std:uebungen:b2:weitere',
      ordnung: 1,
      modus: deckModusWiederholen,
      neuProTag: 4,
    ));
    await dao.bewerten(wort, 'trenn_art', gewusst: true);
    final vorher = await dao.fortschritt(wort, 'trenn_art');
    await uebungenDecksUmziehen(dao, std);
    final nach = {for (final d in await dao.decks()) d.id: d};
    expect(nach.containsKey(id), isFalse);
    final ziel = nach.values.where((d) => d.id.contains('weitere_')).toList();
    expect(ziel, hasLength(1));
    expect(std.woerter[ziel.single.id], contains(wort));
    expect(ziel.single.modus, deckModusWiederholen);
    expect(ziel.single.neuProTag, 4);
    expect((await dao.fortschritt(wort, 'trenn_art'))!.fach, vorher!.fach);
  });

  test('Listen je Deck: nur Übungen, die es dort gibt', () async {
    Future<List<String>> arten(String? id) =>
        c.read(uebungsArtenVonDeckProvider(id).future);
    expect(await arten('std:uebungen:b2:weitere_praefix'), {
      'trenn_art', 'trenn_partizip', 'trenn_zu', 'trenn_grundverb', //
      'trenn_stammformen',
    }.toList());
    expect(await arten('std:uebungen:b2:grammatik'), [uebungFest]);
    final rm = await arten('std:uebungen:b2:redemittel_oesd_b2');
    expect(rm.length, greaterThan(10));
    expect(rm.every((u) => u.startsWith('rm_') || u == uebungFest), isTrue);
    // Wort-Decks üben nie Übungen (Lukas 2026-12-17).
    expect(await arten('std:niveau:b2'), isEmpty);
  });

  for (final sprache in const ['fa', 'en']) {
    testWidgets('Auswahl und Limits passen aufs Telefon ($sprache)',
        (tester) async {
      tester.view.physicalSize = const Size(360 * 3, 640 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      const deck = 'std:uebungen:b2:redemittel_oesd_b2';
      Widget app(Widget seite) => UncontrolledProviderScope(
            container: c,
            child: MaterialApp(
              locale: Locale(sprache),
              supportedLocales: AppL10n.supportedLocales,
              localizationsDelegates: const [
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              home: seite,
            ),
          );
      await tester.pumpWidget(app(Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => uebungAuswahlZeigen(context, deck),
            child: const Text('auf'),
          ),
        ),
      )));
      await tester.tap(find.text('auf'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byKey(const ValueKey('uebung_wahl_rm_bedeutung')),
          findsOneWidget);
      expect(find.byKey(const ValueKey('uebung_wahl_trenn_art')), findsNothing);
      await tester.scrollUntilVisible(
          find.byKey(const ValueKey('uebung_wahl_$uebungFest')), 200,
          scrollable: find.byType(Scrollable).last);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(app(const DeckUebungLimitsScreen(deckId: deck)));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byKey(const ValueKey('uebung_limit_neu_rm_bedeutung')),
          findsOneWidget);
      expect(
          find.byKey(const ValueKey('uebung_limit_neu_praep_praeposition')),
          findsNothing);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(milliseconds: 10));
    });
  }
}
