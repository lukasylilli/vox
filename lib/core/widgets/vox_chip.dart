// FILE: lib/core/widgets/vox_chip.dart
// STATUS: [x] LIVE (B9 — 2026-07-04)
// PURPOSE: Design System — small semantic chips/dots used inside list cards.
//          CEFR badges themselves are VoxBadge.level (vox_badge.dart) — this
//          file adds the pieces VoxBadge doesn't cover.
import 'package:flutter/material.dart';

import '../constants/vox_colors.dart';
import 'deutsch_text.dart';

/// Register-Etikett («Formell», «Umgangssprachlich», «Informell», «Neutral»)
/// in Listenkarten. Ersetzt seit 2026-12-16 (Lukas) den früheren Farbpunkt:
/// Etiketten sind neutral, der Unterschied steht als Text da.
class VoxRegisterLabel extends StatelessWidget {
  const VoxRegisterLabel({super.key, required this.register});

  final String register;

  @override
  Widget build(BuildContext context) => DeutschText(
        VoxColors.registerEtikett(register),
        ganzeZeile: false, // Etikett
        style: const TextStyle(
          fontSize  : 10,
          fontWeight: FontWeight.w600,
          color     : VoxColors.etikett,
        ),
      );
}

/// Small rounded count pill (e.g. section phrase count in list headers).
class VoxCountPill extends StatelessWidget {
  const VoxCountPill({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color       : cs.primaryContainer,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        '$count',
        style: TextStyle(
          fontSize  : 11,
          fontWeight: FontWeight.w700,
          color     : cs.onPrimaryContainer,
        ),
      ),
    );
  }
}
