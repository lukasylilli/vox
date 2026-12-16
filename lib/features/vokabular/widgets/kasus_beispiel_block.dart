// FILE: lib/features/vokabular/widgets/kasus_beispiel_block.dart
// PURPOSE: Extra-Box der Wort-Seite NUR für Dativ/Akkusativ-Verben (Deck-spezifisch).
//          Markiert im Beispielsatz genau die annotierten Phrasen —
//          seit 2026-12-16 (Lukas) ohne Farbe: Dativ = durchgezogen
//          unterstrichen, Akkusativ = gepunktet. Rein datengetrieben (kein Raten):
//          die Phrasen stehen wörtlich im Feld card['kasus_beispiele'].
import 'package:flutter/material.dart';
import '../../../core/constants/vox_colors.dart';
import '../../../core/widgets/deutsch_text.dart';

class KasusBeispielBlock extends StatelessWidget {
  const KasusBeispielBlock({
    super.key,
    required this.satz,
    this.dativ = const [],
    this.akkusativ = const [],
    this.uebersetzung,
  });

  final String       satz;
  final List<String> dativ;
  final List<String> akkusativ;
  final String?      uebersetzung;

  @override
  Widget build(BuildContext context) {
    if (satz.isEmpty) return const SizedBox.shrink();
    final theme  = Theme.of(context);

    final base = theme.textTheme.bodyMedium
            ?.copyWith(fontWeight: FontWeight.w500) ??
        const TextStyle();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DeutschRichText(
              TextSpan(children: _spans(base))),
          if (uebersetzung != null && uebersetzung!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(uebersetzung!,
                  style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant)),
            ),
        ],
      ),
    );
  }

  List<TextSpan> _spans(TextStyle base) {
    final datStil = VoxColors.kasusDativStil(base);
    final akkStil = VoxColors.kasusAkkusativStil(base);
    final marks = <_Mark>[];
    for (final p in dativ) {
      final idx = _findPhrase(satz, p);
      if (idx >= 0) marks.add(_Mark(idx, idx + p.length, datStil));
    }
    for (final p in akkusativ) {
      final idx = _findPhrase(satz, p);
      if (idx >= 0) marks.add(_Mark(idx, idx + p.length, akkStil));
    }
    if (marks.isEmpty) return [TextSpan(text: satz, style: base)];
    marks.sort((a, b) => a.start.compareTo(b.start));

    final spans = <TextSpan>[];
    var cursor = 0;
    for (final m in marks) {
      if (m.start < cursor) continue;
      if (m.start > cursor) {
        spans.add(TextSpan(text: satz.substring(cursor, m.start), style: base));
      }
      spans.add(TextSpan(
        text : satz.substring(m.start, m.end),
        style: m.stil,
      ));
      cursor = m.end;
    }
    if (cursor < satz.length) {
      spans.add(TextSpan(text: satz.substring(cursor), style: base));
    }
    return spans;
  }

  /// Findet `phrase` an einer Wortgrenze; -1 wenn nicht gefunden.
  int _findPhrase(String s, String phrase) {
    var from = 0;
    while (true) {
      final idx = s.indexOf(phrase, from);
      if (idx < 0) return -1;
      final beforeOk = idx == 0 || !_isWordChar(s[idx - 1]);
      final afterPos = idx + phrase.length;
      final afterOk  = afterPos >= s.length || !_isWordChar(s[afterPos]);
      if (beforeOk && afterOk) return idx;
      from = idx + 1;
    }
  }

  bool _isWordChar(String c) => RegExp(r'[0-9A-Za-zÀ-ÿ]').hasMatch(c);
}

/// Kleine Legende: «Dativ» durchgezogen, «Akkusativ» gepunktet unterstrichen
/// — genau so, wie die Phrasen im Satz markiert sind.
class KasusLegende extends StatelessWidget {
  const KasusLegende({super.key, this.showDativ = true, this.showAkkusativ = true});

  final bool showDativ;
  final bool showAkkusativ;

  @override
  Widget build(BuildContext context) {
    const basis = TextStyle(fontSize: 11);
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          if (showDativ)
            DeutschText('Dativ',
                ganzeZeile: false, style: VoxColors.kasusDativStil(basis)),
          if (showDativ && showAkkusativ) const SizedBox(width: 14),
          if (showAkkusativ)
            DeutschText('Akkusativ',
                ganzeZeile: false, style: VoxColors.kasusAkkusativStil(basis)),
        ],
      ),
    );
  }
}

class _Mark {
  const _Mark(this.start, this.end, this.stil);
  final int       start;
  final int       end;
  final TextStyle stil;
}
