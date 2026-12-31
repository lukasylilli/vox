// FILE: test/frage_person_test.dart
// PURPOSE: Wächter gegen falsche Personen-Fragewörter (Lukas 2026-12-13:
//          «danken für wen» ist falsch — man dankt einer Person FÜR eine
//          Sache). Bei diesen Verb + Präposition steht nach der Präposition
//          nie eine Person ⇒ «frage_person» muss null sein (Karte) bzw. leer
//          (Deck «Verben mit Präp»). Kommt ein neues solches Paar dazu, hier
//          ergänzen (Regel in docs/REGELN.md §5 Nr. 7 und Prompt Regel 25).
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Verb (Wortteil im Muster) ⇒ Präpositionen, nach denen keine Person steht.
const keinePerson = <String, List<String>>{
  'danken': ['für'],
  'gratulieren': ['zu'],
  'teilnehmen': ['an'],
  'helfen': ['bei'],
  'antworten': ['auf'],
  'anfangen': ['mit'],
  'beginnen': ['mit'],
  'aufhören': ['mit'],
  'beitragen': ['zu'],
  'raten': ['zu'],
  'bitten': ['um'],
  'bewerben': ['um', 'auf'],
  'entschuldigen': ['für'],
  'anmelden': ['für'],
  'impfen': ['gegen'],
  'gehören': ['in'],
  'mitmachen': ['bei'],
  'beteiligen': ['an'],
  'werfen': ['mit'],
  'wissen': ['um'],
  'fühlen': ['nach'],
  'vorschlagen': ['für'],
  'entwickeln': ['zu'],
  // Verben mit Präpositionen, Runde 1 der Buchlisten (2026-12-30)
  'entstehen': ['aus'],
  'ernennen': ['zu'],
  'beglückwünschen': ['zu'],
  'erziehen': ['zu'],
  'sterben': ['an'],
  'stinken': ['nach'],
  'schmecken': ['nach'],
  // Runde 2 (2026-12-30)
  'abbringen': ['von'],
  'auffordern': ['zu'],
  'dienen': ['zu'],
  'fußen': ['auf'],
  'übersetzen': ['aus', 'in'],
  'wählen': ['zu'],
  'wetten': ['um'],
  'zögern': ['mit'],
  'warten': ['mit'],
  // Runde 3 (2026-12-30)
  'anregen': ['zu'],
  'befördern': ['zu'],
  'verleiten': ['zu'],
  'werden': ['zu'],
  'verstoßen': ['gegen'],
  'umstellen': ['auf'],
  'gliedern': ['in'],
  'versetzen': ['in'],
  'verwandeln': ['in'],
  'unterscheiden': ['in'],
  'auszeichnen': ['durch'],
};

bool _verboten(String verbText, String? person) {
  if (person == null || person.trim().isEmpty) return false;
  for (final e in keinePerson.entries) {
    if (!verbText.contains(e.key)) continue;
    for (final p in e.value) {
      for (final teil in person.split('/')) {
        if (teil.trim().startsWith('$p ')) return true;
      }
    }
  }
  return false;
}

void main() {
  test('Karten: keine Personen-Fragewörter, wo keine Person stehen kann', () {
    final fehler = <String>[];
    for (final f in Directory('assets/vocab/verb')
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.json'))) {
      final text = f.readAsStringSync();
      if (!text.contains('"frage_person": "')) continue;
      final c = jsonDecode(text) as Map<String, dynamic>;
      final d = (c['details'] as Map?) ?? const {};
      for (final feld in ['rektion', 'mit_praeposition']) {
        for (final m in (d[feld] as List?) ?? const []) {
          if (m is! Map) continue;
          final muster = '${m['muster']}';
          if (_verboten(muster, m['frage_person'] as String?)) {
            fehler.add('${c['id']}: «$muster» ⇒ ${m['frage_person']}');
          }
        }
      }
    }
    expect(fehler, isEmpty, reason: fehler.join('\n'));
  });

  test('Deck «Verben mit Präp»: keine Personen-Fragewörter, wo keine Person stehen kann', () {
    final daten = jsonDecode(
        File('assets/data/verb_praep_data.json').readAsStringSync()) as List;
    final fehler = <String>[
      for (final r in daten.cast<Map>())
        if (_verboten('${r['verb_infinitive']}',
            r['preposition_with_person'] as String?))
          '${r['id']} ${r['verb_infinitive']}: ${r['preposition_with_person']}',
    ];
    expect(fehler, isEmpty, reason: fehler.join('\n'));
  });

  // Lukas 2026-12-30 («کل اپ یک شکل»): jede Präpositionskarte trägt ihre
  // Fragewörter, und sie passen zur eigenen Präposition (Regel 25 und 28).
  test('Jede Präpositionskarte: Fragewörter vorhanden und passend', () {
    final fehler = <String>[];
    var anzahl = 0;
    for (final o in ['verb', 'nomen', 'adjektiv']) {
      for (final f in Directory('assets/vocab/$o').listSync().whereType<File>()) {
        final text = f.readAsStringSync();
        if (!text.contains('"praep_karte"')) continue;
        final c = jsonDecode(text) as Map<String, dynamic>;
        final pk = c['praep_karte'] as Map;
        final p = pk['praeposition'] as String;
        anzahl++;
        if (!pk.containsKey('frage_person')) {
          fehler.add('${c['id']}: frage_person fehlt (null, wenn keine Person)');
        }
        final wo = p == 'in' && pk['kasus'] == 'akkusativ'
            ? 'worein'
            : 'wo${'aeiouäöü'.contains(p[0]) ? 'r' : ''}$p';
        final sache = pk['frage_sache'];
        if (sache != null && sache != wo) fehler.add('${c['id']}: $sache ≠ $wo');
        final person = pk['frage_person'] as String?;
        if (person != null && !person.startsWith('$p we')) {
          fehler.add('${c['id']}: «$person» passt nicht zu «$p»');
        }
        if (_verboten('${pk['ohne_praeposition']}', person)) {
          fehler.add('${c['id']}: nach «$p» steht keine Person');
        }
      }
    }
    expect(anzahl, greaterThan(600));
    expect(fehler, isEmpty, reason: fehler.join('\n'));
  });
}
