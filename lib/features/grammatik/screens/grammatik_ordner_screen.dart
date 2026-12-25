// FILE: lib/features/grammatik/screens/grammatik_ordner_screen.dart
// PURPOSE: Ein Ordner des Bereichs Grammatik als eigene Seite, z. B.
//          Verben › Reflexive Verben › A2 (Lukas 2026-12-25). Route
//          /grammatik/ordner/:ansicht?pfad=verben/reflexive_verben/a2.
//          In einem Niveau-Ordner der Ansicht «Niveau» oben der Niveau-Test.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/widgets/ordner_zeile.dart';
import '../controllers/grammar_catalog_controller.dart';
import '../controllers/grammar_controller.dart';
import '../models/grammar_catalog.dart';
import '../models/grammatik_ordner.dart';
import '../widgets/ordner_inhalt.dart';
import 'grammatik_niveautest_screen.dart';

/// Zeilen des Ordners [pfad] im Bereich Grammatik.
List<Widget> grammatikBereichZeilen(BuildContext context,
        GrammatikKatalog katalog, GrammatikAnsicht ansicht, List<String> pfad) =>
    grammatikOrdnerZeilen(
      context,
      katalog,
      ordnerInhalt(katalog, ansicht.ebenen, pfad),
      ortZeigen: !ansicht.ebenen.contains(OrdnerEbene.ordner),
      onOrdner: (o) => context
          .push(AppRoutes.grammatikOrdner(ansicht.name, [...pfad, o.id])),
    );

class GrammatikOrdnerScreen extends ConsumerWidget {
  const GrammatikOrdnerScreen(
      {super.key, required this.ansicht, required this.pfad});

  final GrammatikAnsicht ansicht;
  final List<String> pfad;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final katalog = ref.watch(grammatikKatalogProvider);
    final namen = switch (katalog.valueOrNull) {
      final k? => ordnerNamen(k, ansicht.ebenen, pfad),
      null => const <String>[],
    };
    final niveau =
        pfad.length == 1 && ansicht.ebenen.firstOrNull == OrdnerEbene.niveau
            ? pfad.single
            : null;
    return Scaffold(
      appBar: AppBar(
        title: Text(namen.isEmpty ? 'Grammatik' : namen.last,
            textDirection: TextDirection.ltr),
      ),
      body: katalog.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) =>
            Center(child: Text('${AppL10n.t(context, 'error')}: $e')),
        data: (k) {
          final zeilen = grammatikBereichZeilen(context, k, ansicht, pfad);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (namen.length > 1)
                OrdnerPfad(namen.sublist(0, namen.length - 1),
                    key: const ValueKey('grammatik_pfad')),
              Expanded(
                child: zeilen.isEmpty
                    ? Center(child: Text(AppL10n.t(context, 'empty')))
                    : ListView(
                        padding: const EdgeInsets.all(AppSizes.md),
                        children: [
                          if (niveau != null) NiveauTestKarte(level: niveau),
                          ...zeilen,
                          // Nur, wer früher eigene Lektionen eingetragen hat.
                          if (niveau != null &&
                              (ref
                                          .watch(lessonsByLevelProvider(niveau))
                                          .valueOrNull ??
                                      const [])
                                  .isNotEmpty)
                            OrdnerZeile(
                              name: 'Lektionen & Übungen',
                              untertitel: AppL10n.t(context, 'db_lektionen_sub'),
                              onTap: () => context
                                  .push('${AppRoutes.grammatik}/$niveau'),
                            ),
                        ],
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
