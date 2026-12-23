// FILE: lib/core/database/dao/leitner_dao.dart
// PHASE: X.2 (2026-11-17) — Leitner wie Anki (docs/zukunft/PHASE_X.md)
// DEPS: app_database.dart (Decks, DeckWoerter, LeitnerFortschritt),
//       core/leitner/leitner_regeln.dart (die Regeln)
// PURPOSE: Die EINE Stelle, die die drei Leitner-Tabellen liest und schreibt:
//          Decks, Wort ↔ Deck, Fortschritt «Wort × Übung». Ersetzt den alten
//          LeitnerDao (nur alte Wörter, Nummern als Schlüssel) und den
//          CategoryDao (eigene Listen) — beides sind jetzt Decks.
//
// Alle Schlüssel sind Text-ids (siehe app_database.dart). Jede bewusste
// Handlung (Deck anlegen/löschen, Wort aufnehmen/entfernen) wird als
// Mitgliedschaft festgehalten (S.5) — sonst käme sie beim Abgleich mit einem
// anderen Gerät zurück.
//
// «Im Leitner» = Mitglied mindestens eines Decks mit Wiederholung. Der
// Fortschritt wird beim Entfernen NIE gelöscht (Entscheidung Lukas
// 2026-11-03): kommt das Wort wieder in ein Deck, geht es im selben Fach
// weiter.
import 'package:drift/drift.dart';

import '../../backup/nutzer_zustand.dart'
    show artListe, artListenwort, neueEigeneListenId;
import '../../leitner/leitner_regeln.dart';
import '../app_database.dart';

/// Wie istStandardDeck (features/leitner/data/standard_decks.dart) — hier
/// ohne Abhängigkeit von features/.
bool istStandardDeckId(String id) => id.startsWith('std:');

LeitnerStand _stand(LeitnerFortschrittData z) => LeitnerStand(
      wortId: z.wortId,
      fach: z.fach,
      naechsteWiederholung: z.naechsteWiederholung,
      letzteWiederholung: z.letzteWiederholung,
      ersteWiederholung: z.ersteWiederholung,
    );

class LeitnerDao {
  LeitnerDao(this._db);

  final AppDatabase _db;

  // ── Decks ─────────────────────────────────────────────────────────────────

  SimpleSelectStatement<$DecksTable, Deck> get _decksGeordnet =>
      _db.select(_db.decks)
        ..orderBy([
          (t) => OrderingTerm.asc(t.ordnung),
          (t) => OrderingTerm.asc(t.name),
          (t) => OrderingTerm.asc(t.id),
        ]);

  Stream<List<Deck>> decksBeobachten() => _decksGeordnet.watch();

  Future<List<Deck>> decks() => _decksGeordnet.get();

  Future<Deck?> deck(String id) =>
      (_db.select(_db.decks)..where((t) => t.id.equals(id))).getSingleOrNull();

  /// Legt ein Deck an. Ohne [id] bekommt es eine neue feste id
  /// ([neueEigeneListenId]); mit [id] wird ein vorhandenes Deck nicht
  /// verändert (mehrfach ausführbar).
  Future<Deck> deckAnlegen(
    String name, {
    String? id,
    String? elternId,
    String modus = deckModusNotiz,
    int ordnung = 0,
  }) async {
    final deckId = id ?? neueEigeneListenId();
    final da = await deck(deckId);
    if (da != null) return da;
    final jetzt = DateTime.now().millisecondsSinceEpoch;
    await _db.into(_db.decks).insert(DecksCompanion.insert(
          id: deckId,
          name: name.trim(),
          elternId: Value(elternId),
          modus: Value(modus),
          ordnung: Value(ordnung),
          nameAmMs: Value(jetzt),
          standAmMs: Value(jetzt),
        ));
    await _db.mitgliedschaftMerken(artListe, deckId, drin: true);
    return (await deck(deckId))!;
  }

  /// Das Deck, in das der Leitner-Knopf legt, solange kein anderes gewählt
  /// ist — der Stapel von vor X.2. Wird beim ersten Gebrauch angelegt.
  Future<Deck> standardDeck() => deckAnlegen(standardDeckName,
      id: standardDeckId, modus: deckModusWiederholen);

  // ── Standard-Decks (X.4b, Entscheidung Nr. 16) ─────────────────────────────

  /// Dasselbe als Strom (für Lektionen ohne Zeile, X.4b: ihr Löschen ändert
  /// die Tabelle Decks nicht).
  Stream<Set<String>> geloeschteDeckIdsBeobachten() =>
      (_db.select(_db.mitgliedschaften)
            ..where((t) => t.art.equals(artListe) & t.drin.equals(false)))
          .watch()
          .map((z) => {for (final m in z) m.schluessel});

  /// Legt für ein Deck ohne Zeile (Lektion/Teil eines Standard-Decks) die
  /// Zeile mit seinen jetzigen Werten an — bevor der Nutzer daran etwas
  /// ändert (Name, Modus, Limit). Vorhandene Zeile bleibt unberührt.
  Future<void> deckSicherstellen(Deck d) async {
    // Vorhandene Zeile ⇒ nichts schreiben (auch kein «insert or ignore»:
    // das meldet trotzdem eine Änderung, und alle Deck-Anzeigen laden neu).
    if (await deck(d.id) != null) return;
    await _db.into(_db.decks).insert(
            DecksCompanion.insert(
              id: d.id,
              name: d.name,
              elternId: Value(d.elternId),
              ordnung: Value(d.ordnung),
              modus: Value(d.modus),
              neuProTag: Value(d.neuProTag),
              wiederholungProTag: Value(d.wiederholungProTag),
              uebungLimits: Value(d.uebungLimits),
            ),
            mode: InsertMode.insertOrIgnore,
          );
  }

  /// Holt eine gelöschte Lektion/einen Teil zurück: nur das Ereignis — eine
  /// Zeile braucht sie nicht (ihr Modus kommt wieder vom Eltern-Deck).
  Future<void> virtuellesDeckZurueckholen(String id) =>
      _db.mitgliedschaftMerken(artListe, id, drin: true);

  /// ids der Decks, deren LETZTE bewusste Handlung «gelöscht» war.
  Future<Set<String>> geloeschteDecks() async => {
        for (final m in await (_db.select(_db.mitgliedschaften)
              ..where((t) => t.art.equals(artListe) & t.drin.equals(false)))
            .get())
          m.schluessel,
      };

  /// Legt jedes Standard-Deck aus [soll] an, das fehlt — außer der Nutzer
  /// hat es gelöscht. Ohne Ereignis: das Anlegen ist keine Handlung des
  /// Nutzers (ein Löschen auf einem anderen Gerät gewinnt beim Abgleich).
  /// Bestehende Decks bleiben unberührt (Name, Modus, Ort hat der Nutzer
  /// vielleicht geändert). Rückgabe: Anzahl neu angelegter Decks.
  Future<int> standardDecksAnlegen(
      Iterable<({String id, String name, String? eltern, int ordnung})>
          soll) async {
    final da = {for (final d in await decks()) d.id};
    final weg = await geloeschteDecks();
    var neu = 0;
    await _db.batch((b) {
      for (final d in soll) {
        if (da.contains(d.id) || weg.contains(d.id)) continue;
        neu++;
        b.insert(
          _db.decks,
          DecksCompanion.insert(
            id: d.id,
            name: d.name,
            elternId: Value(d.eltern),
            ordnung: Value(d.ordnung),
            // Gruppe (Niveau, Wortart …) als Notizbuch; ihre Subdecks
            // folgen ihr (Lukas 2026-11-22).
            modus: Value(d.eltern == null ? deckModusNotiz : deckModusErben),
          ),
          mode: InsertMode.insertOrIgnore,
        );
      }
    });
    return neu;
  }

  /// Holt ein gelöschtes Standard-Deck zurück (Entscheidung Nr. 16, Weg
  /// «الف»): wieder angelegt — als bewusste Handlung, damit es auch auf den
  /// anderen Geräten zurückkommt —, und seine Standard-Subdecks, die beim
  /// Löschen eine Ebene hochgerückt sind, wieder darunter.
  Future<void> standardDeckZurueckholen(
      ({String id, String name, String? eltern, int ordnung}) d,
      {Iterable<String> kinder = const []}) async {
    await deckAnlegen(d.name,
        id: d.id, elternId: d.eltern, ordnung: d.ordnung);
    final kinderIds = kinder.toList();
    if (kinderIds.isEmpty) return;
    await (_db.update(_db.decks)
          ..where((t) => t.id.isIn(kinderIds) & t.elternId.isNull()))
        .write(DecksCompanion(
      elternId: Value(d.id),
      standAmMs: Value(DateTime.now().millisecondsSinceEpoch),
    ));
  }

  Future<void> deckUmbenennen(String id, String name) =>
      (_db.update(_db.decks)..where((t) => t.id.equals(id))).write(
        DecksCompanion(
          name: Value(name.trim()),
          nameAmMs: Value(DateTime.now().millisecondsSinceEpoch),
        ),
      );

  /// Ändert Modus und/oder Tageslimits eines Decks. [neuProTag],
  /// [wiederholungProTag] und [uebungLimits] als Funktion, damit «zurück
  /// auf Standard» (null) von «nicht ändern» unterscheidbar ist.
  /// [uebungLimits]: JSON-Text aus `core/leitner/uebung_limits.dart`.
  Future<void> deckEinstellen(String id,
          {String? modus,
          int? Function()? neuProTag,
          int? Function()? wiederholungProTag,
          String? Function()? uebungLimits}) =>
      (_db.update(_db.decks)..where((t) => t.id.equals(id))).write(
        DecksCompanion(
          modus: modus == null ? const Value.absent() : Value(modus),
          neuProTag:
              neuProTag == null ? const Value.absent() : Value(neuProTag()),
          wiederholungProTag: wiederholungProTag == null
              ? const Value.absent()
              : Value(wiederholungProTag()),
          uebungLimits: uebungLimits == null
              ? const Value.absent()
              : Value(uebungLimits()),
          standAmMs: Value(DateTime.now().millisecondsSinceEpoch),
        ),
      );

  /// Löscht ein Deck: seine Wörter verlassen es (ihr Fortschritt bleibt),
  /// seine Subdecks rücken eine Ebene nach oben.
  Future<void> deckLoeschen(String id) async {
    final weg = await deck(id);
    if (weg == null) {
      // Lektion/Teil ohne Zeile: nur das Löschen festhalten (X.4b).
      if (istStandardDeckId(id)) {
        await _db.mitgliedschaftMerken(artListe, id, drin: false);
      }
      return;
    }
    await _db.transaction(() async {
      await (_db.update(_db.decks)..where((t) => t.elternId.equals(id))).write(
        DecksCompanion(
          elternId: Value(weg.elternId),
          standAmMs: Value(DateTime.now().millisecondsSinceEpoch),
        ),
      );
      await (_db.delete(_db.deckWoerter)..where((t) => t.deckId.equals(id)))
          .go();
      await (_db.delete(_db.decks)..where((t) => t.id.equals(id))).go();
      await _db.mitgliedschaftMerken(artListe, id, drin: false);
    });
  }

  // ── Wort ↔ Deck ───────────────────────────────────────────────────────────

  Stream<List<DeckWoerterData>> zuordnungenBeobachten() =>
      (_db.select(_db.deckWoerter)
            ..orderBy([
              (t) => OrderingTerm.asc(t.hinzuMs),
              (t) => OrderingTerm.asc(t.rowId), // gleiche Millisekunde ⇒ Einfügefolge
            ]))
          .watch();

  /// Wörter eines Decks, in der Reihenfolge der Aufnahme.
  Stream<List<String>> deckWoerterBeobachten(String deckId) =>
      (_db.select(_db.deckWoerter)
            ..where((t) => t.deckId.equals(deckId))
            ..orderBy([
              (t) => OrderingTerm.asc(t.hinzuMs),
              (t) => OrderingTerm.asc(t.rowId), // gleiche Millisekunde ⇒ Einfügefolge
            ]))
          .watch()
          .map((z) => [for (final e in z) e.wortId]);

  Future<Set<String>> deckIdsVonWort(String wortId) async => {
        for (final z in await (_db.select(_db.deckWoerter)
              ..where((t) => t.wortId.equals(wortId)))
            .get())
          z.deckId,
      };

  /// Nimmt [wortId] in das Deck auf ([drin] wahr) oder entfernt es daraus.
  /// Der Fortschritt des Worts bleibt in beiden Fällen unberührt.
  Future<void> wortSetzen(String deckId, String wortId, bool drin) async {
    if (drin) {
      await _db.into(_db.deckWoerter).insert(
            DeckWoerterCompanion.insert(
              deckId: deckId,
              wortId: wortId,
              hinzuMs: Value(DateTime.now().millisecondsSinceEpoch),
            ),
            mode: InsertMode.insertOrIgnore,
          );
    } else {
      await (_db.delete(_db.deckWoerter)
            ..where((t) => t.deckId.equals(deckId) & t.wortId.equals(wortId)))
          .go();
    }
    await _db.mitgliedschaftMerken(artListenwort, deckId,
        wort: wortId, drin: drin);
  }

  // ── «Im Leitner» ──────────────────────────────────────────────────────────

  /// Wirklicher Modus jedes Decks (Subdecks mit «erben» folgen dem Deck
  /// darüber — Lukas 2026-11-22).
  static Map<String, String> modi(Iterable<Deck> decks) =>
      effektiveDeckModi(decks,
          id: (d) => d.id, eltern: (d) => d.elternId, modus: (d) => d.modus);

  JoinedSelectStatement<HasResultSet, dynamic> get _zuordnungMitDeck =>
      _db.select(_db.deckWoerter).join([
        innerJoin(_db.decks, _db.decks.id.equalsExp(_db.deckWoerter.deckId)),
      ])
        ..orderBy([
          OrderingTerm.asc(_db.deckWoerter.hinzuMs),
          OrderingTerm.asc(_db.deckWoerter.rowId),
        ]);

  /// Alle Wörter in Decks mit Wiederholung, jedes einmal, in der Reihenfolge
  /// der Aufnahme. Der Modus wird über den Baum bestimmt (nicht in SQL):
  /// ein Subdeck mit «erben» unter einem Deck mit Wiederholung zählt mit.
  /// Die Abfrage hängt an Decks UND Zuordnungen ⇒ jede Änderung an einem
  /// Modus löst sie neu aus.
  Stream<List<String>> imLeitnerBeobachten() =>
      _zuordnungMitDeck.watch().asyncMap((z) async {
        final m = modi(await decks());
        return {
          for (final r in z)
            if (m[r.readTable(_db.deckWoerter).deckId] == deckModusWiederholen)
              r.readTable(_db.deckWoerter).wortId,
        }.toList();
      });

  Future<bool> istImLeitner(String wortId) async {
    final m = modi(await decks());
    return (await (_db.select(_db.deckWoerter)
              ..where((t) => t.wortId.equals(wortId)))
            .get())
        .any((z) => m[z.deckId] == deckModusWiederholen);
  }

  /// Leitner-Knopf «rein»: ins Standard-Deck.
  Future<void> aufnehmen(String wortId) async {
    final ziel = await standardDeck();
    await wortSetzen(ziel.id, wortId, true);
  }

  /// Leitner-Knopf «raus»: aus JEDEM Deck mit Wiederholung — danach ist das
  /// Wort nicht mehr im Leitner. Notizbuch-Decks behalten es.
  Future<void> entfernen(String wortId) async {
    final m = modi(await decks());
    final treffer = await (_db.select(_db.deckWoerter)
          ..where((t) => t.wortId.equals(wortId)))
        .get();
    for (final z in treffer) {
      if (m[z.deckId] == deckModusWiederholen) {
        await wortSetzen(z.deckId, wortId, false);
      }
    }
  }

  // ── Fortschritt «Wort × Übung» ────────────────────────────────────────────

  Stream<Map<String, LeitnerStand>> fortschrittBeobachten(String uebung) =>
      (_db.select(_db.leitnerFortschritt)
            ..where((t) => t.uebung.equals(uebung)))
          .watch()
          .map((z) => {for (final e in z) e.wortId: _stand(e)});

  /// Der Stand ALLER Übungen (ohne «Bedeutung») — Schlüssel `uebung|wortId`.
  Stream<Map<String, LeitnerStand>> uebungsStaendeBeobachten() =>
      (_db.select(_db.leitnerFortschritt)
            ..where((t) => t.uebung.equals(uebungBedeutung).not()))
          .watch()
          .map((z) => {for (final e in z) '${e.uebung}|${e.wortId}': _stand(e)});

  /// Alle Karten mit Fortschritt in irgendeiner Übung.
  Future<Set<String>> geuebteKarten() async => {
        for (final z in await _db.select(_db.leitnerFortschritt).get())
          z.wortId,
      };

  Future<LeitnerStand?> fortschritt(String wortId, String uebung) async {
    final z = await (_db.select(_db.leitnerFortschritt)
          ..where((t) => t.wortId.equals(wortId) & t.uebung.equals(uebung)))
        .getSingleOrNull();
    return z == null ? null : _stand(z);
  }

  /// Legt den Stand eines Worts in einer Übung ab (anlegen oder ersetzen).
  Future<void> fortschrittSetzen(String uebung, LeitnerStand stand) =>
      _db.into(_db.leitnerFortschritt).insertOnConflictUpdate(
            LeitnerFortschrittCompanion.insert(
              wortId: stand.wortId,
              uebung: uebung,
              fach: Value(stand.fach),
              naechsteWiederholung: Value(stand.naechsteWiederholung),
              letzteWiederholung: Value(stand.letzteWiederholung),
              ersteWiederholung: Value(stand.ersteWiederholung),
            ),
          );

  /// Ergebnis einer Wiederholung (Regeln: leitner_regeln.dart): gewusst ⇒ ein
  /// Fach weiter, aus dem 7. Fach ⇒ gelernt; nicht gewusst ⇒ Fach 1.
  Future<LeitnerStand> bewerten(String wortId, String uebung,
      {required bool gewusst, DateTime? jetzt}) async {
    final zeit = jetzt ?? DateTime.now();
    final bisher = await fortschritt(wortId, uebung);
    final neu = gewusst
        ? nachRichtig(wortId, bisher, zeit)
        : nachFalsch(wortId, zeit, stand: bisher);
    await fortschrittSetzen(uebung, neu);
    return neu;
  }

  /// Von Hand zurück in Fach 1 (auch ein gelerntes Wort) — «wieder lernen».
  Future<void> zuruecklegen(String wortId, String uebung,
          {DateTime? jetzt}) async =>
      fortschrittSetzen(
          uebung,
          nachFalsch(wortId, jetzt ?? DateTime.now(),
              stand: await fortschritt(wortId, uebung)));
}
