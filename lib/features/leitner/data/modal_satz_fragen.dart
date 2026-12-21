// FILE: lib/features/leitner/data/modal_satz_fragen.dart
// PHASE: Übungen je Deck — Deck ⑦ Modalverben, zweite Runde
//        (Lukas 2026-12-21, docs/zukunft/UEBUNGEN.md «۴ق»)
// PURPOSE: Lukas' Liste: معنی · معنی برعکس · صرف در زمان‌ها و با ضمیرها ·
//          شکل فعل‌های دیگر در جمله با فعل مدال · گمراه کردن با zu ·
//          انواع کاربرد (alle Gebrauchsweisen aus der Deck-Grammatik:
//          Fähigkeit, Erlaubnis, Verbot, nicht müssen, Auftrag, Ratschlag,
//          Angebot, subjektive Bedeutung, Konjunktiv I, Ersatzformen …).
//          Jede Satzkarte des Decks ist eine Übung je Art. Daten:
//          assets/data/modalverben_uebungen.json ⇒ Index-Feld `md`
//          (vom Satz-Skript abgeleitet, Prinzip 7: hier nur Anzeige):
//          [[M:…]] Modalverb finit · [[MI:…]] Modalverb Infinitiv ·
//          [[MP:…]] Partizip · [[A:…]] Hilfsverb finit · [[V:…]] andere
//          Verbteile · [[E:…]] Ersatzverb · [[Z:zu]].
//          · md_bedeutung    Bedeutung des Satzes (vier Übersetzungen)
//          · md_umgekehrt    Übersetzung ⇒ der richtige deutsche Satz
//                            (Ablenker: anderes Modalverb, gleiche Form)
//          · md_satz         nur Übersetzung + Verben + Zeit ⇒ alle Verbteile
//                            tippen (wie Deck ④–⑥, PLAN-Checkliste Punkt 7)
//          · md_modal        Form des Modalverbs tippen (Person aus dem
//                            Satz, Zeit im Hinweis)
//          · md_zeit         derselbe Satz in einer anderen Zeit
//          · md_person       derselbe Satz mit anderem Subjekt
//          · md_vollverb     Form des zweiten Verbs (Infinitiv, Passiv,
//                            Infinitiv Perfekt) — Auswahl
//          · md_zu           «zu» oder ohne «zu»?
//          · md_gebrauch     welcher Gebrauch? (Fähigkeit, Verbot …)
//          · md_umschreibung Umschreibung ⇒ passendes Modalverb (subjektiv,
//                            Ersatzformen, indirekte Rede)
//          · md_fehler       richtig oder falsch?
//          · md_ordnen       Bausteine ordnen (Satzklammer, Verbfolge)
//          Nur Hochdeutsch (REGELN 5.8). Rein — test/modal_satz_fragen_test.dart.
import 'dart:math';

import 'uebung_fragen.dart' show UebungFrage, bausteineGemischt;

const uebungMdBedeutung = 'md_bedeutung';
const uebungMdUmgekehrt = 'md_umgekehrt';
const uebungMdSatz = 'md_satz';
const uebungMdModal = 'md_modal';
const uebungMdZeit = 'md_zeit';
const uebungMdPerson = 'md_person';
const uebungMdVollverb = 'md_vollverb';
const uebungMdZu = 'md_zu';
const uebungMdGebrauch = 'md_gebrauch';
const uebungMdUmschreibung = 'md_umschreibung';
const uebungMdFehler = 'md_fehler';
const uebungMdOrdnen = 'md_ordnen';

/// In der Reihenfolge von Lukas' Liste, danach die von Claude.
const uebungenMd = [
  uebungMdBedeutung,
  uebungMdUmgekehrt,
  uebungMdSatz,
  uebungMdModal,
  uebungMdZeit,
  uebungMdPerson,
  uebungMdVollverb,
  uebungMdZu,
  uebungMdGebrauch,
  uebungMdUmschreibung,
  uebungMdFehler,
  uebungMdOrdnen,
];

const mdRichtig = '✓';
const mdFalsch = '✗';
const _fehlerText = {
  mdRichtig: {'fa': 'درست', 'en': 'Correct'},
  mdFalsch: {'fa': 'غلط', 'en': 'Wrong'},
};
const mdMitZu = 'zu';
const mdOhneZu = '—';
const _zuText = {
  mdMitZu: {'fa': 'zu', 'en': 'zu'},
  mdOhneZu: {'fa': 'بدون zu', 'en': 'without zu'},
};

/// Gebrauchsweisen (Deck-Grammatik «نقشه‌ی کاربردها», B1–C2).
const mdGebrauchText = {
  'faehigkeit': {'fa': 'توانایی / بلد بودن', 'en': 'ability'},
  'moeglichkeit': {'fa': 'امکان', 'en': 'possibility'},
  'erlaubnis': {'fa': 'اجازه', 'en': 'permission'},
  'verbot': {'fa': 'ممنوعیت (nicht dürfen)', 'en': 'prohibition (nicht dürfen)'},
  'notwendigkeit': {'fa': 'ضرورت / اجبار', 'en': 'necessity / obligation'},
  'nicht_noetig': {'fa': 'لازم نیست (nicht müssen)', 'en': 'not necessary (nicht müssen)'},
  'nur_noetig': {'fa': 'فقط کافی است', 'en': 'only necessary'},
  'wunsch': {'fa': 'خواسته / قصد', 'en': 'wish / intention'},
  'hoeflicher_wunsch': {'fa': 'خواسته‌ی مؤدبانه', 'en': 'polite wish'},
  'vorliebe': {'fa': 'دوست داشتن', 'en': 'liking'},
  'angebot': {'fa': 'پیشنهاد / تعارف', 'en': 'offer / suggestion'},
  'auftrag': {'fa': 'خواسته یا دستور کس دیگر', 'en': "someone else's wish or order"},
  'ratschlag': {'fa': 'توصیه', 'en': 'advice'},
  'hoefliche_bitte': {'fa': 'درخواست مؤدبانه', 'en': 'polite request'},
  'vermutung_sicher': {'fa': 'حدس قوی (حتماً)', 'en': 'strong assumption (must)'},
  'vermutung_wahrscheinlich': {'fa': 'احتمال زیاد', 'en': 'high probability'},
  'vermutung_moeglich': {'fa': 'امکان / شاید (حدس)', 'en': 'possibility (guess)'},
  'einraeumung': {'fa': 'پذیرش (شاید این‌طور باشد، ولی …)', 'en': 'concession (may be, but …)'},
  'geruecht': {'fa': 'شایعه / گفته‌ی دیگران', 'en': 'rumour / report'},
  'behauptung': {'fa': 'ادعای خود شخص', 'en': "the person's own claim"},
  'erstaunen': {'fa': 'تعجب / ناباوری', 'en': 'astonishment'},
  'vorwurf': {'fa': 'کاری که باید می‌شد ولی نشد', 'en': 'should have (but did not)'},
  'indirekt_aufforderung': {'fa': 'دستور در نقل قول', 'en': 'order in reported speech'},
};

const _zeitName = {
  'praesens': 'Präsens',
  'praeteritum': 'Präteritum',
  'perfekt': 'Perfekt',
  'plusquam': 'Plusquamperfekt',
  'futur': 'Futur I',
  'konj2': 'Konjunktiv II',
  'konj2v': 'Konjunktiv II (Vergangenheit)',
  'konj1': 'Konjunktiv I',
};

const _teilName = {
  'M': 'Modalverb',
  'MI': 'Modalverb (Infinitiv)',
  'MP': 'Modalverb (Partizip II)',
  'A': 'Hilfsverb',
  'E': 'Verb',
  'V': 'Verb',
};

const _personText = {
  'ich': 'ich',
  'du': 'du',
  'er': 'er',
  'wir': 'wir',
  'ihr': 'ihr',
};

class MdTeil {
  const MdTeil(this.art, this.text);
  final String art;
  final String text;
}

final _re = RegExp(r'\[\[(M|MI|MP|A|V|E|Z):([^\]]+)\]\]');

List<MdTeil> mdTeile(String satz) {
  final out = <MdTeil>[];
  var pos = 0;
  for (final m in _re.allMatches(satz)) {
    if (m.start > pos) out.add(MdTeil('', satz.substring(pos, m.start)));
    out.add(MdTeil(m.group(1)!, m.group(2)!));
    pos = m.end;
  }
  if (pos < satz.length) out.add(MdTeil('', satz.substring(pos)));
  return out;
}

String mdText(String satz) => mdTeile(satz).map((t) => t.text).join();

Map<String, dynamic>? _md(Map<String, dynamic>? e) {
  final z = e?['md'];
  return z is Map ? z.cast<String, dynamic>() : null;
}

bool istMdKarte(Map<String, dynamic>? e) => _md(e) != null;

List<String> _liste(Object? l) => [for (final x in (l as List?) ?? const []) '$x'];

Map<String, dynamic>? _map(Object? m) =>
    m is Map ? m.cast<String, dynamic>() : null;

/// Satzkarten desselben Modalverbs (Ablenker für md_bedeutung):
/// zusammenfassung_<verb>_modal_<n>.
List<Map<String, dynamic>> _familie(
  Map<String, dynamic> e,
  Map<String, Map<String, dynamic>> byId,
) {
  final stamm = '${e['id']}'.replaceFirst(RegExp(r'_\d+$'), '');
  return [
    for (var n = 1; byId.containsKey('${stamm}_$n'); n++)
      if (_md(byId['${stamm}_$n']) case final g?) g,
  ];
}

List<Map<String, String>> _bedeutungAblenker(
  Map<String, dynamic> e,
  Map<String, Map<String, dynamic>> byId,
) {
  final z = _md(e)!;
  final gesehen = <String>{'${z['fa']}'};
  return [
    for (final g in _familie(e, byId))
      if (gesehen.add('${g['fa']}')) {'fa': '${g['fa']}', 'en': '${g['en']}'},
  ];
}

bool mdUebungPasst(
  String uebung,
  Map<String, dynamic> e,
  Map<String, Map<String, dynamic>> byId,
) {
  final z = _md(e);
  if (z == null || !uebungenMd.contains(uebung)) return false;
  return switch (uebung) {
    uebungMdBedeutung => _bedeutungAblenker(e, byId).length >= 3,
    uebungMdUmgekehrt => _liste(z['tausch']).length >= 2,
    uebungMdSatz => _map(z['satz_hinweis']) != null,
    uebungMdModal => _map(z['modal']) != null,
    uebungMdZeit => (_map(z['zeiten']) ?? const {}).isNotEmpty,
    uebungMdPerson => _liste(z['personen']).isNotEmpty,
    uebungMdVollverb => _map(z['vollverb']) != null,
    uebungMdZu => _map(z['zu']) != null,
    uebungMdGebrauch => mdGebrauchText.containsKey(z['gebrauch']) &&
        _liste(z['gebrauch_ab']).length >= 3,
    uebungMdUmschreibung => _map(z['umschreibung']) != null,
    uebungMdFehler => _liste(z['falsch']).isNotEmpty,
    uebungMdOrdnen => _map(z['ordnen']) != null,
    _ => false,
  };
}

UebungFrage? mdUebungFrage(
  String uebung,
  Map<String, dynamic> e,
  Map<String, Map<String, dynamic>> byId, {
  required Random zufall,
}) {
  if (!mdUebungPasst(uebung, e, byId)) return null;
  final r = zufall;
  final z = _md(e)!;
  final id = e['id'] as String;
  final satz = mdText('${z['satz']}');
  final ueb = {'fa': '${z['fa']}', 'en': '${z['en']}'};

  UebungFrage auswahl(
    String frage,
    String richtig,
    List<String> andere, {
    Map<String, String>? hinweis,
  }) {
    final optionen = [richtig, ...andere.where((a) => a != richtig)]
      ..shuffle(r);
    return UebungFrage(
      wortId: id,
      uebung: uebung,
      frage: frage,
      hinweis: hinweis,
      antwort: richtig,
      optionen: optionen,
    );
  }

  UebungFrage textAuswahl(
    String frage,
    Map<String, String> richtig,
    List<Map<String, String>> andere, {
    Map<String, String>? hinweis,
  }) {
    final alle = [richtig, ...andere]..shuffle(r);
    final text = <String, Map<String, String>>{
      for (final (i, u) in alle.indexed) '#$i': u,
    };
    return UebungFrage(
      wortId: id,
      uebung: uebung,
      frage: frage,
      hinweis: hinweis,
      antwort: text.entries.firstWhere((x) => identical(x.value, richtig)).key,
      optionen: text.keys.toList(),
      optionenText: text,
    );
  }

  /// Satz mit Lücken für die Teile [arten] (Felder mit Namen).
  UebungFrage luecken(
    String markiert,
    Set<String> arten, {
    required Map<String, String> hinweis,
    String vorspann = '',
  }) {
    final namen = <String>[], antworten = <String>[];
    final b = StringBuffer(vorspann);
    for (final t in mdTeile(markiert)) {
      if (!arten.contains(t.art)) {
        b.write(t.text);
        continue;
      }
      antworten.add(t.text);
      namen.add('(${antworten.length}) ${_teilName[t.art]}');
      b.write('___ (${antworten.length})');
    }
    return UebungFrage(
      wortId: id,
      uebung: uebung,
      frage: b.toString(),
      hinweis: hinweis,
      antwort: antworten.join(' · '),
      felder: namen,
      teilAntworten: antworten,
    );
  }

  switch (uebung) {
    case uebungMdBedeutung:
      final abl = _bedeutungAblenker(e, byId)..shuffle(r);
      return textAuswahl(satz, ueb, abl.take(3).toList());
    case uebungMdUmgekehrt:
      final abl = _liste(z['tausch'])..shuffle(r);
      return auswahl(ueb['fa']!, satz, abl.take(3).toList(), hinweis: {
        'fa': 'کدام جمله این معنی را دارد؟',
        'en': '${ueb['en']} — which sentence means this?',
      });
    case uebungMdSatz:
      final h = _map(z['satz_hinweis'])!;
      final bau = h['bau'] is String ? ' · ${h['bau']}' : '';
      return luecken(
        '${z['satz']}',
        const {'M', 'MI', 'MP', 'A', 'E', 'V'},
        hinweis: {
          'fa': '${ueb['fa']} · زمان: ${h['zeit']}$bau · فعل‌ها: ${h['verben']}',
          'en': '${ueb['en']} · ${h['zeit']}$bau · verbs: ${h['verben']}',
        },
      );
    case uebungMdModal:
      final m = _map(z['modal'])!;
      final art = '${m['art']}';
      final zeit = art == 'MI'
          ? '${m['zeit']}'
          : art == 'MP'
          ? 'Perfekt (ohne zweites Verb)'
          : _zeitName[m['kind']] ?? '${m['kind']}';
      final b = StringBuffer();
      var antwort = '';
      for (final t in mdTeile('${z['satz']}')) {
        if (t.art == art && antwort.isEmpty) {
          antwort = t.text;
          b.write('___');
        } else {
          b.write(t.text);
        }
      }
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: b.toString(),
        form: const {
          'fa': 'فقط شکل فعل مُدال — یک کلمه',
          'en': 'Only the form of the modal verb — one word',
        },
        // Beim Infinitiv (haben … kommen ___) stünde die Antwort im
        // Hinweis ⇒ dort nur Übersetzung und Zeit.
        hinweis: art == 'MI'
            ? {'fa': '${ueb['fa']} · زمان: $zeit', 'en': '${ueb['en']} · $zeit'}
            : {
                'fa': '${ueb['fa']} · ${m['lemma']}، $zeit',
                'en': '${ueb['en']} · ${m['lemma']}, $zeit',
              },
        antwort: antwort,
      );
    case uebungMdZeit:
      final zeiten = _map(z['zeiten'])!;
      final ziele = zeiten.keys.toList()..sort();
      final ziel = ziele[r.nextInt(ziele.length)];
      final name = _zeitName[ziel] ?? ziel;
      return luecken(
        '${zeiten[ziel]}',
        const {'M', 'MI', 'A'},
        hinweis: {'fa': 'همین جمله در زمان: $name', 'en': 'The same sentence in: $name'},
        vorspann: '$satz\n⇒ ',
      );
    case uebungMdPerson:
      final p = [
        for (final x in (z['personen'] as List)) (x as Map).cast<String, dynamic>(),
      ];
      final w = p[r.nextInt(p.length)];
      final name = _personText[w['person']] ?? '${w['person']}';
      return luecken(
        '${w['satz']}',
        const {'M', 'A', 'E'},
        hinweis: {'fa': 'همین جمله با فاعل «$name»', 'en': 'The same sentence with «$name»'},
        vorspann: '$satz\n⇒ ',
      );
    case uebungMdVollverb:
      final v = _map(z['vollverb'])!;
      final opt = _liste(v['optionen']);
      return auswahl('${v['frage']}', opt.first, opt.skip(1).toList(),
          hinweis: ueb);
    case uebungMdZu:
      final v = _map(z['zu'])!;
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: '${v['frage']}',
        hinweis: ueb,
        antwort: v['zu'] == true ? mdMitZu : mdOhneZu,
        optionen: const [mdMitZu, mdOhneZu],
        optionenText: _zuText,
      );
    case uebungMdGebrauch:
      final g = '${z['gebrauch']}';
      final abl = _liste(z['gebrauch_ab'])..shuffle(r);
      return textAuswahl(
        satz,
        mdGebrauchText[g]!,
        [for (final a in abl.take(3)) mdGebrauchText[a]!],
        hinweis: const {
          'fa': 'فعل مُدال در این جمله چه کاربردی دارد؟',
          'en': 'What does the modal verb express here?',
        },
      );
    case uebungMdUmschreibung:
      final u = _map(z['umschreibung'])!;
      final opt = _liste(u['optionen']);
      final indirekt = z['zeit'] == 'konj1';
      return auswahl(
        '${u['zeige']}\n⇒ ${u['frage']}',
        opt.first,
        opt.skip(1).toList(),
        hinweis: indirekt
            ? const {
                'fa': 'نقل قول غیرمستقیم (Konjunktiv I)',
                'en': 'Reported speech (Konjunktiv I)',
              }
            : const {
                'fa': 'همین معنی با فعل مُدال',
                'en': 'The same meaning with a modal verb',
              },
      );
    case uebungMdFehler:
      final falsch = _liste(z['falsch']);
      final zeigeFalsch = r.nextBool();
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: zeigeFalsch ? falsch[r.nextInt(falsch.length)] : satz,
        hinweis: ueb,
        antwort: zeigeFalsch ? mdFalsch : mdRichtig,
        optionen: const [mdRichtig, mdFalsch],
        optionenText: _fehlerText,
      );
    case uebungMdOrdnen:
      final o = _map(z['ordnen'])!;
      final teile = _liste(o['teile']);
      final richtig = teile.join(' ');
      final vorn = o['vorn'] is String ? '${o['vorn']} ' : '';
      final hinten = o['hinten'] is String ? '${o['hinten']}' : '';
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: '${vorn}___$hinten${o['ende'] ?? ''}',
        hinweis: ueb,
        antwort: richtig,
        bausteine: bausteineGemischt(teile, r),
      );
  }
  return null;
}
