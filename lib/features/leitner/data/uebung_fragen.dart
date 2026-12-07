// FILE: lib/features/leitner/data/uebung_fragen.dart
// PHASE: X.5 / Wortschatz 4ح Stufe 5 — die fünf Übungen (Lukas 2026-12-06)
// PURPOSE: Fragen aus den DATEN der Karte (Prinzip 7) — nur Index-Einträge:
//          · praep_praeposition  «sich freuen ___» ⇒ auf
//          · praep_kasus         «sich freuen auf ___» ⇒ Akk / Dat
//          · praep_fragewort     Fragewort für Sache / Person
//          · familie_formen      eine Form gezeigt, eine andere gefragt
//            (Fortschritt auf der GEFRAGTEN Karte — Entscheidung 6)
//          · familie_luecke      dieselbe Frage als Lücke in einem Satz
//            der Karte (Index-Feld `luecke`, vokab_index.dart)
//          Jede Übung hat ihren eigenen Leitner-Stand (Prinzip 6).
//          Schachtel 1–2 ⇒ Auswahl, ab 3 ⇒ Schreiben (Entscheidung 2);
//          AUSNAHME (Lukas 2026-12-07): familie_formen / familie_luecke
//          immer Schreiben — die Antwort sieht man der Frage an («suchen
//          nach» ⇒ «die Suche nach»), eine Auswahl wäre keine Frage.
//          Regel: [uebungenImmerSchreiben].
//          Schreiben wird GENAU verglichen (Entscheidung 5).
//          Rein (ohne Flutter) — test/uebung_fragen_test.dart.
import 'dart:math';

import '../../vokabular/data/wort_familie.dart' show wortartReihe;
import 'kasus_fragen.dart';

export 'kasus_fragen.dart' show uebungenKasus;

const uebungPraeposition = 'praep_praeposition';
const uebungKasus = 'praep_kasus';
const uebungFragewort = 'praep_fragewort';
const uebungFamilieFormen = 'familie_formen';
const uebungFamilieLuecke = 'familie_luecke';
// Deck ③ Dativ und Akkusativ Verben (Lukas 2026-12-07) — Regel 30:
const uebungKasusTyp = 'kasus_typ';
const uebungKasusArtikel = 'kasus_artikel';
const uebungKasusPronomen = 'kasus_pronomen';
const uebungKasusStellung = 'kasus_stellung';
const uebungStammformen = 'stammformen';

/// Übungen, die NIE Auswahl sind (Lukas 2026-12-07): die richtige Antwort
/// wäre unter den Optionen offensichtlich (gleicher Wortstamm wie die Frage).
const uebungenImmerSchreiben = {uebungFamilieFormen, uebungFamilieLuecke};

/// Die neuen Übungen in Anzeigereihenfolge.
const uebungenNeu = [
  uebungPraeposition,
  uebungKasus,
  uebungFragewort,
  uebungFamilieFormen,
  uebungFamilieLuecke,
  uebungKasusTyp,
  uebungKasusArtikel,
  uebungKasusPronomen,
  uebungKasusStellung,
  uebungStammformen,
];

/// Häufige feste Präpositionen — Ablenker für die Auswahl.
const _praepositionen = [
  'an', 'auf', 'aus', 'bei', 'für', 'gegen', 'in', 'mit', 'nach', 'über',
  'um', 'unter', 'von', 'vor', 'zu', 'als', 'gegenüber',
];

const _kasusText = {
  'akkusativ': 'Akkusativ',
  'dativ': 'Dativ',
  'genitiv': 'Genitiv',
  'nominativ': 'Nominativ',
};

/// Eine gestellte Frage. [optionen] leer ⇒ Schreiben.
class UebungFrage {
  const UebungFrage({
    required this.wortId,
    required this.uebung,
    required this.frage,
    required this.antwort,
    this.hinweis,
    this.optionen = const [],
    this.gezeigt,
    this.bausteine = const [],
  });

  /// Karte, deren Stand bewertet wird.
  final String wortId;
  final String uebung;

  /// Deutscher Text der Frage («sich freuen ___»).
  final String frage;

  /// Situationshinweis (fa/en) oder Wortart der gesuchten Form.
  final Map<String, String>? hinweis;
  final String antwort;
  final List<String> optionen;

  /// Bei familie_formen: id der gezeigten Karte.
  final String? gezeigt;

  /// Bausteine zum Ordnen («چیدن تکه‌ها»): angetippt in Reihenfolge,
  /// mit Leerzeichen verbunden ⇒ muss [antwort] ergeben.
  final List<String> bausteine;

  bool get ordnen => bausteine.isNotEmpty;
  bool get schreiben => optionen.isEmpty && bausteine.isEmpty;

  /// Genau wie gespeichert — nur Leerzeichen am Rand zählen nicht.
  bool richtig(String eingabe) => eingabe.trim() == antwort;
}

Map<String, dynamic>? _pk(Map<String, dynamic> e) {
  final pk = e['praep_karte'];
  return pk is Map ? pk.cast<String, dynamic>() : null;
}

/// Andere Präpositionskarten derselben Mutter mit ANDERER Wortart
/// (die Formen, nach denen familie_formen fragen kann).
List<Map<String, dynamic>> _geschwister(
    Map<String, dynamic> e, Map<String, Map<String, dynamic>> byId) {
  final mutter = byId[e['uebersicht_id'] as String? ?? ''];
  if (mutter == null) return const [];
  return [
    for (final id in (mutter['bedeutungen_ids'] as List?) ?? const [])
      if (byId[id] case final g?)
        if (g['id'] != e['id'] &&
            g['wortart'] != e['wortart'] &&
            _pk(g) != null &&
            wortartReihe.contains(g['wortart']))
          g,
  ];
}

/// Gibt es für diese Karte eine Frage dieser Übung?
bool uebungPasst(String uebung, Map<String, dynamic>? e,
    Map<String, Map<String, dynamic>> byId) {
  if (e == null) return false;
  if (uebungenKasus.contains(uebung)) return kasusUebungPasst(uebung, e, byId);
  final pk = _pk(e);
  if (pk == null) return false;
  return switch (uebung) {
    uebungPraeposition => true,
    uebungKasus => pk['kasus'] == 'akkusativ' || pk['kasus'] == 'dativ',
    uebungFragewort => pk['frage_sache'] is String,
    uebungFamilieFormen => _geschwister(e, byId).isNotEmpty,
    uebungFamilieLuecke =>
      e['luecke'] is Map && _geschwister(e, byId).isNotEmpty,
    _ => false,
  };
}

List<String> _mitAblenkern(
    String richtig, Iterable<String> pool, Set<String> verboten, Random r) {
  final kandidaten = [
    for (final p in pool)
      if (p != richtig && !verboten.contains(p)) p
  ]..shuffle(r);
  return [richtig, ...kandidaten.take(3)]..shuffle(r);
}

/// Baut die Frage. [schreiben] = Schachtel ab 3. [pool] = Einträge des
/// Decks (für Ablenker bei familie_formen). null ⇒ passt nicht.
UebungFrage? uebungFrage(
  String uebung,
  Map<String, dynamic> e,
  Map<String, Map<String, dynamic>> byId, {
  required bool schreiben,
  Random? zufall,
  Iterable<Map<String, dynamic>> pool = const [],
}) {
  if (!uebungPasst(uebung, e, byId)) return null;
  final r = zufall ?? Random();
  if (uebungenKasus.contains(uebung)) {
    return kasusUebungFrage(uebung, e, byId, schreiben: schreiben, zufall: r);
  }
  final pk = _pk(e)!;
  final id = e['id'] as String;
  final ohne = pk['ohne_praeposition'] as String;
  final praep = pk['praeposition'] as String;
  final hv = e['hinweis_vorne'];
  final hinweis = hv is Map
      ? {'fa': '${hv['fa']}', 'en': '${hv['en']}'}
      : null;

  // Präpositionen der Schwesterkarten mit gleicher Vorderseite wären
  // ebenfalls «richtig» — nie als Ablenker.
  Set<String> gleicheVorderseite() => {
        for (final g in byId.values)
          if (_pk(g) case final p?)
            if (p['ohne_praeposition'] == ohne && g['id'] != id)
              p['praeposition'] as String,
      };

  switch (uebung) {
    case uebungPraeposition:
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: '$ohne ___',
        hinweis: hinweis,
        antwort: praep,
        optionen: schreiben
            ? const []
            : _mitAblenkern(praep, _praepositionen, gleicheVorderseite(), r),
      );
    case uebungKasus:
      final k = _kasusText[pk['kasus']]!;
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: '$ohne $praep + ___',
        hinweis: hinweis,
        antwort: k,
        optionen: const ['Akkusativ', 'Dativ'],
      );
    case uebungFragewort:
      final person = pk['frage_person'];
      final nachPerson = person is String && r.nextBool();
      final antwort = nachPerson ? person : pk['frage_sache'] as String;
      // Lukas 2026-12-07: die Präposition steht in der Frage — Optionen mit
      // ANDEREN Präpositionen verraten die Antwort. Daher dieselbe
      // Präposition, geprüft wird das Wissen: Person ⇒ wen oder wem?
      // Sache ⇒ wo- oder wor-? (oder umgangssprachlich «über was»).
      final alle = nachPerson
          ? {
              antwort,
              if (antwort.endsWith(' wen'))
                '${antwort.substring(0, antwort.length - 4)} wem'
              else if (antwort.endsWith(' wem'))
                '${antwort.substring(0, antwort.length - 4)} wen',
            }
          : {
              antwort,
              'wo$praep',
              'wor$praep',
              '$praep was',
            };
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: '${e['wort']} — ${nachPerson ? '👤' : '📦'} ___?',
        hinweis: {
          'fa': nachPerson ? 'سؤال برای شخص' : 'سؤال برای چیز',
          'en': nachPerson ? 'question about a person' : 'question about a thing',
        },
        antwort: antwort,
        optionen: schreiben ? const [] : ([...alle]..shuffle(r)),
      );
    case uebungFamilieFormen:
      // Gezeigt: eine Form der Familie; gefragt: DIESE Karte (ihr Stand).
      final gez = (_geschwister(e, byId)..shuffle(r)).first;
      final art = e['wortart'] as String;
      final antwort = e['wort'] as String;
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: '${gez['wort']}  ⇒  ${_artName[art]} ?',
        hinweis: {'fa': _artFa[art]!, 'en': _artName[art]!},
        antwort: antwort,
        gezeigt: gez['id'] as String,
        // immer getippt (uebungenImmerSchreiben)
      );
    case uebungFamilieLuecke:
      // Dieselbe Frage wie familie_formen, aber als Lücke in einem Satz
      // der Karte (vokabLueckeAusKarte): gezeigt die andere Form, gesucht
      // das Wort im Satz, genau wie dort geschrieben.
      final gez = (_geschwister(e, byId)..shuffle(r)).first;
      final art = e['wortart'] as String;
      final l = (e['luecke'] as Map).cast<String, dynamic>();
      final antwort = l['antwort'] as String;
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: '${gez['wort']}  ⇒  ${_artName[art]}\n\n${l['satz']}',
        hinweis: {'fa': _artFa[art]!, 'en': _artName[art]!},
        antwort: antwort,
        gezeigt: gez['id'] as String,
        // immer getippt (uebungenImmerSchreiben)
      );
  }
  return null;
}

const _artName = {'verb': 'Verb', 'nomen': 'Nomen', 'adjektiv': 'Adjektiv'};
const _artFa = {'verb': 'فعل', 'nomen': 'اسم', 'adjektiv': 'صفت'};
