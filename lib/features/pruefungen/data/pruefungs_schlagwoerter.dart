// FILE: lib/features/pruefungen/data/pruefungs_schlagwoerter.dart
// PURPOSE: Die Schlagwörter («Hashtags») EINER Prüfung (Lukas 2026-12-27):
//          Niveau, Bereich, Thema, Art, Auswahl der Fragen … — damit
//          Prüfungen später gefunden, gefiltert und in Ordner gelegt werden
//          können, ohne die Prüfungen selbst anzufassen. Heute tragen sie die
//          sechs Niveau-Tests; jede neue Prüfung bekommt sie ebenso.
//          Reines Dart. Werte sind feste ids; Themen = ids aus
//          `schlagwoerter` in grammatik_katalog.json (dieselbe Liste wie bei
//          Grammatik und Übungen).

/// Wonach eine Prüfung eingeordnet wird — in Anzeige-Reihenfolge.
enum PruefungsMerkmal { niveau, bereich, art, umfang, auswahl, anbieter, thema }

/// Feste Werte: id → angezeigter Name. Niveau und Thema stehen nicht hier
/// (Niveau: `a1`…`c2`, Thema: Katalog).
const pruefungsMerkmalNamen = <PruefungsMerkmal, Map<String, String>>{
  PruefungsMerkmal.bereich: {'grammatik': 'Grammatik'},
  PruefungsMerkmal.art: {'niveautest': 'Niveautest'},
  PruefungsMerkmal.umfang: {'gemischt': 'gemischte Themen'},
  PruefungsMerkmal.auswahl: {'zufall': 'Zufallsfragen'},
  PruefungsMerkmal.anbieter: {'vox': 'VOX'},
};

class PruefungsSchlagwoerter {
  const PruefungsSchlagwoerter(this.werte);

  final Map<PruefungsMerkmal, Set<String>> werte;

  Set<String> von(PruefungsMerkmal m) => werte[m] ?? const {};

  /// Passt die Prüfung zu einem Filter? Wie überall in der App: innerhalb
  /// eines Merkmals genügt ein Wert, zwischen den Merkmalen müssen alle
  /// passen; ein leeres Merkmal schränkt nicht ein.
  bool passt(Map<PruefungsMerkmal, Set<String>> filter) =>
      filter.entries.every((f) =>
          f.value.isEmpty || f.value.intersection(von(f.key)).isNotEmpty);

  /// «#A1», «#Grammatik» …; [themen]: id → Name aus dem Katalog — ohne sie
  /// bleiben die Themen weg (kurze Anzeige).
  List<String> hashtags({Map<String, String> themen = const {}}) => [
        for (final m in PruefungsMerkmal.values)
          for (final w in von(m))
            if (switch (m) {
              PruefungsMerkmal.niveau => w.toUpperCase(),
              PruefungsMerkmal.thema => themen[w],
              _ => pruefungsMerkmalNamen[m]?[w],
            }
                case final name?)
              _hashtag(name),
      ];
}

/// Ein Wort ohne Leer- und Sonderzeichen: «Infinitiv mit zu» ⇒
/// «#InfinitivMitZu».
String _hashtag(String name) => '#${[
      for (final w in name.split(RegExp(r'[^A-Za-z0-9ÄÖÜäöüß]+')))
        if (w.isNotEmpty) w[0].toUpperCase() + w.substring(1),
    ].join()}';
