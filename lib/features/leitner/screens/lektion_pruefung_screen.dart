// FILE: lib/features/leitner/screens/lektion_pruefung_screen.dart
// PHASE: X.5 — Entscheidung 8c (Lukas 2026-12-07, docs/zukunft/UEBUNGEN.md)
// PURPOSE: Prüfung nach Lektionen eines Buch-Decks — wie eine echte Prüfung:
//          · [LektionenScreen]: Prüfungen eines Decks — Karten und, wenn das
//            Deck Grammatik-Lektionen hat, deren Grammatikprüfungen (Lukas
//            2026-12-26). Ordner je Niveau (Lukas 2026-12-24), darin
//            die Lektionen (je 20 Karten) mit bestem Ergebnis; erreichbar aus Auswendiglernen (Deck-Seite) UND aus
//            Prüfungen.
//          · [LektionsPruefungScreen]: alle Fragen der Lektion (dieselben wie
//            Übungen/Leitner, immer als Auswahl), 30 Sekunden je Frage; die
//            richtige Antwort wird nie gezeigt. Nur wer bis zur letzten Frage
//            geht, bekommt ein Ergebnis (Punkte, in Selbstlernen sichtbar);
//            Abbrechen speichert nichts. Der Leitner bleibt unberührt.
//            Uhr, Abbruch und Ergebnis: PruefungsAblauf (gemeinsam mit der
//            Grammatikprüfung).
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/backup/pruefungs_ergebnis.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/vox_button.dart';
import '../../../core/widgets/vox_dialog.dart';
import '../../auswendiglernen/data/auswendig_decks.dart';
import '../../grammatik/controllers/grammar_catalog_controller.dart';
import '../../grammatik/controllers/grammatik_pruefung_controller.dart';
import '../../grammatik/screens/grammatik_pruefung_screen.dart'
    show grammatikPruefungsOrdner;
import '../../pruefungen/controllers/pruefungs_ergebnisse_controller.dart';
import '../../pruefungen/widgets/pruefungs_ablauf.dart';
import '../../pruefungen/widgets/pruefungs_ordner.dart';
import '../../vokabular/controllers/vokabular_controller.dart';
import '../controllers/leitner_controller.dart';
import '../data/lektion_pruefung.dart';
import '../data/standard_decks.dart' show standardDeckPraefix;
import '../data/uebung_fragen.dart';
import '../widgets/uebung_eingabe.dart';

/// Anzeigename eines Buch-Decks (Prüfungen, Selbstlernen) — derselbe Name wie
/// in Auswendiglernen, einzige Quelle: auswendig_decks.dart.
String buchTitel(String buchDeckId) {
  const vorne = '${standardDeckPraefix}buch:';
  if (!buchDeckId.startsWith(vorne)) return buchDeckId;
  final thema = buchDeckId.substring(vorne.length);
  for (final d in [...lernDecks, ...pruefungsDecks]) {
    if (d.lektionen && d.thema == thema) return d.titleDe;
  }
  return thema;
}

class LektionenScreen extends ConsumerWidget {
  const LektionenScreen({super.key, required this.buchDeckId});
  final String buchDeckId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lektionen = ref.watch(lektionenProvider(buchDeckId));
    final ergebnisse =
        ref.watch(pruefungsErgebnisseProvider).valueOrNull ?? const [];
    final beste = <String, double>{};
    for (final e in ergebnisse) {
      final s = e.niveau;
      if (e.art != pruefungsArtLektion || s == null) continue;
      if (e.anteil >= (beste[s] ?? 0)) beste[s] = e.anteil;
    }
    // Prüfungen der Grammatik dieses Decks (Lukas 2026-12-26): dieselben wie
    // in Prüfungen › Grammatikprüfung. Ein Deck ohne Grammatik-Lektionen hat
    // keine — dann steht hier auch nichts davon.
    final thema = buchDeckId.split(':').last;
    final grammatik = ref.watch(grammatikPruefungenProvider);
    final deckGrammatik = [
      for (final p in grammatik.valueOrNull?.values ??
          const <GrammatikPruefung>[])
        if (p.lektion.decks.contains(thema)) p,
    ];
    return Scaffold(
      appBar: AppBar(title: Text(buchTitel(buchDeckId))),
      body: lektionen.isLoading || grammatik.isLoading
          ? const Center(child: CircularProgressIndicator())
          : lektionen.when(
              loading: () => const SizedBox.shrink(),
              error: (e, _) => Center(child: Text('$e')),
              data: (l) => l.isEmpty && deckGrammatik.isEmpty
                  ? Center(child: Text(AppL10n.t(context, 'lektion_keine')))
                  : ListView(
                      padding: const EdgeInsets.all(AppSizes.md),
                      children: [
                        if (deckGrammatik.isNotEmpty && l.isNotEmpty)
                          _Bereich('Wörter und Sätze',
                              AppL10n.t(context, 'pruefung_karten')),
                        for (final (i, e) in l.entries.indexed)
                          _NiveauOrdner(
                            buchDeckId: buchDeckId,
                            niveau: e.key,
                            lektionen: e.value,
                            beste: beste,
                            // Mit zwei Bereichen alles zu: beide sind sofort
                            // zu sehen.
                            offen: i == 0 && deckGrammatik.isEmpty,
                          ),
                        if (deckGrammatik.isNotEmpty) ...[
                          _Bereich('Grammatik', AppL10n.t(context, 'gp_titel')),
                          ...grammatikPruefungsOrdner(
                            context,
                            deckGrammatik,
                            katalog: ref
                                .watch(grammatikKatalogProvider)
                                .valueOrNull,
                            beste: besteGrammatikErgebnisse(ergebnisse),
                          ),
                        ],
                      ],
                    ),
            ),
    );
  }
}

/// Überschrift über den Ordnern eines Bereichs (Karten · Grammatik).
class _Bereich extends StatelessWidget {
  const _Bereich(this.titleDe, this.titel);
  final String titleDe;
  final String titel;

  @override
  Widget build(BuildContext context) => Padding(
        key: ValueKey('pruefung_bereich_$titleDe'),
        padding: const EdgeInsets.fromLTRB(
            AppSizes.xs, AppSizes.sm, AppSizes.xs, AppSizes.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(titleDe,
                textDirection: TextDirection.ltr,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800)),
            Text(titel, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      );
}

/// Ein Niveau-Ordner mit den Lektionen dieses Niveaus.
class _NiveauOrdner extends StatelessWidget {
  const _NiveauOrdner({
    required this.buchDeckId,
    required this.niveau,
    required this.lektionen,
    required this.beste,
    required this.offen,
  });

  final String buchDeckId;
  final String niveau;
  final List<List<String>> lektionen;

  /// Lektionsschlüssel → bestes Ergebnis (Anteil).
  final Map<String, double> beste;
  final bool offen;

  @override
  Widget build(BuildContext context) {
    double? ergebnis(int nr) =>
        beste[lektionsSchluessel(buchDeckId, niveau, nr)];
    return PruefungsOrdner(
      niveau: niveau,
      anzahl: lektionen.length,
      gemacht: [
        for (var nr = 1; nr <= lektionen.length; nr++)
          if (ergebnis(nr) != null) nr,
      ].length,
      offen: offen,
      children: [
        for (var nr = 1; nr <= lektionen.length; nr++)
          _zeile(context, nr, ergebnis(nr)),
      ],
    );
  }

  Widget _zeile(BuildContext context, int nr, double? ergebnis) {
    final karten = lektionen[nr - 1];
    final name =
        AppL10n.tf(context, 'lektion_n', {'n': Formatters.digits(nr)});
    return PruefungsZeile(
      key: ValueKey('lektion_${niveau}_$nr'),
      nummer: nr,
      titel: Text(name),
      untertitel: AppL10n.tf(context, 'lektion_woerter_n',
          {'n': Formatters.digits(karten.length)}),
      ergebnis: ergebnis,
      onTap: () async {
        final ok = await VoxDialog.confirm(
          context,
          title: niveau.isEmpty ? name : '$niveau · $name',
          message: AppL10n.t(context, 'lektion_regeln'),
          confirmLabel: 'lektion_start',
        );
        if (!ok || !context.mounted) return;
        await Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => LektionsPruefungScreen(
                buchDeckId: buchDeckId,
                niveau: niveau,
                nummer: nr,
                karten: karten)));
      },
    );
  }
}

class LektionsPruefungScreen extends ConsumerStatefulWidget {
  const LektionsPruefungScreen({
    super.key,
    required this.buchDeckId,
    required this.niveau,
    required this.nummer,
    required this.karten,
  });
  final String buchDeckId;
  final String niveau;
  final int nummer;
  final List<String> karten;

  @override
  ConsumerState<LektionsPruefungScreen> createState() =>
      _LektionsPruefungScreenState();
}

class _LektionsPruefungScreenState
    extends ConsumerState<LektionsPruefungScreen> {
  List<UebungFrage>? _fragen;

  @override
  void initState() {
    super.initState();
    _laden();
  }

  Future<void> _laden() async {
    final byId = await ref.read(vokabIndexByIdProvider.future);
    final f = lektionsFragen(widget.karten, byId, zufall: Random());
    if (mounted) setState(() => _fragen = f);
  }

  /// Nur am Ende — wer vorher geht, für den wird nichts gespeichert.
  void _speichern(int n, int richtig, int dauer) {
    ref.read(pruefungsErgebnisseProvider.notifier).merken(PruefungsErgebnis(
          id: neuePruefungsId(),
          art: pruefungsArtLektion,
          niveau: lektionsSchluessel(
              widget.buchDeckId, widget.niveau, widget.nummer),
          fassung: 2, // 2 = Lektionen je Niveau (2026-12-24)
          am: DateTime.now().toUtc(),
          dauerSekunden: dauer,
          zeitLimitSekunden: n * lektionSekundenJeFrage,
          punkte: richtig,
          maxPunkte: n,
          teile: {teilWortschatz: PruefungsTeil(punkte: richtig, maxPunkte: n)},
        ));
  }

  @override
  Widget build(BuildContext context) {
    final titel = '${buchTitel(widget.buchDeckId)} · '
        '${widget.niveau.isEmpty ? '' : '${widget.niveau} · '}'
        '${AppL10n.tf(context, 'lektion_n', {'n': Formatters.digits(widget.nummer)})}';
    final fragen = _fragen;
    if (fragen == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (fragen.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(titel)),
        body: Center(child: Text(AppL10n.t(context, 'lektion_keine'))),
      );
    }
    return PruefungsAblauf(
      titel: titel,
      anzahl: fragen.length,
      sekundenJeFrage: lektionSekundenJeFrage,
      frage: (context, i, antwort) => _frage(context, i, fragen[i], antwort),
      onFertig: (richtig, dauer) => _speichern(fragen.length, richtig, dauer),
    );
  }

  Widget _frage(BuildContext context, int i, UebungFrage f,
      ValueChanged<bool> antwort) {
    void antworten(String a) => antwort(f.richtig(a));
    final theme = Theme.of(context);
    final fa = AppL10n.isFa(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(AppL10n.t(context, 'uebung_${f.uebung}'),
            textAlign: TextAlign.center, style: theme.textTheme.labelLarge),
        if (f.hinweis != null) ...[
          const SizedBox(height: AppSizes.sm),
          Text(f.hinweis![fa ? 'fa' : 'en'] ?? f.hinweis!.values.first,
              textAlign: TextAlign.center, style: theme.textTheme.bodyMedium),
        ],
        const SizedBox(height: AppSizes.md),
        Text(f.frage,
            textAlign: TextAlign.center,
            textDirection: TextDirection.ltr,
            style: theme.textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w800)),
        // Regel Lukas 2026-12-20: was genau getippt wird.
        if (f.antwortForm case final form?) ...[
          const SizedBox(height: AppSizes.sm),
          Text(form[fa ? 'fa' : 'en'] ?? '',
              key: const ValueKey('pruefung_antwortform'),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600)),
        ],
        const SizedBox(height: AppSizes.lg),
        // Lukas 2026-12-07: offensichtliche Antworten werden getippt,
        // die Reihenfolge mit Bausteinen gelegt.
        if (f.schreiben)
          UebungTippFeld(
              key: ValueKey('tipp_$i'),
              felder: f.felder,
              onAntwort: antworten)
        else if (f.ordnen)
          UebungBausteine(
              key: ValueKey('bausteine_$i'),
              bausteine: f.bausteine,
              onAntwort: antworten)
        else
          for (final o in f.optionen)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSizes.sm),
              child: VoxButton.secondary(
                key: ValueKey('lektion_option_$o'),
                label: f.zeige(o, fa),
                expand: true,
                size: VoxButtonSize.large,
                onPressed: () => antworten(o),
              ),
            ),
      ],
    );
  }
}
