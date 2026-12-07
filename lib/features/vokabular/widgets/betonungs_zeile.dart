// FILE: lib/features/vokabular/widgets/betonungs_zeile.dart
// PHASE: Wortschatz 4ه — Verben mit Wechselpräfix (Lukas 2026-12-07)
// PURPOSE: Eine Zeile «تأکید روی بخش اول: ÜBER·legen» — auf der Wort-Seite
//          einer Karte und in den Feldern der Mutterkarte. Daten: betonung.dart.
import 'package:flutter/material.dart';

import '../../../core/l10n/app_l10n.dart';
import '../data/betonung.dart';

class BetonungsZeile extends StatelessWidget {
  const BetonungsZeile({super.key, required this.betonung, this.klein = false});

  final Betonung betonung;

  /// Kleine Fassung (Feld der Mutterkarte): nur «ÜBER·legen».
  final bool klein;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final stil = (klein ? theme.textTheme.labelMedium : theme.textTheme.bodyMedium)
        ?.copyWith(color: theme.colorScheme.primary, fontWeight: FontWeight.w700);
    final wort = Text(betonung.anzeige, textDirection: TextDirection.ltr, style: stil);
    if (klein) return wort;
    return Wrap(
      spacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          AppL10n.t(context,
              betonung.ersterTeil ? 'betonung_erster_teil' : 'betonung_zweiter_teil'),
          style: theme.textTheme.bodySmall
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        wort,
      ],
    );
  }
}
