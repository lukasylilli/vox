// FILE: lib/features/leitner/data/uebungen_umzug.dart
// PURPOSE: Einmaliges Umräumen der Deck-Zeilen eines Nutzers auf die neue
//          Ordnung «Übungen › Niveau › Deck › Lektion» (Lukas 2026-12-22).
//          Vorher: «Übungen › A1 › Lektion 3» (alle Decks gemischt) und
//          «Übungen › Grammatik › B1 › Nebensätze», «Übungen › 1010
//          Redemittel › B1 › Lektion 1». Der Fortschritt hängt an Karte und
//          Übung und ist hier NICHT betroffen; umgezogen werden nur die
//          EINSTELLUNGEN (Wiederholung/Notizbuch, Limits), damit begonnene
//          Übungen weiter drankommen. Seit 2026-12-27 genauso «Übungen › A2
//          › Wörter › Lektion 3» ⇒ Wörter › <Gruppe> › Lektion n. Rein (ohne Flutter, ohne Datenbank).
import '../../pruefungen/data/feste_uebungen.dart' show festeGruppeGrammatik, festeGruppen;
import 'standard_decks.dart';

final _alteLektion = RegExp(r'^std:uebungen:([abc][12]):([lt])(\d+)$');
final _alteWortLektion =
    RegExp('^std:uebungen:([abc][12]):$uebungenOhneDeck:([lt])(\\d+)\$');

/// Gehört die id zu einer alten Ordnung (bis 2026-12-22 bzw. «Wörter ›
/// Lektion n» bis 2026-12-27)?
bool istAltesUebungenDeck(String id) {
  if (_alteLektion.hasMatch(id) || _alteWortLektion.hasMatch(id)) return true;
  if (!istUebungenDeck(id)) return false;
  final teile = id.split(':');
  return teile.length > 2 && festeGruppen.containsKey(teile[2]);
}

/// Neue Decks für das alte Deck [id] (leer: nichts zu übertragen).
/// [geuebt] = Karten, die der Nutzer schon geübt hat: eine alte gemischte
/// Lektion wird zu den neuen Lektionen, in denen ihre schon geübten Karten
/// liegen; noch nichts geübt ⇒ die Lektion ihrer ersten Karte.
List<String> neueUebungenDecks(
    String id, StandardDecks std, Set<String> geuebt) {
  final da = {for (final d in std.decks) d.id};
  final wort = _alteWortLektion.firstMatch(id);
  final m = wort ?? _alteLektion.firstMatch(id);
  if (m != null) {
    final n = m.group(1)!;
    final praefix = '$standardDeckPraefix$standardUebungenSchluessel:$n:';
    var alle = std.uebungenJeNiveau[n] ?? const <String>[];
    if (wort != null) {
      final ohneDeck = {
        for (final MapEntry(:key, :value) in std.woerter.entries)
          if (key.startsWith('$praefix${uebungenOhneDeck}_')) ...value,
      };
      alle = [for (final w in alle) if (ohneDeck.contains(w)) w];
    }
    final groesse =
        m.group(2) == 'l' ? lektionGroesse : lektionGroesse * lektionenJeTeil;
    final karten =
        alle.skip((int.parse(m.group(3)!) - 1) * groesse).take(groesse).toList();
    if (karten.isEmpty) return const [];
    final begonnen = [for (final w in karten) if (geuebt.contains(w)) w];
    final gesucht = begonnen.isEmpty ? [karten.first] : begonnen;
    final ziel = <String>{};
    for (final w in gesucht) {
      for (final MapEntry(:key, :value) in std.woerter.entries) {
        if (key.startsWith(praefix) && value.contains(w)) {
          ziel.add(key);
          break;
        }
      }
    }
    return ziel.toList();
  }
  // std:uebungen:<gruppe>[:<niveau>[:<unter>]]
  final t = id.split(':');
  const wurzel = '$standardDeckPraefix$standardUebungenSchluessel';
  final gruppe = t[2];
  final kandidaten = switch (t.length) {
    3 => [
        for (final n in const ['a1', 'a2', 'b1', 'b2', 'c1', 'c2'])
          '$wurzel:$n:$gruppe',
      ],
    4 => ['$wurzel:${t[3]}:$gruppe'],
    _ => [
        '$wurzel:${t[3]}:$gruppe:'
            '${t[4].replaceFirst(RegExp(r'^l(?=\d+$)'), 'q')}',
      ],
  };
  return [for (final k in kandidaten) if (da.contains(k)) k];
}

final _lektionVorn = RegExp(r'^Lektion \d+ · ');

/// Name eines Übungs-Ordners, dessen Zeile der Nutzer schon in der Datenbank
/// hat ([gespeichert]): ein selbst vergebener Name bleibt; ein früherer Name
/// der App weicht dem heutigen ([heute]) — «Grammatik B1» ⇒ «Grammatik»,
/// «Nebensätze» ⇒ «Lektion 5 · Nebensätze» (die Nummer kann sich mit jeder
/// neuen Lektion ändern), «Weitere Wörter A1» ⇒ «Wörter».
String uebungenOrdnerName(String id, String gespeichert, String heute) {
  if (gespeichert == heute) return heute;
  final t = id.split(':');
  final deck = t.length > 3 ? t[3] : '';
  final niveau = t.length > 2 ? t[2].toUpperCase() : '';
  final ohneNiveau = gespeichert.endsWith(' $niveau')
      ? gespeichert.substring(0, gespeichert.length - niveau.length - 1)
      : gespeichert;
  final frueher = switch (deck) {
    _ when t.length == 5 && deck == festeGruppeGrammatik =>
      gespeichert.replaceFirst(_lektionVorn, '') ==
          heute.replaceFirst(_lektionVorn, ''),
    _ when t.length != 4 => false,
    festeGruppeGrammatik => ohneNiveau == 'Grammatik',
    uebungenOhneDeck => ohneNiveau == 'Weitere Wörter',
    _ => ohneNiveau == festeGruppen[deck],
  };
  return frueher ? heute : gespeichert;
}
