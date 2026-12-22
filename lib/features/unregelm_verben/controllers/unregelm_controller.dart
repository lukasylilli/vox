// FILE: lib/features/unregelm_verben/controllers/unregelm_controller.dart
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/unregelm_verb.dart';

// ── data providers ────────────────────────────────────────────────────────────

final unregelVerbenProvider = FutureProvider<List<UnregelmVerb>>((ref) async {
  final raw = await rootBundle.loadString(
      'assets/data/unregelm_verb_data.json');
  final list = json.decode(raw) as List<dynamic>;
  return list
      .map((e) => UnregelmVerb.fromJson(e as Map<String, dynamic>))
      .toList();
});

final unregelVerbenGrammarProvider =
    FutureProvider<Map<String, dynamic>>((ref) async {
  final raw = await rootBundle.loadString(
      'assets/data/unregelm_verb_grammar.json');
  return json.decode(raw) as Map<String, dynamic>;
});
