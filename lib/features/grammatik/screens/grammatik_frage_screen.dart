// FILE: lib/features/grammatik/screens/grammatik_frage_screen.dart
// PURPOSE: Eine häufige Frage (docs/zukunft/HAEUFIGE_FRAGEN.md): kurze
//          Antwort mit Satzkarten, Hashtags und darunter die Lektionen mit
//          der ganzen Erklärung und den Übungen. Route
//          /grammatik/frage/:slug.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_sizes.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/widgets/deutsch_text.dart';
import '../../../core/widgets/hashtags.dart';
import '../../../core/widgets/klick_wort_text.dart';
import '../../../core/widgets/ordner_zeile.dart';
import '../../../core/widgets/vox_empty_state.dart';
import '../controllers/grammar_catalog_controller.dart';
import '../models/grammar_catalog.dart';
import '../models/grammatik_hashtags.dart';
import '../widgets/erklaerung_teile.dart';
import '../widgets/katalog_eintrag_tile.dart';

class GrammatikFrageScreen extends ConsumerWidget {
  const GrammatikFrageScreen({super.key, required this.slug});

  final String slug;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      ref.watch(grammatikKatalogProvider).when(
            loading: () => const Scaffold(
                body: Center(child: CircularProgressIndicator())),
            error: (e, _) => Scaffold(
                appBar: AppBar(),
                body: Center(
                    child: Text('${AppL10n.t(context, 'error')}: $e'))),
            data: (k) =>
                switch (k.fragen.where((f) => f.slug == slug).firstOrNull) {
              final f? => _Antwort(katalog: k, frage: f),
              null => Scaffold(
                  appBar: AppBar(), body: const VoxEmptyState.comingSoon()),
            },
          );
}

class _Antwort extends StatefulWidget {
  const _Antwort({required this.katalog, required this.frage});

  final GrammatikKatalog katalog;
  final KatalogFrage frage;

  @override
  State<_Antwort> createState() => _AntwortState();
}

class _AntwortState extends State<_Antwort> {
  bool _mitDeutsch = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final k = widget.katalog;
    final f = widget.frage;
    return Scaffold(
      appBar: AppBar(title: const DeutschText('Häufige Fragen', ganzeZeile: false)),
      body: ListView(
        padding: const EdgeInsets.all(AppSizes.md),
        children: [
          OrdnerPfad(['Grammatik', 'Häufige Fragen', f.niveau.toUpperCase()],
              key: const ValueKey('grammatik_pfad')),
          const SizedBox(height: AppSizes.sm),
          KlickWortText(f.de,
              style: theme.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(
            deutschImText(AppL10n.meaning(context, fa: f.fa, en: f.en)),
            style: theme.textTheme.titleMedium
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppSizes.md),
          DeutschKnopf(
            offen: _mitDeutsch,
            onPressed: () => setState(() => _mitDeutsch = !_mitDeutsch),
          ),
          const SizedBox(height: AppSizes.sm),
          if (_mitDeutsch)
            Container(
              key: const ValueKey('erklaerung_deutsch'),
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: AppSizes.sm),
              padding: const EdgeInsets.all(AppSizes.sm),
              decoration: BoxDecoration(
                border: Border.all(color: theme.colorScheme.outlineVariant),
                borderRadius: BorderRadius.circular(AppSizes.radiusSm),
              ),
              child: KlickWortText(f.bodyDe,
                  style: theme.textTheme.bodyMedium?.copyWith(height: 1.7)),
            ),
          ErklaerungTeile(f.teile),
          const SizedBox(height: AppSizes.lg),
          Text(AppL10n.t(context, 'frage_lektionen'),
              style: theme.textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: AppSizes.sm),
          for (final s in f.lektionen)
            for (final e in k.eintraege.where((e) => e.slug == s))
              KatalogEintragTile(eintrag: e, ort: k.ortVon(e)),
          const SizedBox(height: AppSizes.sm),
          Hashtags(frageHashtags(k, f), zentriert: true),
        ],
      ),
    );
  }
}
