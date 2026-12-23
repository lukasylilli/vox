// FILE: lib/features/redemittel/controllers/redemittel_controller.dart
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/redemittel_item.dart';

// ─── Raw loaders ────────────────────────────────────────────────────────────

List<RedemittelItem> _parse(String raw) =>
    (jsonDecode(raw) as List)
        .cast<Map<String, dynamic>>()
        .map(RedemittelItem.fromJson)
        .toList();

final redemittelGoetheB2Provider = FutureProvider<List<RedemittelItem>>((ref) async {
  final raw = await rootBundle.loadString('assets/data/redemittel_goethe_b2.json');
  return _parse(raw);
});

final redemittelOesdB2Provider = FutureProvider<List<RedemittelItem>>((ref) async {
  final raw = await rootBundle.loadString('assets/data/redemittel_oesd_b2.json');
  return _parse(raw);
});

final redemittelOesdC1Provider = FutureProvider<List<RedemittelItem>>((ref) async {
  final raw = await rootBundle.loadString('assets/data/redemittel_oesd_c1.json');
  return _parse(raw);
});

final redemittel1010Provider = FutureProvider<List<RedemittelItem>>((ref) async {
  final raw = await rootBundle.loadString('assets/data/redemittel_1010.json');
  return _parse(raw);
});

// ─── Section grouping helper ─────────────────────────────────────────────────

/// Groups a flat list into ordered sections.
/// Returns list of (sectionTitleDe, sectionTitleFa, sectionTitleEn, phrases).
List<(String, String, String, List<RedemittelItem>)> groupBySectionTitle(
    List<RedemittelItem> items) {
  final seen   = <String>[];
  final groups = <String, List<RedemittelItem>>{};
  for (final p in items) {
    final key = p.sectionTitleDe;
    if (!groups.containsKey(key)) {
      seen.add(key);
      groups[key] = [];
    }
    groups[key]!.add(p);
  }
  return [
    for (final k in seen)
      (k, groups[k]!.first.sectionTitleFa,
       groups[k]!.first.sectionTitleEn, groups[k]!),
  ];
}
