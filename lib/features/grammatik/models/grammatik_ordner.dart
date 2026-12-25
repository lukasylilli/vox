// FILE: lib/features/grammatik/models/grammatik_ordner.dart
// PURPOSE: Die Ordner des Bereichs Grammatik (Lukas 2026-12-25): eine
//          Lektion erreicht man NUR über Ordner — nie über «nächster Teil».
//          Der Nutzer wählt auf der Filterseite, wie die Ordner ineinander
//          liegen ([GrammatikAnsicht]); der Baum entsteht immer aus dem
//          Katalog, es gibt keine zweite Liste.
import 'grammar_catalog.dart';

/// Wie der Bereich Grammatik geordnet ist. Der Name steht in den
/// Einstellungen des Nutzers (`grammatik_sort_mode`) — nie umbenennen, neue
/// Werte nur anhängen.
enum GrammatikAnsicht {
  niveau([OrdnerEbene.niveau, OrdnerEbene.thema, OrdnerEbene.ordner]),
  thema([OrdnerEbene.thema, OrdnerEbene.ordner, OrdnerEbene.niveau]),
  lektionen([OrdnerEbene.niveau]),
  satzglieder([OrdnerEbene.satzglied, OrdnerEbene.niveau]),

  /// Glossar: eine Liste nach Buchstaben, keine Ordner.
  alphabetisch([]);

  const GrammatikAnsicht(this.ebenen);
  final List<OrdnerEbene> ebenen;

  static const standard = GrammatikAnsicht.thema;
}

enum OrdnerEbene { thema, ordner, niveau, satzglied }

String _wert(KatalogEintrag e, OrdnerEbene b) => switch (b) {
      OrdnerEbene.thema => e.thema,
      OrdnerEbene.ordner => e.ordner,
      OrdnerEbene.niveau => e.niveau,
      OrdnerEbene.satzglied => e.satzglied,
    };

/// Ein Ordner in der Liste seines Elternordners.
typedef OrdnerKnoten = ({
  OrdnerEbene ebene,
  String id,
  String de,
  String fa,
  String en,
  int anzahl,
});

/// Inhalt eines Ordners: Unterordner ODER Lektionen.
typedef OrdnerInhalt = ({
  List<OrdnerKnoten> kinder,
  List<KatalogEintrag> lektionen,
});

/// Namen eines Ordners; `null` ⇒ den gibt es nicht.
({String de, String fa, String en})? _name(
        GrammatikKatalog k, OrdnerEbene b, String id) =>
    switch (b) {
      OrdnerEbene.thema => switch (k.thema(id)) {
          final t? => (de: t.de, fa: t.fa, en: t.en),
          null => null,
        },
      OrdnerEbene.ordner => switch (
            k.ordner.where((o) => o.id == id).firstOrNull) {
          final o? => (de: o.de, fa: o.fa, en: o.en),
          null => null,
        },
      OrdnerEbene.niveau => katalogNiveaus.contains(id)
          ? (de: id.toUpperCase(), fa: '', en: '')
          : null,
      OrdnerEbene.satzglied => switch (k.satzglied(id)) {
          final s? => (de: s.de, fa: s.fa, en: s.en),
          null => null,
        },
    };

/// Deutsche Namen des Wegs bis [pfad] («Verben», «Reflexive Verben», «A2»).
List<String> ordnerNamen(
        GrammatikKatalog k, List<OrdnerEbene> ebenen, List<String> pfad) =>
    [
      for (final (i, id) in pfad.indexed)
        (i < ebenen.length ? _name(k, ebenen[i], id)?.de : null) ?? id,
    ];

/// Was im Ordner [pfad] liegt ([] = oberste Ebene). [deck] = nur Lektionen
/// dieses Auswendiglernen-Decks (Buch-id).
OrdnerInhalt ordnerInhalt(
    GrammatikKatalog k, List<OrdnerEbene> ebenen, List<String> pfad,
    {String? deck}) {
  if (pfad.length > ebenen.length) return (kinder: const [], lektionen: const []);
  final hier = [
    for (final e in k.eintraege)
      if ((deck == null || e.decks.contains(deck)) &&
          pfad.indexed.every((p) => _wert(e, ebenen[p.$1]) == p.$2))
        e,
  ];
  if (pfad.length == ebenen.length) return (kinder: const [], lektionen: hier);
  final b = ebenen[pfad.length];
  final zahl = <String, int>{};
  for (final e in hier) {
    zahl.update(_wert(e, b), (n) => n + 1, ifAbsent: () => 1);
  }
  final ids = switch (b) {
    OrdnerEbene.thema => [for (final t in k.themen) t.id],
    OrdnerEbene.ordner => [for (final o in k.ordner) o.id],
    OrdnerEbene.niveau => katalogNiveaus,
    OrdnerEbene.satzglied => [for (final s in k.satzglieder) s.id],
  };
  return (
    kinder: [
      for (final id in ids)
        if (zahl[id] case final n?)
          if (_name(k, b, id) case final name?)
            (ebene: b, id: id, de: name.de, fa: name.fa, en: name.en, anzahl: n),
    ],
    lektionen: const [],
  );
}
