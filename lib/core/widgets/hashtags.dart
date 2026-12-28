// FILE: lib/core/widgets/hashtags.dart
// PURPOSE: Design System — «#A1 #Grammatik …» überall gleich: Prüfungen
//          (pruefungs_schlagwoerter.dart) und Grammatik-Lektionen
//          (grammatik_hashtags.dart). Nur Anzeige.
import 'package:flutter/material.dart';

import '../constants/app_sizes.dart';

class Hashtags extends StatelessWidget {
  const Hashtags(this.hashtags, {super.key, this.zentriert = false});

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
