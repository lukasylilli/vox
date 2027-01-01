// FILE: test/eine_quelle_test.dart
// PURPOSE: Feste Regel Lukas 2026-12-25 (docs/REGELN.md 3.11): eine
//          Grammatik, eine Übung, eine Prüfung gibt es genau EINMAL — eine
//          Datenquelle, ein Code. Alle Orte der App zeigen dasselbe; wird
//          die Quelle geändert oder erweitert, ändern sich alle Orte von
//          selbst.
//
//   · Probe an den echten Daten: eine Übung ändern und eine neue dazulegen
//     ⇒ Prüfungen › Übungen, Übungs-Knopf des Decks, Leitner-Ordner und
//     Lektionsende zeigen beides, ohne weitere Änderung;
//   · eine Lektion umbenennen ⇒ Grammatik, Deck und Ordner;
//   · Prüfung: Prüfungen und Deck öffnen dieselbe Adresse;
//   · Code: jede Datei wird an einer Stelle geladen, jede Ansicht an einer
//     Stelle gebaut; keine doppelten Übungen.
import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vox/core/constants/app_routes.dart';
import 'package:vox/core/database/app_database.dart';
import 'package:vox/features/auswendiglernen/data/auswendig_decks.dart';
import 'package:vox/features/grammatik/controllers/grammar_catalog_controller.dart';
import 'package:vox/features/grammatik/controllers/grammatik_lektion_controller.dart';
import 'package:vox/features/grammatik/controllers/grammatik_pruefung_controller.dart';
import 'package:vox/features/grammatik/models/grammar_catalog.dart';
import 'package:vox/features/grammatik/models/grammatik_uebung.dart';
import 'package:vox/features/grammatik/screens/grammatik_lektion_screen.dart'
    show uebungenProDurchgang;
import 'package:vox/features/leitner/controllers/leitner_controller.dart';
import 'package:vox/features/leitner/data/uebung_fragen.dart' show uebungFest;
import 'package:vox/features/leitner/screens/uebung_sitzung_screen.dart'
    show uebungKarteFuer;
import 'package:vox/features/pruefungen/controllers/feste_uebungen_controller.dart';
import 'package:vox/features/pruefungen/controllers/uebungen_controller.dart';
import 'package:vox/features/pruefungen/data/uebungen_katalog.dart';
import 'package:vox/features/wortschatz/controllers/word_controller.dart';

const _slug = 'trennbar-perfekt';
const _deck = 'trennbare_untrennbare_verben';
const _neuerSatz = 'Ich habe den ganzen Tag ___.';

GrammatikUebung _uebung(String id) => GrammatikUebung.ausJson({
      'id': id,
      'lessonSlug': _slug,
      'type': 'fillBlank',
      'promptDE': 'Ergänze.',
      'promptFA': 'کامل کن.',
      'promptEN': 'Complete.',
      'payload': {
        'type': 'fillBlank',
        'sentenceWithBlank': _neuerSatz,
        'correctAnswer': 'aufgeräumt',
        'alternatives': ['geaufräumt', 'aufräumt'],
      },
      'explanationAfterAnswerDE': 'x',
      'erklaerung': [
        {'fa': 'x', 'en': 'x'}
      ],
    })!;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Übung ändern/ergänzen, Lektion umbenennen ⇒ alle Orte zeigen es',
      () async {
    SharedPreferences.setMockInitialValues({});
    final katalogRoh = jsonDecode(
            File('assets/data/grammatik_katalog.json').readAsStringSync())
        as Map<String, dynamic>;
    final quelle = ProviderContainer();
    final original = await quelle.read(grammatikUebungenProvider.future);
    quelle.dispose();
    final alt = original[_slug]!.first;

    // Die eine Änderung an der einen Quelle.
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    final c = ProviderContainer(overrides: [
      databaseProvider.overrideWithValue(db),
      grammatikUebungenProvider.overrideWith((ref) => {
            ...original,
            _slug: [
              _uebung(alt.id),
              ...original[_slug]!.skip(1),
              _uebung('ganz-neu'),
            ],
          }),
      grammatikKatalogProvider
          .overrideWith((ref) => GrammatikKatalog.fromJson(katalogRoh)),
    ]);
    addTearDown(() async {
      c.dispose();
      await db.close();
    });

    final fest = await c.read(festeUebungenProvider.future);
    final k = await c.read(uebungenKatalogProvider.future);
    final ordner = await c.read(uebungenOrdnerProvider.future);
    final std = await c.read(standardDecksProvider.future);
    final lek = (await c.read(grammatikLektionProvider(_slug).future))!;
    final ort = (await c.read(grammatikKatalogProvider.future))
        .eintraege
        .firstWhere((e) => e.slug == _slug);
    final ordnerId = 'std:uebungen:${ort.niveau}:grammatik:$_slug';

    for (final id in [alt.id, 'ganz-neu']) {
      final key = '$_slug/$id';
      bool da(Iterable<UebungEintrag> l) => l.any((e) => e.schluessel == key);
      // 1 Prüfungen › Übungen (Sammlung und Ordner)
      expect(da(k.eintraege), isTrue, reason: 'Sammlung $id');
      expect(da(ordner.uebungen(ordnerId)), isTrue, reason: 'Ordner $id');
      // 2 Übungs-Knopf des Decks
      expect(
          da(uebungenFiltern(
              k, const UebungenFilter(bereiche: {'deck:$_deck'}))),
          isTrue,
          reason: 'Deck $id');
      // 3 Ende der Lektion (Link auf genau diese Lektion)
      final lektion =
          uebungenFiltern(k, const UebungenFilter(grammatik: {_slug}));
      expect(da(lektion), isTrue, reason: 'Lektion $id');
      expect(lektion.length,
          uebungenProDurchgang(lek, original[_slug]!.length + 1));
      // 4 Leitner
      expect(std.woerter[ordnerId], contains(key), reason: 'Leitner $id');
      // Überall dieselbe Frage mit dem neuen Text.
      final frage = uebungKarteFuer(uebungFest, key, const {}, fest)!;
      expect(frage.fest!.satz, _neuerSatz);
      // 5 Grammatikprüfung der Lektion (Liste und Lektionsende: eine Adresse).
      final pr = (await c.read(grammatikPruefungenProvider.future))[_slug]!;
      expect(pr.fragen.where((u) => u.schluessel == key).single.satz,
          _neuerSatz);
      // … genau die Übungen dieser Lektion, nicht mehr.
      expect(pr.fragen.map((u) => u.schluessel).toSet(),
          lektion.map((e) => e.schluessel).toSet());
    }
    // Name der Lektion: eine Quelle für Ordner und Leitner.
    final deckName = std.decks.firstWhere((d) => d.id == ordnerId).name;
    expect(deckName, 'Lektion ${ort.nummer} · ${lek.titleDe}');
    expect(ordner.deck(ordnerId)!.name, deckName);
  });

  // Lukas, 2027-01-01: neue Inhalte erscheinen von selbst in Grammatik,
  // Prüfungen und den passenden Decks — für JEDE Lektion, nicht nur die Probe.
  test('jede Lektion mit allen Übungen: Prüfungen, Leitner, Prüfung, Decks',
      () async {
    SharedPreferences.setMockInitialValues({});
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    final c =
        ProviderContainer(overrides: [databaseProvider.overrideWithValue(db)]);
    addTearDown(() async {
      c.dispose();
      await db.close();
    });
    final quelle = await c.read(grammatikUebungenProvider.future);
    final katalog = await c.read(grammatikKatalogProvider.future);
    final ordner = await c.read(uebungenOrdnerProvider.future);
    final k = await c.read(uebungenKatalogProvider.future);
    final std = await c.read(standardDecksProvider.future);
    final pruefungen = await c.read(grammatikPruefungenProvider.future);
    final jeDeck = {
      for (final d in katalog.decks)
        d.id: {
          for (final u in uebungenFiltern(
              k, UebungenFilter(bereiche: {'deck:${d.id}'})))
            u.schluessel,
        },
    };
    final slugs = {for (final e in katalog.eintraege) e.slug};
    expect(quelle.keys.toSet().difference(slugs), isEmpty);
    for (final e in katalog.eintraege) {
      final soll = {
        for (final u in quelle[e.slug] ?? const <GrammatikUebung>[])
          u.schluessel,
      };
      if (soll.isEmpty) continue;
      final id = 'std:uebungen:${e.niveau}:grammatik:${e.slug}';
      final inOrdner = {for (final u in ordner.uebungen(id)) u.schluessel};
      expect(soll.difference(inOrdner), isEmpty, reason: 'Ordner ${e.slug}');
      expect(soll.difference({...?std.woerter[id]}), isEmpty,
          reason: 'Leitner ${e.slug}');
      expect(
          soll.difference(
              {for (final f in pruefungen[e.slug]!.fragen) f.schluessel}),
          isEmpty,
          reason: 'Prüfung ${e.slug}');
      for (final d in e.decks) {
        expect(soll.difference(jeDeck[d]!), isEmpty,
            reason: 'Deck $d: ${e.slug}');
      }
    }
  });

  test('Katalog und Lektion nennen dasselbe (Titel)', () {
    final titel = {
      for (final f in grammatikContentFiles)
        for (final l in (jsonDecode(File(f).readAsStringSync())
            as Map)['lessons'] as List)
          (l as Map)['slug']: [l['titleDE'], l['titleFA'], l['titleEN']],
    };
    final katalog = GrammatikKatalog.fromJson(
        jsonDecode(File('assets/data/grammatik_katalog.json').readAsStringSync())
            as Map<String, dynamic>);
    for (final e in katalog.eintraege) {
      if (titel[e.slug] case final t?) {
        expect([e.de, e.fa, e.en], t, reason: e.slug);
      }
    }
  });

  test('keine Übung doppelt', () {
    final gesehen = <String, String>{};
    for (final f in grammatikContentFiles) {
      for (final e in (jsonDecode(File(f).readAsStringSync())
          as Map)['exercises'] as List) {
        final inhalt = jsonEncode([(e as Map)['promptDE'], e['payload']]);
        final name = '${e['lessonSlug']}/${e['id']}';
        expect(gesehen[inhalt], isNull, reason: '$name = ${gesehen[inhalt]}');
        gesehen[inhalt] = name;
      }
    }
  });

  group('Code', () {
    final lib = {
      for (final f in Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart')))
        f.path.replaceAll('\\', '/'): f
            .readAsLinesSync()
            .where((z) => !z.trimLeft().startsWith('//'))
            .join('\n'),
    };
    List<String> wo(Pattern p) => [
          for (final MapEntry(:key, :value) in lib.entries)
            if (value.contains(p)) key,
        ];

    test('jede Grammatik-Datei wird an genau einer Stelle geladen', () {
      final dateien = [
        for (final f in Directory('assets/data')
            .listSync(recursive: true)
            .whereType<File>())
          f.path.replaceAll('\\', '/'),
      ].where((p) =>
          p.startsWith('assets/data/grammatik/') || p.endsWith('_grammar.json'));
      // Rohe Quellen, deren Inhalt jetzt in den Lektionen steht: nie geladen.
      const nurQuelle = {
        'assets/data/dativ_akkusativ_grammar.json',
        'assets/data/reflexiv_grammar.json',
        'assets/data/trennbar_grammar.json',
        'assets/data/unregelm_verb_grammar.json',
        'assets/data/modalverben_grammar.json',
        'assets/data/positionsverben_grammar.json',
        'assets/data/verb_praep_grammar.json',
        'assets/data/konnektoren_grammar.json',
        'assets/data/nvv_grammar.json',
        'assets/data/redemittel_goethe_b2_grammar.json',
        'assets/data/redemittel_1010_grammar.json',
        'assets/data/redemittel_oesd_c1_grammar.json',
        'assets/data/redemittel_oesd_b2_grammar.json',
      };
      for (final d in dateien) {
        expect(wo(d), hasLength(nurQuelle.contains(d) ? 0 : 1), reason: d);
      }
    });

    test('jede Ansicht wird an einer Stelle gebaut', () {
      const router = 'lib/core/router/app_router.dart';
      // Lektion, Deck-Prüfung: nur über die eine Adresse.
      for (final s in const [
        'GrammatikLektionScreen(',
        'LektionenScreen(',
        'LektionsPruefungScreen(',
        'GrammatikPruefungenScreen(',
        'GrammatikPruefungScreen(',
      ]) {
        expect(
            [
              for (final p in wo(RegExp('(?<!class |const )\\b${RegExp.escape(s)}')))
                if (!lib[p]!.contains('class ${s.replaceAll('(', '')} ')) p,
            ].where((p) => p != router),
            isEmpty,
            reason: s);
      }
      // Eine feste Übung zeichnet nur UebungKarte: in der gemeinsamen
      // Ansicht (Leitner + Prüfungen) und im Niveau-Test.
      expect(wo(RegExp(r'\bUebungKarte\(')).toSet(), {
        'lib/features/grammatik/widgets/uebung_karte.dart',
        'lib/features/grammatik/widgets/uebungs_sitzung.dart',
        'lib/features/grammatik/screens/grammatik_pruefung_screen.dart',
        'lib/features/leitner/screens/uebung_sitzung_screen.dart',
      });
      // Zeit, Abbruch, Ergebnis: ein Ablauf für alle Prüfungen mit Uhr.
      expect(wo(RegExp(r'\bPruefungsAblauf\(')).toSet(), {
        'lib/features/pruefungen/widgets/pruefungs_ablauf.dart',
        'lib/features/leitner/screens/lektion_pruefung_screen.dart',
        'lib/features/grammatik/screens/grammatik_pruefung_screen.dart',
      });
      expect(wo(RegExp(r'\bUebungFrageAnsicht\(')).toSet(), {
        'lib/features/leitner/screens/leitner_review_screen.dart',
        'lib/features/leitner/screens/uebung_sitzung_screen.dart',
        'lib/features/pruefungen/screens/uebungen_sitzung_screen.dart',
      });
    });

    // Kleine Quiz IN einer Grammatik-Seite stehen sonst nirgends. Jedes Deck
    // verliert seines, wenn seine Grammatik Lektionen bekommt (Stufe 2) —
    // die Liste darf nur kürzer werden.
    test('kein Mini-Quiz mehr nur in einer Grammatik-Seite', () {
      final mit = <String>{};
      for (final f in Directory('assets/data').listSync().whereType<File>()) {
        final p = f.path.replaceAll('\\', '/');
        if (!p.endsWith('_grammar.json') || wo(p).isEmpty) continue;
        if (f.readAsStringSync().contains('"quiz"')) mit.add(p.split('/').last);
      }
      expect(mit, isEmpty);
    });
  });

  test('Prüfung: Deck und Prüfungen öffnen dieselbe Adresse', () {
    final seite = File(
            'lib/features/pruefungen/screens/pruefungen_pruefung_screen.dart')
        .readAsStringSync();
    expect(seite, contains('AppRoutes.lektionen(b.deckId)'));
    for (final d in [...lernDecks, ...pruefungsDecks]) {
      if (!d.lektionen) continue;
      expect(d.pruefung, AppRoutes.lektionen('std:buch:${d.thema}'));
    }
  });
}
