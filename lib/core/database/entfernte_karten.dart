// FILE: lib/core/database/entfernte_karten.dart
// PHASE: L.1a — offiziell entfernte Karten (Entscheidung Lukas 2026-12-06)
// PURPOSE: EINE Liste der Karten-ids, die bewusst aus dem Wortindex
//          verschwunden sind (assets/leitner/entfernte_ids.json, z. B. alte
//          Übersichtskarten, die in einer Mutterkarte aufgegangen sind).
//          · tool/vokab_ids_pruefen.dart lässt NUR diese ids fehlen;
//          · die App löscht sie beim Start und nach jedem Zusammenführen
//            (Datei-Import, Konto) aus Leitner-Fortschritt, Decks,
//            Mitgliedschaften und Notizen — keine leere Lernkarte, kein
//            Fehler, und ein altes Backup bringt sie nicht zurück.
//          Lukas: Fortschritt darf dafür verloren gehen; sauber statt Alias.
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:shared_preferences/shared_preferences.dart';

import 'app_database.dart';
import 'entfernte_ids_liste.dart';

export 'entfernte_ids_liste.dart';

/// Liste aus dem Asset; ohne lesbare Datei leer (nie den Start blockieren).
Future<Set<String>> entfernteIdsLaden() async {
  try {
    return entfernteIdsLesen(
        await rootBundle.loadString(entfernteIdsAsset, cache: false));
  } catch (_) {
    return const {};
  }
}

/// Schlüssel der Notizen (wie kVokabNotizenKey in user_state_repository.dart
/// — hier wiederholt, damit `database/` nicht `backup/` importiert).
const _notizenKey = 'vokab_user_notizen_v1';

/// Löscht alles, was auf eine entfernte id zeigt. Liefert die Zahl der
/// gelöschten Zeilen/Notizen (0 = nichts zu tun).
Future<int> entfernteKartenBereinigen(
  AppDatabase db,
  Set<String> ids, {
  SharedPreferences? prefs,
}) async {
  if (ids.isEmpty) return 0;
  var n = 0;
  await db.transaction(() async {
    n += await (db.delete(db.leitnerFortschritt)
          ..where((t) => t.wortId.isIn(ids)))
        .go();
    n += await (db.delete(db.deckWoerter)..where((t) => t.wortId.isIn(ids)))
        .go();
    n += await (db.delete(db.mitgliedschaften)
          ..where((t) => t.wort.isIn(ids) | t.schluessel.isIn(ids)))
        .go();
  });
  final p = prefs;
  if (p != null) {
    final roh = p.getString(_notizenKey);
    if (roh != null) {
      try {
        final notizen = (jsonDecode(roh) as Map).cast<String, dynamic>();
        final vorher = notizen.length;
        notizen.removeWhere((k, _) => ids.contains(k));
        if (notizen.length != vorher) {
          n += vorher - notizen.length;
          await p.setString(_notizenKey, jsonEncode(notizen));
        }
      } on FormatException {
        // Unlesbare Notizen fasst diese Bereinigung nicht an.
      }
    }
  }
  return n;
}
