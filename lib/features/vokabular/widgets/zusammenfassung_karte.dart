// FILE: lib/features/vokabular/widgets/zusammenfassung_karte.dart
// PHASE: Wortschatz 4ح — Zusammenfassungskarte (Lukas 2026-12-06)
// PURPOSE: Eigene kleine Karte eines Auswendiglernen-Decks: EIN Wort mit
//          seinen Formen (Verb, Nomen, Adjektiv) und Präpositionen —
//          vorne eine Wendung in der Sprache des Nutzers («شادی کردن»),
//          hinten «1. freuen 2. Freude 3. froh · auf · über».
//          Wie die Mutterkarte: keine Beispiele, kein Wortnetz; jede Form
//          führt zu ihrer Karte. In «Alle Wörter», im Deck und im Leitner.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/grammatikon/wort_card.dart' show WortZeile;
import '../../../core/l10n/app_l10n.dart';
import '../../../core/widgets/vox_badge.dart';
import '../../../core/widgets/vox_button.dart';
import '../controllers/vokabular_controller.dart';
import 'wort_actions.dart';
import 'wortseite_bausteine.dart' show vokabNr;

/// Daten der Zusammenfassung aus dem Index-Eintrag.
Map<String, dynamic> _z(Map<String, dynamic> k) =>
    (k['zusammenfassung'] as Map?)?.cast<String, dynamic>() ?? const {};

/// Satzkarte (Deck ③, Lukas 2026-12-07): vorne ein Satz in der Sprache des
/// Nutzers, hinten derselbe Satz auf Deutsch — je Satz eine Karte.
bool zusammenfassungIstSatz(Map<String, dynamic> k) => _z(k)['satz'] is String;

/// Untertitel: «Formen und Präpositionen» bzw. «Satz auf Deutsch sagen».
String zusammenfassungLabel(BuildContext context, Map<String, dynamic> k) =>
    AppL10n.t(context,
        zusammenfassungIstSatz(k) ? 'satzkarte_liste' : 'zusammenfassung_liste');

/// Symbol der Zeile/Lernkarte.
IconData zusammenfassungIcon(Map<String, dynamic> k) => zusammenfassungIstSatz(k)
    ? Icons.chat_bubble_outline_rounded
    : Icons.hub_rounded;

/// Wendung vorne in der eingestellten Sprache.
String zusammenfassungWendung(BuildContext context, Map<String, dynamic> k) {
  final u = (k['uebersetzung'] as Map?)?.cast<String, dynamic>() ?? const {};
  final l = ((u[AppL10n.isFa(context) ? 'fa' : 'en'] as List?) ?? const [])
      .cast<String>();
  return l.join(AppL10n.isFa(context) ? '، ' : ', ');
}

/// Formen (Index-Einträge) in ihrer Reihenfolge; fehlende fallen weg.
List<Map<String, dynamic>> zusammenfassungFormen(
  Map<String, dynamic> k,
  Map<String, Map<String, dynamic>> byId,
) =>
    [
      for (final id in (_z(k)['formen'] as List?) ?? const [])
        if (byId[id] != null) byId[id]!,
    ];

/// Präpositionen («auf · über»).
String zusammenfassungPraepositionen(Map<String, dynamic> k) =>
    ((_z(k)['praepositionen'] as List?) ?? const []).join(' · ');

/// Hinten: nummerierte Formen + Präpositionen (Lernkarte und Seite).
class ZusammenfassungRueckseite extends ConsumerWidget {
  const ZusammenfassungRueckseite(
      {super.key, required this.karte, this.antippbar = false});
  final Map<String, dynamic> karte;
  final bool antippbar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final byId = ref.watch(vokabIndexByIdProvider).valueOrNull ??
        const <String, Map<String, dynamic>>{};
    if (zusammenfassungIstSatz(karte)) return _SatzRueckseite(karte: karte, antippbar: antippbar);
    final formen = zusammenfassungFormen(karte, byId);
    return Column(
      children: [
        for (var i = 0; i < formen.length; i++)
          InkWell(
            onTap: antippbar
                ? () => context
                    .push(AppRoutes.vokabularWort(formen[i]['id'] as String))
                : null,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('${vokabNr(context, i + 1)}. ',
                      style: theme.textTheme.titleMedium),
                  WortZeile(card: formen[i], style: theme.textTheme.titleMedium),
                ],
              ),
            ),
          ),
        const SizedBox(height: 8),
        Text(
          zusammenfassungPraepositionen(karte),
          key: const ValueKey('zusammenfassung_praep'),
          textDirection: TextDirection.ltr,
          style: theme.textTheme.titleLarge?.copyWith(
              color: theme.colorScheme.primary, fontWeight: FontWeight.w800),
        ),
      ],
    );
  }
}

/// Satzkarte hinten: der deutsche Satz, darunter Dativ/Akkusativ-Teile;
/// Antippen öffnet die Verbkarte.
class _SatzRueckseite extends StatelessWidget {
  const _SatzRueckseite({required this.karte, required this.antippbar});
  final Map<String, dynamic> karte;
  final bool antippbar;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final z = _z(karte);
    final rollen = (z['kasus_rollen'] as Map?) ?? const {};
    final karten = ((z['karten'] as List?) ?? const []).cast<String>();
    return Column(
      children: [
        Text(
          z['satz'] as String,
          key: const ValueKey('satzkarte_satz'),
          textAlign: TextAlign.center,
          textDirection: TextDirection.ltr,
          style: theme.textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        for (final k in const ['dativ', 'akkusativ'])
          if ((rollen[k] as List?)?.isNotEmpty ?? false)
            Text(
              '${k == 'dativ' ? 'Dativ' : 'Akkusativ'}: '
              '${(rollen[k] as List).join(', ')}',
              textDirection: TextDirection.ltr,
              style: theme.textTheme.titleSmall
                  ?.copyWith(color: theme.colorScheme.primary),
            ),
        if (antippbar && karten.isNotEmpty) ...[
          const SizedBox(height: 8),
          VoxButton.text(
            label: AppL10n.t(context, 'leitner_wortseite'),
            icon: Icons.open_in_new_rounded,
            onPressed: () => context.push(AppRoutes.vokabularWort(karten.first)),
          ),
        ],
      ],
    );
  }
}

/// Zeile in «Alle Wörter», Suche und Deck.
class ZusammenfassungZeile extends StatelessWidget {
  const ZusammenfassungZeile({super.key, required this.karte, this.onTap});
  final Map<String, dynamic> karte;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final niveau = karte['niveau'] as String?;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Row(
            children: [
              SizedBox(
                width: 34,
                child: Icon(zusammenfassungIcon(karte),
                    size: 24, color: scheme.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(zusammenfassungWendung(context, karte),
                        style: theme.textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 2),
                    Text(zusammenfassungLabel(context, karte),
                        style: theme.textTheme.labelMedium?.copyWith(
                            color: scheme.primary, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
              if (niveau != null) VoxBadge.level(niveau, small: true),
              WortActions(card: karte, kompakt: true),
            ],
          ),
        ),
      ),
    );
  }
}

/// Seite der Zusammenfassung (Antippen in Liste/Deck/Leitner).
class ZusammenfassungSeite extends StatelessWidget {
  const ZusammenfassungSeite({super.key, required this.karte});
  final Map<String, dynamic> karte;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final wendung = zusammenfassungWendung(context, karte);
    return Scaffold(
      appBar: AppBar(title: Text(wendung)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: Text(wendung,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w800)),
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(zusammenfassungLabel(context, karte),
                style: theme.textTheme.titleSmall),
          ),
          const SizedBox(height: 16),
          ZusammenfassungRueckseite(karte: karte, antippbar: true),
          const SizedBox(height: 16),
          WortActions(card: karte),
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}
