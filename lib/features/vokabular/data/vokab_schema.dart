// FILE: lib/features/vokabular/data/vokab_schema.dart
// PURPOSE: Schema 3.0 des SUPER-PROMPT (WORT-KONVERTER) — EINE Quelle für
//          App, Tests und tool/vokabular_import.dart (فاز V, Stufe ۵).
//          Reines Dart (kein Flutter-Import!), sonst kann das CLI-Tool es nicht laden.
//          Aufgaben: ID-Regel 5 · Batch-Parsen (Array 1–10, tolerant gegen
//          Code-Fences) · Validierung + Normalisierung mit Fehler/Warnung-Report.
//          Einordnung (Regel 17, فاز F.5): berufe/anstoessig/zeitlich/ersatz.
//          Prinzip: fatale Fehler → Karte wird NIE geschrieben; Reparierbares
//          (falsche id, gespeichertes Perfekt, box≠1) wird normalisiert + gewarnt.
import 'dart:convert';

import '../../../core/wort/wort_form.dart';
import 'vokab_formen.dart';

const vokabWortarten = {
  'nomen', 'verb', 'adjektiv', 'artikel', 'pronomen',
  'numerale', 'praeposition', 'konjunktion', 'adverb', 'partikel',
  // Prompt-Regel 23 (Lukas 2026-12-06): Ausdruck = NVV, Redewendung,
  // Redemittel — jede Wendung eine eigene Karte.
  'ausdruck',
  // Lukas 2026-12-06: Zusammenfassungskarte eines Auswendiglernen-Decks —
  // vorne eine Wendung in fa/en, hinten die Formen (Verb, Nomen, Adjektiv)
  // eines Wortes und seine Präpositionen. Kein Symbol, keine Beispiele.
  'zusammenfassung',
};

/// Typen von Ausdruck-Karten (Regel 23).
const vokabAusdruckTypen = ['nomen_verb_verbindung', 'redewendung', 'redemittel'];

/// Prompt-Regel 24 (Lukas 2026-12-06): `weitere_beispiele[].quelle` =
/// Schlüssel des Auswendiglernen-Decks, aus dem der Satz wörtlich stammt.
const vokabBeispielQuellen = [
  'praepositionen', 'verb_praep', 'reflexiv', 'dativ_akkusativ', 'trennbar',
  'unregelm_verben', 'modalverben', 'konnektoren', 'nvv', 'positionsverben',
  'redemittel_goethe_b2', 'redemittel_oesd_b2', 'redemittel_oesd_c1',
  'redemittel_1010',
];
/// Prompt-Regel 25 (Lukas 2026-12-06): Fragewort für eine Sache («worauf»,
/// «worein») und Präposition + Fragepronomen für eine Person («auf wen»).
final vokabFrageSache = RegExp(r'^wo[a-zäöü]+$');
final vokabFragePerson = RegExp(r'^[a-zäöü]+ (wen|wem|wessen)$');
const vokabNiveaus = {'A1', 'A2', 'B1', 'B2', 'C1', 'C2'};

// ── Einordnung (فاز F.5, Lukas 2026-10-14) — Filter «Berufe»,
//    «Respektlos», «Veraltet» in «Alle Wörter». Prompt-Regel 17.
//    Nur linguistische Angaben; Symbole/Farben der Filter rechnet die App.
//    Unbekannte Werte sind FATAL (ein falsches Etikett ist schlimmer als
//    keins). Fehlt ein Feld ganz, ist das erlaubt (ältere Karten bekommen es
//    in F.7 nachgetragen) — dann steht die Karte einfach in keinem Filter.

/// Berufsfelder (feste Reihenfolge = Reihenfolge im Filter).
const vokabBerufe = [
  'pflege_medizin', // پزشکی و پرستاری
  'it', // IT
  'technik', // برق، مکانیک و تأسیسات
  'bau', // ساختمان
  'gastro_hotel', // رستوران و هتل
  'logistik', // حمل‌ونقل و انبار
  'kinder_bildung', // مهدکودک و آموزش
  'reinigung', // نظافت
  'buero', // اداری
];

/// Stufen von «anstoessig» (Filter «بی‌احترامی»).
const vokabAnstoessigStufen = ['vulgaer', 'abwertend', 'diskriminierend'];

/// Werte von «zeitlich» (Filter «منسوخ»).
const vokabZeitlichWerte = ['veraltend', 'veraltet'];

/// Wortarten, bei denen wortnetz = null / < 5 Einträge erlaubt ist (Regel 13).
const _wortnetzOptional = {'artikel', 'pronomen', 'partikel', 'ausdruck'};

/// Pflichtfelder in details je Wortart (TEIL 2) — fehlt eins → Warnung.
const _detailPflicht = <String, Set<String>>{
  'nomen': {'genus', 'plural', 'deklinationstyp', 'zaehlbar'},
  'verb': {'trennbar', 'regelmaessig', 'modalverb', 'hilfsverb', 'reflexiv',
      'stammformen', 'konjugation'},
  'adjektiv': {'steigerung', 'steigerung_regelmaessig', 'gebrauch'},
  'artikel': {'typ', 'deklination'},
  'pronomen': {'untertyp', 'deklination'},
  'numerale': {'untertyp', 'deklinierbar'},
  'praeposition': {'kasus', 'bedeutungen'},
  'konjunktion': {'untertyp', 'wortstellung', 'bedeutungskategorie'},
  'adverb': {'untertyp', 'position', 'steigerbar'},
  'partikel': {'untertyp', 'funktion', 'register'},
  'ausdruck': {'typ', 'bestandteile', 'register'},
  'zusammenfassung': {'deck', 'mutter', 'formen', 'praepositionen', 'karten'},
};

/// Homograph-Kennung (Prompt-Regel 19, Lukas 2026-10-19): gleich
/// geschriebene Wörter derselben Wortart mit eigener Bedeutung bekommen je
/// eine EIGENE Karte. Die häufigste Bedeutung behält die normale id
/// (`nomen_see`), jede weitere hängt eine Kennung an: den Artikel, wenn das
/// Genus sich unterscheidet (die See → `nomen_see_die`), sonst eine Ziffer
/// 2–19 (die Bank «Geldinstitut» → `nomen_bank_2`). So bleiben alle schon
/// veröffentlichten ids und alle id_ref-Verweise auf die Hauptbedeutung gültig.
/// Bis 19 statt 9 (Lukas 2026-12-03): Verben wie «abgehen» haben im Duden
/// mehr als neun Bedeutungen.
final vokabHomographMuster = RegExp(r'^(der|die|das|[2-9]|1[0-9])$');

/// ID-Regel 5: wortart_lemma, Kleinbuchstaben, ä→ae ö→oe ü→ue ß→ss;
/// Nomen ohne Artikel. ('nomen','der Kühlschrank') → 'nomen_kuehlschrank'.
/// Mit [homograph] (Regel 19): ('nomen','die See', homograph: 'die') →
/// 'nomen_see_die'.
String vokabId(String wortart, String wort, {String? homograph}) {
  var lemma = ohneNomenArtikel(wort);
  lemma = lemma
      .toLowerCase()
      .replaceAll('ä', 'ae')
      .replaceAll('ö', 'oe')
      .replaceAll('ü', 'ue')
      .replaceAll('ß', 'ss')
      .replaceAll(' ', '_');
  if (wortart == 'ausdruck' ||
      wortart == 'konjunktion' ||
      (wortart == 'praeposition' && lemma.contains('…'))) {
    // Regel 23: Wendungen enthalten Satzzeichen («…», «/», «,») — in der id
    // nur a–z, 0–9 und «_» (Dateiname und Adresse bleiben sauber).
    // Ebenso zweiteilige Konjunktionen (Regel 22, Deck ⑧ 2026-12-16):
    // «entweder … oder» ⇒ konjunktion_entweder_oder — und die zweiteilige
    // Präposition «um … willen» ⇒ praeposition_um_willen (2026-12-17).
    lemma = lemma
        .replaceAll(RegExp(r'[^a-z0-9_]+'), '_')
        .replaceAll(RegExp(r'_+'), '_')
        .replaceAll(RegExp(r'^_|_$'), '');
  }
  final h = homograph?.trim().toLowerCase() ?? '';
  final id = h.isEmpty ? '${wortart}_$lemma' : '${wortart}_${lemma}_$h';
  return vokabTextkorrekturen[id] ?? id;
}

/// Veröffentlichte Karten, deren TEXT später korrigiert wurde: id aus dem
/// neuen Text ⇒ veröffentlichte id. Eine id bleibt für immer (REGELN 5.6),
/// sonst ginge der Lernfortschritt verloren.
const vokabTextkorrekturen = <String, String>{
  // «ähnlich … um als» ⇒ «ähnlich um wie» (Lukas 2026-12-22)
  'ausdruck_in_meiner_heimat_geht_man_mit_diesem_thema_aehnlich_um_wie_ganz_anders_um_als_in_oesterreich':
      'ausdruck_in_meiner_heimat_geht_man_mit_diesem_thema_aehnlich_ganz_anders_um_als_in_oesterreich',
};

/// Eigenname (Prompt-Regel 18, Lukas 2026-09-24/2026-10-19): Städte,
/// Länder, Regionen, Flüsse, Gebirge … bekommen eine KURZE Nomen-Karte —
/// nur IPA, Bedeutung (fa/en) und Artikel/Genus. Keine Beispiele, kein
/// Wortnetz, keine Synonyme/Komposita/Etymologie. Kennzeichen:
/// `details.eigenname == true`.
bool vokabIstEigenname(Map<String, dynamic> karte) {
  final d = karte['details'];
  return karte['wortart'] == 'nomen' && d is Map && d['eigenname'] == true;
}

/// Bedeutungen (Prompt-Regel 20, Lukas 2026-10-19): Hat EIN Wort mehrere
/// deutlich verschiedene Bedeutungen (die Birne = Obst / Glühbirne), steht in
/// `bedeutungen` je Bedeutung eine Gruppe {fa: [...], en: [...]} — die App
/// nummeriert sie («۱. گلابی ۲. لامپ»). `uebersetzung` bleibt die flache
/// Liste aller Wörter (Suche, ältere Teile der App) und wird aus den Gruppen
/// abgeleitet. Nur EINE Bedeutung ⇒ `bedeutungen: null`.
/// Gibt die Gruppen zurück, wenn es mindestens zwei gültige gibt, sonst null.
List<Map<String, List<String>>>? vokabBedeutungen(Map<String, dynamic> karte) {
  final b = karte['bedeutungen'];
  if (b is! List || b.length < 2) return null;
  final gruppen = <Map<String, List<String>>>[];
  for (final e in b) {
    final g = _bedeutungsGruppe(e);
    if (g == null) return null;
    gruppen.add(g);
  }
  return gruppen;
}

Map<String, List<String>>? _bedeutungsGruppe(Object? e) {
  if (e is! Map) return null;
  List<String>? liste(Object? v) {
    if (v is! List || v.isEmpty) return null;
    if (v.any((x) => x is! String || x.trim().isEmpty)) return null;
    return v.cast<String>().toList();
  }

  final fa = liste(e['fa']);
  final en = liste(e['en']);
  return (fa == null || en == null) ? null : {'fa': fa, 'en': en};
}

/// Deklinationstypen der Nomen (TEIL 2). «adjektivisch» = Prompt-Regel 21
/// (Lukas 2026-10-19): substantiviertes Adjektiv — der Abgeordnete /
/// ein Abgeordneter; die Formen rechnet die App ([vokabAdjektivischeFormen]).
const vokabDeklinationstypen = ['normal', 'n-deklination', 'adjektivisch'];

// ── Regel 22 (Lukas 2026-12-06, Wortschatz Schritt 3): Felder, damit beim
//    Neuschreiben der Auswendiglernen-Decks nichts verloren geht und die
//    Übungen (docs/zukunft/UEBUNGEN.md) ihre Daten haben. Alle optional:
//    fehlt ein Feld, ist das erlaubt (alte Karten); ein unbekannter Wert ist
//    eine Warnung, nie geraten (Regel 14: null statt raten).

/// Verb: Verbklasse (Deck «Unregelmäßige Verben»).
const vokabVerbklassen = ['schwach', 'stark', 'gemischt', 'unregelmaessig'];

/// Verb: Kasus des Reflexivpronomens (sich auskennen ⇒ akkusativ,
/// sich etwas merken ⇒ dativ).
const vokabReflexivKasus = ['akkusativ', 'dativ'];

/// Verb: erlaubte Werte von `reflexiv` (Prompt, Teil 2 — VERB). Nur bei
/// «obligatorisch» zeigen Formen und Übungen «sich».
const vokabReflexivWerte = ['nein', 'optional', 'obligatorisch'];

/// Konjunktion: Bedeutungskategorien (Deck «Satzkonnektoren», 11 Rollen
/// ohne «correlative» — das ist «zweiteilig»).
const vokabBedeutungskategorien = [
  'kausal', 'konzessiv', 'temporal', 'konditional', 'adversativ', 'final',
  'konsekutiv', 'modal', 'additiv', 'alternativ', 'relativ',
];

/// Konjunktion/Präposition: Stilebene.
const vokabRegister = ['formell', 'neutral', 'umgangssprachlich'];

/// Kasusrollen in Beispielsätzen (Deck «Dativ und Akkusativ Verben»).
const vokabKasusRollen = ['nominativ', 'akkusativ', 'dativ', 'genitiv'];

/// Regel 30 (Lukas 2026-12-07): `kasus_karte.typ` — Objekte des Verbs.
const vokabKasusKartenTypen = [
  'dativ',
  'akkusativ',
  'dativ_akkusativ',
  'doppelakkusativ', // jemanden etwas lehren (Lukas 2026-12-30)
];

/// Ablaut-Muster: Vokale Infinitiv–Präteritum–Partizip II, z. B. «i-a-u».
final vokabAblautMuster = RegExp(r'^[a-zäöüie]{1,3}(-[a-zäöüie]{1,3}){2}$');

/// Prüft die Felder von Regel 22 (nur Warnungen).
void _pruefeRegel22(String label, String wortart, Map details,
    List beispiele, List<String> warnungen) {
  if (wortart == 'verb') {
    final pr = details['praefix'];
    if (pr != null) {
      if (pr is! Map ||
          pr['praefix'] is! String ||
          pr['grundverb'] is! String ||
          pr['wechselpraefix'] is! bool) {
        warnungen.add('[$label] details.praefix muss null oder '
            '{praefix, grundverb, wechselpraefix: bool} sein');
      }
    }
    final kl = details['verbklasse'];
    if (kl != null && !vokabVerbklassen.contains(kl)) {
      warnungen.add('[$label] verbklasse «$kl» unbekannt '
          '(${vokabVerbklassen.join(' | ')})');
    }
    final ab = details['ablaut'];
    if (ab != null && (ab is! String || !vokabAblautMuster.hasMatch(ab))) {
      warnungen.add('[$label] ablaut «$ab» ungültig (z. B. «i-a-u»)');
    }
    final refl = details['reflexiv'];
    if (refl != null && !vokabReflexivWerte.contains(refl)) {
      warnungen.add('[$label] reflexiv «$refl» unbekannt '
          '(${vokabReflexivWerte.join(' | ')})');
    }
    final rk = details['reflexivpronomen_kasus'];
    if (rk != null && !vokabReflexivKasus.contains(rk)) {
      warnungen.add('[$label] reflexivpronomen_kasus «$rk» unbekannt '
          '(akkusativ | dativ)');
    }
    if (rk != null && details['reflexiv'] == 'nein') {
      warnungen.add('[$label] reflexivpronomen_kasus bei reflexiv = nein');
    }
  }
  if (wortart == 'konjunktion') {
    final kat = details['bedeutungskategorie'];
    if (kat != null && !vokabBedeutungskategorien.contains(kat)) {
      warnungen.add('[$label] bedeutungskategorie «$kat» unbekannt '
          '(${vokabBedeutungskategorien.join(' | ')})');
    }
    final zt = details['zweiteilig'];
    if (zt != null &&
        (zt is! Map || zt['teil1'] is! String || zt['teil2'] is! String)) {
      warnungen.add('[$label] details.zweiteilig muss null oder '
          '{teil1, teil2} sein');
    }
  }
  if (wortart == 'konjunktion' || wortart == 'praeposition') {
    final reg = details['register'];
    if (reg != null && !vokabRegister.contains(reg)) {
      warnungen.add('[$label] register «$reg» unbekannt '
          '(${vokabRegister.join(' | ')})');
    }
  }
  if (wortart == 'ausdruck') {
    final typ = details['typ'];
    if (!vokabAusdruckTypen.contains(typ)) {
      warnungen.add('[$label] ausdruck: typ «$typ» unbekannt '
          '(${vokabAusdruckTypen.join(' | ')})');
    }
    final reg = details['register'];
    if (reg != null && !vokabRegister.contains(reg)) {
      warnungen.add('[$label] register «$reg» unbekannt '
          '(${vokabRegister.join(' | ')})');
    }
    final teile = details['bestandteile'];
    if (teile is! List || teile.isEmpty) {
      warnungen.add('[$label] ausdruck: bestandteile fehlen (Wörter der Wendung)');
    } else {
      for (final t in teile) {
        if (t is! Map ||
            t['wort'] is! String ||
            !vokabWortarten.contains(t['wortart']) ||
            t['wortart'] == 'ausdruck') {
          warnungen.add('[$label] ausdruck: bestandteil braucht '
              '{wort, wortart, id_ref}');
          continue;
        }
        final ref = vokabId(t['wortart'] as String, t['wort'] as String,
            homograph: t['homograph'] as String?);
        if (t['id_ref'] != ref) {
          warnungen.add('[$label] bestandteil.id_ref "${t['id_ref']}" → "$ref"');
          t['id_ref'] = ref;
        }
      }
    }
  }
  for (final b in beispiele) {
    if (b is! Map || !b.containsKey('kasus_rollen')) continue;
    final rollen = b['kasus_rollen'];
    final satz = (b['satz'] as String? ?? '');
    if (rollen == null) continue;
    if (rollen is! Map) {
      warnungen.add('[$label] kasus_rollen muss ein Objekt sein');
      continue;
    }
    rollen.forEach((kasus, teile) {
      if (!vokabKasusRollen.contains(kasus)) {
        warnungen.add('[$label] kasus_rollen: Kasus «$kasus» unbekannt');
      } else if (teile is! List || teile.any((t) => t is! String)) {
        warnungen.add('[$label] kasus_rollen.$kasus muss eine Liste sein');
      } else {
        for (final t in teile.cast<String>()) {
          if (!satz.contains(t)) {
            warnungen.add('[$label] kasus_rollen.$kasus «$t» steht nicht '
                'im Satz «$satz»');
          }
        }
      }
    });
  }
}

/// Pflichtfelder in details einer Eigenname-Karte (statt der Nomen-Liste).
const _eigennamePflicht = {'eigenname', 'genus', 'mit_artikel'};

/// Konverter-Output → Liste roher Karten. Tolerant: entfernt Code-Fences
/// (Regel 1 verbietet sie, LLMs setzen sie trotzdem), akzeptiert auch ein
/// einzelnes Objekt statt Array. Wirft FormatException bei kaputtem JSON.
List<Map<String, dynamic>> vokabParseBatch(String input) {
  var s = input.trim();
  if (s.startsWith('```')) {
    s = s.replaceFirst(RegExp(r'^```[a-zA-Z]*\s*'), '');
    if (s.endsWith('```')) s = s.substring(0, s.length - 3);
    s = s.trim();
  }
  final decoded = jsonDecode(s);
  final list = decoded is List ? decoded : [decoded];
  return [
    for (final e in list)
      if (e is Map<String, dynamic>)
        e
      else
        throw const FormatException('Eintrag ist kein JSON-Objekt'),
  ];
}

/// Ergebnis der Prüfung EINER Karte.
class VokabPruefung {
  /// Normalisierte Karte — null bei fatalen Fehlern (nie schreiben!).
  final Map<String, dynamic>? karte;
  final List<String> fehler;
  final List<String> warnungen;
  const VokabPruefung(this.karte, this.fehler, this.warnungen);

  bool get ok => karte != null;
}

/// Validiert + normalisiert eine rohe Karte gegen Schema 3.0.
VokabPruefung vokabPruefeKarte(Map<String, dynamic> roh) {
  final fehler = <String>[];
  final warnungen = <String>[];
  // Kopie — Eingabe nie mutieren.
  final karte = jsonDecode(jsonEncode(roh)) as Map<String, dynamic>;

  final wort = karte['wort'];
  final wortart = karte['wortart'];
  final label = (wort is String && wort.isNotEmpty) ? wort : '<ohne wort>';

  // ── fatale Prüfungen ──
  if (wort is! String || wort.trim().isEmpty) {
    fehler.add('[$label] "wort" fehlt oder leer');
  }
  if (wortart is! String || !vokabWortarten.contains(wortart)) {
    fehler.add('[$label] "wortart" ungültig: $wortart');
  }
  final ueb = karte['uebersetzung'];
  if (ueb is! Map ||
      (ueb['fa'] as List?)?.isNotEmpty != true ||
      (ueb['en'] as List?)?.isNotEmpty != true) {
    fehler.add('[$label] "uebersetzung" braucht nicht-leere fa- UND en-Liste');
  }
  if (!vokabNiveaus.contains(karte['niveau'])) {
    fehler.add('[$label] "niveau" ungültig: ${karte['niveau']}');
  }
  final details = karte['details'];
  if (details is! Map) {
    fehler.add('[$label] "details" fehlt oder ist kein Objekt');
  }
  _pruefeEinordnung(karte, label, fehler, warnungen);
  // Regel 19: Homograph-Kennung — falsch ⇒ falsche id ⇒ fatal.
  final homograph = karte['homograph'];
  if (homograph != null) {
    if (homograph is! String || !vokabHomographMuster.hasMatch(homograph)) {
      fehler.add('[$label] "homograph" ungültig: $homograph '
          '(der/die/das oder 2–9)');
    } else if (const {'der', 'die', 'das'}.contains(homograph) &&
        (wortart != 'nomen' ||
            (details is Map && details['genus'] != homograph))) {
      fehler.add('[$label] "homograph" "$homograph" passt nicht zu '
          'wortart/genus — Artikel-Kennung nur bei Nomen mit diesem Genus');
    }
  }
  // Regel 21: «der/die» nur bei substantivierten Adjektiven — sonst wäre
  // das Genus geraten ⇒ fatal.
  if (wortart == 'nomen' &&
      details is Map &&
      details['genus'] == 'der/die' &&
      details['deklinationstyp'] != 'adjektivisch') {
    fehler.add('[$label] genus «der/die» nur mit deklinationstyp '
        '«adjektivisch» (Regel 21)');
  }
  // Regel 18: Eigenname nur als Nomen; Genus muss sicher sein.
  if (details is Map && details['eigenname'] != null) {
    if (details['eigenname'] != true || wortart != 'nomen') {
      fehler.add('[$label] details.eigenname nur als true bei wortart nomen');
    } else if (!const {'der', 'die', 'das'}.contains(details['genus'])) {
      fehler.add('[$label] Eigenname ohne gültiges genus (der/die/das)');
    }
  }
  // Regel 20: kaputte Bedeutungsgruppen ⇒ falsche Nummern ⇒ fatal.
  final bedeutungenRoh = karte['bedeutungen'];
  if (bedeutungenRoh != null &&
      (bedeutungenRoh is! List ||
          bedeutungenRoh.any((e) => _bedeutungsGruppe(e) == null))) {
    fehler.add('[$label] "bedeutungen" ungültig — null oder Liste von '
        '{fa: [...], en: [...]} (je nicht leer)');
  }
  // Zusammenfassungskarte (Lukas 2026-12-06): eigene, kleine Form — keine
  // Beispiele, kein Wortnetz; die Formen sind Verweise auf echte Karten.
  if (fehler.isEmpty && wortart == 'zusammenfassung') {
    final d = details as Map;
    if (!vokabBeispielQuellen.contains(d['deck'])) {
      fehler.add('[$label] zusammenfassung: deck «${d['deck']}» unbekannt');
    }
    // Satzkarte (Deck ③, Lukas 2026-12-07): ein Satz je Karte — vorne
    // fa/en in "uebersetzung", hinten "satz" (Deutsch) + kasus_rollen.
    final satzKarte = d['satz'] != null;
    if (satzKarte) {
      final satz = d['satz'];
      if (satz is! String || satz.trim().isEmpty) {
        fehler.add('[$label] zusammenfassung: satz muss ein Text sein');
      } else {
        final r = d['kasus_rollen'];
        // Deck ⑧ Konnektoren (Lukas 2026-12-16): geübt wird der Satzbau
        // um den Konnektor, nicht der Kasus ⇒ kasus_rollen dort freiwillig.
        // Deck ⑦ Modalverben (2026-12-21, «۴ق»): geübt werden Bedeutung und
        // Verbformen um das Modalverb (viele Sätze ohne Objekt, «Er muss
        // krank sein») ⇒ ebenso freiwillig.
        // NVV (2026-12-22, «۴ر»): geübt werden Nomen, Verb, Präposition und
        // sich der Wendung ⇒ ebenso freiwillig.
        // Redemittel (2026-12-22, «۴ش»): geübt werden der feste Teil und die
        // Fortsetzung ⇒ ebenso freiwillig.
        if (r == null &&
            const {
              'konnektoren', 'modalverben', 'nvv', 'redemittel_oesd_b2',
              'redemittel_oesd_c1', 'redemittel_1010', 'redemittel_goethe_b2',
            }.contains(d['deck'])) {
        } else if (r is! Map || r.isEmpty) {
          fehler.add('[$label] zusammenfassung: Satzkarte braucht kasus_rollen');
        } else {
          r.forEach((k, teile) {
            if (!const ['dativ', 'akkusativ'].contains(k) ||
                teile is! List ||
                teile.isEmpty ||
                teile.any((t) => t is! String || !satz.contains(t))) {
              fehler.add('[$label] zusammenfassung: kasus_rollen.$k ungültig '
                  'oder nicht wörtlich im Satz');
            }
          });
        }
      }
    }
    for (final feld in satzKarte
        ? const ['karten']
        : const ['formen', 'praepositionen', 'karten']) {
      final l = d[feld];
      if (l is! List || l.isEmpty || l.any((x) => x is! String || x.isEmpty)) {
        fehler.add('[$label] zusammenfassung: $feld muss eine nicht-leere '
            'Liste von Texten sein');
      }
    }
    if (d['mutter'] is! String && !satzKarte) {
      fehler.add('[$label] zusammenfassung: mutter fehlt');
    }
    final id = karte['id'];
    if (id is! String || !RegExp(r'^zusammenfassung_[a-z0-9_]+$').hasMatch(id)) {
      fehler.add('[$label] zusammenfassung: id «$id» ungültig');
    }
    return VokabPruefung(fehler.isEmpty ? karte : null, fehler, warnungen);
  }
  if (fehler.isNotEmpty) return VokabPruefung(null, fehler, warnungen);
  wortart as String;
  wort as String;
  details as Map;

  // ── Normalisierung + Warnungen ──
  if (karte['schema'] != '3.0') {
    warnungen.add('[$label] schema "${karte['schema']}" ≠ "3.0" — gesetzt');
    karte['schema'] = '3.0';
  }
  final abgeleitet =
      vokabId(wortart, wort, homograph: karte['homograph'] as String?);
  final eigenname = vokabIstEigenname(karte);
  if (karte['id'] != abgeleitet) {
    warnungen.add('[$label] id "${karte['id']}" → korrigiert zu "$abgeleitet"');
    karte['id'] = abgeleitet;
  }
  if (karte['box'] != 1) {
    warnungen.add('[$label] box=${karte['box']} → 1 gesetzt');
    karte['box'] = 1;
  }
  if (karte['nextReviewDate'] != null) {
    warnungen.add('[$label] nextReviewDate → null gesetzt');
    karte['nextReviewDate'] = null;
  }

  // Bedeutungen (Regel 20): eine Gruppe allein ist keine Nummerierung wert;
  // uebersetzung = alle Gruppen hintereinander (eine Quelle, kein Widerspruch).
  if (bedeutungenRoh is List && bedeutungenRoh.length < 2) {
    warnungen.add('[$label] bedeutungen mit nur ${bedeutungenRoh.length} '
        'Gruppe → null gesetzt');
    karte['bedeutungen'] = null;
  }
  final bedeutungen = vokabBedeutungen(karte);
  if (bedeutungen != null) {
    final flach = {
      for (final sprache in const ['fa', 'en'])
        sprache: [for (final g in bedeutungen) ...g[sprache]!],
    };
    final ueb = karte['uebersetzung'] as Map;
    for (final sprache in const ['fa', 'en']) {
      if (!_gleich(flach[sprache]!, (ueb[sprache] as List).cast<Object?>())) {
        warnungen.add('[$label] uebersetzung.$sprache ≠ bedeutungen → '
            'aus den Bedeutungen gesetzt');
        ueb[sprache] = flach[sprache];
      }
    }
  }

  // Beispiele (Regel 9): der Prompt erzeugt genau 2; weitere Beispiele, die
  // Lukas ausdrücklich ergänzt (z. B. adjektiv_arisch, 2026-09-25), sind
  // erlaubt — Beispiele werden nur erweitert, nie gekürzt. Weniger als 2 ⇒
  // Warnung. Zielwort muss in JEDEM Satz vorkommen.
  final beispiele = (karte['beispiele'] as List?) ?? const [];
  if (beispiele.length < 2 && !eigenname) {
    warnungen.add('[$label] ${beispiele.length} Beispiele statt 2');
  }
  // Regel 28: Präpositionskarte ⇒ das Wort ohne Präposition muss im Satz
  // stehen (die kopierten Beispiele der Wortkarte zeigen das Wort allein).
  final pkStamm = karte['praep_karte'];
  final stamm = _lueckenStamm(
      wortart,
      pkStamm is Map && pkStamm['ohne_praeposition'] is String
          ? (pkStamm['ohne_praeposition'] as String)
              .replaceFirst(RegExp(r'^sich '), '')
          : wort);
  // Verben: der Satz zeigt meist eine KONJUGIERTE Form («ging», «rief … an»)
  // — gilt als erkennbar, wenn ein Wort des Satzes eine Form der Karte ist
  // (dieselbe Formenliste wie die Suche, Regel 16).
  final verbFormen = wortart == 'verb'
      ? {...formenAusKarte(karte), wortSchluessel(wort)}
      : const <String>{};
  bool verbFormImSatz(String satz) {
    final w = satz
        .split(RegExp(r'\s+'))
        .map(wortSchluessel)
        .where((t) => t.isNotEmpty)
        .toList();
    for (final t in w) {
      if (verbFormen.contains(t)) return true;
      for (final p in w) {
        if (p != t && verbFormen.contains('$p$t')) return true;
      }
    }
    return false;
  }

  // Regel 20: jedes Beispiel nennt seine Bedeutung (1 … n); jede Bedeutung
  // braucht mindestens ein Beispiel. Ohne Bedeutungen kein «bedeutung».
  final belegt = <int>{};
  for (final b in beispiele) {
    final m = b as Map;
    if (!m.containsKey('bedeutung')) continue;
    final nr = m['bedeutung'];
    if (bedeutungen == null) {
      warnungen.add('[$label] Beispiel mit «bedeutung», aber keine '
          'bedeutungen → entfernt');
      m.remove('bedeutung');
    } else if (nr is! int || nr < 1 || nr > bedeutungen.length) {
      warnungen.add('[$label] Beispiel: bedeutung $nr ungültig → entfernt');
      m.remove('bedeutung');
    } else {
      belegt.add(nr);
    }
  }
  if (bedeutungen != null) {
    for (var i = 1; i <= bedeutungen.length; i++) {
      if (!belegt.contains(i)) {
        warnungen.add('[$label] Bedeutung $i ohne Beispiel (Regel 20)');
      }
    }
  }

  for (final b in beispiele) {
    final satz = (b as Map)['satz'] as String? ?? '';
    if (satz.isEmpty) {
      warnungen.add('[$label] Beispiel ohne satz');
    } else if (stamm.length >= 3 &&
        !satz.toLowerCase().contains(stamm) &&
        !(wortart == 'verb' && verbFormImSatz(satz)) &&
        !(details['typ'] == 'redemittel' && _redemittelImSatz(wort, satz))) {
      warnungen.add(
          '[$label] Zielwort nicht erkennbar im Beispiel: "$satz" (Lückentext!)');
    }
  }

  // Details: Pflichtfelder + verbotene abgeleitete Formen (Regel 7).
  for (final key in eigenname
      ? _eigennamePflicht
      : _detailPflicht[wortart] ?? const <String>{}) {
    if (!details.containsKey(key)) {
      warnungen.add('[$label] details.$key fehlt');
    }
  }
  if (wortart == 'nomen' && !eigenname) {
    final typ = details['deklinationstyp'];
    if (typ != null && !vokabDeklinationstypen.contains(typ)) {
      warnungen.add('[$label] deklinationstyp «$typ» unbekannt '
          '(${vokabDeklinationstypen.join(' | ')})');
    }
    final genus = details['genus'];
    if (genus != null && !nomenArtikel.contains(genus)) {
      warnungen.add('[$label] genus «$genus» ungültig (der | die | das | der/die)');
    }
    if (typ == 'adjektivisch') {
      // Regel 21: Lemma = schwache Form mit -e (der Abgeordnete, das Gute),
      // Artikel im Lemma = genus.
      final lemma = ohneNomenArtikel(wort);
      if (!lemma.endsWith('e')) {
        warnungen.add('[$label] adjektivisch: Lemma endet nicht auf -e '
            '(der Abgeordnete, das Gute)');
      }
      if (!wort.trim().startsWith('$genus ')) {
        warnungen.add('[$label] adjektivisch: Artikel im Lemma ≠ genus «$genus»');
      }
    }
  }
  if (eigenname) {
    // Regel 18: «mit_artikel» sagt, ob der Name mit Artikel gebraucht wird
    // (die Schweiz) oder ohne (Aachen) — das Lemma muss dazu passen.
    final mitArtikel = details['mit_artikel'];
    final hatArtikel = wort.trim().toLowerCase().startsWith('${details['genus']} ');
    if (mitArtikel is! bool) {
      warnungen.add('[$label] details.mit_artikel muss true/false sein');
    } else if (mitArtikel != hatArtikel) {
      warnungen.add('[$label] Lemma passt nicht zu mit_artikel=$mitArtikel '
          '(mit Artikel: «die Schweiz», ohne: «Aachen»)');
    }
  }
  if (wortart == 'verb') {
    final konj = details['konjugation'];
    if (konj is Map && konj.containsKey('perfekt')) {
      warnungen.add('[$label] konjugation.perfekt entfernt (App baut es)');
      konj.remove('perfekt');
    }
    // Regel 16 (Lukas 2026-10-11): alle Formen auf einer Karte — die Suche
    // findet nur, was die Karte nennt (vokab_formen.dart).
    if (konj is Map) {
      for (final teil in const [
        'praesens', 'praeteritum', 'konjunktiv1', 'konjunktiv2', 'imperativ',
      ]) {
        if (!konj.containsKey(teil)) {
          warnungen.add('[$label] konjugation.$teil fehlt (Regel 16)');
        }
      }
    }
  }
  _pruefeRegel22(label, wortart, details, beispiele, warnungen);
  // Regel 24: weitere Beispiele aus Auswendiglernen — Form + Quelle.
  final weitere = karte['weitere_beispiele'];
  if (weitere != null) {
    if (weitere is! List) {
      fehler.add('[$label] weitere_beispiele ist keine Liste');
    } else {
      for (final w in weitere) {
        if (w is! Map || (w['satz'] as String? ?? '').trim().isEmpty) {
          fehler.add('[$label] weitere_beispiele: Eintrag ohne «satz»');
          continue;
        }
        if (!vokabBeispielQuellen.contains(w['quelle'])) {
          warnungen.add('[$label] weitere_beispiele: quelle '
              '«${w['quelle']}» unbekannt (${vokabBeispielQuellen.join(' | ')})');
        }
      }
    }
  }
  // Regel 25: Fragewörter + Stilebene bei fester Präposition (nur Warnungen).
  for (final feld in const ['rektion', 'mit_praeposition']) {
    final liste = details[feld] ?? karte[feld];
    if (liste is! List) continue;
    for (final m in liste.whereType<Map>()) {
      final muster = m['muster'];
      final fs = m['frage_sache'];
      if (fs != null && (fs is! String || !vokabFrageSache.hasMatch(fs))) {
        warnungen.add('[$label] $feld «$muster»: frage_sache «$fs» ungültig '
            '(z. B. «worauf»)');
      }
      final fp = m['frage_person'];
      if (fp != null && (fp is! String || !vokabFragePerson.hasMatch(fp))) {
        warnungen.add('[$label] $feld «$muster»: frage_person «$fp» ungültig '
            '(z. B. «auf wen»)');
      }
      final reg = m['register'];
      if (reg != null && !vokabRegister.contains(reg)) {
        warnungen.add('[$label] $feld «$muster»: register «$reg» unbekannt '
            '(${vokabRegister.join(' | ')})');
      }
    }
  }
  // Regel 27: Kartenfamilie — Grund-id des Mutterworts (Prinzip 9).
  final mutter = karte['mutter'];
  if (mutter != null &&
      (mutter is! String || !RegExp(r'^[a-z]+_[a-z0-9_]+$').hasMatch(mutter) ||
          mutter.contains('__'))) {
    fehler.add('[$label] mutter «$mutter» ist keine Grund-id (z. B. verb_freuen)');
  }
  // Regel 28: Präpositionskarte + Hinweis vorne.
  final pk = karte['praep_karte'];
  if (pk != null) {
    if (pk is! Map ||
        (pk['praeposition'] as String? ?? '').trim().isEmpty ||
        !const ['akkusativ', 'dativ', 'genitiv', 'nominativ']
            .contains(pk['kasus']) ||
        (pk['ohne_praeposition'] as String? ?? '').trim().isEmpty) {
      fehler.add('[$label] praep_karte muss {praeposition, kasus, '
          'ohne_praeposition} sein');
    } else if (!(karte['wort'] as String? ?? '')
        .endsWith(' ${pk['praeposition']}')) {
      warnungen.add('[$label] praep_karte: «wort» endet nicht auf die Präposition');
    }
    // Weitere richtige Präpositionen ohne eigene Karte (der Geruch nach /
    // von): die Übungen zeigen sie nie als falsche Antwort.
    if (pk is Map && pk['auch_richtig'] != null) {
      final auch = pk['auch_richtig'];
      if (auch is! List ||
          auch.isEmpty ||
          auch.any((p) =>
              p is! String || p.trim().isEmpty || p == pk['praeposition'])) {
        fehler.add('[$label] praep_karte.auch_richtig: Liste anderer '
            'Präpositionen');
      }
    }
  }
  // Regel 30 (Deck ③, Lukas 2026-12-07): Kasus des Verbs + Fragewörter.
  final kk = karte['kasus_karte'];
  if (kk != null) {
    final fragen = kk is Map ? kk['fragen'] : null;
    if (kk is! Map ||
        !vokabKasusKartenTypen.contains(kk['typ']) ||
        fragen is! List ||
        fragen.isEmpty ||
        fragen.any((f) => !const ['wem', 'wen', 'was', 'wie'].contains(f))) {
      fehler.add('[$label] kasus_karte muss {typ: dativ | akkusativ | '
          'dativ_akkusativ | doppelakkusativ, fragen: [wem | wen | was | '
          'wie]} sein');
    } else if (kk['auch'] != null &&
        (kk['auch'] is! List ||
            (kk['auch'] as List).any((t) =>
                t == kk['typ'] || !vokabKasusKartenTypen.contains(t)))) {
      fehler.add('[$label] kasus_karte.auch: Liste anderer Kasus-Typen');
    } else if (wortart != 'verb') {
      fehler.add('[$label] kasus_karte nur bei Verben');
    }
  }
  // Kasusnamen immer ausgeschrieben (Lukas 2026-12-30, kasus_namen.dart).
  final kurz = _kasusKurz(karte);
  if (kurz != null) {
    fehler.add('[$label] Kasus abgekürzt oder umgeschrieben: «$kurz» — immer '
        'Akkusativ · Dativ · Genitiv · Nominativ');
  }
  final hv = karte['hinweis_vorne'];
  if (hv != null &&
      (hv is! Map ||
          (hv['fa'] as String? ?? '').trim().isEmpty ||
          (hv['en'] as String? ?? '').trim().isEmpty)) {
    fehler.add('[$label] hinweis_vorne muss {fa, en} sein');
  }
  // Regel 26: Hinweise aus Auswendiglernen — {text: {fa, en}, quelle, muster}.
  final hinweise = karte['deck_hinweise'];
  if (hinweise != null) {
    if (hinweise is! List) {
      fehler.add('[$label] deck_hinweise ist keine Liste');
    } else {
      for (final h in hinweise) {
        final text = h is Map ? h['text'] : null;
        if (text is! Map ||
            (text['fa'] as String? ?? '').trim().isEmpty ||
            (text['en'] as String? ?? '').trim().isEmpty) {
          fehler.add('[$label] deck_hinweise: Eintrag ohne text {fa, en}');
          continue;
        }
        if (!vokabBeispielQuellen.contains(h['quelle'])) {
          warnungen.add('[$label] deck_hinweise: quelle «${h['quelle']}» '
              'unbekannt (${vokabBeispielQuellen.join(' | ')})');
        }
        final mu = h['muster'];
        if (mu != null && mu is! String) {
          warnungen.add('[$label] deck_hinweise: muster muss Text oder null sein');
        }
      }
    }
  }
  if (wortart == 'nomen' && details.containsKey('genitiv')) {
    warnungen.add('[$label] details.genitiv entfernt (App leitet ihn ab)');
    details.remove('genitiv');
  }

  // Etymologie (Regel 12): zweisprachig {fa, en} — sonst sieht z. B. der
  // EN-Modus persische Glossen. String = altes Format (nur Warnung).
  final ety = karte['etymologie'];
  if (ety is String) {
    warnungen.add(
        '[$label] etymologie einsprachig (String) — {fa, en} erwartet');
  } else if (ety != null &&
      (ety is! Map || ety['fa'] is! String || ety['en'] is! String)) {
    warnungen.add('[$label] etymologie ungültig — {fa, en} oder null erwartet');
  }

  // Wortnetz (Regel 13): genau 5 Verweise mit id_ref; bei
  // artikel/pronomen/partikel darf es null / kürzer sein.
  final netz = karte['wortnetz'];
  if (netz == null) {
    if (!_wortnetzOptional.contains(wortart) && !eigenname) {
      warnungen.add('[$label] wortnetz fehlt');
    }
  } else if (netz is Map) {
    final woerter = (netz['woerter'] as List?) ?? const [];
    if (woerter.length != 5 && !_wortnetzOptional.contains(wortart)) {
      warnungen.add('[$label] wortnetz hat ${woerter.length} statt 5 Wörter');
    }
    for (final w in woerter) {
      final wMap = w as Map;
      final wWortart = wMap['wortart'] as String? ?? '';
      final wWort = wMap['wort'] as String? ?? '';
      final ref = vokabId(wWortart, wWort,
          homograph: wMap['homograph'] as String?);
      if (wMap['id_ref'] != ref) {
        warnungen.add(
            '[$label] wortnetz "$wWort": id_ref "${wMap['id_ref']}" → "$ref"');
        wMap['id_ref'] = ref;
      }
    }
  }

  return VokabPruefung(karte, fehler, warnungen);
}

/// Regel 17 (فاز F.5): berufe · anstoessig · zeitlich · ersatz.
/// Fehlt ein Feld ⇒ nichts. Unbekannter Wert ⇒ Fehler (fatal).
/// Normalisiert: doppelte Berufe weg (Reihenfolge wie [vokabBerufe]),
/// ersatz.id_ref nach ID-Regel 5.
void _pruefeEinordnung(Map<String, dynamic> karte, String label,
    List<String> fehler, List<String> warnungen) {
  if (karte.containsKey('berufe')) {
    final b = karte['berufe'];
    if (b is! List) {
      fehler.add('[$label] "berufe" muss eine Liste sein');
    } else {
      final unbekannt =
          b.where((x) => x is! String || !vokabBerufe.contains(x)).toList();
      if (unbekannt.isNotEmpty) {
        fehler.add('[$label] "berufe" unbekannt: $unbekannt '
            '(erlaubt: ${vokabBerufe.join(', ')})');
      } else {
        final sauber = [
          for (final x in vokabBerufe)
            if (b.contains(x)) x,
        ];
        if (sauber.length != b.length || !_gleich(sauber, b)) {
          warnungen.add('[$label] berufe sortiert/entdoppelt: $sauber');
          karte['berufe'] = sauber;
        }
      }
    }
  }

  final a = karte['anstoessig'];
  if (a != null) {
    if (a is! Map || !vokabAnstoessigStufen.contains(a['stufe'])) {
      fehler.add('[$label] "anstoessig" ungültig — null oder '
          '{stufe: ${vokabAnstoessigStufen.join('|')}, erklaerung: {fa, en}}');
    } else {
      final e = a['erklaerung'];
      if (e is! Map ||
          e['fa'] is! String ||
          (e['fa'] as String).trim().isEmpty ||
          e['en'] is! String ||
          (e['en'] as String).trim().isEmpty) {
        warnungen.add('[$label] anstoessig.erklaerung braucht fa + en '
            '(warum anstößig, was stattdessen)');
      }
    }
  }

  final z = karte['zeitlich'];
  if (z != null && !vokabZeitlichWerte.contains(z)) {
    fehler.add('[$label] "zeitlich" ungültig: $z '
        '(null | ${vokabZeitlichWerte.join(' | ')})');
  }

  final ersatz = karte['ersatz'];
  if (ersatz != null) {
    if (ersatz is! Map ||
        ersatz['wort'] is! String ||
        (ersatz['wort'] as String).trim().isEmpty ||
        !vokabWortarten.contains(ersatz['wortart'])) {
      fehler.add('[$label] "ersatz" ungültig — null oder '
          '{wort, wortart, uebersetzung: {fa, en}, id_ref}');
    } else {
      final ref = vokabId(ersatz['wortart'] as String, ersatz['wort'] as String,
          homograph: ersatz['homograph'] as String?);
      if (ersatz['id_ref'] != ref) {
        warnungen.add(
            '[$label] ersatz.id_ref "${ersatz['id_ref']}" → "$ref"');
        ersatz['id_ref'] = ref;
      }
      if (a == null && z == null) {
        warnungen.add('[$label] ersatz ohne anstoessig/zeitlich — wozu?');
      }
    }
  } else if (z == 'veraltet') {
    warnungen.add('[$label] zeitlich = veraltet, aber kein ersatz '
        '(heutiges Wort fehlt)');
  }
}

bool _gleich(List<Object?> a, List<Object?> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// Redemittel nennen oft Varianten («Im Vordergrund / Hintergrund … sieht
/// man»): erkennbar, wenn mindestens zwei ihrer Wörter im Satz stehen
/// (Lukas 2026-12-22, UEBUNGEN «۴ش»).
bool _redemittelImSatz(String wort, String satz) {
  Set<String> woerter(String s) => {
        for (final m in RegExp(r'\p{L}+', unicode: true).allMatches(s))
          m[0]!.toLowerCase(),
      };
  final imSatz = woerter(satz);
  if (woerter(wort).intersection(imSatz).length >= 2) return true;
  // Varianten aus einem Wort («Schließlich/Schlussendlich ...»): eine genügt.
  return wort.split('/').any((v) {
    final w = woerter(v);
    return w.isNotEmpty && imSatz.containsAll(w);
  });
}

/// Stamm fürs Zielwort-im-Satz-Matching: Artikel weg, bei Verben
/// Infinitivendung -en/-n weg, klein. Heuristik — nur für Warnungen.
String _lueckenStamm(String wortart, String wort) {
  var lemma = ohneNomenArtikel(wort).toLowerCase();
  if (wortart == 'ausdruck') {
    // Regel 23: das Nomen der Wendung (Verbformen ändern sich, das Nomen
    // bleibt: «Abschied nehmen von» ⇒ abschied, «in Kauf nehmen» ⇒ kauf);
    // ohne Nomen das längste Wort.
    final nomen = RegExp(r'(?<![\p{L}])\p{Lu}[\p{L}]{2,}', unicode: true)
        .allMatches(ohneNomenArtikel(wort))
        .map((m) => m.group(0)!.toLowerCase())
        .toList();
    if (nomen.isNotEmpty) return nomen.first;
    final woerter = lemma
        .split(RegExp(r'[^a-zäöüß]+'))
        .where((w) => w.length >= 3)
        .toList()
      ..sort((a, b) => b.length.compareTo(a.length));
    if (woerter.isEmpty) return '';
    // Nur Verb («sich melden»): ohne Endung, damit «gemeldet» zählt.
    return woerter.first.replaceFirst(RegExp(r'en$'), '');
  }
  if ((wortart == 'konjunktion' || wortart == 'praeposition') &&
      lemma.contains('…')) {
    // Zweiteilig (Regel 22): der erste Teil steht im Satz zusammenhängend
    // («entweder … oder» ⇒ entweder; «um … willen» ⇒ um).
    return lemma.split('…').first.trim();
  }
  if (wortart == 'verb') {
    if (lemma.endsWith('en')) {
      lemma = lemma.substring(0, lemma.length - 2);
    } else if (lemma.endsWith('n')) {
      lemma = lemma.substring(0, lemma.length - 1);
    }
  }
  return lemma;
}

final _kasusKurzRe = RegExp(
  r'(?<![\p{L}])(Akk|Dat)(?![\p{L}])|\+ ?(?:Gen|Nom)(?![\p{L}])|[آا]کوزاتیو|داتیو',
  unicode: true,
);

/// Erster Text der Karte mit abgekürztem/umgeschriebenem Kasusnamen.
String? _kasusKurz(Object? x) {
  if (x is String) return _kasusKurzRe.hasMatch(x) ? x : null;
  final kinder = x is Map
      ? x.values
      : x is List
      ? x
      : const [];
  for (final k in kinder) {
    if (_kasusKurz(k) case final t?) return t;
  }
  return null;
}
