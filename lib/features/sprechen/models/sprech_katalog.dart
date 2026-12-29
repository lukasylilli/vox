// FILE: lib/features/sprechen/models/sprech_katalog.dart
// PURPOSE: Daten des Bereichs Sprechen (Lukas 2026-12-29,
//          docs/zukunft/SPRECHEN.md): Liste der Texte, ihre Ordner und
//          Hashtags. Die Ordner stehen NUR im Feld `ordner` von
//          assets/data/sprechen_katalog.json (z. B. ["niveau","teil"]) —
//          umsortieren heißt: diese Zeile ändern, kein Code. Namen der Teile,
//          Kapitel und Themen kommen aus dem Grammatik-Katalog, nie aus einer
//          zweiten Liste. Reines Dart.
import '../../../core/utils/hashtag.dart';
import '../../grammatik/models/grammar_catalog.dart';

/// Wonach Ordner gebildet werden können. Die Namen stehen im JSON.
enum SprechEbene { niveau, teil, kapitel, situation, form }

class SprechEintrag {
  const SprechEintrag({
    required this.slug,
    required this.de,
    required this.fa,
    required this.en,
    required this.niveaus,
    required this.teil,
    required this.kapitel,
    required this.schlagwoerter,
    required this.situationen,
    required this.formen,
    required this.tags,
  });

  factory SprechEintrag.fromJson(Map<String, dynamic> j) {
    List<String> liste(String feld) =>
        ((j[feld] as List?) ?? const []).cast<String>();
    return SprechEintrag(
      slug: j['slug'] as String,
      de: j['de'] as String,
      fa: j['fa'] as String,
      en: j['en'] as String,
      niveaus: liste('niveaus'),
      teil: j['teil'] as String,
      kapitel: liste('kapitel'),
      schlagwoerter: liste('schlagwoerter'),
      situationen: liste('situationen'),
      formen: liste('formen'),
      tags: liste('tags'),
    );
  }

  final String slug, de, fa, en;

  /// Das erste ist das Niveau des Textes; er liegt in den Ordnern aller.
  final List<String> niveaus;

  /// Teil und Kapitel des Grammatik-Lehrgangs, die der Text übt.
  final String teil;
  final List<String> kapitel;

  /// ids aus `schlagwoerter` des Grammatik-Katalogs.
  final List<String> schlagwoerter;

  /// Deutsche Wörter, frei: Situation («Reise»), Form («Dialog»), sonstige.
  final List<String> situationen, formen, tags;

  List<String> werte(SprechEbene e) => switch (e) {
        SprechEbene.niveau => niveaus,
        SprechEbene.teil => [teil],
        SprechEbene.kapitel => kapitel,
        SprechEbene.situation => situationen,
        SprechEbene.form => formen,
      };
}

typedef SprechOrdner = ({
  SprechEbene ebene,
  String id,
  String de,
  String fa,
  String en,
  int anzahl,
});

class SprechKatalog {
  const SprechKatalog({
    required this.ordner,
    required this.texte,
    required this.grammatik,
  });

  factory SprechKatalog.fromJson(
          Map<String, dynamic> j, GrammatikKatalog grammatik) =>
      SprechKatalog(
        ordner: [
          for (final o in j['ordner'] as List)
            SprechEbene.values.byName(o as String),
        ],
        texte: [
          for (final t in j['texte'] as List)
            SprechEintrag.fromJson(t as Map<String, dynamic>),
        ],
        grammatik: grammatik,
      );

  /// Ordnerebenen von außen nach innen.
  final List<SprechEbene> ordner;
  final List<SprechEintrag> texte;
  final GrammatikKatalog grammatik;

  ({String de, String fa, String en}) name(SprechEbene e, String id) {
    switch (e) {
      case SprechEbene.niveau:
        return (de: id.toUpperCase(), fa: '', en: '');
      case SprechEbene.teil:
        final t = grammatik.teile.where((t) => t.id == id).firstOrNull;
        if (t != null) return (de: t.de, fa: t.fa, en: t.en);
      case SprechEbene.kapitel:
        final k = grammatik.kapitel.where((k) => k.id == id).firstOrNull;
        if (k != null) return (de: k.de, fa: k.fa, en: k.en);
      case SprechEbene.situation:
      case SprechEbene.form:
    }
    return (de: id, fa: '', en: '');
  }

  /// Texte im Ordner [pfad].
  List<SprechEintrag> texteIn(List<String> pfad) => pfad.length > ordner.length
      ? const []
      : [
          for (final t in texte)
            if (pfad.indexed.every((p) => t.werte(ordner[p.$1]).contains(p.$2)))
              t,
        ];

  /// Unterordner von [pfad]; leer, wenn dort die Texte selbst liegen.
  List<SprechOrdner> unterordner(List<String> pfad) {
    if (pfad.length >= ordner.length) return const [];
    final ebene = ordner[pfad.length];
    final zahl = <String, int>{};
    for (final t in texteIn(pfad)) {
      for (final w in t.werte(ebene)) {
        zahl.update(w, (n) => n + 1, ifAbsent: () => 1);
      }
    }
    final ids = switch (ebene) {
      SprechEbene.niveau => katalogNiveaus,
      SprechEbene.teil => [for (final t in grammatik.teile) t.id],
      SprechEbene.kapitel => [for (final k in grammatik.kapitel) k.id],
      SprechEbene.situation || SprechEbene.form => zahl.keys.toList()..sort(),
    };
    return [
      for (final id in ids)
        if (zahl[id] case final n?)
          (
            ebene: ebene,
            id: id,
            de: name(ebene, id).de,
            fa: name(ebene, id).fa,
            en: name(ebene, id).en,
            anzahl: n,
          ),
    ];
  }

  List<String> pfadNamen(List<String> pfad) => [
        for (final (i, id) in pfad.indexed)
          i < ordner.length ? name(ordner[i], id).de : id,
      ];

  /// Alles, wonach man einen Text ordnen oder suchen kann.
  List<String> hashtags(SprechEintrag t) => {
        for (final n in t.niveaus) hashtag(n.toUpperCase()),
        '#Sprechen',
        '#Mündlich',
        for (final f in t.formen) hashtag(f),
        for (final s in t.situationen) hashtag(s),
        hashtag(name(SprechEbene.teil, t.teil).de),
        for (final k in t.kapitel) hashtag(name(SprechEbene.kapitel, k).de),
        for (final s in grammatik.schlagwoerter)
          if (t.schlagwoerter.contains(s.id)) hashtag(s.de),
        for (final x in t.tags) hashtag(x),
      }.toList();

  /// Wie in der Grammatik: jedes «#wort» muss am Anfang eines Hashtags
  /// stehen; der übrige Text in einem Titel oder in einem Hashtag.
  List<SprechEintrag> suchen(String suche) {
    final woerter = suche.toLowerCase().trim().split(RegExp(r'\s+'));
    final text = woerter.where((w) => !w.startsWith('#')).join(' ');
    return [
      for (final t in texte)
        if ([for (final h in hashtags(t)) h.toLowerCase()] case final tags
            when woerter.every((w) =>
                    !w.startsWith('#') || tags.any((h) => h.startsWith(w))) &&
                (text.isEmpty ||
                    [t.de, t.fa, t.en]
                        .any((x) => x.toLowerCase().contains(text)) ||
                    tags.any((h) => h.contains(text.replaceAll(' ', '')))))
          t,
    ];
  }
}
