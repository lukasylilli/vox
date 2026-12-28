// FILE: lib/features/vokabular/widgets/wort_symbol_knopf.dart
// PURPOSE: Das große Symbol auf der Wort-Seite und der Mutterkarte: Antippen
//          öffnet die Anleitung genau bei diesem Symbol (Lukas 2026-12-28).
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/grammatikon/grammatikon_katalog.dart';
import '../../../core/grammatikon/grammatikon_painter.dart';
import '../../../core/grammatikon/grammatikon_resolver.dart';
import '../../../core/l10n/app_l10n.dart';

class WortSymbolKnopf extends StatelessWidget {
  const WortSymbolKnopf(this.descriptor, {super.key, this.size = 52});

  final GrammatikonDescriptor descriptor;
  final double size;

  @override
  Widget build(BuildContext context) {
    final symbol = GrammatikonFormSymbol(descriptor, size: size);
    final erklaerung = grammatikonEintragFuer(descriptor);
    if (erklaerung == null) return symbol;
    return Tooltip(
      message: AppL10n.meaning(context,
          fa: 'معنی این علامت', en: 'What this symbol means'),
      child: InkWell(
        key: const ValueKey('wortsymbol_erklaeren'),
        borderRadius: BorderRadius.circular(10),
        onTap: () => context.push(AppRoutes.symbolAnleitungBei(erklaerung.id)),
        child: symbol,
      ),
    );
  }
}
