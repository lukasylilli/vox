// Bericht für Lukas: wie viele Übungen je Übungsart ein Deck (Thema) hat —
// genau die Zahlen, die Prüfungen::Übungen mit dem Themenfilter zeigt.
// Regel Lukas 2026-12-18: nach jeder Arbeit an Übungen am Ende so berichten
// («دک کانکتورها — انواع تمرین: جای خالی ۱۰ تمرین …»).
//
// Aufruf (Wortindex vorher bauen: dart tool/vokab_index.dart):
//   flutter test tool/uebungen_bericht.dart --dart-define=THEMA=konnektoren
// Ohne THEMA: alle Themen.
// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vox/core/l10n/app_l10n.dart';
import 'package:vox/features/leitner/data/standard_decks.dart';
import 'package:vox/features/leitner/data/uebung_fragen.dart';
import 'package:vox/features/leitner/data/uebung_tabelle.dart';
import 'package:vox/features/leitner/data/wort_reihenfolge.dart';
import 'package:vox/features/pruefungen/data/uebungen_katalog.dart';
import 'package:vox/features/vokabular/data/vokab_index.dart';

const _thema = String.fromEnvironment('THEMA');

String _fa(int n) => '$n'.split('').map((c) => '۰۱۲۳۴۵۶۷۸۹'[int.parse(c)]).join();

void main() => test('Übungsbericht', () {
      final liste = File(vokabIndexStueckeDatei);
      final karten = vokabIndexLesen({
        vokabIndexStueckeDatei: liste.readAsStringSync(),
        for (final p in vokabIndexStueckeLesen(liste.readAsStringSync()))
          p: File(p).readAsStringSync(),
      });
      final byId = {for (final k in karten) k['id'] as String: k};
      final std = standardDecksBerechnen(
        karten: karten,
        altWoerter: const [],
        buecher: const [],
        reihenfolge:
            wortReihenfolgeLesen(File(wortReihenfolgeAsset).readAsStringSync()),
        mitUebung: {
          for (final k in karten)
            if (uebungArtenVon(k, byId) case final a when a.isNotEmpty)
              k['id'] as String: a,
        },
        // wie leitner_controller.dart: Übungen mit Mindestniveau
        uebungZusatzNiveaus: {
          for (final k in karten)
            if (uebungZusatzNiveausVon(k, byId) case final n when n.isNotEmpty)
              k['id'] as String: n,
        },
      );
      final json = jsonDecode(File('assets/buecher/buecher.json')
          .readAsStringSync()) as Map<String, dynamic>;
      final buecher = <StandardBuch>[
        for (final b in json['buecher'] as List)
          (
            id: b['id'] as String,
            name: b['name'] as String,
            woerter: [for (final w in (b['karten'] as List? ?? const [])) '$w'],
          ),
      ];
      final kat =
          uebungenKatalogBerechnen(std: std, byId: byId, buecher: buecher);
      AppL10n.activeLang = 'fa';
      final themen = _thema.isEmpty
          ? {for (final s in kat.decksJeWort.values) ...s}
          : {_thema};
      for (final t in themen.toList()..sort()) {
        final jeArt = <String, int>{};
        final woerter = <String>{};
        for (final e in kat.eintraege) {
          if (!(kat.decksJeWort[e.wortId]?.contains(t) ?? false)) continue;
          jeArt[e.uebung] = (jeArt[e.uebung] ?? 0) + 1;
          woerter.add(e.wortId);
        }
        if (jeArt.isEmpty) continue;
        final summe = jeArt.values.fold(0, (a, b) => a + b);
        final zeilen = jeArt.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));
        print('دک $t — ${_fa(woerter.length)} کلمه، ${_fa(summe)} تمرین');
        print('انواع تمرین:');
        for (final z in zeilen) {
          print('- ${AppL10n.ts('uebung_${z.key}')}: ${_fa(z.value)} تمرین');
        }
        print('');
      }
    });
