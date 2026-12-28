// FILE: lib/features/vokabular/controllers/vokabular_controller.dart
// PURPOSE: Wortdaten des Vokabular-Archivs für die App (فاز V).
//
// V.2 (2026-09-16): ZWEI Stufen statt „alles beim Start":
//   · [vokabIndexProvider] — der Wortindex (assets/vocab_index/, seit
//     2026-11-16 in Stücken je Anfangsbuchstabe) mit den Feldern für Liste,
//     Suche, Zähler und Symbol. Beim ersten Gebrauch geladen.
//   · [vokabKarteProvider] — die VOLLE Karte eines Worts, erst beim Öffnen
//     der Wort-Seite (eine Datei aus assets/vocab/<wortart>/<id>.json).
// Vorher las dieser Provider jede Karten-Datei beim Start — im Browser eine
// Netzanfrage je Wort, bei ~26.200 Wörtern nicht mehr lauffähig.
//
// Inhalt ist read-only; der Nutzerzustand (Leitner, Listen, Notizen) liegt
// getrennt in drift (vokabular_user_state.dart → UserStateRepository).
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/vokab_index.dart';
import '../data/vokab_karten_lader.dart';
import '../data/vokab_formen.dart';

// vokabId (ID-Regel 5) lebt in vokab_schema.dart (reines Dart) — EINE
// Quelle für App + tool/vokabular_import.dart; hier re-exportiert, damit
// Screens/Tests weiter aus dem Controller importieren können.
export '../data/vokab_schema.dart' show vokabId;

/// Alle Wörter des Archivs als INDEX-Einträge, sortiert nach Wort.
///
/// ⚠️ Das sind NICHT die vollen Karten — nur id, wort, wortart, niveau,
/// uebersetzung und die Symbol-Felder aus details (vokab_index.dart). Wer
/// Beispiele, Konjugation oder Wortnetz braucht, nimmt [vokabKarteProvider].
///
/// Der Index liegt in Stücken (vokab_index.dart): erst die Liste, dann alle
/// Stücke gleichzeitig. `cache: false` — die Texte (zusammen ~5 MB) sollen
/// nicht neben den gelesenen Einträgen im Speicher liegen bleiben; dieser
/// Provider hält das Ergebnis ohnehin.
final vokabIndexProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final stuecke = vokabIndexStueckeLesen(
      await rootBundle.loadString(vokabIndexStueckeDatei, cache: false));
  return vokabIndexZusammen(await Future.wait([
    for (final datei in stuecke)
      rootBundle.loadString(datei, cache: false).then(vokabIndexStueckLesen),
  ]));
});

/// Schneller Lookup id → Index-Eintrag (gibt es das Wort? — Wortnetz-Links,
/// Dativ-Liste).
final vokabIndexByIdProvider =
    FutureProvider<Map<String, Map<String, dynamic>>>((ref) async {
  final eintraege = await ref.watch(vokabIndexProvider.future);
  return {for (final e in eintraege) (e['id'] as String? ?? ''): e};
});

/// Homographen (Prompt-Regel 19, Lukas 2026-10-19): id → die ANDEREN Karten
/// derselben Familie (der See ↔ die See, die Bank ↔ die Bank²), in der
/// Reihenfolge ihrer Nummer. Fehlt die id ⇒ keine Familie ⇒ leer.
final vokabHomographeProvider =
    FutureProvider<Map<String, List<Map<String, dynamic>>>>((ref) async {
  final nachId = await ref.watch(vokabIndexByIdProvider.future);
  final familien = vokabHomographFamilien(nachId.values);
  return {
    for (final ids in familien.values)
      for (final id in ids)
        id: [
          for (final andere in ids)
            if (andere != id && nachId[andere] != null) nachId[andere]!,
        ],
  };
});

/// Welche Stücke der Formen-Tabelle es gibt (L.5f-Nachtrag 2026-09-23).
final vokabFormenStueckeProvider = FutureProvider<Set<String>>((ref) async {
  final text = await rootBundle.loadString(vokabFormenStueckeDatei);
  return (jsonDecode(text) as List).cast<String>().toSet();
});

/// Ein Stück der Formen-Tabelle: Schlüssel der gebeugten Form → Karten-ids.
final vokabFormenStueckProvider =
    FutureProvider.family<Map<String, List<String>>, String>(
        (ref, datei) async {
  final roh = jsonDecode(await rootBundle.loadString(datei)) as Map;
  return {
    for (final e in roh.entries)
      e.key as String: (e.value as List).cast<String>(),
  };
});

/// Index-Einträge der Karten, zu denen die GEBEUGTE Form [schluessel] gehört
/// («aalartige» ⇒ Karte «aalartig»). Leer, wenn keine.
final vokabNachFormProvider =
    FutureProvider.family<List<Map<String, dynamic>>, String>(
        (ref, schluessel) async {
  if (schluessel.isEmpty) return const [];
  final datei = vokabFormenDatei(schluessel);
  final stuecke = await ref.watch(vokabFormenStueckeProvider.future);
  if (!stuecke.contains(datei)) return const [];
  final tabelle = await ref.watch(vokabFormenStueckProvider(datei).future);
  final ids = tabelle[schluessel] ?? const <String>[];
  if (ids.isEmpty) return const [];
  final nachId = await ref.watch(vokabIndexByIdProvider.future);
  return [for (final id in ids) if (nachId[id] != null) nachId[id]!];
});

/// Karten, zu denen die Suche [query] als GEBEUGTE FORM gehört («ging» ⇒
/// gehen) — über alle Schlüssel der Anfrage (vokabSuchSchluessel). Eigener
/// Provider (فاز F.1, 2026-10-14), damit «Alle Wörter» diese Treffer im
/// Rang «Form» ganz oben einsortieren kann (such_rang.dart).
final vokabFormTrefferProvider =
    FutureProvider.family<List<Map<String, dynamic>>, String>(
        (ref, query) async {
  final q = query.trim();
  if (q.isEmpty) return const [];
  final ueberForm = <Map<String, dynamic>>[];
  for (final s in vokabSuchSchluessel(q)) {
    ueberForm.addAll(await ref.watch(vokabNachFormProvider(s).future));
  }
  return ueberForm;
});

/// Archiv-Suche MIT gebeugten Formen (Entscheidung Lukas, 2026-09-30):
/// Wer eine gebeugte Form sucht («aalartige», «Häuser», «ging»), findet die
/// Karte — für jede Wortart, deren Formen die Formen-Tabelle kennt
/// (vokab_formen.dart). Reihenfolge: zuerst die Karten, zu denen die Suche
/// als FORM gehört (das gesuchte Wort selbst), dann die normalen Treffer über
/// wort + Übersetzungen ([vokabKartePasst]); jede Karte nur einmal.
/// `query` wie in der Suchleiste (klein, getrimmt). Leer ⇒ leere Liste.
final vokabSucheProvider =
    FutureProvider.family<List<Map<String, dynamic>>, String>(
        (ref, query) async {
  final q = query.trim();
  if (q.isEmpty) return const [];
  final alle = await ref.watch(vokabIndexProvider.future);
  // Alle Schlüssel der Anfrage (ganze Anfrage, getrenntes Verb wieder
  // zusammengesetzt, einzelne Wörter — vokabSuchSchluessel).
  final ueberForm = await ref.watch(vokabFormTrefferProvider(q).future);
  return vokabTrefferZusammen(
      ueberForm, vokabTextTreffer(alle, await ref.watch(vokabSuchTexteProvider.future), q));
});

/// Suchtext je Index-Eintrag (Wort + Übersetzungen, klein), EINMAL gebaut:
/// die Suche läuft bei jedem Tippen über alle Karten — sie darf dafür nicht
/// jedes Mal alles neu kleinschreiben (Tempo, Lukas 2026-12-22).
final vokabSuchTexteProvider = FutureProvider<List<String>>((ref) async =>
    [for (final k in await ref.watch(vokabIndexProvider.future)) vokabSuchText(k)]);

/// Wort und Übersetzungen, je Zeile eine Angabe. Der Zeilenumbruch trennt
/// sie: eine Suche (immer einzeilig) trifft nie über zwei Angaben hinweg —
/// genau wie [vokabKartePasst].
String vokabSuchText(Map<String, dynamic> karte) {
  final u = karte['uebersetzung'] as Map?;
  return [
    karte['wort'] as String? ?? '',
    for (final lang in const ['fa', 'en'])
      ...((u?[lang] as List?) ?? const []).cast<String>(),
  ].join('\n').toLowerCase();
}

/// Die [karten], deren Suchtext (gleiche Stelle in [texte]) [query] enthält.
List<Map<String, dynamic>> vokabTextTreffer(
    List<Map<String, dynamic>> karten, List<String> texte, String query) {
  final q = query.toLowerCase();
  return [
    for (var i = 0; i < karten.length; i++)
      if (texte[i].contains(q)) karten[i],
  ];
}

/// Form-Treffer zuerst, dann Text-Treffer; doppelte ids fallen weg.
/// Reines Dart — von [vokabSucheProvider] und den Tests genutzt.
List<Map<String, dynamic>> vokabTrefferZusammen(
  List<Map<String, dynamic>> ueberForm,
  List<Map<String, dynamic>> ueberText,
) {
  final gesehen = <String>{};
  return [
    for (final k in [...ueberForm, ...ueberText])
      if (gesehen.add(k['id'] as String? ?? '')) k,
  ];
}

/// Die VOLLE Karte eines Worts — erst beim Öffnen geladen. `null`, wenn es
/// die id im Archiv nicht gibt. Der Pfad folgt aus Wortart + id; dass jede
/// Datei genau dort liegt, prüft der Index-Bau (sonst bleibt der Bau rot).
final vokabKarteProvider =
    FutureProvider.family<Map<String, dynamic>?, String>((ref, id) async {
  final eintrag = (await ref.watch(vokabIndexByIdProvider.future))[id];
  if (eintrag == null) return null;
  // Übersichtskarte «الف» (Vier Fälle): keine Datei — der Index-Eintrag IST
  // die Karte (vokab_index.dart → vokabUebersichtEintrag).
  if (vokabIstUebersicht(eintrag)) return eintrag;
  // V.5: nicht mehr aus dem Asset-Paket, sondern neben der App
  // (vokab_karten_lader.dart).
  final text = await vokabKarteTextLaden(eintrag['wortart'] as String, id);
  return {
    ...jsonDecode(text) as Map<String, dynamic>,
    // Herkunft des Nomens (Symbol): braucht alle Verben, steht darum nur im
    // Index (vokab_index.dart → vokabWortbildungSetzen).
    'wortbildung': ?eintrag['wortbildung'],
  };
});

/// Suche über wort + Übersetzungen (DE / FA / EN). Funktioniert für volle
/// Karten und Index-Einträge gleich (gleiche Schlüssel).
bool vokabKartePasst(Map<String, dynamic> karte, String query) {
  final q = query.toLowerCase();
  if ((karte['wort'] as String? ?? '').toLowerCase().contains(q)) return true;
  final u = (karte['uebersetzung'] as Map?)?.cast<String, dynamic>() ?? const {};
  for (final lang in ['fa', 'en']) {
    final list = (u[lang] as List?)?.cast<String>() ?? const [];
    if (list.any((t) => t.toLowerCase().contains(q))) return true;
  }
  return false;
}
