// FILE: test/grammatik_lektionen_test.dart
// PHASE: فاز LAUNCH L.2c / فاز G G3–G6 (2026-09-16)
// PURPOSE: Alle 473 Kern-Lektionen sind da (84 aus der Quelle + «Adjektive als Nomen», 2026-11-15, + «Modalverben – Vertiefung», 2026-12-15, + 8 zu Dativ/Akkusativ 9 zu Reflexivverben, 7 zu trennbaren Verben, 2026-12-25, … + 4 zum Artikel, 2026-12-27), erreichbar und darstellbar.
//
// Wächter:
//   · jede Datei in assets/data/grammatik/ wird geladen (grammatikContentFiles)
//   · jede Lektion hat einen Katalog-Eintrag — und jeder Katalog-Eintrag, der
//     auf /grammatik/lektion/<slug> zeigt, hat eine Lektion (kein Link ins Leere)
//   · jede Tabelle ist darstellbar (sonst stürzt DataTable ab)
//   · Titel, Erklärungen und Beispiele sind dreisprachig (فاز L3)
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vox/core/l10n/app_l10n.dart';
import 'package:vox/core/widgets/vox_button.dart';
import 'package:vox/features/grammatik/controllers/grammatik_lektion_controller.dart';
import 'package:vox/features/grammatik/models/grammatik_lektion.dart';
import 'package:vox/features/grammatik/models/grammatik_uebung.dart';
import 'package:vox/features/grammatik/screens/grammatik_lektion_screen.dart';

Map<String, dynamic> lies(String pfad) =>
    jsonDecode(File(pfad).readAsStringSync()) as Map<String, dynamic>;

void main() {
  final lektionen = <String, GrammatikLektion>{};
  final rohe = <Map<String, dynamic>>[];
  for (final pfad in grammatikContentFiles) {
    for (final l in (lies(pfad)['lessons'] as List)) {
      final roh = l as Map<String, dynamic>;
      rohe.add(roh);
      lektionen[roh['slug'] as String] = GrammatikLektion.fromJson(roh);
    }
  }
  // G7a: Übungen je Lektion (die Lektionsseite zeigt dafür einen Knopf)
  final uebungen = <String, List<GrammatikUebung>>{};
  for (final pfad in grammatikContentFiles) {
    for (final e in (lies(pfad)['exercises'] as List)) {
      final u = GrammatikUebung.ausJson(e as Map<String, dynamic>);
      if (u != null) (uebungen[u.lektionSlug] ??= []).add(u);
    }
  }
  final katalog = {
    for (final e in (lies('assets/data/grammatik_katalog.json')['eintraege']
        as List))
      (e as Map<String, dynamic>)['slug'] as String: e,
  };

  test('jede Content-Datei wird geladen', () {
    final dateien = Directory('assets/data/grammatik')
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.json'))
        .map((f) => f.path.replaceAll('\\', '/'))
        .toSet();
    expect(grammatikContentFiles.toSet(), dateien);
  });

  test('jede verwandte Lektion gibt es wirklich', () {
    final slugs = {for (final l in rohe) l['slug']};
    for (final l in rohe) {
      for (final r in l['relatedSlugs'] as List? ?? const []) {
        expect(slugs, contains(r), reason: '${l['slug']} → $r');
      }
    }
  });

  test('473 Kern-Lektionen, keine doppelt', () {
    expect(rohe.length, 473);
    expect(lektionen.length, 473);
  });

  test('Lektionen und Katalog passen zusammen', () {
    for (final slug in lektionen.keys) {
      expect(katalog.containsKey(slug), isTrue, reason: '$slug fehlt im Katalog');
      expect(katalog[slug]!['route'], isNotNull, reason: '$slug ist nicht erreichbar');
    }
    for (final e in katalog.values) {
      final route = e['route'] as String?;
      if (route != null && route.startsWith('/grammatik/lektion/')) {
        final slug = route.substring('/grammatik/lektion/'.length);
        expect(lektionen.containsKey(slug), isTrue,
            reason: '${e['slug']} zeigt auf eine fehlende Lektion');
      }
    }
  });

  test('jede Tabelle ist darstellbar', () {
    for (final l in lektionen.values) {
      for (final t in l.tables) {
        expect(t.istStimmig, isTrue, reason: '${l.slug}: ${t.titleDe}');
      }
    }
  });

  test('zwei Schreibweisen der Spalten werden gleich dargestellt', () {
    final ohne = GrammatikTable.fromJson({
      'columns': ['Form'],
      'rows': [
        {'rowLabel': 'ich', 'cells': ['bin']},
      ],
    });
    expect(ohne.columns, ['', 'Form']);
    expect(ohne.istStimmig, isTrue);
    final mit = GrammatikTable.fromJson({
      'columns': ['Person', 'Endung'],
      'rows': [
        {'rowLabel': 'ich', 'cells': ['-e']},
      ],
    });
    expect(mit.columns, ['Person', 'Endung']);
    expect(mit.istStimmig, isTrue);
  });

  test('alles dreisprachig (DE/FA/EN)', () {
    for (final l in lektionen.values) {
      final felder = <String>[
        l.titleDe, l.titleFa, l.titleEn,
        for (final b in l.explanationBlocks) ...[
          b.bodyDe,
          for (final t in b.teile)
            if (t.istListe)
              for (final a in t.analyse) ...[a.de, a.fa, a.en]
            else if (t.richtig != false) ...[t.fa, t.en],
        ],
        for (final e in l.examples) ...[e.german, e.meaningFa, e.meaningEn],
        for (final t in l.tables) ...[t.titleDe, t.titleFa, t.titleEn],
      ];
      expect(felder.every((f) => f.trim().isNotEmpty), isTrue,
          reason: '${l.slug}: leeres Textfeld');
    }
  });

  test('flüssige Übersetzung: eigene Zeile, Übungen nehmen sie', () {
    final alle = [for (final l in lektionen.values) ...l.examples];
    final beide = alle.where((e) => e.meaningFaFluessig != null).toList();
    expect(beide.length, greaterThanOrEqualTo(264));
    for (final e in beide) {
      expect(e.meaningFaFluessig!.trim(), isNotEmpty, reason: e.german);
      expect(e.meaningFaFluessig, isNot(e.meaningFa), reason: e.german);
      expect(e.uebungFa, e.meaningFaFluessig);
    }
    for (final e in alle.where((e) => e.meaningFaFluessig == null)) {
      expect(e.uebungFa, e.meaningFa);
    }
  });

  // Jede Lektion wirklich zeichnen — in beiden Sprachen. Genau hier stürzte
  // vorher „verb-sein" ab. Die Fläche ist sehr hoch, damit die Liste ALLE
  // Tabellen und Beispiele baut (ListView baut sonst nur Sichtbares).
  for (final sprache in const ['en', 'fa']) {
    testWidgets('alle 110 Lektionen zeichnen ohne Fehler ($sprache)',
        (tester) async {
      tester.view.physicalSize = const Size(1400, 60000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      for (final lek in lektionen.values) {
        await tester.pumpWidget(ProviderScope(
          key: ValueKey('${lek.slug}-$sprache'),
          overrides: [
            grammatikLektionenProvider.overrideWith((ref) async => lektionen),
            grammatikUebungenProvider.overrideWith((ref) async => uebungen),
          ],
          child: MaterialApp(
            locale: Locale(sprache),
            supportedLocales: AppL10n.supportedLocales,
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: GrammatikLektionScreen(slug: lek.slug),
          ),
        ));
        await tester.pump();
        await tester.pump();
        expect(tester.takeException(), isNull, reason: lek.slug);
        expect(find.text(lek.titleDe), findsWidgets, reason: lek.slug);
        expect(find.byType(DataTable), findsNWidgets(lek.tables.length),
            reason: '${lek.slug}: jede Tabelle wird gezeichnet');
        // Alte wörtliche Übersetzung bleibt, die flüssige steht mit eigenem
        // Titel darunter (Lukas 2026-12-28); nur auf Persisch.
        final beide = [
          for (final e in lek.examples)
            if (e.meaningFaFluessig != null) e,
        ];
        final n = sprache == 'fa' ? beide.length : 0;
        expect(find.text('ترجمه واژه‌به‌واژه'), findsNWidgets(n),
            reason: lek.slug);
        expect(find.text('ترجمه روان'), findsNWidgets(n), reason: lek.slug);
        final quelle = uebungen[lek.slug]?.length ?? 0;
        expect(quelle, greaterThan(0), reason: '${lek.slug}: keine Übungen');
        // G7c: + je Beispielsatz eine erzeugte Übung
        // (ganze Mustertexte sind zum Lesen, keine Übung).
        final saetze =
            lek.examples.where((e) => !e.german.contains('\n')).length;
        expect(uebungenProDurchgang(lek, quelle) - quelle,
            saetze,
            reason: lek.slug);
        // Übung und Prüfung stehen auf der Startseite davor (Lukas
        // 2026-12-25), nie im Text: grammatik_ordner_test.dart.
        // Einzig erlaubt: der Knopf für die deutsche Erklärung (Lukas
        // 2026-12-26).
        expect(
            [
              for (final b in tester.widgetList<VoxButton>(
                  find.byType(VoxButton)))
                if (b.label !=
                    (sprache == 'fa'
                        ? 'نمایش توضیح به آلمانی'
                        : 'Show the explanation in German'))
                  b.label,
            ],
            isEmpty, reason: lek.slug);
      }
    });
  }
}
