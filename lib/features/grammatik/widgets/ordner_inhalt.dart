// FILE: lib/features/grammatik/widgets/ordner_inhalt.dart
// PURPOSE: Inhalt EINES Grammatik-Ordners als Zeilen: Unterordner oder
//          Lektionen (models/grammatik_ordner.dart). Dieselben Zeilen im
//          Bereich Grammatik und in der Grammatik eines Decks — nur die
//          Ziele gibt die Seite herein.
import 'package:flutter/material.dart';

import '../../../core/l10n/app_l10n.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/deutsch_text.dart';
import '../../../core/widgets/ordner_zeile.dart';
import '../../../core/widgets/vox_badge.dart';
import '../models/grammar_catalog.dart';
import '../models/grammatik_ordner.dart';
import 'katalog_eintrag_tile.dart';
import 'katalog_frage_tile.dart';

List<Widget> grammatikOrdnerZeilen(
  BuildContext context,
  GrammatikKatalog katalog,
  OrdnerInhalt inhalt, {
  required void Function(OrdnerKnoten ordner) onOrdner,
  void Function(KatalogEintrag lektion)? onLektion,

  /// Unter dem Titel steht «Imperativ · Lektion 2» — wo der Ordner
  /// Lektionen verschiedener Grammatiken mischt.
  bool ortZeigen = false,

  /// Ordner einer Grammatik (Ansichten nach Thema): ihre eigene Zählung statt
  /// der des Kapitels.
  bool nummerImOrdner = false,

  /// Häufige Fragen in diesem Ordner, unter den Lektionen.
  List<KatalogFrage> fragen = const [],

  /// Ordner Häufige Fragen: die Zahl zählt Fragen, nicht Lektionen.
  bool fragenZaehlen = false,
}) =>
    [
      for (final e in inhalt.lektionen)
        KatalogEintragTile(
          eintrag: e,
          ort: ortZeigen ? katalog.ortVon(e) : null,
          nummer: nummerImOrdner ? e.nummer : null,
          onTap: onLektion == null ? null : () => onLektion(e),
        ),
      for (final f in fragen) KatalogFrageTile(frage: f),
      for (final o in inhalt.kinder)
        OrdnerZeile(
          key: ValueKey('ordner_${o.id}'),
          name: o.de,
          leading: _symbol(context, katalog, o),
          untertitel: [
            if (AppL10n.meaning(context, fa: o.fa, en: o.en) case final t
                when t.isNotEmpty)
              deutschImText(t),
            // Leer nur im Lehrgang: das Kapitel wartet auf seine Lektionen.
            o.anzahl == 0
                ? AppL10n.t(context, 'coming_soon')
                : AppL10n.tf(context,
                    fragenZaehlen || o.id == fragenOrdner
                        ? 'gp_fragen_n'
                        : 'lektionen_n',
                    {'n': Formatters.digits(o.anzahl)}),
          ].join(' · '),
          onTap: () => onOrdner(o),
        ),
    ];

Widget? _symbol(BuildContext context, GrammatikKatalog k, OrdnerKnoten o) {
  switch (o.ebene) {
    case OrdnerEbene.niveau:
      return VoxBadge.level(o.id);
    case OrdnerEbene.thema:
      final t = k.thema(o.id);
      return t == null ? null : Icon(t.icon, color: t.color);
    case OrdnerEbene.satzglied:
      return switch (k.satzglied(o.id)) {
        final s? => Icon(s.icon, color: Theme.of(context).colorScheme.primary),
        null => null,
      };
    case OrdnerEbene.ordner:
    case OrdnerEbene.teil:
    case OrdnerEbene.kapitel:
    case OrdnerEbene.bereich:
    case OrdnerEbene.deck:
      return null;
  }
}
