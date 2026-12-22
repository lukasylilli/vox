// FILE: lib/features/konnektoren/controllers/konnektoren_controller.dart
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/konnektor.dart';
import '../models/konnektor_rich.dart';

// ─── data providers ──────────────────────────────────────────────────────────

final konnektorenProvider = FutureProvider<List<Konnektor>>((ref) async {
  final raw  = await rootBundle.loadString('assets/data/konnektoren_data.json');
  final list = jsonDecode(raw) as List;
  return list
      .cast<Map<String, dynamic>>()
      .map(Konnektor.fromJson)
      .toList();
});

final konnektorenRichProvider =
    FutureProvider<Map<int, KonnektorRich>>((ref) async {
  final raw  = await rootBundle.loadString('assets/data/konnektoren_rich.json');
  final list = jsonDecode(raw) as List;
  final map  = <int, KonnektorRich>{};
  for (final item in list.cast<Map<String, dynamic>>()) {
    final r = KonnektorRich.fromJson(item);
    map[r.id] = r;
  }
  return map;
});

final konnektorenGrammarProvider =
    FutureProvider<Map<String, dynamic>>((ref) async {
  final raw = await rootBundle.loadString('assets/data/konnektoren_grammar.json');
  return jsonDecode(raw) as Map<String, dynamic>;
});
