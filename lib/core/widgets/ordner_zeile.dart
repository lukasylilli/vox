// FILE: lib/core/widgets/ordner_zeile.dart
// PURPOSE: Design System — Ordner überall gleich (Lukas 2026-12-25: «همه جای
//          اپ شبیه هم باشه»): eine Zeile je Ordner und der Weg darüber
//          («B2 › Auswendiglernen › …»). Benutzt von Prüfungen::Übungen,
//          Grammatik und der Grammatik eines Decks.
import 'package:flutter/material.dart';

import '../constants/app_sizes.dart';
import '../l10n/app_l10n.dart';

class OrdnerZeile extends StatelessWidget {
  const OrdnerZeile({
    super.key,
    required this.name,
    required this.untertitel,
    required this.onTap,
    this.leading,
  });

  /// Deutscher Name.
  final String name;
  final String untertitel;
  final VoidCallback onTap;

  /// Ohne: das Ordner-Symbol.
  final Widget? leading;

  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.only(bottom: AppSizes.sm),
        child: ListTile(
          leading: leading ??
              Icon(Icons.folder_outlined,
                  color: Theme.of(context).colorScheme.primary),
          title: Text(name,
              textDirection: TextDirection.ltr,
              textAlign: AppL10n.isFa(context) ? TextAlign.right : null,
              style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: Text(untertitel),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: onTap,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSizes.radiusLg)),
        ),
      );
}

/// Weg zu diesem Ordner, z. B. «Verben › Reflexive Verben».
class OrdnerPfad extends StatelessWidget {
  const OrdnerPfad(this.namen, {super.key});
  final List<String> namen;

  @override
  Widget build(BuildContext context) => namen.isEmpty
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Text(
            namen.join(' › '),
            textDirection: TextDirection.ltr,
            textAlign: TextAlign.left,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant),
          ),
        );
}
