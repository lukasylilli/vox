// FILE: lib/features/grammatik/screens/grammatik_start_screen.dart
// PURPOSE: Startseite JEDER Grammatik-Lektion (Lukas 2026-12-25): drei Knöpfe
//          — Grammatik · Übungen · Prüfung — im Aussehen der Deck-Startseite
//          (core/widgets/bereich_menue.dart). Baut nichts Eigenes: alle
//          Knöpfe führen zu den bestehenden Seiten. Der Grammatik-Text selbst
//          hat darum keinen Übungs-Knopf mehr.
//          Übungen und Prüfung: die der Lektion; hat ein Thema keine eigenen
//          (Redemittel, NVV …), die seines Decks; sonst «به‌زودی».
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/bereich_menue.dart';
import '../../../core/widgets/deutsch_text.dart';
import '../../../core/widgets/hashtags.dart';
import '../../../core/widgets/ordner_zeile.dart';
import '../../../core/widgets/vox_empty_state.dart';
import '../../../core/widgets/vox_snack_bar.dart';
import '../../auswendiglernen/data/auswendig_decks.dart';
import '../controllers/grammar_catalog_controller.dart';
import '../controllers/grammatik_pruefung_controller.dart';
import '../models/grammatik_hashtags.dart';

class GrammatikStartScreen extends ConsumerWidget {
  const GrammatikStartScreen({super.key, required this.slug});

  final String slug;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final katalog = ref.watch(grammatikKatalogProvider);
    final pruefungen = ref.watch(grammatikPruefungenProvider);
    final k = katalog.valueOrNull;
    final e = k?.eintraege.where((x) => x.slug == slug).firstOrNull;
    // Erst wenn feststeht, was es gibt — sonst blitzt «به‌زودی» auf.
    if (katalog.isLoading || pruefungen.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (k == null || e == null) {
      return Scaffold(appBar: AppBar(), body: const VoxEmptyState.comingSoon());
    }
    final fragen = pruefungen.valueOrNull?[slug]?.fragen.length ?? 0;
    final deck = [...lernDecks, ...pruefungsDecks]
        .where((d) => d.thema != null && e.decks.contains(d.thema))
        .firstOrNull;

    Widget zeile(String key, IconData icon, String titleDe, String titel,
            String? ziel) =>
        BereichZeile(
          key: ValueKey('lektion_start_$key'),
          icon: icon,
          titleDe: titleDe,
          titel: titel,
          baldVerfuegbar: ziel == null,
          onTap: () => ziel == null
              ? VoxSnackBar.comingSoon(context, titleDe)
              : context.push(ziel),
        );
    String anzahl(String text, String schluessel) => fragen == 0
        ? text
        : '$text · ${AppL10n.tf(context, schluessel, {
                'n': Formatters.digits(fragen),
              })}';

    return Scaffold(
      appBar: AppBar(title: DeutschText(e.de, ganzeZeile: false)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
            AppSizes.md, 0, AppSizes.md, AppSizes.md),
        children: [
          OrdnerPfad([
            if (k.thema(e.thema) case final t?) t.de,
            if (k.ordnerVon(e) case final o?) o.de,
            e.niveau.toUpperCase(),
            'Lektion ${e.nummer}',
          ], key: const ValueKey('grammatik_pfad')),
          const SizedBox(height: AppSizes.sm),
          BereichKopf(
            icon: k.thema(e.thema)?.icon ?? Icons.menu_book_rounded,
            titel: deutschImText(
                AppL10n.meaning(context, fa: e.fa, en: e.en)),
          ),
          const SizedBox(height: AppSizes.sm),
          Hashtags(grammatikHashtags(k, e), zentriert: true),
          const SizedBox(height: AppSizes.md),
          zeile('grammatik', Icons.menu_book_rounded, 'Grammatik',
              AppL10n.t(context, 'ls_grammatik'), e.route),
          zeile(
              'uebung',
              Icons.fitness_center_rounded,
              'Übungen',
              anzahl(AppL10n.t(context, 'ls_uebung'), 'deck_uebungen_n'),
              fragen > 0 ? AppRoutes.uebungenGrammatik(slug) : deck?.uebung),
          zeile(
              'pruefung',
              Icons.assignment_turned_in_rounded,
              'Prüfung',
              anzahl(AppL10n.t(context, 'ls_pruefung'), 'gp_fragen_n'),
              fragen > 0 ? AppRoutes.grammatikPruefung(slug) : deck?.pruefung),
        ],
      ),
    );
  }
}
