// FILE: test/grammatik_ordner_test.dart
// Wächter: Ordner des Bereichs Grammatik (Lukas 2026-12-25).
//   · jede Lektion liegt in jeder Ansicht in genau EINEM Ordner und ist nur
//     über Ordner erreichbar (nie «nächster Teil»);
//   · oben nur Suche und Filterknopf; die Ansicht wählt man auf der
//     Filterseite;
//   · Lektion ⇒ Startseite mit drei Knöpfen; der Text hat keinen.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vox/core/constants/app_routes.dart';
import 'package:vox/core/l10n/app_l10n.dart';
import 'package:vox/core/router/app_router.dart';
import 'package:vox/core/widgets/bereich_menue.dart';
import 'package:vox/features/grammatik/controllers/grammar_catalog_controller.dart';
import 'package:vox/features/grammatik/controllers/grammar_controller.dart';
import 'package:vox/features/grammatik/controllers/grammatik_lektion_controller.dart';
import 'package:vox/features/grammatik/models/grammar_catalog.dart';
import 'package:vox/features/grammatik/models/grammatik_lektion.dart';
import 'package:vox/features/grammatik/models/grammatik_ordner.dart';
import 'package:vox/features/grammatik/models/grammatik_uebung.dart';
import 'package:vox/features/grammatik/screens/grammatik_lektion_screen.dart';
import 'package:vox/features/wortschatz/controllers/word_controller.dart';

Map<String, dynamic> _lies(String pfad) =>
    jsonDecode(File(pfad).readAsStringSync()) as Map<String, dynamic>;

void main() {
  final katalog =
      GrammatikKatalog.fromJson(_lies('assets/data/grammatik_katalog.json'));

  /// Alle Lektionen unter [pfad], jede mit ihrem Weg.
  Map<String, List<List<String>>> wege(
      GrammatikAnsicht a, List<String> pfad) {
    final out = <String, List<List<String>>>{};
    final i = ordnerInhalt(katalog, a.ebenen, pfad);
    for (final e in i.lektionen) {
      (out[e.slug] ??= []).add(pfad);
    }
    for (final k in i.kinder) {
      final unter = wege(a, [...pfad, k.id]);
      expect(unter.length, k.anzahl, reason: '$a $pfad ${k.id}');
      expect(k.anzahl, greaterThan(0));
      for (final MapEntry(:key, :value) in unter.entries) {
        (out[key] ??= []).addAll(value);
      }
    }
    return out;
  }

  for (final a in GrammatikAnsicht.values.where((a) =>
      a.ebenen.isNotEmpty && a != GrammatikAnsicht.geruest)) {
    test('Ansicht ${a.name}: jede Lektion in genau einem Ordner', () {
      final w = wege(a, const []);
      expect(w.keys.toSet(), {for (final e in katalog.eintraege) e.slug});
      expect(w.values.every((l) => l.length == 1), isTrue);
    });
  }

  test('Grammatik › Verben › Reflexive Verben › A2 › Lektion 1', () {
    const ebenen = [OrdnerEbene.thema, OrdnerEbene.ordner, OrdnerEbene.niveau];
    expect(GrammatikAnsicht.thema.ebenen, ebenen);
    const pfad = ['verben', 'reflexive_verben'];
    expect(ordnerNamen(katalog, ebenen, [...pfad, 'a2']),
        ['Verben', 'Reflexive Verben', 'A2']);
    expect([for (final k in ordnerInhalt(katalog, ebenen, pfad).kinder) k.de],
        ['A2', 'B1', 'B2', 'C1']);
    final a2 = ordnerInhalt(katalog, ebenen, [...pfad, 'a2']).lektionen;
    expect([for (final e in a2) e.nummer], [1, 2, 3, 4]);
    expect(a2.first.slug, 'reflexive-verben');
    expect(ordnerInhalt(katalog, ebenen, ['gibtesnicht']).kinder, isEmpty);
  });

  test('Ordner im Katalog: gültiges Thema, eindeutig, keiner leer', () {
    final themen = {for (final t in katalog.themen) t.id};
    final ids = [for (final o in katalog.ordner) o.id];
    expect(ids.toSet().length, ids.length);
    for (final o in katalog.ordner) {
      expect(themen, contains(o.thema), reason: o.id);
      expect([o.de, o.fa, o.en], everyElement(isNotEmpty), reason: o.id);
    }
    expect({for (final e in katalog.eintraege) e.ordner}, ids.toSet());
  });

  for (final sprache in const ['fa', 'en']) {
    testWidgets('Ordner ⇒ Startseite ⇒ Text; Ansicht im Filter ($sprache)',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(390, 6000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final lektionen = <String, GrammatikLektion>{};
      final uebungen = <String, List<GrammatikUebung>>{};
      for (final pfad in grammatikContentFiles) {
        final d = _lies(pfad);
        for (final l in (d['lessons'] as List).cast<Map<String, dynamic>>()) {
          lektionen[l['slug'] as String] = GrammatikLektion.fromJson(l);
        }
        for (final e
            in (d['exercises'] as List).cast<Map<String, dynamic>>()) {
          final u = GrammatikUebung.ausJson(e)!;
          (uebungen[u.lektionSlug] ??= []).add(u);
        }
      }
      final router = GoRouter(
        initialLocation: AppRoutes.grammatik,
        routes: [
          for (final r in appRouter.configuration.routes)
            if (r is GoRoute && r.path == AppRoutes.grammatik) r,
        ],
      );
      await tester.pumpWidget(ProviderScope(
        overrides: [
          grammatikKatalogProvider.overrideWith((ref) => katalog),
          grammatikLektionenProvider.overrideWith((ref) => lektionen),
          grammatikUebungenProvider.overrideWith((ref) => uebungen),
          allWordsProvider.overrideWith((ref) => Stream.value(const [])),
          lessonsByLevelProvider.overrideWith((ref, _) => Stream.value(const [])),
        ],
        child: MaterialApp.router(
          locale: Locale(sprache),
          supportedLocales: AppL10n.supportedLocales,
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          routerConfig: router,
        ),
      ));
      await tester.pumpAndSettle();
      Future<void> tippen(String key) async {
        await tester.tap(find.byKey(ValueKey(key)));
        await tester.pumpAndSettle();
      }

      // Keine Ansicht-Knöpfe mehr über der Liste.
      expect(find.byType(ChoiceChip), findsNothing);
      // Standard seit 2026-12-29: der Lehrgang, Niveau › Teil › Kapitel.
      for (final o in const ['a2', 'verben_2', 'a29']) {
        await tippen('ordner_$o');
      }
      expect(find.text('A2 › Verben 2'), findsOneWidget);
      await tippen('lektion_reflexive-verben');
      expect(
          find.text('A2 › Verben 2 › Reflexive und reziproke Verben › '
              'Lektion 1'),
          findsOneWidget);
      expect(find.byType(BereichZeile), findsNWidgets(3));
      expect(find.byIcon(Icons.lock_outline_rounded), findsNothing);
      await tippen('lektion_start_grammatik');
      expect(find.byType(GrammatikLektionScreen), findsOneWidget);
      expect(find.byType(BereichZeile), findsNothing);

      // Ansicht wechseln: nur auf der Filterseite.
      router.go(AppRoutes.grammatik);
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.tune_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Niveau › Thema'));
      await tester.pumpAndSettle();
      await tippen('grammatik_filter_anzeigen');
      for (final o in const ['a2', 'verben', 'reflexive_verben']) {
        await tippen('ordner_$o');
      }
      expect(find.byKey(const ValueKey('lektion_reflexive-verben')),
          findsOneWidget);

      // Lektion eines Skript-Decks: eigene Übungen, nie ein leerer Knopf.
      router.go(AppRoutes.grammatikStart('redemittel-so-lernst-du'));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.lock_outline_rounded), findsNothing);
      // Alte Adresse führt weiter.
      router.go('/grammatik/katalog/niveau/b1');
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('ordner_verben')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
