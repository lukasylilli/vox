// FILE: test/deck_grammatik_lektionen_test.dart
// PHASE: Struktur Grammatik/Übungen, Stufe 2 (Lukas 2026-12-25,
//        docs/zukunft/STRUKTUR_GRAMMATIK_UEBUNGEN.md)
//
// Wächter für Decks, deren Grammatik aus Lektionen des Katalogs besteht
// (bisher: Dativ und Akkusativ, Reflexiv, Trennbare, Unregelmäßige,
// Modalverben, Positionsverben, Verben mit Präpositionen, Nomen · Verb ·
// Adjektiv + Präposition, Satzkonnektoren, Nomen-Verb-Verbindungen):
//   · jede Lektion hat genau EIN Niveau (Katalog = Inhalt), mehrere
//     Erklärungen, eine Tabelle, mindestens 8 geschriebene Übungen;
//   · nichts aus der alten Deck-Grammatik ist verloren;
//   · eine umgezogene Übung behält ihren Schlüssel (Leitner-Fortschritt);
//   · Seite des Decks: dieselben Lektionen, von dort nirgends Übungen.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:vox/core/constants/app_routes.dart';
import 'package:vox/core/l10n/app_l10n.dart';
import 'package:vox/core/router/app_router.dart';
import 'package:vox/core/widgets/deutsch_text.dart';
import 'package:vox/features/grammatik/controllers/grammar_catalog_controller.dart';
import 'package:vox/features/grammatik/controllers/grammatik_lektion_controller.dart';
import 'package:vox/features/grammatik/models/beispiel_uebungen.dart';
import 'package:vox/features/grammatik/models/grammar_catalog.dart';
import 'package:vox/features/grammatik/models/grammatik_lektion.dart';
import 'package:vox/features/grammatik/models/grammatik_uebung.dart';
import 'package:vox/features/grammatik/screens/grammatik_lektion_screen.dart';
import 'package:vox/features/wortschatz/controllers/word_controller.dart';

const _decks = [
  'dativ_akkusativ_verben',
  'reflexivverben',
  'trennbare_untrennbare_verben',
  'unregelmaessige_verben',
  'modalverben',
  'positionsverben',
  'verben_mit_praepositionen',
  'nomen_verb_adjektiv_praeposition',
  'konnektoren',
  'nomen_verb_verbindungen',
  'redemittel_goethe_b2',
  'redemittel_1010',
  'redemittel_oesd_c1',
  'redemittel_oesd_b2',
];

/// Skript-Decks: je Kapitel eine Lektion. Die Redemittel selbst sind die
/// Liste (Beispiele), deshalb keine Pflicht für Tabelle und Beispielzahl;
/// ein Kapitel kann auch kurz sein (Checkliste, Mustertext).
bool _skript(String deck) => deck.startsWith('redemittel_');

/// Decks, deren Texte fertig sind, deren geschriebene Übungen aber noch
/// wachsen (Lukas 2026-12-26: «اولویت با اپدیت متن تمام گرامر هاست»). Die
/// Liste darf nur kürzer werden; Ziel sind überall mindestens 8.
const _uebungenWachsen = {
  'konnektoren': 4,
  'nomen_verb_verbindungen': 4,
  'redemittel_goethe_b2': 1,
  'redemittel_1010': 1,
  'redemittel_oesd_c1': 1,
  'redemittel_oesd_b2': 1,
};

Map<String, dynamic> _lies(String pfad) =>
    jsonDecode(File(pfad).readAsStringSync()) as Map<String, dynamic>;

void main() {
  final katalog =
      GrammatikKatalog.fromJson(_lies('assets/data/grammatik_katalog.json'));
  final roh = <String, Map<String, dynamic>>{};
  final lektionen = <String, GrammatikLektion>{};
  final uebungen = <String, List<GrammatikUebung>>{};
  for (final pfad in grammatikContentFiles) {
    final d = _lies(pfad);
    for (final l in (d['lessons'] as List).cast<Map<String, dynamic>>()) {
      roh[l['slug'] as String] = l;
      lektionen[l['slug'] as String] = GrammatikLektion.fromJson(l);
    }
    for (final e in (d['exercises'] as List).cast<Map<String, dynamic>>()) {
      final u = GrammatikUebung.ausJson(e)!;
      (uebungen[u.lektionSlug] ??= []).add(u);
    }
  }

  for (final deck in _decks) {
    test('$deck: jede Lektion ein Niveau, Inhalt und Übungen', () {
      final hier = katalog.byDeck(deck);
      expect(hier, isNotEmpty);
      for (final e in hier) {
        final l = lektionen[e.slug]!;
        expect(e.niveaus, hasLength(1), reason: e.slug);
        expect([for (final n in l.levels) n.toLowerCase()], e.niveaus,
            reason: e.slug);
        expect(l.titleDe, e.de);
        expect(l.titleFa, e.fa);
        expect(l.explanationBlocks.length, greaterThanOrEqualTo(_skript(deck) ? 1 : 3),
            reason: e.slug);
        if (!_skript(deck)) {
          expect(l.tables, isNotEmpty, reason: e.slug);
          expect(l.examples.length, greaterThanOrEqualTo(6), reason: e.slug);
        }
        expect(uebungen[e.slug]!.length,
            greaterThanOrEqualTo(_uebungenWachsen[deck] ?? 8),
            reason: e.slug);
        for (final s in l.relatedSlugs) {
          expect(katalog.eintraege.map((x) => x.slug), contains(s));
        }
      }
      final info = katalog.decks.firstWhere((d) => d.id == deck);
      expect(info.einleitung, isNotEmpty);
    });

    test('$deck: Übungen verraten die Antwort nicht', () {
      for (final e in katalog.byDeck(deck)) {
        for (final u in uebungen[e.slug]!) {
          switch (u.art) {
            case UebungsArt.matching:
              expect(u.rechteWerte.length, greaterThan(1),
                  reason: '${u.schluessel}: nur eine Antwort möglich');
            case UebungsArt.fillBlank:
              final ohne = u.satz.replaceAll('___', ' ');
              expect(
                  RegExp('(^|[^\\wäöüß])${RegExp.escape(u.loesung)}'
                          r'($|[^\wäöüß])')
                      .hasMatch(ohne),
                  isFalse,
                  reason: '${u.schluessel}: Lösung steht im Satz');
            case UebungsArt.transform:
              // Getippt: der Auftrag sagt immer, was zu schreiben ist — ein
              // ganzer Satz oder eine ganze Wortgruppe.
              expect(u.anweisungFa,
                  matches(RegExp('کل (جمله|عبارت) را بنویس')),
                  reason: u.schluessel);
            default:
          }
        }
      }
    });
  }

  test('Alte Deck-Grammatik Dativ/Akkusativ: alles in den Lektionen', () {
    final alt = _lies('assets/data/dativ_akkusativ_grammar.json');
    final verben = {
      for (final v in (jsonDecode(
              File('assets/data/dativ_akkusativ_data.json').readAsStringSync())
          as List))
        (v as Map)['id']: v['verb_infinitive'] as String,
    };
    final text = jsonEncode([
      for (final e in katalog.byDeck('dativ_akkusativ_verben')) roh[e.slug],
    ]);
    for (final e in alt['word_order_examples'] as List) {
      expect(text, contains((e as Map)['de']));
    }
    for (final feld in const [
      'common_dativ_only_verb_ids',
      'common_dativ_akkusativ_verb_ids',
      'confusable_akkusativ_verb_ids',
      'a1_simple_verb_ids',
    ]) {
      for (final id in alt[feld] as List) {
        expect(text, contains(verben[id]!), reason: '$feld ${verben[id]}');
      }
    }
    for (final x in const ['beantworten', 'unterstützen', 'Ich gebe dir es']) {
      expect(text, contains(x));
    }
  });

  test('Alte Deck-Grammatik Reflexivverben: alles in den Lektionen', () {
    final alt = _lies('assets/data/reflexiv_grammar.json');
    final text = jsonEncode([
      for (final e in katalog.byDeck('reflexivverben')) roh[e.slug],
    ]);
    final abschnitte = {
      for (final s in alt['sections'] as List)
        (s as Map)['section_id'] as String: s,
    };
    for (final g
        in abschnitte['prepositions_with_reflexive']!['groups'] as List) {
      for (final e in (g as Map)['examples'] as List) {
        expect(text, contains((e as Map)['example_de']));
      }
    }
    for (final p
        in abschnitte['akkusativ_vs_dativ_pronoun']!['comparison_pairs']
            as List) {
      expect(text, contains(((p as Map)['akkusativ'] as Map)['de']));
      expect(text, contains((p['dativ'] as Map)['de']));
    }
    for (final id in const ['reciprocal', 'partizip_perfekt']) {
      for (final e in abschnitte[id]!['examples'] as List) {
        expect(text, contains((e as Map)['de']));
      }
    }
    for (final r in abschnitte['word_order']!['rules'] as List) {
      for (final e in (r as Map)['examples'] as List) {
        expect(text, contains((e as Map)['de']));
      }
    }
  });

  test('Alte Deck-Grammatik Trennbare Verben: alles in den Lektionen', () {
    final alt = _lies('assets/data/trennbar_grammar.json');
    final hier = katalog.byDeck('trennbare_untrennbare_verben');
    final text = jsonEncode([for (final e in hier) roh[e.slug]]);
    final paare = {
      for (final u in uebungen['trennbar-oder-untrennbar']!)
        for (final p in u.paare) p.links: p.rechts,
    };
    for (final z in alt['prefix_meaning_table'] as List) {
      expect(text, contains((z as Map)['prefix']));
      for (final v in (z['example_de'] as String).split(', ')) {
        expect(text, contains(v));
      }
    }
    for (final l in alt['spezial_lektionen'] as List) {
      for (final e in (l as Map)['examples'] as List) {
        expect(text, contains((e as Map)['de']));
      }
      // Das frühere Mini-Quiz ist jetzt eine echte Übung.
      for (final q in (l['quiz'] as List?) ?? const []) {
        expect(paare[(q as Map)['de']], q['antwort']);
      }
    }
    for (final r in alt['grammar_rules'] as List) {
      for (final e in (r as Map)['examples'] as List) {
        expect(text, contains((e as Map)['de']));
      }
    }
  });

  test('Alte Deck-Grammatik Unregelmäßige Verben: alles in den Lektionen', () {
    final alt = _lies('assets/data/unregelm_verb_grammar.json');
    final hier = katalog.byDeck('unregelmaessige_verben');
    final text = jsonEncode([for (final e in hier) roh[e.slug]]);
    final a = {
      for (final s in (alt['sections'] as List).cast<Map<String, dynamic>>())
        s['section_id'] as String: s,
    };
    List<Map<String, dynamic>> liste(Object? o) =>
        (o as List).cast<Map<String, dynamic>>();
    // Stammformen, Lautgruppen (gemischte Verben haben ihre eigene Lektion).
    for (final v in liste(a['three_principal_parts']!['examples'])) {
      for (final f in const ['infinitiv', 'praeteritum', 'partizip_ii']) {
        expect(text, contains(v[f]));
      }
    }
    for (final g in liste(a['ablaut_patterns']!['groups'])) {
      if (g['pattern'] != 'dental') expect(text, contains(g['pattern']));
      for (final v in liste(g['examples'])) {
        for (final f in const ['infinitiv', 'praeteritum', 'partizip_ii']) {
          expect(text, contains(v[f]));
        }
      }
    }
    for (final r in liste(a['partizip_ii_formation']!['rules'])) {
      for (final e in liste(r['examples'])) {
        expect(text, contains(e['infinitiv']));
        expect(text, contains((e['partizip_ii'] as String)
                .split(' (')
                .first
                .replaceAll('-', '')));
      }
    }
    for (final g in liste(a['praesens_vowel_change']!['change_groups'])) {
      for (final e in liste(g['examples'])) {
        expect(text, contains(jsonEncode([e['ich'], e['du'], e['er']])));
      }
    }
    for (final t in const ['conjugation_table', 'prateritum_table']) {
      for (final z in (a['modal_verbs']![t] as Map)['rows'] as List) {
        for (final form in z as List) {
          expect(text, contains(form));
        }
      }
    }
    for (final v in liste(a['fully_irregular']!['verbs'])) {
      expect(text,
          contains((v['example_de'] as String).split(' (').first));
    }
    for (final f in liste(a['compound_verbs']!['base_verb_families'])) {
      for (final v in (f['compounds'] as List).cast<String>()) {
        expect(text, contains(v.split(' ').first));
      }
    }
    // Häufige Fehler: die richtigen Sätze (der Rest steht als Regel da).
    for (final e in liste(liste(a['common_mistakes']!['mistakes'])
        .firstWhere((m) => m['mistake_id'] == 'wissen_vs_kennen')['examples'])) {
      expect(text, contains((e['correct'] as String).replaceFirst('✅ ', '')));
    }
    final spezial = liste(alt['spezial_lektionen']);
    for (final l in spezial) {
      for (final e in liste(l['examples'])) {
        expect(text, contains(e['de']));
      }
    }
    // Das frühere Mini-Quiz ist jetzt eine echte Übung.
    final paare = {
      for (final u in uebungen['ablaut-gruppen']!)
        for (final p in u.paare) p.links: p.rechts,
    };
    for (final q in liste(spezial.first['quiz'])) {
      expect(paare[q['de']], q['antwort']);
    }
  });

  for (final (deck, niveaus) in const [
    ('modalverben', {'a1', 'a2', 'b1', 'b2', 'c1', 'c2'}),
    ('positionsverben', {'a1', 'a2', 'b1', 'b2'}),
  ]) {
    test('Alte Deck-Grammatik $deck: alles in den Lektionen', () {
    final alt = _lies('assets/data/${deck}_grammar.json');
    final hier = katalog.byDeck(deck);
    final text = jsonEncode([for (final e in hier) roh[e.slug]]);
    final alle = [for (final l in uebungen.values) ...l];
    for (final s in [
      ...alt['sections'] as List,
      ...alt['spezial_lektionen'] as List,
    ].cast<Map<String, dynamic>>()) {
      for (final e in s['examples'] as List) {
        expect(text, contains((e as Map)['de']), reason: s['section_id']);
      }
      // Das frühere Mini-Quiz ist jetzt eine echte Übung.
      for (final q in (s['quiz'] as List?) ?? const []) {
        expect(
            alle.any((u) =>
                u.satz == (q as Map)['de'] && u.loesung == q['antwort']),
            isTrue,
            reason: q['de']);
      }
    }
    expect({for (final e in hier) e.niveau}, niveaus);
    });
  }

  test('Alte Deck-Grammatik Verben mit Präpositionen: alles in den Lektionen',
      () {
    final alt = _lies('assets/data/verb_praep_grammar.json');
    final hier = katalog.byDeck('verben_mit_praepositionen');
    final text = jsonEncode([for (final e in hier) roh[e.slug]]);
    final a = {
      for (final s in (alt['sections'] as List).cast<Map<String, dynamic>>())
        s['section_id'] as String: s,
    };
    List<Map<String, dynamic>> liste(Object? o) =>
        (o as List).cast<Map<String, dynamic>>();
    // Jedes Verb jeder Gruppe, mit Fragewort.
    for (final g in liste(a['preposition_groups']!['groups'])) {
      expect(text, contains(g['wo_compound']));
      for (final v in (g['verbs_fa'] as List).cast<String>()) {
        expect(text, contains('"rowLabel":"${v.split(' = ').first}"'));
      }
    }
    // Präpositionen mit festem und mit wechselndem Kasus.
    final ergaenzung = jsonEncode(roh['praepositionalergaenzung']);
    for (final g in liste(a['akkusativ_vs_dativ']!['groups'])) {
      for (final p in (g['prepositions'] as List).cast<String>()) {
        expect(ergaenzung, contains(RegExp('\\b$p\\b')), reason: p);
      }
      for (final e in liste(g['examples'])) {
        expect(text, contains((e['verb'] as String).split(' +').first));
      }
    }
    // wo(r)- und da(r)-: alle Formen der alten Seite.
    for (final p in const [
      'auf', 'über', 'an', 'um', 'aus', 'für', 'mit', 'von', 'zu', 'bei', //
      'gegen', 'vor', 'nach',
    ]) {
      final r = 'aäoöuü'.contains(p[0]) ? 'r' : '';
      expect(text, contains('wo$r$p'));
      expect(text, contains('da$r$p'));
    }
    for (final regel in liste(a['question_formation']!['sub_rules'])) {
      for (final e in liste(regel['examples'])) {
        expect(text, contains((e['question'] as String).split(' ').first));
      }
    }
    for (final z in liste(
        (a['question_formation']!['summary_table'] as Map)['rows'])) {
      expect(text, contains(z['example']));
    }
    // Vom Nomen zum dass-Satz: alle vier Schritte.
    for (final e in liste(a['full_sentence_pattern']!['full_examples'])) {
      expect(text, contains(e['step4']));
    }
    for (final e in liste(a['reflexive_with_prep']!['examples'])) {
      expect(text, contains(e['de_da']));
    }
    // Häufige Fehler: die richtigen Sätze.
    for (final m in liste(a['common_mistakes']!['mistakes'])) {
      for (final e in liste(m['examples'])) {
        final satz = (e['correct'] ?? e['de']) as String;
        expect(
            text,
            contains(satz
                .replaceFirst('✅ ', '')
                .split(' (')
                .first
                .split(' → ')
                .first));
      }
    }
    expect({for (final e in hier) e.niveau}, {'a1', 'a2', 'b1', 'b2', 'c1'});
  });

  // Die alte Seite stand fest im Code (praepositionen_grammar_screen.dart,
  // gelöscht 2026-12-26) — hier ihr ganzer Inhalt.
  test('Alte Deck-Grammatik Nomen · Verb · Adjektiv + Präposition: alles da',
      () {
    final hier = katalog.byDeck('nomen_verb_adjektiv_praeposition');
    final text = jsonEncode([for (final e in hier) roh[e.slug]]);
    for (final x in const [
      'denken an', 'glauben an', 'sich erinnern an', 'warten auf', //
      'hoffen auf', 'achten auf', 'sich freuen auf', 'danken für',
      'sich interessieren für', 'sorgen für', 'sprechen über',
      'nachdenken über', 'sich ärgern über', 'bitten um', 'kämpfen um',
      'sich handeln um', 'abhängen von', 'träumen von',
      'sich verabschieden von', 'beginnen mit', 'aufhören mit',
      'zufrieden mit', 'helfen bei', 'bleiben bei', 'bestehen in',
      'sich unterscheiden in', 'suchen nach', 'fragen nach', 'riechen nach',
      'gehören zu', 'beitragen zu', 'führen zu',
      // andere Präposition, andere Bedeutung
      'denken über', 'warten mit',
      // Fragen, auch nach Personen
      'Woran denkst du?', 'Worauf wartest du?', 'Womit bist du', //
      'An wen', 'Auf wen', 'Mit wem',
    ]) {
      expect(text, contains(x));
    }
    expect({for (final e in hier) e.niveau}, {'a1', 'a2', 'b1', 'b2', 'c1'});
  });

  for (final (deck, datei, niveaus) in const [
    ('konnektoren', 'konnektoren', {'a1', 'a2', 'b1', 'b2', 'c1'}),
    ('nomen_verb_verbindungen', 'nvv', {'a2', 'b1', 'b2', 'c1'}),
  ]) {
    test('Alte Deck-Grammatik $deck: alles in den Lektionen', () {
    final alt = _lies('assets/data/${datei}_grammar.json');
    final hier = katalog.byDeck(deck);
    // Fett gedruckte Stellen (**…**) zählen nicht als Unterschied.
    final text =
        jsonEncode([for (final e in hier) roh[e.slug]]).replaceAll('**', '');
    final alle = [for (final e in hier) ...uebungen[e.slug]!];
    for (final s in [
      ...alt['sections'] as List,
      ...alt['spezial_lektionen'] as List,
    ].cast<Map<String, dynamic>>()) {
      for (final e in s['examples'] as List) {
        // Früher standen manchmal zwei Sätze in einem Beispiel.
        for (final satz in ((e as Map)['de'] as String)
            .split(RegExp(r' ⇒ |(?<=[.?]) (?=[A-Z])'))) {
          expect(text, contains(satz), reason: s['section_id']);
        }
      }
      // Jedes Wort, das in einer alten Erklärung aufgezählt war.
      for (final m in RegExp(r'[a-zäöüß]{4,}')
          .allMatches((s['explanation_fa'] as String).split('\n').where(
              (z) => z.startsWith('•')).join('\n'))) {
        expect(text, contains(m[0]), reason: s['section_id']);
      }
      // Das frühere Mini-Quiz ist jetzt eine echte Übung.
      for (final q in (s['quiz'] as List?) ?? const []) {
        expect(
            alle.any((u) =>
                u.satz == (q as Map)['de'] && u.loesung == q['antwort']),
            isTrue,
            reason: q['de']);
      }
    }
    expect({for (final e in hier) e.niveau}, niveaus);
    });
  }

  test('Deutsch im persischen Text: jede Stelle für sich isoliert', () {
    String zeigen(String s) => deutschImText(s)
        .replaceAll('\u2066', '[')
        .replaceAll('\u2069', ']');
    expect(zeigen('با bei-، entgegen- و ent- می‌آید.'),
        'با [bei-]، [entgegen-] و [ent-] می‌آید.');
    expect(zeigen('جدا می‌شوند: Ich stimme dir zu. ولی نه.'),
        'جدا می‌شوند: [Ich stimme dir zu.] ولی نه.');
    expect(zeigen('مذکر: dem. جمع یک -n دارد (Wem? به کی؟)'),
        'مذکر: [dem]. جمع یک [-n] دارد ([Wem?] به کی؟)');
    expect(zeigen('تغییر a→ä در fahren؛ e → i: sprechen، er spricht.'),
        'تغییر [a→ä] در [fahren]؛ [e → i]: [sprechen]، [er spricht.]');
    expect(deutschImText('Only English.'), 'Only English.');
  });

  test('umgezogene Übung behält ihren Schlüssel; Beispiel-Übungen gleich', () {
    final u = uebungen['akkusativ-dativ-im-passiv']!
        .firstWhere((u) => u.id == 'ex-akk-4');
    expect(u.schluessel, 'akkusativergaenzung/ex-akk-4');
    expect(
        uebungen['trennbar-perfekt']!
            .firstWhere((u) => u.id == 'ex-trenn-4')
            .schluessel,
        'trennbare-verben/ex-trenn-4');
    for (final id in const ['ex-unreg-1', 'ex-unreg-2']) {
      expect(
          uebungen['unregelmaessig-praesens']!
              .firstWhere((u) => u.id == id)
              .schluessel,
          'unregelmaessige-verben/$id');
    }
    // Schlüssel vor dem Umbau (2026-12-25) — der Leitner hängt daran.
    const vorher = <String, List<String>>{
      'praepositionalergaenzung': [
        'bsp-1-satzWahl',
        'bsp-2-wordOrder',
        'bsp-3-wordOrder',
        'bsp-4-richtigFalsch',
        'bsp-5-bedeutung',
        'bsp-6-richtigFalsch',
      ],
      'wechselpraepositionen': [
        'bsp-1-matching',
        'bsp-2-wordOrder',
        'bsp-3-wordOrder',
        'bsp-4-wordOrder',
        'bsp-5-richtigFalsch',
        'bsp-6-satzWahl',
      ],
      'modalverben': [
        'bsp-1-matching',
        'bsp-2-satzWahl',
        'bsp-3-wordOrder',
        'bsp-4-bedeutung',
        'bsp-5-richtigFalsch',
        'bsp-6-wordOrder',
      ],
      'trennbare-verben': [
        'bsp-1-matching',
        'bsp-2-richtigFalsch',
        'bsp-3-richtigFalsch',
        'bsp-4-richtigFalsch',
        'bsp-5-bedeutung',
        'bsp-6-wordOrder',
      ],
      'unregelmaessige-verben': [
        'bsp-1-satzWahl',
        'bsp-2-bedeutung',
        'bsp-3-satzWahl',
        'bsp-4-satzWahl',
        'bsp-5-matching',
        'bsp-6-matching',
      ],
      'reflexive-verben': [
        'bsp-1-matching',
        'bsp-2-wordOrder',
        'bsp-3-satzWahl',
        'bsp-4-wordOrder',
        'bsp-5-richtigFalsch',
        'bsp-6-wordOrder',
      ],
      'akkusativergaenzung': [
        'bsp-1-matching',
        'bsp-2-satzWahl',
        'bsp-3-bedeutung',
        'bsp-4-richtigFalsch',
        'bsp-5-bedeutung',
        'bsp-6-richtigFalsch',
      ],
      'dativergaenzung': [
        'bsp-1-richtigFalsch',
        'bsp-2-matching',
        'bsp-3-bedeutung',
        'bsp-4-satzWahl',
        'bsp-5-richtigFalsch',
        'bsp-6-matching',
      ],
      'dativ-akkusativ-ergaenzung': [
        'bsp-1-matching',
        'bsp-2-bedeutung',
        'bsp-3-satzWahl',
        'bsp-4-matching',
        'bsp-5-matching',
        'bsp-6-matching',
      ],
    };
    for (final MapEntry(:key, :value) in vorher.entries) {
      expect([
        for (final u in BeispielUebungen.fest(lektionen[key]!)) u.id,
      ], value, reason: key);
    }
  });

  for (final sprache in const ['fa', 'en']) {
    testWidgets('Deck ⇒ Niveau-Ordner ⇒ Lektion, nirgends Übungen ($sprache)',
        (tester) async {
      tester.view.physicalSize = const Size(390, 9000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final router = GoRouter(
        initialLocation: AppRoutes.grammatikAusDeck(AppRoutes.dativVerbenGrammar),
        routes: [
          for (final r in appRouter.configuration.routes)
            if (r is GoRoute &&
                (r.path == AppRoutes.dativVerben ||
                    r.path == AppRoutes.grammatik))
              r,
        ],
      );
      await tester.pumpWidget(ProviderScope(
        overrides: [
          grammatikKatalogProvider.overrideWith((ref) => katalog),
          grammatikLektionenProvider.overrideWith((ref) => lektionen),
          grammatikUebungenProvider.overrideWith((ref) => uebungen),
          // Antippbare Wörter: ohne Datenbank.
          allWordsProvider.overrideWith((ref) => Stream.value(const [])),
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
      void keineUebungen() {
        for (final x in const ['uebung', 'pruefung']) {
          expect(find.byKey(ValueKey('lektion_start_$x')), findsNothing);
        }
        expect(find.byIcon(Icons.fitness_center_rounded), findsNothing);
      }

      final hier = katalog.byDeck('dativ_akkusativ_verben');
      for (final n in const ['a1', 'a2', 'b1', 'b2', 'c1']) {
        keineUebungen();
        await tester.tap(find.byKey(ValueKey('ordner_$n')));
        await tester.pumpAndSettle();
        // Nur die Lektionen dieses Niveaus — jede für sich erreichbar.
        for (final e in hier) {
          expect(find.byKey(ValueKey('lektion_${e.slug}')),
              e.niveau == n ? findsOneWidget : findsNothing,
              reason: '$n ${e.slug}');
        }
        if (n != 'c1') {
          router.pop();
          await tester.pumpAndSettle();
        }
      }
      router.pop();
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('ordner_a2')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('lektion_dativergaenzung')));
      await tester.pumpAndSettle();
      expect(find.byType(GrammatikLektionScreen), findsOneWidget);
      expect(find.text('Die Dativergänzung'), findsWidgets);
      keineUebungen();
      // Kein Weg zur nächsten Lektion über einen Knopf (Lukas 2026-12-25).
      expect(find.textContaining('قسمت'), findsNothing);
      expect(find.textContaining('Next part'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }
}
