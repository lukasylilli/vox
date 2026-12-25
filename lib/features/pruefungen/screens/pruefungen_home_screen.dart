// FILE: lib/features/pruefungen/screens/pruefungen_home_screen.dart
// PURPOSE: Startseite Prüfungen mit drei Knöpfen (Lukas 2026-12-25): Lernen
//          (kommt später) · Übungen (DER Ort aller Übungen) · Prüfung.
//          Aussehen: core/widgets/bereich_menue.dart.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/widgets/bereich_menue.dart';
import '../../../core/widgets/vox_snack_bar.dart';

class PruefungenHomeScreen extends StatelessWidget {
  const PruefungenHomeScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Prüfungen')),
        body: ListView(
          padding: const EdgeInsets.all(AppSizes.md),
          children: [
            BereichKopf(
              icon: Icons.school_rounded,
              titel: AppL10n.t(context, 'pruefungen_tagline'),
            ),
            const SizedBox(height: AppSizes.md),
            BereichZeile(
              key: const ValueKey('pruefungen_lernen'),
              icon: Icons.menu_book_rounded,
              titleDe: 'Lernen',
              titel: AppL10n.t(context, 'pruefungen_lernen_sub'),
              baldVerfuegbar: true,
              onTap: () => VoxSnackBar.comingSoon(context, 'Lernen'),
            ),
            BereichZeile(
              key: const ValueKey('pruefungen_uebungen'),
              icon: Icons.fitness_center_rounded,
              titleDe: 'Übungen',
              titel: AppL10n.t(context, 'uebungen_pruefungen_sub'),
              onTap: () => context.push(AppRoutes.uebungen),
            ),
            BereichZeile(
              key: const ValueKey('pruefungen_pruefung'),
              icon: Icons.assignment_turned_in_rounded,
              titleDe: 'Prüfung',
              titel: AppL10n.t(context, 'pruefungen_pruefung_sub'),
              onTap: () => context.push(AppRoutes.pruefungenPruefung),
            ),
          ],
        ),
      );
}
