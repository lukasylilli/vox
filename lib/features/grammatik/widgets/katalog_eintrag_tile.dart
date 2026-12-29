// FILE: lib/features/grammatik/widgets/katalog_eintrag_tile.dart
// PURPOSE: Eine Grammatik-Lektion als Zeile — überall gleiche Optik. Tippen
//          öffnet ihre Startseite mit drei Knöpfen (Grammatik · Übungen ·
//          Prüfung; Lukas 2026-12-25), nie direkt den Text; [onTap] nur für
//          die Grammatik eines Decks (dort sind Übung und Prüfung schon eine
//          Seite davor).
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/widgets/deutsch_text.dart';
import '../../../core/widgets/vox_badge.dart';
import '../models/grammar_catalog.dart';

class KatalogEintragTile extends StatelessWidget {
  const KatalogEintragTile({
    super.key,
    required this.eintrag,
    this.ort,
    this.nummer,
    this.onTap,
  });

  final KatalogEintrag eintrag;

  /// «Imperativ · Lektion 2» ([GrammatikKatalog.ortVon]) samt Niveau —
  /// in Listen, die mehrere Ordner mischen (Suche, Filter, A–Z).
  final String? ort;

  /// Standard: [KatalogEintrag.lehrgangNummer], passend zu [ort].
  final int? nummer;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.primary;
    return Card(
      margin: const EdgeInsets.only(bottom: AppSizes.sm),
      child: ListTile(
        key: ValueKey('lektion_${eintrag.slug}'),
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.12),
          child: Text(
            '${nummer ?? eintrag.lehrgangNummer}',
            style: TextStyle(
                color: color, fontWeight: FontWeight.w800, fontSize: 14),
          ),
        ),
        title: Text(
          eintrag.de,
          // Deutsch: Satzzeichen am richtigen Ende ('sein'), Text bleibt
          // neben der Nummer.
          textDirection: TextDirection.ltr,
          textAlign: AppL10n.isFa(context) ? TextAlign.right : TextAlign.left,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(deutschImText(
                AppL10n.meaning(context, fa: eintrag.fa, en: eintrag.en))),
            if (ort case final o?)
              DeutschText(o,
                  ganzeZeile: false,
                  style: theme.textTheme.labelSmall?.copyWith(color: color)),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (ort != null) VoxBadge.level(eintrag.niveau, small: true),
            const Icon(Icons.chevron_right_rounded),
          ],
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        ),
        onTap: onTap ??
            () => context.push(AppRoutes.grammatikStart(eintrag.slug)),
      ),
    );
  }
}
