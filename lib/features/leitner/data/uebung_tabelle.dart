// FILE: lib/features/leitner/data/uebung_tabelle.dart
// PURPOSE: Welche Karte hat welche Übungen? — beim BAUEN der App berechnet
//          (tool/vokab_index.dart, wie der Wortindex) und hier nur gelesen.
//          Vorher prüfte die App bei jedem Start ~90 Übungsarten für jede
//          Karte neu ([uebungPasst] baut dafür Ablenker) und stand beim
//          Öffnen des Leitners ~25 s still (Messung 2026-12-22, Freigabe
//          Lukas «الف»). Die Regel selbst bleibt EINE Stelle: [uebungPasst].
//          Datei: assets/vocab_uebungen/arten.json — nie von Hand, nie im
//          Repository (.gitignore), darum nie veraltet.
//          Dieselbe Datei nennt auch die Themen, die in der Aufgabe selbst
//          stehen (Feld `themen`, z. B. die gefragte Zeit — Stufe 3,
//          2026-12-27; Regel: uebung_themen.dart).
//          Rein (ohne Flutter) — test/uebung_tabelle_test.dart.
import 'dart:convert';

import '../../pruefungen/data/uebung_themen.dart';
import 'uebung_fragen.dart';

const String uebungTabelleOrdner = 'assets/vocab_uebungen';
const String uebungTabelleDatei = '$uebungTabelleOrdner/arten.json';
const int uebungTabelleVersion = 1;

/// Karten-id ⇒ ihre Übungsarten in der Reihenfolge von [uebungenNeu]; Karten
/// ohne Übung stehen nicht darin.
typedef UebungTabelle = Map<String, List<String>>;

/// Karten-id ⇒ Übungsart ⇒ Themen, die in der Aufgabe stehen.
typedef UebungFrageThemen = Map<String, Map<String, List<String>>>;

/// Übungsarten EINER Karte nach der Regel [uebungPasst].
List<String> uebungArtenVon(
        Map<String, dynamic> e, Map<String, Map<String, dynamic>> byId) =>
    [
      for (final u in uebungenNeu)
        if (uebungPasst(u, e, byId)) u,
    ];

/// Die ganze Tabelle aus dem Wortindex.
UebungTabelle uebungTabelleBerechnen(Map<String, Map<String, dynamic>> byId) {
  final aus = <String, List<String>>{};
  for (final e in byId.entries) {
    final arten = uebungArtenVon(e.value, byId);
    if (arten.isNotEmpty) aus[e.key] = arten;
  }
  return aus;
}

/// Themen aus den Aufgaben ([uebungThemenAusFrage]) aller Karten.
UebungFrageThemen uebungFrageThemenBerechnen(
    UebungTabelle t, Map<String, Map<String, dynamic>> byId) {
  final aus = <String, Map<String, List<String>>>{};
  for (final MapEntry(key: id, value: arten) in t.entries) {
    for (final u in arten) {
      if (!uebungenThemaAusFrage.containsKey(u)) continue;
      final q = uebungKarte(u, byId[id]!, byId);
      if (q == null) continue;
      final themen = uebungThemenAusFrage(u, q);
      if (themen.isNotEmpty) (aus[id] ??= {})[u] = themen.toList();
    }
  }
  return aus;
}

/// Kompakt: die Namen der Arten einmal, je Karte nur ihre Nummern.
String uebungTabelleSchreiben(UebungTabelle t,
    [UebungFrageThemen themen = const {}]) {
  final nr = {for (final (i, u) in uebungenNeu.indexed) u: i};
  return jsonEncode({
    'version': uebungTabelleVersion,
    'arten': uebungenNeu,
    'karten': {
      for (final e in t.entries) e.key: [for (final u in e.value) nr[u]],
    },
    'themen': {
      for (final e in themen.entries)
        e.key: {for (final x in e.value.entries) '${nr[x.key]}': x.value},
    },
  });
}

/// Wirft [FormatException] bei einer fremden Fassung.
UebungTabelle uebungTabelleLesen(String text) {
  final roh = jsonDecode(text);
  if (roh is! Map || roh['version'] != uebungTabelleVersion) {
    throw const FormatException('Übungstabelle in unbekannter Fassung');
  }
  final arten = (roh['arten'] as List).cast<String>();
  return {
    for (final e in (roh['karten'] as Map).entries)
      e.key as String: [for (final i in e.value as List) arten[i as int]],
  };
}

/// Die Themen aus den Aufgaben, von derselben Datei.
UebungFrageThemen uebungFrageThemenLesen(String text) {
  final roh = jsonDecode(text);
  if (roh is! Map || roh['version'] != uebungTabelleVersion) {
    throw const FormatException('Übungstabelle in unbekannter Fassung');
  }
  final arten = (roh['arten'] as List).cast<String>();
  return {
    for (final e in ((roh['themen'] as Map?) ?? const {}).entries)
      e.key as String: {
        for (final x in (e.value as Map).entries)
          arten[int.parse(x.key as String)]: (x.value as List).cast<String>(),
      },
  };
}
