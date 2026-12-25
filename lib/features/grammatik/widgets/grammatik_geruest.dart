// FILE: lib/features/grammatik/widgets/grammatik_geruest.dart
// PURPOSE: DAS gemeinsame Gerüst jeder Grammatik-Themenseite (von Lukas
//          bestätigter Entwurf 2026-12-24): kurze Zusammenfassung, Übungen,
//          dann KAPITEL (Ordner) mit ihren Abschnitten. Zuerst «آموزش ویژه»,
//          offen ist beim Start das erste Kapitel danach; Abschnitte sind zu.
//          Seiten mit eigenen Tabellen/Karten geben nur ihren Inhalt herein —
//          Aussehen und Bedienung kommen immer von hier.
//          Kapitel aus Daten: Feld `kapitel` im Grammatik-JSON
//            [{id, title_fa, title_en, icon, sections: [section_id …]}];
//          fehlt es, ordnet [kapitelAusJson] nach Niveau.
//          Wächter: test/grammatik_kapitel_test.dart.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/deutsch_text.dart';
import '../../../core/widgets/vox_badge.dart';
import '../../pruefungen/widgets/uebungen_link.dart';

/// Ein Abschnitt: Titel, darunter (aufgeklappt) der Inhalt. Mit [ziel] ist
/// er eine eigene Lektion: antippen öffnet ihre Seite, nichts klappt auf.
class GrammatikAbschnitt {
  const GrammatikAbschnitt({
    required this.id,
    required this.titel,
    required Widget this.inhalt,
    this.niveau = '',
    this.icon,
  })  : ziel = null,
        untertitel = '';

  const GrammatikAbschnitt.lektion({
    required this.id,
    required this.titel,
    required this.untertitel,
    required String this.ziel,
  })  : inhalt = null,
        niveau = '',
        icon = null;

  final String id;
  final String titel;
  final Widget? inhalt;

  /// Nur Lektionen: Adresse und zweite Zeile.
  final String? ziel;
  final String untertitel;

  /// A1 … C2; leer ⇒ statt des Niveaus das [icon].
  final String niveau;
  final IconData? icon;
}

/// Ein Kapitel = Ordner mit Abschnitten.
class GrammatikKapitel {
  const GrammatikKapitel({
    required this.id,
    required this.titel,
    required this.abschnitte,
    this.icon = Icons.menu_book_rounded,
    this.niveau = '',
  });

  final String id;
  final String titel;
  final IconData icon;

  /// Nur bei Kapiteln je Niveau.
  final String niveau;
  final List<GrammatikAbschnitt> abschnitte;
}

/// Symbolnamen im Feld `kapitel.icon` (Daten bleiben ohne Flutter-Code).
const _symbole = <String, IconData>{
  'info': Icons.info_outline_rounded,
  'muster': Icons.extension_rounded,
  'meinung': Icons.forum_rounded,
  'gespraech': Icons.chat_bubble_outline_rounded,
  'schreiben': Icons.edit_rounded,
  'brief': Icons.mail_outline_rounded,
  'sprechen': Icons.record_voice_over_rounded,
  'telefon': Icons.phone_rounded,
  'vortrag': Icons.co_present_rounded,
  'bild': Icons.image_outlined,
  'grammatik': Icons.menu_book_rounded,
  'satz': Icons.sort_rounded,
  'verbinden': Icons.link_rounded,
  'zeit': Icons.access_time_rounded,
  'tipps': Icons.lightbulb_outline_rounded,
};

/// Namen für den Wächter-Test.
Set<String> get grammatikSymbolNamen => _symbole.keys.toSet();

/// Kapitel für Seiten mit eigenen Inhalten: das Feld `kapitel` des JSON,
/// [inhalt] baut den Körper je Abschnitt (ohne Titel).
List<GrammatikKapitel> kapitelMitInhalt(
  BuildContext context,
  Map<String, dynamic> json, {
  required Widget Function(Map<String, dynamic> abschnitt) inhalt,
  IconData? Function(String id)? icon,
  bool Function(String id)? auslassen,
}) =>
    kapitelAusJson(
      context,
      ((json['kapitel'] as List?) ?? const []).cast<Map<String, dynamic>>(),
      [
        for (final s in (json['sections'] as List).cast<Map<String, dynamic>>())
          if (!(auslassen?.call(s['section_id'] as String) ?? false))
            GrammatikAbschnitt(
              id: s['section_id'] as String,
              titel: AppL10n.loc(context, s, 'title'),
              niveau: s['level'] as String? ?? '',
              icon: icon?.call(s['section_id'] as String),
              inhalt: inhalt(s),
            ),
      ],
    );

/// Ordnet [abschnitte] (id ⇒ Abschnitt, in Reihenfolge der Daten) in Kapitel:
/// nach [kapitel] aus dem JSON, sonst nach Niveau. Was in keinem Kapitel
/// steht, kommt in ein letztes Kapitel — nie still weglassen.
List<GrammatikKapitel> kapitelAusJson(
  BuildContext context,
  List<Map<String, dynamic>> kapitel,
  List<GrammatikAbschnitt> abschnitte,
) {
  if (kapitel.isEmpty) {
    final je = <String, List<GrammatikAbschnitt>>{};
    for (final a in abschnitte) {
      (je[a.niveau] ??= []).add(a);
    }
    return [
      for (final e in je.entries)
        GrammatikKapitel(
          id: 'niveau_${e.key}',
          titel: e.key.isEmpty
              ? AppL10n.t(context, 'gk_weitere')
              : AppL10n.tf(context, 'gk_niveau', {'n': e.key}),
          niveau: e.key,
          abschnitte: e.value,
        ),
    ];
  }
  final rest = {for (final a in abschnitte) a.id: a};
  final liste = [
    for (final k in kapitel)
      GrammatikKapitel(
        id: k['id'] as String,
        titel: AppL10n.loc(context, k, 'title'),
        icon: _symbole[k['icon']] ?? Icons.menu_book_rounded,
        abschnitte: [
          for (final id in (k['sections'] as List).cast<String>())
            ?rest.remove(id),
        ],
      ),
  ];
  return [
    ...liste,
    if (rest.isNotEmpty)
      GrammatikKapitel(
        id: 'weitere',
        titel: AppL10n.t(context, 'gk_weitere'),
        abschnitte: [...rest.values],
      ),
  ];
}

/// Inhalt der Seite (ohne Scaffold).
class GrammatikGeruest extends StatelessWidget {
  const GrammatikGeruest({
    super.key,
    required this.kapitel,
    this.zusammenfassung = '',
    this.spezial = const [],
    this.uebungsThema,
    this.uebungsTitel = '',
    this.weitereUebungen = const [],
  });

  final List<GrammatikKapitel> kapitel;
  final String zusammenfassung;

  /// «آموزش ویژه» — meist `SpezialLektion`; Seiten mit eigenem Mini-Quiz
  /// geben ihre Karte herein.
  final List<Widget> spezial;

  /// Thema in Prüfungen::Übungen; vom Deck aus nicht gezeigt (dort steht der
  /// Knopf schon eine Seite davor, Lukas 2026-12-24).
  final String? uebungsThema;
  final String uebungsTitel;
  final List<Widget> weitereUebungen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final vomDeck = grammatikVonDeck(context);
    final voll = [for (final k in kapitel) if (k.abschnitte.isNotEmpty) k];
    return ListView(
      padding: const EdgeInsets.fromLTRB(
          AppSizes.md, AppSizes.sm, AppSizes.md, AppSizes.xl),
      children: [
        if (zusammenfassung.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSizes.xs, AppSizes.xs, AppSizes.xs, AppSizes.md),
            child: Text(zusammenfassung,
                style: theme.textTheme.bodyMedium?.copyWith(height: 1.7)),
          ),
        if (spezial.isNotEmpty)
          _Ordner(
            id: 'spezial',
            titel: AppL10n.t(context, 'gk_spezial'),
            zahl: spezial.length,
            leading: Icon(Icons.star_rounded, color: theme.colorScheme.primary),
            offen: voll.isEmpty,
            kinder: spezial,
          ),
        for (final (i, k) in voll.indexed)
          _Ordner(
            id: k.id,
            titel: k.titel,
            zahl: k.abschnitte.length,
            leading: k.niveau.isEmpty
                ? Icon(k.icon, color: theme.colorScheme.primary)
                : VoxBadge.level(k.niveau),
            offen: i == 0,
            kinder: [for (final a in k.abschnitte) _AbschnittKachel(a)],
          ),
        // Übungen am Ende der Seite (Lukas 2026-12-25).
        if (!vomDeck) ...[
          if (uebungsThema case final thema?)
            Card(
              key: ValueKey('thema_deck_uebungen_$thema'),
              margin: const EdgeInsets.only(bottom: AppSizes.sm),
              child: ListTile(
                leading: const Icon(Icons.fitness_center_rounded),
                title: Text(AppL10n.t(context, 'thema_uebungen')),
                subtitle: uebungsTitel.isEmpty ? null : Text(uebungsTitel),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => context.push(AppRoutes.uebungenThema(thema)),
              ),
            ),
          ...weitereUebungen,
        ],
      ],
    );
  }
}

class _Ordner extends StatelessWidget {
  const _Ordner({
    required this.id,
    required this.titel,
    required this.zahl,
    required this.leading,
    required this.offen,
    required this.kinder,
  });

  final String id;
  final String titel;
  final int zahl;
  final Widget leading;
  final bool offen;
  final List<Widget> kinder;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: AppSizes.sm),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        key: ValueKey('kapitel_$id'),
        initiallyExpanded: offen,
        // Antworten im Mini-Quiz bleiben beim Zuklappen erhalten.
        maintainState: true,
        shape: const Border(),
        leading: leading,
        title: Text(titel,
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700)),
        subtitle: Text(AppL10n.tf(
            context, 'gk_abschnitte_n', {'n': Formatters.digits(zahl)})),
        childrenPadding: const EdgeInsets.fromLTRB(
            AppSizes.sm, 0, AppSizes.sm, AppSizes.xs),
        children: kinder,
      ),
    );
  }
}

class _AbschnittKachel extends StatelessWidget {
  const _AbschnittKachel(this.a);
  final GrammatikAbschnitt a;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (a.ziel case final ziel?) {
      return Card(
        margin: const EdgeInsets.only(bottom: AppSizes.sm),
        elevation: 0,
        color: theme.colorScheme.surfaceContainerLow,
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          key: ValueKey('lektion_${a.id}'),
          title: DeutschText(a.titel,
              ganzeZeile: false,
              style: theme.textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.w700)),
          subtitle: Text(deutschImText(a.untertitel)),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => context.push(ziel),
        ),
      );
    }
    return Card(
      margin: const EdgeInsets.only(bottom: AppSizes.sm),
      elevation: 0,
      color: theme.colorScheme.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        key: ValueKey('abschnitt_${a.id}'),
        shape: const Border(),
        tilePadding:
            const EdgeInsets.symmetric(horizontal: AppSizes.md, vertical: 2),
        childrenPadding: const EdgeInsets.fromLTRB(
            AppSizes.md, 0, AppSizes.md, AppSizes.md),
        expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
        leading: a.niveau.isNotEmpty
            ? VoxBadge.level(a.niveau)
            : a.icon == null
                ? null
                : Icon(a.icon, size: 20, color: theme.colorScheme.primary),
        title: Text(a.titel,
            style: theme.textTheme.titleSmall
                ?.copyWith(fontWeight: FontWeight.w700)),
        children: [a.inhalt!],
      ),
    );
  }
}

/// Bedeutung aus `{fa, en}` in der App-Sprache (fehlt en ⇒ fa).
String bedeutungAus(BuildContext context, Map<String, dynamic> m) =>
    (AppL10n.isFa(context) ? m['fa'] : (m['en'] ?? m['fa'])) as String? ?? '';

/// Gewöhnlicher Abschnittsinhalt: Erklärung, darunter die Beispiele.
class GrammatikText extends StatelessWidget {
  const GrammatikText(
      {super.key, required this.erklaerung, this.beispiele = const []});

  /// Aus einem Abschnitt im JSON (`explanation_*`, `examples: [{de, fa, en}]`).
  factory GrammatikText.ausJson(
          BuildContext context, Map<String, dynamic> abschnitt) =>
      GrammatikText(
        erklaerung: AppL10n.loc(context, abschnitt, 'explanation'),
        beispiele: [
          for (final e in ((abschnitt['examples'] as List?) ?? const [])
              .cast<Map<String, dynamic>>())
            (de: e['de'] as String, bedeutung: bedeutungAus(context, e)),
        ],
      );

  final String erklaerung;
  final List<({String de, String bedeutung})> beispiele;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(erklaerung,
              style:
                  Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.7)),
          if (beispiele.isNotEmpty) ...[
            const SizedBox(height: 12),
            GrammatikBeispiele(beispiele),
          ],
        ],
      );
}

/// Beispielkasten: Deutsch, darunter die Bedeutung.
class GrammatikBeispiele extends StatelessWidget {
  const GrammatikBeispiele(this.beispiele, {super.key});
  final List<({String de, String bedeutung})> beispiele;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSizes.sm),
      decoration: BoxDecoration(
        color:
            theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final b in beispiele) ...[
            DeutschText(b.de,
                style: theme.textTheme.bodyMedium
                    ?.copyWith(fontWeight: FontWeight.w600)),
            Text(b.bedeutung,
                style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant)),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}
