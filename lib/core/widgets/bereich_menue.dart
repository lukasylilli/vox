// FILE: lib/core/widgets/bereich_menue.dart
// PURPOSE: Startseite eines Bereichs — Kopfkarte und Menüzeilen. Ein
//          Aussehen für die ganze App (Lukas 2026-12-22: «تمام اپ یکسان به
//          نظر برسن»): Wortschatz-Startseite und die Startseite jedes
//          Auswendiglernen-Decks benutzen genau diese Bausteine.
import 'package:flutter/material.dart';

import '../constants/app_sizes.dart';
import '../l10n/app_l10n.dart';
import 'deutsch_text.dart';

/// Kopfkarte: Symbol, große Zeile, kleine Zeile.
class BereichKopf extends StatelessWidget {
  const BereichKopf({
    super.key,
    required this.titel,
    this.untertitel,
    this.icon = Icons.auto_awesome_rounded,
  });

  final String titel;
  final String? untertitel;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(AppSizes.md),
      decoration: BoxDecoration(
        color: scheme.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        border: Border.all(color: scheme.primary.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Icon(icon, color: scheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titel,
                    style: text.titleLarge?.copyWith(
                        color: scheme.primary, fontWeight: FontWeight.w800)),
                if (untertitel != null)
                  Text(untertitel!, style: text.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Menüzeile: Symbol, deutscher Titel, Untertitel in der Lernersprache.
class BereichZeile extends StatelessWidget {
  const BereichZeile({
    super.key,
    required this.icon,
    required this.titleDe,
    required this.titel,
    required this.onTap,
    this.baldVerfuegbar = false,
  });

  final IconData icon;
  final String titleDe;
  final String titel;
  final VoidCallback onTap;

  /// Blass, Schloss und «به‌زودی» statt des Untertitels.
  final bool baldVerfuegbar;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final blass = scheme.onSurface.withValues(alpha: 0.45);
    return Card(
      margin: const EdgeInsets.only(bottom: AppSizes.sm),
      child: ListTile(
        leading: Icon(icon, color: baldVerfuegbar ? blass : scheme.primary),
        // Titel neben dem Symbol (in RTL also rechts), nicht am linken Rand.
        title: Align(
          alignment: AlignmentDirectional.centerStart,
          heightFactor: 1,
          child: DeutschText(titleDe,
              ganzeZeile: false,
              style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: baldVerfuegbar ? blass : null)),
        ),
        subtitle: Text(
            baldVerfuegbar ? AppL10n.t(context, 'coming_soon') : titel,
            style: baldVerfuegbar ? TextStyle(color: blass) : null),
        trailing: Icon(
            baldVerfuegbar
                ? Icons.lock_outline_rounded
                : Icons.chevron_right_rounded,
            size: baldVerfuegbar ? 18 : null,
            color: baldVerfuegbar ? blass : null),
        onTap: onTap,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.radiusLg)),
      ),
    );
  }
}
