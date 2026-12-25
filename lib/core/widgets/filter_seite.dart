// FILE: lib/core/widgets/filter_seite.dart
// PURPOSE: Design System — Filterseite: Drawer untereinander
//          (filter_accordion.dart), unten «Alle löschen» und «n anzeigen».
//          Ein Aussehen für Prüfungen::Übungen und Grammatik. Kennt keine
//          Inhalte: die Seite gibt Drawer und Zahlen herein.
import 'package:flutter/material.dart';

import '../constants/app_sizes.dart';
import '../l10n/app_l10n.dart';
import 'filter_accordion.dart';
import 'vox_button.dart';

/// Ein Drawer der Filterseite.
class FilterDrawer {
  const FilterDrawer({
    required this.id,
    required this.label,
    required this.options,
    required this.selected,
    required this.onToggle,
    this.offen = false,
  });

  /// Schlüssel für Tests: `<name>_filter_<id>`.
  final String id;

  /// Textschlüssel (AppL10n) oder fertiger Text.
  final String label;
  final List<FilterOption> options;
  final Set<String> selected;
  final ValueChanged<String> onToggle;
  final bool offen;
}

class FilterSeite extends StatelessWidget {
  const FilterSeite({
    super.key,
    required this.name,
    required this.drawer,
    required this.anzeigen,
    required this.onAlleLoeschen,
    this.laedt = false,
  });

  /// Vorsilbe der Schlüssel (`uebungen`, `grammatik`).
  final String name;
  final List<FilterDrawer> drawer;

  /// Fertige Beschriftung des Knopfs, z. B. «نمایش ۱۲ تمرین».
  final String anzeigen;

  /// null ⇒ nichts gewählt.
  final VoidCallback? onAlleLoeschen;
  final bool laedt;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(AppL10n.t(context, 'filter_title'))),
        body: laedt
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.fromLTRB(
                    AppSizes.sm, AppSizes.sm, AppSizes.sm, AppSizes.lg),
                children: [
                  for (final d in drawer) ...[
                    FilterAccordion(
                      key: ValueKey('${name}_filter_${d.id}'),
                      label: d.label,
                      initiallyExpanded: d.offen || d.selected.isNotEmpty,
                      selected: d.selected,
                      options: d.options,
                      onChanged: (w, _) => d.onToggle(w),
                    ),
                    const Divider(height: AppSizes.md),
                  ],
                ],
              ),
        bottomNavigationBar: SafeArea(
          child: Container(
            padding: const EdgeInsets.fromLTRB(
                AppSizes.md, AppSizes.sm, AppSizes.md, AppSizes.sm),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              border: Border(
                top: BorderSide(
                    color: Theme.of(context).colorScheme.outlineVariant),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: VoxButton.secondary(
                    key: ValueKey('${name}_filter_alle_loeschen'),
                    label: AppL10n.t(context, 'filter_clear_all'),
                    expand: true,
                    onPressed: onAlleLoeschen,
                  ),
                ),
                const SizedBox(width: AppSizes.sm),
                Expanded(
                  child: VoxButton.primary(
                    key: ValueKey('${name}_filter_anzeigen'),
                    label: anzeigen,
                    expand: true,
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}
