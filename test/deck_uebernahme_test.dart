// Wortschatz Schritt 4 / R-2.2 Entscheidung 2 (Lukas 2026-09-22, bestätigt
// 2026-12-06): hat ein Deck-Wort eine Wortkarte, stehen die Deck-Sätze
// dieses Wortes WÖRTLICH in seiner Karte (in «beispiele», bei «rektion» /
// «mit_praeposition» oder in «weitere_beispiele», Prompt-Regel 24).
// Mehrere Bedeutungen (Regel 19): irgendeine Karte der Familie genügt.
// Deck ohne Karte ⇒ (noch) nichts zu prüfen.
// Regel 26: Deck-Hinweise WÖRTLICH in «deck_hinweise»; Regel 25: zu jeder
// Präposition des Decks «Verben mit Präpositionen» stehen Fragewörter auf
// der Karte (Wortschatz 4c, Lukas 2026-12-06).
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vox/features/praepositionen/models/praep_cluster.dart';
import 'package:vox/features/verb_praep/models/verb_praep.dart';

/// Texte aller Karten der Familie zur Grund-id (null = keine Karte).
String? _familienText(String grundId) {
  final wortart = grundId.substring(0, grundId.indexOf('_'));
  final ordner = Directory('assets/vocab/$wortart');
  final grund = File('${ordner.path}/$grundId.json');
  if (!grund.existsSync()) return null;
  final muster = RegExp('^${RegExp.escape(grundId)}(_[0-9]+)?\\.json\$');
  return [
    for (final f in ordner.listSync().whereType<File>())
      if (muster.hasMatch(f.uri.pathSegments.last)) f.readAsStringSync()
  ].join('\n');
}

void main() {
  test('Deck «Nomen · Verb · Adjektiv + Präposition»: Sätze in der Karte', () {
    final daten = jsonDecode(
        File('assets/data/praepositionen_data.json').readAsStringSync()) as List;
    final fehlt = <String>[];
    var geprueft = 0;
    for (final c in daten.cast<Map<String, dynamic>>()) {
      final cluster = PraepCluster.fromJson(c);
      for (final m in cluster.members) {
        final text = _familienText(m.vokabKartenId);
        if (text == null) continue;
        for (final e in cluster.examples) {
          if (e.memberLemma != m.lemma ||
              e.memberPreposition != m.preposition) {
            continue;
          }
          geprueft++;
          // Im JSON sind Anführungszeichen escaped — so vergleichen.
          final satz = jsonEncode(e.de);
          if (!text.contains(satz.substring(1, satz.length - 1))) {
            fehlt.add('${m.vokabKartenId}: ${e.de}');
          }
        }
      }
    }
    expect(geprueft, greaterThan(200));
    expect(fehlt, isEmpty, reason: 'Deck-Sätze fehlen in der Karte:\n${fehlt.join('\n')}');
  });

  test('Deck «Nomen · Verb · Adjektiv + Präposition»: Hinweise in der Karte', () {
    final daten = jsonDecode(
        File('assets/data/praepositionen_data.json').readAsStringSync()) as List;
    final fehlt = <String>[];
    var geprueft = 0;
    for (final c in daten.cast<Map<String, dynamic>>()) {
      for (final m in PraepCluster.fromJson(c).members) {
        if (m.note.isEmpty) continue;
        final text = _familienText(m.vokabKartenId);
        if (text == null) continue;
        geprueft++;
        final n = jsonEncode(m.note);
        if (!text.contains(n.substring(1, n.length - 1))) {
          fehlt.add('${m.vokabKartenId}: ${m.note}');
        }
      }
    }
    expect(geprueft, greaterThan(100));
    expect(fehlt, isEmpty, reason: 'Deck-Hinweise fehlen:\n${fehlt.join('\n')}');
  });

  test('Deck «Verben mit Präpositionen»: jedes Verb hat eine Karte; Satz, '
      'Hinweis und Fragewörter in der Karte', () {
    final daten = jsonDecode(
        File('assets/data/verb_praep_data.json').readAsStringSync()) as List;
    final fehlt = <String>[];
    for (final j in daten.cast<Map<String, dynamic>>()) {
      final v = VerbPraep.fromJson(j);
      var text = _familienText(v.vokabKartenId);
      // Mutterwort anderer Wortart (lustig): Inhalt steht nur auf der
      // Präpositionskarte.
      if (text != null && v.mutter != null) {
        for (final id in v.praepKartenIds) {
          text = '$text\n${_familienText(id)}';
        }
      }
      if (text == null) {
        fehlt.add('${v.vokabKartenId}: keine Karte');
        continue;
      }
      String roh(String t) {
        final e = jsonEncode(t);
        return e.substring(1, e.length - 1);
      }

      if (!text.contains(roh(v.exampleDe))) {
        fehlt.add('${v.vokabKartenId}: Satz «${v.exampleDe}»');
      }
      if (v.note.isNotEmpty && !text.contains(roh(v.note))) {
        fehlt.add('${v.vokabKartenId}: Hinweis «${v.note}»');
      }
      for (final wo in v.woCompound.split('/')) {
        // nur Person möglich (sich verloben mit) ⇒ kein wo-Wort
        if (wo.trim().isEmpty) continue;
        if (!text.contains('"frage_sache": "${wo.trim()}"')) {
          fehlt.add('${v.vokabKartenId}: frage_sache «${wo.trim()}»');
        }
      }
      // Lukas 2026-12-13: kann dort keine Person stehen («danken für»),
      // ist das Deck-Feld leer und die Karte hat frage_person null.
      if (v.prepositionWithPerson.trim().isEmpty &&
          !text.contains('"frage_person": null')) {
        fehlt.add('${v.vokabKartenId}: frage_person null');
      }
      for (final p in v.prepositionWithPerson.split('/')) {
        if (p.trim().isEmpty) continue;
        if (!text.contains('"frage_person": "${p.trim()}"')) {
          fehlt.add('${v.vokabKartenId}: frage_person «${p.trim()}»');
        }
      }
    }
    expect(daten, hasLength(171));
    expect(fehlt, isEmpty, reason: fehlt.join('\n'));
  });

  // Mutterkarte Stufe 2 (Prinzip 9, Lukas 2026-12-06): jede Deck-Zeile hat
  // ihre eigene Präpositionskarte mit Mutter, Präposition und Deck-Sätzen.
  Map<String, dynamic>? karteLesen(String id) {
    final wortart = id.substring(0, id.indexOf('_'));
    final f = File('assets/vocab/$wortart/$id.json');
    return f.existsSync()
        ? (jsonDecode(f.readAsStringSync()) as Map).cast<String, dynamic>()
        : null;
  }

  test('Präpositionskarten: Deck ② — Karte, Mutter, Präposition, Satz', () {
    final daten = jsonDecode(
        File('assets/data/verb_praep_data.json').readAsStringSync()) as List;
    final fehlt = <String>[];
    for (final j in daten.cast<Map<String, dynamic>>()) {
      final v = VerbPraep.fromJson(j);
      for (final id in v.praepKartenIds) {
        final k = karteLesen(id);
        if (k == null) {
          fehlt.add('$id: keine Karte');
          continue;
        }
        if (k['mutter'] != v.vokabKartenId) fehlt.add('$id: mutter');
        if (k['praep_karte'] is! Map) fehlt.add('$id: praep_karte');
        final satz = jsonEncode(v.exampleDe);
        if (!jsonEncode(k).contains(satz.substring(1, satz.length - 1))) {
          fehlt.add('$id: Satz');
        }
      }
    }
    expect(fehlt, isEmpty, reason: fehlt.join('\n'));
  });

  test('Präpositionskarten: Deck ① — Karte mit Mutter und Deck-Sätzen', () {
    final daten = jsonDecode(
        File('assets/data/praepositionen_data.json').readAsStringSync()) as List;
    final fehlt = <String>[];
    for (final c in daten.cast<Map<String, dynamic>>()) {
      final cluster = PraepCluster.fromJson(c);
      for (final m in cluster.members) {
        final id = m.praepKartenId;
        final k = karteLesen(id);
        if (k == null) {
          fehlt.add('$id: keine Karte');
          continue;
        }
        if (praepKartenErsatz.containsValue(id)) continue;
        if (k['mutter'] is! String) fehlt.add('$id: mutter');
        final text = jsonEncode(k);
        for (final e in cluster.examples) {
          if (e.memberLemma != m.lemma || e.memberPreposition != m.preposition) {
            continue;
          }
          final satz = jsonEncode(e.de);
          if (!text.contains(satz.substring(1, satz.length - 1))) {
            fehlt.add('$id: ${e.de}');
          }
        }
      }
    }
    expect(fehlt, isEmpty, reason: fehlt.join('\n'));
  });
}
