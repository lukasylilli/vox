// L.1a (Entscheidung Lukas 2026-12-06): offiziell entfernte Karten-ids —
// die Liste ist gültig, keine dieser ids gibt es noch, jeder Ersatz existiert,
// und die App räumt sie aus Leitner, Decks, Mitgliedschaften und Notizen.
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vox/core/database/app_database.dart';
import 'package:vox/core/database/entfernte_karten.dart';
import 'package:vox/features/vokabular/data/vokab_index.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('die echte Liste ist gültig; ids weg, Ersatz da', () async {
    final roh = File(entfernteIdsAsset).readAsStringSync();
    final ids = entfernteIdsLesen(roh);
    expect(ids, isNotEmpty);
    final jetzt = await vokabIndexIdsHolen((pfad) async {
      final f = File(pfad);
      return f.existsSync() ? f.readAsStringSync() : null;
    });
    for (final id in ids) {
      expect(jetzt.contains(id), isFalse, reason: '$id gibt es noch');
    }
    for (final e in (jsonDecode(roh) as Map)['entfernt'] as List) {
      final ersatz = (e as Map)['ersatz'];
      if (ersatz is String) {
        expect(jetzt.contains(ersatz), isTrue, reason: 'Ersatz $ersatz fehlt');
      }
    }
  });

  test('kaputte Liste ⇒ laut', () {
    expect(() => entfernteIdsLesen('{}'), throwsFormatException);
    expect(
        () => entfernteIdsLesen(
            '{"entfernt":[{"id":"a","datum":"d","grund":"g"},'
            '{"id":"a","datum":"d","grund":"g"}]}'),
        throwsFormatException);
    expect(() => entfernteIdsLesen('{"entfernt":[{"id":"a"}]}'),
        throwsFormatException);
  });

  test('Bereinigung löscht nur die entfernten ids', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    SharedPreferences.setMockInitialValues({
      'vokab_user_notizen_v1': jsonEncode({
        'nomen_rat__alle': {'text': 'weg'},
        'verb_raten': {'text': 'bleibt'},
      }),
    });
    final prefs = await SharedPreferences.getInstance();
    for (final id in ['nomen_rat__alle', 'verb_raten']) {
      await db.into(db.leitnerFortschritt).insert(
          LeitnerFortschrittCompanion.insert(wortId: id, uebung: 'bedeutung'));
    }
    await db.into(db.decks).insert(DecksCompanion.insert(id: 'd', name: 'D'));
    for (final id in ['nomen_rat__alle', 'verb_raten']) {
      await db
          .into(db.deckWoerter)
          .insert(DeckWoerterCompanion.insert(deckId: 'd', wortId: id));
      await db.into(db.mitgliedschaften).insert(MitgliedschaftenCompanion.insert(
          art: 'listenwort', schluessel: 'd', wort: Value(id), drin: true,
          amMs: 1));
    }

    final n = await entfernteKartenBereinigen(db, {'nomen_rat__alle'},
        prefs: prefs);
    expect(n, 4);
    expect([for (final z in await db.select(db.leitnerFortschritt).get()) z.wortId],
        ['verb_raten']);
    expect([for (final z in await db.select(db.deckWoerter).get()) z.wortId],
        ['verb_raten']);
    expect([for (final z in await db.select(db.mitgliedschaften).get()) z.wort],
        ['verb_raten']);
    expect((jsonDecode(prefs.getString('vokab_user_notizen_v1')!) as Map).keys,
        ['verb_raten']);
    // Zweiter Lauf: nichts mehr zu tun.
    expect(await entfernteKartenBereinigen(db, {'nomen_rat__alle'}, prefs: prefs),
        0);
  });
}
