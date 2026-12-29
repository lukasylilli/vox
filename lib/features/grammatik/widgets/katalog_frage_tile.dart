// FILE: lib/features/grammatik/widgets/katalog_frage_tile.dart
// PURPOSE: Eine häufige Frage als Zeile (docs/zukunft/HAEUFIGE_FRAGEN.md) —
//          gleiche Optik wie eine Lektion (katalog_eintrag_tile.dart), mit
//          Fragezeichen statt Nummer.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/widgets/deutsch_text.dart';
import '../../../core/widgets/vox_badge.dart';
import '../models/grammar_catalog.dart';

class KatalogFrageTile extends StatelessWidget {
  const KatalogFrageTile(
      {super.key, required this.frage, this.mitNiveau = false});

  final KatalogFrage frage;

  /// In Listen, die mehrere Niveaus mischen (Suche, Filter).
  final bool mitNiveau;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Card(
      margin: const EdgeInsets.only(bottom: AppSizes.sm),
      child: ListTile(
        key: ValueKey('frage_${frage.slug}'),
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.12),
          child: Icon(Icons.question_mark_rounded, color: color, size: 18),
        ),
        title: Text(
          frage.de,
          textDirection: TextDirection.ltr,
          textAlign: AppL10n.isFa(context) ? TextAlign.right : TextAlign.left,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(deutschImText(
            AppL10n.meaning(context, fa: frage.fa, en: frage.en))),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (mitNiveau) VoxBadge.level(frage.niveau, small: true),
            const Icon(Icons.chevron_right_rounded),
          ],
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        ),
        onTap: () => context.push(AppRoutes.grammatikFrage(frage.slug)),
      ),
    );
  }
}
