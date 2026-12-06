// FILE: lib/core/database/entfernte_ids_liste.dart
// PURPOSE: Reines Dart (auch für tool/vokab_ids_pruefen.dart): die Liste der
//          offiziell entfernten Karten-ids lesen. Siehe entfernte_karten.dart.
import 'dart:convert';

/// Asset-Pfad der Liste (pubspec: assets/leitner/).
const entfernteIdsAsset = 'assets/leitner/entfernte_ids.json';

/// Text der Liste → ids. Wirft [FormatException] bei kaputter Datei —
/// test/entfernte_karten_test.dart prüft die echte Datei.
Set<String> entfernteIdsLesen(String roh) {
  final json = jsonDecode(roh);
  if (json is! Map || json['entfernt'] is! List) {
    throw const FormatException('entfernte_ids.json: «entfernt» fehlt');
  }
  final ids = <String>{};
  for (final e in json['entfernt'] as List) {
    final id = e is Map ? e['id'] : null;
    if (id is! String || id.isEmpty || e['grund'] is! String ||
        e['datum'] is! String) {
      throw FormatException('entfernte_ids.json: Eintrag unvollständig: $e');
    }
    if (!ids.add(id)) {
      throw FormatException('entfernte_ids.json: id doppelt: $id');
    }
  }
  return ids;
}

