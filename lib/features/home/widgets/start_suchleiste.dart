// FILE: lib/features/home/widgets/start_suchleiste.dart
// PHASE: Suchleiste der Startseite (Lukas 2027-01-01: «بیارش کاملا پایین
//        صفحه و تبدیل کن به سرچ بار همراه دکمه فیلتر کنارش»)
// PURPOSE: Feste Leiste ganz unten auf der Startseite: Suchfeld («چی
//          میخوای؟») und daneben der Filterknopf. Das Feld öffnet die
//          globale Suche, wo sofort getippt wird; der Filter gilt dort.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/widgets/such_filter_zeile.dart';
import '../../../core/widgets/vox_search_field.dart';
import '../controllers/search_controller.dart';

class StartSuchleiste extends ConsumerStatefulWidget {
  const StartSuchleiste({super.key});

  @override
  ConsumerState<StartSuchleiste> createState() => _StartSuchleisteState();
}

class _StartSuchleisteState extends ConsumerState<StartSuchleiste> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: cs.surface,
        border: Border(top: BorderSide(color: cs.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.gridPadding, vertical: AppSizes.sm),
          child: Row(
            children: [
              Expanded(
                child: VoxSearchField(
                  key: const ValueKey('start_such_feld'),
                  controller: _ctrl,
                  hint: AppL10n.t(context, 'start_such_hinweis'),
                  onTap: () => context.push(AppRoutes.search),
                ),
              ),
              const SizedBox(width: AppSizes.sm),
              FilterKnopf(
                key: const ValueKey('start_filter_knopf'),
                aktiv: ref.watch(suchFilterProvider).anzahlAktiv,
                onPressed: () => context.push(AppRoutes.suchFilter()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
