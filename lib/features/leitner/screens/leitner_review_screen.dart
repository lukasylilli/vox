// FILE: lib/features/leitner/screens/leitner_review_screen.dart
// DEPS: leitner_controller.dart, flash_card_widget.dart, archiv_flash_card.dart,
//       word_controller.dart, vokabular_controller.dart
// PURPOSE: Review session — flip cards, mark correct/wrong, show summary at end
//          X.2: EIN Stapel (leitnerEintraegeProvider); die Karte eines alten
//          Worts kommt aus `Words`, die einer Archivkarte aus dem Index. Jede
//          Bewertung geht an den Fortschritt «Wort × Übung Bedeutung».
//          Lukas 2026-12-07 (UEBUNGEN.md Entscheidung 8b): Übungen SIND
//          Leitner-Karten — je nach [LeitnerArt] kommen die heute dranen
//          Übungsfragen nach den Lernkarten, der Reihe nach nach Niveau und
//          Lektion (Lukas 2026-12-17; oder allein). Jede
//          Antwort bewertet nach derselben Regel (richtig ⇒ ein Fach weiter,
//          falsch ⇒ Fach 1), jede Übung mit ihrem eigenen Stand.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_sizes.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/leitner/leitner_regeln.dart';
import '../../../core/models/word_model.dart';
import '../../vokabular/controllers/vokabular_controller.dart';
import '../../vokabular/controllers/vokabular_user_state.dart';
import '../../wortschatz/controllers/word_controller.dart';
import '../controllers/leitner_controller.dart';
import '../data/uebung_fragen.dart' show UebungFrage, uebungenNeu;
import 'uebung_sitzung_screen.dart';
import '../widgets/archiv_flash_card.dart';
import '../widgets/flash_card_widget.dart';
import '../../../core/widgets/vox_button.dart';

/// Was eine Leitner-Sitzung übt (Auswahl beim Start, Lukas 2026-12-07).
enum LeitnerArt {
  /// Lernkarten und alle Übungen gemischt (Standard).
  alles,

  /// Nur die Lernkarten (Übung «Bedeutung»).
  nurKarten,

  /// Nur die Übungen, alle gemischt.
  nurUebungen;

  static LeitnerArt ausText(String? t) => switch (t) {
        'karten' => nurKarten,
        'uebungen' => nurUebungen,
        _ => alles,
      };

  String get text => switch (this) {
        alles => 'alles',
        nurKarten => 'karten',
        nurUebungen => 'uebungen',
      };

  bool get mitKarten => this != nurUebungen;
  bool get mitUebungen => this != nurKarten;
}

class LeitnerReviewScreen extends ConsumerStatefulWidget {
  const LeitnerReviewScreen(
      {super.key, this.deckId, this.art = LeitnerArt.alles});

  /// X.4: nur dieses Deck samt Subdecks; null = alle Decks.
  final String? deckId;

  /// Lernkarten, Übungen oder beides gemischt.
  final LeitnerArt art;

  @override
  ConsumerState<LeitnerReviewScreen> createState() => _LeitnerReviewScreenState();
}

/// Eine fällige Karte mit dem, was die Lernkarte zum Anzeigen braucht.
sealed class _Pruefling {
  const _Pruefling();
}

final class _AppWort extends _Pruefling {
  const _AppWort(this.eintrag, this.wort);
  final LeitnerEintrag eintrag;
  final WordModel wort;
}

final class _Archiv extends _Pruefling {
  const _Archiv(this.eintrag, this.karte);
  final LeitnerEintrag eintrag;
  final Map<String, dynamic> karte; // Index-Eintrag
}

/// Eine Übungsfrage (X.5) — eine Leitner-Karte wie jede andere.
final class _Frage extends _Pruefling {
  const _Frage(this.uebung, this.frage);
  final String uebung;
  final UebungFrage frage;
}

class _LeitnerReviewScreenState extends ConsumerState<LeitnerReviewScreen> {
  List<_Pruefling> _items = [];
  int   _currentIndex = 0;
  bool  _showAnswer   = false;
  bool  _loaded       = false;
  int   _correct      = 0;
  int   _wrong        = 0;

  @override
  void initState() {
    super.initState();
    _loadCards();
  }

  Future<void> _loadCards() async {
    final items = <_Pruefling>[
      if (widget.art.mitKarten) ...await _lernkarten(),
    ];
    if (widget.art.mitUebungen) {
      // Übungen nach den Lernkarten, der Reihe nach (Niveau, Lektion) —
      // nicht mehr zufällig dazwischen (Lukas 2026-12-17 ersetzt 2026-12-07).
      items.addAll([
        for (final q in await leitnerUebungFragenLaden(
            ref, widget.deckId, uebungenNeu))
          _Frage(q.uebung, q.frage),
      ]);
    }
    if (mounted) setState(() { _items = items; _loaded = true; });
  }

  Future<List<_Pruefling>> _lernkarten() async {
    final wordDao   = ref.read(wordDaoProvider);
    // X.4: was heute dran ist — fällige Wörter, dann neue nach den
    // Tageslimits der Decks (core/leitner/deck_sitzung.dart).
    ref.invalidate(deckRechnerProvider);
    final ids     = await ref.read(leitnerSitzungProvider(widget.deckId).future);
    final stand   =
        await ref.read(leitnerFortschrittProvider(uebungBedeutung).future);
    final faellig = [for (final id in ids) LeitnerEintrag(id, stand[id])];

    // Archivkarten brauchen nur den Index.
    final index = faellig.any((e) => !e.istAltesWort)
        ? await ref.read(vokabIndexByIdProvider.future)
        : const <String, Map<String, dynamic>>{};

    final items = <_Pruefling>[];
    for (final e in faellig) {
      if (e.istAltesWort) {
        final word = await wordDao.nachTextId(e.wortId);
        if (word != null) items.add(_AppWort(e, word.toModel()));
      } else {
        // Karte (noch) nicht im Archiv dieser App-Fassung ⇒ nicht abfragen,
        // aber auch nie löschen: der Fortschritt bleibt stehen (L.1a).
        final karte = index[e.wortId];
        if (karte != null) items.add(_Archiv(e, karte));
      }
    }
    return items;
  }

  Future<void> _bewerten({required bool gewusst}) async {
    final (wortId, uebung) = switch (_items[_currentIndex]) {
      _AppWort(:final eintrag) => (eintrag.wortId, uebungBedeutung),
      _Archiv(:final eintrag) => (eintrag.wortId, uebungBedeutung),
      _Frage(:final uebung, :final frage) => (frage.wortId, uebung),
    };
    await ref
        .read(leitnerDaoProvider)
        .bewerten(wortId, uebung, gewusst: gewusst);
    if (!mounted) return;
    // Wortseite/Liste zeigen das Fach aus dem Wort-Store.
    await ref.read(vokabularUserProvider.notifier).neuLaden();
    _advance(correct: gewusst);
  }

  void _onFlipped() => setState(() => _showAnswer = true);

  Future<void> _markCorrect() => _bewerten(gewusst: true);
  Future<void> _markWrong()   => _bewerten(gewusst: false);

  void _advance({required bool correct}) {
    setState(() {
      if (correct) { _correct++; } else { _wrong++; }
      _currentIndex++;
      _showAnswer = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_items.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(AppL10n.t(context, 'leitner_review_title'))),
        body  : Center(
          child: Text(AppL10n.t(context, 'leitner_no_cards'),
              textAlign: TextAlign.center),
        ),
      );
    }
    if (_currentIndex >= _items.length) {
      return _SummaryScreen(
        correct: _correct, wrong: _wrong, total: _items.length,
      );
    }

    final item     = _items[_currentIndex];
    final progress = _currentIndex / _items.length;

    return Scaffold(
      appBar: AppBar(
        title: Text('${_currentIndex + 1} / ${_items.length}'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: LinearProgressIndicator(value: progress),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppSizes.md),
        child: Column(
          children: [
            // Score row
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _ScoreChip(Icons.check_rounded, _correct, Colors.green),
                const SizedBox(width: AppSizes.md),
                _ScoreChip(Icons.close_rounded,  _wrong,   Colors.red),
              ],
            ),

            const SizedBox(height: AppSizes.md),

            // Flash card — expands to fill available space
            Expanded(
              child: switch (item) {
                _AppWort(:final wort) =>
                    FlashCardWidget(model: wort, onFlip: _onFlipped),
                _Archiv(:final karte) =>
                    ArchivFlashCard(karte: karte, onFlip: _onFlipped),
                // Übungsfrage: bewertet sich selbst (richtig/falsch).
                _Frage(:final uebung, :final frage) => Column(
                    children: [
                      Text(AppL10n.t(context, 'uebung_$uebung'),
                          style: Theme.of(context).textTheme.labelLarge),
                      Expanded(
                        child: UebungFrageAnsicht(
                          key: ValueKey('leitner_frage_$_currentIndex'),
                          frage: frage,
                          onFertig: (ok) => _bewerten(gewusst: ok),
                        ),
                      ),
                    ],
                  ),
              },
            ),

            const SizedBox(height: AppSizes.md),

            // Answer buttons — only visible after flip (nicht bei Übungen)
            if (item is! _Frage)
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child   : _showAnswer
                    ? _AnswerButtons(
                        onCorrect: _markCorrect, onWrong: _markWrong,
                      )
                    : Text(AppL10n.t(context, 'flip_card_hint'),
                        textAlign: TextAlign.center),
              ),

            const SizedBox(height: AppSizes.lg),
          ],
        ),
      ),
    );
  }
}

// ── Score chip ────────────────────────────────────────────────────────────────

class _ScoreChip extends StatelessWidget {
  const _ScoreChip(this.icon, this.count, this.color);
  final IconData icon;
  final int      count;
  final Color    color;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, color: color, size: 18),
      const SizedBox(width: 4),
      Text('$count', style: TextStyle(color: color, fontWeight: FontWeight.w700)),
    ],
  );
}

// ── Answer buttons ────────────────────────────────────────────────────────────

class _AnswerButtons extends StatelessWidget {
  const _AnswerButtons({required this.onCorrect, required this.onWrong});
  final VoidCallback onCorrect, onWrong;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: VoxButton.destructiveOutlined(
          label    : AppL10n.t(context, 'didn_t_know'),
          icon     : Icons.close_rounded,
          size     : VoxButtonSize.large,
          onPressed: onWrong,
        ),
      ),
      const SizedBox(width: AppSizes.md),
      Expanded(
        child: VoxButton.success(
          label    : AppL10n.t(context, 'knew_it'),
          icon     : Icons.check_rounded,
          size     : VoxButtonSize.large,
          onPressed: onCorrect,
        ),
      ),
    ],
  );
}

// ── Summary screen ────────────────────────────────────────────────────────────

class _SummaryScreen extends StatelessWidget {
  const _SummaryScreen({
    required this.correct, required this.wrong, required this.total,
  });
  final int correct, wrong, total;

  @override
  Widget build(BuildContext context) {
    final theme   = Theme.of(context);
    final pct     = total > 0 ? (correct / total * 100).round() : 0;
    final isGreat = pct >= 80;

    return Scaffold(
      appBar: AppBar(title: Text(AppL10n.t(context, 'review_result_title'))),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.xl),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isGreat ? Icons.stars_rounded : Icons.sentiment_neutral_rounded,
                size : 80,
                color: isGreat ? Colors.amber : Colors.orange,
              ),
              const SizedBox(height: AppSizes.lg),
              Text(
                '$pct${AppL10n.t(context, 'percent_sign')} ${AppL10n.t(context, 'correct_suffix')}',
                style: theme.textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: isGreat ? Colors.green : Colors.orange,
                ),
              ),
              const SizedBox(height: AppSizes.sm),
              Text(AppL10n.tf(context, 'x_of_y_cards_correct', {'x': '$correct', 'y': '$total'}),
                style: theme.textTheme.bodyLarge),
              const SizedBox(height: AppSizes.xl),
              Row(
                children: [
                  Expanded(
                    child: _StatCard(AppL10n.t(context, 'correct_label2'), correct, Colors.green,
                        Icons.check_circle_rounded),
                  ),
                  const SizedBox(width: AppSizes.md),
                  Expanded(
                    child: _StatCard(AppL10n.t(context, 'wrong_label'), wrong, Colors.red,
                        Icons.cancel_rounded),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.xl),
              VoxButton.primary(
                label    : AppL10n.t(context, 'back'),
                icon     : Icons.home_rounded,
                size     : VoxButtonSize.large,
                expand   : true,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard(this.label, this.count, this.color, this.icon);
  final String   label;
  final int      count;
  final Color    color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding   : const EdgeInsets.all(AppSizes.lg),
      decoration: BoxDecoration(
        color       : color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        border      : Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text('$count', style: theme.textTheme.headlineMedium?.copyWith(
            color: color, fontWeight: FontWeight.w800,
          )),
          Text(label, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}
