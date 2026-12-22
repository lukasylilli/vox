// FILE: lib/features/nvv/controllers/nvv_controller.dart
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/nvv_phrase.dart';

final nvvPhrasesProvider = FutureProvider<List<NvvPhrase>>((ref) async {
  final raw  = await rootBundle.loadString('assets/data/nvv_data.json');
  final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
  return list.map(NvvPhrase.fromJson).toList();
});
