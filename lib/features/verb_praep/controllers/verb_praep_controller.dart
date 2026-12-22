// FILE: lib/features/verb_praep/controllers/verb_praep_controller.dart
// PURPOSE: Riverpod providers for Verben mit Präpositionen
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/verb_praep.dart';

// ─── Data providers ───────────────────────────────────────────────────────────

final verbPraepProvider = FutureProvider<List<VerbPraep>>((ref) async {
  final raw  = await rootBundle.loadString('assets/data/verb_praep_data.json');
  final list = jsonDecode(raw) as List;
  return list.map((e) => VerbPraep.fromJson(e as Map<String, dynamic>)).toList();
});

final verbPraepGrammarProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final raw = await rootBundle.loadString('assets/data/verb_praep_grammar.json');
  return jsonDecode(raw) as Map<String, dynamic>;
});
