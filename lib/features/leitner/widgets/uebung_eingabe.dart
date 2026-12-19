// FILE: lib/features/leitner/widgets/uebung_eingabe.dart
// PHASE: X.5 — Antwortformen ohne Auswahl (Lukas 2026-12-07)
// PURPOSE: Zwei Eingaben, gebraucht in der Prüfung nach Lektionen:
//          · UebungTippFeld   — Antwort tippen, «prüfen» — nur mit der
//            eigenen Tastatur (Lukas 2026-12-13: keine Buchstaben-Knöpfe)
//          · UebungBausteine  — Bausteine in Reihenfolge antippen
//          Lukas 2026-12-07: Fragen, deren Antwort man der Frage ansieht
//          (suchen nach ⇒ «die Suche nach»), sind nie Auswahl — getippt.
import 'package:flutter/material.dart';

import '../../../core/constants/app_sizes.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/widgets/vox_button.dart';

class UebungTippFeld extends StatefulWidget {
  const UebungTippFeld(
      {super.key, required this.onAntwort, this.felder = const []});
  final ValueChanged<String> onAntwort;

  /// Mehrere Felder (Deck ①, nva_formen): je Feld eine Beschriftung; die
  /// Antwort sind die Felder mit «\n» verbunden. Leer ⇒ ein Feld.
  final List<String> felder;

  @override
  State<UebungTippFeld> createState() => _UebungTippFeldState();
}

class _UebungTippFeldState extends State<UebungTippFeld> {
  late final List<TextEditingController> _c = [
    for (var i = 0; i < (widget.felder.isEmpty ? 1 : widget.felder.length); i++)
      TextEditingController()
  ];

  @override
  void dispose() {
    for (final c in _c) {
      c.dispose();
    }
    super.dispose();
  }

  void _senden() => widget.onAntwort([for (final c in _c) c.text].join('\n'));

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < _c.length; i++) ...[
            if (i > 0) const SizedBox(height: AppSizes.sm),
            TextField(
              key: ValueKey(i == 0 ? 'uebung_tippfeld' : 'uebung_tippfeld_$i'),
              controller: _c[i],
              textDirection: TextDirection.ltr,
              autocorrect: false,
              enableSuggestions: false,
              decoration: InputDecoration(
                  border: const OutlineInputBorder(),
                  labelText:
                      widget.felder.isEmpty ? null : widget.felder[i],
                  hintText: AppL10n.t(context, 'uebung_schreiben')),
              onSubmitted: i == _c.length - 1 ? (_) => _senden() : null,
            ),
          ],
          const SizedBox(height: AppSizes.md),
          VoxButton.primary(
            label: AppL10n.t(context, 'uebung_pruefen'),
            onPressed: _senden,
          ),
        ],
      );
}

class UebungBausteine extends StatefulWidget {
  const UebungBausteine(
      {super.key, required this.bausteine, required this.onAntwort});
  final List<String> bausteine;
  final ValueChanged<String> onAntwort;

  @override
  State<UebungBausteine> createState() => _UebungBausteineState();
}

class _UebungBausteineState extends State<UebungBausteine> {
  final _gelegt = <int>[];

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Wrap(
            alignment: WrapAlignment.center,
            textDirection: TextDirection.ltr,
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < _gelegt.length; i++)
                InputChip(
                  label: Text(widget.bausteine[_gelegt[i]]),
                  onPressed: () => setState(() => _gelegt.removeAt(i)),
                ),
            ],
          ),
          const Divider(height: AppSizes.xl),
          Wrap(
            alignment: WrapAlignment.center,
            textDirection: TextDirection.ltr,
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < widget.bausteine.length; i++)
                if (!_gelegt.contains(i))
                  ActionChip(
                    label: Text(widget.bausteine[i]),
                    onPressed: () {
                      setState(() => _gelegt.add(i));
                      if (_gelegt.length == widget.bausteine.length) {
                        widget.onAntwort(
                            [for (final j in _gelegt) widget.bausteine[j]]
                                .join(' '));
                      }
                    },
                  ),
            ],
          ),
        ],
      );
}
