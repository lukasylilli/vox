// FILE: lib/core/widgets/such_filter_zeile.dart
// PURPOSE: Design System — Kopf einer Liste mit Filter: Suchfeld, daneben der
//          Filterknopf mit der Zahl aktiver Filter, darunter die Chips. Wie
//          «Alle Wörter»; benutzt von Prüfungen::Übungen und Grammatik.
//          [FilterKnopf] allein: Startseite und globale Suche.
import 'package:flutter/material.dart';

import '../l10n/app_l10n.dart';
import '../utils/formatters.dart';
import 'filter_chip_bar.dart';
import 'vox_button.dart';
import 'vox_search_field.dart';

class SuchFilterZeile extends StatelessWidget {
  const SuchFilterZeile({
    super.key,
    required this.name,
    required this.controller,
    required this.hinweis,
    required this.aktiv,
    required this.onFilter,
    required this.chips,
    required this.onEntfernen,
    required this.onAlleLoeschen,
  });

  /// Vorsilbe der Schlüssel: `<name>_filter_knopf`.
  final String name;
  final TextEditingController controller;
  final String hinweis;

  /// Zahl der aktiven Filter.
  final int aktiv;
  final VoidCallback onFilter;

  /// Beschriftung ⇒ Wert für [onEntfernen].
  final Map<String, String> chips;
  final ValueChanged<String> onEntfernen;
  final VoidCallback onAlleLoeschen;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Row(
            children: [
              Expanded(
                child: VoxSearchField(
                  controller: controller,
                  hint: hinweis,
                  showClear: controller.text.isNotEmpty,
                ),
              ),
              const SizedBox(width: 8),
              FilterKnopf(
                key: ValueKey('${name}_filter_knopf'),
                aktiv: aktiv,
                onPressed: onFilter,
              ),
            ],
          ),
        ),
        if (chips.isNotEmpty) ...[
          const SizedBox(height: 4),
          FilterChipBar(
            activeFilters: chips,
            onRemove: onEntfernen,
            onClearAll: onAlleLoeschen,
          ),
        ],
      ],
    );
  }
}

/// Der Filterknopf neben einem Suchfeld: Zahl der aktiven Filter als Badge,
/// gefüllt, sobald einer aktiv ist.
class FilterKnopf extends StatelessWidget {
  const FilterKnopf({super.key, required this.aktiv, required this.onPressed});

  final int aktiv;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Badge(
      isLabelVisible: aktiv > 0,
      label: Text(Formatters.digits(aktiv)),
      backgroundColor: cs.primary,
      textColor: cs.onPrimary,
      child: VoxIconButton(
        icon: Icons.tune_rounded,
        variant: aktiv == 0 ? VoxIconVariant.outlined : VoxIconVariant.filled,
        tooltip: AppL10n.t(context, 'filter_title'),
        onPressed: onPressed,
      ),
    );
  }
}
