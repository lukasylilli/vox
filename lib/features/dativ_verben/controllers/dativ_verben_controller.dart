// FILE: lib/features/dativ_verben/controllers/dativ_verben_controller.dart
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/dativ_verb.dart';

final dativVerbenProvider = FutureProvider<List<DativVerb>>((ref) async {
  final raw  = await rootBundle.loadString('assets/data/dativ_akkusativ_data.json');
  final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
  return list.map(DativVerb.fromJson).toList();
});

// Grammar JSON model
final dativGrammarProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final raw = await rootBundle.loadString('assets/data/dativ_akkusativ_grammar.json');
  return (jsonDecode(raw) as Map<String, dynamic>);
});
