// Regel Lukas 2026-12-20: «وقتی تمرین املا هست، حتما در سوال نوشته شود
// (فقط فعل، فعل و حرف اضافه و غیره)» — Beispiel: «Nomen zu arbeiten an?»
// ⇒ Arbeit · die Arbeit · Arbeit an · die Arbeit an? Jede GETIPPTE Frage
// sagt, was genau zu schreiben ist (UebungFrage.antwortForm), und das
// stimmt mit der Antwort überein: Artikel, Präposition, sich, Hilfsverb.
// Geprüft an allen Karten des Wortindex und allen Übungsarten, genau in der
// Form, die die App zeigt (uebungKarte). Gilt auch für alle künftigen Übungen.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vox/features/leitner/data/uebung_fragen.dart';
import 'package:vox/features/vokabular/data/vokab_index.dart';

const _artikel = {'der', 'die', 'das', 'den', 'dem', 'des'};
const _praep = {
  'an', 'auf', 'aus', 'bei', 'für', 'gegen', 'in', 'mit', 'nach', 'über',
  'um', 'unter', 'von', 'vor', 'zu', 'gegenüber', 'zwischen', 'durch',
  'ohne', 'hinter', 'neben', 'als',
};
const _hilfsverb = {'hat', 'ist', 'haben', 'sind', 'habe', 'bin'};

void main() {
  final liste = File(vokabIndexStueckeDatei);
  final karten = liste.existsSync()
      ? vokabIndexLesen({
          vokabIndexStueckeDatei: liste.readAsStringSync(),
          for (final p in vokabIndexStueckeLesen(liste.readAsStringSync()))
            p: File(p).readAsStringSync(),
        })
      : <Map<String, dynamic>>[];
  final byId = {for (final k in karten) k['id'] as String: k};

  test('Hilfen: Form aus Bausteinen, Zahl der Wörter', () {
    expect(uebungForm(['artikel', 'nomen', 'praep'])['fa'],
        'بنویس: آرتیکل + اسم + حرف اضافه');
    expect(uebungForm(['verb'])['fa'], 'فقط فعل');
    expect(formWoerter(2)['en'], 'Only the gap — 2 words');
    const luecke = UebungFrage(
        wortId: 'x', uebung: 'u', frage: 'Er ___ das.', antwort: 'macht');
    expect(luecke.antwortForm!['fa'], 'فقط جای خالی — یک کلمه');
    const ohne = UebungFrage(
        wortId: 'x', uebung: 'u', frage: 'arbeiten an ⇒ Nomen ?',
        antwort: 'die Arbeit an');
    expect(ohne.antwortForm, isNull);
  });

  test('jede getippte Frage sagt, was genau zu schreiben ist', () {
    expect(karten, isNotEmpty, reason: 'Wortindex fehlt: dart run tool/vokab_index.dart');
    final fehlt = <String, String>{}; // Übung ⇒ Beispiel
    final falsch = <String, String>{};
    for (final k in karten) {
      for (final u in uebungenNeu) {
        if (!uebungPasst(u, k, byId)) continue;
        final f = uebungKarte(u, k, byId);
        if (f == null || !f.schreiben) continue;
        final form = f.antwortForm;
        final wo = '${k['id']} · ${f.frage.replaceAll('\n', ' ')} ⇒ ${f.antwort}';
        if (form == null || (form['fa'] ?? '').isEmpty || (form['en'] ?? '').isEmpty) {
          fehlt.putIfAbsent(u, () => wo);
          continue;
        }
        // Felder: die Beschriftung jedes Feldes nennt Artikel/Präposition.
        for (final (i, a) in f.teilAntworten.indexed) {
          final w = a.trim().split(RegExp(r'\s+'));
          final l = f.felder[i];
          if (w.length > 1 && _artikel.contains(w.first.toLowerCase()) &&
              !l.contains('Artikel')) {
            falsch.putIfAbsent('$u Feld Artikel', () => '$wo — $l');
          }
          // Verbzusatz trennbarer Verben (an, auf, mit …) ist keine
          // Präposition — die Beschriftung nennt ihn (Deck ⑥, «kam an»).
          if (w.length > 1 && _praep.contains(w.last) &&
              !l.contains('Präposition') && !l.contains('Verbzusatz')) {
            falsch.putIfAbsent('$u Feld Präposition', () => '$wo — $l');
          }
        }
        if (f.form == null) continue; // automatisch: Zahl der Wörter
        // Ausdrückliche Form muss zur Antwort passen.
        final fa = form['fa']!;
        final antworten =
            f.teilAntworten.isNotEmpty ? f.teilAntworten : [f.antwort];
        for (final a in antworten) {
          final w = a.trim().split(RegExp(r'\s+'));
          final mitArtikel = _artikel.contains(w.first.toLowerCase());
          final mitPraep = w.length > 1 && _praep.contains(w.last);
          final mitSich = w.first == 'sich';
          final mitHilf = w.length > 1 && _hilfsverb.contains(w.first);
          if (f.teilAntworten.isNotEmpty) continue; // Felder: Beschriftung
          // Konnektoren («außer zu», «dem»): Artikel/Präposition gehören
          // zum Konnektor selbst — die Form nennt die Zahl der Wörter.
          if (fa.contains('کلمه‌ی ربط')) continue;
          if (mitArtikel != fa.contains('آرتیکل')) falsch.putIfAbsent('$u Artikel', () => '$wo — $fa');
          if (!fa.contains('تکه‌ی جداشده') && mitPraep != fa.contains('حرف اضافه')) falsch.putIfAbsent('$u Präposition', () => '$wo — $fa');
          if (mitSich != fa.contains('sich')) falsch.putIfAbsent('$u sich', () => '$wo — $fa');
          if (mitHilf != fa.contains('فعل کمکی')) falsch.putIfAbsent('$u Hilfsverb', () => '$wo — $fa');
        }
      }
    }
    expect(fehlt, isEmpty, reason: 'ohne Angabe, was zu schreiben ist');
    expect(falsch, isEmpty, reason: 'Angabe passt nicht zur Antwort');
  });
}
