// FILE: lib/features/pruefungen/widgets/pruefungs_ordner.dart
// PURPOSE: Ein Niveau-Ordner einer Prüfungsliste und seine Zeilen — dasselbe
//          Aussehen für die Lektionen der Buch-Decks und die Grammatikprüfung
//          (Lukas 2026-12-24: erst das Niveau, darin die Lektionen).
import 'package:flutter/material.dart';

import '../../../core/constants/app_sizes.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/vox_badge.dart';

class PruefungsOrdner extends StatelessWidget {
  const PruefungsOrdner({
    super.key,
    this.bereich = 'lektion',
    required this.niveau,
    required this.anzahl,
    required this.gemacht,
    required this.offen,
    required this.children,
  });

  /// Vorsilbe des Schlüssels: `lektion` (Karten) oder `grammatik`.
  final String bereich;

  /// '' = ohne Niveau.
  final String niveau;
  final int anzahl;

  /// Wie viele Lektionen schon ein Ergebnis haben.
  final int gemacht;
  final bool offen;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Card(
        clipBehavior: Clip.antiAlias,
        margin: const EdgeInsets.only(bottom: AppSizes.sm),
        child: ExpansionTile(
          key: ValueKey('${bereich}_niveau_$niveau'),
          initiallyExpanded: offen,
          shape: const Border(),
          leading: niveau.isEmpty
              ? const Icon(Icons.more_horiz_rounded)
              : VoxBadge.level(niveau),
          title: Text(AppL10n.tf(
              context, 'lektionen_n', {'n': Formatters.digits(anzahl)})),
          subtitle: gemacht == 0
              ? null
              : Text(AppL10n.tf(context, 'lektionen_gemacht_n',
                  {'n': Formatters.digits(gemacht)})),
          children: children,
        ),
      );
}

class PruefungsZeile extends StatelessWidget {
  const PruefungsZeile({
    super.key,
    required this.nummer,
    required this.titel,
    required this.untertitel,
    required this.ergebnis,
    required this.onTap,
  });

  final int nummer;
  final Widget titel;
  final String untertitel;

  /// Bestes Ergebnis (0…1); null = noch keines.
  final double? ergebnis;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
        leading: CircleAvatar(child: Text(Formatters.digits(nummer))),
        title: titel,
        subtitle: Text(untertitel),
        trailing: ergebnis == null
            ? const Icon(Icons.play_arrow_rounded)
            : Text(Formatters.percent(ergebnis!),
                style: Theme.of(context).textTheme.titleMedium),
        onTap: onTap,
      );
}
