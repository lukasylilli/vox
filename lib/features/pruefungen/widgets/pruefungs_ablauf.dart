// FILE: lib/features/pruefungen/widgets/pruefungs_ablauf.dart
// PURPOSE: DER Ablauf jeder VOX-Prüfung mit Zeit je Frage (Lukas 2026-12-07,
//          gemeinsam seit 2026-12-25): Lektionen der Buch-Decks und
//          Grammatikprüfung. Uhr je Frage (Zeit um ⇒ falsch), Lösung wird nie
//          gezeigt, nur bis zur letzten Frage zählt es: [onFertig] kommt genau
//          einmal am Ende; Abbrechen fragt nach und meldet nichts.
//          Die Frage selbst zeichnet der Aufrufer ([frage]).
import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/constants/app_sizes.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/vox_button.dart';
import '../../../core/widgets/vox_dialog.dart';

class PruefungsAblauf extends StatefulWidget {
  const PruefungsAblauf({
    super.key,
    required this.titel,
    required this.anzahl,
    required this.sekundenJeFrage,
    required this.frage,
    required this.onFertig,
  });

  final String titel;
  final int anzahl;
  final int sekundenJeFrage;

  /// Zeichnet Frage [i] (ab 0); [antwort] genau einmal mit richtig/falsch.
  final Widget Function(
      BuildContext context, int i, ValueChanged<bool> antwort) frage;

  /// Am Ende der letzten Frage: Punkte und Dauer.
  final void Function(int richtig, int dauerSekunden) onFertig;

  @override
  State<PruefungsAblauf> createState() => _PruefungsAblaufState();
}

class _PruefungsAblaufState extends State<PruefungsAblauf> {
  int _i = 0;
  int _richtig = 0;
  late int _rest = widget.sekundenJeFrage;
  Timer? _uhr;
  final DateTime _beginn = DateTime.now();

  bool get _amEnde => _i >= widget.anzahl;

  @override
  void initState() {
    super.initState();
    _uhrStarten();
  }

  @override
  void dispose() {
    _uhr?.cancel();
    super.dispose();
  }

  void _uhrStarten() {
    _uhr?.cancel();
    _rest = widget.sekundenJeFrage;
    if (_amEnde) return;
    _uhr = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_rest <= 1) {
        _antworten(_i, false); // Zeit um ⇒ falsch
      } else {
        setState(() => _rest--);
      }
    });
  }

  void _antworten(int i, bool ok) {
    if (i != _i || _amEnde) return; // jede Frage zählt nur einmal
    setState(() {
      if (ok) _richtig++;
      _i++;
    });
    if (_amEnde) {
      _uhr?.cancel();
      widget.onFertig(
          _richtig, DateTime.now().difference(_beginn).inSeconds);
    } else {
      _uhrStarten();
    }
  }

  Future<bool> _verlassenErlaubt() async {
    if (_amEnde) return true;
    return VoxDialog.confirm(
      context,
      title: AppL10n.t(context, 'lektion_abbrechen_titel'),
      message: AppL10n.t(context, 'lektion_abbrechen_text'),
      confirmLabel: 'lektion_abbrechen_ja',
    );
  }

  @override
  Widget build(BuildContext context) {
    final n = widget.anzahl;
    if (_amEnde) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.titel)),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.emoji_events_rounded, size: 64),
              const SizedBox(height: AppSizes.md),
              Text('${Formatters.digits(_richtig)} / ${Formatters.digits(n)}',
                  key: const ValueKey('lektion_ergebnis'),
                  style: Theme.of(context).textTheme.headlineMedium),
              if (n > 0) Text(Formatters.percent(_richtig / n)),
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

    final theme = Theme.of(context);
    final knapp = _rest <= 10 ? Colors.red.shade700 : null;
    final i = _i;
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
          title: Text('${widget.titel} · ${Formatters.digits(i + 1)}/'
              '${Formatters.digits(n)}'),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(4),
            child: LinearProgressIndicator(value: i / n),
          ),
        ),
        body: ListView(
          // Je Frage neu: beginnt immer oben.
          key: ValueKey('pruefung_frage_$i'),
          padding: const EdgeInsets.all(AppSizes.lg),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.timer_outlined, color: knapp),
                const SizedBox(width: 4),
                Text(Formatters.digits(_rest),
                    key: const ValueKey('lektion_uhr'),
                    style: theme.textTheme.titleMedium?.copyWith(
                        color: knapp, fontWeight: FontWeight.w800)),
              ],
            ),
            const SizedBox(height: AppSizes.sm),
            widget.frage(context, i, (ok) => _antworten(i, ok)),
          ],
        ),
      ),
    );
  }
}
