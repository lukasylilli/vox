// FILE: lib/features/sprechen/screens/sprechen_home_screen.dart
// PURPOSE: Bereich Sprechen / مکالمه (Lukas 2026-12-29, vorläufig wie die
//          Grammatik; docs/zukunft/SPRECHEN.md): Suche (auch «#A2 #Reise»)
//          und Ordner. Derselbe Bildschirm zeigt auch einen Unterordner
//          ([pfad], Route /sprechen/ordner?pfad=b2/passiv).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_sizes.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/widgets/ordner_zeile.dart';
import '../../../core/widgets/vox_search_field.dart';
import '../controllers/sprechen_controller.dart';
import '../widgets/sprech_zeilen.dart';

class SprechenHomeScreen extends ConsumerStatefulWidget {
  const SprechenHomeScreen({super.key, this.pfad = const []});

  final List<String> pfad;

  @override
  ConsumerState<SprechenHomeScreen> createState() => _SprechenHomeScreenState();
}

class _SprechenHomeScreenState extends ConsumerState<SprechenHomeScreen> {
  final _such = TextEditingController();

  @override
  void initState() {
    super.initState();
    _such.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _such.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final katalog = ref.watch(sprechKatalogProvider);
    final namen = katalog.valueOrNull?.pfadNamen(widget.pfad) ?? const [];
    final suche = _such.text.trim();
    return Scaffold(
      appBar: AppBar(
        title: Text(namen.isEmpty ? 'Sprechen' : namen.last,
            textDirection: TextDirection.ltr),
      ),
      body: katalog.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) =>
            Center(child: Text('${AppL10n.t(context, 'error')}: $e')),
        data: (k) {
          final zeilen = suche.isEmpty
              ? sprechOrdnerZeilen(context, k, widget.pfad)
              : [
                  for (final t in k.suchen(suche))
                    SprechTextZeile(t, mitNiveau: true),
                ];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.pfad.isEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: VoxSearchField(
                    controller: _such,
                    hint: AppL10n.t(context, 'sprechen_suchen'),
                    showClear: suche.isNotEmpty,
                  ),
                )
              else if (namen.length > 1)
                OrdnerPfad(namen.sublist(0, namen.length - 1)),
              Expanded(
                child: zeilen.isEmpty
                    ? Center(child: Text(AppL10n.t(context, 'empty_filter')))
                    : ListView(
                        padding: const EdgeInsets.all(AppSizes.md),
                        children: zeilen,
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
