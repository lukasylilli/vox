// FILE: lib/features/sprechen/models/sprech_text.dart
// PURPOSE: Ein Text zum Sprechen (assets/data/sprechen/<slug>.json): zwei
//          Rollen, Abschnitte, Zeilen mit Übersetzung. Nur Inhalt — Aussehen
//          steht im Code. Reines Dart.

class SprechZeile {
  const SprechZeile(
      {required this.istA, required this.de, required this.fa, required this.en});

  factory SprechZeile.fromJson(Map<String, dynamic> j) => SprechZeile(
        istA: j['wer'] == 'a',
        de: j['de'] as String,
        fa: j['fa'] as String,
        en: j['en'] as String,
      );

  /// Spricht Rolle A (sonst B)?
  final bool istA;

  /// Deutsch mit `**…**` um die Stellen, auf die es ankommt.
  final String de;
  final String fa, en;

  /// Zum Vorlesen, ohne Sternchen.
  String get gesprochen => de.replaceAll('**', '');
}

class SprechAbschnitt {
  const SprechAbschnitt(
      {required this.de,
      required this.fa,
      required this.en,
      required this.zeilen});

  factory SprechAbschnitt.fromJson(Map<String, dynamic> j) => SprechAbschnitt(
        de: j['de'] as String,
        fa: j['fa'] as String,
        en: j['en'] as String,
        zeilen: [
          for (final z in j['zeilen'] as List)
            SprechZeile.fromJson(z as Map<String, dynamic>),
        ],
      );

  final String de, fa, en;
  final List<SprechZeile> zeilen;
}

class SprechText {
  const SprechText({
    required this.rolleA,
    required this.rolleB,
    required this.einleitungFa,
    required this.einleitungEn,
    required this.abschnitte,
  });

  factory SprechText.fromJson(Map<String, dynamic> j) {
    final rollen = j['rollen'] as Map<String, dynamic>;
    final einleitung = j['einleitung'] as Map<String, dynamic>;
    return SprechText(
      rolleA: rollen['a'] as String,
      rolleB: rollen['b'] as String,
      einleitungFa: einleitung['fa'] as String,
      einleitungEn: einleitung['en'] as String,
      abschnitte: [
        for (final a in j['abschnitte'] as List)
          SprechAbschnitt.fromJson(a as Map<String, dynamic>),
      ],
    );
  }

  final String rolleA, rolleB, einleitungFa, einleitungEn;
  final List<SprechAbschnitt> abschnitte;
}
