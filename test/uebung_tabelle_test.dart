// FILE: test/uebung_tabelle_test.dart
// PURPOSE: Tempo-Wächter (Lukas 2026-12-22): die beim Bauen berechnete
//          Tabelle «Karte ⇒ Übungen» sagt dasselbe wie die Regel
//          [uebungPasst], und der Leitner rechnet keine Übung, die in keinem
//          Deck mit Wiederholung vorkommt.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vox/core/database/app_database.dart';
import 'package:vox/core/database/dao/leitner_dao.dart';
import 'package:vox/core/leitner/leitner_regeln.dart';
import 'package:vox/features/leitner/controllers/leitner_controller.dart';
import 'package:vox/features/leitner/data/standard_decks.dart';
import 'package:vox/features/leitner/data/uebung_fragen.dart';
import 'package:vox/features/leitner/data/uebung_tabelle.dart';
import 'package:vox/features/pruefungen/controllers/feste_uebungen_controller.dart';
import 'package:vox/features/pruefungen/data/uebungen_katalog.dart';
import 'package:vox/features/vokabular/controllers/vokabular_controller.dart';
import 'package:vox/features/vokabular/data/vokab_index.dart';
import 'package:vox/features/wortschatz/controllers/word_controller.dart';

void main() {
  late Map<String, Map<String, dynamic>> byId;
  late UebungTabelle tabelle;

  setUpAll(() {
    final liste = File(vokabIndexStueckeDatei).readAsStringSync();
    byId = {
      for (final k in vokabIndexLesen({
        vokabIndexStueckeDatei: liste,
        for (final p in vokabIndexStueckeLesen(liste))
          p: File(p).readAsStringSync(),
      }))
        k['id'] as String: k,
    };
    tabelle =
        uebungTabelleLesen(File(uebungTabelleDatei).readAsStringSync());
  });

  test('gebaute Tabelle = Regel uebungPasst (jede Karte mit Übung + Stichprobe)',
      () {
    expect(tabelle, isNotEmpty);
    final ids = byId.keys.toList();
    for (var i = 0; i < ids.length; i++) {
      final id = ids[i];
      if (i % 7 != 0) continue;
      expect(tabelle[id] ?? const <String>[], uebungArtenVon(byId[id]!, byId),
          reason: id);
    }
    expect(tabelle.keys.every(byId.containsKey), isTrue);
  });

  test('schreiben und lesen; fremde Fassung wird abgelehnt', () {
    final klein = {'a': [uebungenNeu.first], 'b': uebungenNeu.take(3).toList()};
    expect(uebungTabelleLesen(uebungTabelleSchreiben(klein)), klein);
    expect(() => uebungTabelleLesen('{"version":0}'), throwsFormatException);
  });

  test('Sammlung mit Tabelle = Sammlung ohne Tabelle', () {
    final ids = tabelle.keys.take(300).toList();
    final std = StandardDecks(const [
      StandardDeck('std:uebungen:a1:x:l1', 'Lektion 1', virtuell: true),
      StandardDeck('std:uebungen:b2:x:l1', 'Lektion 1', virtuell: true),
    ], {
      'std:uebungen:a1:x:l1': ids,
      'std:uebungen:b2:x:l1': ids,
    });
    expect(
        uebungenKatalogBerechnen(std: std, byId: byId, tabelle: tabelle)
            .eintraege,
        uebungenKatalogBerechnen(std: std, byId: byId).eintraege);
  });

  test('Leitner: Übungen nur gerechnet, wenn ihr Deck auf Wiederholung steht',
      () async {
    final wort = tabelle.keys.first;
    final art = tabelle[wort]!.first;
    final niveau = uebungNiveau(art, '${byId[wort]!['niveau']}');
    final std = StandardDecks([
      const StandardDeck('std:uebungen', 'Übungen'),
      StandardDeck('std:uebungen:$niveau', niveau, eltern: 'std:uebungen'),
    ], {
      'std:uebungen:$niveau': [wort],
    });
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    var tabelleGelesen = 0;
    final c = ProviderContainer(overrides: [
      databaseProvider.overrideWithValue(db),
      standardDecksProvider.overrideWith((ref) async => std),
      vokabIndexByIdProvider.overrideWith((ref) async => byId),
      festeUebungenProvider.overrideWith((ref) async => const {}),
      uebungTabelleProvider.overrideWith((ref) async {
        tabelleGelesen++;
        return tabelle;
      }),
    ]);
    addTearDown(c.dispose);
    await c.read(standardDecksEinrichtenProvider.future);
    const alle = (deckId: null, uebung: null);
    expect(await c.read(uebungenGesamtSitzungProvider(alle).future), isEmpty);
    expect(tabelleGelesen, 0, reason: 'alles Notizbuch ⇒ nichts zu rechnen');

    await LeitnerDao(db)
        .deckEinstellen('std:uebungen:$niveau', modus: deckModusWiederholen);
    await Future<void>.delayed(const Duration(milliseconds: 80));
    final karten = await c.read(uebungenGesamtSitzungProvider(alle).future);
    expect(karten, contains((uebung: art, wort: wort)));
  });
}
