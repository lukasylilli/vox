// FILE: lib/features/pruefungen/screens/uebungen_sitzung_screen.dart
// PHASE: Übungen — eine Sammlung, vier Orte (Lukas 2026-12-17,
//        docs/zukunft/UEBUNGEN.md «🗂️») · Stufe 2 «alte Übungen ordnen»
// PURPOSE: Freie Übung einer festen Liste aus Prüfungen::Übungen — genau
//          diese Übungen in dieser Reihenfolge (Niveau, Lektion), ohne Limit,
//          OHNE Fortschritt (Lukas: «جعبه ها فقط در خود لایتنر عوض میشن»);
//          eine falsch beantwortete Übung kommt in derselben Sitzung wieder
//          (ans Ende) und zählt am Ende nicht als richtig.
//          Eine Liste kann beides enthalten:
//          · Wort-Übungen (Karte + Übungsart) — Ansicht UebungFrageAnsicht
//            (dieselbe wie im Leitner);
//          · Grammatik-Übungen (Schlüssel «<lektion>/<id>») — Ansicht
//            UebungKarte (dieselbe wie früher auf der Lektionsseite).
//          Jede Übung hat eine feste Form (uebungKarte, BeispielUebungen.fest).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_sizes.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/widgets/vox_button.dart';
import '../../grammatik/controllers/grammatik_lektion_controller.dart'
    show grammatikAlleUebungenProvider;
import '../../grammatik/models/grammatik_uebung.dart';
import '../../grammatik/widgets/uebung_karte.dart';
import '../../grammatik/widgets/uebungs_sitzung.dart' show uebungWeiterKey;
import '../../leitner/data/uebung_fragen.dart';
import '../../leitner/screens/uebung_sitzung_screen.dart'
    show UebungFrageAnsicht;
import '../../vokabular/controllers/vokabular_controller.dart';
import '../data/uebungen_katalog.dart';

/// Eine Aufgabe der Sitzung: genau eins von [wort] / [grammatik].
typedef _Aufgabe = ({
  String schluessel,
  UebungFrage? wort,
  GrammatikUebung? grammatik,
});

class UebungenSitzungScreen extends ConsumerStatefulWidget {
  const UebungenSitzungScreen({super.key, required this.eintraege});

  final List<UebungEintrag> eintraege;

  @override
  ConsumerState<UebungenSitzungScreen> createState() =>
      _UebungenSitzungScreenState();
}

class _UebungenSitzungScreenState extends ConsumerState<UebungenSitzungScreen> {
  List<_Aufgabe> _aufgaben = [];
  bool _geladen = false;
  int _i = 0;
  int _richtig = 0;

  /// Zahl der verschiedenen Übungen (die Liste wächst, wenn Falsches
  /// wiederkommt) und die Übungen, die schon einmal falsch waren.
  int _anzahl = 0;
  final Set<String> _malFalsch = {};

  /// Grammatik-Übung: Ergebnis nach «prüfen» (null = noch offen).
  bool? _grammatikOk;

  @override
  void initState() {
    super.initState();
    _laden();
  }

  Future<void> _laden() async {
    final byId = await ref.read(vokabIndexByIdProvider.future);
    final grammatik = widget.eintraege.any((e) => e.istGrammatik)
        ? await ref.read(grammatikAlleUebungenProvider.future)
        : const <String, GrammatikUebung>{};
    final aufgaben = <_Aufgabe>[];
    for (final e in widget.eintraege) {
      if (e.istGrammatik) {
        final g = grammatik[e.grammatik];
        if (g != null) {
          aufgaben.add((schluessel: e.grammatik, wort: null, grammatik: g));
        }
        continue;
      }
      final w = byId[e.wortId];
      final f = w == null ? null : uebungKarte(e.uebung, w, byId);
      if (f != null) {
        aufgaben.add((
          schluessel: '${e.wortId}|${e.uebung}',
          wort: f,
          grammatik: null,
        ));
      }
    }
    if (mounted) {
      setState(() {
        _aufgaben = aufgaben;
        _anzahl = aufgaben.length;
        _geladen = true;
      });
    }
  }

  Future<void> _weiter(bool ok) async {
    final a = _aufgaben[_i];
    setState(() {
      if (!ok) {
        _malFalsch.add(a.schluessel);
        _aufgaben = [..._aufgaben, a];
      } else if (!_malFalsch.contains(a.schluessel)) {
        _richtig++;
      }
      _i++;
      _grammatikOk = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final titel = AppL10n.t(context, 'uebungen_titel');
    if (!_geladen) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_aufgaben.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(titel)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.lg),
            child: Text(
              AppL10n.t(context, 'uebung_frei_keine'),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }
    if (_i >= _aufgaben.length) {
      return Scaffold(
        appBar: AppBar(title: Text(titel)),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.emoji_events_rounded, size: 64),
              const SizedBox(height: AppSizes.md),
              Text(
                '$_richtig / $_anzahl',
                key: const ValueKey('uebungen_ergebnis'),
                style: Theme.of(context).textTheme.headlineMedium,
              ),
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

    final a = _aufgaben[_i];
    final g = a.grammatik;
    return Scaffold(
      appBar: AppBar(
        title: Text('$titel · ${_i + 1}/${_aufgaben.length}'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: LinearProgressIndicator(value: _i / _aufgaben.length),
        ),
      ),
      body: g == null
          ? UebungFrageAnsicht(
              // neue Frage ⇒ neuer Zustand (Eingabe leer)
              key: ValueKey('uebung_frage_$_i'),
              frage: a.wort!,
              onFertig: _weiter,
            )
          : ListView(
              key: ValueKey('grammatik_uebung_$_i'),
              padding: const EdgeInsets.all(AppSizes.md),
              children: [
                UebungKarte(
                  key: ValueKey('${g.schluessel}#$_i'),
                  uebung: g,
                  onGeprueft: (ok) => setState(() => _grammatikOk = ok),
                ),
                if (_grammatikOk case final ok?) ...[
                  const SizedBox(height: AppSizes.lg),
                  VoxButton.primary(
                    key: uebungWeiterKey,
                    label: AppL10n.t(context, 'next'),
                    expand: true,
                    onPressed: () => _weiter(ok),
                  ),
                ],
              ],
            ),
    );
  }
}
