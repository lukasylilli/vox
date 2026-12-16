// FILE: lib/features/dativ_verben/widgets/case_type_badge.dart
import 'package:flutter/material.dart';
import '../../../core/grammatikon/grammatikon_etiketten.dart';
import '../models/dativ_verb.dart';
import '../../../core/constants/vox_colors.dart';
import '../../../core/widgets/deutsch_text.dart';

class CaseTypeBadge extends StatelessWidget {
  const CaseTypeBadge(this.caseType, {super.key, this.small = false});

  final CaseType caseType;
  final bool     small;

  /// Seit 2026-12-16 (Lukas) für alle Typen dieselbe neutrale Etikett-Farbe;
  /// der Unterschied steht im Text (Kasus-Formen ◀/◆ erst nach Freigabe).
  static Color colorFor(CaseType ct, BuildContext context) => VoxColors.etikett;

  @override
  Widget build(BuildContext context) {
    final color   = colorFor(caseType, context);
    final isDark  = Theme.of(context).brightness == Brightness.dark;
    final bgAlpha = isDark ? 0.25 : 0.12;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: small ? 6  : 8,
        vertical  : small ? 2  : 4,
      ),
      decoration: BoxDecoration(
        color       : color.withValues(alpha: bgAlpha),
        borderRadius: BorderRadius.circular(small ? 4 : 6),
        border      : Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          EtikettSymbol(
            GrammatikonEtiketten.kasus(switch (caseType) {
              CaseType.datumOnly               => 'dativ',
              CaseType.dativAkkusativ          => 'dativ_akkusativ',
              CaseType.akkusativOnlyConfusable => 'akkusativ',
            }),
            size: small ? 11 : 14,
            abstand: 4,
          ),
          DeutschText(
            caseType.labelDe,
            ganzeZeile: false, // Abzeichen
            style: TextStyle(
              color     : color,
              fontSize  : small ? 10 : 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}
