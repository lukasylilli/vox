// FILE: lib/features/leitner/data/nvv_satz_fragen.dart
// PHASE: Übungen je Deck — Nomen-Verb-Verbindungen (Lukas 2026-12-22,
//        docs/zukunft/UEBUNGEN.md «۴ر»)
// PURPOSE: Übungen der Ausdruck-Karten (NVV) und ihrer Satzkarten. Variablen
//          laut Lukas: Nomen · Verb · jede Präposition einzeln · sich —
//          eine gegeben, die übrigen gefragt; alles im Satz, verschiedene
//          Zeiten und Personen, nur natürliche Formen.
//          Sätze: assets/data/nvv_uebungen.json ⇒ Index-Feld `nv`:
//          [[V:…]] Verbteil, [[N:…]] Nomen, [[P:…]] Präposition (auch zum,
//          zur, im …), [[S:…]] Reflexivpronomen, [[W:…]] festes Wort
//          (zustande, eilig, nichts).
//          · nvv2_nomen      Nomen gegeben ⇒ Verb, Präpositionen, sich
//          · nvv2_verb       Verb gegeben ⇒ Nomen, Präpositionen, sich
//          · nvv2_praep_da   Präposition gegeben ⇒ Nomen und Verb
//          · nvv2_praep      jede Präposition des Satzes tippen
//          · nvv2_sich       Reflexivpronomen tippen
//          · nvv2_bedeutung  Satz ⇒ vier Übersetzungen
//          · nvv2_satz       nur Übersetzung ⇒ alle Variablen tippen
//          · nvv2_schreiben  Bedeutung ⇒ die ganze Wendung tippen
//          · nvv2_zeit       derselbe Satz in einer anderen Zeit
//          · nvv2_umformen   einfaches Verb ⇒ NVV (Nominalstil)
//          · nvv2_paar       gleiches Nomen, anderes Verb (stehen/stellen …)
//          · nvv2_wahl_verb  welches Verb passt? (Auswahl)
//          · nvv2_artikel    Artikel oder keiner, zur/zum/zu (Auswahl)
//          · nvv2_fehler     richtig oder falsch?
//          · nvv2_ordnen     Bausteine ordnen
//          EINE richtige Antwort: die Übersetzung steht immer im Hinweis,
//          bei Nomen/Verb der Anfangsbuchstabe (Entschluss ⇄ Entscheidung);
//          ein Wort, das schon in der Frage steht, ist nie Lücke. Rein —
//          test/nvv_satz_fragen_test.dart.
import 'dart:math';

import 'uebung_fragen.dart' show UebungFrage, bausteineGemischt;

const uebungNvvNomen = 'nvv2_nomen';
const uebungNvvVerb = 'nvv2_verb';
const uebungNvvPraepDa = 'nvv2_praep_da';
const uebungNvvPraep = 'nvv2_praep';
const uebungNvvSich = 'nvv2_sich';
const uebungNvvBedeutung = 'nvv2_bedeutung';
const uebungNvvSatz = 'nvv2_satz';
const uebungNvvSchreiben = 'nvv2_schreiben';
const uebungNvvZeit = 'nvv2_zeit';
const uebungNvvUmformen = 'nvv2_umformen';
const uebungNvvPaar = 'nvv2_paar';
const uebungNvvWahlVerb = 'nvv2_wahl_verb';
const uebungNvvArtikel = 'nvv2_artikel';
const uebungNvvFehler = 'nvv2_fehler';
const uebungNvvOrdnen = 'nvv2_ordnen';

/// In der Reihenfolge des Entwurfs (von Lukas freigegeben 2026-12-22).
const uebungenNvv = [
  uebungNvvNomen,
  uebungNvvVerb,
  uebungNvvPraepDa,
  uebungNvvPraep,
  uebungNvvSich,
  uebungNvvBedeutung,
  uebungNvvSatz,
  uebungNvvSchreiben,
  uebungNvvUmformen,
  uebungNvvPaar,
  uebungNvvWahlVerb,
  uebungNvvArtikel,
  uebungNvvZeit,
  uebungNvvFehler,
  uebungNvvOrdnen,
];

/// Diese Übungen werden getippt (nie Auswahl).
const uebungenNvvSchreiben = {
  uebungNvvNomen,
  uebungNvvVerb,
  uebungNvvPraepDa,
  uebungNvvPraep,
  uebungNvvSich,
  uebungNvvSatz,
  uebungNvvSchreiben,
  uebungNvvZeit,
  uebungNvvUmformen,
};

const nvvRichtig = '✓';
const nvvFalsch = '✗';
const _fehlerText = {
  nvvRichtig: {'fa': 'درست', 'en': 'Correct'},
  nvvFalsch: {'fa': 'غلط', 'en': 'Wrong'},
};

/// Option «kein Artikel».
const nvvOhneArtikel = '—';
const _ohneArtikelText = {
  nvvOhneArtikel: {'fa': 'بدون آرتیکل', 'en': 'no article'},
};

const _zeitName = {
  'praesens': 'Präsens',
  'praeteritum': 'Präteritum',
  'perfekt': 'Perfekt',
  'plusquam': 'Plusquamperfekt',
  'futur': 'Futur I',
  'imperativ': 'Imperativ',
};

const _teilName = {
  'V': 'Verb',
  'N': 'Nomen',
  'P': 'Präposition',
  'S': 'Reflexivpronomen',
  'W': 'Wort',
};

/// Verschmelzungen: hier gehört der Artikel zur Lücke.
const _verschmolzen = {'zum', 'zur', 'im', 'ins', 'am', 'beim', 'vom', 'aufs'};

/// Hilfsverb neben einem zweiten Verbteil (hat … getroffen, wird … gehen).
const _hilfsverben = {
  'habe', 'hast', 'hat', 'haben', 'habt', 'hatte', 'hattest', 'hatten',
  'hattet', 'bin', 'bist', 'ist', 'sind', 'seid', 'war', 'warst', 'waren',
  'wart', 'werde', 'wirst', 'wird', 'werden', 'werdet', 'Hast', 'Hat',
  'Habt', 'Haben', 'Ist', 'Sind',
};

class NvvTeil {
  const NvvTeil(this.art, this.text);

  /// '' = fester Text, sonst V · N · P · S · W.
  final String art;
  final String text;
  bool get variabel => art.isNotEmpty;
}

final _re = RegExp(r'\[\[([VNPSW]):([^\]]+)\]\]');

List<NvvTeil> nvvTeile(String satz) {
  final out = <NvvTeil>[];
  var pos = 0;
  for (final m in _re.allMatches(satz)) {
    if (m.start > pos) out.add(NvvTeil('', satz.substring(pos, m.start)));
    out.add(NvvTeil(m.group(1)!, m.group(2)!));
    pos = m.end;
  }
  if (pos < satz.length) out.add(NvvTeil('', satz.substring(pos)));
  return out;
}

String nvvText(String satz) => nvvTeile(satz).map((t) => t.text).join();

Map<String, dynamic>? _nv(Map<String, dynamic>? e) {
  final z = e?['nv'];
  return z is Map ? z.cast<String, dynamic>() : null;
}

List<Map<String, dynamic>> _saetze(Map<String, dynamic> z) => [
  for (final s in z['saetze'] as List) (s as Map).cast<String, dynamic>(),
];

List<String> _liste(Object? l) => [
  if (l is List)
    for (final x in l) '$x',
];

bool _hat(Map<String, dynamic> s, String art) =>
    '${s['satz']}'.contains('[[$art:');

bool _wortIn(String wort, String text) => RegExp(
  '(?<![\\p{L}])${RegExp.escape(wort)}(?![\\p{L}])',
  unicode: true,
  caseSensitive: false,
).hasMatch(text);

/// Satz der Übung: die Karte hat zwei Sätze, die Satzkarte einen — die
/// Übungen verteilen sich, damit nicht jede denselben Satz zeigt.
Map<String, dynamic>? _satzFuer(String uebung, Map<String, dynamic> z) {
  final s = _saetze(z);
  if (s.isEmpty) return null;
  Map<String, dynamic>? mit(String art, {bool vonHinten = false}) {
    for (final x in vonHinten ? s.reversed : s) {
      if (_hat(x, art)) return x;
    }
    return null;
  }

  return switch (uebung) {
    uebungNvvPraepDa => mit('P'),
    uebungNvvPraep => mit('P', vonHinten: true),
    uebungNvvSich => mit('S', vonHinten: true),
    uebungNvvVerb || uebungNvvSatz || uebungNvvPaar || uebungNvvOrdnen =>
      s.last,
    _ => s.first,
  };
}

/// Lücken je Übung (Variablen, die gefragt werden).
bool _luecke(String uebung, NvvTeil t, {String schonDa = ''}) {
  if (!t.variabel) return false;
  return switch (uebung) {
    uebungNvvNomen => t.art != 'N' && t.art != 'W',
    uebungNvvVerb => t.art != 'V',
    uebungNvvPraepDa => t.art != 'P' && t.art != 'S',
    uebungNvvPraep => t.art == 'P',
    uebungNvvSich => t.art == 'S',
    uebungNvvSatz => true,
    uebungNvvUmformen => !_wortIn(t.text, schonDa),
    uebungNvvZeit => t.art == 'V' && !_wortIn(t.text, schonDa),
    _ => false,
  };
}

List<NvvTeil> _luecken(String uebung, String satz, {String schonDa = ''}) => [
  for (final t in nvvTeile(satz))
    if (_luecke(uebung, t, schonDa: schonDa)) t,
];

List<Map<String, String>> _ablenker(
  Map<String, dynamic> z,
  Map<String, Map<String, dynamic>> byId,
  String eigeneFa,
) {
  final gesehen = <String>{eigeneFa};
  final out = <Map<String, String>>[];
  for (final id in _liste(z['abl'])) {
    final g = _nv(byId[id]);
    if (g == null) continue;
    final s = _saetze(g).first;
    if (!gesehen.add('${s['fa']}')) continue;
    out.add({'fa': '${s['fa']}', 'en': '${s['en']}'});
  }
  return out;
}

bool nvvUebungPasst(
  String uebung,
  Map<String, dynamic> e,
  Map<String, Map<String, dynamic>> byId,
) {
  if (!uebungenNvv.contains(uebung)) return false;
  final z = _nv(e);
  if (z == null) return false;
  final s = _satzFuer(uebung, z);
  if (s == null) return false;
  final satz = '${s['satz']}';
  return switch (uebung) {
    uebungNvvNomen => _hat(s, 'N') && _luecken(uebung, satz).isNotEmpty,
    uebungNvvVerb => _luecken(uebung, satz).isNotEmpty,
    uebungNvvPraepDa || uebungNvvPraep || uebungNvvSich || uebungNvvSatz =>
      true,
    uebungNvvBedeutung => _ablenker(z, byId, '${s['fa']}').length >= 3,
    uebungNvvSchreiben => _liste(z['kern']).isNotEmpty,
    uebungNvvZeit => z['umzeit'] is Map &&
        _luecken(uebung, '${(z['umzeit'] as Map)['satz']}',
                schonDa: nvvText(satz))
            .isNotEmpty,
    uebungNvvUmformen => z['einfach'] is String &&
        _luecken(uebung, satz, schonDa: '${z['einfach']}')
            .any((t) => t.art == 'N'),
    uebungNvvPaar => _liste(z['paar']).isNotEmpty,
    uebungNvvWahlVerb => _liste(z['wahl']).length >= 3,
    uebungNvvArtikel => z['artikel'] is Map,
    uebungNvvFehler => z['falsch'] is String,
    uebungNvvOrdnen => _liste(z['ordnen']).length >= 3,
    _ => false,
  };
}

/// Erste Buchstaben der Wendung: «i__ · K___ · n_____».
String _muster(String wendung) => [
  for (final w in wendung.split(' ')) '${w[0]}${'_' * (w.length - 1)}',
].join(' · ');

const _faZiffern = '۰۱۲۳۴۵۶۷۸۹';

/// Regel 3.6: was genau zu tippen ist (die ganze Wendung).
Map<String, String> _formWendung(String kern) {
  final w = kern.split(' ');
  final erst = w.first;
  final zusatzFa = switch (erst) {
    'sich' => ' · با sich',
    'der' || 'die' || 'das' || 'den' || 'dem' => ' · با آرتیکل',
    'ein' || 'eine' || 'einen' => ' · با ein/eine/einen',
    _ => '',
  };
  final zusatzEn = switch (erst) {
    'sich' => ' · with sich',
    'der' || 'die' || 'das' || 'den' || 'dem' => ' · with the article',
    'ein' || 'eine' || 'einen' => ' · with ein/eine/einen',
    _ => '',
  };
  return {
    'fa': 'کل عبارت با مصدر فعل — ${_faZiffern[w.length]} کلمه$zusatzFa',
    'en': 'The whole phrase, verb in the infinitive — ${w.length} words$zusatzEn',
  };
}

UebungFrage? nvvUebungFrage(
  String uebung,
  Map<String, dynamic> e,
  Map<String, Map<String, dynamic>> byId, {
  required Random zufall,
}) {
  if (!nvvUebungPasst(uebung, e, byId)) return null;
  final r = zufall;
  final id = e['id'] as String;
  final z = _nv(e)!;
  final s = _satzFuer(uebung, z)!;
  final satz = '${s['satz']}';
  final ueb = {'fa': '${s['fa']}', 'en': '${s['en']}'};
  final verb = '${z['verb']}';
  final nomen = z['nomen'] as String?;
  final auch = (z['praep_auch'] as Map?) ?? const {};

  /// Satz mit Lücken; jede Lücke ist ein eigenes Feld (eine Variable).
  UebungFrage felder(
    String s, {
    String vorspann = '',
    String schonDa = '',
    String? zeit,
  }) {
    final namen = <String>[], antworten = <String>[];
    final weitere = <List<String>>[];
    final arten = <String>{};
    final verbteile = nvvTeile(s).where((t) => t.art == 'V').length;
    final b = StringBuffer(vorspann);
    for (final t in nvvTeile(s)) {
      if (!_luecke(uebung, t, schonDa: schonDa)) {
        b.write(t.text);
        continue;
      }
      antworten.add(t.text);
      arten.add(t.art);
      weitere.add(
        t.art == 'P' ? _liste(auch[t.text.toLowerCase()]) : const [],
      );
      final name = t.art == 'P' && _verschmolzen.contains(t.text.toLowerCase())
          ? 'Präposition + Artikel'
          : t.art == 'V' && verbteile > 1 && _hilfsverben.contains(t.text)
          ? 'Hilfsverb'
          : _teilName[t.art]!;
      namen.add('(${antworten.length}) $name');
      b.write('___ (${antworten.length})');
    }
    // Anfangsbuchstabe: Entscheidung ⇄ Entschluss, geben ⇄ erteilen.
    final tippFa = [
      if (arten.contains('N') && nomen != null) 'اسم: ${nomen[0]}…',
      if (arten.contains('V')) 'مصدر فعل: ${verb[0]}…',
    ];
    final tippEn = [
      if (arten.contains('N') && nomen != null) 'noun: ${nomen[0]}…',
      if (arten.contains('V')) 'infinitive: ${verb[0]}…',
    ];
    final zn = _zeitName[zeit];
    return UebungFrage(
      wortId: id,
      uebung: uebung,
      frage: b.toString(),
      hinweis: {
        'fa': [
          ueb['fa']!,
          if (zn != null) 'زمان: $zn',
          ...tippFa,
        ].join(' · '),
        'en': [ueb['en']!, ?zn, ...tippEn].join(' · '),
      },
      antwort: antworten.join(' · '),
      felder: namen,
      teilAntworten: antworten,
      teilAuchRichtig: weitere,
    );
  }

  UebungFrage verbWahl(List<String> falsch) {
    final optionen = [verb, ...falsch]..shuffle(r);
    return UebungFrage(
      wortId: id,
      uebung: uebung,
      frage: [
        for (final t in nvvTeile(satz)) t.art == 'V' ? '___' : t.text,
      ].join(),
      hinweis: ueb,
      antwort: verb,
      optionen: optionen,
    );
  }

  switch (uebung) {
    case uebungNvvNomen ||
          uebungNvvVerb ||
          uebungNvvPraepDa ||
          uebungNvvPraep ||
          uebungNvvSich ||
          uebungNvvSatz:
      return felder(
        satz,
        zeit: uebung == uebungNvvPraep || uebung == uebungNvvSich
            ? null
            : '${s['zeit']}',
      );
    case uebungNvvZeit:
      final neu = (z['umzeit'] as Map).cast<String, dynamic>();
      final ausgang = nvvText(satz);
      return felder(
        '${neu['satz']}',
        vorspann: '$ausgang\n⇒ ',
        schonDa: ausgang,
        zeit: '${neu['zeit']}',
      );
    case uebungNvvUmformen:
      final einfach = '${z['einfach']}';
      return felder(
        satz,
        vorspann: '$einfach\n⇒ ',
        schonDa: einfach,
        zeit: '${s['zeit']}',
      );
    case uebungNvvBedeutung:
      final alle = [ueb, ..._ablenker(z, byId, ueb['fa']!).take(3)]
        ..shuffle(r);
      final text = <String, Map<String, String>>{
        for (final (i, u) in alle.indexed) '#$i': u,
      };
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: nvvText(satz),
        antwort: text.entries.firstWhere((x) => identical(x.value, ueb)).key,
        optionen: text.keys.toList(),
        optionenText: text,
      );
    case uebungNvvSchreiben:
      final kern = _liste(z['kern']);
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: '___',
        form: _formWendung(kern.first),
        hinweis: {
          'fa': '${z['fa']} · ${_muster(kern.first)}',
          'en': '${z['en']} · ${_muster(kern.first)}',
        },
        antwort: kern.first,
        auchRichtig: kern.skip(1).toList(),
      );
    case uebungNvvPaar:
      final paar = _liste(z['paar']);
      return verbWahl([
        ...paar,
        for (final w in _liste(z['wahl']))
          if (!paar.contains(w)) w,
      ].take(3).toList());
    case uebungNvvWahlVerb:
      return verbWahl(_liste(z['wahl']).take(3).toList());
    case uebungNvvArtikel:
      final a = (z['artikel'] as Map).cast<String, dynamic>();
      final richtig = '${a['wort']}';
      final teile = nvvTeile(satz);
      final n = teile.indexWhere((t) => t.art == 'N');
      final b = StringBuffer();
      for (final (i, t) in teile.indexed) {
        if (i == n - 1 && richtig != nvvOhneArtikel) {
          // «… eine », «zur» oder nur das Leerzeichen dazwischen.
          if (t.art == 'P') {
            b.write('___');
          } else if (t.text.trim().isEmpty) {
            b.write(t.text);
          } else {
            b.write(t.text.replaceFirst(RegExp('$richtig\\s\$'), '___ '));
          }
        } else if (i == n - 2 && t.art == 'P' && t.text == richtig) {
          b.write('___');
        } else if (i == n && richtig == nvvOhneArtikel) {
          b.write('___ ${t.text}');
        } else {
          b.write(t.text);
        }
      }
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: b.toString(),
        hinweis: ueb,
        antwort: richtig,
        optionen: [richtig, ..._liste(a['wahl'])]..shuffle(r),
        optionenText: _ohneArtikelText,
      );
    case uebungNvvFehler:
      final zeigeFalsch = r.nextBool();
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: zeigeFalsch ? '${z['falsch']}' : nvvText(satz),
        hinweis: ueb,
        antwort: zeigeFalsch ? nvvFalsch : nvvRichtig,
        optionen: const [nvvRichtig, nvvFalsch],
        optionenText: _fehlerText,
      );
    case uebungNvvOrdnen:
      final richtig = _liste(z['ordnen']);
      final ganz = nvvText(satz);
      final ende = RegExp(r'[.?!]$').hasMatch(ganz)
          ? ganz.substring(ganz.length - 1)
          : '';
      return UebungFrage(
        wortId: id,
        uebung: uebung,
        frage: '___$ende',
        hinweis: ueb,
        antwort: richtig.join(' '),
        bausteine: bausteineGemischt(richtig, r),
      );
  }
  return null;
}
