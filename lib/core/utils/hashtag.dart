// FILE: lib/core/utils/hashtag.dart
// PURPOSE: Aus einem Namen das Schlagwort, überall in der App gleich. Reines
//          Dart.

/// Ein Wort ohne Leer- und Sonderzeichen: «Infinitiv mit zu» ⇒
/// «#InfinitivMitZu».
String hashtag(String name) => '#${[
      for (final w in name.split(RegExp(r'[^A-Za-z0-9ÄÖÜäöüß]+')))
        if (w.isNotEmpty) w[0].toUpperCase() + w.substring(1),
    ].join()}';
