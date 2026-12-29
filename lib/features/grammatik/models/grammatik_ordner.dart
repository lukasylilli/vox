// FILE: lib/features/grammatik/models/grammatik_ordner.dart
// PURPOSE: Die Ordner des Bereichs Grammatik (Lukas 2026-12-25): eine
//          Lektion erreicht man NUR über Ordner — nie über «nächster Teil».
//          Der Nutzer wählt auf der Filterseite, wie die Ordner ineinander
//          liegen ([GrammatikAnsicht]); der Baum entsteht immer aus dem
//          Katalog, es gibt keine zweite Liste.
import '../../auswendiglernen/data/auswendig_decks.dart';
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
  alphabetisch([]),

  /// Lehrgang (Lukas 2026-12-28, docs/zukunft/GRAMMATIK_GERUEST.md):
  /// A1 › Verben 1 › Imperativ › Lektion 1; daneben
  /// Auswendiglernen › Deck › Niveau. Leere Kapitel werden gezeigt.
  geruest([OrdnerEbene.niveau, OrdnerEbene.teil, OrdnerEbene.kapitel]);

  const GrammatikAnsicht(this.ebenen);
  final List<OrdnerEbene> ebenen;

  /// Ordnerebenen auf dem Weg [pfad] — nur der Lehrgang hat zwei Äste.
  List<OrdnerEbene> ebenenFuer(List<String> pfad) =>
      this == geruest && pfad.firstOrNull == auswendigOrdner
          ? const [OrdnerEbene.bereich, OrdnerEbene.deck, OrdnerEbene.niveau]
          : ebenen;

  /// Seit der Einordnung aller Lektionen (GRAMMATIK_GERUEST.md, Stufe 2).
  static const standard = GrammatikAnsicht.geruest;
}

/// Ordner der Deck-Lektionen im Lehrgang.
const auswendigOrdner = 'auswendiglernen';

enum OrdnerEbene {
  thema,
  ordner,
  niveau,
  satzglied,
  teil,
  kapitel,
  bereich,
  deck,
}

/// Ordner, in denen die Lektion auf der Ebene [b] liegt — nur bei Decks
/// können es keiner oder mehrere sein.
Iterable<String> _werte(KatalogEintrag e, OrdnerEbene b) => switch (b) {
      OrdnerEbene.thema => [e.thema],
      OrdnerEbene.ordner => [e.ordner],
      OrdnerEbene.niveau => [e.niveau],
      OrdnerEbene.satzglied => [e.satzglied],
      OrdnerEbene.teil => [e.teil],
      OrdnerEbene.kapitel => [e.kapitel],
      OrdnerEbene.bereich => [if (e.decks.isNotEmpty) auswendigOrdner],
      OrdnerEbene.deck => e.decks,
    };

/// Dasselbe für ein Kapitel des Lehrgangs.
Iterable<String> _kapitelWerte(KatalogKapitel k, OrdnerEbene b) =>
    switch (b) {
      OrdnerEbene.niveau => k.niveaus,
      OrdnerEbene.teil => [k.teil],
      OrdnerEbene.kapitel => [k.id],
      _ => const [],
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
      OrdnerEbene.teil => switch (
            k.teile.where((t) => t.id == id).firstOrNull) {
          final t? => (de: t.de, fa: t.fa, en: t.en),
          null => null,
        },
      OrdnerEbene.kapitel => switch (
            k.kapitel.where((c) => c.id == id).firstOrNull) {
          final c? => (de: c.de, fa: c.fa, en: c.en),
          null => null,
        },
      OrdnerEbene.bereich => id == auswendigOrdner
          ? (
              de: 'Auswendiglernen',
              fa: 'گرامر دک‌ها',
              en: 'Grammar of the decks',
            )
          : null,
      OrdnerEbene.deck => k.decks.any((d) => d.id == id)
          ? (de: deckNameVonThema(id), fa: '', en: '')
          : null,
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
          pfad.indexed.every((p) => _werte(e, ebenen[p.$1]).contains(p.$2)))
        e,
  ];
  if (pfad.length == ebenen.length) {
    // Im Kapitel zählt seine eigene Reihenfolge; sonst die des Katalogs.
    if (ebenen.last == OrdnerEbene.kapitel) {
      hier.sort((a, b) => a.nummerImKapitel.compareTo(b.nummerImKapitel));
    }
    return (kinder: const [], lektionen: hier);
  }
  final b = ebenen[pfad.length];
  final zahl = <String, int>{};
  // Lehrgang: jedes Kapitel hat seinen Ordner, auch ohne Lektion.
  if (deck == null && ebenen.contains(OrdnerEbene.kapitel)) {
    for (final c in k.kapitel) {
      if (pfad.indexed
          .every((p) => _kapitelWerte(c, ebenen[p.$1]).contains(p.$2))) {
        for (final w in _kapitelWerte(c, b)) {
          zahl[w] = 0;
        }
      }
    }
  }
  for (final e in hier) {
    // Reine Deck-Lektionen liegen nur unter Auswendiglernen.
    if (ebenen.contains(OrdnerEbene.kapitel) && e.kapitel.isEmpty) continue;
    for (final w in _werte(e, b)) {
      zahl.update(w, (n) => n + 1, ifAbsent: () => 1);
    }
  }
  final ids = switch (b) {
    OrdnerEbene.thema => [for (final t in k.themen) t.id],
    OrdnerEbene.ordner => [for (final o in k.ordner) o.id],
    OrdnerEbene.niveau => katalogNiveaus,
    OrdnerEbene.satzglied => [for (final s in k.satzglieder) s.id],
    OrdnerEbene.teil => [for (final t in k.teile) t.id],
    OrdnerEbene.kapitel => [for (final c in k.kapitel) c.id],
    OrdnerEbene.bereich => const [auswendigOrdner],
    OrdnerEbene.deck => [for (final d in k.decks) d.id],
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

/// Ordner [pfad] einer Ansicht. Der Lehrgang hat oben neben den Niveaus den
/// Ordner Auswendiglernen: eine Lektion kann in beiden stehen — dieselbe
/// Lektion, zwei Wege (GRAMMATIK_GERUEST.md, Entscheidung 4).
OrdnerInhalt ansichtInhalt(
    GrammatikKatalog k, GrammatikAnsicht a, List<String> pfad) {
  final inhalt = ordnerInhalt(k, a.ebenenFuer(pfad), pfad);
  if (a != GrammatikAnsicht.geruest || pfad.isNotEmpty) return inhalt;
  return (
    kinder: [
      ...inhalt.kinder,
      ...ordnerInhalt(k, a.ebenenFuer(const [auswendigOrdner]), const [])
          .kinder,
    ],
    lektionen: const [],
  );
}
