// FILE: lib/features/grammatik/models/grammatik_filter.dart
// PHASE: Struktur Grammatik/Übungen, Stufe 1 (Lukas 2026-12-25,
//        docs/zukunft/STRUKTUR_GRAMMATIK_UEBUNGEN.md)
// PURPOSE: Filter und Suche des Bereichs Grammatik: Niveau · Thema · Lektion
//          · Deck · Prüfung. In einem Bereich ODER, zwischen Bereichen UND —
//          dieselbe Regel wie Prüfungen::Übungen.
import 'grammar_catalog.dart';

enum GrammatikBereich { niveau, thema, lektion, deck, pruefung }

/// Werte einer Lektion in einem Bereich.
Iterable<String> grammatikWerte(KatalogEintrag e, GrammatikBereich b) =>
    switch (b) {
      GrammatikBereich.niveau => [e.niveau],
      GrammatikBereich.thema => e.schlagwoerter,
      GrammatikBereich.lektion => ['${e.nummer}'],
      GrammatikBereich.deck => e.decks,
      GrammatikBereich.pruefung => e.pruefungen,
    };

class GrammatikFilter {
  const GrammatikFilter([this._werte = const {}]);

  final Map<GrammatikBereich, Set<String>> _werte;

  static const leer = GrammatikFilter();

  Set<String> werte(GrammatikBereich b) => _werte[b] ?? const {};

  int get anzahlAktiv => _werte.values.fold(0, (n, w) => n + w.length);
  bool get istLeer => anzahlAktiv == 0;

  GrammatikFilter umschalten(GrammatikBereich b, String wert) {
    final s = {...werte(b)};
    if (!s.remove(wert)) s.add(wert);
    return GrammatikFilter({..._werte, b: s});
  }

  /// Passt [e]? [ohne] = diesen Bereich nicht prüfen (Zahl auf dem Knopf).
  bool passt(KatalogEintrag e, {GrammatikBereich? ohne}) =>
      GrammatikBereich.values.every((b) =>
          b == ohne ||
          werte(b).isEmpty ||
          grammatikWerte(e, b).any(werte(b).contains));
}

/// [suche] (klein) im deutschen, persischen oder englischen Titel.
bool _suchePasst(KatalogEintrag e, String suche) =>
    suche.isEmpty ||
    [e.de, e.fa, e.en].any((t) => t.toLowerCase().contains(suche));

const _niveaus = ['a1', 'a2', 'b1', 'b2', 'c1', 'c2'];

/// Treffer, geordnet nach Niveau und Lektion.
List<KatalogEintrag> grammatikFiltern(GrammatikKatalog k, GrammatikFilter f,
        {String suche = ''}) =>
    [
      for (final n in _niveaus)
        for (final e in k.byNiveau(n))
          if (f.passt(e) && _suchePasst(e, suche)) e,
    ];

/// Zahl je Knopf eines Bereichs, mit den übrigen Filtern und der Suche.
Map<String, int> grammatikAnzahlen(
    GrammatikKatalog k, GrammatikFilter f, GrammatikBereich b,
    {String suche = ''}) {
  final z = <String, int>{};
  for (final e in k.eintraege) {
    if (!f.passt(e, ohne: b) || !_suchePasst(e, suche)) continue;
    for (final w in grammatikWerte(e, b)) {
      z[w] = (z[w] ?? 0) + 1;
    }
  }
  return z;
}
