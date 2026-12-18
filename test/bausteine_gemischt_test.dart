// Prüfung Deck ⑧ (Stufe 3, 2026-12-18): Bausteine einer Übung stehen nie
// schon in der richtigen Reihenfolge — sonst stünde die Antwort in der Frage
// (Regel 🚫 Lukas 2026-12-07). Vorher zeigten 39 von 91 Karten bei
// konn_bausteine die zwei Bausteine schon richtig.
// Wächter an den echten Daten (der Wortindex wird vor den Tests gebaut) —
// für jede Übung mit Bausteinen, in der festen Form der App (uebungKarte).
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:vox/features/leitner/data/uebung_fragen.dart';
import 'package:vox/features/vokabular/data/vokab_index.dart';

void main() {
  test('bausteineGemischt: nie die richtige Reihenfolge, fest je Zufall', () {
    for (var s = 0; s < 50; s++) {
      for (final teile in [
        ['ist', 'sie krank'],
        ['du Zeit', 'hast'],
        ['a', 'b', 'c'],
      ]) {
        final g = bausteineGemischt(teile, Random(s));
        expect(g.join(' '), isNot(teile.join(' ')));
        expect([...g]..sort(), [...teile]..sort());
        expect(bausteineGemischt(teile, Random(s)), g);
      }
    }
  });

  test('echte Daten: keine Übung zeigt die Bausteine schon richtig', () {
    final liste = File(vokabIndexStueckeDatei);
    if (!liste.existsSync()) {
      markTestSkipped('Wortindex fehlt (vor den Tests: dart tool/vokab_index.dart)');
      return;
    }
    final karten = vokabIndexLesen({
      vokabIndexStueckeDatei: liste.readAsStringSync(),
      for (final p in vokabIndexStueckeLesen(liste.readAsStringSync()))
        p: File(p).readAsStringSync(),
    });
    final byId = {for (final k in karten) k['id'] as String: k};
    var geprueft = 0;
    final fehler = <String>[];
    for (final k in karten) {
      for (final u in uebungenNeu) {
        if (!uebungPasst(u, k, byId)) continue;
        final q = uebungKarte(u, k, byId);
        if (q == null || q.bausteine.length < 2) continue;
        geprueft++;
        if (q.bausteine.join(' ') == q.antwort) {
          fehler.add('$u ${k['id']}: ${q.bausteine}');
        }
      }
    }
    expect(geprueft, greaterThan(100));
    expect(fehler, isEmpty, reason: fehler.take(10).join('\n'));
  });
}
