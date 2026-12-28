// FILE: test/grammatik_symbole_test.dart
// PURPOSE: Wortsymbole in den Lektionen (docs/zukunft/SYMBOLE.md, Stufe 4):
//   · jeder Code ist lesbar und hat eine Erklärung in der Anleitung;
//   · das Wort steht wirklich im Satz (bei Übungen: in der Übung);
//   · Artikel, Kasus und Genus passen zusammen; Genus wie in der Wortkarte;
//   · jede Lektion der Themen, die Lukas genannt hat, zeigt Symbole in
//     Erklärung, Beispiel und Übung — eine neue Lektion ohne sie fällt durch;
//   · Übung: Symbole erst nach der Antwort; Antippen öffnet die Anleitung.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:vox/core/grammatikon/grammatikon_katalog.dart';
import 'package:vox/core/grammatikon/grammatikon_painter.dart';
import 'package:vox/features/grammatik/models/grammatik_uebung.dart';
import 'package:vox/features/grammatik/widgets/satz_symbole.dart';
import 'package:vox/features/grammatik/widgets/uebung_karte.dart';

const _ordner = 'assets/data/grammatik';

/// Ordner, deren Thema kein Wortsymbol ist (Satzbau, feste Wendungen,
/// Redemittel): SYMBOLE.md Punkt 7. Jeder andere Ordner MUSS Symbole haben.
const _ohneOrdner = {
  'reflexive_verben', 'infinitiv_zu', 'satzarten_fragen', 'negation', //
  'attribute_angaben', 'nvv', 'redemittel_1010', 'redemittel_goethe_b2',
  'redemittel_oesd_b2', 'redemittel_oesd_c1',
};

/// Einzelne Lektion: nur «es» ohne Bezug, kein Genus zu zeigen.
const _ohneLektion = {'pronomen-es-genauer'};

/// Themen aus SYMBOLE.md Punkt 6: Symbole in Erklärung, Beispiel UND Übung.
const _ueberall = {
  'adjektivdeklination', 'steigerung', 'nomen_deklination', 'wortbildung', //
  'grund_folge', 'praesens', 'perfekt', 'praeteritum', 'plusquamperfekt',
  'futur', 'zeiten_ueberblick', 'konjunktiv_1', 'konjunktiv_2', 'imperativ',
  'kasus', 'nominativ_akkusativ', 'dativ', 'wechselpraepositionen',
  'praepositionen_kasus',
};

bool _hat(Object? j) => switch (j) {
      Map() => j.containsKey('symbole') || j.values.any(_hat),
      List() => j.any(_hat),
      _ => false,
    };

/// (Ort, Texte, Symbole) aller Sätze einer Lektion.
Iterable<(String, String, List<String>)> _alle(Object? j, String ort) sync* {
  if (j is Map) {
    if (j['symbole'] case final List s) {
      yield (ort, jsonEncode(j), s.cast<String>());
    }
    for (final MapEntry(:key, :value) in j.entries) {
      yield* _alle(value, ort.isEmpty ? '$key' : ort);
    }
  } else if (j is List) {
    for (final v in j) {
      final name = v is Map ? (v['slug'] ?? v['lessonSlug']) as String? : null;
      yield* _alle(v, name ?? ort);
    }
  }
}

final _saetze = [
  for (final f in Directory(_ordner).listSync(recursive: true).whereType<File>())
    if (f.path.endsWith('.json'))
      ..._alle(jsonDecode(f.readAsStringSync()), f.path),
];

const _bestimmt = {
  'mN': 'der', 'fN': 'die', 'nN': 'das', 'pN': 'die', //
  'mA': 'den', 'fA': 'die', 'nA': 'das', 'pA': 'die',
  'mD': 'dem', 'fD': 'der', 'nD': 'dem', 'pD': 'den',
  'mG': 'des', 'fG': 'der', 'nG': 'des', 'pG': 'der',
};
const _endungEin = {
  'mN': '', 'fN': 'e', 'nN': '', 'pN': 'e', //
  'mA': 'en', 'fA': 'e', 'nA': '', 'pA': 'e',
  'mD': 'em', 'fD': 'er', 'nD': 'em', 'pD': 'en',
  'mG': 'es', 'fG': 'er', 'nG': 'es', 'pG': 'er',
};
const _stamm = {
  'ein', 'kein', 'mein', 'dein', 'sein', 'ihr', 'unser', 'euer', 'eur', 'unsr',
};

void main() {
  test('jeder Code ist lesbar und in der Anleitung erklärt', () {
    expect(_saetze.length, greaterThan(3500));
    for (final (ort, _, symbole) in _saetze) {
      expect(symbole, isNotEmpty, reason: ort);
      for (final s in symbole) {
        final gelesen = satzSymbol(s);
        expect(gelesen, isNotNull, reason: '$ort: $s');
        for (final d in gelesen!.$2) {
          expect(grammatikonEintragFuer(d), isNotNull, reason: '$ort: $s');
        }
      }
    }
  });

  test('Unbekanntes wird nicht gezeigt, nie geraten', () {
    for (final s in ['Tisch', '=mNan', 'Tisch=mXan', 'x=v.z', 'x=v.k.zz',
        'x=gibtsnicht', 'x=-Nan', 'x=praep_artikel_dativ:q']) {
      expect(satzSymbol(s), isNull, reason: s);
    }
  });

  test('das Wort steht im Satz', () {
    final fehlt = <String>[];
    for (final (ort, text, symbole) in _saetze) {
      final satz = (jsonDecode(text) as Map)..remove('symbole');
      final payload = satz['payload'];
      final geloest = payload is Map && payload['correctAnswer'] is String
          ? '${payload['sentenceWithBlank']}'
              .replaceAll(RegExp('_+'), payload['correctAnswer'] as String)
          : '';
      final woerter = {
        for (final m in RegExp(r'[A-Za-zÄÖÜäöüß0-9]+').allMatches(
            '${satz.values.join(' ')} $geloest'.replaceAll('**', '')))
          m[0]!.toLowerCase(),
      };
      for (final s in symbole) {
        final wort = satzSymbol(s)!.$1;
        for (final m in RegExp(r'[A-Za-zÄÖÜäöüß0-9]+').allMatches(wort)) {
          if (!woerter.contains(m[0]!.toLowerCase())) fehlt.add('$ort: $s');
        }
      }
    }
    expect(fehlt, isEmpty);
  });

  test('Artikel passt zu Genus und Kasus', () {
    final falsch = <String>[];
    for (final (ort, _, symbole) in _saetze) {
      for (final s in symbole) {
        final m = RegExp(r'^(.*)=(?:.*\+)?([mfnp][NADG])([au])[a-zES]*(?:\+.*)?$')
            .firstMatch(s);
        if (m == null) continue;
        final woerter = m[1]!.toLowerCase().split(RegExp(r'[^a-zäöüß]+'));
        final soll = m[3] == 'a'
            ? {_bestimmt[m[2]]}
            : {for (final st in _stamm) '$st${_endungEin[m[2]]}'};
        if (!woerter.any(soll.contains)) falsch.add('$ort: $s');
      }
    }
    expect(falsch, isEmpty);
  });

  test('Genus wie in der Wortkarte', () {
    final genus = <String, Set<String>>{};
    for (final f in Directory('assets/vocab_index').listSync().whereType<File>()) {
      if (!f.path.endsWith('.json')) continue;
      void lies(Object? j) {
        if (j is Map) {
          if (j['wortart'] == 'nomen' && j['details'] is Map) {
            genus
                .putIfAbsent('${j['wort']}'.split(' ').last, () => {})
                .add('${(j['details'] as Map)['genus']}');
          }
          j.values.forEach(lies);
        } else if (j is List) {
          j.forEach(lies);
        }
      }

      lies(jsonDecode(f.readAsStringSync()));
    }
    expect(genus.length, greaterThan(5000));
    const artikel = {'m': 'der', 'f': 'die', 'n': 'das'};
    final falsch = <String>{};
    for (final (ort, _, symbole) in _saetze) {
      for (final s in symbole) {
        final m = RegExp(r'^(.*)=(?:.*\+)?([mfn])[NADG][a-zES]*[nv]$').firstMatch(s);
        if (m == null) continue;
        final nomen = m[1]!.split(' ').last;
        final karten = genus[nomen];
        if (karten == null || karten.contains('null')) continue;
        if (!karten.any((k) => k.contains(artikel[m[2]]!))) {
          falsch.add('$ort: $s ($karten)');
        }
      }
    }
    expect(falsch, isEmpty);
  });

  test('jede Lektion zum Thema hat Symbole, auch jede neue', () {
    final ordner = {
      for (final e in (jsonDecode(File('assets/data/grammatik_katalog.json')
          .readAsStringSync()) as Map)['eintraege'] as List)
        (e as Map)['slug'] as String: e['ordner'] as String,
    };
    expect(ordner.values, containsAll({..._ohneOrdner, ..._ueberall}));
    final fehlt = <String>[];
    for (final f in Directory(_ordner).listSync().whereType<File>()) {
      if (!f.path.endsWith('.json')) continue;
      final j = jsonDecode(f.readAsStringSync()) as Map;
      for (final l in (j['lessons'] as List).cast<Map>()) {
        final slug = l['slug'] as String;
        final o = ordner[slug];
        if (_ohneOrdner.contains(o) || _ohneLektion.contains(slug)) continue;
        final wo = {
          'Erklärung': _hat(l['explanationBlocks']),
          'Beispiel': _hat(l['examples']),
          'Übung': _hat([
            for (final e in (j['exercises'] as List).cast<Map>())
              if (e['lessonSlug'] == slug) e,
          ]),
        };
        if (!wo.containsValue(true) ||
            (_ueberall.contains(o) && wo.containsValue(false))) {
          fehlt.add('$slug ($o): $wo');
        }
      }
    }
    expect(fehlt, isEmpty);
  });

  for (final sprache in const ['fa', 'en']) {
    testWidgets('alle Reihen passen auf ein schmales Handy ($sprache)',
        (tester) async {
      tester.view.physicalSize = const Size(320, 700);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      final einmal = {for (final (_, _, s) in _saetze) s.join('|'): s};
      final listen = einmal.values.toList();
      for (var i = 0; i < listen.length; i += 40) {
        await tester.pumpWidget(_app(
            sprache,
            SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(40),
                child: Column(children: [
                  for (final s in listen.skip(i).take(40)) SatzSymbole(s),
                ]),
              ),
            )));
        await tester.pump();
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('Übung: Symbole erst nach der Antwort ($sprache)',
        (tester) async {
      tester.view.physicalSize = const Size(390, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      final roh = (jsonDecode(File('$_ordner/adjektive.json')
              .readAsStringSync())['exercises'] as List)
          .cast<Map<String, dynamic>>()
          .firstWhere((e) =>
              e['type'] == 'multipleChoice' && e.containsKey('symbole'));
      final u = GrammatikUebung.ausJson(roh)!;
      expect(u.symbole, isNotEmpty);
      await tester.pumpWidget(_app(sprache,
          SingleChildScrollView(child: UebungKarte(uebung: u, onGeprueft: (_) {}))));
      await tester.pump();
      expect(_symbole, findsNothing);
      await tester.tap(find.byKey(uebungOptionKey(u.loesung)));
      await tester.pump(const Duration(milliseconds: 400));
      expect(_symbole, findsWidgets);
    });
  }
}

Finder get _symbole => find.byType(GrammatikonFormSymbol);

Widget _app(String sprache, Widget kind) => ProviderScope(
      child: MaterialApp.router(
        locale: Locale(sprache),
        supportedLocales: const [Locale('fa'), Locale('en')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        routerConfig: GoRouter(routes: [
          GoRoute(path: '/', builder: (_, _) => Scaffold(body: kind)),
        ]),
      ),
    );