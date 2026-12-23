// FILE: lib/features/leitner/data/redemittel_fragen.dart
// PHASE: Übungen je Deck — Redemittel ÖSD B2 (Lukas 2026-12-22,
//        docs/zukunft/UEBUNGEN.md «۴ش») und ÖSD C1 (2026-12-23, «۴ت»)
//        und 1010 Redemittel (2026-12-23, «۴ث»)
// PURPOSE: Übungen der Redemittel-Karten (Ausdruck) und ihrer Satzkarten.
//          Drei Ziele je Redemittel (Lukas): 1. verstehen · 2. auswendig
//          können · 3. eigene Sätze bauen. Entscheidend ist die Trennung:
//          · FESTER Teil («Meiner Meinung nach») — wird auswendig gelernt;
//            jedes Wort kann Lücke sein; KEINE Übersetzung nötig.
//          · VARIABLER Teil («ist das Wetter gut») — Verbform, Artikel,
//            Wortstellung; IMMER mit Übersetzung.
//          Daten: vokabRedemittelDateien (vokab_index.dart) ⇒ Index-Feld
//          `rm`. Markierung: {…} fester Teil · ~finit:Infinitiv~ Verb ·
//          _Artikel_ · ^Präposition^.
//          Verstehen: rm_bedeutung · rm_umgekehrt · rm_funktion ·
//            rm_situation
//          Auswendig: rm_buchstaben · rm_luecke · rm_anfang · rm_mitte ·
//            rm_ende · rm_praep · rm_schreiben
//          Sätze: rm_struktur · rm_weiter · rm_verb · rm_artikel ·
//            rm_fehler · rm_bau · rm_umform · rm_ordnen
//          Rein (ohne Flutter) — test/redemittel_fragen_test.dart.
import 'dart:math';

import 'uebung_fragen.dart' show UebungFrage, bausteineGemischt;

const uebungRmBedeutung = 'rm_bedeutung';
const uebungRmUmgekehrt = 'rm_umgekehrt';
const uebungRmFunktion = 'rm_funktion';
const uebungRmSituation = 'rm_situation';
const uebungRmBuchstaben = 'rm_buchstaben';
const uebungRmLuecke = 'rm_luecke';
const uebungRmAnfang = 'rm_anfang';
const uebungRmMitte = 'rm_mitte';
const uebungRmEnde = 'rm_ende';
const uebungRmPraep = 'rm_praep';
const uebungRmSchreiben = 'rm_schreiben';
const uebungRmStruktur = 'rm_struktur';
const uebungRmWeiter = 'rm_weiter';
const uebungRmVerb = 'rm_verb';
const uebungRmArtikel = 'rm_artikel';
const uebungRmFehler = 'rm_fehler';
const uebungRmBau = 'rm_bau';
const uebungRmUmform = 'rm_umform';
const uebungRmOrdnen = 'rm_ordnen';

/// Reihenfolge = die drei Ziele: verstehen, auswendig können, Sätze bauen.
const uebungenRm = [
  uebungRmBedeutung,
  uebungRmUmgekehrt,
  uebungRmFunktion,
  uebungRmSituation,
  uebungRmBuchstaben,
  uebungRmLuecke,
  uebungRmAnfang,
  uebungRmMitte,
  uebungRmEnde,
  uebungRmPraep,
  uebungRmSchreiben,
  uebungRmStruktur,
  uebungRmWeiter,
  uebungRmVerb,
  uebungRmArtikel,
  uebungRmFehler,
  uebungRmBau,
  uebungRmUmform,
  uebungRmOrdnen,
];

/// Diese Übungen werden getippt (nie Auswahl).
const uebungenRmSchreiben = {
  uebungRmBuchstaben,
  uebungRmLuecke,
  uebungRmAnfang,
  uebungRmMitte,
  uebungRmEnde,
  uebungRmPraep,
  uebungRmSchreiben,
  uebungRmVerb,
  uebungRmBau,
  uebungRmUmform,
};

const rmRichtig = '✓';
const rmFalsch = '✗';
const _fehlerText = {
  rmRichtig: {'fa': 'درست', 'en': 'Correct'},
  rmFalsch: {'fa': 'غلط', 'en': 'Wrong'},
};

/// Was nach dem festen Teil kommt (Schlüssel = `typ` der Daten).
const rmStrukturText = <String, Map<String, String>>{
  'dass': {
    'fa': 'dass + جمله‌ی فرعی (فعل در آخر)',
    'en': 'dass + subordinate clause (verb at the end)',
  },
  'weil': {
    'fa': 'weil + جمله‌ی فرعی (فعل در آخر)',
    'en': 'weil + subordinate clause (verb at the end)',
  },
  'wenn': {
    'fa': 'wenn + جمله‌ی فرعی (فعل در آخر)',
    'en': 'wenn + subordinate clause (verb at the end)',
  },
  'alsob': {
    'fa': 'als ob + جمله‌ی فرعی با Konjunktiv II',
    'en': 'als ob + subordinate clause with Konjunktiv II',
  },
  'inv': {
    'fa': 'اول فعل صرف‌شده، بعد فاعل',
    'en': 'first the conjugated verb, then the subject',
  },
  'sv': {
    'fa': 'اول فاعل، بعد فعل صرف‌شده',
    'en': 'first the subject, then the conjugated verb',
  },
  'zu': {
    'fa': 'zu + مصدر در آخر جمله',
    'en': 'zu + infinitive at the end',
  },
  'akk': {'fa': 'اسم در حالت Akkusativ', 'en': 'a noun in the accusative'},
  'nom': {'fa': 'اسم در حالت Nominativ', 'en': 'a noun in the nominative'},
  'dat': {'fa': 'اسم در حالت Dativ', 'en': 'a noun in the dative'},
  'adj': {
    'fa': 'صفت بدون پسوند (مثل ruhig)',
    'en': 'an adjective without ending (like ruhig)',
  },
  'frage': {
    'fa': 'سؤال غیرمستقیم (wie، warum، ob …)، فعل در آخر',
    'en': 'an indirect question (wie, warum, ob …), verb at the end',
  },
  'verbende': {
    'fa': 'بقیه‌ی همان جمله، فعل صرف‌شده در آخر',
    'en': 'the rest of the clause, conjugated verb at the end',
  },
  'datinv': {
    'fa': 'اسم در حالت Dativ، بعد فوراً فعل صرف‌شده',
    'en': 'a noun in the dative, then directly the conjugated verb',
  },
  'verb2': {
    'fa': 'فعل صرف‌شده (جمع)',
    'en': 'the conjugated verb (plural)',
  },
  'titel': {
    'fa': 'فقط اسم موضوع یا عنوان',
    'en': 'only the name of the topic or the title',
  },
  // Deck 1010 (2026-12-23)
  'da': {
    'fa': 'da + جمله‌ی فرعی (فعل در آخر)',
    'en': 'da + subordinate clause (verb at the end)',
  },
  'ob': {
    'fa': 'ob + جمله‌ی فرعی (فعل در آخر)',
    'en': 'ob + subordinate clause (verb at the end)',
  },
  'als': {
    'fa': 'als + جمله‌ی فرعی (فعل در آخر)',
    'en': 'als + subordinate clause (verb at the end)',
  },
  'damit': {
    'fa': 'damit + جمله‌ی فرعی (فعل در آخر)',
    'en': 'damit + subordinate clause (verb at the end)',
  },
  'indem': {
    'fa': 'indem + جمله‌ی فرعی (فعل در آخر)',
    'en': 'indem + subordinate clause (verb at the end)',
  },
  'haupt': {
    'fa': 'یک جمله‌ی اصلی، فعل صرف‌شده در جای دوم',
    'en': 'a main clause, conjugated verb in second position',
  },
  'inf': {
    'fa': 'مصدر بدون zu در آخر جمله',
    'en': 'the infinitive without zu at the end',
  },
  'gen': {'fa': 'اسم در حالت Genitiv', 'en': 'a noun in the genitive'},
};

/// Falsche Strukturen je Typ — nur solche, die sicher falsch sind (nach
/// «Ich bitte Sie, …» wäre auch dass möglich ⇒ dort nie angeboten).
const _strukturFalsch = <String, List<String>>{
  'dass': ['inv', 'alsob', 'akk'],
  'weil': ['inv', 'alsob', 'akk'],
  'wenn': ['inv', 'alsob', 'akk'],
  'alsob': ['inv', 'zu', 'akk'],
  'inv': ['sv', 'dass', 'zu'],
  'zu': ['inv', 'alsob', 'akk'],
  'akk': ['nom', 'dat', 'inv'],
  'nom': ['akk', 'dat', 'inv'],
  'dat': ['nom', 'akk', 'inv'],
  'adj': ['akk', 'dat', 'zu'],
  'frage': ['inv', 'dass', 'zu'],
  'verbende': ['inv', 'zu', 'akk'],
  'datinv': ['nom', 'akk', 'inv'],
  'verb2': ['dass', 'zu', 'dat'],
  'titel': ['inv', 'dass', 'zu'],
  'da': ['inv', 'alsob', 'akk'],
  'ob': ['inv', 'alsob', 'akk'],
  'als': ['inv', 'alsob', 'akk'],
  'damit': ['inv', 'alsob', 'akk'],
  'indem': ['inv', 'alsob', 'akk'],
  'haupt': ['inv', 'dass', 'zu'],
  'inf': ['zu', 'dass', 'inv'],
  'gen': ['akk', 'dat', 'inv'],
};

/// Falsche Strukturen der Karte: eigene (`strukt_falsch` — nach «Jedoch»
/// z. B. ist auch Subjekt + Verb richtig) oder die des Typs.
List<String> _falscheStrukturen(Map<String, dynamic> z) {
  final eigene = _liste(z['strukt_falsch']);
  return eigene.isNotEmpty ? eigene : _strukturFalsch['${z['typ']}']!;
}

/// Satzzeichen am Ende eines Übungssatzes («Wäre es möglich, dass …?»).
String _punkt(Map<String, dynamic> z) => '${z['satzende'] ?? '.'}';

/// Ein Stück eines markierten Satzes.
class RmTeil {
  const RmTeil(this.text, {this.fest = false, this.art = '', this.inf = ''});
  final String text;

  /// Gehört zum festen (auswendig gelernten) Teil?
  final bool fest;

  /// '' Text · V finites Verb · A Artikel · P Präposition.
  final String art;
  final String inf;

  bool get wort => _wortRe.hasMatch(text);
}

final _wortRe = RegExp(r'^[\p{L}]+$', unicode: true);
final _stueck = RegExp(
  r'([{}])|~([^:~]+):([^~]+)~|_([^_]+)_|\^([^^]+)\^|([\p{L}]+)|([^{}~_^\p{L}]+)',
  unicode: true,
);

List<RmTeil> rmTeile(String satz) {
  final out = <RmTeil>[];
  var fest = false;
  for (final m in _stueck.allMatches(satz)) {
    if (m.group(1) case final k?) {
      fest = k == '{';
    } else if (m.group(2) case final v?) {
      out.add(RmTeil(v, fest: fest, art: 'V', inf: m.group(3)!));
    } else if (m.group(4) case final a?) {
      out.add(RmTeil(a, fest: fest, art: 'A'));
    } else if (m.group(5) case final p?) {
      out.add(RmTeil(p, fest: fest, art: 'P'));
    } else {
      out.add(RmTeil(m.group(0)!, fest: fest));
    }
  }
  return out;
}

String rmText(String satz) => rmTeile(satz).map((t) => t.text).join();

Map<String, dynamic>? _rm(Map<String, dynamic>? e) {
  final z = e?['rm'];
  return z is Map ? z.cast<String, dynamic>() : null;
}

List<Map<String, dynamic>> _saetze(Map<String, dynamic> z) => [
  for (final s in z['saetze'] as List) (s as Map).cast<String, dynamic>(),
];

List<String> _liste(Object? l) => [
  if (l is List)
    for (final x in l) '$x',
];

Map<String, dynamic>? _map(Object? m) =>
    m is Map ? m.cast<String, dynamic>() : null;

Map<String, String> _fe(Map<dynamic, dynamic> m) => {
  'fa': '${m['fa']}',
  'en': '${m['en']}',
};

bool _istKern(Map<String, dynamic> z) => z['nr'] == 0;

/// Der feste Text der Karte: Redemittel-Karte ⇒ das Redemittel allein,
/// Satzkarte ⇒ ihr Satz (die Lücken liegen nur im festen Teil).
List<RmTeil> _festText(Map<String, dynamic> z) => rmTeile(
  _istKern(z) ? '{${_anzeige(z)}}' : '${_saetze(z).first['satz']}',
);

/// Redemittel, wie es gezeigt wird: «Ich bin der Meinung, dass …».
String _anzeige(Map<String, dynamic> z) {
  final k = '${z['kern']}';
  final offen = z['typ'] != 'ganz' && !k.contains('…');
  return offen ? '$k …' : '$k${z['ende'] ?? ''}';
}

/// Plätze der Wörter des festen Teils.
List<int> _festWoerter(List<RmTeil> t) => [
  for (final (i, x) in t.indexed)
    if (x.fest && x.wort) i,
];

/// Welche Wörter diese Übung verdeckt. Anfang + Mitte + Ende decken
/// zusammen JEDES Wort des festen Teils ab (Lukas: «تمام کلمه ها پتانسیل
/// جاخالی بودن رو دارن»).
Set<int> _verdeckt(String uebung, Map<String, dynamic> z, List<RmTeil> t) {
  final w = _festWoerter(t);
  final n = w.length;
  if (n < 2) return const {};
  if (uebung == uebungRmLuecke) {
    // Je Karte ein anderes Wort, das längste zuerst.
    final nachLaenge = [...w]
      ..sort((a, b) {
        final d = t[b].text.length.compareTo(t[a].text.length);
        return d != 0 ? d : a.compareTo(b);
      });
    // Kommt das Wort noch einmal vor, stünde die Antwort in der Frage.
    final frei = [
      for (final i in nachLaenge)
        if (t
                .where((x) => x.text.toLowerCase() == t[i].text.toLowerCase())
                .length ==
            1)
          i,
    ];
    if (frei.isEmpty) return const {};
    return {frei[(z['nr'] as int) % frei.length]};
  }
  final drei = n > 8;
  final teil = drei ? (n / 3).ceil() : (n / 2).ceil();
  // «Die Zahl der … höher als die Zahl der»: stünde das Ende noch einmal in
  // der Frage, beginnt es früher.
  var ende = drei ? 2 * teil : teil;
  String klein(Iterable<int> l) => [for (final i in l) t[i].text.toLowerCase()].join(' ');
  while (drei &&
      ende > teil + 1 &&
      ' ${klein(w.take(ende))} '.contains(' ${klein(w.skip(ende))} ')) {
    ende--;
  }
  return switch (uebung) {
    uebungRmAnfang => w.take(teil).toSet(),
    uebungRmMitte when drei => w.sublist(teil, ende).toSet(),
    uebungRmEnde => w.sublist(ende).toSet(),
    _ => const {},
  };
}

/// Satz der Übung: die Redemittel-Karte hat zwei Sätze, die Satzkarte
/// einen — die Übungen verteilen sich auf beide.
Map<String, dynamic> _satzFuer(String uebung, Map<String, dynamic> z) {
  final s = _saetze(z);
  return switch (uebung) {
    uebungRmVerb || uebungRmPraep => s.last,
    _ => s.first,
  };
}

int? _artikelPlatz(Map<String, dynamic> z, List<RmTeil> t) {
  final fest = [
    for (final (i, x) in t.indexed)
      if (x.art == 'A' && x.fest) i,
  ];
  final frei = [
    for (final (i, x) in t.indexed)
      if (x.art == 'A' && !x.fest) i,
  ];
  final zuerst = _istKern(z) ? frei : fest;
  final dann = _istKern(z) ? fest : frei;
  return zuerst.isNotEmpty ? zuerst.first : (dann.isEmpty ? null : dann.first);
}

const _bestimmt = ['der', 'die', 'das', 'den', 'dem'];
const _unbestimmt = ['ein', 'eine', 'einen', 'einem'];

List<Map<String, dynamic>> _ablenker(
  Map<String, dynamic> z,
  Map<String, Map<String, dynamic>> byId,
) => [for (final id in _liste(z['abl'])) ?_rm(byId[id])];

/// Wörter des Redemittels ohne «…».
List<String> _woerter(String s) => [
  for (final w in s.split(RegExp(r'\s+')))
    if (w.isNotEmpty && w != '…') w,
];

/// Längstes Wort des festen Teils zum Ergänzen der Buchstaben (Satzkarte:
/// das zweitlängste, damit nicht zweimal dasselbe Wort kommt).
String? _buchstabenWort(Map<String, dynamic> z) {
  final text = _festText(z);
  final w = {
    for (final t in text)
      if (t.fest &&
          t.wort &&
          t.text.length >= 5 &&
          // Zweimal im Satz ⇒ die Antwort wäre zu sehen.
          text
                  .where((x) => x.text.toLowerCase() == t.text.toLowerCase())
                  .length ==
              1)
        t.text,
  }.toList()..sort((a, b) => b.length.compareTo(a.length));
  final n = z['nr'] as int;
  return w.length > n ? w[n] : null;
}

String _ohneVokale(String w) =>
    w[0] + w.substring(1).replaceAll(RegExp('[aeiouäöüy]'), '•');

bool rmUebungPasst(
  String uebung,
  Map<String, dynamic> e,
  Map<String, Map<String, dynamic>> byId,
) {
  if (!uebungenRm.contains(uebung)) return false;
  final z = _rm(e);
  if (z == null) return false;
  final kern = _istKern(z);
  final t = rmTeile('${_satzFuer(uebung, z)['satz']}');
  return switch (uebung) {
    uebungRmBedeutung => _ablenker(z, byId).length >= 3,
    uebungRmUmgekehrt || uebungRmSituation =>
      kern && _ablenker(z, byId).length >= 3,
    uebungRmFunktion => kern && (z['funktion'] as List).length == 4,
    uebungRmBuchstaben => _buchstabenWort(z) != null,
    uebungRmLuecke || uebungRmAnfang || uebungRmMitte || uebungRmEnde =>
      _verdeckt(uebung, z, _festText(z)).isNotEmpty,
    uebungRmPraep => t.any((x) => x.art == 'P'),
    uebungRmSchreiben => kern && _woerter('${z['kern']}').length <= 9,
    uebungRmStruktur =>
      kern && z['strukt'] is String && _strukturFalsch.containsKey(z['typ']),
    uebungRmWeiter => _map(z['weiter']) != null,
    uebungRmVerb => t.any((x) => x.art == 'V'),
    uebungRmArtikel => _artikelPlatz(z, t) != null,
    uebungRmFehler => kern ? z['falsch'] is String : _map(z['weiter']) != null,
    uebungRmBau => _map(z['bau']) != null,
    uebungRmUmform => _map(z['umform']) != null,
    uebungRmOrdnen => _liste(z['ordnen']).length >= 3,
    _ => false,
  };
}

/// Gleichwertige Wörter des Redemittels (Meinung = Ansicht): jede Antwort
/// mit einem solchen Wort gilt auch.
List<String> _auch(String antwort, Map<String, dynamic> z) {
  final out = <String>{};
  final auch = _map(z['auch']) ?? const {};
  for (final MapEntry(:key, :value) in auch.entries) {
    final re = RegExp(
      '(?<![\\p{L}])${RegExp.escape(key)}(?![\\p{L}])',
      unicode: true,
    );
    if (!re.hasMatch(antwort)) continue;
    for (final v in _liste(value)) {
      out.add(antwort.replaceFirst(re, v));
    }
  }
  return out.toList();
}

const _artikelWort = {'der', 'die', 'das', 'den', 'dem', 'des'};
const _praepWort = {
  'an', 'auf', 'aus', 'bei', 'für', 'gegen', 'in', 'mit', 'nach', 'über',
  'um', 'unter', 'von', 'vor', 'zu', 'gegenüber', 'zwischen', 'durch',
  'ohne', 'hinter', 'neben', 'als',
};
const _faZiffern = '۰۱۲۳۴۵۶۷۸۹';
String _fa(int n) =>
    '$n'.split('').map((c) => _faZiffern[int.parse(c)]).join();

/// Regel 3.6: was genau zu tippen ist (das ganze Redemittel).
Map<String, String> _formGanz(String kern, {bool mitNomen = false}) {
  final w = [
    for (final x in _woerter(kern))
      if (x.contains(RegExp(r'\p{L}', unicode: true))) x,
  ];
  final artikel = _artikelWort.contains(w.first.toLowerCase());
  final letztes = w.last.replaceAll(RegExp(r'[^\p{L}]', unicode: true), '');
  // «Im Gegensatz zu» + Nomen: Präposition, kein Verbteil.
  final zusatz = !mitNomen && (letztes == 'an' || letztes == 'zu');
  final praep = !zusatz && _praepWort.contains(letztes);
  return {
    'fa': [
      'کل عبارت — ${_fa(w.length)} کلمه',
      if (artikel) 'با آرتیکل اول جمله',
      if (praep) 'با حرف اضافه‌ی آخر',
      if (zusatz) 'با تکه‌ی جداشده‌ی فعل در آخر',
    ].join(' · '),
    'en': [
      'The whole phrase — ${w.length} words',
      if (artikel) 'with the article at the start',
      if (praep) 'with the preposition at the end',
      if (zusatz) 'with the separated verb part at the end',
    ].join(' · '),
  };
}

const _konjunktiv = {
  'sollte', 'solltest', 'sollten', 'wäre', 'wären', 'hätte', 'hätten',
  'würde', 'würden', 'könnte', 'könnten', 'möchte', 'möchten',
};
const _praeteritum = {
  'war', 'waren', 'hatte', 'hatten', 'musste', 'mussten', 'wurde', 'wurden',
  'fehlte', 'kam', 'lag', 'gab', 'bestand', 'fuhr', 'konnte', 'konnten',
};
String _zeit(String v) => _konjunktiv.contains(v)
    ? 'Konjunktiv II'
    : _praeteritum.contains(v)
    ? 'Präteritum'
    : v == 'seien'
    ? 'Konjunktiv I'
    : 'Präsens';

UebungFrage? rmUebungFrage(
  String uebung,
  Map<String, dynamic> e,
  Map<String, Map<String, dynamic>> byId, {
  required Random zufall,
}) {
  if (!rmUebungPasst(uebung, e, byId)) return null;
  final r = zufall;
  final id = e['id'] as String;
  final z = _rm(e)!;
  final kern = _istKern(z);
  final s = _satzFuer(uebung, z);
  final satz = '${s['satz']}';
  final ueb = _fe(s);

  /// Verdeckte Wörter: zusammenhängende Wörter = eine Lücke; ein Komma
  /// trennt (sonst müsste man Satzzeichen tippen).
  UebungFrage luecken(
    List<RmTeil> t,
    Set<int> weg, {
    Map<String, String>? hinweis,
    String? name,
  }) {
    final antworten = <String>[];
    final b = StringBuffer();
    final lauf = StringBuffer();
    var vorher = '';
    final teile = <Object>[]; // String = Text, int = Lücke
    void schliessen() {
      if (lauf.isEmpty) return;
      teile.add(antworten.length);
      antworten.add('$lauf');
      lauf.clear();
      if (vorher.isNotEmpty) teile.add(vorher);
      vorher = '';
    }

    for (final (i, x) in t.indexed) {
      if (weg.contains(i)) {
        if (lauf.isNotEmpty) lauf.write(vorher);
        vorher = '';
        lauf.write(x.text);
      } else if (lauf.isNotEmpty && x.text.trim().isEmpty) {
        vorher += x.text;
      } else {
        schliessen();
        teile.add(x.text);
      }
    }
    schliessen();
    final mehrere = antworten.length > 1;
    for (final x in teile) {
      b.write(
        x is int ? (mehrere ? '___ (${x + 1})' : '___') : '$x',
      );
    }
    if (!mehrere) {
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: '$b'.trim(),
        hinweis: hinweis,
        antwort: antworten.single,
        auchRichtig: _auch(antworten.single, z),
      );
    }
    String feld(int i) {
      final w = antworten[i].split(' ');
      return [
        '(${i + 1}) ${name ?? (w.length == 1 ? '1 Wort' : '${w.length} Wörter')}',
        if (w.length > 1 && _artikelWort.contains(w.first.toLowerCase()))
          'mit Artikel',
        if (w.length > 1 && _praepWort.contains(w.last)) 'mit Präposition',
      ].join(', ');
    }

    return UebungFrage(
      wortId: id,
      uebung: uebung,
      frage: '$b'.trim(),
      hinweis: hinweis,
      antwort: antworten.join(' · '),
      felder: [for (var i = 0; i < antworten.length; i++) feld(i)],
      teilAntworten: antworten,
      teilAuchRichtig: [for (final a in antworten) _auch(a, z)],
    );
  }

  UebungFrage auswahlText(String frage, List<Map<String, String>> alle,
      {Map<String, String>? hinweis}) {
    // alle.first ist richtig.
    final richtig = alle.first;
    final gemischt = [...alle]..shuffle(r);
    final text = {for (final (i, u) in gemischt.indexed) '#$i': u};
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

  switch (uebung) {
    case uebungRmBedeutung:
      final andere = [
        for (final g in _ablenker(z, byId).take(3))
          kern ? _fe(g) : _fe(_saetze(g).first),
      ];
      return auswahlText(
        kern ? _anzeige(z) : rmText(satz),
        [kern ? _fe(z) : ueb, ...andere],
      );
    case uebungRmUmgekehrt || uebungRmSituation:
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: '___',
        hinweis: uebung == uebungRmSituation
            ? _fe(z['situation'] as Map)
            : _fe(z),
        antwort: _anzeige(z),
        optionen: [
          _anzeige(z),
          for (final g in _ablenker(z, byId).take(3)) _anzeige(g),
        ]..shuffle(r),
      );
    case uebungRmFunktion:
      return auswahlText(_anzeige(z), [
        for (final f in z['funktion'] as List) _fe(f as Map),
      ]);
    case uebungRmStruktur:
      final typ = '${z['typ']}';
      return auswahlText('${z['strukt']} …', [
        rmStrukturText[typ]!,
        for (final f in _falscheStrukturen(z)) rmStrukturText[f]!,
      ]);
    case uebungRmBuchstaben:
      final wort = _buchstabenWort(z)!;
      final b = StringBuffer();
      var fertig = false;
      for (final t in _festText(z)) {
        final hier = !fertig && t.fest && t.text == wort;
        b.write(hier ? _ohneVokale(wort) : t.text);
        fertig = fertig || hier;
      }
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: '$b',
        form: const {
          'fa': 'فقط کلمه‌ی نقطه‌دار، کامل',
          'en': 'Only the dotted word, in full',
        },
        antwort: wort,
      );
    case uebungRmLuecke || uebungRmAnfang || uebungRmMitte || uebungRmEnde:
      // Fester Teil ⇒ keine Übersetzung (Lukas); nur die Sprechabsicht und
      // die Anfangsbuchstaben — sonst wäre «Das ___.» oder «Abschließend
      // ___ ich sagen» (möchte / will / kann) nicht eindeutig.
      final t = _festText(z);
      final weg = _verdeckt(uebung, z, t);
      final buchstaben = [
        for (final i in weg.toList()..sort()) '${t[i].text[0]}…',
      ].join(' ');
      final f = kern ? _fe((z['funktion'] as List).first as Map) : null;
      final hinweis = {
        for (final sp in const ['fa', 'en'])
          sp: [if (f != null) f[sp]!, buchstaben].join(' · '),
      };
      return luecken(
        t,
        weg,
        hinweis: hinweis,
      );
    case uebungRmPraep:
      final t = rmTeile(satz);
      return luecken(
        t,
        {for (final (i, x) in t.indexed) if (x.art == 'P') i},
        hinweis: ueb,
        name: 'Präposition',
      );
    case uebungRmSchreiben:
      final k = '${z['kern']}${z['ende'] ?? ''}';
      final muster = [
        for (final w in _woerter('${z['kern']}'))
          w.replaceAllMapped(
            RegExp(r'(\p{L})(\p{L}*)', unicode: true),
            (m) => '${m[1]}${'_' * m[2]!.length}',
          ),
      ].join(' ');
      final f = _fe(z);
      final formen = [k, ..._auch(k, z)];
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: '___',
        form: _formGanz('${z['kern']}', mitNomen: z['typ'] == 'datinv'),
        hinweis: {
          'fa': '${f['fa']} · $muster',
          'en': '${f['en']} · $muster',
        },
        antwort: k,
        // Satzzeichen zählen nicht: hier geht es um die Wörter.
        auchRichtig: {
          for (final x in formen) ...[
            x,
            x.replaceAll(RegExp(r'[,.?!]'), ''),
            x.replaceAll(RegExp(r'[?.!]$'), ''),
            // «für mich …, denn» — die Lücke im Redemittel tippt niemand.
            x.replaceAll(RegExp(r'\s*…'), ''),
          ],
        }.toList(),
      );
    case uebungRmWeiter:
      final w = _map(z['weiter'])!;
      final nach = w['nach'];
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: '${w['vor']} ___${nach == null ? _punkt(z) : ' $nach'}',
        hinweis: ueb,
        antwort: '${w['richtig']}',
        optionen: ['${w['richtig']}', ..._liste(w['falsch'])]..shuffle(r),
      );
    case uebungRmVerb:
      final t = rmTeile(satz);
      final i = t.indexWhere((x) => x.art == 'V');
      final zu = t[i].text.startsWith('zu ');
      return luecken(
        t,
        {i},
        hinweis: {
          'fa': '${ueb['fa']} · مصدر: ${t[i].inf}'
              '${zu ? ' (اینجا با zu)' : ' · ${_zeit(t[i].text)}'}',
          'en': '${ueb['en']} · infinitive: ${t[i].inf}'
              '${zu ? ' (here with zu)' : ' · ${_zeit(t[i].text)}'}',
        },
      );
    case uebungRmArtikel:
      final t = rmTeile(satz);
      final i = _artikelPlatz(z, t)!;
      final richtig = t[i].text;
      final klein = richtig.toLowerCase();
      final gross = richtig != klein;
      final pool = [
        for (final a in klein.startsWith('ein') ? _unbestimmt : _bestimmt)
          if (a != klein) a,
      ]..shuffle(r);
      String wie(String a) => gross ? a[0].toUpperCase() + a.substring(1) : a;
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: [
          for (final (j, x) in t.indexed) j == i ? '___' : x.text,
        ].join(),
        hinweis: ueb,
        antwort: richtig,
        optionen: [richtig, for (final a in pool.take(3)) wie(a)]..shuffle(r),
      );
    case uebungRmFehler:
      final zeigeFalsch = r.nextBool();
      final String falsch;
      if (kern) {
        falsch = '${z['falsch']}';
      } else {
        final w = _map(z['weiter'])!;
        final f = _liste(w['falsch']);
        falsch = '${w['vor']} ${f[r.nextInt(f.length)]}${_punkt(z)}';
      }
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: zeigeFalsch ? falsch : rmText(satz),
        hinweis: null,
        antwort: zeigeFalsch ? rmFalsch : rmRichtig,
        optionen: const [rmRichtig, rmFalsch],
        optionenText: _fehlerText,
      );
    case uebungRmBau:
      final b = _map(z['bau'])!;
      final stich = _liste(b['stich']).join(' · ');
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: '${b['vor']} ___${_punkt(z)}',
        hinweis: {
          'fa': '${ueb['fa']} · با این‌ها: $stich',
          'en': '${ueb['en']} · use: $stich',
        },
        antwort: '${b['antwort']}',
        auchRichtig: _liste(b['auch']),
      );
    case uebungRmUmform:
      final u = _map(z['umform'])!;
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: '${u['aus']}\n⇒ ${u['ziel']} ___.',
        hinweis: _fe(u),
        antwort: '${u['antwort']}',
        auchRichtig: _liste(u['auch']),
      );
    case uebungRmOrdnen:
      final teile = _liste(z['ordnen']);
      final i = z['ordnen_satz'];
      final ende = i is int
          ? _punkt(z)
          : ('${z['ende'] ?? ''}'.isEmpty ? '.' : '${z['ende']}');
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: '___$ende',
        hinweis: i is int ? _fe(_saetze(z)[i]) : _fe(z),
        antwort: teile.join(' '),
        auchRichtig: _liste(z['ordnen_auch']),
        bausteine: bausteineGemischt(teile, r),
      );
  }
  return null;
}
