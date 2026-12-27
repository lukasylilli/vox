// FILE: lib/features/leitner/screens/uebung_sitzung_screen.dart
// PHASE: X.5 / Wortschatz 4ح Stufe 5 — die neuen Übungen (Lukas 2026-12-06)
// PURPOSE: Übt EINE Übung eines Decks (oder aller Decks).
//          Zwei Modi (Lukas 2026-12-07, UEBUNGEN.md Entscheidung 8):
//          · Leitner ([frei] = false): heute fällige und neue Karten dieser
//            Übung (eigener Leitner-Stand, Prinzip 6); jede Antwort bewertet
//            die Karte genau wie der Leitner (richtig ⇒ ein Fach weiter,
//            falsch ⇒ Fach 1).
//          · Frei ([frei] = true, Auswendiglernen): ALLE Karten des Decks,
//            ohne Obergrenze; NICHTS wird gespeichert; eine falsch
//            beantwortete Frage kommt in derselben Sitzung wieder (ans Ende).
//          Feste Form je Übung (Lukas 2026-12-17, [uebungKarte]); Schreiben
//          nur mit eigener Tastatur (Lukas 2026-12-13); nach der Antwort:
//          richtig / falsch + richtige Antwort.
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/widgets/vox_button.dart';
import '../../grammatik/models/grammatik_uebung.dart' show GrammatikUebung;
import '../../grammatik/widgets/uebung_karte.dart';
import '../../grammatik/widgets/uebungs_sitzung.dart' show uebungWeiterKey;
import '../../pruefungen/controllers/feste_uebungen_controller.dart'
    show FesteUebung, festeUebungenProvider;
import '../../vokabular/controllers/vokabular_controller.dart';
import '../../pruefungen/controllers/uebungen_controller.dart'
    show uebungenKatalogProvider;
import '../controllers/leitner_controller.dart';
import '../data/standard_decks.dart' show standardDeckPraefix;
import '../data/uebung_fragen.dart';
import '../widgets/uebung_eingabe.dart' show UebungTippFeld;

class UebungSitzungScreen extends ConsumerStatefulWidget {
  const UebungSitzungScreen(
      {super.key, required this.uebung, this.deckId, this.frei = false})
      : assert(!frei || deckId != null);

  // Freie Übung einer festen Liste aus Prüfungen::Übungen (auch
  // Grammatik-Übungen): pruefungen/screens/uebungen_sitzung_screen.dart.

  final String uebung;
  final String? deckId;

  /// Freie Übung (Auswendiglernen): ohne Limit, ohne Fortschritt.
  final bool frei;

  @override
  ConsumerState<UebungSitzungScreen> createState() =>
      _UebungSitzungScreenState();
}

class _UebungSitzungScreenState extends ConsumerState<UebungSitzungScreen> {
  List<UebungFrage> _fragen = [];
  bool _geladen = false;
  int _i = 0;
  int _richtig = 0;

  /// Freie Übung: Zahl der verschiedenen Karten (die Liste [_fragen] wächst,
  /// wenn falsch Beantwortetes wiederkommt) und die Karten, die schon
  /// einmal falsch waren (zählen am Ende nicht als «richtig»).
  int _kartenZahl = 0;
  final Set<String> _malFalsch = {};
  late final Random _zufall = Random();

  @override
  void initState() {
    super.initState();
    _laden();
  }

  Future<void> _laden() async {
    // Gesamtlimit (Lukas 2026-12-10): zählt, was heute in ALLEN Übungen
    // geübt wurde ⇒ alle Rechnungen frisch.
    for (final u in uebungenNeu) {
      ref.invalidate(deckRechnerUebungProvider(u));
    }
    final ids = widget.frei
        ? ([...await ref.read(freieUebungKartenProvider(
                (deckId: widget.deckId!, uebung: widget.uebung))
            .future)]
          ..shuffle(_zufall))
        : [
            for (final k in await ref.read(uebungenGesamtSitzungProvider(
                    (deckId: widget.deckId, uebung: widget.uebung))
                .future))
              k.wort,
          ];
    final byId = await ref.read(vokabIndexByIdProvider.future);
    final fest = widget.uebung == uebungFest
        ? await ref.read(festeUebungenProvider.future)
        : const <String, FesteUebung>{};
    // Feste Übungskarte (Lukas 2026-12-17) — nie vom Fach abhängig.
    final fragen = <UebungFrage>[
      for (final id in ids)
        ?uebungKarteFuer(widget.uebung, id, byId, fest),
    ];
    if (mounted) {
      setState(() {
        _fragen = fragen;
        _kartenZahl = fragen.length;
        _geladen = true;
      });
    }
  }

  Future<void> _weiter(bool ok) async {
    final f = _fragen[_i];
    if (widget.frei) {
      // Freie Übung: nichts speichern; Falsches kommt ans Ende wieder.
      setState(() {
        // Schlüssel = Karte + Übung (eine Liste kann ein Wort mehrfach
        // haben, je Übungsart einmal).
        final schluessel = '${f.wortId}|${f.uebung}';
        if (!ok) {
          _malFalsch.add(schluessel);
          _fragen = [..._fragen, f];
        } else if (!_malFalsch.contains(schluessel)) {
          _richtig++;
        }
        _i++;
      });
      return;
    }
    await ref
        .read(leitnerDaoProvider)
        .bewerten(f.wortId, widget.uebung, gewusst: ok);
    if (!mounted) return;
    setState(() {
      if (ok) _richtig++;
      _i++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final titel = AppL10n.t(context, 'uebung_${widget.uebung}');
    if (!_geladen) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_fragen.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(titel)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.lg),
            child: Text(
                AppL10n.t(
                    context, widget.frei ? 'uebung_frei_keine' : 'uebung_keine'),
                textAlign: TextAlign.center),
          ),
        ),
      );
    }
    if (_i >= _fragen.length) {
      return Scaffold(
        appBar: AppBar(title: Text(titel)),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.emoji_events_rounded, size: 64),
              const SizedBox(height: AppSizes.md),
              Text('$_richtig / ${widget.frei ? _kartenZahl : _fragen.length}',
                  style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: AppSizes.lg),
              VoxButton.primary(
                label: AppL10n.t(context, 'uebung_fertig'),
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ],
          ),
        ),
      );
    }

    final f = _fragen[_i];
    return Scaffold(
      appBar: AppBar(
        title: Text('$titel · ${_i + 1}/${_fragen.length}'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: LinearProgressIndicator(value: _i / _fragen.length),
        ),
      ),
      body: UebungFrageAnsicht(
        // neue Frage ⇒ neuer Zustand (Eingabe leer)
        key: ValueKey('uebung_frage_$_i'),
        frage: f,
        onFertig: _weiter,
      ),
    );
  }
}

/// Heute fällige und neue Fragen der [uebungen] eines Decks (null = alle
/// Decks) — Leitner-Modus, mit den Limits der Decks; jede Übung ihr eigener
/// Stand (Prinzip 6). Für den Leitner (Lukas 2026-12-07); Reihenfolge nach
/// Niveau und Lektion (Lukas 2026-12-17).
Future<List<({String uebung, UebungFrage frage})>> leitnerUebungFragenLaden(
    WidgetRef ref, String? deckId, List<String> uebungen,
    {Random? zufall}) async {
  final byId = await ref.read(vokabIndexByIdProvider.future);
  for (final u in uebungenNeu) {
    ref.invalidate(deckRechnerUebungProvider(u));
  }
  // Limit je Übung + Gesamtlimit des Mutter-Decks (Lukas 2026-12-10).
  final gewaehlt = uebungen.toSet();
  final karten = [
    for (final k in await ref.read(
        uebungenGesamtSitzungProvider((deckId: deckId, uebung: null)).future))
      if (gewaehlt.contains(k.uebung)) k,
  ];
  final fest = gewaehlt.contains(uebungFest)
      ? await ref.read(festeUebungenProvider.future)
      : const <String, FesteUebung>{};
  final alle = <({String uebung, UebungFrage frage})>[];
  for (final u in uebungen) {
    final ids = [
      for (final k in karten)
        if (k.uebung == u) k.wort,
    ];
    if (ids.isEmpty) continue;
    for (final id in ids) {
      if (uebungKarteFuer(u, id, byId, fest) case final f?) {
        alle.add((uebung: u, frage: f));
      }
    }
  }
  // Immer der Reihe nach: Niveau (A1 … C2), Lektion, Wort, Übungsart —
  // nie zufällig (Lukas 2026-12-17). Reihenfolge = Prüfungen::Übungen.
  final katalog = await ref.read(uebungenKatalogProvider.future);
  final art = {for (final (i, u) in uebungenNeu.indexed) u: i};
  alle.sort((a, b) {
    final r = katalog
        .rangUebung(a.frage.wortId, a.uebung)
        .compareTo(katalog.rangUebung(b.frage.wortId, b.uebung));
    return r != 0 ? r : art[a.uebung]!.compareTo(art[b.uebung]!);
  });
  return alle;
}

/// Die Übungskarte zu [id] — Wortkarte (byId) oder feste Übung ([uebungFest],
/// [fest]). null ⇒ passt nicht / unbekannt.
UebungFrage? uebungKarteFuer(String uebung, String id,
    Map<String, Map<String, dynamic>> byId, Map<String, FesteUebung> fest) {
  if (uebung == uebungFest) {
    final f = fest[id];
    return f == null ? null : festeUebungFrage(id, f.uebung);
  }
  final e = byId[id];
  return e == null ? null : uebungKarte(uebung, e, byId);
}

/// EINE Übungsfrage: Frage, Auswahl oder Eingabe (mit ä ö ü ß), danach
/// richtig/falsch + richtige Antwort und «weiter». [onFertig] bekommt, ob
/// richtig geantwortet wurde. Gebraucht in der Übungssitzung und mitten im
/// Leitner (Lukas 2026-12-07: Übungen sind Leitner-Karten).
class UebungFrageAnsicht extends StatefulWidget {
  const UebungFrageAnsicht(
      {super.key, required this.frage, required this.onFertig});
  final UebungFrage frage;
  final Future<void> Function(bool richtig) onFertig;

  @override
  State<UebungFrageAnsicht> createState() => _UebungFrageAnsichtState();
}

class _UebungFrageAnsichtState extends State<UebungFrageAnsicht> {
  String? _gewaehlt; // gegebene Antwort (null = noch offen)
  final _gelegt = <int>[]; // Bausteine in gelegter Reihenfolge
  bool _sendet = false;
  final _eingabe = TextEditingController();

  @override
  void dispose() {
    _eingabe.dispose();
    super.dispose();
  }

  void _antworten(String a) => setState(() => _gewaehlt = a);

  Future<void> _weiter() async {
    if (_sendet) return;
    _sendet = true;
    await widget.onFertig(widget.frage.richtig(_gewaehlt ?? ''));
  }

  bool _aufgedeckt = false;

  /// Feste Übung (Grammatik, frühere Deck-Quiz — Lukas 2026-12-17): die
  /// Ansicht der Grammatik-Übungen; nach «prüfen» richtig/falsch und
  /// «weiter» — bewertet wie jede andere Übungsfrage.
  bool? _festOk;
  Widget _fest(BuildContext context, GrammatikUebung g) => ListView(
        padding: const EdgeInsets.all(AppSizes.md),
        children: [
          UebungKarte(
            key: ValueKey('fest_${g.schluessel}'),
            uebung: g,
            onGeprueft: (ok) => setState(() => _festOk = ok),
          ),
          if (_festOk case final ok?) ...[
            const SizedBox(height: AppSizes.lg),
            VoxButton.primary(
              key: uebungWeiterKey,
              label: AppL10n.t(context, 'next'),
              expand: true,
              onPressed: () {
                if (_sendet) return;
                _sendet = true;
                widget.onFertig(ok);
              },
            ),
          ],
        ],
      );

  /// Karte zum Aufdecken (Lukas 2026-12-17, «معنی برعکس»): vorne die
  /// Bedeutung, hinten der Konnektor; bewertet wird wie eine Leitner-Karte
  /// mit «بلد بودم / نمی‌دونستم».
  Widget _aufdecken(BuildContext context, UebungFrage f) {
    final theme = Theme.of(context);
    final fa = AppL10n.isFa(context);
    return ListView(
      padding: const EdgeInsets.all(AppSizes.lg),
      children: [
        if (f.hinweis != null)
          Text(f.hinweis![fa ? 'fa' : 'en'] ?? '',
              key: const ValueKey('uebung_vorne'),
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: AppSizes.sm),
        Text(f.frage,
            key: const ValueKey('uebung_frage'),
            textAlign: TextAlign.center,
            textDirection: TextDirection.ltr,
            style: theme.textTheme.titleSmall
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        const SizedBox(height: AppSizes.xl),
        if (!_aufgedeckt)
          VoxButton.primary(
            key: const ValueKey('uebung_aufdecken'),
            label: AppL10n.t(context, 'uebung_aufdecken'),
            onPressed: () => setState(() => _aufgedeckt = true),
          )
        else ...[
          Text(f.antwort,
              key: const ValueKey('uebung_hinten'),
              textAlign: TextAlign.center,
              textDirection: TextDirection.ltr,
              style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: theme.colorScheme.primary)),
          const SizedBox(height: AppSizes.xl),
          Row(
            children: [
              Expanded(
                child: VoxButton.destructiveOutlined(
                  key: const ValueKey('uebung_nicht_gewusst'),
                  label: AppL10n.t(context, 'didn_t_know'),
                  icon: Icons.close_rounded,
                  size: VoxButtonSize.large,
                  onPressed: () => _selbst(false),
                ),
              ),
              const SizedBox(width: AppSizes.md),
              Expanded(
                child: VoxButton.success(
                  key: const ValueKey('uebung_gewusst'),
                  label: AppL10n.t(context, 'knew_it'),
                  icon: Icons.check_rounded,
                  size: VoxButtonSize.large,
                  onPressed: () => _selbst(true),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Future<void> _selbst(bool gewusst) async {
    if (_sendet) return;
    _sendet = true;
    await widget.onFertig(gewusst);
  }

  @override
  Widget build(BuildContext context) {
    final f = widget.frage;
    if (f.aufdecken) return _aufdecken(context, f);
    if (f.fest case final g?) return _fest(context, g);
    final theme = Theme.of(context);
    final fa = AppL10n.isFa(context);
    final beantwortet = _gewaehlt != null;
    final ok = beantwortet && f.richtig(_gewaehlt!);

    return ListView(
        padding: const EdgeInsets.all(AppSizes.lg),
        children: [
          if (f.hinweis != null)
            Text('(${f.hinweis![fa ? 'fa' : 'en']})',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleSmall
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          const SizedBox(height: AppSizes.md),
          Text(f.frage,
              key: const ValueKey('uebung_frage'),
              textAlign: TextAlign.center,
              textDirection: TextDirection.ltr,
              style: theme.textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w800)),
          // Regel Lukas 2026-12-20: was genau getippt wird.
          if (f.antwortForm case final form?) ...[
            const SizedBox(height: AppSizes.sm),
            Text(form[fa ? 'fa' : 'en'] ?? '',
                key: const ValueKey('uebung_antwortform'),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w600)),
          ],
          const SizedBox(height: AppSizes.xl),
          if (f.ordnen) ...[
            // Bausteine ordnen (Deck ③, Lukas 2026-12-07): antippen in der
            // richtigen Reihenfolge; Antippen oben legt zurück.
            Wrap(
              key: const ValueKey('uebung_gelegt'),
              alignment: WrapAlignment.center,
              textDirection: TextDirection.ltr,
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < _gelegt.length; i++)
                  InputChip(
                    label: Text(f.bausteine[_gelegt[i]]),
                    onPressed: beantwortet
                        ? null
                        : () => setState(() => _gelegt.removeAt(i)),
                  ),
              ],
            ),
            const Divider(height: AppSizes.xl),
            Wrap(
              key: const ValueKey('uebung_bausteine'),
              alignment: WrapAlignment.center,
              textDirection: TextDirection.ltr,
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < f.bausteine.length; i++)
                  if (!_gelegt.contains(i))
                    ActionChip(
                      label: Text(f.bausteine[i]),
                      onPressed: beantwortet
                          ? null
                          : () => setState(() {
                                _gelegt.add(i);
                                if (_gelegt.length == f.bausteine.length) {
                                  _gewaehlt = [
                                    for (final j in _gelegt) f.bausteine[j]
                                  ].join(' ');
                                }
                              }),
                    ),
              ],
            ),
          ] else if (!f.schreiben)
            for (final o in f.optionen)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSizes.sm),
                child: _Option(
                  text: f.zeige(o, fa),
                  rtl: fa && f.optionenText.containsKey(o),
                  zustand: !beantwortet
                      ? null
                      : o == f.antwort
                          ? true
                          : (o == _gewaehlt ? false : null),
                  onTap: beantwortet ? null : () => _antworten(o),
                ),
              )
          else if (f.felder.isNotEmpty)
            // Mehrere Felder (Deck ① nva_formen, Lukas 2026-12-19).
            beantwortet
                ? const SizedBox.shrink()
                : UebungTippFeld(
                    key: ValueKey('felder_${f.wortId}_${f.uebung}'),
                    felder: f.felder,
                    onAntwort: _antworten)
          else ...[
            TextField(
              key: const ValueKey('uebung_eingabe'),
              controller: _eingabe,
              enabled: !beantwortet,
              textDirection: TextDirection.ltr,
              autocorrect: false,
              enableSuggestions: false,
              decoration: InputDecoration(
                  border: const OutlineInputBorder(),
                  hintText: AppL10n.t(context, 'uebung_schreiben')),
              onSubmitted: beantwortet ? null : _antworten,
            ),
            // Lukas 2026-12-13: nur mit der eigenen Tastatur tippen —
            // keine Buchstaben-Knöpfe (ä ö ü ß) unter dem Feld.
            if (!beantwortet) ...[
              const SizedBox(height: AppSizes.md),
              VoxButton.primary(
                label: AppL10n.t(context, 'uebung_pruefen'),
                onPressed: () => _antworten(_eingabe.text),
              ),
            ],
          ],
          if (beantwortet) ...[
            const SizedBox(height: AppSizes.lg),
            Text(
              ok
                  ? AppL10n.t(context, 'uebung_richtig')
                  : '${AppL10n.t(context, 'uebung_falsch')} '
                      '${f.zeige(f.antwort, fa)}',
              key: const ValueKey('uebung_ergebnis'),
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                  color: ok ? Colors.green.shade700 : Colors.red.shade700,
                  fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: AppSizes.md),
            VoxButton.primary(
              label: AppL10n.t(context, 'uebung_weiter'),
              onPressed: _weiter,
            ),
          ],
        ],
    );
  }
}

class _Option extends StatelessWidget {
  const _Option(
      {required this.text, this.zustand, this.onTap, this.rtl = false});
  final String text;

  /// Persische Bedeutung als Option (Deck ① nva_bedeutung).
  final bool rtl;

  /// null = neutral, true = richtig, false = falsch gewählt.
  final bool? zustand;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final farbe = switch (zustand) {
      true => Colors.green.shade100,
      false => Colors.red.shade100,
      null => scheme.surfaceContainerHigh,
    };
    return Material(
      color: farbe,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
          child: Text(text,
              textAlign: TextAlign.center,
              textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700)),
        ),
      ),
    );
  }
}

/// Auswahl der Übungen eines Decks im Leitner (mit der Zahl der heute
/// dranen Karten).
///
/// [frei] (Auswendiglernen): KEINE eigene Übungsseite mehr (Lukas
/// 2026-12-17: «هیچ جایی تمرین جداگانه ای ساخته یا نمایش داده نمیشه») —
/// öffnet Prüfungen::Übungen mit dem Thema des Buch-Decks
/// (`std:buch:konnektoren` ⇒ `konnektoren`).
Future<void> uebungAuswahlZeigen(BuildContext context, String? deckId,
    {bool frei = false}) async {
  if (frei) {
    await GoRouter.of(context)
        .push(AppRoutes.uebungenThema(buchThema(deckId ?? '')));
    return;
  }
  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (_) => _UebungAuswahl(deckId: deckId),
  );
}

/// Thema eines Buch-Decks für Prüfungen::Übungen.
String buchThema(String buchDeckId) =>
    buchDeckId.replaceFirst('${standardDeckPraefix}buch:', '');

class _UebungAuswahl extends ConsumerWidget {
  const _UebungAuswahl({this.deckId});
  final String? deckId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(AppL10n.t(context, 'uebungen_titel'),
              style: Theme.of(context).textTheme.titleMedium),
          // Nur Übungen, die es hier gibt; lange Listen lassen sich rollen.
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final u in ref
                        .watch(uebungsArtenVonDeckProvider(deckId))
                        .valueOrNull ??
                    const <String>[])
                  Consumer(builder: (context, ref, _) {
                    final n = ref
                        .watch(uebungenGesamtSitzungProvider(
                            (deckId: deckId, uebung: u)))
                        .valueOrNull
                        ?.length;
                    return ListTile(
                      key: ValueKey('uebung_wahl_$u'),
                      leading: const Icon(Icons.fitness_center_rounded),
                      title: Text(AppL10n.t(context, 'uebung_$u')),
                      trailing: Text(n == null ? '…' : '$n'),
                      enabled: (n ?? 0) > 0,
                      onTap: () {
                        Navigator.of(context).pop();
                        Navigator.of(context).push(MaterialPageRoute(
                            builder: (_) =>
                                UebungSitzungScreen(uebung: u, deckId: deckId)));
                      },
                    );
                  }),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSizes.md),
            child: Text(
                AppL10n.t(context, 'uebung_notiz_hinweis'),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall),
          ),
        ],
      ),
    );
  }
}
