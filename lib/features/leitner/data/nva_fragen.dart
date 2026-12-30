// FILE: lib/features/leitner/data/nva_fragen.dart
// PHASE: Übungen je Deck — Deck ① Nomen · Verb · Adjektiv + Präposition
//        (Lukas 2026-12-19, Liste in docs/zukunft/UEBUNGEN.md «۴ل»)
// PURPOSE: Sechs weitere Übungen des Decks, nur aus Index-Daten (Prinzip 7),
//          möglichst im Satz (Lukas: «تا حد امکان در جمله»):
//          · nva_schreiben   «املا»: Bedeutung + Wortart ⇒ das Wort mit
//                            Artikel/sich und Präposition tippen
//                            («die Abhängigkeit von»)
//          · nva_bedeutung   «معنی»: der Deck-Satz, gefragt die Bedeutung
//                            des Worts — vier Bedeutungen zur Auswahl
//          · nva_umgekehrt   «معنی برعکس»: Karte zum Aufdecken, vorne die
//                            Bedeutung, hinten das Wort mit Präposition +
//                            Kasus (selbst bewertet, wie konn_umgekehrt)
//          · nva_wahl_wort   «حدس کلمه در جای خالی»: Satz mit Lücke, zur
//                            Auswahl die Formen der Familie (Nomen · Verb ·
//                            Adjektiv) — der Satzbau entscheidet
//          · nva_wahl_praep  dieselbe Idee mit der Präposition als Lücke
//          · nva_formen      «ein Teil gegeben, die anderen gefragt»: das
//                            Wort ohne Präposition gezeigt; getippt werden
//                            die Präposition und die übrigen Formen der
//                            Familie mit ihrer Präposition (mehrere Felder)
//          Kasus nach der Präposition: schon praep_kasus (uebung_fragen.dart).
//          NUR Karten des Buchs (Index-Feld `nva`, vokabNvaKarten) mit
//          `praep_karte`; Deck ② (Feld `vp`) bekommt die vier Übungen ohne
//          Wortfamilie ebenfalls (istNvaKarte). EINE richtige Antwort (Lukas 2026-12-07/17):
//          gleiche Hinweise ⇒ Satzübersetzung dazu; mehrere Kandidaten einer
//          Wortart ⇒ diese Wortart wird nicht gefragt; reicht es nicht ⇒
//          keine Frage (Regel 3). Antwort nie in der Frage (Regel 🚫).
//          Rein — test/nva_fragen_test.dart.
import 'dart:math';

import 'uebung_fragen.dart';

const uebungNvaSchreiben = 'nva_schreiben';
const uebungNvaBedeutung = 'nva_bedeutung';
const uebungNvaUmgekehrt = 'nva_umgekehrt';
const uebungNvaWahlWort = 'nva_wahl_wort';
const uebungNvaWahlPraep = 'nva_wahl_praep';
const uebungNvaFormen = 'nva_formen';

const uebungenNva = {
  uebungNvaSchreiben,
  uebungNvaBedeutung,
  uebungNvaUmgekehrt,
  uebungNvaWahlWort,
  uebungNvaWahlPraep,
  uebungNvaFormen,
};

const _artName = {'verb': 'Verb', 'nomen': 'Nomen', 'adjektiv': 'Adjektiv'};
const _artFa = {'verb': 'فعل', 'nomen': 'اسم', 'adjektiv': 'صفت'};
const _kasusName = {
  'akkusativ': 'Akkusativ',
  'dativ': 'Dativ',
  'genitiv': 'Genitiv',
  'nominativ': 'Nominativ',
};

/// Ablenker für die Präposition im Satz (wie praep_praeposition).
const _praepositionen = [
  'an', 'auf', 'aus', 'bei', 'für', 'gegen', 'in', 'mit', 'nach', 'über',
  'um', 'unter', 'von', 'vor', 'zu',
];

Map<String, dynamic>? _pk(Map<String, dynamic>? e) {
  final pk = e?['praep_karte'];
  return pk is Map ? pk.cast<String, dynamic>() : null;
}

/// Karte von Deck ① oder Deck ② mit Präposition und Wortart Nomen/Verb/
/// Adjektiv. Deck ② (Index-Feld `vp`, Lukas 2026-12-19 «۴م») bekommt
/// dieselben vier Übungen ohne Wortfamilie (املا، معنی، معنی برعکس، حرف
/// اضافه در جای خالی) — eine Übungsart, überall gleich (Lukas: «کل اپ
/// یکسان و متحدالشکل»). Die Familien-Übungen ([istNvaBuchKarte]) bleiben
/// bei Deck ①.
bool istNvaKarte(Map<String, dynamic>? e) =>
    e != null &&
    (e['nva'] == true || e['vp'] is Map) &&
    _pk(e)?['praeposition'] is String &&
    _pk(e)?['ohne_praeposition'] is String &&
    _artName.containsKey(e['wortart']);

/// Karte des Buchs von Deck ① (Feld `nva`) — nur sie bekommt die Übungen
/// der Wortfamilie (nva_wahl_wort, nva_formen).
bool istNvaBuchKarte(Map<String, dynamic>? e) =>
    istNvaKarte(e) && e!['nva'] == true;

String _erst(Object? x) =>
    x is List && x.isNotEmpty ? '${x.first}' : (x is String ? x : '');

/// Erste Bedeutung {fa, en}; null, wenn beide fehlen.
Map<String, String>? _bedeutung(Map<String, dynamic> e) {
  final u = (e['uebersetzung'] as Map?) ?? const {};
  final fa = _erst(u['fa']).trim(), en = _erst(u['en']).trim();
  if (fa.isEmpty || en.isEmpty) return null;
  return {'fa': fa, 'en': en};
}

Map<String, String>? _hinweisVorne(Map<String, dynamic> e) {
  final hv = e['hinweis_vorne'];
  if (hv is Map && hv['fa'] is String && hv['en'] is String) {
    return {'fa': hv['fa'] as String, 'en': hv['en'] as String};
  }
  return null;
}

/// Lücken-Satz der Karte (vokabLueckeAusKarte): Satz mit «___», Antwort,
/// Übersetzung — und der ganze Satz.
({String satz, String antwort, String voll, Map<String, String>? ueb})?
    _luecke(Map<String, dynamic> e) {
  final l = e['luecke'];
  if (l is! Map || l['satz'] is! String || l['antwort'] is! String) {
    return null;
  }
  final satz = l['satz'] as String, antwort = l['antwort'] as String;
  final u = l['uebersetzung'];
  return (
    satz: satz,
    antwort: antwort,
    voll: satz.replaceFirst('___', antwort),
    ueb: u is Map && u['fa'] is String && u['en'] is String
        ? {'fa': u['fa'] as String, 'en': u['en'] as String}
        : null,
  );
}

/// «die Abhängigkeit» ⇒ «Abhängigkeit», «sich freuen» ⇒ «freuen».
String _kern(String s) =>
    s.replaceFirst(RegExp(r'^(der|die|das|sich) '), '').trim();

/// Alle Wörter der Familie (Mutterkarte, Feld `bedeutungen_ids`) außer [e].
List<Map<String, dynamic>> _familie(
    Map<String, dynamic> e, Map<String, Map<String, dynamic>> byId) {
  final mutter = byId[e['uebersicht_id'] as String? ?? ''];
  if (mutter == null) return const [];
  return [
    for (final id in (mutter['bedeutungen_ids'] as List?) ?? const [])
      if (byId[id] case final g?)
        if (g['id'] != e['id'] && _artName.containsKey(g['wortart'])) g,
  ];
}

bool _ganzesWort(String text, String wort, {bool gross = true}) =>
    RegExp('(?<![\\p{L}])${RegExp.escape(wort)}(?![\\p{L}])',
            caseSensitive: gross, unicode: true)
        .hasMatch(text);

// ── Zwischenspeicher je Index (byId) — die Prüfungen laufen über alle
//    Karten; die Pools werden nur einmal gebaut.
final _poolCache = Expando<List<Map<String, dynamic>>>();
final _hinweisCache = Expando<Map<String, Set<String>>>();

List<Map<String, dynamic>> _nvaPool(Map<String, Map<String, dynamic>> byId) =>
    _poolCache[byId] ??= [
      for (final g in byId.values)
        if (istNvaKarte(g)) g,
    ];

/// Hinweis von nva_schreiben / nva_umgekehrt / nva_formen ohne Satz:
/// Bedeutung + Situationshinweis + Wortart.
String _hinweisSchluessel(Map<String, dynamic> e) {
  final b = _bedeutung(e);
  final hv = _hinweisVorne(e);
  return '${e['wortart']}|${b?['fa']}|${b?['en']}|${hv?['fa']}';
}

/// Gleicher Hinweis bei anderen Karten des Decks (gleiche Bedeutung, gleiche
/// Wortart: die Angst vor / die Furcht vor «ترس»)? Dann käme mehr als eine
/// Antwort in Frage (Lukas 2026-12-07) ⇒ die ersten Buchstaben des Worts,
/// gerade so viele, dass nur noch eins passt («A…»). Ohne Doppel: 0.
/// null ⇒ auch Buchstaben helfen nicht (gleicher Kern) ⇒ keine Frage.
int? _buchstabenNoetig(
    Map<String, dynamic> e, Map<String, Map<String, dynamic>> byId) {
  final gruppen = _hinweisCache[byId] ??= () {
    final z = <String, Set<String>>{};
    for (final g in _nvaPool(byId)) {
      (z[_hinweisSchluessel(g)] ??= {}).add('${g['wort']}|${_kernVon(g)}');
    }
    return z;
  }();
  final k = _kernVon(e);
  final andere = [
    for (final x in gruppen[_hinweisSchluessel(e)] ?? const <String>{})
      if (!x.startsWith('${e['wort']}|')) x.split('|').last,
  ];
  if (andere.isEmpty) return 0;
  // gleiches Wort, andere Präposition, gleicher Hinweis ⇒ nicht eindeutig
  if (andere.any((a) => a.toLowerCase() == k.toLowerCase())) return null;
  for (var n = 1; n <= k.length; n++) {
    final p = k.substring(0, n).toLowerCase();
    if (andere.every((a) => !a.toLowerCase().startsWith(p))) return n;
  }
  return null;
}

String _kernVon(Map<String, dynamic> e) =>
    _kern('${_pk(e)?['ohne_praeposition'] ?? e['wort']}');

/// Hinweis {fa, en}: Bedeutung + Situationshinweis + Wortart, wenn nötig
/// mit den ersten Buchstaben. null ⇒ keine eindeutige Frage.
Map<String, String>? _hinweis(
    Map<String, dynamic> e, Map<String, Map<String, dynamic>> byId) {
  final b = _bedeutung(e);
  if (b == null) return null;
  final n = _buchstabenNoetig(e, byId);
  if (n == null) return null;
  final hv = _hinweisVorne(e);
  final art = e['wortart'] as String;
  var fa = '${b['fa']}${hv == null ? '' : ' (${hv['fa']})'} · ${_artFa[art]}';
  var en = '${b['en']}${hv == null ? '' : ' (${hv['en']})'} · ${_artName[art]}';
  if (n > 0) {
    final anfang = '${_kernVon(e).substring(0, n)}…';
    fa = '$fa · شروع: $anfang';
    en = '$en · starts with: $anfang';
  }
  return {'fa': fa, 'en': en};
}

/// Ablenker der Familie für nva_wahl_wort: Kern-Formen anderer Wortarten,
/// verschieden von der Antwort und nicht schon im Satz.
List<String> _familienAblenker(
    Map<String, dynamic> e, Map<String, Map<String, dynamic>> byId) {
  final l = _luecke(e);
  if (l == null) return const [];
  final art = e['wortart'];
  final antwort = l.antwort.toLowerCase();
  final out = <String>{};
  for (final g in _familie(e, byId)) {
    if (g['wortart'] == art) continue;
    final ohne = _pk(g)?['ohne_praeposition'] as String? ?? '${g['wort']}';
    final k = _kern(ohne);
    if (k.isEmpty || k.contains(' ')) continue;
    if (k.toLowerCase() == antwort) continue;
    if (_ganzesWort(l.satz, k, gross: false)) continue;
    if (out.any((o) => o.toLowerCase() == k.toLowerCase())) continue;
    out.add(k);
  }
  return out.toList()..sort();
}

/// Satz mit der Präposition als Lücke — nur wenn sie genau einmal als
/// ganzes Wort darin steht und nicht am Satzanfang (sonst groß geschrieben).
String? _praepLueckeSatz(Map<String, dynamic> e) {
  final l = _luecke(e);
  final p = _pk(e)?['praeposition'] as String?;
  if (l == null || p == null) return null;
  final re = RegExp('(?<![\\p{L}])${RegExp.escape(p)}(?![\\p{L}])',
      caseSensitive: false, unicode: true);
  final treffer = re.allMatches(l.voll).toList();
  if (treffer.length != 1) return null;
  final m = treffer.single;
  if (m.group(0) != p) return null; // groß am Satzanfang
  // «zu» vor einem Infinitiv am Satzende ist keine Präposition
  // («…, die Miete pünktlich zu zahlen.»).
  if (p == 'zu' &&
      RegExp(r'^\s+\p{Ll}+\s*([.,;!?]|$)', unicode: true)
          .hasMatch(l.voll.substring(m.end))) {
    return null;
  }
  return l.voll.replaceRange(m.start, m.end, '___');
}

/// Präpositionen, die ebenfalls richtig wären: die der Schwesterkarten mit
/// derselben Vorderseite (das Interesse an / für) und die aus
/// «auch_richtig» (der Geruch nach / von) — nie Ablenker.
Set<String> _gleicheVorderseite(
    Map<String, dynamic> e, Map<String, Map<String, dynamic>> byId) {
  final ohne = _pk(e)?['ohne_praeposition'];
  return {
    for (final p in (_pk(e)?['auch_richtig'] as List?) ?? const []) '$p',
    for (final g in byId.values)
      if (_pk(g) case final p?)
        if (p['ohne_praeposition'] == ohne && g['id'] != e['id'])
          p['praeposition'] as String,
  };
}

/// Felder von nva_formen: (Beschriftung, Antwort). Zuerst die Präposition
/// des gezeigten Worts, dann je andere Wortart die EINE Form der Familie
/// (mit Präposition). Mehrere Kandidaten einer Wortart ⇒ zuerst die mit
/// derselben Präposition; bleibt es mehrdeutig ⇒ Wortart nicht gefragt.
List<(String, String)> _formenFelder(
    Map<String, dynamic> e, Map<String, Map<String, dynamic>> byId) {
  final pk = _pk(e)!;
  final praep = pk['praeposition'] as String;
  final felder = <(String, String)>[('Präposition', praep)];
  final art = e['wortart'];
  final mehrerePraep = _familie(e, byId).any((g) =>
      g['wortart'] == art &&
      _pk(g) != null &&
      _kernVon(g) == _kernVon(e) &&
      _pk(g)!['praeposition'] != praep);
  for (final w in const ['nomen', 'verb', 'adjektiv']) {
    if (w == art) continue;
    final kand = <String, Map<String, dynamic>>{
      for (final g in _familie(e, byId))
        if (g['wortart'] == w && _pk(g) != null) '${g['wort']}': g,
    };
    if (kand.isEmpty) continue;
    var wahl = [
      for (final g in kand.values)
        if (_pk(g)!['praeposition'] == praep) g
    ];
    // Andere Präposition nur, wenn das gezeigte Wort selbst nur EINE hat
    // (sich interessieren für ⇒ interessiert an); bei sich freuen auf/über
    // gehört «die Freude über» nicht zu «auf» (Lukas 2026-12-07).
    if (wahl.isEmpty && !mehrerePraep) wahl = kand.values.toList();
    if (wahl.length != 1) continue;
    // Regel Lukas 2026-12-20: die Beschriftung sagt genau, was zu tippen
    // ist — Nomen immer «Artikel + Nomen + Präposition».
    final wort = '${wahl.single['wort']}';
    final mitArtikel = RegExp(r'^(der|die|das) ').hasMatch(wort);
    felder.add((
      '${mitArtikel ? 'Artikel + ' : ''}${_artName[w]} + Präposition',
      wort,
    ));
  }
  return felder;
}

/// Gibt es für diese Karte eine Frage dieser Übung?
bool nvaUebungPasst(String uebung, Map<String, dynamic> e,
    Map<String, Map<String, dynamic>> byId) {
  if (!istNvaKarte(e)) return false;
  final b = _bedeutung(e);
  if (b == null) return false;
  return switch (uebung) {
    uebungNvaSchreiben || uebungNvaUmgekehrt => _hinweis(e, byId) != null,
    uebungNvaBedeutung => _luecke(e) != null,
    uebungNvaWahlWort => istNvaBuchKarte(e) &&
        _luecke(e) != null &&
        _familienAblenker(e, byId).isNotEmpty,
    uebungNvaWahlPraep => _praepLueckeSatz(e) != null,
    uebungNvaFormen => istNvaBuchKarte(e) &&
        _hinweis(e, byId) != null &&
        _formenFelder(e, byId).length >= 2,
    _ => false,
  };
}

/// Wörter einer Bedeutung (für «gleiche Bedeutung» bei den Ablenkern).
Set<String> _woerter(String s, int min) => {
      for (final w in s
          .toLowerCase()
          .split(RegExp(r'[^\p{L}]+', unicode: true)))
        if (w.length >= min && !_fuellwoerter.contains(w)) w,
    };

/// Wörter ALLER Bedeutungen einer Karte in einer Sprache.
Set<String> _alleWoerter(Map<String, dynamic> e, String sprache, int min) {
  final u = ((e['uebersetzung'] as Map?) ?? const {})[sprache];
  return {
    for (final b in u is List ? u : [u])
      if (b is String) ..._woerter(b, min),
  };
}

const _fuellwoerter = {
  'something', 'someone', 'somebody', 'about', 'with', 'from', 'into',
  'onto', 'over', 'sich', 'کسی', 'چیزی', 'کردن', 'بودن', 'شدن', 'داشتن',
  'دادن', 'برای', 'درباره', 'درباره‌ی',
};

UebungFrage? nvaUebungFrage(
  String uebung,
  Map<String, dynamic> e,
  Map<String, Map<String, dynamic>> byId, {
  required Random zufall,
}) {
  if (!nvaUebungPasst(uebung, e, byId)) return null;
  final r = zufall;
  final id = e['id'] as String;
  final art = e['wortart'] as String;
  final pk = _pk(e)!;
  final wort = '${e['wort']}';
  final kasus = _kasusName[pk['kasus']];

  switch (uebung) {
    case uebungNvaSchreiben:
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: art == 'nomen'
            ? 'Nomen (mit Artikel) + Präposition ?'
            : '${_artName[art]} + Präposition ?',
        hinweis: _hinweis(e, byId),
        antwort: wort,
        form: formWortMitPraep(art, wort),
      );
    case uebungNvaUmgekehrt:
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: '${_artName[art]} + Präposition',
        hinweis: _hinweis(e, byId),
        antwort: kasus == null ? wort : '$wort + $kasus',
        aufdecken: true,
      );
    case uebungNvaBedeutung:
      final l = _luecke(e)!;
      final richtig = _bedeutung(e)!;
      final faW = _alleWoerter(e, 'fa', 3), enW = _alleWoerter(e, 'en', 4);
      final mutter = e['mutter'] ?? e['uebersicht_id'];
      final gesehen = <String>{richtig['fa']!, richtig['en']!};
      final pool = [
        for (final g in _nvaPool(byId))
          if (g['wortart'] == art &&
              g['id'] != id &&
              (g['mutter'] ?? g['uebersicht_id']) != mutter)
            g,
      ]..shuffle(r);
      final ablenker = <Map<String, dynamic>>[];
      for (final g in pool) {
        final b = _bedeutung(g);
        if (b == null) continue;
        if (gesehen.contains(b['fa']) || gesehen.contains(b['en'])) continue;
        // ähnliche Bedeutung wäre auch richtig ⇒ nie Ablenker
        if (_alleWoerter(g, 'fa', 3).intersection(faW).isNotEmpty) continue;
        if (_alleWoerter(g, 'en', 4).intersection(enW).isNotEmpty) continue;
        gesehen..add(b['fa']!)..add(b['en']!);
        ablenker.add(g);
        if (ablenker.length == 3) break;
      }
      if (ablenker.length < 3) return null;
      // Optionen neutral benannt (#0 …): die Karten-id trüge den Wortstamm
      // der Frage in sich (Regel 🚫).
      final bedeutungen = [richtig, for (final g in ablenker) _bedeutung(g)!]
        ..shuffle(r);
      final schluessel = [for (var i = 0; i < 4; i++) '#$i'];
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: '${l.voll}\n\n$wort  = ?',
        antwort: schluessel[bedeutungen.indexOf(richtig)],
        optionen: schluessel,
        optionenText: {
          for (var i = 0; i < 4; i++) schluessel[i]: bedeutungen[i],
        },
      );
    case uebungNvaWahlWort:
      final l = _luecke(e)!;
      final abl = (_familienAblenker(e, byId)..shuffle(r)).take(3);
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: l.satz,
        hinweis: l.ueb,
        antwort: l.antwort,
        optionen: [l.antwort, ...abl]..shuffle(r),
      );
    case uebungNvaWahlPraep:
      final satz = _praepLueckeSatz(e)!;
      final praep = pk['praeposition'] as String;
      final verboten = _gleicheVorderseite(e, byId);
      final kand = [
        for (final p in _praepositionen)
          if (p != praep && !verboten.contains(p)) p
      ]..shuffle(r);
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: satz,
        hinweis: _luecke(e)!.ueb,
        antwort: praep,
        optionen: [praep, ...kand.take(3)]..shuffle(r),
      );
    case uebungNvaFormen:
      final felder = _formenFelder(e, byId);
      final teile = [for (final f in felder) f.$2];
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: '${pk['ohne_praeposition']}',
        hinweis: _hinweis(e, byId),
        antwort: teile.join(' · '),
        felder: [for (final f in felder) f.$1],
        teilAntworten: teile,
      );
  }
  return null;
}
