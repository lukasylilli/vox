// FILE: lib/features/sprechen/widgets/sprech_blase.dart
// PURPOSE: Eine Zeile eines Gesprächs als Sprechblase: Rolle A links, Rolle B
//          rechts (in jeder Oberflächensprache gleich, wie im Chat). Jedes
//          deutsche Wort ist antippbar, 🔊 liest die Zeile vor. Neutrale
//          Farben — Blau, Rot, Grün heißen in VOX der, die, das.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_sizes.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/services/tts_service.dart';
import '../../../core/widgets/deutsch_text.dart';
import '../../../core/widgets/klick_wort_text.dart';
import '../models/sprech_text.dart';

class SprechBlase extends ConsumerWidget {
  const SprechBlase(
      {super.key,
      required this.zeile,
      required this.rolle,
      required this.uebersetzung});

  final SprechZeile zeile;
  final String rolle;

  /// Bedeutung unter dem Satz zeigen?
  final bool uebersetzung;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final spielt = ref.watch(
        ttsServiceProvider.select((s) => s.isPlayingText(zeile.gesprochen)));
    const rund = Radius.circular(AppSizes.radiusLg);
    const eck = Radius.circular(4);
    final a = zeile.istA;
    return Padding(
      padding: EdgeInsets.only(
          top: 6, bottom: 6, left: a ? 0 : 36, right: a ? 36 : 0),
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 4, 4, 10),
        decoration: BoxDecoration(
          color: a
              ? cs.surfaceContainerHighest.withValues(alpha: 0.6)
              : cs.surfaceContainerLowest,
          border: Border.all(color: cs.onSurface.withValues(alpha: 0.12)),
          borderRadius: BorderRadius.only(
            topLeft: a ? eck : rund,
            topRight: a ? rund : eck,
            bottomLeft: rund,
            bottomRight: rund,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              textDirection: TextDirection.ltr,
              children: [
                Expanded(
                  child: DeutschText(rolle,
                      style: theme.textTheme.labelMedium?.copyWith(
                          color: cs.onSurfaceVariant,
                          fontWeight: FontWeight.w700)),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  iconSize: 20,
                  tooltip: AppL10n.t(context, 'sprechen_vorlesen'),
                  icon: Icon(
                      spielt ? Icons.stop_rounded : Icons.volume_up_rounded),
                  onPressed: () => ref
                      .read(ttsServiceProvider.notifier)
                      .toggle(zeile.gesprochen),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: KlickWortText(
                zeile.de,
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w500, height: 1.6),
                betont: TextStyle(
                  fontWeight: FontWeight.w800,
                  backgroundColor: cs.onSurface.withValues(alpha: 0.12),
                ),
              ),
            ),
            if (uebersetzung)
              Padding(
                padding: const EdgeInsets.only(top: 4, right: 8),
                child: Text(
                  AppL10n.meaning(context, fa: zeile.fa, en: zeile.en),
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: cs.onSurfaceVariant, height: 1.6),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
