// FILE: lib/features/grammatik/models/grammatik_hashtags.dart
// PURPOSE: Hashtags einer Grammatik-Lektion (Lukas 2026-12-28,
//          docs/zukunft/GRAMMATIK_GERUEST.md, Entscheidung 7): Niveau, Teil
//          und Kapitel, Thema, Grammatik, Schlagwörter, Deck, Prüfung. Alles
//          aus dem Katalog — nie eine zweite Liste von Hand. Gezeigt auf der
//          Startseite der Lektion, gefunden von der Suche.
import '../../../core/utils/hashtag.dart';
import '../../auswendiglernen/data/auswendig_decks.dart';
import 'grammar_catalog.dart';

final _merker = Expando<Map<String, List<String>>>();

/// «#A2», «#Verben», «#ReflexiveVerben» … jede einmal, wichtigste zuerst.
List<String> grammatikHashtags(GrammatikKatalog k, KatalogEintrag e) =>
    (_merker[k] ??= {})[e.slug] ??= _bauen(k, e);

List<String> _bauen(GrammatikKatalog k, KatalogEintrag e) => {
      for (final name in [
        e.niveau.toUpperCase(),
        ...k.teile.where((t) => t.id == e.teil).map((t) => t.de),
        ...k.kapitel.where((c) => c.id == e.kapitel).map((c) => c.de),
        if (k.thema(e.thema) case final t?) t.de,
        if (k.ordnerVon(e) case final o?) o.de,
        ...k.schlagwoerter
            .where((s) => e.schlagwoerter.contains(s.id))
            .map((s) => s.de),
        ...e.decks.map(deckNameVonThema),
        ...e.pruefungen.map((p) => pruefungNamen[p] ?? p),
      ])
        hashtag(name),
    }.toList();

/// Passt die Suche [suche] (klein)? Wörter mit «#» sind Hashtags: jedes muss
/// am Anfang eines Hashtags stehen («#a2 #reflexiv»). Der übrige Text steht
/// in einem Titel oder, ohne Leerzeichen, in einem Hashtag, oder am Anfang
/// eines Worts in einem anderen Namen («Imperfekt», [KatalogBegriff]).
bool grammatikSuchePasst(GrammatikKatalog k, KatalogEintrag e, String suche) {
  if (suche.isEmpty) return true;
  return _passt(suche, grammatikHashtags(k, e), [e.de, e.fa, e.en],
      k.begriffeZu([e.kapitel]));
}

/// Dasselbe für eine häufige Frage.
bool frageSuchePasst(GrammatikKatalog k, KatalogFrage f, String suche) =>
    suche.isEmpty ||
    _passt(suche, frageHashtags(k, f), [f.de, f.fa, f.en],
        k.begriffeZu(f.kapitel));

/// «#HäufigeFragen», Niveau, Kapitel, Schlagwörter und Decks einer Frage.
List<String> frageHashtags(GrammatikKatalog k, KatalogFrage f) => {
      for (final name in [
        'Häufige Fragen',
        f.niveau.toUpperCase(),
        ...k.kapitel.where((c) => f.kapitel.contains(c.id)).map((c) => c.de),
        ...k.schlagwoerter
            .where((s) => f.schlagwoerter.contains(s.id))
            .map((s) => s.de),
        ...f.decks.map(deckNameVonThema),
      ])
        hashtag(name),
    }.toList();

bool _passt(String suche, List<String> hashtags, List<String> titel,
    Iterable<String> begriffe) {
  final tags = [for (final h in hashtags) h.toLowerCase()];
  final woerter = suche.split(RegExp(r'\s+'));
  for (final w in woerter) {
    if (w.startsWith('#') && !tags.any((t) => t.startsWith(w))) return false;
  }
  final text = woerter.where((w) => !w.startsWith('#')).join(' ');
  return text.isEmpty ||
      titel.any((t) => t.toLowerCase().contains(text)) ||
      tags.any((t) => t.contains(text.replaceAll(' ', ''))) ||
      // Ab drei Buchstaben, sonst passt fast jeder Name.
      (text.length >= 3 &&
          begriffe.any((b) => ' ${b.toLowerCase()}'.contains(' $text')));
}
