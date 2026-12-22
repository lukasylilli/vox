// FILE: lib/features/wortschatz/data/wortschatz_filter.dart
// PHASE: فاز F.2 (Lukas, 2026-10-14) — eigene Filterseite für «Alle Wörter»
// PURPOSE: EINE Quelle für Filter + Zeilen von «Alle Wörter» — die Liste UND
//          die Filterseite (Zähler «N Wörter anzeigen», Zahl je Knopf) rechnen
//          mit denselben Funktionen, damit die Zahl auf dem Knopf immer genau
//          der Liste entspricht.
//            · [WortschatzFilter] — gewählte Werte je Bereich (Drawer).
//              Innerhalb eines Bereichs «oder», zwischen Bereichen «und».
//            · [WortschatzBasis] — beide Quellen NACH der Suche (alte Wörter
//              aus drift + Karten aus assets/vocab/), einmal berechnet.
//            · [wortschatzZeilen] — gefiltert + geordnet (such_rang.dart).
//            · [wortschatzAnzahl] / [wortschatzAnzahlMit] — nur zählen.
//          Bücher (nur fertige VOX-Bücher, assets/buecher/buecher.json) und
//          eigene Kategorien des Nutzers (F.4) sind Gruppen mit Mitgliedschaft
//          ([WortschatzZugehoerigkeit]). Neue Bereiche (Berufe, … — F.6)
//          kommen als weiterer [FilterBereich] hinzu; die Logik bleibt hier.
//
// Rein (ohne Flutter) — test/wortschatz_filter_test.dart.
import '../../../core/models/word_model.dart';
import '../../../core/wort/altwort_formen.dart';
import '../../../core/wort/wort_form.dart';
import '../../vokabular/data/vokab_schema.dart'
    show vokabAnstoessigStufen, vokabBerufe, vokabZeitlichWerte;
import '../../vokabular/data/vokab_index.dart' show vokabIstUebersicht, vokabUebersichtMehrdeutig;
import 'altwort_karte.dart';
import 'such_rang.dart';

/// Die Drawer der Filterseite (Reihenfolge = Reihenfolge auf der Seite).
/// buch/kategorie haben Werte, die erst zur Laufzeit feststehen
/// ([WortschatzZugehoerigkeit]); niveau/wortart sind fest.
/// beruf/anstoessig/zeitlich (F.6) lesen die Einordnung der Karte (Prompt-
/// Regel 17, vokab_schema.dart) — alte Wörter haben keine und fallen dort
/// heraus.
/// bedeutung (Lukas 2026-11-15): «کلمه‌های چندمعنی» — Übersicht «الف» und
/// alle Bedeutungskarten einer Familie (Vier Fälle, vokab_index.dart).
/// praefix (Lukas 2026-12-07): «Verben mit Präfix» — trennbar · untrennbar ·
/// Doppelformen (gleiches Verb, je nach Bedeutung trennbar oder untrennbar).
enum FilterBereich {
  buch, wortart, niveau, bedeutung, praefix, beruf, anstoessig, zeitlich,
  kategorie
}

/// Schlüssel im gespeicherten JSON je Bereich.
const _jsonSchluessel = {
  FilterBereich.buch: 'buecher',
  FilterBereich.wortart: 'wortarten',
  FilterBereich.niveau: 'niveaus',
  FilterBereich.bedeutung: 'bedeutungen',
  FilterBereich.praefix: 'praefix',
  FilterBereich.beruf: 'berufe',
  FilterBereich.anstoessig: 'anstoessig',
  FilterBereich.zeitlich: 'zeitlich',
  FilterBereich.kategorie: 'kategorien',
};

/// Bereiche, die nur Karten kennen — alte Wörter (drift) fallen bei jedem
/// dieser Filter heraus: Einordnung (F.6) und Mehrdeutigkeit.
const _einordnungsBereiche = {
  FilterBereich.bedeutung,
  FilterBereich.praefix,
  FilterBereich.beruf,
  FilterBereich.anstoessig,
  FilterBereich.zeitlich,
};

/// Gültige Niveau-Werte (klein, wie `GermanLevel.name`).
const wortschatzNiveaus = ['a1', 'a2', 'b1', 'b2', 'c1', 'c2'];

/// Werte des Bereichs [FilterBereich.bedeutung] (heute nur einer).
const wortschatzMehrdeutig = 'mehrdeutig';
const wortschatzBedeutungWerte = [wortschatzMehrdeutig];

/// Gehört der Index-Eintrag zu einem Wort mit mehreren Bedeutungen? Die
/// Übersicht «الف» mit mindestens zwei echten Bedeutungen oder eine
/// Bedeutungskarte mit `homograph_nr` (gesetzt nur von vokab_index.dart —
/// eine Quelle, keine Vermutung). Mitglieder einer Mutterkarte, die nur
/// Familie sind (Präpositionskarten, andere Wortarten), zählen nicht
/// (Prinzip 9, Lukas 2026-12-06).
bool wortschatzIstMehrdeutig(Map<String, dynamic> k) => vokabIstUebersicht(k)
    ? vokabUebersichtMehrdeutig(k)
    : k['homograph_nr'] != null;

/// Werte des Bereichs [FilterBereich.praefix] (Lukas 2026-12-07), in dieser
/// Reihenfolge auf der Filterseite und als Subdecks im Leitner.
const wortschatzTrennbar = 'trennbar';
const wortschatzUntrennbar = 'untrennbar';
const wortschatzDoppelform = 'doppelform';
const wortschatzPraefixWerte = [
  wortschatzTrennbar, wortschatzUntrennbar, wortschatzDoppelform,
];

/// In welchen Gruppen von «Verben mit Präfix» liegt der Index-Eintrag? Nur
/// aus Feldern, die vokab_index.dart aus den Karten rechnet (`praefix_art`,
/// `praefix_arten` der Mutterkarte, `doppelform`) — eine Quelle für Filter
/// UND Standard-Decks; eine Karte kann in zwei Gruppen sein (Antwort Lukas:
/// umgehen⁴ in «untrennbar» UND «Doppelformen»).
Set<String> wortschatzPraefixGruppen(Map<String, dynamic> k) => {
      if (k['praefix_art'] case final String a) a,
      for (final a in (k['praefix_arten'] as List?) ?? const [])
        if (a is String) a,
      if (k['doppelform'] == true) wortschatzDoppelform,
    };

/// Eine Gruppe mit fester Mitgliedschaft — ein VOX-Buch oder eine eigene
/// Kategorie des Nutzers. [altWoerter] = ids alter Wörter (drift),
/// [karten] = ids der Karten (assets/vocab/).
class FilterGruppe {
  const FilterGruppe({
    required this.id,
    required this.name,
    this.altWoerter = const {},
    this.karten = const {},
  });
  final String id;
  final String name;
  final Set<int> altWoerter;
  final Set<String> karten;
}

/// Bücher und eigene Kategorien, wie sie gerade sind (F.4).
class WortschatzZugehoerigkeit {
  const WortschatzZugehoerigkeit({
    this.buecher = const [],
    this.kategorien = const [],
  });
  final List<FilterGruppe> buecher;
  final List<FilterGruppe> kategorien;

  static const leer = WortschatzZugehoerigkeit();

  List<FilterGruppe> gruppen(FilterBereich b) => switch (b) {
        FilterBereich.buch => buecher,
        FilterBereich.kategorie => kategorien,
        _ => const [],
      };

  FilterGruppe? gruppe(FilterBereich b, String id) {
    for (final g in gruppen(b)) {
      if (g.id == id) return g;
    }
    return null;
  }
}

/// Bereiche mit Gruppen (Mitgliedschaft statt Eigenschaft des Worts).
const _gruppenBereiche = {FilterBereich.buch, FilterBereich.kategorie};

class WortschatzFilter {
  const WortschatzFilter._(this._werte);

  WortschatzFilter({
    Set<String> niveaus = const {},
    Set<String> wortarten = const {},
    Set<String> buecher = const {},
    Set<String> kategorien = const {},
    Set<String> berufe = const {},
    Set<String> anstoessig = const {},
    Set<String> zeitlich = const {},
    Set<String> bedeutungen = const {},
    Set<String> praefix = const {},
  }) : _werte = {
          for (final e in {
            FilterBereich.buch: buecher,
            FilterBereich.wortart: wortarten,
            FilterBereich.niveau: niveaus,
            FilterBereich.bedeutung: bedeutungen,
            FilterBereich.praefix: praefix,
            FilterBereich.beruf: berufe,
            FilterBereich.anstoessig: anstoessig,
            FilterBereich.zeitlich: zeitlich,
            FilterBereich.kategorie: kategorien,
          }.entries)
            if (e.value.isNotEmpty) e.key: Set.unmodifiable(e.value),
        };

  /// Nur nicht-leere Bereiche stehen drin.
  final Map<FilterBereich, Set<String>> _werte;

  static const leer = WortschatzFilter._({});

  Set<String> werte(FilterBereich b) => _werte[b] ?? const {};
  Set<String> get niveaus => werte(FilterBereich.niveau);
  Set<String> get wortarten => werte(FilterBereich.wortart);
  Set<String> get buecher => werte(FilterBereich.buch);
  Set<String> get kategorien => werte(FilterBereich.kategorie);
  Set<String> get berufe => werte(FilterBereich.beruf);
  Set<String> get anstoessig => werte(FilterBereich.anstoessig);
  Set<String> get zeitlich => werte(FilterBereich.zeitlich);
  Set<String> get bedeutungen => werte(FilterBereich.bedeutung);
  Set<String> get praefix => werte(FilterBereich.praefix);

  bool get istLeer => _werte.isEmpty;
  int get anzahlAktiv =>
      _werte.values.fold(0, (summe, s) => summe + s.length);

  /// Kopie, in der Bereich [b] genau [neu] enthält.
  WortschatzFilter mitBereich(FilterBereich b, Set<String> neu) {
    final m = {..._werte};
    if (neu.isEmpty) {
      m.remove(b);
    } else {
      m[b] = Set.unmodifiable(neu);
    }
    return WortschatzFilter._(m);
  }

  /// Wert [wert] in Bereich [b] an/aus.
  WortschatzFilter umschalten(FilterBereich b, String wert) {
    final s = {...werte(b)};
    s.contains(wert) ? s.remove(wert) : s.add(wert);
    return mitBereich(b, s);
  }

  /// Ohne Buch-/Kategorie-Werte, die es (nicht mehr) gibt — z. B. eine
  /// gelöschte Kategorie. Gespeichert bleibt der Wert; er wirkt nur nicht
  /// und erscheint nicht als Chip.
  WortschatzFilter bereinigt(WortschatzZugehoerigkeit z) {
    var f = this;
    for (final b in _gruppenBereiche) {
      final bekannt = {for (final g in z.gruppen(b)) g.id};
      final w = werte(b);
      if (w.any((x) => !bekannt.contains(x))) {
        f = f.mitBereich(b, w.where(bekannt.contains).toSet());
      }
    }
    return f;
  }

  Map<String, dynamic> toJson() => {
        for (final b in FilterBereich.values)
          _jsonSchluessel[b]!: werte(b).toList()..sort(),
      };

  /// Unbekannte Niveaus/Wortarten (z. B. aus einer älteren App-Version)
  /// fallen weg; Bücher/Kategorien prüft erst [bereinigt].
  factory WortschatzFilter.fromJson(Map<String, dynamic> json) {
    Set<String> lies(String k, [Set<String>? erlaubt]) => {
          for (final v in (json[k] as List?) ?? const [])
            if (v is String && v.isNotEmpty && (erlaubt?.contains(v) ?? true))
              v,
        };
    return WortschatzFilter(
      niveaus: lies('niveaus', wortschatzNiveaus.toSet()),
      wortarten: lies('wortarten', {for (final t in WordType.values) t.name}),
      buecher: lies('buecher'),
      kategorien: lies('kategorien'),
      berufe: lies('berufe', vokabBerufe.toSet()),
      anstoessig: lies('anstoessig', vokabAnstoessigStufen.toSet()),
      zeitlich: lies('zeitlich', vokabZeitlichWerte.toSet()),
      bedeutungen: lies('bedeutungen', wortschatzBedeutungWerte.toSet()),
      praefix: lies('praefix', wortschatzPraefixWerte.toSet()),
    );
  }

  // ── Passt ein Eintrag? ─── (Filter vorher mit [bereinigt] säubern) ───────

  /// Gruppen eines Bereichs, in denen ein Eintrag sein muss (eine genügt).
  List<FilterGruppe> _gewaehlteGruppen(
          FilterBereich b, WortschatzZugehoerigkeit z) =>
      [
        for (final id in werte(b)) ?z.gruppe(b, id),
      ];

  /// Prüffunktion für alte Wörter (drift).
  bool Function(WordModel) wortPruefer(WortschatzZugehoerigkeit z) {
    final buecherG = _gewaehlteGruppen(FilterBereich.buch, z);
    final katG = _gewaehlteGruppen(FilterBereich.kategorie, z);
    final niv = niveaus, art = wortarten;
    // Alte Wörter haben keine Einordnung (Regel 17) ⇒ bei einem dieser
    // Filter nie dabei.
    final mitEinordnung = _einordnungsBereiche.any((b) => werte(b).isNotEmpty);
    return (w) =>
        !mitEinordnung &&
        (niv.isEmpty || (w.level != null && niv.contains(w.level!.name))) &&
        (art.isEmpty || art.contains(w.wordType.name)) &&
        (buecherG.isEmpty || buecherG.any((g) => g.altWoerter.contains(w.id))) &&
        (katG.isEmpty || katG.any((g) => g.altWoerter.contains(w.id)));
  }

  /// Prüffunktion für Karten bzw. Index-Einträge (assets/vocab/). Wortart
  /// über dieselbe Tabelle wie die Paarung (altwortTypZuWortart). Mengen
  /// werden nur EINMAL gebaut (Zählen über ~26.000 Karten).
  bool Function(Map<String, dynamic>) kartenPruefer(
      [WortschatzZugehoerigkeit z = WortschatzZugehoerigkeit.leer]) {
    final erlaubt = {
      for (final t in wortarten) ...?altwortTypZuWortart[t],
    };
    final buchKarten = {
      for (final g in _gewaehlteGruppen(FilterBereich.buch, z)) ...g.karten,
    };
    final katKarten = {
      for (final g in _gewaehlteGruppen(FilterBereich.kategorie, z))
        ...g.karten,
    };
    final mitBuch = buecher.isNotEmpty, mitKat = kategorien.isNotEmpty;
    final niv = niveaus, mitArt = wortarten.isNotEmpty;
    final ber = berufe, ans = anstoessig, zeit = zeitlich;
    final nurMehrdeutig = bedeutungen.contains(wortschatzMehrdeutig);
    final pra = praefix;
    return (k) {
      if (nurMehrdeutig && !wortschatzIstMehrdeutig(k)) return false;
      if (pra.isNotEmpty && !wortschatzPraefixGruppen(k).any(pra.contains)) {
        return false;
      }
      if (niv.isNotEmpty &&
          !niv.contains((k['niveau'] as String? ?? '').toLowerCase())) {
        return false;
      }
      if (mitArt && !erlaubt.contains(k['wortart'])) return false;
      final id = k['id'] as String? ?? '';
      if (mitBuch && !buchKarten.contains(id)) return false;
      if (mitKat && !katKarten.contains(id)) return false;
      if (ber.isNotEmpty) {
        final kb = k['berufe'];
        if (kb is! List || !kb.any(ber.contains)) return false;
      }
      if (ans.isNotEmpty) {
        final a = k['anstoessig'];
        if (a is! Map || !ans.contains(a['stufe'])) return false;
      }
      if (zeit.isNotEmpty && !zeit.contains(k['zeitlich'])) return false;
      return true;
    };
  }

  bool wortPasst(WordModel w,
          [WortschatzZugehoerigkeit z = WortschatzZugehoerigkeit.leer]) =>
      wortPruefer(z)(w);

  bool kartePasst(Map<String, dynamic> k,
          [WortschatzZugehoerigkeit z = WortschatzZugehoerigkeit.leer]) =>
      kartenPruefer(z)(k);
}

/// Beide Quellen nach der Suche — einmal berechnen, oft filtern/zählen.
class WortschatzBasis {
  WortschatzBasis._(
      this.woerter, this.karten, this._altForm, this.query, this.zugehoerigkeit);

  /// Alte Wörter, die zur Suche passen (alle, wenn keine Suche).
  final List<WordModel> woerter;

  /// Karten, die zur Suche passen (vom Aufrufer, z. B. vokabSucheProvider).
  final List<Map<String, dynamic>> karten;

  /// Ids alter Wörter, deren gebeugte Form gesucht wurde.
  final Set<int> _altForm;

  /// Suche (klein, getrimmt; leer = keine).
  final String query;

  /// Bücher und eigene Kategorien (für die Drawer buch/kategorie).
  final WortschatzZugehoerigkeit zugehoerigkeit;

  bool altIstForm(WordModel w) => _altForm.contains(w.id);

  /// Alle Einträge ohne Suche in der Reihenfolge der Liste (alphabetisch,
  /// Artikel zählt nicht; Gleiche in Index-Reihenfolge) — EINMAL sortiert,
  /// danach wird nur noch gefiltert (Tempo, Lukas 2026-12-22).
  late final List<SuchTreffer<Object>> _sortiert = () {
    final alle = <Object>[...woerter, ...karten];
    final paare = [
      for (var i = 0; i < alle.length; i++)
        (i, SuchTreffer<Object>(
          wert: alle[i],
          lemma: altwortLemma(_wortVon(alle[i])),
          rang: SuchRang.genau,
        )),
    ]..sort((a, b) {
        final c = a.$2.lemma.compareTo(b.$2.lemma);
        return c != 0 ? c : a.$1.compareTo(b.$1);
      });
    return [for (final p in paare) p.$2];
  }();
}

/// [alleWoerter] = alle alten Wörter; [kartenTreffer] = Karten, die schon zur
/// Suche passen (ohne Suche: alle). Alte Wörter werden hier gesucht — über
/// Wort, FA/EN und gebeugte Formen («empfahl» ⇒ empfehlen, 2026-09-30).
WortschatzBasis wortschatzBasis({
  required List<WordModel> alleWoerter,
  required List<Map<String, dynamic>> kartenTreffer,
  required String query,
  WortschatzZugehoerigkeit zugehoerigkeit = WortschatzZugehoerigkeit.leer,
}) {
  final q = query.toLowerCase().trim();
  if (q.isEmpty) {
    return WortschatzBasis._(
        alleWoerter, kartenTreffer, const {}, '', zugehoerigkeit);
  }
  final formSchluessel = wortSchluessel(q);
  final altForm = <int>{};
  final woerter = <WordModel>[];
  for (final w in alleWoerter) {
    final istForm = formSchluessel.isNotEmpty &&
        altwortFormen(
          wortart: w.wordType.name,
          german: w.german,
          plural: w.plural,
          conjugationJson: w.conjugationJson,
        ).contains(formSchluessel);
    if (istForm) altForm.add(w.id);
    if (istForm ||
        w.german.toLowerCase().contains(q) ||
        w.meaningFa.contains(q) ||
        (w.meaningEn?.toLowerCase().contains(q) ?? false)) {
      woerter.add(w);
    }
  }
  return WortschatzBasis._(woerter, kartenTreffer, altForm, q, zugehoerigkeit);
}

/// Zeilen von «Alle Wörter»: gefiltert; ohne Suche alphabetisch (Artikel
/// zählt nicht), mit Suche nach Nähe (such_rang.dart, F.1). [formIds] = ids
/// der Karten, deren gebeugte Form gesucht wurde.
List<SuchTreffer<Object>> wortschatzZeilen(
  WortschatzBasis basis,
  WortschatzFilter filter, {
  Set<String> formIds = const {},
  Map<String, Map<String, dynamic>> karteNachId = const {},
}) =>
    bedeutungenGruppieren(
        _wortschatzZeilenRoh(basis, filter, formIds: formIds), karteNachId,
        nur: _nurAusBuch(filter, basis.zugehoerigkeit));

/// Mit Buch-Filter kommen von einer Familie nur die Mutterkarte und die
/// Karten des Buchs — nie mehr (Lukas 2026-12-06: «in jedem Deck nur
/// Mutterkarte + die zum Deck gehörenden Karten»; bekräftigt 2026-12-22).
bool Function(Map<String, dynamic>)? _nurAusBuch(
    WortschatzFilter filter, WortschatzZugehoerigkeit z) {
  final buecher = filter.bereinigt(z).buecher;
  return buecher.isEmpty
      ? null
      : WortschatzFilter(buecher: buecher).kartenPruefer(z);
}

/// Vier Fälle (Entwurf Lukas 2026-11-15): erscheint die Übersicht «الف» ODER
/// eine ihrer Bedeutungskarten, steht an dieser Stelle zuerst «الف», direkt
/// darunter alle Bedeutungskarten «ب/ج …» in ihrer Reihenfolge — jede Karte
/// nur einmal. [karteNachId] = alle Index-Einträge (leer ⇒ unverändert).
/// [nur] schränkt die Bedeutungskarten ein (Buch-Filter).
List<SuchTreffer<Object>> bedeutungenGruppieren(
  List<SuchTreffer<Object>> zeilen,
  Map<String, Map<String, dynamic>> karteNachId, {
  bool Function(Map<String, dynamic>)? nur,
}) {
  if (karteNachId.isEmpty) return zeilen;
  final gezeigt = <String>{};
  final aus = <SuchTreffer<Object>>[];
  for (final z in zeilen) {
    final e = z.wert;
    if (e is! Map<String, dynamic>) {
      aus.add(z);
      continue;
    }
    final id = e['id'] as String? ?? '';
    if (gezeigt.contains(id)) continue;
    final uebersicht = vokabIstUebersicht(e)
        ? e
        : karteNachId[e['uebersicht_id'] as String? ?? ''];
    if (uebersicht == null) {
      gezeigt.add(id);
      aus.add(z);
      continue;
    }
    for (final k in <Map<String, dynamic>?>[
      uebersicht,
      for (final gid in (uebersicht['bedeutungen_ids'] as List?) ?? const [])
        karteNachId[gid],
    ]) {
      if (k == null) continue;
      if (nur != null && !identical(k, uebersicht) && !nur(k)) continue;
      if (!gezeigt.add(k['id'] as String? ?? '')) continue;
      aus.add(SuchTreffer<Object>(wert: k, lemma: z.lemma, rang: z.rang));
    }
  }
  return aus;
}

List<SuchTreffer<Object>> _wortschatzZeilenRoh(
  WortschatzBasis basis,
  WortschatzFilter filter, {
  Set<String> formIds = const {},
}) {
  final z = basis.zugehoerigkeit;
  final f = filter.bereinigt(z);
  final passt = f.kartenPruefer(z);
  final wortOk = f.wortPruefer(z);
  if (basis.query.isEmpty) {
    return [
      for (final t in basis._sortiert)
        if (t.wert is WordModel
            ? wortOk(t.wert as WordModel)
            : passt(t.wert as Map<String, dynamic>))
          t,
    ];
  }
  final eintraege = <Object>[
    for (final w in basis.woerter)
      if (wortOk(w)) w,
    for (final k in basis.karten)
      if (passt(k)) k,
  ];
  return suchTrefferOrdnen<Object>(
    eintraege,
    query: basis.query,
    wort: _wortVon,
    istForm: (e) => e is WordModel
        ? basis.altIstForm(e)
        : formIds.contains((e as Map<String, dynamic>)['id'] as String? ?? ''),
  );
}

/// Anzahl der Zeilen mit [filter] (ohne Ordnen).
int wortschatzAnzahl(WortschatzBasis basis, WortschatzFilter filter) {
  final z = basis.zugehoerigkeit;
  final f = filter.bereinigt(z);
  final wortOk = f.wortPruefer(z);
  final passt = f.kartenPruefer(z);
  var n = 0;
  for (final w in basis.woerter) {
    if (wortOk(w)) n++;
  }
  for (final k in basis.karten) {
    if (passt(k)) n++;
  }
  return n;
}

/// Zahl je Knopf (F.2b): wie viele Zeilen es gäbe, wenn in Bereich [b] NUR
/// [wert] gewählt wäre — die anderen Bereiche bleiben, wie sie sind.
int wortschatzAnzahlMit(WortschatzBasis basis, WortschatzFilter filter,
        FilterBereich b, String wert) =>
    wortschatzAnzahl(basis, filter.mitBereich(b, {wert}));

/// Dasselbe für ALLE Werte eines Bereichs in einem Durchgang — die Filter-
/// seite zeigt ~60 Knöpfe, je Knopf alle Karten zu zählen dauerte auf dem
/// Handy Sekunden. Fehlende Werte = 0. Wächter: gleiche Zahlen wie
/// [wortschatzAnzahlMit] (test/wortschatz_filter_test.dart).
Map<String, int> wortschatzAnzahlJeWert(
    WortschatzBasis basis, WortschatzFilter filter, FilterBereich b) {
  final z = basis.zugehoerigkeit;
  final f = filter.mitBereich(b, const {}).bereinigt(z);
  final passt = f.kartenPruefer(z);
  final wortOk = f.wortPruefer(z);
  final n = <String, int>{};
  void dazu(String wert) => n[wert] = (n[wert] ?? 0) + 1;

  if (_gruppenBereiche.contains(b)) {
    final gruppenKarte = <String, List<String>>{};
    final gruppenAlt = <int, List<String>>{};
    for (final g in z.gruppen(b)) {
      for (final k in g.karten) {
        (gruppenKarte[k] ??= []).add(g.id);
      }
      for (final w in g.altWoerter) {
        (gruppenAlt[w] ??= []).add(g.id);
      }
    }
    for (final w in basis.woerter) {
      final g = gruppenAlt[w.id];
      if (g != null && wortOk(w)) g.forEach(dazu);
    }
    for (final k in basis.karten) {
      final g = gruppenKarte[k['id']];
      if (g != null && passt(k)) g.forEach(dazu);
    }
    return n;
  }

  if (!_einordnungsBereiche.contains(b)) {
    for (final w in basis.woerter) {
      if (!wortOk(w)) continue;
      final wert =
          b == FilterBereich.niveau ? w.level?.name : w.wordType.name;
      if (wert != null) dazu(wert);
    }
  }
  final typen = <String, List<String>>{};
  if (b == FilterBereich.wortart) {
    for (final e in altwortTypZuWortart.entries) {
      for (final art in e.value) {
        (typen[art] ??= []).add(e.key);
      }
    }
  }
  for (final k in basis.karten) {
    if (!passt(k)) continue;
    switch (b) {
      case FilterBereich.niveau:
        dazu((k['niveau'] as String? ?? '').toLowerCase());
      case FilterBereich.wortart:
        typen[k['wortart']]?.forEach(dazu);
      case FilterBereich.bedeutung:
        if (wortschatzIstMehrdeutig(k)) dazu(wortschatzMehrdeutig);
      case FilterBereich.praefix:
        wortschatzPraefixGruppen(k).forEach(dazu);
      case FilterBereich.beruf:
        if (k['berufe'] case final List<dynamic> l) {
          l.whereType<String>().toSet().forEach(dazu);
        }
      case FilterBereich.anstoessig:
        if (k['anstoessig'] case {'stufe': final String s}) dazu(s);
      case FilterBereich.zeitlich:
        if (k['zeitlich'] case final String s) dazu(s);
      case FilterBereich.buch || FilterBereich.kategorie:
        break; // oben
    }
  }
  return n;
}

String _wortVon(Object e) => e is WordModel
    ? e.german
    : ((e as Map<String, dynamic>)['wort'] as String? ?? '');
