// FILE: lib/features/leitner/screens/lektion_pruefung_screen.dart
// PHASE: X.5 — Entscheidung 8c (Lukas 2026-12-07, docs/zukunft/UEBUNGEN.md)
// PURPOSE: Prüfung nach Lektionen eines Buch-Decks — wie eine echte Prüfung:
//          · [LektionenScreen]: die Lektionen (je 20 Karten) mit bestem
//            Ergebnis; erreichbar aus Auswendiglernen (Deck-Seite) UND aus
//            Prüfungen.
//          · [LektionsPruefungScreen]: alle Fragen der Lektion (dieselben wie
//            Übungen/Leitner, immer als Auswahl), 30 Sekunden je Frage; die
//            richtige Antwort wird nie gezeigt. Nur wer bis zur letzten Frage
//            geht, bekommt ein Ergebnis (Punkte, in Selbstlernen sichtbar);
//            Abbrechen speichert nichts. Der Leitner bleibt unberührt.
import 'dart:async';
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
import '../../pruefungen/controllers/pruefungs_ergebnisse_controller.dart';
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
    return Scaffold(
      appBar: AppBar(title: Text(buchTitel(buchDeckId))),
      body: lektionen.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (l) => l.isEmpty
            ? Center(child: Text(AppL10n.t(context, 'lektion_keine')))
            : ListView.separated(
                padding: const EdgeInsets.all(AppSizes.md),
                itemCount: l.length,
                separatorBuilder: (_, _) => const SizedBox(height: AppSizes.sm),
                itemBuilder: (_, i) {
                  final nr = i + 1;
                  final schluessel = lektionsSchluessel(buchDeckId, nr);
                  final eigene = ergebnisse.where((e) =>
                      e.art == pruefungsArtLektion && e.niveau == schluessel);
                  final beste = eigene.isEmpty
                      ? null
                      : eigene.reduce((a, b) => a.anteil >= b.anteil ? a : b);
                  return Card(
                    child: ListTile(
                      key: ValueKey('lektion_$nr'),
                      leading: CircleAvatar(child: Text(Formatters.digits(nr))),
                      title: Text(AppL10n.tf(
                          context, 'lektion_n', {'n': Formatters.digits(nr)})),
                      subtitle: Text(AppL10n.tf(context, 'lektion_woerter_n',
                          {'n': Formatters.digits(l[i].length)})),
                      trailing: beste == null
                          ? const Icon(Icons.play_arrow_rounded)
                          : Text(Formatters.percent(beste.anteil),
                              style: Theme.of(context).textTheme.titleMedium),
                      onTap: () async {
                        final ok = await VoxDialog.confirm(
                          context,
                          title: AppL10n.tf(context, 'lektion_n',
                              {'n': Formatters.digits(nr)}),
                          message: AppL10n.t(context, 'lektion_regeln'),
                          confirmLabel: 'lektion_start',
                        );
                        if (!ok || !context.mounted) return;
                        await Navigator.of(context).push(MaterialPageRoute<void>(
                            builder: (_) => LektionsPruefungScreen(
                                buchDeckId: buchDeckId,
                                nummer: nr,
                                karten: l[i])));
                      },
                    ),
                  );
                },
              ),
      ),
    );
  }
}

class LektionsPruefungScreen extends ConsumerStatefulWidget {
  const LektionsPruefungScreen({
    super.key,
    required this.buchDeckId,
    required this.nummer,
    required this.karten,
  });
  final String buchDeckId;
  final int nummer;
  final List<String> karten;

  @override
  ConsumerState<LektionsPruefungScreen> createState() =>
      _LektionsPruefungScreenState();
}

class _LektionsPruefungScreenState
    extends ConsumerState<LektionsPruefungScreen> {
  List<UebungFrage> _fragen = [];
  bool _geladen = false;
  int _i = 0;
  int _richtig = 0;
  int _rest = lektionSekundenJeFrage;
  Timer? _uhr;
  DateTime? _beginn;
  bool _fertig = false;

  @override
  void initState() {
    super.initState();
    _laden();
  }

  @override
  void dispose() {
    _uhr?.cancel();
    super.dispose();
  }

  Future<void> _laden() async {
    final byId = await ref.read(vokabIndexByIdProvider.future);
    final f = lektionsFragen(widget.karten, byId, zufall: Random());
    if (!mounted) return;
    setState(() {
      _fragen = f;
      _geladen = true;
      _beginn = DateTime.now();
    });
    _uhrStarten();
  }

  void _uhrStarten() {
    _uhr?.cancel();
    _rest = lektionSekundenJeFrage;
    if (_i >= _fragen.length) return;
    _uhr = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_rest <= 1) {
        _antworten(null); // Zeit um ⇒ falsch
      } else {
        setState(() => _rest--);
      }
    });
  }

  void _antworten(String? a) {
    if (_i >= _fragen.length) return;
    final ok = a != null && _fragen[_i].richtig(a);
    setState(() {
      if (ok) _richtig++;
      _i++;
    });
    if (_i >= _fragen.length) {
      _uhr?.cancel();
      _speichern();
    } else {
      _uhrStarten();
    }
  }

  /// Nur am Ende — wer vorher geht, für den wird nichts gespeichert.
  void _speichern() {
    if (_fertig) return;
    _fertig = true;
    final jetzt = DateTime.now();
    final n = _fragen.length;
    ref.read(pruefungsErgebnisseProvider.notifier).merken(PruefungsErgebnis(
          id: neuePruefungsId(),
          art: pruefungsArtLektion,
          niveau: lektionsSchluessel(widget.buchDeckId, widget.nummer),
          fassung: 1,
          am: jetzt.toUtc(),
          dauerSekunden:
              _beginn == null ? null : jetzt.difference(_beginn!).inSeconds,
          zeitLimitSekunden: n * lektionSekundenJeFrage,
          punkte: _richtig,
          maxPunkte: n,
          teile: {teilWortschatz: PruefungsTeil(punkte: _richtig, maxPunkte: n)},
        ));
  }

  Future<bool> _verlassenErlaubt() async {
    if (!_geladen || _fragen.isEmpty || _i >= _fragen.length) return true;
    return VoxDialog.confirm(
      context,
      title: AppL10n.t(context, 'lektion_abbrechen_titel'),
      message: AppL10n.t(context, 'lektion_abbrechen_text'),
      confirmLabel: 'lektion_abbrechen_ja',
    );
  }

  @override
  Widget build(BuildContext context) {
    final titel = '${buchTitel(widget.buchDeckId)} · '
        '${AppL10n.tf(context, 'lektion_n', {'n': Formatters.digits(widget.nummer)})}';
    if (!_geladen) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_fragen.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(titel)),
        body: Center(child: Text(AppL10n.t(context, 'lektion_keine'))),
      );
    }
    if (_i >= _fragen.length) {
      return Scaffold(
        appBar: AppBar(title: Text(titel)),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.emoji_events_rounded, size: 64),
              const SizedBox(height: AppSizes.md),
              Text(
                  '${Formatters.digits(_richtig)} / '
                  '${Formatters.digits(_fragen.length)}',
                  key: const ValueKey('lektion_ergebnis'),
                  style: Theme.of(context).textTheme.headlineMedium),
              Text(Formatters.percent(_richtig / _fragen.length)),
              const SizedBox(height: AppSizes.sm),
              Text(AppL10n.t(context, 'lektion_gespeichert'),
                  textAlign: TextAlign.center),
              const SizedBox(height: AppSizes.lg),
              VoxButton.primary(
                label: AppL10n.t(context, 'uebung_fertig'),
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ],
          ),
        ),
      );
    }

    final f = _fragen[_i];
    final theme = Theme.of(context);
    final fa = AppL10n.isFa(context);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _verlassenErlaubt() && context.mounted) {
          _uhr?.cancel();
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text('$titel · ${Formatters.digits(_i + 1)}/'
              '${Formatters.digits(_fragen.length)}'),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(4),
            child: LinearProgressIndicator(value: _i / _fragen.length),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.all(AppSizes.lg),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.timer_outlined,
                    color: _rest <= 10 ? Colors.red.shade700 : null),
                const SizedBox(width: 4),
                Text(Formatters.digits(_rest),
                    key: const ValueKey('lektion_uhr'),
                    style: theme.textTheme.titleMedium?.copyWith(
                        color: _rest <= 10 ? Colors.red.shade700 : null,
                        fontWeight: FontWeight.w800)),
              ],
            ),
            const SizedBox(height: AppSizes.sm),
            Text(AppL10n.t(context, 'uebung_${f.uebung}'),
                textAlign: TextAlign.center,
                style: theme.textTheme.labelLarge),
            if (f.hinweis != null) ...[
              const SizedBox(height: AppSizes.sm),
              Text(f.hinweis![fa ? 'fa' : 'en'] ?? f.hinweis!.values.first,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium),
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
                  key: ValueKey('tipp_$_i'),
                  felder: f.felder,
                  onAntwort: _antworten)
            else if (f.ordnen)
              UebungBausteine(
                  key: ValueKey('bausteine_$_i'),
                  bausteine: f.bausteine,
                  onAntwort: _antworten)
            else
            for (final o in f.optionen)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSizes.sm),
                child: VoxButton.secondary(
                  key: ValueKey('lektion_option_$o'),
                  label: f.zeige(o, fa),
                  expand: true,
                  size: VoxButtonSize.large,
                  onPressed: () => _antworten(o),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
