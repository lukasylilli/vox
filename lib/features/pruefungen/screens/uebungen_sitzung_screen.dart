// FILE: lib/features/pruefungen/screens/uebungen_sitzung_screen.dart
// PHASE: Übungen — eine Sammlung, vier Orte (Lukas 2026-12-17,
//        docs/zukunft/UEBUNGEN.md «🗂️») · Stufe 2 «alte Übungen ordnen»
// PURPOSE: Freie Übung einer festen Liste aus Prüfungen::Übungen — genau
//          diese Übungen in dieser Reihenfolge (Niveau, Lektion), ohne Limit,
//          OHNE Fortschritt (Lukas: «جعبه ها فقط در خود لایتنر عوض میشن»);
//          eine falsch beantwortete Übung kommt in derselben Sitzung wieder
//          (ans Ende) und zählt am Ende nicht als richtig.
//          Eine Liste kann Wort-Übungen (Karte + Übungsart) und feste Übungen
//          (Grammatik, frühere Deck-Quiz) enthalten — dieselbe Ansicht wie im
//          Leitner (UebungFrageAnsicht, uebungKarteFuer). Jede Übung hat eine
//          feste Form.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_sizes.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/widgets/vox_button.dart';
import '../../leitner/data/uebung_fragen.dart';
import '../../leitner/screens/uebung_sitzung_screen.dart'
    show UebungFrageAnsicht, uebungKarteFuer;
import '../../vokabular/controllers/vokabular_controller.dart';
import '../controllers/feste_uebungen_controller.dart';
import '../data/uebungen_katalog.dart';

class UebungenSitzungScreen extends ConsumerStatefulWidget {
  const UebungenSitzungScreen({super.key, required this.eintraege});

  final List<UebungEintrag> eintraege;

  @override
  ConsumerState<UebungenSitzungScreen> createState() =>
      _UebungenSitzungScreenState();
}

class _UebungenSitzungScreenState extends ConsumerState<UebungenSitzungScreen> {
  List<UebungFrage> _fragen = [];
  bool _geladen = false;
  int _i = 0;
  int _richtig = 0;

  /// Zahl der verschiedenen Übungen (die Liste wächst, wenn Falsches
  /// wiederkommt) und die Übungen, die schon einmal falsch waren.
  int _anzahl = 0;
  final Set<String> _malFalsch = {};

  @override
  void initState() {
    super.initState();
    _laden();
  }

  Future<void> _laden() async {
    final byId = await ref.read(vokabIndexByIdProvider.future);
    final fest = widget.eintraege.any((e) => e.istFest)
        ? await ref.read(festeUebungenProvider.future)
        : const <String, FesteUebung>{};
    final fragen = <UebungFrage>[
      for (final e in widget.eintraege)
        ?uebungKarteFuer(
            e.istFest ? uebungFest : e.uebung, e.schluessel, byId, fest),
    ];
    if (mounted) {
      setState(() {
        _fragen = fragen;
        _anzahl = fragen.length;
        _geladen = true;
      });
    }
  }

  Future<void> _weiter(bool ok) async {
    final f = _fragen[_i];
    final schluessel = '${f.wortId}|${f.uebung}';
    setState(() {
      if (!ok) {
        _malFalsch.add(schluessel);
        _fragen = [..._fragen, f];
      } else if (!_malFalsch.contains(schluessel)) {
        _richtig++;
      }
      _i++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final titel = AppL10n.t(context, 'uebungen_titel');
    if (!_geladen) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_fragen.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(titel)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.lg),
            child: Text(AppL10n.t(context, 'uebung_frei_keine'),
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
              Text('$_richtig / $_anzahl',
                  key: const ValueKey('uebungen_ergebnis'),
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
    return Scaffold(
      appBar: AppBar(
        title: Text('$titel · ${_i + 1}/${_fragen.length}'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: LinearProgressIndicator(value: _i / _fragen.length),
        ),
      ),
      body: UebungFrageAnsicht(
        // neue Frage ⇒ neuer Zustand
        key: ValueKey('uebung_frage_$_i'),
        frage: _fragen[_i],
        onFertig: _weiter,
      ),
    );
  }
}
