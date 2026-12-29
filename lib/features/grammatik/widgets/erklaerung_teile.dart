// FILE: lib/features/grammatik/widgets/erklaerung_teile.dart
// PURPOSE: Erklärung einer Grammatik-Lektion: Text in der Sprache des Nutzers,
//          jeder deutsche Satz auf einer eigenen Karte (Lukas 2026-12-26,
//          docs/REGELN.md 3.12), Wortlisten auf derselben Karte. Die EINE
//          Stelle, die Satzkarten zeichnet — auch in der Einleitung eines
//          Decks (deck_grammatik_screen.dart).
//
// Richtung: Deutsch immer links-nach-rechts am linken Rand, Punkt rechts
// (KlickWortText). Persisch rechts-nach-links am rechten Rand, Punkt links;
// Englisch links — beides kommt von der Richtung der Oberfläche.
//
// Hervorgehoben (`**Wort**`) wird neutral, nie in einer Artikelfarbe: Blau,
// Rot und Grün heißen in VOX der, die, das.
import 'package:flutter/material.dart';

import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/vox_colors.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/widgets/deutsch_text.dart';
import '../../../core/widgets/klick_wort_text.dart';
import '../../../core/widgets/vox_button.dart';
import '../models/grammatik_lektion.dart';
import 'lage_bild.dart';
import 'satz_symbole.dart';

class ErklaerungTeile extends StatelessWidget {
  const ErklaerungTeile(this.teile, {super.key, this.inKarte = false});
  final List<GrammatikTeil> teile;

  /// Steht schon auf einer Karte (Beispielsatz, Rückmeldung einer Übung):
  /// Wortlisten dann ohne eigenen Rahmen.
  final bool inKarte;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final t in teile)
          if (t.istListe && inKarte)
            for (final a in t.analyse)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: WortZeile(a),
              )
          else if (t.istKarte)
            SatzKarte(t)
          else
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text(
                deutschImText(AppL10n.meaning(context, fa: t.fa, en: t.en)),
                style: theme.textTheme.bodyMedium?.copyWith(height: 1.7),
              ),
            ),
      ],
    );
  }
}

class SatzKarte extends StatelessWidget {
  const SatzKarte(this.satz, {super.key});
  final GrammatikTeil satz;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.md, vertical: AppSizes.sm),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: satz.bild.isEmpty
          ? _inhalt(context)
          // Zeichnung immer links, wie der deutsche Satz.
          : Row(
              textDirection: TextDirection.ltr,
              children: [
                LageBild(satz.bild),
                const SizedBox(width: AppSizes.sm),
                Expanded(child: _inhalt(context)),
              ],
            ),
    );
  }

  Widget _inhalt(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final bedeutung = AppL10n.meaning(context, fa: satz.fa, en: satz.en);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (satz.istSatz) _deutsch(theme, cs),
        if (bedeutung.isNotEmpty)
          SizedBox(
            width: double.infinity,
            child: Text(
              deutschImText(bedeutung),
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: cs.onSurfaceVariant, height: 1.6),
            ),
          ),
        SatzSymbole(satz.symbole),
        for (final (i, a) in satz.analyse.indexed)
          Padding(
            padding: EdgeInsets.only(top: i == 0 && satz.istListe ? 0 : 6),
            child: WortZeile(a),
          ),
      ],
    );
  }

  Widget _deutsch(ThemeData theme, ColorScheme cs) {
    final deutsch = KlickWortText(
      satz.de,
      style: theme.textTheme.titleMedium
          ?.copyWith(fontWeight: FontWeight.w600, height: 1.6),
      betont: TextStyle(
        fontWeight: FontWeight.w800,
        backgroundColor: cs.onSurface.withValues(alpha: 0.14),
      ),
    );
    final richtig = satz.richtig;
    if (richtig == null) return deutsch;
    // Zeichen und Satz stehen wie im Deutschen: links beginnend.
    return Row(
      textDirection: TextDirection.ltr,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 4, right: 8),
          child: Icon(
            richtig ? Icons.check_circle : Icons.cancel,
            size: 20,
            color: richtig ? VoxColors.success : cs.error,
          ),
        ),
        Expanded(child: deutsch),
      ],
    );
  }
}

/// Ein deutsches Wort (oder eine kurze Verbindung) im Kästchen, daneben die
/// Bedeutung. Lange Verbindungen brechen um, statt hinauszuragen.
class WortZeile extends StatelessWidget {
  const WortZeile(this.a, {super.key});
  final GrammatikAnalyse a;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, c) => Row(
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: c.maxWidth * 0.58),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(6),
              ),
              child: DeutschText(a.de,
                  ganzeZeile: false,
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(fontWeight: FontWeight.w700)),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              deutschImText(AppL10n.meaning(context, fa: a.fa, en: a.en)),
              style: theme.textTheme.bodyMedium?.copyWith(height: 1.6),
            ),
          ),
        ],
      ),
    );
  }
}

/// Zeigt oder verbirgt die Erklärung auf Deutsch (Lektion und Übung).
class DeutschKnopf extends StatelessWidget {
  const DeutschKnopf({super.key, required this.offen, required this.onPressed});
  final bool offen;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => KeyedSubtree(
        key: const ValueKey('knopf_erklaerung_deutsch'),
        child: VoxButton.secondary(
          onPressed: onPressed,
          icon: offen ? Icons.visibility_off_outlined : Icons.translate_rounded,
          label: AppL10n.t(
              context, offen ? 'erkl_deutsch_aus' : 'erkl_deutsch_an'),
          size: VoxButtonSize.small,
          expand: false,
        ),
      );
}
