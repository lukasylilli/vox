// FILE: lib/features/wortschatz/screens/wortschatz_home_screen.dart
// DEPS: app_routes.dart, allWordsProvider
// PURPOSE: Wortschatz section home — 6 sub-sections + quick stats
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../vokabular/controllers/vokabular_controller.dart';
import '../controllers/word_controller.dart';
import '../../../core/widgets/bereich_menue.dart';
import '../../../core/widgets/vox_button.dart';

class WortschatzHomeScreen extends ConsumerWidget {
  const WortschatzHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Zähler = alte Wortschatz-DB + Vokabular-Karten — genau die Zeilen von
    // «Alle Wörter» (Grundregel 2026-09-24: jede Karte eigene Zeile).
    final wordsAsync = ref.watch(allWordsProvider);
    final kartenAsync = ref.watch(vokabIndexProvider);
    final count = (wordsAsync.valueOrNull?.length ?? 0) +
        (kartenAsync.valueOrNull?.length ?? 0);

    return Scaffold(
      appBar: AppBar(title: const Text('Wortschatz')),
      body: ListView(
        padding: const EdgeInsets.all(AppSizes.md),
        children: [
          // Stats banner
          BereichKopf(
            titel     : AppL10n.tf(context, 'n_words', {'n': '$count'}),
            untertitel: AppL10n.t(context, 'bank_subtitle'),
          ),
          const SizedBox(height: AppSizes.md),
          // Sub-sections
          BereichZeile(
            icon    : Icons.filter_list_rounded,
            titleDe : 'Alle Wörter',
            titel   : AppL10n.t(context, 'all_words_sub'),
            onTap   : () => context.push(AppRoutes.wortschatzList),
          ),
          BereichZeile(
            icon    : Icons.inbox_rounded,
            titleDe : 'Leitner',
            titel   : AppL10n.t(context, 'leitner_boxes_sub'),
            onTap   : () => context.push(AppRoutes.leitner),
          ),
          // X.4: «Meine Kategorien» sind Decks — sie stehen im Leitner.
          const SizedBox(height: AppSizes.sm),
          // Add word — prominent button
          VoxButton.primary(
            label    : AppL10n.t(context, 'add_word'),
            icon     : Icons.add_rounded,
            size     : VoxButtonSize.large,
            expand   : true,
            onPressed: () => context.push(AppRoutes.wortschatzAddWord),
          ),
        ],
      ),
    );
  }
}
