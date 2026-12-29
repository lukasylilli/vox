// FILE: lib/features/sprechen/controllers/sprechen_controller.dart
// PURPOSE: Lädt Katalog und Texte des Bereichs Sprechen aus den Assets.
import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../grammatik/controllers/grammar_catalog_controller.dart';
import '../models/sprech_katalog.dart';
import '../models/sprech_text.dart';

final sprechKatalogProvider = FutureProvider<SprechKatalog>((ref) async {
  final grammatik = await ref.watch(grammatikKatalogProvider.future);
  final raw = await rootBundle.loadString('assets/data/sprechen_katalog.json');
  return SprechKatalog.fromJson(
      jsonDecode(raw) as Map<String, dynamic>, grammatik);
});

final sprechTextProvider =
    FutureProvider.family<SprechText, String>((ref, slug) async {
  final raw = await rootBundle.loadString('assets/data/sprechen/$slug.json');
  return SprechText.fromJson(jsonDecode(raw) as Map<String, dynamic>);
});
