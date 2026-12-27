// FILE: lib/features/leitner/controllers/leitner_controller.dart
// PHASE: X.2 (2026-11-17) — Leitner wie Anki (docs/zukunft/PHASE_X.md)
// DEPS: leitner_dao.dart, core/leitner/leitner_regeln.dart, databaseProvider
// PURPOSE: Riverpod-Provider des Leitner-Bereichs.
//
// Seit X.2 gibt es EINEN Stapel (vorher zwei Tabellen, die hier beim Lesen
// zusammengelegt wurden): «im Leitner» ist jedes Wort, das in einem Deck mit
// Wiederholung liegt; sein Fach kommt aus dem Fortschritt «Wort × Übung».
// Bis X.5 (Übungsarten) fragt die Wiederholung die Übung «Bedeutung» ab —
// der Fortschritt von vor X.2 ist genau der dieser Übung.
//
// [leitnerEintraegeProvider] ist die einzige Liste, aus der Zähler, Fächer,
// Statistik und Wiederholung lesen.
import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/dao/leitner_dao.dart';
import '../../../core/leitner/deck_baum.dart';
import '../../../core/leitner/deck_sitzung.dart';
import '../../../core/leitner/uebung_limits.dart';
import '../../../core/leitner/uebungen_gesamt.dart';
import '../data/lektion_pruefung.dart';
import '../data/uebung_fragen.dart';
import '../data/uebung_tabelle.dart';
import '../../vokabular/controllers/vokabular_controller.dart';
import '../../wortschatz/controllers/wortschatz_filter_controller.dart'
    show alleWortBuecherProvider, voxBuecherProvider;
import '../data/standard_decks.dart';
import '../data/wort_reihenfolge.dart';
import '../../pruefungen/controllers/feste_uebungen_controller.dart'
    show festeUebungenProvider;

export '../data/standard_decks.dart'
    show StandardDeck, istStandardDeck, istStandardLektion;
import '../data/uebungen_umzug.dart';
import '../../../core/leitner/leitner_regeln.dart';
import '../../../core/leitner/leitner_regeln.dart' as regeln;
import '../../wortschatz/controllers/word_controller.dart';

// ── DAO provider ──────────────────────────────────────────────────────────────

final leitnerDaoProvider = Provider<LeitnerDao>((ref) =>
    LeitnerDao(ref.watch(databaseProvider)));

// ── Ein Wort im Leitner ───────────────────────────────────────────────────────

class LeitnerEintrag {
  const LeitnerEintrag(this.wortId, this.stand);

  /// Text-id: Archivkarte `adjektiv_stolz` oder altes Wort
  /// `eigen:<german>|<wordType>`.
  final String wortId;

  /// Fortschritt in der Übung «Bedeutung»; null = noch nie geübt (neu).
  final LeitnerStand? stand;

  /// Altes Wort aus der Tabelle `Words` (sonst: Archivkarte).
  bool get istAltesWort => wortId.startsWith('eigen:');

  /// Fach 1–7; ein neues Wort steht in Fach 1.
  int get fach => anzeigeFach(stand);

  bool get gelernt => stand?.gelernt ?? false;

  /// Ab wann wieder fällig. Neu oder ohne Termin ⇒ sofort.
  DateTime get faellig =>
      stand?.naechsteWiederholung ?? DateTime.fromMillisecondsSinceEpoch(0);

  bool istFaellig(DateTime jetzt) => regeln.istFaellig(stand, jetzt);
}

// ── Streams ───────────────────────────────────────────────────────────────────

/// Wörter, die von Hand in Decks mit Wiederholung liegen.
final _imLeitnerVonHandProvider = StreamProvider<List<String>>((ref) =>
    ref.watch(leitnerDaoProvider).imLeitnerBeobachten());

/// Alle Wörter in Decks mit Wiederholung: von Hand gelegte (Reihenfolge der
/// Aufnahme), dann die aus den Daten eines Standard-Decks, das der Nutzer
/// auf «Wiederholung» gestellt hat (X.4b).
final imLeitnerProvider = FutureProvider<List<String>>((ref) async {
  final vonHand = await ref.watch(_imLeitnerVonHandProvider.future);
  final zeilen = await ref.watch(alleDecksProvider.future);
  // Die Daten der Standard-Decks (ganzer Wortindex) nur laden, wenn ein
  // Standard-Deck auf Wiederholung steht — sonst tragen sie nichts bei.
  final zeilenModi = LeitnerDao.modi(zeilen);
  final brauchtStd = zeilen.any((d) =>
      istStandardDeck(d.id) && zeilenModi[d.id] == deckModusWiederholen);
  final std =
      brauchtStd ? ref.watch(standardDecksProvider).valueOrNull : null;
  final decks = brauchtStd
      ? await ref.watch(deckListeProvider.future)
      : zeilen;
  final modi = brauchtStd ? LeitnerDao.modi(decks) : zeilenModi;
  final gesehen = <String>{};
  return [
    for (final w in vonHand)
      if (gesehen.add(w)) w,
    if (std != null)
      for (final d in decks)
        if (istStandardDeck(d.id) && modi[d.id] == deckModusWiederholen)
          for (final w in std.woerter[d.id] ?? const <String>[])
            if (gesehen.add(w)) w,
  ];
});

/// Dasselbe als Menge — für «ist dieses Wort im Leitner?» in langen Listen.
final imLeitnerMengeProvider = FutureProvider<Set<String>>(
    (ref) async => (await ref.watch(imLeitnerProvider.future)).toSet());

/// Fortschritt einer Übung: wortId → Stand.
final leitnerFortschrittProvider =
    StreamProvider.family<Map<String, LeitnerStand>, String>((ref, uebung) =>
        ref.watch(leitnerDaoProvider).fortschrittBeobachten(uebung));

/// DER Stapel: jedes Wort im Leitner mit seinem Stand, dringendste zuerst
/// (Fach, dann Fälligkeit). Einzige Liste für alles im Leitner-Bereich.
final leitnerEintraegeProvider =
    FutureProvider<List<LeitnerEintrag>>((ref) async {
  final woerter = await ref.watch(imLeitnerProvider.future);
  final stand =
      await ref.watch(leitnerFortschrittProvider(uebungBedeutung).future);
  return [
    for (final id in woerter) LeitnerEintrag(id, stand[id]),
  ]..sort((a, b) {
      final f = a.fach.compareTo(b.fach);
      return f != 0 ? f : a.faellig.compareTo(b.faellig);
    });
});

// ── Abgeleitete Zahlen ────────────────────────────────────────────────────────

/// Fach → Anzahl (immer mit den Schlüsseln 1–7). Gelernte Wörter liegen in
/// keinem Fach mehr — siehe [gelerntCountProvider].
final boxCountsProvider = FutureProvider<Map<int, int>>((ref) async {
  final eintraege = await ref.watch(leitnerEintraegeProvider.future);
  final map = {for (var i = 1; i <= leitnerFaecher; i++) i: 0};
  for (final e in eintraege) {
    if (!e.gelernt) map[e.fach] = (map[e.fach] ?? 0) + 1;
  }
  return map;
});

/// Wörter im Leitner, die aus dem letzten Fach heraus sind.
final gelerntCountProvider = FutureProvider<int>((ref) async =>
    (await ref.watch(leitnerEintraegeProvider.future))
        .where((e) => e.gelernt)
        .length);

/// Heute zu üben, über alle Decks: fällige Wörter + neue nach den
/// Tageslimits (X.4, deck_sitzung.dart).
final dueCountProvider = FutureProvider<int>((ref) async =>
    (await ref.watch(deckRechnerProvider.future)).sitzungAlle().length);

/// Heute dran: Lernkarten UND Übungsfragen eines Decks (null = alle Decks)
/// — Übungen sind Leitner-Karten (Lukas 2026-12-07). Für «Üben»-Knöpfe.
final heuteMitUebungenProvider =
    FutureProvider.family<int, String?>((ref, deckId) async {
  final r = await ref.watch(deckRechnerProvider.future);
  final n = (deckId == null ? r.sitzungAlle() : r.sitzung(deckId)).length;
  // Übungen: Limit je Übung + Gesamtlimit des Mutter-Decks (2026-12-10).
  return n +
      (await ref.watch(
              uebungenGesamtSitzungProvider((deckId: deckId, uebung: null))
                  .future))
          .length;
  // (Fehler beim Laden der Übungen ⇒ Provider-Fehler; die Knöpfe zeigen
  // dann die Zahl der Lernkarten allein.)
});

/// Lektionen eines Buch-Decks für die Prüfung (Lukas 2026-12-07): alle
/// Karten des Decks (samt Subdecks, ohne Limit) mit mindestens einer Übung,
/// zuerst nach Niveau, darin in Deck-Reihenfolge zu je 20 (2026-12-24).
final lektionenProvider =
    FutureProvider.family<Map<String, List<List<String>>>, String>(
        (ref, buchDeckId) async {
  // Aus den Daten, nicht aus den Leitner-Decks des Nutzers: die gibt es erst,
  // wenn der Leitner einmal offen war (2026-12-26: Prüfung war bis dahin leer).
  final std = await ref.watch(standardDecksProvider.future);
  final tabelle = await ref.watch(uebungTabelleProvider.future);
  // Aufdecken (selbst bewertet) ist keine Prüfungsfrage.
  bool hat(String id) =>
      tabelle[id]?.any((u) => !uebungenAufdecken.contains(u)) ?? false;
  final byId = await ref.watch(vokabIndexByIdProvider.future);
  return lektionenJeNiveau(
    [for (final id in std.alleWoerter(buchDeckId)) if (hat(id)) id],
    (id) => byId[id]?['niveau'] as String?,
  );
});

/// Ist das Wort (Text-id) im Leitner?
final isInLeitnerProvider = FutureProvider.family<bool, String>(
    (ref, wortId) async =>
        (await ref.watch(imLeitnerMengeProvider.future)).contains(wortId));

// ── Decks (X.3) ───────────────────────────────────────────────────────────────

/// Alle Decks, geordnet (Ordnung, dann Name).
final alleDecksProvider = StreamProvider<List<Deck>>(
    (ref) => ref.watch(leitnerDaoProvider).decksBeobachten());

/// ids gelöschter Decks (auch Lektionen ohne Zeile).
final geloeschteDeckIdsProvider = StreamProvider<Set<String>>(
    (ref) => ref.watch(leitnerDaoProvider).geloeschteDeckIdsBeobachten());

/// ALLE Decks: die Zeilen der Datenbank und — X.4b — die Lektionen und Teile
/// der Standard-Decks, die keine Zeile haben (virtuell, nicht gelöscht).
/// Eine virtuelle Lektion
///   · hängt unter ihrem Eltern-Deck; fehlt das (gelöscht), unter dem
///     nächsten vorhandenen darüber — wie beim Löschen eines echten Decks;
///   · hat den Modus «erben» (folgt dem Deck darüber, deckModiProvider):
///     stellt der Nutzer «A1» auf Wiederholung, sind alle Lektionen von A1
///     zum Üben da.
/// Die Daten der Standard-Decks werden nur geladen, wenn es Standard-Decks
/// gibt (sonst wäre der ganze Wortindex für nichts geladen).
final deckListeProvider = FutureProvider<List<Deck>>((ref) async {
  final zeilen = await ref.watch(alleDecksProvider.future);
  if (!zeilen.any((d) => istStandardDeck(d.id))) return zeilen;
  final std = ref.watch(standardDecksProvider).valueOrNull;
  if (std == null) return zeilen;
  final weg = ref.watch(geloeschteDeckIdsProvider).valueOrNull ?? const {};
  final nachId = {for (final d in zeilen) d.id: d};
  final stdEltern = {for (final d in std.decks) d.id: d.eltern};
  // Ordner unter «Übungen», an denen der Nutzer etwas eingestellt hat, haben
  // eine Zeile: Ort und Name kommen trotzdem aus der heutigen Ordnung (seit
  // 2026-12-25 liegt ein Deck in «Auswendiglernen», nicht direkt im Niveau).
  final uebungsOrdner = {
    for (final v in std.decks)
      if (v.virtuell && istUebungenDeck(v.id)) v.id,
  };
  final ergebnis = [
    for (final z in zeilen) if (!uebungsOrdner.contains(z.id)) z,
  ];
  // Baum-Reihenfolge von std.decks: Eltern vor Kindern ⇒ Modus vererbbar.
  for (final v in std.decks) {
    final zeile = uebungsOrdner.contains(v.id) ? nachId[v.id] : null;
    if (!v.virtuell ||
        (zeile == null &&
            (nachId.containsKey(v.id) || weg.contains(v.id)))) {
      continue;
    }
    String? eltern = v.eltern;
    while (eltern != null && !nachId.containsKey(eltern)) {
      eltern = stdEltern[eltern];
    }
    if (zeile != null) {
      final heute = zeile.copyWith(
        name: uebungenOrdnerName(v.id, zeile.name, v.name),
        elternId: Value(eltern),
        ordnung: v.ordnung,
      );
      nachId[v.id] = heute;
      ergebnis.add(heute);
      continue;
    }
    final deck = Deck(
      id: v.id,
      name: v.name,
      elternId: eltern,
      ordnung: v.ordnung,
      modus: deckModusErben,
    );
    nachId[v.id] = deck;
    ergebnis.add(deck);
  }
  return ergebnis;
});

/// Der WIRKLICHE Modus jedes Decks (Wiederholung/Notizbuch): bei «erben»
/// der des Decks darüber (Lukas 2026-11-22). Anzeige und Rechnung lesen
/// hier, nie `deck.modus` direkt — das ist nur die eigene Einstellung.
final deckModiProvider = FutureProvider<Map<String, String>>(
    (ref) async => LeitnerDao.modi(await ref.watch(deckListeProvider.future)));

/// Alle Decks in Baum-Reihenfolge (core/leitner/deck_baum.dart).
final deckBaumProvider = FutureProvider<List<DeckKnoten<Deck>>>((ref) async {
  final decks = [...await ref.watch(deckListeProvider.future)]
    ..sort((a, b) {
      final o = a.ordnung.compareTo(b.ordnung);
      return o != 0 ? o : a.name.compareTo(b.name);
    });
  return deckBaum(decks, id: (d) => d.id, eltern: (d) => d.elternId);
});

/// Wort ↔ Deck, alle Zeilen.
final deckZuordnungenProvider = StreamProvider<List<DeckWoerterData>>(
    (ref) => ref.watch(leitnerDaoProvider).zuordnungenBeobachten());

/// ids der Decks, in denen ein Wort (Text-id) liegt — von Hand
/// hineingelegt ODER (Standard-Deck) aus den Daten des Worts.
final deckIdsVonWortProvider =
    FutureProvider.family<Set<String>, String>((ref, wortId) async => {
          for (final z in await ref.watch(deckZuordnungenProvider.future))
            if (z.wortId == wortId) z.deckId,
          if ((await ref.watch(alleDecksProvider.future))
              .any((d) => istStandardDeck(d.id)))
            ...?(await ref.watch(standardDeckIdsJeWortProvider.future))[wortId],
        });

/// Standard-Decks, in denen ein Wort aus seinen Daten liegt (nicht abwählbar
/// — es gehört dazu, solange es z. B. A1 ist).
final standardDeckIdsVonWortProvider =
    FutureProvider.family<Set<String>, String>((ref, wortId) async =>
        (await ref.watch(standardDeckIdsJeWortProvider.future))[wortId] ??
        const {});

// ── Standard-Decks (X.4b, Entscheidung Nr. 16) ────────────────────────────────

/// Karten-id ⇒ Übungsarten — beim Bauen berechnet (uebung_tabelle.dart).
final uebungTabelleProvider = FutureProvider<UebungTabelle>((ref) async =>
    uebungTabelleLesen(
        await rootBundle.loadString(uebungTabelleDatei, cache: false)));

/// Themen, die in den Aufgaben stehen (gefragte Zeit …) — dieselbe Datei.
final uebungFrageThemenProvider = FutureProvider<UebungFrageThemen>(
    (ref) async => uebungFrageThemenLesen(
        await rootBundle.loadString(uebungTabelleDatei, cache: false)));

/// Welche Standard-Decks es gibt und ihre Wörter — aus denselben Daten wie
/// der Filter von «Alle Wörter» (leitner/data/standard_decks.dart).
final standardDecksProvider = FutureProvider<StandardDecks>((ref) async {
  final karten = await ref.watch(vokabIndexProvider.future);
  final tabelle = await ref.watch(uebungTabelleProvider.future);
  final woerter = await ref.watch(allWordsProvider.future);
  final buecher = await ref.watch(voxBuecherProvider.future);
  final altBuecher = await ref.watch(allBooksProvider.future);
  final wortBuecher = await ref.watch(alleWortBuecherProvider.future);
  final reihenfolge = wortReihenfolgeLesen(
      await rootBundle.loadString(wortReihenfolgeAsset, cache: false));
  final textId = {
    for (final w in woerter) w.id: LeitnerStand.eigenesWort(w.german, w.wordType),
  };
  final altBuchId = {for (final b in altBuecher) b.name: b.id};
  // Feste Übungen (Grammatik, frühere Deck-Quiz) unter «Übungen» (Lukas
  // 2026-12-17: «Übungen › B1 › Grammatik › Nebensätze»).
  final feste = await ref.watch(festeUebungenProvider.future);
  return standardDecksBerechnen(
    reihenfolge: reihenfolge,
    feste: [for (final f in feste.values) f.eingabe],
    // «Übungen › Niveau › Deck › Lektion» (Lukas 2026-12-17).
    mitUebung: tabelle,
    // Übungen mit Mindestniveau (Lukas 2026-12-21: Konjunktiv II ⇒ B2).
    uebungZusatzNiveaus: {
      for (final k in karten)
        if (tabelle[k['id']] case final arten?)
          if (uebungZusatzNiveausAus('${k['niveau'] ?? ''}', arten)
              case final n when n.isNotEmpty)
            k['id'] as String: n,
    },
    karten: karten,
    altWoerter: [
      for (final w in woerter)
        (
          wortId: textId[w.id]!,
          niveau: w.level,
          wortart: w.wordType,
          ausApp: w.ausApp == true,
        ),
    ],
    buecher: [
      for (final b in buecher)
        (
          id: b.id,
          name: b.name,
          woerter: [
            ...b.karten,
            if (b.altBuch != null && altBuchId[b.altBuch] != null)
              for (final z in wortBuecher)
                if (z.bookId == altBuchId[b.altBuch]) ?textId[z.wordId],
          ],
        ),
    ],
  );
});

/// Umgekehrt: Wort → Standard-Decks.
final standardDeckIdsJeWortProvider =
    FutureProvider<Map<String, Set<String>>>(
        (ref) async => (await ref.watch(standardDecksProvider.future)).gruppen);

/// Legt fehlende Standard-Decks an (nie gelöschte, nie veränderte). Wird
/// beim Öffnen des Leitners und der Deck-Auswahl beobachtet — so hat der
/// Nutzer beim ersten Mal ohne eigenes Zutun seine Decks, und ein neues
/// Buch oder ein neuer Beruf erscheint, sobald es Wörter hat.
final standardDecksEinrichtenProvider = FutureProvider<void>((ref) async {
  final std = await ref.watch(standardDecksProvider.future);
  await ref.read(leitnerDaoProvider).standardDecksAnlegen([
    for (final d in std.decks)
      // Lektionen und Teile bleiben ohne Zeile (deckListeProvider).
      if (!d.virtuell)
        (id: d.id, name: d.name, eltern: d.eltern, ordnung: d.ordnung),
  ]);
  await uebungenDecksUmziehen(ref.read(leitnerDaoProvider), std);
});

/// Räumt die Zeilen der alten Ordnung von «Übungen» weg und überträgt ihre
/// Einstellungen auf die neuen Ordner (uebungen_umzug.dart). Läuft bei jedem
/// Öffnen, tut ohne alte Zeilen nichts — auch nach dem Zurückspielen einer
/// alten Sicherung richtig.
Future<void> uebungenDecksUmziehen(LeitnerDao dao, StandardDecks std) async {
  final zeilen = await dao.decks();
  final alte = [
    for (final d in zeilen)
      if (istAltesUebungenDeck(d.id)) d,
  ];
  // Ohne die neuen Ordner (Daten fehlen) nichts anfassen.
  if (alte.isEmpty || !std.decks.any((d) => istUebungenDeck(d.id))) return;
  final neu = {for (final d in std.decks) d.id: d};
  final geuebt = await dao.geuebteKarten();
  for (final d in alte) {
    final vonHand = await dao.deckWoerterBeobachten(d.id).first;
    final eingestellt = d.modus != deckModusErben ||
        d.neuProTag != null ||
        d.wiederholungProTag != null ||
        d.uebungLimits != null;
    if (eingestellt || vonHand.isNotEmpty) {
      final ziele = neueUebungenDecks(d.id, std, geuebt);
      for (final z in ziele) {
        final s = neu[z]!;
        // Vorhandene Zeile bleibt (neuere Einstellung des Nutzers).
        await dao.deckSicherstellen(Deck(
          id: s.id,
          name: s.name,
          elternId: s.eltern,
          ordnung: s.ordnung,
          modus: d.modus,
          neuProTag: d.neuProTag,
          wiederholungProTag: d.wiederholungProTag,
          uebungLimits: d.uebungLimits,
          standAmMs: DateTime.now().millisecondsSinceEpoch,
        ));
      }
      for (final w in vonHand) {
        if (ziele.isNotEmpty) await dao.wortSetzen(ziele.first, w, true);
      }
    }
    await dao.deckLoeschen(d.id);
  }
}

/// Gelöschte Standard-Decks — zum Zurückholen.
final geloeschteStandardDecksProvider =
    FutureProvider<List<StandardDeck>>((ref) async {
  final std = await ref.watch(standardDecksProvider.future);
  final da = {for (final d in await ref.watch(alleDecksProvider.future)) d.id};
  final weg = await ref.watch(geloeschteDeckIdsProvider.future);
  return [
    for (final d in std.decks)
      if (!da.contains(d.id) && weg.contains(d.id)) d,
  ];
});

/// Die Rechnung «was ist heute dran, wie weit ist jedes Deck» (X.4,
/// core/leitner/deck_sitzung.dart) — aus Decks, Zuordnungen und dem
/// Fortschritt der Übung «Bedeutung» (bis X.5 die einzige Übung).
final deckRechnerProvider = FutureProvider<DeckRechner>(
    (ref) => ref.watch(deckRechnerUebungProvider(uebungBedeutung).future));

/// Die «Übungen»-Decks und alle Decks darüber.
List<Deck> _uebungenDecks(List<Deck> alle) {
  final nachId = {for (final d in alle) d.id: d};
  final drin = <String>{};
  for (final d in alle) {
    if (!istUebungenDeck(d.id)) continue;
    Deck? x = d;
    while (x != null && drin.add(x.id)) {
      x = nachId[x.elternId];
    }
  }
  return [for (final d in alle) if (drin.contains(d.id)) d];
}

/// Dieselbe Rechnung für EINE Übung (X.5, Prinzip 6): eigener Fortschritt,
/// und nur Karten, für die es eine Frage dieser Übung gibt (Prinzip 7).
final deckRechnerUebungProvider =
    FutureProvider.family<DeckRechner, String>((ref, uebung) async {
  final alleDecks = await ref.watch(deckListeProvider.future);
  final zuordnung = await ref.watch(deckZuordnungenProvider.future);
  final fortschritt =
      await ref.watch(leitnerFortschrittProvider(uebung).future);
  // Strikte Trennung (Lukas 2026-12-17, Antwort «ب»): «Übungen»-Decks üben
  // NUR Übungen, nie die Wortkarte; alle anderen Decks (Niveau, Bücher,
  // eigene …) üben NUR die Wortkarte, nie Übungen. Übungen kommen im
  // Leitner also nur aus «Übungen › Niveau › Deck › Lektion» ⇒ für eine Übung
  // zählen nur diese Decks und die Decks darüber (Tempo, 2026-12-22).
  final istUebung = uebung != uebungBedeutung;
  final decks = istUebung ? _uebungenDecks(alleDecks) : alleDecks;
  // Feste Übungen (Grammatik, frühere Deck-Quiz): die «Karten» sind ihre
  // Schlüssel (Lukas 2026-12-17); sonst sagt die Tabelle, welche Karte
  // diese Übung hat (uebung_tabelle.dart).
  final fest = uebung == uebungFest
      ? await ref.watch(festeUebungenProvider.future)
      : null;
  final tabelle = istUebung && fest == null
      ? await ref.watch(uebungTabelleProvider.future)
      : null;
  final byId = tabelle == null
      ? null
      : await ref.watch(vokabIndexByIdProvider.future);
  bool passt(String deckId, String w) {
    if (fest != null) return fest.containsKey(w);
    if (tabelle == null || byId == null) return true;
    if (!(tabelle[w]?.contains(uebung) ?? false)) return false;
    // «Übungen › Niveau»: nur Übungen genau dieses Niveaus (Mindestniveau
    // einer Übungsart, Lukas 2026-12-21 — wie Prüfungen::Übungen).
    final n = uebungenDeckNiveau(deckId);
    final wortNiveau = '${byId[w]?['niveau'] ?? ''}';
    return _uebungHier(uebung, wortNiveau, n);
  }

  // Standard-Decks: Wörter aus den Daten, dazu was der Nutzer von Hand
  // hineingelegt hat. Fehlen die Daten noch (lädt), zählen nur die Zeilen.
  final std = alleDecks.any((d) => istStandardDeck(d.id))
      ? ref.watch(standardDecksProvider).valueOrNull
      : null;
  final woerter = <String, List<String>>{
    for (final MapEntry(:key, :value)
        in (std?.woerter ?? const <String, List<String>>{}).entries)
      if (istUebungenDeck(key) == istUebung)
        key: [for (final w in value) if (passt(key, w)) w],
  };
  for (final z in zuordnung) {
    if (istUebungenDeck(z.deckId) != istUebung || !passt(z.deckId, z.wortId)) {
      continue;
    }
    final l = woerter[z.deckId] ??= [];
    if (!istStandardDeck(z.deckId) || !l.contains(z.wortId)) l.add(z.wortId);
  }
  final modi = LeitnerDao.modi(decks);
  return DeckRechner(
    decks: [
      for (final d in decks)
        DeckDaten(
            id: d.id,
            eltern: d.elternId,
            modus: modi[d.id] ?? deckModusNotiz,
            // Lukas 2026-12-07: eigene Tageslimits je Übung (Einstellungs-
            // seite des Decks); nicht gesetzt ⇒ die Limits des Decks.
            neuProTag:
                uebungLimitsAusText(d.uebungLimits)[uebung]?.neu ?? d.neuProTag,
            wiederholungProTag:
                uebungLimitsAusText(d.uebungLimits)[uebung]?.wiederholung ??
                    d.wiederholungProTag,
            // Der Reihe nach statt gemischt (deck_sitzung): Lektionen/Teile
            // und die Niveaus A1…C2 (Lukas 2026-11-22).
            nacheinander: istStandardLektion(d.id) ||
                d.elternId == '${standardDeckPraefix}niveau' ||
                // «Übungen» (auch Grammatik/Decks darunter): immer der Reihe
                // nach, A1 … C2 (Lukas 2026-12-17).
                istUebungenDeck(d.id)),
    ],
    woerterJeDeck: woerter,
    fortschritt: fortschritt,
    jetzt: DateTime.now(),
  );
});

/// Alle Übungen (`uebung|karte`) jedes «Übungen»-Decks samt Subdecks, jede
/// einmal — dieselbe Auswahl wie [deckRechnerUebungProvider] (nur Übungen
/// des Niveaus). Ohne Fortschritt ⇒ wird beim Üben nicht neu gerechnet.
final uebungenJeDeckProvider =
    FutureProvider<Map<String, Set<String>>>((ref) async {
  final baum = await ref.watch(deckBaumProvider.future);
  final std = await ref.watch(standardDecksProvider.future);
  final zuordnung = await ref.watch(deckZuordnungenProvider.future);
  final tabelle = await ref.watch(uebungTabelleProvider.future);
  final fest = await ref.watch(festeUebungenProvider.future);
  final byId = await ref.watch(vokabIndexByIdProvider.future);
  final vonHand = <String, List<String>>{};
  for (final z in zuordnung) {
    if (istUebungenDeck(z.deckId)) (vonHand[z.deckId] ??= []).add(z.wortId);
  }
  final ergebnis = <String, Set<String>>{};
  final pfad = <String>[];
  for (final k in baum) {
    pfad.length = k.tiefe;
    pfad.add(k.deck.id);
    if (!istUebungenDeck(k.deck.id)) continue;
    final niveau = uebungenDeckNiveau(k.deck.id);
    final eigene = <String>[
      for (final w in [...?std.woerter[k.deck.id], ...?vonHand[k.deck.id]])
        if (fest.containsKey(w))
          '$uebungFest|$w'
        else
          for (final u in tabelle[w] ?? const <String>[])
            if (_uebungHier(u, '${byId[w]?['niveau'] ?? ''}', niveau)) '$u|$w',
    ];
    for (final d in pfad) {
      if (istUebungenDeck(d)) (ergebnis[d] ??= {}).addAll(eigene);
    }
  }
  return ergebnis;
});

/// Übungsarten, die in einem «Übungen»-Deck samt Subdecks vorkommen, in
/// fester Reihenfolge — für die Listen «eine bestimmte Übung» und «Limit je
/// Übung» (Struktur Stufe 4, 2026-12-27: nur, was es dort gibt, statt aller
/// ~150). Wort-Decks haben keine; `null` = alles, was im Leitner auf
/// Wiederholung steht.
final uebungsArtenVonDeckProvider =
    FutureProvider.family<List<String>, String?>((ref, deckId) async {
  final da = deckId == null
      ? await ref.watch(_uebungenInWiederholungProvider.future)
      : {
          for (final x
              in (await ref.watch(uebungenJeDeckProvider.future))[deckId] ??
                  const <String>{})
            x.substring(0, x.indexOf('|')),
        };
  return [for (final u in uebungenNeu) if (da.contains(u)) u];
});

/// Gehört die Übung [uebung] eines Worts von [wortNiveau] in einen Ordner
/// des Niveaus [deckNiveau]? (null = Ordner ohne Niveau: ja)
bool _uebungHier(String uebung, String wortNiveau, String? deckNiveau) =>
    deckNiveau == null ||
    uebungNiveau(uebung, wortNiveau) == deckNiveau ||
    !uebungNiveauBekannt(wortNiveau);

final _uebungsStaendeProvider = StreamProvider<Map<String, LeitnerStand>>(
    (ref) => ref.watch(leitnerDaoProvider).uebungsStaendeBeobachten());

/// Zahlen eines «Übungen»-Decks: hier zählen ÜBUNGEN, nicht Wörter (Lukas
/// 2026-12-23). [DeckZaehler.woerter] = Zahl der Übungen; «heute» steht
/// nicht darin (heuteMitUebungenProvider).
final uebungenZaehlerProvider =
    FutureProvider.family<DeckZaehler, String>((ref, deckId) async {
  final alle = (await ref.watch(uebungenJeDeckProvider.future))[deckId] ??
      const <String>{};
  final staende = await ref.watch(_uebungsStaendeProvider.future);
  var lernt = 0, gelernt = 0;
  for (final MapEntry(:key, :value) in staende.entries) {
    if (!alle.contains(key)) continue;
    switch (lernZustand(value)) {
      case LernZustand.neu:
        break;
      case LernZustand.lernt:
        lernt++;
      case LernZustand.gelernt:
        gelernt++;
    }
  }
  return DeckZaehler(
    woerter: alle.length,
    neu: alle.length - lernt - gelernt,
    lernt: lernt,
    gelernt: gelernt,
  );
});

/// Heute zu übende Wörter (Text-ids): eines Decks samt Subdecks, oder —
/// mit `null` — aller Decks.
final leitnerSitzungProvider =
    FutureProvider.family<List<String>, String?>((ref, deckId) async {
  final r = await ref.watch(deckRechnerProvider.future);
  return deckId == null ? r.sitzungAlle() : r.sitzung(deckId);
});

/// Heute zu übende Karten EINER Übung (X.5) — eines Decks oder aller.
final leitnerUebungSitzungProvider = FutureProvider.family<List<String>,
    ({String? deckId, String uebung})>((ref, a) async {
  final r = await ref.watch(deckRechnerUebungProvider(a.uebung).future);
  return a.deckId == null ? r.sitzungAlle() : r.sitzung(a.deckId!);
});

/// Übungsarten, die in einem «Übungen»-Deck mit Wiederholung überhaupt
/// vorkommen. Alle anderen können im Leitner nichts beitragen (weder heute
/// Dranes noch schon Geübtes) — sie werden gar nicht erst gerechnet. Stehen
/// alle «Übungen» auf Notizbuch (Standard), ist hier nichts.
final _uebungenInWiederholungProvider = FutureProvider<Set<String>>((ref) async {
  final modi = await ref.watch(deckModiProvider.future);
  final ids = {
    for (final e in modi.entries)
      if (e.value == deckModusWiederholen && istUebungenDeck(e.key)) e.key,
  };
  if (ids.isEmpty) return const {};
  final std = ref.watch(standardDecksProvider).valueOrNull;
  final zuordnung = await ref.watch(deckZuordnungenProvider.future);
  final tabelle = await ref.watch(uebungTabelleProvider.future);
  final fest = await ref.watch(festeUebungenProvider.future);
  final arten = <String>{};
  void dazu(String w) {
    arten.addAll(tabelle[w] ?? const []);
    if (fest.containsKey(w)) arten.add(uebungFest);
  }

  for (final id in ids) {
    (std?.woerter[id] ?? const <String>[]).forEach(dazu);
  }
  for (final z in zuordnung) {
    if (ids.contains(z.deckId)) dazu(z.wortId);
  }
  return arten;
});

/// Heute zu übende Karten der Übungen (X.5) eines Decks oder aller — nach
/// dem Limit JE ÜBUNG und dem GESAMTLIMIT aller Übungen des Mutter-Decks
/// (Lukas 2026-12-10, core/leitner/uebungen_gesamt.dart; Standard 5 neue +
/// 25 Wiederholungen). [uebung] = nur diese eine Übung; sonst alle.
final uebungenGesamtSitzungProvider = FutureProvider.family<List<UebungKarte>,
    ({String? deckId, String? uebung})>((ref, a) async {
  final liste = await ref.watch(deckListeProvider.future);
  final arten = await ref.watch(_uebungenInWiederholungProvider.future);
  if (arten.isEmpty) return const [];
  final rechner = <String, DeckRechner>{
    for (final u in uebungenNeu)
      if (arten.contains(u))
        u: await ref.watch(deckRechnerUebungProvider(u).future),
  };
  final decks = {for (final d in liste) d.id: d};
  GesamtLimit limitVon(String mutter) {
    final l = uebungLimitsAusText(decks[mutter]?.uebungLimits)[uebungAlle];
    return (
      neu: l?.neu ?? uebungenGesamtNeuStandard,
      wiederholung: l?.wiederholung ?? uebungenGesamtWdhStandard,
    );
  }

  return uebungenGesamtSitzung(
    rechner: rechner,
    deckId: a.deckId,
    limitVon: limitVon,
    nur: a.uebung == null ? null : {a.uebung!},
  );
});

/// ALLE Karten EINER Übung in einem Deck (samt Subdecks) — für die freie
/// Übung in Auswendiglernen (Lukas 2026-12-07): ohne Obergrenze, ohne
/// Fälligkeit, unabhängig vom Deck-Modus. Fortschritt wird NICHT berührt.
final freieUebungKartenProvider = FutureProvider.family<List<String>,
    ({String deckId, String uebung})>((ref, a) async {
  final r = await ref.watch(deckRechnerUebungProvider(a.uebung).future);
  return r.alleWoerter(a.deckId);
});

/// Die Wörter EINES Decks (ohne Subdecks) zum Anzeigen: `wert` ist ein
/// altes Wort (`Word`) oder der Index-Eintrag einer Archivkarte. Erst die
/// Wörter aus den Daten (Standard-Deck), dann die von Hand hineingelegten in
/// der Reihenfolge der Aufnahme. Eine Karte, die diese App-Fassung (noch)
/// nicht kennt, wird nicht gezeigt — aber auch nie aus dem Deck gelöscht.
/// `vonHand` = darf aus dem Deck genommen werden.
final deckWoerterProvider = StreamProvider.family<
    List<({String wortId, Object wert, bool vonHand})>,
    String>((ref, deckId) async* {
  final ausDaten = istStandardDeck(deckId)
      ? (await ref.watch(standardDecksProvider.future)).woerter[deckId] ??
          const <String>[]
      : const <String>[];
  final index = await ref.watch(vokabIndexByIdProvider.future);
  final alt = {
    for (final w in await ref.watch(allWordsProvider.future))
      LeitnerStand.eigenesWort(w.german, w.wordType): w,
  };
  Object? wert(String id) => id.startsWith('eigen:') ? alt[id] : index[id];
  await for (final vonHand
      in ref.watch(leitnerDaoProvider).deckWoerterBeobachten(deckId)) {
    final gesehen = <String>{};
    yield [
      for (final id in ausDaten)
        if (gesehen.add(id) && wert(id) != null)
          (wortId: id, wert: wert(id)!, vonHand: false),
      for (final id in vonHand)
        if (gesehen.add(id) && wert(id) != null)
          (wortId: id, wert: wert(id)!, vonHand: true),
    ];
  }
});

/// Text-id eines alten Worts (Tabelle `Words`) aus seiner Nummer.
final altWortIdProvider = FutureProvider.family<String?, int>(
    (ref, wordId) => ref.watch(databaseProvider).wortIdVon(wordId));

// ── Box metadata ──────────────────────────────────────────────────────────────

const boxLabels = [
  'Tag 1', '2 Tage', '4 Tage', '8 Tage', '16 Tage', '32 Tage', '64 Tage', //
];
const boxIntervals = leitnerFachTage; // [1, 2, 4, 8, 16, 32, 64]
