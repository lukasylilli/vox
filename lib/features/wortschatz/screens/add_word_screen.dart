// FILE: lib/features/wortschatz/screens/add_word_screen.dart
// PURPOSE: «Wort hinzufügen» = ein Wort ANFRAGEN (X.7; Text und Links von
//          Lukas 2026-12-22): Nutzer tragen selbst keine Wörter mehr ein,
//          sie schicken sie per Telegram. Adressen nur in app_links.dart.
import 'package:flutter/material.dart';

import '../../../core/constants/app_links.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/utils/external_link_opener.dart';
import '../../../core/widgets/vox_button.dart';

class AddWordScreen extends StatelessWidget {
  const AddWordScreen({super.key, this.oeffnen = openExternalLink});

  /// Öffnet die Adresse (im Test ersetzt).
  final void Function(String url) oeffnen;

  @override
  Widget build(BuildContext context) {
    final sprache = Localizations.localeOf(context).languageCode;
    return Scaffold(
      appBar: AppBar(title: Text(AppL10n.t(context, 'add_word'))),
      body: ListView(
        padding: const EdgeInsets.all(AppSizes.md),
        children: [
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.md),
              child: Column(
                children: [
                  Icon(Icons.telegram,
                      size: AppSizes.iconXl,
                      color: Theme.of(context).colorScheme.primary),
                  const SizedBox(height: AppSizes.md),
                  Text(
                    AppL10n.t(context, 'wort_anfragen_text'),
                    textAlign: TextAlign.center,
                    style: Theme.of(context)
                        .textTheme
                        .bodyLarge
                        ?.copyWith(height: 1.7),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSizes.md),
          VoxButton.primary(
            key: const ValueKey('wort_anfragen'),
            label: AppL10n.t(context, 'hier_klicken'),
            icon: Icons.send_rounded,
            size: VoxButtonSize.large,
            expand: true,
            onPressed: () => oeffnen(AppLinks.wortAnfragen(sprache)),
          ),
        ],
      ),
    );
  }
}
