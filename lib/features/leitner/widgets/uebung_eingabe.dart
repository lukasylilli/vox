// FILE: lib/features/leitner/widgets/uebung_eingabe.dart
// PHASE: X.5 — Antwortformen ohne Auswahl (Lukas 2026-12-07)
// PURPOSE: Zwei Eingaben, gebraucht in der Prüfung nach Lektionen:
//          · UebungTippFeld   — Antwort tippen (mit ä ö ü ß), «prüfen»
//          · UebungBausteine  — Bausteine in Reihenfolge antippen
//          Lukas 2026-12-07: Fragen, deren Antwort man der Frage ansieht
//          (suchen nach ⇒ «die Suche nach»), sind nie Auswahl — getippt.
import 'package:flutter/material.dart';

import '../../../core/constants/app_sizes.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/widgets/vox_button.dart';

class UebungTippFeld extends StatefulWidget {
  const UebungTippFeld({super.key, required this.onAntwort});
  final ValueChanged<String> onAntwort;

  @override
  State<UebungTippFeld> createState() => _UebungTippFeldState();
}

class _UebungTippFeldState extends State<UebungTippFeld> {
  final _c = TextEditingController();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _zeichen(String z) {
    final t = _c.text;
    final sel = _c.selection;
    final pos = sel.isValid ? sel.start : t.length;
    _c.value = TextEditingValue(
      text: t.replaceRange(pos, sel.isValid ? sel.end : t.length, z),
      selection: TextSelection.collapsed(offset: pos + 1),
    );
  }

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            key: const ValueKey('uebung_tippfeld'),
            controller: _c,
            textDirection: TextDirection.ltr,
            autocorrect: false,
            enableSuggestions: false,
            decoration: InputDecoration(
                border: const OutlineInputBorder(),
                hintText: AppL10n.t(context, 'uebung_schreiben')),
            onSubmitted: widget.onAntwort,
          ),
          const SizedBox(height: AppSizes.sm),
          Wrap(
            spacing: 8,
            alignment: WrapAlignment.center,
            children: [
              for (final z in const ['ä', 'ö', 'ü', 'ß'])
                ActionChip(label: Text(z), onPressed: () => _zeichen(z)),
            ],
          ),
          const SizedBox(height: AppSizes.md),
          VoxButton.primary(
            label: AppL10n.t(context, 'uebung_pruefen'),
            onPressed: () => widget.onAntwort(_c.text),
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
