// FILE: lib/features/vokabular/data/vokab_index.dart
// PHASE: فاز V, Schritt V.2 (2026-09-16)
// PURPOSE: Der WORTINDEX — genau die Felder, die Liste, Suche, Zähler und
//          Symbol brauchen. Die volle Karte (Beispiele, Konjugation,
//          Wortnetz …) wird erst beim Öffnen EINES Worts geladen.
//
// IN STÜCKEN (2026-11-16, PLAN «⚠️ مقیاس»): der Index liegt nicht mehr in
// EINER Datei, sondern je Anfangsbuchstabe in einer
// (`assets/vocab_index/<a…z|0>.json`) plus Liste `stuecke.json`.
// Grund, gemessen an 22.029 Karten: die eine Datei war 5,1 MB (0,96 MB
// komprimiert) und änderte sich mit JEDER Wortrunde — jeder Nutzer lud sie
// nach jeder Runde ganz neu. Jetzt ändert eine Runde nur die Stücke ihrer
// Buchstaben (größtes Stück 0,13 MB komprimiert); der Offline-Worker lädt
// nur Geändertes nach (Revision je Datei, tool/pwa/workbox_config.cjs).
//
// WARUM: Vorher las die App beim Start JEDE Datei aus assets/vocab/ — im
// Browser ist das eine Netzanfrage je Wort. Bei ~26.200 Wörtern startet die
// App so nicht mehr (Audit 2026-09-15, sichere Grenze ~500). Jetzt: EINE
// Anfrage je Index-Stück (~220 Byte je Wort, gemessen an den echten Karten),
// eine weitere je geöffnetem Wort.
//
// ⚠️ Reines Dart (kein Flutter): `tool/vokab_index.dart` nutzt dieselben
// Funktionen beim Bauen, die App beim Lesen — EINE Quelle für das Format.
//
// ⚠️ Der Index wird NIE von Hand geschrieben und NIE committet. Jeder
// GitHub-Workflow baut ihn direkt vor `flutter analyze` neu
// (`dart run tool/vokab_index.dart`); er kann deshalb nicht veralten.
//
// ⚠️ Wortdaten und Nutzerdaten bleiben getrennt: der Index enthält keinen
// Leitner-Stand und keine Listen — die liegen in drift (فاز S).
import 'dart:convert';

import '../../../core/grammatikon/wortgruppen.dart'
    show hatUntrennbareVorsilbe, istGemischtesVerb, keinPartizip, keinVerbAlsNomen;
import '../../../core/wort/wort_form.dart' show ohneNomenArtikel;
import 'vokab_schema.dart' show vokabBedeutungen, vokabId, vokabWortarten;

/// Erhöhen, sobald sich die Form des Index ändert. Die App liest nur genau
/// diese Fassung — Index und App entstehen im selben Bau, passen also immer.
const int vokabIndexVersion = 6; // 2: Einordnung (F.5) · 3: homograph_nr · 4: bedeutungen (L.4) · 5: Übersichtskarten (Vier Fälle) · 6: in Stücken

/// Asset-Ordner des Index (in pubspec.yaml eingetragen, in .gitignore
/// ausgenommen): je Stück eine Datei, dazu [vokabIndexStueckeDatei].
const String vokabIndexOrdner = 'assets/vocab_index';

/// Liste der Stücke: `{version, anzahl, stuecke: [<Asset-Pfad>, …]}`. Die App
/// liest zuerst diese Datei und fragt nur Stücke an, die es gibt.
const String vokabIndexStueckeDatei = '$vokabIndexOrdner/stuecke.json';

/// Wo der Index bis Fassung 5 lag (EINE Datei). Nur der Wächter L.1a liest
/// das noch: eine veröffentlichte Seite kann diese ältere Ablage haben.
const String vokabIndexAltPfad = 'assets/vocab_index.json';

/// Name des Stücks für alle ids, die nicht mit a–z beginnen.
const String vokabIndexRestStueck = '0';

/// Stück (Asset-Pfad), in dem der Eintrag [id] der Wortart [wortart] steht:
/// erster Buchstabe der id NACH der Wortart (`nomen_bank_2` ⇒ «b»). Die id
/// kennt keine Umlaute und keinen Artikel ([vokabId]) ⇒ 26 Stücke + Rest.
/// Alle Karten einer Homograph-Familie und ihre Übersichtskarte «الف»
/// beginnen gleich und liegen deshalb immer im SELBEN Stück.
String vokabIndexStueck(String wortart, String id) {
  final rest = id.startsWith('${wortart}_') ? id.substring(wortart.length + 1) : id;
  final c = rest.isEmpty ? 0 : rest.codeUnitAt(0);
  final name = (c >= 0x61 && c <= 0x7a)
      ? String.fromCharCode(c)
      : vokabIndexRestStueck;
  return '$vokabIndexOrdner/$name.json';
}

/// Ordner der vollen Karten: `assets/vocab/<wortart>/<id>.json`.
const String vokabKartenOrdner = 'assets/vocab';

/// Felder aus `details`, die die Liste braucht — Symbol und Farbe entstehen im
/// GrammatikonResolver genau aus diesen Feldern.
///
/// ⚠️ Liest der Resolver ein NEUES details-Feld, gehört es hierher.
/// `test/vokab_index_test.dart` vergleicht dafür an jeder echten Karte das
/// Symbol aus der vollen Karte mit dem aus dem Index-Eintrag.
const vokabIndexDetailFelder = <String>[
  'genus',
  'typ',
  'regelmaessig',
  'trennbar',
  'modalverb',
  'kasus',
  'untertyp',
  // Verbformen (Lukas 2026-12-16): gemischt / unregelmäßig im Symbol.
  'verbklasse',
];

/// Wo die volle Karte liegt. Die App leitet den Pfad hieraus ab — deshalb
/// prüft [vokabIndexBauen], dass jede Datei genau dort liegt.
String vokabKartenPfad(String wortart, String id) =>
    '$vokabKartenOrdner/$wortart/$id.json';

/// Ordner der vollen Karten in der veröffentlichten Web-App (V.5): die
/// Dateien aus [vokabKartenOrdner] werden beim Bau nach `build/web/karten/`
/// kopiert — NICHT als Flutter-Asset, damit sie nicht im Asset-Verzeichnis
/// stehen, das jeder Nutzer beim Start lädt.
const String vokabKartenWebOrdner = 'karten';

/// Adresse einer vollen Karte relativ zur App (`<base>/karten/<wortart>/<id>.json`).
String vokabKartenWebPfad(String wortart, String id) =>
    '$vokabKartenWebOrdner/$wortart/$id.json';

/// Volle Karte → Index-Eintrag. Gleiche Schlüssel wie die Karte, damit
/// WortCard und Suche beides ohne Unterschied lesen.
///
/// Bewusst NICHT enthalten: `box`/`nextReviewDate` (Lernstand gehört dem
/// Nutzer, nicht dem Wort) und alles, was nur die Wort-Seite zeigt.
Map<String, dynamic> vokabIndexEintrag(Map<String, dynamic> karte) {
  final details =
      (karte['details'] as Map?)?.cast<String, dynamic>() ?? const {};
  final ueb =
      (karte['uebersetzung'] as Map?)?.cast<String, dynamic>() ?? const {};
  return {
    'id': karte['id'],
    'wort': karte['wort'],
    'wortart': karte['wortart'],
    if (karte['niveau'] != null) 'niveau': karte['niveau'],
    'uebersetzung': {
      for (final sprache in const ['fa', 'en'])
        if (ueb[sprache] != null) sprache: ueb[sprache],
    },
    'details': {
      for (final feld in vokabIndexDetailFelder)
        if (details[feld] != null) feld: details[feld],
      // untrennbar im Symbol (GrammatikonResolver.verbForm) braucht nur das
      // Präfix selbst — Grundverb/Wechselpräfix bleiben in der vollen Karte.
      if (details['praefix'] is Map &&
          (details['praefix'] as Map)['praefix'] != null)
        'praefix': {'praefix': (details['praefix'] as Map)['praefix']},
      // Fürs Symbol aus dem Partizip II erkannt (die Stammformen stehen nur
      // auf der vollen Karte): beginnen, nachdenken über.
      if (karte['wortart'] == 'verb') ...{
        if (details['praefix'] == null &&
            hatUntrennbareVorsilbe(karte['wort'] as String? ?? '', details))
          'untrennbar': true,
        if (details['verbklasse'] == null &&
            istGemischtesVerb(karte['wort'] as String? ?? '', details))
          'gemischt': true,
      },
    },
    // Symbol eines Nomens (Lukas 2026-12-28): aus einem Adjektiv gemacht.
    // Verb/Partizip ergänzt [vokabWortbildungSetzen] mit Blick auf alle Verben.
    if (details['deklinationstyp'] == 'adjektivisch') 'wortbildung': 'adjektiv',
    // Bedeutungen (Regel 20): Liste und Lernkarte nummerieren sie, ohne die
    // volle Karte zu laden. Nur wenn es mindestens zwei gibt.
    'bedeutungen': ?vokabBedeutungen(karte),
    // Einordnung (فاز F.5) — für die Filter Berufe/Respektlos/Veraltet;
    // nur wenn gesetzt, damit der Index klein bleibt. «anstoessig» nur mit
    // der Stufe (die Erklärung zeigt die Wort-Seite aus der vollen Karte).
    if ((karte['berufe'] as List?)?.isNotEmpty ?? false)
      'berufe': karte['berufe'],
    if (karte['anstoessig'] is Map)
      'anstoessig': {'stufe': (karte['anstoessig'] as Map)['stufe']},
    if (karte['zeitlich'] != null) 'zeitlich': karte['zeitlich'],
    // Verben mit Präfix (Filter + Standard-Deck, Lukas 2026-12-07):
    // trennbar = jedes trennbare Verb; untrennbar = untrennbar UND mit
    // Vorsilbe (Regel 22 «praefix») — ohne «praefix» wissen wir es nicht.
    'praefix_art': ?vokabPraefixArt(karte),
    // Kartenfamilie (Prompt-Regel 27, Lukas 2026-12-06): zu welcher
    // Mutterkarte die Karte gehört (Grund-id des Mutterworts).
    if (karte['mutter'] is String) 'mutter': karte['mutter'],
    // Regel 28: Lernkarte vorne nur das Wort ohne Präposition (+ Hinweis).
    if (karte['praep_karte'] is Map) 'praep_karte': karte['praep_karte'],
    if (karte['hinweis_vorne'] is Map) 'hinweis_vorne': karte['hinweis_vorne'],
    // Übung 5 (Lukas 2026-12-06): ein Deck-Satz mit Lücke für das Wort.
    'luecke': ?vokabLueckeAusKarte(karte),
    // Regel 30 (Deck ③, Lukas 2026-12-07): Kasus des Verbs + Fragewörter,
    // dazu die Sätze mit Kasusrollen und die drei Stammformen — die
    // Übungen «welcher Kasus», «Artikel», «Pronomen», «Reihenfolge»,
    // «Stammformen» brauchen nur den Index (Prinzip 7).
    if (karte['kasus_karte'] is Map) ...{
      'kasus_karte': karte['kasus_karte'],
      'kasus_saetze': vokabKasusSaetze(karte),
    },
    // Deck ⑤ (Lukas 2026-12-09): Vorsilbe + Grundverb für die Übungen
    // «trennbar?», «Partizip II», «zu-Infinitiv», «Grundverb + Vorsilbe»
    // (trennbar_fragen.dart) — nur wo die Karte es ausdrücklich sagt.
    'praefix': ?vokabPraefixEintrag(karte),
    // Deck ⑥ (Lukas 2026-12-09, 4ط): Formen für die sechs Übungen der
    // unregelmäßigen Verben (unregelm_fragen.dart) — nur auf der Karte der
    // Deck-Bedeutung (trägt den Deck-Satz, quelle «unregelm_verben»).
    'unregelm': ?vokabUnregelmEintrag(karte),
    // Deck ⑦ (Lukas 2026-12-14, ۴ی): Konjugationstabellen für die sechs
    // Übungen der Modalverben (modal_fragen.dart) — nur auf den Karten der
    // Deck-Zeilen (tragen den Deck-Hinweis, quelle «modalverben»).
    'modal': ?vokabModalEintrag(karte),
    // Die drei Stammformen: Deck ③ (kasus_karte), Deck ④ («wäscht sich ·
    // wusch sich · hat sich gewaschen» — die Übung setzt «sich» selbst
    // ein, reflexiv_fragen.dart) und Deck ⑤ (Verben mit Vorsilbe).
    if (karte['kasus_karte'] is Map ||
        const {'obligatorisch', 'optional'}.contains(details['reflexiv']) ||
        vokabPraefixEintrag(karte) != null ||
        vokabUnregelmEintrag(karte) != null ||
        // Deck ⑨ (Lukas 2026-12-21): zv_formen auf den zehn Verbkarten.
        ((karte['deck_hinweise'] as List?) ?? const [])
            .any((h) => h is Map && h['quelle'] == 'positionsverben'))
      'formen3': ?vokabFormen3(karte),
    // Zusammenfassungskarte: Formen/Präpositionen für Liste und Lernkarte;
    // Satzkarte (Deck ③): Satz + Kasusrollen.
    if (karte['wortart'] == 'zusammenfassung')
      'zusammenfassung': {
        for (final f in const [
          'deck', 'mutter', 'formen', 'praepositionen', 'karten', 'satz',
          'kasus_rollen',
        ])
          if (details[f] != null) f: details[f],
      },
  };
}

/// Herkunft der Nomen für ihr Symbol (docs/zukunft/SYMBOLE.md Punkt 5), ins
/// Feld `wortbildung` der Index-Einträge:
///   'verb'      — «das» + genau der Infinitiv einer Verbkarte (das Leben)
///   'partizip1' — adjektivisch + Partizip I einer Verbkarte (der Reisende)
///   'partizip2' — adjektivisch + Partizip II einer Verbkarte (die Befragte)
///   'adjektiv'  — sonst adjektivisch (das Gute)
/// Adjektive bekommen 'partizip1'/'partizip2', wenn sie genau das Partizip
/// einer Verbkarte sind (spannend, interessiert an).
/// Ohne passende Verbkarte bleibt es beim einfacheren Symbol — nie raten.
/// Kommt die Verbkarte später dazu, ändert sich das Symbol von selbst.
void vokabWortbildungSetzen(
    List<Map<String, dynamic>> eintraege, Iterable<Map<String, dynamic>> karten) {
  final infinitive = <String>{}, partizip1 = <String>{}, partizip2 = <String>{};
  for (final k in karten) {
    if (k['wortart'] != 'verb') continue;
    infinitive.add((k['wort'] as String).replaceFirst(RegExp('^sich '), ''));
    final d = k['details'];
    if (d is! Map) continue;
    if (d['partizip1'] case final String p) partizip1.add(p.trim());
    if (d['stammformen'] case {'partizip2': final String p}) {
      partizip2.add(p.trim());
    }
  }
  for (final e in eintraege) {
    final wort = e['wort'] as String;
    if (e['wortart'] == 'adjektiv') {
      // Partizip als Adjektiv, auch mit Präposition: interessiert an.
      final adjektiv = wort.split(' ').first;
      if (keinPartizip.contains(adjektiv)) continue;
      if (partizip1.contains(adjektiv)) {
        e['wortbildung'] = 'partizip1';
      } else if (partizip2.contains(adjektiv)) {
        e['wortbildung'] = 'partizip2';
      }
      continue;
    }
    if (e['wortart'] != 'nomen') continue;
    final teile = wort.split(' ');
    // Ohne Artikel: Ortsname (Baden). Mit Präposition: das Treffen mit.
    if (teile.length != 2 && !(teile.length > 2 && e['praep_karte'] is Map)) {
      continue;
    }
    final klein = teile[1].toLowerCase();
    if (e['wortbildung'] == 'adjektiv') {
      if (!klein.endsWith('e')) continue;
      final stamm = klein.substring(0, klein.length - 1);
      if (partizip1.contains(stamm)) {
        e['wortbildung'] = 'partizip1';
      } else if (partizip2.contains(stamm)) {
        e['wortbildung'] = 'partizip2';
      }
    } else if (teile[0] == 'das' &&
        infinitive.contains(klein) &&
        !keinVerbAlsNomen.contains(wort)) {
      e['wortbildung'] = 'verb';
    }
  }
}

/// Alle Sätze der Karte mit Kasusrollen (Regel 22) — Deck-Sätze zuerst.
/// `{satz, dativ: [...], akkusativ: [...]}`; Rollen, die nicht wörtlich im
/// Satz stehen, fallen weg (nie raten).
List<Map<String, dynamic>> vokabKasusSaetze(Map<String, dynamic> karte) {
  final details = (karte['details'] as Map?) ?? const {};
  final quellen = <Map>[
    for (final w in (karte['weitere_beispiele'] as List?) ?? const [])
      if (w is Map) w,
    for (final m in (details['rektion'] as List?) ?? const [])
      if (m is Map && m['beispiel'] is String)
        {'satz': m['beispiel'], 'kasus_rollen': m['kasus_rollen']},
    for (final b in (karte['beispiele'] as List?) ?? const [])
      if (b is Map) b,
  ];
  final aus = <Map<String, dynamic>>[];
  final gesehen = <String>{};
  for (final q in quellen) {
    final satz = q['satz'];
    final r = q['kasus_rollen'];
    if (satz is! String || r is! Map || !gesehen.add(satz)) continue;
    final e = <String, dynamic>{'satz': satz};
    for (final k in const ['dativ', 'akkusativ']) {
      final teile = [
        for (final t in (r[k] as List?) ?? const [])
          if (t is String && t.isNotEmpty && satz.contains(t)) t,
      ];
      if (teile.isNotEmpty) e[k] = teile;
    }
    if (e.length > 1) aus.add(e);
  }
  return aus;
}

/// Präsens (er/sie/es) · Präteritum · Perfekt («gibt», «gab», «hat
/// gegeben») aus Konjugation und Stammformen. Fehlt etwas ⇒ null.
Map<String, String>? vokabFormen3(Map<String, dynamic> karte) {
  final d = (karte['details'] as Map?) ?? const {};
  final praes = ((d['konjugation'] as Map?)?['praesens'] as Map?)?['er_sie_es'];
  final praet = ((d['konjugation'] as Map?)?['praeteritum'] as Map?)?['er_sie_es'];
  final p2 = (d['stammformen'] as Map?)?['partizip2'];
  final hv = d['hilfsverb'];
  if (praes is! String || praet is! String || p2 is! String) return null;
  final hilfs = switch (hv) { 'sein' => 'ist', 'haben' => 'hat', _ => null };
  if (hilfs == null) return null;
  return {'praesens': praes, 'praeteritum': praet, 'perfekt': '$hilfs $p2'};
}

/// Kasusmuster für Lernkarte und Liste («+ Dativ · Wem?»), Regel 30.
String? vokabKasusMuster(Map<String, dynamic> eintrag) {
  final kk = eintrag['kasus_karte'];
  if (kk is! Map) return null;
  final kasus = switch (kk['typ']) {
    'dativ' => '+ Dativ',
    'akkusativ' => '+ Akkusativ',
    'dativ_akkusativ' => '+ Dativ + Akkusativ',
    _ => null,
  };
  if (kasus == null) return null;
  final fragen = [
    for (final f in (kk['fragen'] as List?) ?? const [])
      if (f is String && f.isNotEmpty) '${f[0].toUpperCase()}${f.substring(1)}?',
  ];
  return fragen.isEmpty ? kasus : '$kasus · ${fragen.join(' ')}';
}

/// Übung «Lücke im Satz» (X.5, Lukas 2026-12-06): aus einem Satz der Karte
/// — zuerst die Deck-Sätze, dann Muster-Beispiele, dann die Beispiele —
/// der erste, in dem das Wort der Präpositionskarte als ganzes Wort steht
/// (Verb: auch eine Form aus der Konjugation). `satz` hat «___» statt des
/// Worts, `antwort` ist das Wort genau wie im Satz. Sonst null.
Map<String, dynamic>? vokabLueckeAusKarte(Map<String, dynamic> karte) {
  final pk = karte['praep_karte'];
  if (pk is! Map || pk['ohne_praeposition'] is! String) return null;
  final ohne = (pk['ohne_praeposition'] as String)
      .replaceFirst(RegExp(r'^(sich|der|die|das) '), '')
      .trim();
  if (ohne.isEmpty || ohne.contains(' ')) return null;
  final details = (karte['details'] as Map?) ?? const {};
  final formen = <String>{ohne};
  if (karte['wortart'] == 'verb') {
    final konj = details['konjugation'];
    if (konj is Map) {
      for (final teil in const ['praesens', 'praeteritum']) {
        final t = konj[teil];
        if (t is Map) {
          for (final v in t.values) {
            if (v is String && v.trim().isNotEmpty) {
              formen.add(v.trim().split(RegExp(r'\s+')).first);
            }
          }
        }
      }
    }
    final st = details['stammformen'];
    if (st is Map && st['partizip2'] is String) formen.add(st['partizip2'] as String);
  }
  final saetze = <Map>[
    for (final w in (karte['weitere_beispiele'] as List?) ?? const [])
      if (w is Map) w,
    for (final feld in const ['rektion', 'mit_praeposition'])
      for (final m in (details[feld] as List?) ?? const [])
        if (m is Map && m['beispiel'] is String)
          {'satz': m['beispiel'], 'uebersetzung': m['uebersetzung']},
    for (final b in (karte['beispiele'] as List?) ?? const [])
      if (b is Map) b,
  ];
  final praep = pk['praeposition'];
  for (final s in saetze) {
    final satz = s['satz'];
    if (satz is! String || praep is! String) continue;
    // Nur Sätze mit der Präposition dieser Karte (sonst passt der Satz zu
    // einer Schwesterkarte).
    if (!RegExp('(^|[^\\p{L}])${RegExp.escape(praep)}(?=[^\\p{L}]|\$)',
            caseSensitive: false, unicode: true)
        .hasMatch(satz)) {
      continue;
    }
    for (final f in formen) {
      final m = RegExp('(?<![\\p{L}])${RegExp.escape(f)}(?![\\p{L}])',
              unicode: true)
          .firstMatch(satz);
      if (m == null) continue;
      return {
        'satz': satz.replaceRange(m.start, m.end, '___'),
        'antwort': m.group(0),
        if (s['uebersetzung'] is Map) 'uebersetzung': s['uebersetzung'],
      };
    }
  }
  return null;
}

/// Wird geworfen, wenn aus den Karten kein verlässlicher Index entsteht.
/// Enthält ALLE Gründe auf einmal, nicht nur den ersten.
class VokabIndexFehler implements Exception {
  final List<String> gruende;
  const VokabIndexFehler(this.gruende);
  @override
  String toString() => 'VokabIndexFehler:\n${gruende.join('\n')}';
}

/// (Pfad → volle Karte) → alle Index-Einträge, sortiert ([vokabIndexZusammen]).
///
/// Wirft [VokabIndexFehler], wenn eine Karte keine id/wortart/wort hat, eine
/// unbekannte Wortart trägt, nicht unter [vokabKartenPfad] liegt oder ihre id
/// doppelt vorkommt. Lieber ein roter Bau als eine Wort-Seite, die ins Leere
/// zeigt.
List<Map<String, dynamic>> vokabIndexEintraege(
    Map<String, Map<String, dynamic>> kartenNachPfad) {
  final fehler = <String>[];
  final gesehen = <String, String>{};
  final eintraege = <Map<String, dynamic>>[];
  final volleKarten = <String, Map<String, dynamic>>{};

  final pfade = kartenNachPfad.keys.toList()..sort();
  for (final pfad in pfade) {
    final karte = kartenNachPfad[pfad]!;
    final id = karte['id'];
    final wortart = karte['wortart'];
    final wort = karte['wort'];
    if (id is! String || id.isEmpty) {
      fehler.add('$pfad: "id" fehlt');
      continue;
    }
    if (wortart is! String || !vokabWortarten.contains(wortart)) {
      fehler.add('$pfad: "wortart" ungültig: $wortart');
      continue;
    }
    if (wort is! String || wort.isEmpty) {
      fehler.add('$pfad: "wort" fehlt');
      continue;
    }
    final erwartet = vokabKartenPfad(wortart, id);
    if (pfad != erwartet) {
      fehler.add('$pfad: gehört nach $erwartet');
      continue;
    }
    final frueher = gesehen[id];
    if (frueher != null) {
      fehler.add('$pfad: id "$id" gibt es schon ($frueher)');
      continue;
    }
    gesehen[id] = pfad;
    eintraege.add(vokabIndexEintrag(karte));
    volleKarten[id] = karte;
  }
  if (fehler.isNotEmpty) throw VokabIndexFehler(fehler);
  vokabWortbildungSetzen(eintraege, volleKarten.values);

  // Homographen (Prompt-Regel 19, Lukas 2026-10-19): Karten derselben Familie
  // tragen ihre Nummer (1 = Hauptbedeutung) — die Liste zeigt sie wie der
  // Duden hochgestellt (See¹ / See²), ohne die volle Karte zu laden.
  //
  // Übersichtskarte «الف» (Entwurf Lukas 2026-11-15, Fall 1–3): jede Familie
  // bekommt zusätzlich EINE Karte, die alle Bedeutungen nebeneinander zeigt.
  // Sie entsteht nur hier aus den Bedeutungskarten — keine eigene Datei, nichts
  // steht doppelt. Jede Bedeutungskarte zeigt über `uebersicht_id` zurück.
  final ueberblicke = <Map<String, dynamic>>[];
  // Homograph-Nummer (See¹/See²) NUR für echte Bedeutungen eines Wortes.
  for (final familie in vokabHomographFamilien(eintraege).entries) {
    for (var i = 0; i < familie.value.length; i++) {
      eintraege.firstWhere((e) => e['id'] == familie.value[i])['homograph_nr'] =
          i + 1;
    }
  }
  // Mutterkarte (Lukas 2026-12-06, Prinzip 9): Bedeutungen + alle Karten mit
  // `mutter` = dieser Grund-id. Die Mutter gibt es nur, wenn das Mutterwort
  // selbst eine Karte hat — sonst wäre die Übersicht ohne Wort.
  final gruppen = vokabMutterGruppen(eintraege);
  final grundIds = {for (final e in eintraege) vokabGrundId(e)};
  for (final e in eintraege) {
    final m = e['mutter'];
    if (m is String && !grundIds.contains(m)) {
      fehler.add('${e['id']}: mutter "$m" — das Mutterwort hat keine Karte');
    }
  }
  // Alle Bedeutungen eines Wortes gehören zur selben Mutter (sonst würde
  // eine Bedeutung aus ihrer Familie gerissen).
  final mutterJeGrund = <String, Set<String>>{};
  for (final e in eintraege) {
    if (e['wortart'] == 'zusammenfassung') continue;
    (mutterJeGrund[vokabGrundId(e)] ??= {}).add(e['mutter'] as String? ?? '');
  }
  mutterJeGrund.forEach((grund, muetter) {
    if (muetter.length > 1) {
      fehler.add('$grund: Bedeutungen mit verschiedener mutter $muetter');
    }
  });
  for (final gruppe in gruppen.entries) {
    final ids = gruppe.value;
    final glieder = [
      for (final id in ids) eintraege.firstWhere((e) => e['id'] == id)
    ];
    final uebersichtId = vokabUebersichtId(gruppe.key);
    if (gesehen.containsKey(uebersichtId)) {
      fehler.add('id "$uebersichtId" ist für die Übersichtskarte reserviert '
          '(${gesehen[uebersichtId]})');
      continue;
    }
    for (final g in glieder) {
      g['uebersicht_id'] = uebersichtId;
    }
    ueberblicke.add(vokabUebersichtEintrag(
      uebersichtId,
      glieder,
      ipa: volleKarten[ids.first]?['ipa'] as String?,
    ));
  }
  // Doppelformen (Regel 31, Lukas 2026-12-07): ein Verb mit Wechselvorsilbe,
  // dessen Bedeutungen trennbar UND untrennbar sind ⇒ Mutterkarte + alle
  // Bedeutungen (nicht die Präpositionskarten, nicht andere Wortarten).
  // Die Mutterkarte trägt außerdem die Gruppen ihrer Bedeutungen.
  final byId = {for (final e in eintraege) e['id'] as String: e};
  for (final u in ueberblicke) {
    final grund = vokabGrundId(byId[(u['bedeutungen_ids'] as List).first]!);
    final verben = [
      for (final id in u['bedeutungen_ids'] as List)
        if (byId[id] case final g?
            when g['wortart'] == 'verb' &&
                g['praep_karte'] == null &&
                vokabGrundId(g) == grund)
          g
    ];
    final arten = {
      for (final g in verben)
        if (g['praefix_art'] case final String a) a
    };
    if (arten.isNotEmpty) u['praefix_arten'] = arten.toList()..sort();
    final trennbar = {
      for (final g in verben)
        if ((g['details'] as Map?)?['trennbar'] case final bool t
            when vokabMitWechselvorsilbe(g['wort'] as String? ?? ''))
          t
    };
    if (trennbar.length == 2) {
      u['doppelform'] = true;
      for (final g in verben) {
        g['doppelform'] = true;
      }
    }
  }
  if (fehler.isNotEmpty) throw VokabIndexFehler(fehler);
  eintraege.addAll(ueberblicke);

  return vokabIndexZusammen([eintraege]);
}

/// Stücke → EINE Liste in fester Reihenfolge: nach Wort (klein), bei
/// Gleichstand nach id — derselbe Bestand ergibt immer dieselbe Liste, egal
/// wie er auf Stücke verteilt ist.
List<Map<String, dynamic>> vokabIndexZusammen(
    Iterable<List<Map<String, dynamic>>> stuecke) {
  final mitSchluessel = [
    for (final stueck in stuecke)
      for (final e in stueck) (wort: (e['wort'] as String).toLowerCase(), e: e),
  ]..sort((a, b) {
      final c = a.wort.compareTo(b.wort);
      return c != 0
          ? c
          : (a.e['id'] as String).compareTo(b.e['id'] as String);
    });
  return [for (final m in mitSchluessel) m.e];
}

/// (Pfad → volle Karte) → Dateien des Index (Asset-Pfad → Text): je Stück
/// eine ([vokabIndexStueck]) und die Liste [vokabIndexStueckeDatei].
/// Wirft [VokabIndexFehler] wie [vokabIndexEintraege].
Map<String, String> vokabIndexBauen(
    Map<String, Map<String, dynamic>> kartenNachPfad,
    {List<Object?> konnektoren = const [],
    Set<String> nvaKarten = const {},
    Set<String> vpKarten = const {},
    Object? vpDaten,
    Object? daDaten,
    Object? reflDaten,
    Object? trennDaten,
    Object? unregelmDaten,
    Object? positionDaten,
    Object? modalDaten,
    Object? nvvDaten,
    Object? redemittelDaten}) {
  final eintraege = vokabIndexEintraege(kartenNachPfad);
  // Deck ① (Lukas 2026-12-19): Karten des Buchs «Nomen · Verb · Adjektiv +
  // Präposition» — nur sie bekommen die Übungen von nva_fragen.dart.
  for (final e in eintraege) {
    if (nvaKarten.contains(e['id'])) e['nva'] = true;
  }
  // Deck ② (Lukas 2026-12-19, ۴م): Verb-Karten des Buchs «Verben mit
  // Präpositionen» bekommen das Feld `vp` (Übungssätze, feste Präposition)
  // — die Übungen von vp_fragen.dart lesen nur den Index.
  final vp = vokabVpZeilen(vpDaten);
  for (final e in eintraege) {
    if (!vpKarten.contains(e['id']) || e['praep_karte'] is! Map) continue;
    e['vp'] = vp[e['id']] ?? const <String, dynamic>{};
  }
  // Deck ③ (Lukas 2026-12-19/20, ۴ن): Verbkarten mit `kasus_karte`
  // bekommen das Feld `da` (Übungssätze mit Kasusrollen) — die Übungen von
  // da_fragen.dart lesen nur den Index.
  final da = vokabDaZeilen(daDaten);
  for (final e in eintraege) {
    if (e['kasus_karte'] is! Map) continue;
    if (da[e['id']] case final z?) e['da'] = z;
  }
  // Deck ④ (Lukas 2026-12-20, ۴س): Wortkarte der Deck-Bedeutung bekommt
  // das Feld `rf` (Übungssätze) — refl_satz_fragen.dart liest nur den Index.
  final rf = vokabReflZeilen(reflDaten);
  for (final e in eintraege) {
    if (rf[e['id']] case final z?) e['rf'] = z;
  }
  // Deck ⑤ (Lukas 2026-12-20, ۴ع): Wortkarte der Deck-Bedeutung bekommt
  // das Feld `tb` (Übungssätze) — trenn_satz_fragen.dart liest nur den Index.
  final tb = vokabTrennZeilen(trennDaten);
  for (final e in eintraege) {
    if (tb[e['id']] case final z?) e['tb'] = z;
  }
  // Deck ⑥ (Lukas 2026-12-21, ۴ف): Wortkarte der Deck-Bedeutung bekommt
  // das Feld `ur` (Übungssätze + Konjugationstabellen der Karte) —
  // unregelm_satz_fragen.dart liest nur den Index.
  final ur = vokabUnregelm2Zeilen(unregelmDaten, {
    for (final k in kartenNachPfad.values)
      if (k['id'] is String) k['id'] as String: k,
  });
  for (final e in eintraege) {
    if (ur[e['id']] case final z?) e['ur'] = z;
  }
  // Deck ⑨ Positionsverben (Lukas 2026-12-21): jede Satzkarte bekommt das
  // Feld `zv` (Markierung, Gegensatz, Ablenker) — positions_fragen.dart.
  final zv = vokabPositionZeilen(positionDaten);
  for (final e in eintraege) {
    if (zv[e['id']] case final z?) e['zv'] = z;
  }
  // Deck ⑦ Modalverben (Lukas 2026-12-21, «۴ق»): jede Satzkarte bekommt das
  // Feld `md` (Markierung, Gebrauch, abgeleitete Übungsdaten) —
  // modal_satz_fragen.dart liest nur den Index.
  final md = vokabModalSatzZeilen(modalDaten);
  for (final e in eintraege) {
    if (md[e['id']] case final z?) e['md'] = z;
  }
  // Nomen-Verb-Verbindungen (Lukas 2026-12-22, «۴ر»): Ausdruck- und
  // Satzkarten bekommen das Feld `nv` — nvv_satz_fragen.dart liest nur den
  // Index.
  final nv = vokabNvvZeilen(nvvDaten);
  for (final e in eintraege) {
    if (nv[e['id']] case final z?) e['nv'] = z;
  }
  // Redemittel ÖSD B2 und C1 («۴ش», «۴ت»): Ausdruck- und Satzkarten
  // bekommen das Feld `rm` — redemittel_fragen.dart liest nur den Index.
  final rm = vokabRedemittelZeilen(redemittelDaten);
  for (final e in eintraege) {
    if (rm[e['id']] case final z?) e['rm'] = z;
  }
  // Deck ⑧ (Lukas 2026-12-16, ۴ک (د)): die Deck-Zeilen hängen an der Karte
  // ihrer Bedeutung (Feld `karte`) — die sieben Übungen lesen nur den Index.
  final konn = vokabKonnektorZeilen(konnektoren);
  for (final e in eintraege) {
    if (konn[e['id']] case final z?) e['konnektor'] = z;
  }
  final stuecke = <String, List<Map<String, dynamic>>>{};
  for (final e in eintraege) {
    (stuecke[vokabIndexStueck(e['wortart'] as String, e['id'] as String)] ??=
            [])
        .add(e);
  }
  final dateien = stuecke.keys.toList()..sort();
  return {
    for (final d in dateien)
      d: jsonEncode({'version': vokabIndexVersion, 'karten': stuecke[d]}),
    vokabIndexStueckeDatei: jsonEncode({
      'version': vokabIndexVersion,
      'anzahl': eintraege.length,
      'stuecke': dateien,
    }),
  };
}

/// Kennung der Übersichtskarte «الف» einer Familie. Doppelter Unterstrich:
/// [vokabId] erzeugt nie «__», eine echte Karte kann die id also nicht haben.
const String vokabUebersichtEndung = '__alle';

/// id der Übersichtskarte zur Grund-id (`nomen_bank` → `nomen_bank__alle`).
String vokabUebersichtId(String grundId) => '$grundId$vokabUebersichtEndung';

/// Zahl der echten Bedeutungen einer Übersicht (Prinzip 9). Ältere Index-
/// Fassungen ohne das Feld kannten nur Bedeutungsfamilien ⇒ alle Glieder.
int vokabUebersichtBedeutungen(Map<String, dynamic> uebersicht) =>
    uebersicht['anzahl_bedeutungen'] as int? ??
    ((uebersicht['bedeutungen_ids'] as List?)?.length ?? 0);

/// Übersicht mit mindestens zwei echten Bedeutungen (sonst nur Familie).
bool vokabUebersichtMehrdeutig(Map<String, dynamic> uebersicht) =>
    vokabUebersichtBedeutungen(uebersicht) >= 2;

/// Zusammenfassungskarte eines Auswendiglernen-Decks (Lukas 2026-12-06)?
bool vokabIstZusammenfassung(Map<String, dynamic>? eintrag) =>
    eintrag != null && eintrag['wortart'] == 'zusammenfassung';

/// Ist dieser Eintrag eine Übersichtskarte «الف» (keine Datei, nur Index)?
bool vokabIstUebersicht(Map<String, dynamic>? eintrag) =>
    eintrag != null && eintrag['uebersicht'] == true;

const _niveauReihe = ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'];

/// Übersichtskarte «الف» aus den Bedeutungskarten einer Familie (Reihenfolge
/// = Bedeutungsnummer). Enthält nur, was Lukas für «الف» festgelegt hat:
/// Wort, Aussprache, je Bedeutung id (Artikel, Farbe, Übersetzung und Niveau
/// liest die App aus dem Eintrag dieser id) — keine Beispiele, kein Wortnetz.
/// `uebersetzung` = alle Bedeutungen zusammen, damit die Suche die Karte
/// findet; `niveau` = das leichteste, damit sie in jedem passenden Filter
/// erscheint, in dem auch eine ihrer Bedeutungen erscheint.
Map<String, dynamic> vokabUebersichtEintrag(
  String id,
  List<Map<String, dynamic>> glieder, {
  String? ipa,
}) {
  final niveaus = [
    for (final g in glieder)
      if (_niveauReihe.contains(g['niveau'])) g['niveau'] as String
  ]..sort((a, b) => _niveauReihe.indexOf(a) - _niveauReihe.indexOf(b));
  final grund = vokabGrundId(glieder.first);
  final bedeutungen = glieder
      .where((g) => g['homograph_nr'] != null && vokabGrundId(g) == grund)
      .length;
  return {
    'id': id,
    'wort': ohneNomenArtikel(glieder.first['wort'] as String),
    'wortart': glieder.first['wortart'],
    'uebersicht': true,
    // Prinzip 9: Zahl der echten Bedeutungen des Mutterworts (0 = nur
    // Familie: Wortarten/Präpositionskarten, keine Mehrdeutigkeit).
    'anzahl_bedeutungen': bedeutungen,
    'bedeutungen_ids': [for (final g in glieder) g['id']],
    if (ipa != null && ipa.isNotEmpty) 'ipa': ipa,
    if (niveaus.isNotEmpty) 'niveau': niveaus.first,
    'uebersetzung': {
      for (final sprache in const ['fa', 'en'])
        sprache: [
          for (final g in glieder)
            ...(((g['uebersetzung'] as Map?)?[sprache] as List?) ?? const [])
        ],
    },
  };
}

/// Gruppe «Verben mit Präfix» einer vollen Karte (Lukas 2026-12-07):
/// `trennbar` für jedes trennbare Verb, `untrennbar` für ein untrennbares
/// Verb MIT Vorsilbe (Regel 22 «praefix»), sonst null.
String? vokabPraefixArt(Map<String, dynamic> karte) {
  if (karte['wortart'] != 'verb') return null;
  final d = karte['details'];
  if (d is! Map) return null;
  if (d['trennbar'] == true) return 'trennbar';
  if (d['trennbar'] == false && d['praefix'] is Map) return 'untrennbar';
  return null;
}

/// Vorsilbe einer Verbkarte für die Übungen von Deck ⑤:
/// `{praefix, grundverb, art: trennbar|untrennbar, sich?: true}`.
/// Nur wenn `details.praefix` gesetzt ist, die Art feststeht
/// ([vokabPraefixArt]) und das Wort wirklich mit der Vorsilbe beginnt —
/// sonst null (Regel 3: nie raten). Präpositionskarten bekommen es nicht
/// (ihre Übung ist die Präposition).
Map<String, dynamic>? vokabPraefixEintrag(Map<String, dynamic> karte) {
  final art = vokabPraefixArt(karte);
  if (art == null || karte['praep_karte'] is Map) return null;
  final d = karte['details'] as Map;
  final p = d['praefix'];
  if (p is! Map) return null;
  final praefix = p['praefix'], grund = p['grundverb'];
  if (praefix is! String || grund is! String) return null;
  if (praefix.isEmpty || grund.isEmpty) return null;
  final wort = '${karte['wort']}'.replaceFirst(RegExp(r'^sich\s+'), '');
  if (!wort.toLowerCase().startsWith(praefix.toLowerCase())) return null;
  return {
    'praefix': praefix,
    'grundverb': grund,
    'art': art,
    if (d['reflexiv'] == 'obligatorisch') 'sich': true,
  };
}

/// Deck ⑥ (4ط): Infinitiv, du-/er-Form Präsens, alle Präteritumformen,
/// Partizip II, Hilfsverb, Verbklasse und Ablaut — für die Übungen
/// unregelm_formen / _infinitiv / _hilfsverb / _praesens / _ablaut / _satz.
/// Nur Karten mit Deck-Satz des Decks; fehlt eine Form ⇒ null (Regel 3).
Map<String, dynamic>? vokabUnregelmEintrag(Map<String, dynamic> karte) {
  if (karte['wortart'] != 'verb') return null;
  final deck = ((karte['weitere_beispiele'] as List?) ?? const [])
      .any((w) => w is Map && w['quelle'] == 'unregelm_verben');
  if (!deck) return null;
  final d = (karte['details'] as Map?) ?? const {};
  final k = (d['konjugation'] as Map?) ?? const {};
  final praes = (k['praesens'] as Map?) ?? const {};
  final praet = (k['praeteritum'] as Map?) ?? const {};
  final sf = (d['stammformen'] as Map?) ?? const {};
  final du = praes['du'], er = praes['er_sie_es'], p2 = sf['partizip2'];
  final hilfs = switch (d['hilfsverb']) {
    'sein' => 'ist',
    'haben' => 'hat',
    _ => null,
  };
  final formenPraet = <String>{
    for (final f in praet.values)
      if (f is String && f.trim().isNotEmpty) f.trim(),
  };
  if (du is! String ||
      er is! String ||
      p2 is! String ||
      hilfs == null ||
      formenPraet.isEmpty) {
    return null;
  }
  final ablaut = d['ablaut'];
  return {
    'infinitiv': '${karte['wort']}'.replaceFirst(RegExp(r'^sich\s+'), ''),
    'du': du,
    'er': er,
    'praeteritum': formenPraet.toList(),
    'partizip2': p2,
    'hilfs': hilfs,
    if (d['verbklasse'] is String) 'klasse': d['verbklasse'],
    if (ablaut is String && ablaut.isNotEmpty) 'ablaut': ablaut,
    if (d['reflexiv'] == 'obligatorisch') 'sich': true,
  };
}

/// Deck ⑦ (۴ی): Infinitiv + Präsens, Präteritum, Konjunktiv II (je sechs
/// Personen) eines Modalverbs — für modal_konjugation, modal_wahl,
/// modal_bedeutung, modal_hoeflich (modal_fragen.dart). Nur Karten einer
/// Deck-Zeile (Deck-Hinweis mit quelle «modalverben») mit `modalverb` und
/// vollständigen Tabellen; sonst null (Regel 3).
Map<String, dynamic>? vokabModalEintrag(Map<String, dynamic> karte) {
  if (karte['wortart'] != 'verb') return null;
  final deck = ((karte['deck_hinweise'] as List?) ?? const [])
      .any((h) => h is Map && h['quelle'] == 'modalverben');
  if (!deck) return null;
  final d = (karte['details'] as Map?) ?? const {};
  if (d['modalverb'] != true) return null;
  final k = (d['konjugation'] as Map?) ?? const {};
  final aus = <String, dynamic>{'infinitiv': '${karte['wort']}'};
  for (final zeit in vokabModalZeiten) {
    final t = k[zeit];
    if (t is! Map) return null;
    final tabelle = <String, String>{};
    for (final p in vokabModalPersonen) {
      final f = t[p];
      if (f is! String || f.trim().isEmpty) return null;
      tabelle[p] = f.trim();
    }
    aus[zeit] = tabelle;
  }
  return aus;
}

/// Zeiten und Personen der Modal-Tabellen (Reihenfolge wie auf der Karte).
const vokabModalZeiten = ['praesens', 'praeteritum', 'konjunktiv2'];
const vokabModalPersonen = ['ich', 'du', 'er_sie_es', 'wir', 'ihr', 'sie_Sie'];

/// Wechselvorsilben (Regel 31): je nach Bedeutung trennbar oder untrennbar.
const vokabWechselvorsilben = [
  'wieder', 'hinter', 'durch', 'unter', 'wider', 'voll', 'über', 'um',
];

/// Beginnt das Verb (ohne «sich ») mit einer Wechselvorsilbe?
bool vokabMitWechselvorsilbe(String wort) {
  var w = wort.trim().toLowerCase();
  if (w.startsWith('sich ')) w = w.substring(5);
  return vokabWechselvorsilben
      .any((p) => w.startsWith(p) && w.length > p.length + 1);
}

/// Grund-id einer Karte OHNE Homograph-Kennung: `nomen_see` für «der See»
/// UND «die See». Gleiche Grund-id ⇒ dieselbe Familie (Regel 19).
String vokabGrundId(Map<String, dynamic> karte) =>
    vokabId(karte['wortart'] as String? ?? '', karte['wort'] as String? ?? '');

/// Homograph-Familien (Prompt-Regel 19): Grund-id → ids aller Karten mit
/// dieser Grund-id, NUR wenn es mehr als eine gibt. Reihenfolge = Nummer:
/// zuerst die Hauptbedeutung (id ohne Kennung), dann die übrigen nach id —
/// derselbe Bestand ergibt immer dieselben Nummern.
/// Das Erkennen geschieht nur im Code; die Karten tragen dafür nichts.
Map<String, List<String>> vokabHomographFamilien(
    Iterable<Map<String, dynamic>> karten) {
  final nachGrund = <String, List<String>>{};
  for (final k in karten) {
    final id = k['id'] as String?;
    if (id == null || id.isEmpty) continue;
    if (k['wortart'] == 'zusammenfassung') continue;
    (nachGrund[vokabGrundId(k)] ??= []).add(id);
  }
  nachGrund.removeWhere((_, ids) => ids.length < 2);
  for (final e in nachGrund.entries) {
    e.value.sort((a, b) {
      if (a == e.key) return -1;
      if (b == e.key) return 1;
      // Ziffern-Kennungen nach Zahl (…_2 vor …_10), Artikel wie bisher.
      final na = int.tryParse(a.substring(e.key.length + 1));
      final nb = int.tryParse(b.substring(e.key.length + 1));
      if (na != null && nb != null) return na.compareTo(nb);
      return a.compareTo(b);
    });
  }
  return nachGrund;
}

/// Mutterkarten-Gruppen (Prinzip 9, Lukas 2026-12-06): Schlüssel =
/// `mutter` der Karte, sonst ihre Grund-id. Nur Gruppen mit mindestens zwei
/// Karten. Reihenfolge: zuerst die Bedeutungen des Mutterworts (wie
/// [vokabHomographFamilien]), dann die übrigen Mitglieder nach Wortart
/// (Verb, Nomen, Adjektiv, …) und Wort — derselbe Bestand ergibt immer
/// dieselbe Reihenfolge.
Map<String, List<String>> vokabMutterGruppen(
    Iterable<Map<String, dynamic>> karten) {
  final liste = karten.toList();
  final homographe = vokabHomographFamilien(liste);
  final nachGruppe = <String, List<Map<String, dynamic>>>{};
  for (final k in liste) {
    final id = k['id'] as String?;
    if (id == null || id.isEmpty) continue;
    // Zusammenfassungskarten gehören zu keiner Mutter (eigene Karte je Deck).
    if (k['wortart'] == 'zusammenfassung') continue;
    final m = k['mutter'];
    (nachGruppe[m is String && m.isNotEmpty ? m : vokabGrundId(k)] ??= [])
        .add(k);
  }
  nachGruppe.removeWhere((_, l) => l.length < 2);
  const artReihe = [
    'verb', 'nomen', 'adjektiv', 'adverb', 'praeposition', 'konjunktion',
    'pronomen', 'numerale', 'artikel', 'partikel', 'ausdruck',
  ];
  int art(Map<String, dynamic> k) {
    final i = artReihe.indexOf(k['wortart'] as String? ?? '');
    return i < 0 ? artReihe.length : i;
  }

  return {
    for (final e in nachGruppe.entries)
      e.key: () {
        final bedeutungen = homographe[e.key] ??
            [
              for (final k in e.value)
                if (k['id'] == e.key) e.key
            ];
        final rest = [
          for (final k in e.value)
            if (!bedeutungen.contains(k['id'])) k
        ]..sort((a, b) {
            final c = art(a).compareTo(art(b));
            if (c != 0) return c;
            final w = (a['wort'] as String).toLowerCase().compareTo(
                (b['wort'] as String).toLowerCase());
            return w != 0
                ? w
                : (a['id'] as String).compareTo(b['id'] as String);
          });
        return [...bedeutungen, for (final k in rest) k['id'] as String];
      }(),
  };
}

/// Text von [vokabIndexStueckeDatei] → Asset-Pfade der Stücke (für die App).
/// Wirft [FormatException], wenn der Text keine Liste der Fassung
/// [vokabIndexVersion] ist.
List<String> vokabIndexStueckeLesen(String text) {
  final roh = jsonDecode(text);
  if (roh is! Map || roh['version'] != vokabIndexVersion) {
    throw const FormatException('Wortindex in unbekannter Fassung');
  }
  return vokabIndexStueckNamen(text);
}

/// Wie [vokabIndexStueckeLesen], aber OHNE Versionsprüfung — für den Wächter
/// L.1a, der die Liste der LIVE-Seite liest (die darf älter sein).
List<String> vokabIndexStueckNamen(String text) {
  final Object? roh;
  try {
    roh = jsonDecode(text);
  } on FormatException {
    throw const FormatException('Stückliste des Wortindex ist kein lesbares JSON');
  }
  final stuecke = roh is Map ? roh['stuecke'] : null;
  if (stuecke is! List || stuecke.any((s) => s is! String || s.isEmpty)) {
    throw const FormatException('Wortindex ohne Liste "stuecke"');
  }
  return stuecke.cast<String>();
}

/// Text EINES Stücks → Einträge (für die App). Wirft [FormatException], wenn
/// der Text kein Stück der Fassung [vokabIndexVersion] ist.
List<Map<String, dynamic>> vokabIndexStueckLesen(String text) {
  final roh = jsonDecode(text);
  if (roh is! Map || roh['version'] != vokabIndexVersion) {
    throw const FormatException('Wortindex in unbekannter Fassung');
  }
  return [
    for (final e in (roh['karten'] as List?) ?? const [])
      (e as Map).cast<String, dynamic>(),
  ];
}

/// Dateien des Index (wie von [vokabIndexBauen]) → alle Einträge, sortiert.
/// Wirft [FormatException], wenn die Liste ein Stück nennt, das fehlt.
List<Map<String, dynamic>> vokabIndexLesen(Map<String, String> dateien) {
  final liste = dateien[vokabIndexStueckeDatei];
  if (liste == null) {
    throw const FormatException('Wortindex ohne Stückliste');
  }
  return vokabIndexZusammen([
    for (final d in vokabIndexStueckeLesen(liste))
      vokabIndexStueckLesen(dateien[d] ??
          (throw FormatException('Wortindex-Stück fehlt: $d'))),
  ]);
}

// ── L.1a: Wächter für veröffentlichte ids ─────────────────────────────────
//
// Der Leitner-Stand, die Listen und die Notizen der Nutzer zeigen auf
// Archivkarten über deren Text-id (`adjektiv_stolz`). Verschwindet eine
// veröffentlichte id — gelöscht oder umbenannt —, bleibt beim Nutzer eine
// Karte ohne Wort zurück. Regel: **eine veröffentlichte id bleibt für immer.**

/// Alle ids eines Index-Textes — eines Stücks oder der einen Datei der
/// älteren Ablage ([vokabIndexAltPfad]); beide tragen die Liste `karten`.
/// Bewusst OHNE Versionsprüfung: der Vergleich
/// läuft gegen den Index der LIVE-Seite, und der darf eine ältere Fassung
/// haben. Wirft [FormatException], wenn der Text gar kein Index ist — dann
/// lieber rot als „nichts veröffentlicht, alles erlaubt".
Set<String> vokabIndexIds(String text) {
  final Object? roh;
  try {
    roh = jsonDecode(text);
  } on FormatException {
    throw const FormatException('Wortindex ist kein lesbares JSON');
  }
  final karten = roh is Map ? roh['karten'] : null;
  if (karten is! List) {
    throw const FormatException('Wortindex ohne Liste "karten"');
  }
  final ids = <String>{};
  for (final e in karten) {
    final id = e is Map ? e['id'] : null;
    if (id is! String || id.isEmpty) {
      throw const FormatException('Wortindex-Eintrag ohne id');
    }
    ids.add(id);
  }
  return ids;
}

/// ids, die [veroeffentlicht] waren und in [neu] fehlen — sortiert.
/// Leer = alles in Ordnung.
List<String> vokabVerloreneIds(Set<String> veroeffentlicht, Set<String> neu) =>
    (veroeffentlicht.difference(neu).toList()..sort());

/// Alle ids eines Index aus seinen Dateien. [holen] liefert den Text eines
/// Asset-Pfads oder `null`, wenn es die Datei nicht gibt (HTTP 404); jeder
/// andere Fehler gehört als Ausnahme nach oben.
///
/// Liest die Ablage in Stücken; gibt es deren Liste nicht, die ältere Ablage
/// in EINER Datei ([vokabIndexAltPfad]) — so vergleicht der Wächter auch
/// gegen eine Seite, die noch vor der Aufteilung veröffentlicht wurde.
/// Wirft [FormatException], wenn keines von beiden da ist oder ein genanntes
/// Stück fehlt: lieber rot als „nichts veröffentlicht, alles erlaubt".
Future<Set<String>> vokabIndexIdsHolen(
    Future<String?> Function(String assetPfad) holen) async {
  final liste = await holen(vokabIndexStueckeDatei);
  if (liste == null) {
    final alt = await holen(vokabIndexAltPfad);
    if (alt == null) {
      throw const FormatException(
          'Kein Wortindex gefunden (weder in Stücken noch als eine Datei)');
    }
    return vokabIndexIds(alt);
  }
  final ids = <String>{};
  for (final datei in vokabIndexStueckNamen(liste)) {
    final text = await holen(datei);
    if (text == null) {
      throw FormatException('Wortindex-Stück fehlt: $datei');
    }
    ids.addAll(vokabIndexIds(text));
  }
  return ids;
}

/// Datei der Deck-Zeilen von Deck ⑧ (Konnektoren).
const vokabKonnektorenDatei = 'assets/data/konnektoren_data.json';

/// Buch von Deck ① (Lukas 2026-12-19) — Index-Feld `nva` (nva_fragen.dart).
const vokabNvaBuch = 'nomen_verb_adjektiv_praeposition';

/// Karten-ids von [vokabNvaBuch] aus dem Text von assets/buecher/buecher.json.
Set<String> vokabNvaKarten(Object? buecherJson) =>
    vokabBuchKarten(buecherJson, vokabNvaBuch);

/// Buch von Deck ② (Lukas 2026-12-19) — Index-Feld `vp` (vp_fragen.dart).
const vokabVpBuch = 'verben_mit_praepositionen';

/// Übungssätze von Deck ② (Satz, Zeit, Übersetzung; feste Präposition).
const vokabVpDatei = 'assets/data/verb_praep_uebungen.json';

/// Karten-ids von [vokabVpBuch].
Set<String> vokabVpKarten(Object? buecherJson) =>
    vokabBuchKarten(buecherJson, vokabVpBuch);

/// Karten-ids eines Buchs aus dem Text von assets/buecher/buecher.json.
Set<String> vokabBuchKarten(Object? buecherJson, String buch) {
  final liste = buecherJson is Map ? buecherJson['buecher'] : buecherJson;
  if (liste is! List) return const {};
  for (final b in liste) {
    if (b is Map && b['id'] == buch && b['karten'] is List) {
      return {for (final k in b['karten'] as List) if (k is String) k};
    }
  }
  return const {};
}

/// Deck ②: [vokabVpDatei] ⇒ je Karte das Index-Feld `vp`:
/// `saetze` (Liste {satz, zeit, fa, en}; [[…]] = Verbteile, {{…}} =
/// Präposition bzw. da-Wort), `fest: true` für Karten mit fester
/// Präposition und `unterschied: true` für Karten, deren Verb mehrere
/// Präpositionen mit klar verschiedener Bedeutung hat (vp_unterschied).
/// Unvollständige Sätze fallen weg (nie raten).
Map<String, Map<String, dynamic>> vokabVpZeilen(Object? daten) {
  if (daten is! Map) return const {};
  final out = <String, Map<String, dynamic>>{};
  final saetze = daten['saetze'];
  if (saetze is Map) {
    for (final MapEntry(:key, :value) in saetze.entries) {
      if (value is! List) continue;
      final liste = [
        for (final s in value)
          if (s is Map &&
              s['satz'] is String &&
              s['zeit'] is String &&
              s['fa'] is String &&
              s['en'] is String)
            {
              'satz': s['satz'],
              'zeit': s['zeit'],
              'fa': s['fa'],
              'en': s['en'],
            },
      ];
      if (liste.isNotEmpty) (out['$key'] ??= {})['saetze'] = liste;
    }
  }
  for (final feld in const ['fest', 'unterschied']) {
    final ids = daten[feld];
    if (ids is! List) continue;
    for (final id in ids) {
      if (id is String) (out[id] ??= {})[feld] = true;
    }
  }
  return out;
}

/// Übungssätze von Deck ③ (Satz mit Kasusrollen, Zeit, Übersetzung).
const vokabDaDatei = 'assets/data/dativ_akkusativ_uebungen.json';

/// Deck ③: [vokabDaDatei] ⇒ je Karte das Index-Feld `da`: `saetze` (Liste
/// {satz, zeit, fa, en}; [[…]] = Verbteile, `<R:g|…>` = Satzteil mit
/// Kasusrolle N/D/A und Genus m/f/n/p). Unvollständige Sätze fallen weg.
Map<String, Map<String, dynamic>> vokabDaZeilen(Object? daten) {
  if (daten is! Map) return const {};
  final saetze = daten['saetze'];
  if (saetze is! Map) return const {};
  final out = <String, Map<String, dynamic>>{};
  for (final MapEntry(:key, :value) in saetze.entries) {
    if (value is! List) continue;
    final liste = [
      for (final s in value)
        if (s is Map &&
            s['satz'] is String &&
            s['zeit'] is String &&
            s['fa'] is String &&
            s['en'] is String)
          {
            'satz': s['satz'],
            'zeit': s['zeit'],
            'fa': s['fa'],
            'en': s['en'],
          },
    ];
    if (liste.isNotEmpty) out['$key'] = {'saetze': liste};
  }
  return out;
}

/// Übungssätze von Deck ④ (zweite Runde, Lukas 2026-12-20).
const vokabReflDatei = 'assets/data/reflexiv_uebungen.json';

/// Deck ④: [vokabReflDatei] ⇒ je Karte das Index-Feld `rf`: `infinitiv` und
/// `saetze` (Liste {satz, zeit, fa, en} + optional art, ordnen, ordnen_auch,
/// person, falsch; Markierung siehe refl_satz_fragen.dart). Unvollständige
/// Sätze fallen weg.
Map<String, Map<String, dynamic>> vokabReflZeilen(Object? daten) {
  if (daten is! Map) return const {};
  final karten = daten['karten'];
  if (karten is! Map) return const {};
  final out = <String, Map<String, dynamic>>{};
  for (final MapEntry(:key, :value) in karten.entries) {
    if (value is! Map || value['saetze'] is! List) continue;
    final liste = [
      for (final s in value['saetze'] as List)
        if (s is Map &&
            s['satz'] is String &&
            s['zeit'] is String &&
            s['fa'] is String &&
            s['en'] is String)
          {
            for (final k in const [
              'satz',
              'zeit',
              'fa',
              'en',
              'art',
              'ordnen',
              'ordnen_auch',
              'person',
              'falsch',
            ])
              if (s[k] != null) k: s[k],
          },
    ];
    if (liste.isNotEmpty) {
      out['$key'] = {'infinitiv': '${value['infinitiv']}', 'saetze': liste};
    }
  }
  return out;
}

/// Übungen von Deck ⑨ Positionsverben (Lukas 2026-12-21, «۴ص»).
const vokabPositionDatei = 'assets/data/positionsverben_uebungen.json';

/// Deck ⑨: [vokabPositionDatei] ⇒ je Satzkarte das Index-Feld `zv`:
/// `karte`, `zeit`, `zustand`, `satz` (Markierung siehe
/// positions_fragen.dart), `fa`, `en`, `gegen` (Satzkarte des Gegenstücks:
/// liegen ⇄ legen …), `wahl` (falsche Optionen) und `falsch` (falsche
/// Fassungen des Satzes), dazu `ordnen` (Bausteine mit «|») und
/// `ordnen_auch` (weitere richtige Reihenfolgen), wenn vorhanden.
/// Unvollständige Zeilen fallen weg.
Map<String, Map<String, dynamic>> vokabPositionZeilen(Object? daten) {
  if (daten is! Map) return const {};
  final karten = daten['karten'];
  if (karten is! Map) return const {};
  final out = <String, Map<String, dynamic>>{};
  for (final MapEntry(:key, :value) in karten.entries) {
    if (value is! Map) continue;
    final ok = [
      'karte', 'zeit', 'satz', 'fa', 'en', 'gegen',
    ].every((f) => value[f] is String) &&
        value['zustand'] is bool &&
        value['wahl'] is List &&
        value['falsch'] is List;
    if (!ok) continue;
    out['$key'] = {
      for (final f in const [
        'karte', 'zeit', 'zustand', 'satz', 'fa', 'en', 'gegen', 'wahl',
        'falsch',
      ])
        f: value[f],
      if (value['ordnen'] is String) 'ordnen': value['ordnen'],
      if (value['ordnen_auch'] is List) 'ordnen_auch': value['ordnen_auch'],
    };
  }
  return out;
}

/// Übungen von Deck ⑦ Modalverben (Lukas 2026-12-21, «۴ق»).
const vokabModalSatzDatei = 'assets/data/modalverben_uebungen.json';

/// Deck ⑦: [vokabModalSatzDatei] ⇒ je Satzkarte das Index-Feld `md`
/// (Felder siehe modal_satz_fragen.dart). Pflicht: `karte`, `satz`, `fa`,
/// `en`, `gebrauch`, `zeit`, `person`; die übrigen (abgeleiteten) Felder
/// kommen mit, wenn sie da sind. Unvollständige Zeilen fallen weg.
Map<String, Map<String, dynamic>> vokabModalSatzZeilen(Object? daten) {
  if (daten is! Map) return const {};
  final karten = daten['karten'];
  if (karten is! Map) return const {};
  final out = <String, Map<String, dynamic>>{};
  for (final MapEntry(:key, :value) in karten.entries) {
    if (value is! Map) continue;
    final ok = [
      'karte', 'satz', 'fa', 'en', 'gebrauch', 'zeit', 'person',
    ].every((f) => value[f] is String);
    if (!ok) continue;
    out['$key'] = {
      for (final MapEntry(:key, :value) in value.entries) '$key': value,
    };
  }
  return out;
}

/// Übungssätze von Deck ⑥ (zweite Runde, Lukas 2026-12-21, «۴ف»).
const vokabUnregelm2Datei = 'assets/data/unregelm_uebungen.json';

const _urPersonen = {
  'ich': 'ich',
  'du': 'du',
  'er_sie_es': 'er',
  'wir': 'wir',
  'ihr': 'ihr',
  'sie_Sie': 'sie',
};

/// Deck ⑥: [vokabUnregelm2Datei] ⇒ je Karte das Index-Feld `ur`:
/// `infinitiv`, `hilfs` (haben/sein), `trennbar`, `praefix`, `untrennbar`
/// (Präfix eines untrennbaren Verbs), `sich`, `refl` (Kasus des
/// Reflexivpronomens), `modal`, `partizip2`, die Tabellen `praesens`,
/// `praeteritum`, `k2` (Personen ich · du · er · wir · ihr · sie),
/// `imperativ` (du · ihr · Sie) und `saetze` (Liste {satz, zeit, fa, en} +
/// optional kern, bau, ordnen, ordnen_auch; Markierung siehe
/// unregelm_satz_fragen.dart). Fehlt eine Tabelle der Karte ⇒ keine Zeile
/// (Regel 3: lieber keine Übung als eine falsche).
Map<String, Map<String, dynamic>> vokabUnregelm2Zeilen(
    Object? daten, Map<String, Map<String, dynamic>> kartenNachId) {
  if (daten is! Map) return const {};
  final karten = daten['karten'];
  if (karten is! Map) return const {};
  Map<String, String>? tabelle(Object? t) {
    if (t is! Map) return null;
    final out = <String, String>{};
    for (final MapEntry(:key, :value) in _urPersonen.entries) {
      final f = t[key];
      if (f is! String || f.trim().isEmpty) return null;
      out[value] = f.trim();
    }
    return out;
  }

  final out = <String, Map<String, dynamic>>{};
  for (final MapEntry(:key, :value) in karten.entries) {
    final karte = kartenNachId['$key'];
    if (value is! Map || value['saetze'] is! List || karte == null) continue;
    final d = (karte['details'] as Map?) ?? const {};
    final k = (d['konjugation'] as Map?) ?? const {};
    final sf = (d['stammformen'] as Map?) ?? const {};
    final praes = tabelle(k['praesens']);
    final praet = tabelle(k['praeteritum']);
    final k2 = tabelle(k['konjunktiv2']);
    final p2 = sf['partizip2'];
    final hilfs = d['hilfsverb'];
    if (praes == null ||
        praet == null ||
        k2 == null ||
        p2 is! String ||
        (hilfs != 'haben' && hilfs != 'sein')) {
      continue;
    }
    final imp = k['imperativ'];
    final imperativ = <String, String>{
      if (imp is Map)
        for (final p in const ['du', 'ihr', 'Sie'])
          if (imp[p] case final String f when f.trim().isNotEmpty) p: f.trim(),
    };
    final pf = (d['praefix'] as Map?) ?? const {};
    final praefix = pf['praefix'];
    final liste = [
      for (final s in value['saetze'] as List)
        if (s is Map &&
            s['satz'] is String &&
            s['zeit'] is String &&
            s['fa'] is String &&
            s['en'] is String)
          {
            for (final f in const [
              'satz',
              'zeit',
              'fa',
              'en',
              'kern',
              'bau',
              'ordnen',
              'ordnen_auch',
            ])
              if (s[f] != null) f: s[f],
          },
    ];
    if (liste.isEmpty) continue;
    out['$key'] = {
      'infinitiv': '${sf['infinitiv'] ?? value['infinitiv']}',
      'hilfs': hilfs,
      if (d['trennbar'] == true && praefix is String) 'praefix': praefix,
      if (d['trennbar'] != true && praefix is String) 'untrennbar': praefix,
      if (d['reflexiv'] == 'obligatorisch') 'sich': true,
      if (d['reflexiv'] == 'obligatorisch' &&
          d['reflexivpronomen_kasus'] is String)
        'refl': d['reflexivpronomen_kasus'],
      if (d['modalverb'] == true) 'modal': true,
      'partizip2': p2,
      'praesens': praes,
      'praeteritum': praet,
      'k2': k2,
      if (imperativ.length == 3) 'imperativ': imperativ,
      'saetze': liste,
    };
  }
  return out;
}

/// Übungssätze von Deck ⑤ (zweite Runde, Lukas 2026-12-20).
const vokabTrennDatei = 'assets/data/trennbar_uebungen.json';

/// Deck ⑤: [vokabTrennDatei] ⇒ je Karte das Index-Feld `tb`: `infinitiv`,
/// `grund`, `trennbar`, `praefix` und `saetze` (Liste {satz, zeit, bau, fa,
/// en} + optional art, ordnen, ordnen_auch, umbau, stelle, falsch;
/// Markierung siehe trenn_satz_fragen.dart). Unvollständige Sätze fallen weg.
Map<String, Map<String, dynamic>> vokabTrennZeilen(Object? daten) {
  if (daten is! Map) return const {};
  final karten = daten['karten'];
  if (karten is! Map) return const {};
  final out = <String, Map<String, dynamic>>{};
  for (final MapEntry(:key, :value) in karten.entries) {
    if (value is! Map || value['saetze'] is! List) continue;
    final liste = [
      for (final s in value['saetze'] as List)
        if (s is Map &&
            s['satz'] is String &&
            s['zeit'] is String &&
            s['bau'] is String &&
            s['fa'] is String &&
            s['en'] is String)
          {
            for (final k in const [
              'satz',
              'zeit',
              'bau',
              'fa',
              'en',
              'art',
              'ordnen',
              'ordnen_auch',
              'umbau',
              'stelle',
              'falsch',
            ])
              if (s[k] != null) k: s[k],
          },
    ];
    if (liste.isNotEmpty) {
      out['$key'] = {
        'infinitiv': '${value['infinitiv']}',
        'grund': '${value['grund']}',
        'trennbar': value['trennbar'] == true,
        'praefix': '${value['praefix']}',
        'saetze': liste,
      };
    }
  }
  return out;
}

/// Deck ⑧: Zeilen aus [vokabKonnektorenDatei] ⇒ je Karte (Feld `karte`) die
/// Einträge des Index-Felds `konnektor`: Konnektor der Zeile, Art,
/// Wortstellung, Bedeutungsgruppe, Kasus, zweiteilig (teil_a/teil_b),
/// Bedeutung (fa/en) und die verwechselbaren Konnektoren der Zeile
/// (`confusable_with`). Zeilen ohne `karte` fallen weg (nie raten).
Map<String, List<Map<String, dynamic>>> vokabKonnektorZeilen(
    List<Object?> zeilen) {
  final nachId = <int, Map>{
    for (final z in zeilen)
      if (z is Map && z['id'] is int) z['id'] as int: z,
  };
  final aus = <String, List<Map<String, dynamic>>>{};
  for (final z in nachId.values) {
    final karte = z['karte'];
    if (karte is! String || karte.isEmpty) continue;
    (aus[karte] ??= []).add({
      'zeile': z['id'],
      'wort': z['connector'],
      'typ': z['connector_type'],
      'stellung': z['word_order_effect'],
      'rolle': z['semantic_role'],
      if (z['case_governance'] != null) 'kasus': z['case_governance'],
      if (z['part_a'] != null) 'teil_a': z['part_a'],
      if (z['part_b'] != null) 'teil_b': z['part_b'],
      'fa': z['meaning_fa'],
      'en': z['meaning_en'],
      'verwechsel': [
        for (final v in (z['confusable_with'] as List?) ?? const [])
          if (nachId[v] case final w?)
            {
              'wort': w['connector'],
              'typ': w['connector_type'],
              'fa': w['meaning_fa'],
              'en': w['meaning_en'],
            },
      ],
    });
  }
  return aus;
}

/// Übungen des Decks Nomen-Verb-Verbindungen (Lukas 2026-12-22, «۴ر»).
const vokabNvvDatei = 'assets/data/nvv_uebungen.json';

/// NVV: [vokabNvvDatei] ⇒ je Ausdruck- bzw. Satzkarte das Index-Feld `nv`
/// (Felder siehe nvv_satz_fragen.dart). Pflicht: `verb`, `wahl`, `abl` und
/// mindestens ein Satz mit `satz`, `fa`, `en`, `zeit`; die übrigen Felder
/// kommen mit, wenn sie da sind. Unvollständige Zeilen fallen weg.
Map<String, Map<String, dynamic>> vokabNvvZeilen(Object? daten) {
  if (daten is! Map) return const {};
  final karten = daten['karten'];
  if (karten is! Map) return const {};
  final out = <String, Map<String, dynamic>>{};
  for (final MapEntry(:key, :value) in karten.entries) {
    if (value is! Map) continue;
    final saetze = value['saetze'];
    final ok = value['verb'] is String &&
        value['wahl'] is List &&
        value['abl'] is List &&
        saetze is List &&
        saetze.isNotEmpty &&
        saetze.every((s) =>
            s is Map &&
            ['satz', 'fa', 'en', 'zeit'].every((f) => s[f] is String));
    if (!ok) continue;
    out['$key'] = {
      for (final MapEntry(:key, :value) in value.entries) '$key': value,
    };
  }
  return out;
}

/// Übungen der Redemittel-Decks, eine Datei je Deck: ÖSD B2 (Lukas
/// 2026-12-22, «۴ش»), ÖSD C1 («۴ت») und 1010 (2026-12-23, «۴ث»), Goethe B2
/// (2026-12-24, «۴خ»). Ein neues Deck kommt
/// nur hier dazu.
const vokabRedemittelDateien = [
  'assets/data/redemittel_oesd_b2_uebungen.json',
  'assets/data/redemittel_oesd_c1_uebungen.json',
  'assets/data/redemittel_1010_uebungen.json',
  'assets/data/redemittel_goethe_b2_uebungen.json',
];

/// Redemittel: [vokabRedemittelDateien] (eine Datei oder die Liste) ⇒ je Ausdruck- bzw. Satzkarte das
/// Index-Feld `rm` (Felder siehe redemittel_fragen.dart). Pflicht: `nr`,
/// `typ`, `abl` und mindestens ein Satz mit `satz`, `fa`, `en`; die
/// Redemittel-Karte (`nr` 0) dazu `kern`, `fa`, `en`, `funktion`,
/// `situation`. Unvollständige Zeilen fallen weg.
Map<String, Map<String, dynamic>> vokabRedemittelZeilen(Object? daten) {
  if (daten is List) {
    return {for (final d in daten) ...vokabRedemittelZeilen(d)};
  }
  if (daten is! Map) return const {};
  final karten = daten['karten'];
  if (karten is! Map) return const {};
  final out = <String, Map<String, dynamic>>{};
  for (final MapEntry(:key, :value) in karten.entries) {
    if (value is! Map) continue;
    final saetze = value['saetze'];
    final ok = value['nr'] is int &&
        value['typ'] is String &&
        value['abl'] is List &&
        saetze is List &&
        saetze.isNotEmpty &&
        saetze.every((s) =>
            s is Map && ['satz', 'fa', 'en'].every((f) => s[f] is String)) &&
        (value['nr'] != 0 ||
            (['kern', 'fa', 'en'].every((f) => value[f] is String) &&
                value['funktion'] is List &&
                value['situation'] is Map));
    if (!ok) continue;
    out['$key'] = {
      for (final MapEntry(:key, :value) in value.entries) '$key': value,
    };
  }
  return out;
}
