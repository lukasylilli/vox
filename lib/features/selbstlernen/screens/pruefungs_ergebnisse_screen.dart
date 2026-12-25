// FILE: lib/features/selbstlernen/screens/pruefungs_ergebnisse_screen.dart
// PHASE: X.5 — Entscheidung 8c (Lukas 2026-12-07): «نمره در Selbstlernen
//        ثبت می‌شود» — hier stehen die Ergebnisse aller abgeschlossenen
//        Prüfungen (Lektionsprüfungen der Buch-Decks, Grammatikprüfung,
//        Grammatik-Niveau-Test),
//        neueste zuerst. Nur Anzeige; gespeichert wird beim Prüfungsende
//        (`pruefungsErgebnisseProvider`, Teil der Sicherung).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/backup/pruefungs_ergebnis.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/utils/formatters.dart';
import '../../grammatik/controllers/grammar_catalog_controller.dart';
import '../../grammatik/models/grammar_catalog.dart';
import '../../leitner/data/lektion_pruefung.dart';
import '../../leitner/screens/lektion_pruefung_screen.dart' show buchTitel;
import '../../pruefungen/controllers/pruefungs_ergebnisse_controller.dart';

class PruefungsErgebnisseScreen extends ConsumerWidget {
  const PruefungsErgebnisseScreen({super.key});

  String _titel(BuildContext context, PruefungsErgebnis e,
      GrammatikKatalog? grammatik) {
    if (e.art == pruefungsArtLektion) {
      final l = lektionAusSchluessel(e.niveau);
      if (l != null) {
        final nr = AppL10n.tf(
            context, 'lektion_n', {'n': Formatters.digits(l.nummer)});
        return [
          buchTitel(l.buchDeckId),
          if (l.niveau case final n? when n.isNotEmpty) n,
          nr,
          // Bis 2026-12-24 waren die Lektionen nicht nach Niveau geteilt.
          if (l.niveau == null) AppL10n.t(context, 'lektion_alte_einteilung'),
        ].join(' · ');
      }
    }
    if (e.art == pruefungsArtGrammatikNiveau) {
      return 'Grammatik ${e.niveau ?? ''}'.trim();
    }
    if (e.art == pruefungsArtGrammatikLektion) {
      final l =
          grammatik?.eintraege.where((x) => x.slug == e.niveau).firstOrNull;
      return l == null
          ? 'Grammatikprüfung'
          : 'Grammatikprüfung · ${l.niveau.toUpperCase()} · ${l.de}';
    }
    return e.art;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final liste = ref.watch(pruefungsErgebnisseProvider);
    final grammatik = ref.watch(grammatikKatalogProvider).valueOrNull;
    return Scaffold(
      appBar: AppBar(title: Text(AppL10n.t(context, 'ergebnisse_titel'))),
      body: liste.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (l) {
          final neu = [...l]..sort((a, b) => b.am.compareTo(a.am));
          if (neu.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSizes.lg),
                child: Text(AppL10n.t(context, 'ergebnisse_keine'),
                    textAlign: TextAlign.center),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(AppSizes.md),
            itemCount: neu.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSizes.sm),
            itemBuilder: (_, i) {
              final e = neu[i];
              return Card(
                child: ListTile(
                  title: Text(_titel(context, e, grammatik)),
                  subtitle: Text(Formatters.relativeDate(e.am.toLocal())),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(Formatters.percent(e.anteil),
                          style: Theme.of(context).textTheme.titleMedium),
                      Text('${Formatters.digits(e.punkte.round())} / '
                          '${Formatters.digits(e.maxPunkte.round())}'),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
