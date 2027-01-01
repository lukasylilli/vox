// FILE: lib/features/home/data/such_filter.dart
// PHASE: Suchleiste der Startseite (Lukas 2027-01-01)
// PURPOSE: Filter der globalen Suche: Bereich (Wörter · Grammatik · jedes
//          Deck) und Niveau. In einem Bereich ODER, zwischen beiden UND —
//          dieselbe Regel wie in Grammatik und Prüfungen::Übungen.
//          Rein (ohne Flutter), test/start_suche_test.dart prüft es direkt.
import 'such_index.dart';

enum SuchFilterArt { bereich, niveau }

/// Wert der Gruppe «Wörter» in [SuchFilterArt.bereich]; die übrigen Werte
/// sind die Namen von [SuchBereich].
const suchWoerter = 'woerter';

class SuchFilter {
  const SuchFilter([this._werte = const {}]);

  final Map<SuchFilterArt, Set<String>> _werte;

  static const leer = SuchFilter();

  Set<String> werte(SuchFilterArt a) => _werte[a] ?? const {};

  int get anzahlAktiv => _werte.values.fold(0, (n, w) => n + w.length);
  bool get istLeer => anzahlAktiv == 0;

  SuchFilter umschalten(SuchFilterArt a, String wert) {
    final s = {...werte(a)};
    if (!s.remove(wert)) s.add(wert);
    return SuchFilter({..._werte, a: s});
  }

  bool bereichPasst(String bereich) =>
      werte(SuchFilterArt.bereich).isEmpty ||
      werte(SuchFilterArt.bereich).contains(bereich);

  /// Ein Eintrag ohne Niveau passt nur, solange kein Niveau gewählt ist.
  bool niveauPasst(String niveau) =>
      werte(SuchFilterArt.niveau).isEmpty ||
      werte(SuchFilterArt.niveau).contains(niveau.toLowerCase());
}

/// Die Gruppen der Suche mit [f]; leere Gruppen fallen weg, die Reihenfolge
/// bleibt.
Map<SuchBereich, List<SuchEintrag>> suchGruppenFiltern(
    Map<SuchBereich, List<SuchEintrag>> gruppen, SuchFilter f) {
  final neu = <SuchBereich, List<SuchEintrag>>{};
  for (final MapEntry(key: b, value: liste) in gruppen.entries) {
    if (!f.bereichPasst(b.name)) continue;
    final passend = [
      for (final e in liste)
        if (f.niveauPasst(e.niveau)) e,
    ];
    if (passend.isNotEmpty) neu[b] = passend;
  }
  return neu;
}

/// Zahl je Knopf: Treffer mit genau diesem Wert und dem Filter der anderen
/// Art. [woerterJeNiveau] = Treffer unter den Wörtern je Niveau (klein),
/// [woerterGesamt] = alle Treffer unter den Wörtern.
Map<String, int> suchAnzahlen(
  Map<SuchBereich, List<SuchEintrag>> gruppen,
  SuchFilter f,
  SuchFilterArt art, {
  required Map<String, int> woerterJeNiveau,
  required int woerterGesamt,
}) {
  final z = <String, int>{};
  void dazu(String wert, int n) => z[wert] = (z[wert] ?? 0) + n;
  switch (art) {
    case SuchFilterArt.bereich:
      final niveaus = f.werte(SuchFilterArt.niveau);
      dazu(
          suchWoerter,
          niveaus.isEmpty
              ? woerterGesamt
              : niveaus.fold(0, (n, w) => n + (woerterJeNiveau[w] ?? 0)));
      for (final MapEntry(key: b, value: liste) in gruppen.entries) {
        dazu(b.name, liste.where((e) => f.niveauPasst(e.niveau)).length);
      }
    case SuchFilterArt.niveau:
      if (f.bereichPasst(suchWoerter)) woerterJeNiveau.forEach(dazu);
      for (final MapEntry(key: b, value: liste) in gruppen.entries) {
        if (!f.bereichPasst(b.name)) continue;
        for (final e in liste) {
          if (e.niveau.isNotEmpty) dazu(e.niveau.toLowerCase(), 1);
        }
      }
  }
  return z;
}
