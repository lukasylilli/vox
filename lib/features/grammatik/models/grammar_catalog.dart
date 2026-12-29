// FILE: lib/features/grammatik/models/grammar_catalog.dart
// PURPOSE: Master-Katalog des Grammatik-Bereichs (Stufe G1, GRAMMATIK_MAP.md).
//          EIN Katalog = Quelle der Wahrheit; die Ansichten (Thema/Niveau/
//          Lektionen/Satzglieder/A–Z) sind nur verschiedene Ordnerbäume
//          davon (grammatik_ordner.dart).
//          Neuer Inhalt = 1 Eintrag in assets/data/grammatik_katalog.json.
import 'package:flutter/material.dart';

import 'grammatik_lektion.dart';

@immutable
class KatalogThema {
  const KatalogThema({
    required this.id,
    required this.de,
    required this.fa,
    required this.en,
  });

  factory KatalogThema.fromJson(Map<String, dynamic> j) => KatalogThema(
        id: j['id'] as String,
        de: j['de'] as String,
        fa: j['fa'] as String,
        en: j['en'] as String? ?? '',
      );

  final String id;
  final String de;
  final String fa;
  final String en;

  IconData get icon => switch (id) {
        'verben'           => Icons.bolt_rounded,
        'tempus'           => Icons.schedule_rounded,
        'passiv'           => Icons.sync_alt_rounded,
        'konjunktiv'       => Icons.auto_awesome_rounded,
        'verbergaenzungen' => Icons.link_rounded,
        'ergaenzungssaetze'=> Icons.playlist_add_rounded,
        'nomen'            => Icons.text_fields_rounded,
        'artikel'          => Icons.font_download_rounded,
        'adjektive'        => Icons.palette_rounded,
        'adverbien'        => Icons.place_rounded,
        'pronomen'         => Icons.person_rounded,
        'praepositionen'   => Icons.swap_horiz_rounded,
        'satzlehre'        => Icons.view_list_rounded,
        'nebensaetze'      => Icons.account_tree_rounded,
        'wendungen'        => Icons.format_quote_rounded,
        _                  => Icons.menu_book_rounded,
      };

  Color get color => switch (id) {
        'verben'           => const Color(0xFF1565C0),
        'tempus'           => const Color(0xFF37474F),
        'passiv'           => const Color(0xFF880E4F),
        'konjunktiv'       => const Color(0xFF6A1B9A),
        'verbergaenzungen' => const Color(0xFF2E7D32),
        'ergaenzungssaetze'=> const Color(0xFFE65100),
        'nomen'            => const Color(0xFF00695C),
        'artikel'          => const Color(0xFF0277BD),
        'adjektive'        => const Color(0xFFAD1457),
        'adverbien'        => const Color(0xFF558B2F),
        'pronomen'         => const Color(0xFF4527A0),
        'praepositionen'   => const Color(0xFF00838F),
        'satzlehre'        => const Color(0xFF4E342E),
        'nebensaetze'      => const Color(0xFF283593),
        'wendungen'        => const Color(0xFF4A148C),
        _                  => const Color(0xFF546E7A),
      };
}

@immutable
class KatalogSatzglied {
  const KatalogSatzglied({
    required this.id,
    required this.de,
    required this.fa,
    required this.en,
  });

  factory KatalogSatzglied.fromJson(Map<String, dynamic> j) => KatalogSatzglied(
        id: j['id'] as String,
        de: j['de'] as String,
        fa: j['fa'] as String,
        en: j['en'] as String? ?? j['fa'] as String,
      );

  final String id;
  final String de;
  final String fa;
  final String en;

  IconData get icon => switch (id) {
        'praedikat'     => Icons.bolt_rounded,
        'ergaenzungen'  => Icons.link_rounded,
        'nominalgruppe' => Icons.text_fields_rounded,
        'attribute'     => Icons.palette_rounded,
        'angaben'       => Icons.place_rounded,
        'satzverbindung'=> Icons.account_tree_rounded,
        _               => Icons.format_quote_rounded,
      };
}

/// Ein Ordner = eine Grammatik («Reflexive Verben»), Unterordner eines
/// [KatalogThema] (Lukas 2026-12-25: Grammatik › Verben › Reflexive Verben ›
/// A2 › Lektion 1). Jede Lektion liegt in genau einem.
@immutable
class KatalogOrdner {
  const KatalogOrdner({
    required this.id,
    required this.thema,
    required this.de,
    required this.fa,
    required this.en,
  });

  factory KatalogOrdner.fromJson(Map<String, dynamic> j) => KatalogOrdner(
        id: j['id'] as String,
        thema: j['thema'] as String,
        de: j['de'] as String,
        fa: j['fa'] as String,
        en: j['en'] as String,
      );

  final String id;

  /// KatalogThema.id — die Lektionen erben es ([KatalogEintrag.thema]).
  final String thema;
  final String de;
  final String fa;
  final String en;
}

/// Ein Teil des Lehrgangs («Verben 1»): mehrere [KatalogKapitel]
/// (docs/zukunft/GRAMMATIK_GERUEST.md).
@immutable
class KatalogTeil {
  const KatalogTeil({
    required this.id,
    required this.de,
    required this.fa,
    required this.en,
  });

  factory KatalogTeil.fromJson(Map<String, dynamic> j) => KatalogTeil(
        id: j['id'] as String,
        de: j['de'] as String,
        fa: j['fa'] as String,
        en: j['en'] as String,
      );

  final String id;
  final String de;
  final String fa;
  final String en;
}

/// Ein Kapitel des Lehrgangs («Imperativ»). Die Reihenfolge der Liste ist die
/// Reihenfolge zum Lernen. Darf leer sein: das Gerüst steht vor dem Inhalt
/// (Lukas 2026-12-28).
@immutable
class KatalogKapitel {
  const KatalogKapitel({
    required this.id,
    required this.teil,
    required this.niveaus,
    required this.de,
    required this.fa,
    required this.en,
  });

  factory KatalogKapitel.fromJson(Map<String, dynamic> j) => KatalogKapitel(
        id: j['id'] as String,
        teil: j['teil'] as String,
        niveaus: _texte(j['niveaus']),
        de: j['de'] as String,
        fa: j['fa'] as String,
        en: j['en'] as String,
      );

  final String id;

  /// KatalogTeil.id
  final String teil;

  /// Meist eines; zwei ⇒ das Kapitel steht in beiden Niveaus und jede seiner
  /// Lektionen gehört zu genau einem davon.
  final List<String> niveaus;
  final String de;
  final String fa;
  final String en;
}

/// Ein Thema des Filters «Thema» (Dativ, Nebensatz, Konjunktiv II …) — EINE
/// Liste für Grammatik UND Übungen (Lukas 2026-12-25). [thema] = das
/// Oberthema der Ansicht «Thema».
@immutable
class Schlagwort {
  const Schlagwort({
    required this.id,
    required this.thema,
    required this.de,
    required this.fa,
    required this.en,
  });

  factory Schlagwort.fromJson(Map<String, dynamic> j) => Schlagwort(
        id: j['id'] as String,
        thema: j['thema'] as String,
        de: j['de'] as String,
        fa: j['fa'] as String,
        en: j['en'] as String,
      );

  final String id;
  final String thema;
  final String de;
  final String fa;
  final String en;
}

/// Themen und Prüfungen aller Übungen eines Auswendiglernen-Decks
/// ([id] = Buch-id, z. B. `redemittel_oesd_b2`).
@immutable
class KatalogDeck {
  const KatalogDeck({
    required this.id,
    this.schlagwoerter = const [],
    this.pruefungen = const [],
    this.einleitung = const [],
  });

  factory KatalogDeck.fromJson(Map<String, dynamic> j) => KatalogDeck(
        id: j['id'] as String,
        schlagwoerter: _texte(j['schlagwoerter']),
        pruefungen: _texte(j['pruefungen']),
        einleitung: GrammatikTeil.liste(j['einleitung']),
      );

  final String id;
  final List<String> schlagwoerter;
  final List<String> pruefungen;

  /// Kurzer Text oben auf der Grammatik-Seite des Decks
  /// (screens/deck_grammatik_screen.dart) — gleiche Form und gleiche Regel
  /// wie die Erklärung einer Lektion (docs/REGELN.md 3.12).
  final List<GrammatikTeil> einleitung;
}

/// Eine häufige Frage mit kurzer Antwort (Lukas 2026-12-29,
/// docs/zukunft/HAEUFIGE_FRAGEN.md). Sie hat ein Niveau und Kapitel wie eine
/// Lektion, aber keine eigenen Übungen: die ganze Erklärung und die Übungen
/// stehen in [lektionen] (eine Quelle, REGELN 3.11).
@immutable
class KatalogFrage {
  const KatalogFrage({
    required this.slug,
    required this.de,
    required this.fa,
    required this.en,
    required this.niveau,
    required this.kapitel,
    required this.lektionen,
    required this.teile,
    this.schlagwoerter = const [],
    this.decks = const [],
    this.bodyDe = '',
  });

  factory KatalogFrage.fromJson(
          Map<String, dynamic> j, List<KatalogEintrag> eintraege) =>
      KatalogFrage(
        slug: j['slug'] as String,
        de: j['de'] as String,
        fa: j['fa'] as String,
        en: j['en'] as String,
        niveau: j['niveau'] as String,
        kapitel: _texte(j['kapitel']),
        lektionen: _texte(j['lektionen']),
        schlagwoerter: _texte(j['schlagwoerter']),
        decks: {
          for (final e in eintraege)
            if (_texte(j['lektionen']).contains(e.slug)) ...e.decks,
        }.toList(),
        teile: GrammatikTeil.liste(j['teile']),
        bodyDe: j['bodyDE'] as String? ?? '',
      );

  final String slug;
  final String de;
  final String fa;
  final String en;
  final String niveau;

  /// ids von [KatalogKapitel]: dort steht die Frage auch unter den Lektionen.
  final List<String> kapitel;

  /// Lektionen mit der ganzen Erklärung (slugs von [KatalogEintrag]).
  final List<String> lektionen;
  final List<String> schlagwoerter;

  /// Decks von [lektionen].
  final List<String> decks;

  /// Die Antwort, gleiche Form wie die Erklärung einer Lektion.
  final List<GrammatikTeil> teile;

  /// Die Antwort auf Deutsch (hinter dem Knopf).
  final String bodyDe;
}

/// Anderer Name einer Grammatik («Imperfekt» = Präteritum): nur für die
/// Suche, nirgends gezeigt (Lukas 2026-12-29).
@immutable
class KatalogBegriff {
  const KatalogBegriff({required this.de, required this.kapitel});

  factory KatalogBegriff.fromJson(Map<String, dynamic> j) => KatalogBegriff(
      de: j['de'] as String, kapitel: _texte(j['kapitel']));

  final String de;
  final List<String> kapitel;
}

List<String> _texte(Object? l) =>
    l is List ? l.cast<String>() : const <String>[];

/// Prüfungsanbieter des Filters «Prüfung»: id → Name.
const pruefungNamen = <String, String>{'oesd': 'ÖSD', 'goethe': 'Goethe'};

@immutable
class KatalogEintrag {
  const KatalogEintrag({
    required this.slug,
    required this.de,
    required this.fa,
    required this.en,
    required this.niveaus,
    required this.thema,
    required this.satzglied,
    required this.lektion,
    required this.route,
    this.schlagwoerter = const [],
    this.decks = const [],
    this.pruefungen = const [],
    this.ordner = '',
    this.nummer = 0,
    this.nummerImKapitel = 0,
    this.kapitel = '',
    this.teil = '',
  });

  factory KatalogEintrag.fromJson(Map<String, dynamic> j,
          {required String thema,
          int nummer = 0,
          int nummerImKapitel = 0,
          String teil = ''}) =>
      KatalogEintrag(
        slug     : j['slug'] as String,
        de       : j['de'] as String,
        fa       : j['fa'] as String,
        en       : j['en'] as String? ?? j['fa'] as String,
        niveaus  : (j['niveaus'] as List<dynamic>).cast<String>(),
        thema    : thema,
        satzglied: j['satzglied'] as String,
        lektion  : j['lektion'] as int?,
        route    : j['route'] as String?,
        schlagwoerter: _texte(j['schlagwoerter']),
        decks    : _texte(j['decks']),
        pruefungen: _texte(j['pruefungen']),
        ordner   : j['ordner'] as String,
        nummer   : nummer,
        nummerImKapitel: nummerImKapitel,
        kapitel  : j['kapitel'] as String? ?? '',
        teil     : teil,
      );

  final String  slug;
  final String  de;
  final String  fa;
  final String  en;
  /// a1 … c2. Mehr als eines ⇒ die Lektion ist noch in Teile je Niveau zu
  /// teilen (docs/zukunft/STRUKTUR_GRAMMATIK_UEBUNGEN.md, Stufe 2 und 5);
  /// bis dahin steht sie nur unter [niveau].
  final List<String> niveaus;
  final String  thema;          // KatalogThema.id
  final String  satzglied;      // KatalogSatzglied.id
  final int?    lektion;        // Position im linearen Lernpfad; null = Vertiefung
  final String? route;          // null = noch kein Inhalt → "به‌زودی"

  /// Themen des Filters (ids von [Schlagwort]).
  final List<String> schlagwoerter;

  /// Auswendiglernen-Decks (Buch-ids), zu denen die Lektion gehört: ihr
  /// Übungs-Knopf zeigt auch die Übungen dieser Lektion.
  final List<String> decks;

  /// Schlüssel aus [pruefungNamen].
  final List<String> pruefungen;

  /// KatalogOrdner.id: die Grammatik, zu der die Lektion gehört.
  final String ordner;

  /// «Lektion n» in ihrem Ordner und Niveau, ab 1 (Reihenfolge des
  /// Katalogs) — überall dieselbe Nummer: Grammatik, Prüfungen, Leitner.
  /// Kommt eine Lektion dazu, rücken die nächsten weiter; Fortschritt hängt
  /// nie an der Nummer, sondern am [slug].
  final int nummer;

  /// «Lektion n» in ihrem Kapitel und Niveau, ab 1 (Reihenfolge des
  /// Katalogs); 0 ⇒ kein Kapitel.
  final int nummerImKapitel;

  /// Die Nummer, wo nicht nach [ordner] geordnet ist: im Lehrgang, in Suche
  /// und Filter, auf der Startseite der Lektion. Passt zu
  /// [GrammatikKatalog.ortVon].
  int get lehrgangNummer => nummerImKapitel > 0 ? nummerImKapitel : nummer;

  /// KatalogKapitel.id; '' ⇒ steht in keinem der beiden Bücher und liegt
  /// darum nur im Ordner Auswendiglernen (GRAMMATIK_GERUEST.md, Stufe 2).
  final String kapitel;

  /// KatalogTeil.id — vom Kapitel geerbt.
  final String teil;

  /// DAS Niveau der Lektion (Lukas 2026-12-25: jede Lektion genau eines).
  String get niveau => niveaus.first;

  bool get isLive => route != null;
}

@immutable
class GrammatikKatalog {
  const GrammatikKatalog({
    required this.themen,
    required this.satzglieder,
    required this.eintraege,
    this.ordner = const [],
    this.teile = const [],
    this.kapitel = const [],
    this.schlagwoerter = const [],
    this.decks = const [],
    this.fragen = const [],
    this.begriffe = const [],
  });

  factory GrammatikKatalog.fromJson(Map<String, dynamic> j) {
    List<Map<String, dynamic>> liste(String feld) =>
        ((j[feld] as List?) ?? const []).cast<Map<String, dynamic>>();
    final ordner = liste('ordner').map(KatalogOrdner.fromJson).toList();
    final kapitel = liste('kapitel').map(KatalogKapitel.fromJson).toList();
    final eintraege = _einordnen(liste('eintraege'), ordner, kapitel);
    return GrammatikKatalog(
      themen: liste('themen').map(KatalogThema.fromJson).toList(),
      satzglieder: liste('satzglieder').map(KatalogSatzglied.fromJson).toList(),
      ordner: ordner,
      teile: liste('teile').map(KatalogTeil.fromJson).toList(),
      kapitel: kapitel,
      eintraege: eintraege,
      fragen: [
        for (final f in liste('fragen')) KatalogFrage.fromJson(f, eintraege),
      ],
      begriffe: liste('begriffe').map(KatalogBegriff.fromJson).toList(),
      schlagwoerter: liste('schlagwoerter').map(Schlagwort.fromJson).toList(),
      decks: liste('decks').map(KatalogDeck.fromJson).toList(),
    );
  }

  /// Gibt jeder Lektion Thema (vom Ordner) und Nummer und ordnet: Niveau,
  /// darin die Ordner so, wie sie im Katalog zuerst vorkommen, darin die
  /// Lektionen in Reihenfolge des Katalogs. EINE Reihenfolge für alle Orte.
  static List<KatalogEintrag> _einordnen(
      List<Map<String, dynamic>> roh,
      List<KatalogOrdner> ordner,
      List<KatalogKapitel> kapitel) {
    final thema = {for (final o in ordner) o.id: o.thema};
    final teil = {for (final k in kapitel) k.id: k.teil};
    final je = <String, Map<String, List<KatalogEintrag>>>{};
    final imKapitel = <String, int>{};
    for (final e in roh) {
      final o = e['ordner'] as String;
      final niveau = (e['niveaus'] as List).first as String;
      final l = (je[niveau] ??= {})[o] ??= [];
      final k = e['kapitel'] as String?;
      l.add(KatalogEintrag.fromJson(e,
          thema: thema[o]!,
          nummer: l.length + 1,
          nummerImKapitel: k == null
              ? 0
              : imKapitel.update('$k $niveau', (n) => n + 1, ifAbsent: () => 1),
          teil: teil[e['kapitel']] ?? ''));
    }
    return [
      for (final n in katalogNiveaus)
        for (final l in (je[n] ?? const {}).values) ...l,
    ];
  }

  final List<KatalogThema>     themen;
  final List<KatalogSatzglied> satzglieder;

  /// Alle Lektionen, von leicht nach schwer ([_einordnen]).
  final List<KatalogEintrag>   eintraege;
  final List<KatalogOrdner>    ordner;

  /// Lehrgang: Teile und Kapitel in Lernreihenfolge.
  final List<KatalogTeil>      teile;
  final List<KatalogKapitel>   kapitel;
  final List<Schlagwort>       schlagwoerter;
  final List<KatalogDeck>      decks;

  /// Häufige Fragen, in Lernreihenfolge.
  final List<KatalogFrage>     fragen;
  final List<KatalogBegriff>   begriffe;

  /// Andere Namen der Grammatik dieser Kapitel (nur für die Suche).
  Iterable<String> begriffeZu(Iterable<String> kapitel) => [
        for (final b in begriffe)
          if (b.kapitel.any(kapitel.contains)) b.de,
      ];

  KatalogThema? thema(String id) {
    for (final t in themen) {
      if (t.id == id) return t;
    }
    return null;
  }

  KatalogSatzglied? satzglied(String id) {
    for (final s in satzglieder) {
      if (s.id == id) return s;
    }
    return null;
  }

  KatalogOrdner? ordnerVon(KatalogEintrag e) {
    for (final o in ordner) {
      if (o.id == e.ordner) return o;
    }
    return null;
  }

  KatalogKapitel? kapitelVon(KatalogEintrag e) =>
      kapitel.where((c) => c.id == e.kapitel).firstOrNull;

  /// Ordner der Lektion im Lehrgang, ohne Niveau: Teil und Kapitel; ohne
  /// Kapitel Thema und Ordner.
  List<String> wegVon(KatalogEintrag e) => switch (kapitelVon(e)) {
        final c? => [
            ...teile.where((t) => t.id == c.teil).map((t) => t.de),
            c.de,
          ],
        null => [
            if (thema(e.thema) case final t?) t.de,
            if (ordnerVon(e) case final o?) o.de,
          ],
      };

  /// «Imperativ · Lektion 2» — wo die Lektion in ihrem Niveau steht.
  String ortVon(KatalogEintrag e) => [
        if (wegVon(e).lastOrNull case final name?) name,
        'Lektion ${e.lehrgangNummer}',
      ].join(' · ');

  /// «Reflexive Verben · Lektion 2» — Ort in Prüfungen und Leitner, wo die
  /// Übungen nach [KatalogEintrag.ordner] liegen.
  String ordnerOrtVon(KatalogEintrag e) => [
        if (ordnerVon(e) case final o?) o.de,
        'Lektion ${e.nummer}',
      ].join(' · ');

  /// Lektionen des Niveaus.
  List<KatalogEintrag> byNiveau(String level) =>
      eintraege.where((e) => e.niveau == level).toList();

  /// Alle Lektionen eines Auswendiglernen-Decks (Buch-id), von leicht nach
  /// schwer.
  List<KatalogEintrag> byDeck(String deck) =>
      eintraege.where((e) => e.decks.contains(deck)).toList();

  /// Glossar A–Z (G8, 2026-11-16): alle Einträge nach deutschem Titel,
  /// gruppiert nach Anfangsbuchstabe. Sortiert wie im Wörterbuch: ein
  /// führender Artikel zählt nicht («Die vier Fälle» steht unter V), Umlaute
  /// wie ihr Grundbuchstabe (ä = a), Groß/Klein egal. Was nicht mit a–z
  /// beginnt, steht unter «#».
  List<({String buchstabe, List<KatalogEintrag> eintraege})>
      get alphabetisch {
    final mitSchluessel = [
      for (final e in eintraege) (schluessel: katalogSortierSchluessel(e.de), e: e),
    ]..sort((a, b) {
        final c = a.schluessel.compareTo(b.schluessel);
        return c != 0 ? c : a.e.slug.compareTo(b.e.slug);
      });
    final gruppen = <({String buchstabe, List<KatalogEintrag> eintraege})>[];
    for (final m in mitSchluessel) {
      final c = m.schluessel.isEmpty ? 0 : m.schluessel.codeUnitAt(0);
      final buchstabe =
          (c >= 0x61 && c <= 0x7a) ? String.fromCharCode(c - 0x20) : '#';
      if (gruppen.isEmpty || gruppen.last.buchstabe != buchstabe) {
        gruppen.add((buchstabe: buchstabe, eintraege: []));
      }
      gruppen.last.eintraege.add(m.e);
    }
    return gruppen;
  }

}

/// Niveaus der Grammatik, in fester Reihenfolge.
const katalogNiveaus = ['a1', 'a2', 'b1', 'b2', 'c1', 'c2'];

const _katalogArtikel = {'der', 'die', 'das'};

/// Sortierschlüssel eines Katalog-Titels für das Glossar A–Z: klein, ohne
/// führende Satzzeichen («'sich' statt Passiv» ⇒ S) und führenden Artikel, Umlaute als Grundbuchstabe, ß als ss.
String katalogSortierSchluessel(String titel) {
  var t = titel
      .toLowerCase()
      .replaceFirst(RegExp(r'^[^a-z0-9äöüß]+'), '')
      .trimRight();
  final leer = t.indexOf(' ');
  if (leer > 0 && _katalogArtikel.contains(t.substring(0, leer))) {
    t = t.substring(leer + 1).trimLeft();
  }
  return t
      .replaceAll('ä', 'a')
      .replaceAll('ö', 'o')
      .replaceAll('ü', 'u')
      .replaceAll('ß', 'ss');
}
