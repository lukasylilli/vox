// FILE: tool/deck_inventar.dart
// PHASE: Wortschatz, Schritt 4 (docs/zukunft/UEBUNGEN.md) = R-2.2 Schritt 1
//        «فهرست‌برداری» (docs/PLAN_DETAIL.md → «R-2.2 — برنامه»).
// ZWECK: Nimmt aus jeder Auswendiglernen-Datei (assets/data/*.json) alle
//        Wörter bzw. Wendungen und schaut, ob es schon eine Karte gibt
//        (assets/vocab_index = Wahrheit). Ändert NICHTS — nur Bericht.
//
//   dart tool/deck_inventar.dart                 # Übersicht je Deck
//   dart tool/deck_inventar.dart --fehlend praep # fehlende Karten eines Decks
//   dart tool/deck_inventar.dart --alle praep    # alle Einträge mit Status
//
// Regeln:
//   · id nur über vokabId (vokab_schema.dart) — nie raten.
//   · Homographen: eine Karte mit Nummer (verb_x_2) oder Übersicht
//     (verb_x__alle) zählt — geprüft wird über `wort` + `wortart` der Karte.
//   · «sich …» ⇒ Verb ohne «sich» (Karten speichern das Verb ohne Pronomen).
//   · Konnektoren: Wortart steht nicht in den Deck-Daten ⇒ jede der
//     Funktionswort-Wortarten zählt (konjunktion, adverb, praeposition,
//     partikel, pronomen).
//   · NVV, Redewendungen, Redemittel ⇒ Wortart `ausdruck` (Regel 23).
import 'dart:convert';
import 'dart:io';

import 'package:vox/features/vokabular/data/vokab_schema.dart';

class Eintrag {
  Eintrag(this.wort, this.wortarten);
  final String wort;
  final List<String> wortarten;
}

const _funktionswoerter = [
  'konjunktion', 'adverb', 'praeposition', 'partikel', 'pronomen'
];

/// Deck-Schlüssel ⇒ (Name, Leser). Reihenfolge = R-2.2 Entscheidung 4.
final decks = <String, (String, List<Eintrag> Function())>{
  'praep': ('Nomen · Verb · Adjektiv + Präposition', _praep),
  'verbpraep': ('Verben mit Präpositionen', () => _verben('verb_praep_data')),
  'reflexiv': ('Reflexivverben', () => _verben('reflexiv_data')),
  'dativ': ('Dativ- und Akkusativverben', () => _verben('dativ_akkusativ_data')),
  'trennbar': ('Trennbare und untrennbare Verben', () => _verben('trennbar_data')),
  'unregelm': ('Unregelmäßige Verben', () => _verben('unregelm_verb_data')),
  'modal': ('Modalverben', _modal),
  'konnektoren': ('Satzkonnektoren', _konnektoren),
  'nvv': ('Nomen-Verb-Verbindungen', () => _ausdruecke('nvv_data', 'phrase_de')),
  'redemittel_goethe_b2': ('Redemittel Goethe B2',
      () => _ausdruecke('redemittel_goethe_b2', 'phrase_de')),
  'redemittel_oesd_b2': ('Redemittel ÖSD B2',
      () => _ausdruecke('redemittel_oesd_b2', 'phrase_de')),
  'redemittel_oesd_c1': ('Redemittel ÖSD C1',
      () => _ausdruecke('redemittel_oesd_c1', 'phrase_de')),
  'redemittel_1010': ('Redemittel 1010',
      () => _ausdruecke('redemittel_1010', 'phrase_de')),
};

dynamic _lies(String datei) =>
    jsonDecode(File('assets/data/$datei.json').readAsStringSync());

String _ohneSich(String s) =>
    s.trim().startsWith('sich ') ? s.trim().substring(5).trim() : s.trim();

List<Eintrag> _praep() {
  const art = {'verb': 'verb', 'adjective': 'adjektiv', 'noun': 'nomen'};
  return [
    for (final c in _lies('praepositionen_data') as List)
      for (final m in c['members'] as List)
        Eintrag(_ohneSich(m['lemma'] as String),
            [art[m['word_class']] ?? '${m['word_class']}']),
  ];
}

List<Eintrag> _verben(String datei) => [
      for (final v in _lies(datei) as List)
        Eintrag(_ohneSich(_kartenWort(v) ?? v['verb_infinitive'] as String),
            ['verb']),
    ];

/// Hat die Zeile ein Feld `karte` (Deck ④/⑤), zählt das Wort dieser Karte —
/// so passen auch Doppelverben («übersetzen_trennbar» ⇒ «übersetzen»).
String? _kartenWort(Map v) {
  final k = v['karte'];
  if (k is! String) return null;
  final f = File('assets/vocab/${k.substring(0, k.indexOf('_'))}/$k.json');
  if (!f.existsSync()) return null;
  return (jsonDecode(f.readAsStringSync()) as Map)['wort'] as String?;
}

List<Eintrag> _modal() => [
      for (final v in (_lies('modalverben_data') as Map)['verbs'] as List)
        Eintrag(v['infinitive'] as String, ['verb']),
    ];

List<Eintrag> _konnektoren() => [
      for (final k in _lies('konnektoren_data') as List)
        Eintrag(k['connector'] as String, _funktionswoerter),
    ];

/// Sucht die erste Liste mit Objekten, die [feld] haben (Dateien sind
/// unterschiedlich verschachtelt).
List<Map> _objekteMit(dynamic d, String feld) {
  final out = <Map>[];
  void geh(dynamic x) {
    if (x is Map) {
      if (x[feld] is String) {
        out.add(x);
        return;
      }
      x.values.forEach(geh);
    } else if (x is List) {
      x.forEach(geh);
    }
  }

  geh(d);
  return out;
}

List<Eintrag> _ausdruecke(String datei, String feld) => [
      for (final o in _objekteMit(_lies(datei), feld))
        Eintrag(o[feld] as String, ['ausdruck']),
    ];

/// Basis-ids aller Karten (ohne Homograph-Nummer).
Set<String> _vorhandeneIds() {
  final ids = <String>{};
  for (final f in Directory('assets/vocab_index').listSync()) {
    final name = f.uri.pathSegments.last;
    if (!RegExp(r'^[a-z]\.json$').hasMatch(name)) continue;
    final d = jsonDecode(File(f.path).readAsStringSync()) as Map;
    for (final k in d['karten'] as List) {
      ids.add(vokabId(k['wortart'] as String, k['wort'] as String));
      ids.add(k['id'] as String);
    }
  }
  return ids;
}

String? _kartenId(Eintrag e, Set<String> ids) {
  for (final w in e.wortarten) {
    final id = vokabId(w, e.wort);
    if (ids.contains(id)) return id;
  }
  return null;
}

void main(List<String> args) {
  final ids = _vorhandeneIds();
  final modus = args.isNotEmpty ? args[0] : '';
  if (modus == '--fehlend' || modus == '--alle') {
    final key = args.length > 1 ? args[1] : '';
    final deck = decks[key];
    if (deck == null) {
      stderr.writeln('Deck unbekannt. Möglich: ${decks.keys.join(', ')}');
      exit(2);
    }
    final gesehen = <String>{};
    for (final e in deck.$2()) {
      final schluessel = '${e.wortarten.first}|${e.wort}';
      if (!gesehen.add(schluessel)) continue;
      final id = _kartenId(e, ids);
      if (modus == '--alle') {
        print('${id == null ? '✗' : '✓'} ${e.wort}  (${id ?? e.wortarten.first})');
      } else if (id == null) {
        print('${e.wort}  (${e.wortarten.length == 1 ? e.wortarten.first : 'Konnektor'})');
      }
    }
    return;
  }
  var summeAlle = 0, summeFehlt = 0;
  print('Deck | Einträge (ohne Doppelte) | mit Karte | ohne Karte');
  for (final MapEntry(:key, :value) in decks.entries) {
    final gesehen = <String>{};
    var mit = 0, ohne = 0;
    for (final e in value.$2()) {
      if (!gesehen.add('${e.wortarten.first}|${e.wort}')) continue;
      _kartenId(e, ids) == null ? ohne++ : mit++;
    }
    summeAlle += mit + ohne;
    summeFehlt += ohne;
    print('$key  ${value.$1} | ${mit + ohne} | $mit | $ohne');
  }
  print('Summe | $summeAlle | ${summeAlle - summeFehlt} | $summeFehlt');
}
