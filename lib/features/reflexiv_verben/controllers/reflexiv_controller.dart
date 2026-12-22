// FILE: lib/features/reflexiv_verben/controllers/reflexiv_controller.dart
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/reflexiv_verb.dart';

final reflexivVerbenProvider = FutureProvider<List<ReflexivVerb>>((ref) async {
  final raw  = await rootBundle.loadString('assets/data/reflexiv_data.json');
  final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
  return list.map(ReflexivVerb.fromJson).toList();
});

final reflexivGrammarProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final raw = await rootBundle.loadString('assets/data/reflexiv_grammar.json');
  return (jsonDecode(raw) as Map<String, dynamic>);
});
