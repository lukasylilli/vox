// FILE: lib/features/grammatik/widgets/spezial_lektion.dart
// PHASE: Wortschatz ۴ی (d) — «آموزش ویژه» (Lukas 2026-12-14, Deck ⑦)
// PURPOSE: EINE Spezial-Lektion oben auf einer Grammatikseite — Titel,
//          Erklärung, Beispiele, Hinweis und optional ein Mini-Quiz, alles
//          aus den Daten (`spezial_lektionen` im Grammatik-JSON):
//            { section_id, title_fa/en, explanation_fa/en,
//              examples: [{de, fa, en}], important_note_fa/en,
//              quiz_titel_fa/en,
//              quiz: [{de, hinweis_fa/en?, optionen, antwort, fa, en}] }
//          Das Quiz zählt nur in der Sitzung (kein Fortschritt — dafür gibt
//          es die Übungen im Leitner). Genutzt von GrammarTopicScreen
//          (Modalverben). Deck ⑤/⑥ haben noch ihre eigene, gleich aufgebaute
//          Fassung in ihren Grammatikseiten.
import 'package:flutter/material.dart';

import '../../../core/constants/app_sizes.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/widgets/deutsch_text.dart';

/// `spezial_lektionen` aus einem Grammatik-JSON (fehlt ⇒ leer).
List<Map<String, dynamic>> spezialLektionenLesen(Map<String, dynamic> json) =>
    ((json['spezial_lektionen'] as List?) ?? const [])
        .cast<Map<String, dynamic>>();

class SpezialLektion extends StatelessWidget {
  const SpezialLektion(this.l, {super.key});
  final Map<String, dynamic> l;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final fa = AppL10n.isFa(context);
    final beispiele =
        ((l['examples'] as List?) ?? const []).cast<Map<String, dynamic>>();
    final hinweis = AppL10n.loc(context, l, 'important_note');
    final quiz = ((l['quiz'] as List?) ?? const []).cast<Map<String, dynamic>>();
    return Card(
      key: ValueKey(l['section_id']),
      margin: const EdgeInsets.only(bottom: AppSizes.sm),
      color: cs.surfaceContainerLow,
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(Icons.star_rounded, color: cs.primary, size: 20),
              const SizedBox(width: 6),
              Expanded(
                child: Text(AppL10n.loc(context, l, 'title'),
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700)),
              ),
            ]),
            const SizedBox(height: AppSizes.sm),
            Text(AppL10n.loc(context, l, 'explanation'),
                style: theme.textTheme.bodyMedium?.copyWith(height: 1.8)),
            if (beispiele.isNotEmpty) const SizedBox(height: 10),
            for (final b in beispiele)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DeutschText('${b['de']}',
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    Text('${fa ? b['fa'] : (b['en'] ?? b['fa'])}',
                        style:
                            TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                  ],
                ),
              ),
            if (hinweis.isNotEmpty)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(top: 4),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: cs.tertiaryContainer.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(hinweis,
                    style: const TextStyle(fontSize: 13, height: 1.7)),
              ),
            if (quiz.isNotEmpty) ...[
              const SizedBox(height: 14),
              _MiniQuiz(
                id: '${l['section_id']}',
                titel: AppL10n.loc(context, l, 'quiz_titel'),
                fragen: quiz,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Je Frage Knöpfe aus den Daten; nach der Antwort ✓/✗ + Erklärung, am Ende
/// «درست: n از m».
class _MiniQuiz extends StatefulWidget {
  const _MiniQuiz({required this.id, required this.titel, required this.fragen});
  final String id;
  final String titel;
  final List<Map<String, dynamic>> fragen;

  @override
  State<_MiniQuiz> createState() => _MiniQuizState();
}

class _MiniQuizState extends State<_MiniQuiz> {
  final _antwort = <int, String>{};

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final richtig = [
      for (final e in _antwort.entries)
        if (widget.fragen[e.key]['antwort'] == e.value) e.key,
    ].length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.titel.isNotEmpty)
          Text(widget.titel,
              style: Theme.of(context)
                  .textTheme
                  .titleSmall
                  ?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        for (var i = 0; i < widget.fragen.length; i++)
          _frage(context, cs, i, widget.fragen[i]),
        if (_antwort.length == widget.fragen.length)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              AppL10n.t(context, 'trenn_quiz_ergebnis')
                  .replaceAll('{n}', '$richtig')
                  .replaceAll('{m}', '${widget.fragen.length}'),
              key: ValueKey('${widget.id}_quiz_ergebnis'),
              style: TextStyle(fontWeight: FontWeight.w700, color: cs.primary),
            ),
          ),
      ],
    );
  }

  Widget _frage(
      BuildContext context, ColorScheme cs, int i, Map<String, dynamic> f) {
    final gewaehlt = _antwort[i];
    final ok = gewaehlt == f['antwort'];
    final hinweis = AppL10n.loc(context, f, 'hinweis');
    final fa = AppL10n.isFa(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DeutschText('${f['de']}',
              style: const TextStyle(fontWeight: FontWeight.w600)),
          if (hinweis.isNotEmpty)
            Text(hinweis,
                style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
          const SizedBox(height: 4),
          Wrap(spacing: 6, runSpacing: 4, children: [
            for (final o in (f['optionen'] as List).cast<String>())
              ChoiceChip(
                key: ValueKey('${widget.id}_quiz_${i}_$o'),
                label: DeutschText(ganzeZeile: false, o),
                selected: gewaehlt == o,
                onSelected: gewaehlt != null
                    ? null
                    : (_) => setState(() => _antwort[i] = o),
              ),
          ]),
          if (gewaehlt != null)
            Text('${ok ? '✓' : '✗'} ${fa ? f['fa'] : (f['en'] ?? f['fa'])}',
                style: TextStyle(
                    fontSize: 12,
                    height: 1.6,
                    color: ok ? cs.primary : cs.error)),
        ],
      ),
    );
  }
}
