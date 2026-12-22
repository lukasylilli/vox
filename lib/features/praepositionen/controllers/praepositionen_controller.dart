// FILE: lib/features/praepositionen/controllers/praepositionen_controller.dart
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/praep_cluster.dart';

final praepClusterProvider = FutureProvider<List<PraepCluster>>((ref) async {
  final raw  = await rootBundle.loadString('assets/data/praepositionen_data.json');
  final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
  return list.map(PraepCluster.fromJson).toList();
});
