// FILE: lib/features/pruefungen/widgets/pruefungs_hashtags.dart
// PURPOSE: Die Schlagwörter einer Prüfung als «#A1 #Grammatik …»
//          (data/pruefungs_schlagwoerter.dart). Nur Anzeige.
import 'package:flutter/material.dart';

import '../../../core/constants/app_sizes.dart';

class PruefungsHashtags extends StatelessWidget {
  const PruefungsHashtags(this.hashtags, {super.key, this.zentriert = false});

  final List<String> hashtags;
  final bool zentriert;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Wrap(
      alignment: zentriert ? WrapAlignment.center : WrapAlignment.start,
      spacing: AppSizes.sm,
      runSpacing: AppSizes.xs,
      children: [
        for (final h in hashtags)
          Text(
            h,
            textDirection: TextDirection.ltr,
            style: theme.textTheme.labelMedium
                ?.copyWith(color: theme.colorScheme.primary),
          ),
      ],
    );
  }
}
