// FILE: lib/features/sprechen/screens/sprech_text_screen.dart
// PURPOSE: Ein Text zum Sprechen: Titel, Einleitung, Gespräch als
//          Sprechblasen mit Übersetzung (ein- und ausblendbar), am Ende die
//          Grammatik dazu und die Hashtags. Noch ohne Übungen (Lukas
//          2026-12-29).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/widgets/bereich_menue.dart';
import '../../../core/widgets/deutsch_text.dart';
import '../../../core/widgets/hashtags.dart';
import '../../../core/widgets/ordner_zeile.dart';
import '../../../core/widgets/vox_button.dart';
import '../../../core/widgets/vox_empty_state.dart';
import '../../grammatik/models/grammatik_ordner.dart';
import '../controllers/sprechen_controller.dart';
import '../models/sprech_katalog.dart';
import '../widgets/sprech_blase.dart';

class SprechTextScreen extends ConsumerStatefulWidget {
  const SprechTextScreen({super.key, required this.slug});
  final String slug;

  @override
  ConsumerState<SprechTextScreen> createState() => _SprechTextScreenState();
}

class _SprechTextScreenState extends ConsumerState<SprechTextScreen> {
  bool _uebersetzung = true;

  @override
  Widget build(BuildContext context) {
    final katalog = ref.watch(sprechKatalogProvider);
    final k = katalog.valueOrNull;
    final e = k?.texte.where((t) => t.slug == widget.slug).firstOrNull;
    if (katalog.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (k == null || e == null) {
      return Scaffold(appBar: AppBar(), body: const VoxEmptyState.comingSoon());
    }
    final theme = Theme.of(context);
    final teil = k.name(SprechEbene.teil, e.teil);
    return Scaffold(
      appBar: AppBar(title: DeutschText(e.de, ganzeZeile: false)),
      body: ref.watch(sprechTextProvider(e.slug)).when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (f, _) =>
                Center(child: Text('${AppL10n.t(context, 'error')}: $f')),
            data: (text) => ListView(
              padding: const EdgeInsets.all(AppSizes.md),
              children: [
                BereichKopf(
                  icon: Icons.forum_rounded,
                  titel: AppL10n.meaning(context, fa: e.fa, en: e.en),
                  untertitel: '${text.rolleA} · ${text.rolleB}',
                ),
                const SizedBox(height: AppSizes.sm),
                Text(
                  deutschImText(AppL10n.meaning(context,
                      fa: text.einleitungFa, en: text.einleitungEn)),
                  style: theme.textTheme.bodyMedium?.copyWith(height: 1.7),
                ),
                const SizedBox(height: AppSizes.sm),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: KeyedSubtree(
                    key: const ValueKey('sprechen_uebersetzung'),
                    child: VoxButton.secondary(
                      onPressed: () =>
                          setState(() => _uebersetzung = !_uebersetzung),
                      icon: _uebersetzung
                          ? Icons.visibility_off_outlined
                          : Icons.translate_rounded,
                      label: AppL10n.t(
                          context,
                          _uebersetzung
                              ? 'sprechen_uebersetzung_aus'
                              : 'sprechen_uebersetzung_an'),
                      size: VoxButtonSize.small,
                      expand: false,
                    ),
                  ),
                ),
                for (final a in text.abschnitte) ...[
                  const SizedBox(height: AppSizes.md),
                  DeutschText(a.de,
                      style: theme.textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w800)),
                  if (_uebersetzung)
                    Text(AppL10n.meaning(context, fa: a.fa, en: a.en),
                        style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant)),
                  const SizedBox(height: AppSizes.xs),
                  for (final z in a.zeilen)
                    SprechBlase(
                      zeile: z,
                      rolle: z.istA ? text.rolleA : text.rolleB,
                      uebersetzung: _uebersetzung,
                    ),
                ],
                const SizedBox(height: AppSizes.lg),
                OrdnerZeile(
                  key: const ValueKey('sprechen_grammatik'),
                  name: 'Grammatik: ${teil.de}',
                  untertitel: AppL10n.t(context, 'sprechen_grammatik_dazu'),
                  leading: Icon(Icons.menu_book_rounded,
                      color: theme.colorScheme.primary),
                  onTap: () => context.push(AppRoutes.grammatikOrdner(
                      GrammatikAnsicht.geruest.name,
                      [e.niveaus.first, e.teil])),
                ),
                const SizedBox(height: AppSizes.sm),
                Hashtags(k.hashtags(e)),
              ],
            ),
          ),
    );
  }
}
