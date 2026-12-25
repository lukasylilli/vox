// FILE: lib/features/grammatik/controllers/grammar_catalog_controller.dart
// DEPS: grammar_catalog.dart, shared_preferences
// PURPOSE: Katalog laden (Asset) + gewählte Ansicht der Ordner speichern.
import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/grammar_catalog.dart';
import '../models/grammatik_filter.dart';
import '../models/grammatik_ordner.dart';

// ── Katalog ───────────────────────────────────────────────────────────────────

final grammatikKatalogProvider = FutureProvider<GrammatikKatalog>((ref) async {
  final raw = await rootBundle.loadString('assets/data/grammatik_katalog.json');
  return GrammatikKatalog.fromJson(jsonDecode(raw) as Map<String, dynamic>);
});

// ── Ansicht: wie die Ordner liegen (Filterseite, Lukas 2026-12-25) ───────────

const _ansichtKey = 'grammatik_sort_mode';

class GrammatikAnsichtNotifier extends StateNotifier<GrammatikAnsicht> {
  GrammatikAnsichtNotifier() : super(GrammatikAnsicht.standard) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_ansichtKey);
    if (saved == null || !mounted) return;
    state = GrammatikAnsicht.values.firstWhere(
      (m) => m.name == saved,
      orElse: () => GrammatikAnsicht.standard,
    );
  }

  Future<void> set(GrammatikAnsicht ansicht) async {
    state = ansicht;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_ansichtKey, ansicht.name);
  }
}

final grammatikAnsichtProvider =
    StateNotifierProvider<GrammatikAnsichtNotifier, GrammatikAnsicht>(
        (_) => GrammatikAnsichtNotifier());

// ── Filter (Niveau · Thema · Lektion · Deck · Prüfung, Lukas 2026-12-25) ─────

class GrammatikFilterNotifier extends StateNotifier<GrammatikFilter> {
  GrammatikFilterNotifier() : super(GrammatikFilter.leer);

  void umschalten(GrammatikBereich b, String wert) =>
      state = state.umschalten(b, wert);

  void allesLoeschen() => state = GrammatikFilter.leer;
}

/// Gilt, solange der Bereich offen ist (autoDispose): neu geöffnet beginnt
/// er bei den Ordnern.
final grammatikFilterProvider = StateNotifierProvider.autoDispose<
    GrammatikFilterNotifier,
    GrammatikFilter>((_) => GrammatikFilterNotifier());
