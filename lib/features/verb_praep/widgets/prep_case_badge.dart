// FILE: lib/features/verb_praep/widgets/prep_case_badge.dart
// PURPOSE: Small chip badge showing preposition case (Akkusativ/Dativ)
import 'package:flutter/material.dart';
import '../../../core/grammatikon/grammatikon_etiketten.dart';
import '../../../core/constants/vox_colors.dart';

import '../models/verb_praep.dart';
import '../../../core/l10n/app_l10n.dart';

class PrepCaseBadge extends StatelessWidget {
  const PrepCaseBadge(this.prepCase, {super.key});
  final PrepositionCase prepCase;

  // Kasus-Etikett: neutral, Unterschied nur im Text (Lukas 2026-12-16).
  static Color _color(PrepositionCase c) => VoxColors.etikett;

  @override
  Widget build(BuildContext context) {
    final color = _color(prepCase);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color       : color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
        border      : Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          EtikettSymbol(
            GrammatikonEtiketten.kasus(switch (prepCase) {
              PrepositionCase.akkusativ => 'akkusativ',
              PrepositionCase.dativ     => 'dativ',
            }),
            size: 13,
            abstand: 4,
          ),
          Text(
            AppL10n.t(context, prepCase.labelFa),
            style: TextStyle(
              fontSize  : 11,
              fontWeight: FontWeight.w700,
              color     : color,
            ),
          ),
        ],
      ),
    );
  }
}
