// FILE: test/lage_bild_test.dart
// PURPOSE: Wächter der kleinen Zeichnungen (docs/zukunft/BILDER.md): jeder
//          Code in den Daten hat ein Bild, jedes Bild wird benutzt, und es
//          passt zum Satz — Präposition und Kasus (Wo? Dativ, Wohin?
//          Akkusativ). Ein falsches Bild ist schlimmer als keins.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vox/features/grammatik/models/grammatik_lektion.dart';
import 'package:vox/features/grammatik/models/grammatik_uebung.dart';
import 'package:vox/features/grammatik/widgets/lage_bild.dart';
import 'package:vox/features/grammatik/widgets/uebung_karte.dart';

const _form = {
  'in': {'in', 'im', 'ins'},
  'an': {'an', 'am', 'ans'},
  'auf': {'auf'},
  'ueber': {'über'},
  'unter': {'unter'},
  'vor': {'vor'},
  'hinter': {'hinter'},
  'neben': {'neben'},
  'zwischen': {'zwischen'},
};

void main() {
  final mitBild = <(String, GrammatikTeil)>[
    for (final f in Directory('assets/data/grammatik').listSync())
      if (f.path.endsWith('.json'))
        for (final l in (jsonDecode(File(f.path).readAsStringSync())
            as Map)['lessons'] as List)
          for (final b in GrammatikLektion.fromJson(l as Map<String, dynamic>)
              .explanationBlocks)
            for (final t in b.teile)
              if (t.bild.isNotEmpty) (l['slug'] as String, t),
  ];

  test('jeder Code hat ein Bild, jedes Bild wird benutzt', () {
    expect({for (final (_, t) in mitBild) t.bild}, LageBild.codes.toSet());
    expect(LageBild.gibtEs('wo_nirgends'), isFalse);
  });

  test('wo_… und wohin_…: Präposition und Kasus stimmen mit dem Satz', () {
    for (final (slug, t) in mitBild) {
      final m = RegExp(r'^(wo|wohin)_(\w+)$').firstMatch(t.bild);
      if (m == null) continue;
      final w = t.de.toLowerCase().split(RegExp(r'[^a-zäöüß]+'));
      final ort = '$slug: ${t.de} (${t.bild})';
      final i = w.indexWhere(_form[m[2]]!.contains);
      expect(i, isNonNegative, reason: ort);
      // Kurzform oder das Wort danach zeigt den Kasus.
      final kasus = const {'im', 'am'}.contains(w[i])
          ? 'dem'
          : const {'ins', 'ans'}.contains(w[i])
              ? 'das'
              : w[i + 1];
      expect(
        m[1] == 'wo'
            ? const {'dem', 'der', 'den'}
            : const {'den', 'die', 'das'},
        contains(kasus),
        reason: ort,
      );
    }
  });

  test('Bild mit Wort, Zeit, Satzfeld, Vergleich: passt zum Satz', () {
    const wort = {
      'aus': 'aus', 'von': 'vo[nm]', 'bei': 'bei|beim', 'mit': 'mit', //
      'nach': 'nach', 'zu': 'zu|zum|zur', 'durch': 'durch', 'um': 'um',
      'gegen': 'gegen', 'ohne': 'ohne', 'entlang': 'entlang',
      'gegenueber': 'gegenüber', 'vorbei': 'vorbei',
      'innerhalb': 'innerhalb', 'ausserhalb': 'außerhalb',
      'her': 'her', 'hin': 'hin', 'rein': 'herein|rein', 'raus': 'raus',
      'oben': 'oben', 'unten': 'unten', 'nach_oben': 'nach oben',
      'nach_unten': 'nach unten', 'nach_links': 'nach links',
      'nach_rechts': 'nach rechts', 'nach_vorne': 'nach vorne',
      'nach_hinten': 'nach hinten', 'links': 'links', 'rechts': 'rechts',
      'vorne': 'vorne', 'hinten': 'hinten',
      'licht_an': 'an', 'licht_aus': 'aus', 'tuer_auf': 'auf',
      'tuer_zu': 'zu', 'ist_da': 'da', 'ist_weg': 'weg', 'ueberall': 'überall',
      'irgendwo': 'irgendwo', 'nirgendwo': 'nirgendwo',
      'zeit_bis': 'bis', 'zeit_ab': 'ab', 'zeit_seit': 'seit|seitdem',
      'zeit_von_bis': 'vo[nm] .* bis', 'zeit_zwischen': 'zwischen',
      'zeit_vor': 'vor', 'zeit_nach': 'nach', 'zeit_vor_jetzt': 'vor',
      'zeit_in': 'in', 'zeit_punkt': 'am', 'zeit_fertig_bis': 'bis',
      'zeit_gleichzeitig': 'während|währenddessen|solange',
      'zeit_mittendrin': 'während', 'zeit_gleich_danach': 'sobald|kaum dass',
      'satz_position_0': 'und|aber|oder|denn',
      'satz_position_1': 'deshalb|trotzdem|dann',
      'satz_nebensatz': 'weil', 'satz_nebensatz_zuerst': 'weil|obwohl',
      'gleich_viel': 'genauso .* wie', 'weniger': 'nicht so .* wie',
      'mehr': 'als', 'am_meisten': r'am \w+sten|der \w+ste',
      'je_desto': 'je .* desto', 'selbst': 'mich|sich',
      'gegenseitig': 'uns|einander|gegenseitig',
      'beides': 'nicht nur .* sondern auch|sowohl .* als auch',
      'beides_nicht': 'weder .* noch', 'eins_von_zwei': 'entweder .* oder',
      'plus_minus': 'zwar .* aber',
    };
    for (final (slug, t) in mitBild) {
      final satz = t.de.replaceAll('*', '').toLowerCase();
      final ort = '$slug: $satz (${t.bild})';
      if (wort[t.bild] case final w?) {
        expect(satz, matches('(^|[^a-zäöüß])($w)(\$|[^a-zäöüß])'), reason: ort);
      }
      // Verbfelder: Verb auf Platz 1, zwei Verbteile mit dem zweiten am Ende.
      if (t.bild == 'satz_verb_1') expect(t.de, startsWith('**'), reason: ort);
      if (t.bild == 'satz_verb_2') {
        expect(t.de, isNot(startsWith('**')), reason: ort);
      }
      if (t.bild == 'satz_klammer') {
        expect('**'.allMatches(t.de), hasLength(4), reason: ort);
        expect(t.de, endsWith('**.'), reason: ort);
      }
    }
  });

  test('Übung mit Bild: das Bild gibt es, die Lösung passt dazu', () {
    var n = 0;
    for (final f in Directory('assets/data/grammatik').listSync()) {
      if (!f.path.endsWith('.json')) continue;
      final alle = (jsonDecode(File(f.path).readAsStringSync())
          as Map)['exercises'] as List;
      for (final e in alle.cast<Map<String, dynamic>>()) {
        if (!e.containsKey('bild')) continue;
        final u = GrammatikUebung.ausJson(e)!;
        expect(LageBild.gibtEs(u.bild), isTrue, reason: u.id);
        // nach_oben ⇒ «nach oben», licht_an ⇒ «an»
        expect(
            u.loesung,
            u.bild
                .replaceFirst(RegExp('^(licht|tuer|ist)_'), '')
                .replaceAll('_', ' '),
            reason: u.id);
        n++;
      }
    }
    expect(n, greaterThanOrEqualTo(18));
  });

  testWidgets('Übung mit Bild zeigt es', (tester) async {
    const u = GrammatikUebung(
      id: 'x', lektionSlug: 'x', art: UebungsArt.fillBlank, bild: 'vorne', //
      aufgabeDe: 'a', aufgabeFa: 'a', aufgabeEn: 'a', erklaerungDe: '',
      satz: 'Er sitzt ___.', optionen: ['vorne', 'hinten'], loesung: 'vorne',
    );
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(body: UebungKarte(uebung: u, onGeprueft: (_) {}))));
    expect(find.byType(LageBild), findsOneWidget);
  });

  testWidgets('unbekannter Code zeichnet nichts, alle anderen etwas',
      (tester) async {
    for (final c in [...LageBild.codes, 'unbekannt']) {
      await tester.pumpWidget(MaterialApp(
          home: Center(child: LageBild(c, key: ValueKey(c)))));
      expect(tester.takeException(), isNull, reason: c);
      expect(
        find.descendant(
            of: find.byType(LageBild), matching: find.byType(CustomPaint)),
        c == 'unbekannt' ? findsNothing : findsOneWidget,
        reason: c,
      );
    }
  });
}
