// FILE: lib/features/fragen/screens/app_anleitung_screen.dart
// PURPOSE: Fragen › راهنمای اپ (Lukas 2026-12-28): Liste der Anleitungen zur
//          App. Neue Anleitung = neuer Eintrag hier + eigene Seite.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/grammatikon/grammatikon_katalog.dart';
import '../../../core/grammatikon/grammatikon_painter.dart';
import '../../../core/l10n/app_l10n.dart';

class AppAnleitungScreen extends StatelessWidget {
  const AppAnleitungScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
            AppL10n.meaning(context, fa: 'راهنمای اپ', en: 'App guide')),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSizes.md),
        children: [
          Card(
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              leading: GrammatikonFormSymbol(
                  grammatikonKatalog.first.eintraege.first.symbol,
                  size: 40),
              title: Text(
                AppL10n.meaning(context,
                    fa: 'راهنمای اشکال', en: 'Guide to the symbols'),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(AppL10n.meaning(context,
                  fa: 'معنی و منطق علامت کنار هر کلمه، با مثال',
                  en: 'What the symbol next to each word means, with examples')),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push(AppRoutes.symbolAnleitung),
            ),
          ),
        ],
      ),
    );
  }
}
