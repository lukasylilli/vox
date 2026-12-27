// FILE: test/uebung_themen_test.dart
// PHASE: Struktur Grammatik/Übungen, Stufe 3 «تمرین دک‌ها: موضوع و پوشه»
//        (docs/zukunft/STRUKTUR_GRAMMATIK_UEBUNGEN.md)
//
// Wächter an den ECHTEN Daten — Thema und Ordner jeder Deck-Übung:
//   · jede Übungsart steht in [uebungArtThemen], jedes Thema gibt es im
//     Katalog, jede Übung der Sammlung hat mindestens ein Thema;
//   · Thema = was die Übung übt (nicht das andere Deck der Karte);
//   · die gefragte Zeit steht wirklich in der Aufgabe;
//   · ein Thema verrät nie die Antwort (Welcher Kasus? Welche Gruppe?);
//   · Deck + sein Thema findet Übungen; jede Deck-Übung liegt in genau dem
//     Ordner ihres Decks: Niveau › Auswendiglernen › Deck › Lektion.
import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vox/core/database/app_database.dart';
import 'package:vox/features/grammatik/models/grammar_catalog.dart';
import 'package:vox/features/leitner/controllers/leitner_controller.dart';
import 'package:vox/features/leitner/data/uebung_fragen.dart';
import 'package:vox/features/pruefungen/controllers/uebungen_controller.dart';
import 'package:vox/features/pruefungen/data/uebung_einordnung.dart';
import 'package:vox/features/pruefungen/data/uebung_themen.dart';
import 'package:vox/features/pruefungen/data/uebungen_katalog.dart';
import 'package:vox/features/vokabular/controllers/vokabular_controller.dart';
import 'package:vox/features/wortschatz/controllers/word_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final katalog = GrammatikKatalog.fromJson(
      jsonDecode(File('assets/data/grammatik_katalog.json').readAsStringSync())
          as Map<String, dynamic>);
  final alleThemen = {for (final s in katalog.schlagwoerter) s.id};

  late AppDatabase db;
  late ProviderContainer c;
  late UebungenKatalog k;
  late UebungenOrdner o;
  late Map<String, Map<String, dynamic>> byId;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase.forTesting(NativeDatabase.memory());
    c = ProviderContainer(
        overrides: [databaseProvider.overrideWithValue(db)]);
    byId = await c.read(vokabIndexByIdProvider.future);
    k = await c.read(uebungenKatalogProvider.future);
    o = await c.read(uebungenOrdnerProvider.future);
  });
  tearDownAll(() async {
    c.dispose();
    await db.close();
  });

  UebungEintrag eintrag(String wort, String uebung) =>
      k.eintraege.firstWhere((e) => e.wortId == wort && e.uebung == uebung);

  test('jede Übungsart ist eingeordnet, nur echte Themen', () {
    // «fest» = Grammatik und Quiz: Thema aus dem Grammatik-Katalog.
    expect(uebungArtThemen.keys.toSet(), {...uebungenNeu}..remove(uebungFest));
    for (final MapEntry(:key, :value) in uebungArtThemen.entries) {
      expect(alleThemen, containsAll(value), reason: key);
    }
    expect(uebungArtThemen.keys, containsAll(uebungenThemaAusFrage.keys));
  });

  test('jede Übung der Sammlung hat ein Thema', () {
    final ohne = <String>{
      for (final e in k.eintraege)
        if (k.themenVon(e).isEmpty) '${e.uebung} · ${e.schluessel}',
    };
    expect(ohne, isEmpty);
    expect(alleThemen, containsAll({
      for (final e in k.eintraege) ...k.themenVon(e),
    }));
  });

  test('Thema = was geübt wird, nicht das andere Deck der Karte', () {
    // helfen: Deck Dativ/Akkusativ UND Unregelmäßige Verben.
    expect(k.themenVon(eintrag('verb_helfen', 'unregelm_hilfsverb')),
        {'unregelmaessig', 'perfekt'});
    expect(k.themenVon(eintrag('verb_helfen', 'kasus_pronomen')),
        {'pronomen', 'dativ'});
    expect(k.themenVon(eintrag('verb_schenken', 'da_begleiter')),
        {'artikel', 'dativ', 'akkusativ'});
  });

  test('die gefragte Zeit steht in der Aufgabe', () async {
    final tabelle = await c.read(uebungFrageThemenProvider.future);
    expect(tabelle, isNotEmpty);
    var i = 0;
    const zeiten = {
      'praesens': 'Präsens',
      'praeteritum': 'Präteritum',
      'perfekt': 'Perfekt',
      'plusquamperfekt': 'Plusquamperfekt',
      'futur': 'Futur',
    };
    final gesehen = <String>{};
    for (final MapEntry(key: id, value: arten) in tabelle.entries) {
      for (final MapEntry(key: u, value: themen) in arten.entries) {
        gesehen.addAll(themen);
        if (i++ % 11 != 0) continue;
        final q = uebungKarte(u, byId[id]!, byId)!;
        expect(uebungThemenAusFrage(u, q), themen.toSet(), reason: '$u · $id');
        for (final t in themen.where(zeiten.containsKey)) {
          expect('${q.frage} ${q.hinweis?['en']}', contains(zeiten[t]),
              reason: '$u · $id');
        }
      }
    }
    expect(gesehen, containsAll([...zeiten.keys, 'imperativ', 'infinitiv',
        'nebensatz', 'modalverben', 'konjunktiv_1', 'konjunktiv_2']));
  });

  test('das Thema verrät nie die Antwort', () {
    // Kasusfragen: alle Kasus, die zur Wahl stehen — bei jeder Karte.
    for (final u in const [
      'kasus_typ', 'da_rolle', 'praep_kasus', 'refl_kasus', 'zv_kasus', //
      'konn_kasus',
    ]) {
      final kasus = {
        for (final e in k.eintraege)
          if (e.uebung == u)
            (k.themenVon(e).intersection(
                    const {'nominativ', 'akkusativ', 'dativ', 'genitiv'})
                  .toList()
                  ..sort())
                .join(' '),
      };
      expect(kasus.length, 1, reason: '$u: $kasus');
    }
    for (final e in k.eintraege) {
      if (e.uebung == 'konn_gruppe') {
        expect(k.themenVon(e), {'konnektoren'}, reason: e.wortId);
      } else if (e.uebung == 'konn_stellung') {
        expect(k.themenVon(e), {'konnektoren', 'satzbau'}, reason: e.wortId);
      }
    }
  });

  test('Deck und sein Thema finden Übungen', () {
    for (final d in katalog.decks) {
      for (final t in d.schlagwoerter) {
        final wort = uebungenFiltern(k,
                UebungenFilter(bereiche: {bereichDeck(d.id)}, themen: {t}))
            .where((e) => !e.istGrammatik);
        expect(wort, isNotEmpty, reason: '${d.id} · $t');
      }
    }
    // Zeiten und Satzbau quer durch die Decks (Lukas: «موضوع … مثلا داتیو»).
    for (final t in const [
      'dativ', 'akkusativ', 'perfekt', 'praeteritum', 'praesens', 'satzbau', //
      'artikel', 'pronomen', 'adjektive', 'imperativ', 'konjunktiv_2',
      'konjunktiv_1', 'nebensatz', 'grund_folge', 'gegensatz', 'bedingung',
      'praepositionen',
    ]) {
      expect(
          uebungenFiltern(k, UebungenFilter(themen: {t}))
              .any((e) => !e.istFest),
          isTrue,
          reason: t);
    }
  });

  test('jede Deck-Übung liegt im Ordner jedes ihrer Decks', () {
    final je = <String, Set<String>>{}; // Deck|Niveau → Schlüssel im Ordner
    var geprueft = 0;
    for (final e in k.eintraege) {
      if (e.istGrammatik) continue;
      for (final d in k.decksVon(e)) {
        final id = 'std:uebungen:${e.niveau}:$d';
        final ordner = o.deck(id);
        expect(ordner, isNotNull, reason: '$id · ${e.schluessel}');
        final drin = je[id] ??= () {
          expect([for (final x in o.pfad(id)) x.name].take(2),
              [e.niveau.toUpperCase(), 'Auswendiglernen'], reason: id);
          return {
            for (final x in o.uebungen(id)) '${x.schluessel}|${x.uebung}',
          };
        }();
        expect(drin.contains('${e.schluessel}|${e.uebung}'), isTrue,
            reason: '$id · ${e.schluessel} · ${e.uebung}');
        geprueft++;
      }
    }
    expect(geprueft, greaterThan(40000));
    // Im Deck-Ordner nur Lektionen (oder Quiz-Lektionen), nie lose Übungen.
    for (final id in je.keys) {
      expect(o.kinder(id), isNotEmpty, reason: id);
    }
  });
}
