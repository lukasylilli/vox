// FILE: lib/features/trennbar_verben/controllers/trennbar_controller.dart
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/trennbar_verb.dart';

final trennbarVerbenProvider = FutureProvider<List<TrennbarVerb>>((ref) async {
  final raw  = await rootBundle.loadString('assets/data/trennbar_data.json');
  final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
  return list.map(TrennbarVerb.fromJson).toList();
});

final trennbarGrammarProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final raw = await rootBundle.loadString('assets/data/trennbar_grammar.json');
  return (jsonDecode(raw) as Map<String, dynamic>);
});
