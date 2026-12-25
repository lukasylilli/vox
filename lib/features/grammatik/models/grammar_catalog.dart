// FILE: lib/features/grammatik/models/grammar_catalog.dart
// PURPOSE: Master-Katalog des Grammatik-Bereichs (Stufe G1, GRAMMATIK_MAP.md).
//          EIN Katalog = Quelle der Wahrheit; die Ansichten (Niveau/Thema/
//          Lektionen/Satzglieder) sind nur verschiedene Sortierungen davon.
//          Neuer Inhalt = 1 Eintrag in assets/data/grammatik_katalog.json.
import 'package:flutter/material.dart';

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
    this.zusammenfassungFa = '',
    this.zusammenfassungEn = '',
  });

  factory KatalogDeck.fromJson(Map<String, dynamic> j) => KatalogDeck(
        id: j['id'] as String,
        schlagwoerter: _texte(j['schlagwoerter']),
        pruefungen: _texte(j['pruefungen']),
        zusammenfassungFa: j['zusammenfassung_fa'] as String? ?? '',
        zusammenfassungEn: j['zusammenfassung_en'] as String? ?? '',
      );

  final String id;
  final List<String> schlagwoerter;
  final List<String> pruefungen;

  /// Kurzer Text oben auf der Grammatik-Seite des Decks
  /// (screens/deck_grammatik_screen.dart).
  final String zusammenfassungFa, zusammenfassungEn;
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
    this.reihe,
    this.nummer = 0,
  });

  factory KatalogEintrag.fromJson(Map<String, dynamic> j, {int nummer = 0}) =>
      KatalogEintrag(
        slug     : j['slug'] as String,
        de       : j['de'] as String,
        fa       : j['fa'] as String,
        en       : j['en'] as String? ?? j['fa'] as String,
        niveaus  : (j['niveaus'] as List<dynamic>).cast<String>(),
        thema    : j['thema'] as String,
        satzglied: j['satzglied'] as String,
        lektion  : j['lektion'] as int?,
        route    : j['route'] as String?,
        schlagwoerter: _texte(j['schlagwoerter']),
        decks    : _texte(j['decks']),
        pruefungen: _texte(j['pruefungen']),
        reihe    : j['reihe'] as String?,
        nummer   : nummer,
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

  /// Eine Grammatik in mehreren Teilen, je Teil ein Niveau (Lukas
  /// 2026-12-25): alle Lektionen mit derselben [reihe] gehören zusammen
  /// ([GrammatikKatalog.teile]).
  final String? reihe;

  /// «Lektion n» im Niveau [niveau], ab 1 (Reihenfolge des Katalogs). Kommt
  /// eine Lektion dazu, rücken die nächsten weiter — Fortschritt hängt nie
  /// an der Nummer, sondern am [slug].
  final int nummer;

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
    this.schlagwoerter = const [],
    this.decks = const [],
  });

  factory GrammatikKatalog.fromJson(Map<String, dynamic> j) => GrammatikKatalog(
        themen: (j['themen'] as List<dynamic>)
            .cast<Map<String, dynamic>>()
            .map(KatalogThema.fromJson)
            .toList(),
        satzglieder: (j['satzglieder'] as List<dynamic>)
            .cast<Map<String, dynamic>>()
            .map(KatalogSatzglied.fromJson)
            .toList(),
        eintraege: _nummerieren(
            (j['eintraege'] as List<dynamic>).cast<Map<String, dynamic>>()),
        schlagwoerter: [
          for (final s in (j['schlagwoerter'] as List?) ?? const [])
            Schlagwort.fromJson(s as Map<String, dynamic>),
        ],
        decks: [
          for (final d in (j['decks'] as List?) ?? const [])
            KatalogDeck.fromJson(d as Map<String, dynamic>),
        ],
      );

  static List<KatalogEintrag> _nummerieren(List<Map<String, dynamic>> roh) {
    final je = <String, int>{};
    return [
      for (final e in roh)
        KatalogEintrag.fromJson(e,
            nummer: je.update((e['niveaus'] as List).first as String,
                (n) => n + 1,
                ifAbsent: () => 1)),
    ];
  }

  final List<KatalogThema>     themen;
  final List<KatalogSatzglied> satzglieder;
  final List<KatalogEintrag>   eintraege;
  final List<Schlagwort>       schlagwoerter;
  final List<KatalogDeck>      decks;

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

  /// Lektionen des Niveaus in der Reihenfolge ihrer Nummern.
  List<KatalogEintrag> byNiveau(String level) =>
      eintraege.where((e) => e.niveau == level).toList();

  static const _niveaus = ['a1', 'a2', 'b1', 'b2', 'c1', 'c2'];

  /// Lektionen, sortiert nach Niveau, darin nach Nummer.
  List<KatalogEintrag> _geordnet(bool Function(KatalogEintrag) passt) => [
        for (final n in _niveaus)
          for (final e in eintraege)
            if (e.niveau == n && passt(e)) e,
      ];

  /// Alle Lektionen eines Auswendiglernen-Decks (Buch-id), von leicht nach
  /// schwer.
  List<KatalogEintrag> byDeck(String deck) =>
      _geordnet((e) => e.decks.contains(deck));

  /// Alle Teile der Reihe von [e], von leicht nach schwer (ohne Reihe: nur
  /// [e] selbst).
  List<KatalogEintrag> teile(KatalogEintrag e) =>
      e.reihe == null ? [e] : _geordnet((x) => x.reihe == e.reihe);

  List<KatalogEintrag> byThema(String id) =>
      eintraege.where((e) => e.thema == id).toList();

  List<KatalogEintrag> bySatzglied(String id) =>
      eintraege.where((e) => e.satzglied == id).toList();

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

const _katalogArtikel = {'der', 'die', 'das'};

/// Sortierschlüssel eines Katalog-Titels für das Glossar A–Z: klein, ohne
/// führenden Artikel, Umlaute als Grundbuchstabe, ß als ss.
String katalogSortierSchluessel(String titel) {
  var t = titel.trim().toLowerCase();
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
