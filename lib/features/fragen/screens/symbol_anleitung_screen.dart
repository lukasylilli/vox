// FILE: lib/features/fragen/screens/symbol_anleitung_screen.dart
// PURPOSE: Fragen › راهنمای اپ › راهنمای اشکال (Lukas 2026-12-28): jedes Symbol
//          mit Logik, Erklärung und Beispiel. Zeigt nur den Katalog
//          (grammatikon_katalog.dart) und zeichnet mit demselben Painter wie
//          die Wörter — ändert sich ein Symbol, ändert sich diese Seite mit.
import 'package:flutter/material.dart';

import '../../../core/constants/app_sizes.dart';
import '../../../core/grammatikon/grammatikon_katalog.dart';
import '../../../core/grammatikon/grammatikon_painter.dart';
import '../../../core/grammatikon/grammatikon_resolver.dart';
import '../../../core/grammatikon/grammatikon_spec.dart';
import '../../../core/grammatikon/wort_text.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/widgets/deutsch_text.dart';
import '../../grammatik/models/grammatik_lektion.dart';
import '../../grammatik/widgets/erklaerung_teile.dart';

class SymbolAnleitungScreen extends StatefulWidget {
  const SymbolAnleitungScreen({super.key, this.eintragId});

  /// Katalog-id: seine Gruppe ist aufgeklappt und die Seite dorthin
  /// gescrollt (Antippen des Symbols auf der Wort-Seite). null = Anfang.
  final String? eintragId;

  @override
  State<SymbolAnleitungScreen> createState() => _SymbolAnleitungScreenState();
}

class _SymbolAnleitungScreenState extends State<SymbolAnleitungScreen> {
  final _ziel = GlobalKey();

  @override
  void initState() {
    super.initState();
    if (widget.eintragId == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ziel = _ziel.currentContext;
      if (ziel != null) Scrollable.ensureVisible(ziel);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppL10n.meaning(context,
            fa: 'راهنمای اشکال', en: 'Guide to the symbols')),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _Grundlagen(),
            for (final g in grammatikonKatalog)
              _Gruppe(g, eintragId: widget.eintragId, zielKey: _ziel),
          ],
        ),
      ),
    );
  }
}

/// Überblick: Farbe = Genus, Form = Kasus, Größe = Rolle.
class _Grundlagen extends StatelessWidget {
  const _Grundlagen();

  static GrammatikonDescriptor _nomen(Color farbe,
          {String shape = 'quadrat', String fuellung = 'voll'}) =>
      GrammatikonDescriptor(shape: shape, fuellung: fuellung, color: farbe);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme.bodyMedium?.copyWith(height: 1.7);
    Widget titel(String fa, String en) => Padding(
          padding: const EdgeInsets.only(top: AppSizes.md, bottom: 4),
          child: Text(AppL10n.meaning(context, fa: fa, en: en),
              style: theme.textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.w800)),
        );
    Widget reihe(List<(GrammatikonDescriptor, String)> teile) => Wrap(
          spacing: AppSizes.md,
          runSpacing: AppSizes.sm,
          children: [
            for (final (symbol, name) in teile)
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GrammatikonFormSymbol(symbol, size: 44),
                  const SizedBox(height: 4),
                  Text(name,
                      textDirection: TextDirection.ltr,
                      style: theme.textTheme.bodySmall),
                ],
              ),
          ],
        );

    return Card(
      margin: const EdgeInsets.only(bottom: AppSizes.md),
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppL10n.meaning(context,
                  fa: 'کنار هر کلمه یک علامت کوچک هست. با آن در یک نگاه می‌فهمی '
                      'کلمه چه نوعی است و چه ویژگی‌ای دارد. لازم نیست چیزی حفظ '
                      'کنی: هر شکل یک منطق ساده دارد.',
                  en: 'Every word has a small symbol next to it. It shows at a '
                      'glance what kind of word it is. There is nothing to '
                      'memorise: every shape has a simple logic.'),
              style: text,
            ),
            titel('رنگ یعنی جنس', 'Colour means gender'),
            reihe([
              (_nomen(GrammatikonSpec.maskulin), 'der'),
              (_nomen(GrammatikonSpec.feminin), 'die'),
              (_nomen(GrammatikonSpec.neutral), 'das'),
              (_nomen(GrammatikonSpec.plural), 'Plural'),
              (
                _nomen(GrammatikonSpec.beideGenera, fuellung: 'halb_unten'),
                'der / die'
              ),
            ]),
            titel('شکل یعنی حالت (Kasus)', 'Shape means case'),
            reihe([
              for (final (shape, name) in const [
                ('quadrat', 'Nominativ'),
                ('raute', 'Akkusativ'),
                ('dreieck_links', 'Dativ'),
                ('ellipse', 'Genitiv'),
              ])
                (_nomen(GrammatikonSpec.neutral, shape: shape), name),
            ]),
            titel('خالی یعنی بدون جنس', 'Empty means no gender'),
            Text(
              deutschImText(AppL10n.meaning(context,
                  fa: 'اگر شکلی خالی است، کلمه جنس ندارد یا آن را نشان نمی‌دهد، '
                      'مثل klein یا ich. مثال‌های پایین بیشتر سبز هستند، چون با '
                      'das ساخته شده‌اند. با der آبی و با die قرمز می‌شوند.',
                  en: 'If a shape is empty, the word has no gender or does not '
                      'show it, like klein or ich. Most examples below are green '
                      'because they use das. With der they turn blue, with die red.')),
              style: text,
            ),
          ],
        ),
      ),
    );
  }
}

class _Gruppe extends StatelessWidget {
  const _Gruppe(this.gruppe, {required this.eintragId, required this.zielKey});
  final GrammatikonGruppe gruppe;
  final String? eintragId;
  final GlobalKey zielKey;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final offen = gruppe.eintraege.any((e) => e.id == eintragId);
    return Card(
      margin: const EdgeInsets.only(bottom: AppSizes.sm),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        // Eigener Schlüssel: ein früher zugeklappter Stand darf das gesuchte
        // Symbol nicht verstecken.
        key: PageStorageKey('symbole_${gruppe.id}${offen ? '_$eintragId' : ''}'),
        initiallyExpanded: offen,
        shape: const Border(),
        collapsedShape: const Border(),
        leading:
            GrammatikonFormSymbol(gruppe.eintraege.first.symbol, size: 40),
        title: Text(gruppe.titelDe,
            style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: AppL10n.meaning(context, fa: gruppe.titelFa, en: '').isEmpty
            ? null
            : Text(gruppe.titelFa),
        childrenPadding: const EdgeInsets.fromLTRB(
            AppSizes.md, 0, AppSizes.md, AppSizes.md),
        expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            deutschImText(AppL10n.meaning(context,
                fa: gruppe.logikFa, en: gruppe.logikEn)),
            style: theme.textTheme.bodyMedium?.copyWith(height: 1.7),
          ),
          for (final e in gruppe.eintraege) ...[
            Divider(
                key: e.id == eintragId ? zielKey : null, height: AppSizes.xl),
            _Eintrag(e, hervor: e.id == eintragId),
          ],
        ],
      ),
    );
  }
}

class _Eintrag extends StatelessWidget {
  const _Eintrag(this.eintrag, {this.hervor = false});
  final GrammatikonEintrag eintrag;

  /// Das gesuchte Symbol: Rahmen in der Akzentfarbe.
  final bool hervor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final e = eintrag;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                border: hervor
                    ? Border.all(color: theme.colorScheme.primary, width: 3)
                    : null,
                borderRadius: BorderRadius.circular(14),
              ),
              child: GrammatikonFormSymbol(e.symbol, size: 64),
            ),
            const SizedBox(width: AppSizes.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  WortText(
                    wort: e.wort,
                    endung: e.endung,
                    color: GrammatikonSpec.textFarbe(e.symbol.color) ==
                            GrammatikonSpec.verb
                        ? null
                        : GrammatikonSpec.textFarbe(e.symbol.color),
                    style: theme.textTheme.titleLarge,
                  ),
                  Text(e.name,
                      textDirection: TextDirection.ltr,
                      style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant)),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSizes.sm),
        Text(
          deutschImText(
              AppL10n.meaning(context, fa: e.logikFa, en: e.logikEn)),
          style: theme.textTheme.bodyMedium?.copyWith(height: 1.7),
        ),
        SatzKarte(GrammatikTeil(de: e.satzDe, fa: e.satzFa, en: e.satzEn)),
      ],
    );
  }
}
