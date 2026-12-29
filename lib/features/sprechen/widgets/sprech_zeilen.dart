// FILE: lib/features/sprechen/widgets/sprech_zeilen.dart
// PURPOSE: Inhalt eines Ordners im Bereich Sprechen: Unterordner oder Texte,
//          im selben Aussehen wie die Grammatik (ordner_zeile.dart).
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/ordner_zeile.dart';
import '../../../core/widgets/vox_badge.dart';
import '../models/sprech_katalog.dart';

List<Widget> sprechOrdnerZeilen(
    BuildContext context, SprechKatalog k, List<String> pfad) {
  final ordner = k.unterordner(pfad);
  if (ordner.isEmpty) {
    return [for (final t in k.texteIn(pfad)) SprechTextZeile(t)];
  }
  return [
    for (final o in ordner)
      OrdnerZeile(
        key: ValueKey('ordner_${o.id}'),
        name: o.de,
        leading:
            o.ebene == SprechEbene.niveau ? VoxBadge.level(o.id) : null,
        untertitel: [
          if (AppL10n.meaning(context, fa: o.fa, en: o.en) case final t
              when t.isNotEmpty)
            t,
          AppL10n.tf(
              context, 'sprechen_texte_n', {'n': Formatters.digits(o.anzahl)}),
        ].join(' · '),
        onTap: () =>
            context.push(AppRoutes.sprechenOrdner([...pfad, o.id])),
      ),
  ];
}

class SprechTextZeile extends StatelessWidget {
  const SprechTextZeile(this.text, {super.key, this.mitNiveau = false});
  final SprechEintrag text;

  /// In Suchtreffern, die Niveaus mischen.
  final bool mitNiveau;

  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.only(bottom: AppSizes.sm),
        child: ListTile(
          key: ValueKey('sprechtext_${text.slug}'),
          leading: Icon(
              text.formen.contains('Sprechtraining')
                  ? Icons.record_voice_over_rounded
                  : Icons.forum_rounded,
              color: Theme.of(context).colorScheme.primary),
          title: Text(
            text.de,
            textDirection: TextDirection.ltr,
            textAlign: AppL10n.isFa(context) ? TextAlign.right : TextAlign.left,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: Text(AppL10n.meaning(context, fa: text.fa, en: text.en)),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (mitNiveau)
                for (final n in text.niveaus) VoxBadge.level(n, small: true),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSizes.radiusLg)),
          onTap: () => context.push(AppRoutes.sprechenText(text.slug)),
        ),
      );
}
