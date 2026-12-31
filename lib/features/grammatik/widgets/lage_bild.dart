// FILE: lib/features/grammatik/widgets/lage_bild.dart
// PURPOSE: Kleine Zeichnungen in Grammatik-Lektionen (Lukas 2026-12-29,
//          docs/zukunft/BILDER.md): für Ort und Richtung ein leeres Quadrat,
//          das Wort steht dort, wo die Sache ist; bei «Wohin?» führt ein
//          Pfeil hin. Dazu Positionsverben, Zeitstrahl, Satzfelder,
//          Vergleich, Reflexiv und zweiteilige Konnektoren. Die Daten nennen nur einen Code (`bild`), alles
//          Sichtbare steht hier. Unbekannter Code ⇒ kein Bild, nie geraten.
//          Farben neutral bzw. Themenfarbe: Blau, Rot, Grün heißen in VOX
//          der, die, das.
import 'dart:math' as math;
import 'dart:ui' show ClipOp;

import 'package:flutter/material.dart';

typedef _Zeichner = void Function(_Stift s);

const _groesse = Size(112, 76);

class LageBild extends StatelessWidget {
  const LageBild(this.code, {super.key});
  final String code;

  static bool gibtEs(String code) => _bilder.containsKey(code);
  static Iterable<String> get codes => _bilder.keys;

  @override
  Widget build(BuildContext context) {
    final zeichner = _bilder[code];
    if (zeichner == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    // Der Satz daneben sagt dasselbe: für Vorleser unsichtbar.
    return ExcludeSemantics(
      child: CustomPaint(
        size: _groesse,
        painter: _Maler(
          code,
          zeichner,
          linie: theme.colorScheme.onSurface,
          akzent: theme.colorScheme.primary,
          schrift: theme.textTheme.bodyMedium ?? const TextStyle(),
        ),
      ),
    );
  }
}

class _Maler extends CustomPainter {
  const _Maler(this.code, this.zeichner,
      {required this.linie, required this.akzent, required this.schrift});
  final String code;
  final _Zeichner zeichner;
  final Color linie, akzent;
  final TextStyle schrift;

  @override
  void paint(Canvas canvas, Size size) =>
      zeichner(_Stift(canvas, linie, akzent, schrift));

  @override
  bool shouldRepaint(_Maler alt) =>
      alt.code != code || alt.linie != linie || alt.akzent != akzent;
}

// ── Werkzeug ─────────────────────────────────────────────────────────────────

class _Stift {
  _Stift(this.c, this.linie, this.akzent, this.schrift);
  final Canvas c;
  final Color linie, akzent;
  final TextStyle schrift;

  Paint get schwarz => Paint()
    ..color = linie
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2;
  Paint get farbig => Paint()
    ..color = akzent
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = 2;

  void kasten(Rect r) => c.drawRect(r, schwarz);

  void strich(double x1, double y1, double x2, double y2) =>
      c.drawLine(Offset(x1, y1), Offset(x2, y2), schwarz);

  void punkt(double x, double y, [double r = 4]) =>
      c.drawCircle(Offset(x, y), r, Paint()..color = akzent);

  /// Wort mit der Mitte bei ([x], [y]); [links]: beginnt bei [x].
  Rect wort(String t, double x, double y,
      {bool links = false, double deckkraft = 1}) {
    final p = TextPainter(
      text: TextSpan(
        text: t,
        style: schrift.copyWith(
          color: akzent.withValues(alpha: deckkraft),
          fontSize: 14,
          height: 1,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final o = Offset(links ? x : x - p.width / 2, y - p.height / 2);
    p.paint(c, o);
    final r = o & p.size;
    p.dispose();
    return r;
  }

  void pfeil(double x1, double y1, double x2, double y2, {Offset? ueber}) {
    final ziel = Offset(x2, y2);
    final von = ueber ?? Offset(x1, y1);
    final weg = Path()..moveTo(x1, y1);
    if (ueber == null) {
      weg.lineTo(x2, y2);
    } else {
      weg.quadraticBezierTo(ueber.dx, ueber.dy, x2, y2);
    }
    c.drawPath(weg, farbig);
    final w = (ziel - von).direction;
    c.drawPath(
      Path()
        ..moveTo(x2 + 2 * math.cos(w), y2 + 2 * math.sin(w))
        ..lineTo(x2 - 8 * math.cos(w - .5), y2 - 8 * math.sin(w - .5))
        ..lineTo(x2 - 8 * math.cos(w + .5), y2 - 8 * math.sin(w + .5))
        ..close(),
      Paint()..color = akzent,
    );
  }
}

// ── Bausteine ────────────────────────────────────────────────────────────────

Rect _q(double x, double y, [double a = 30]) =>
    Rect.fromCenter(center: Offset(x, y), width: a, height: a);

/// Quadrat, dessen Vorderkante das Wort verdeckt.
void _vor(_Stift s, double x, double y) {
  final r = _q(x, y);
  s.kastenOhneUnten(r);
  s.wort('vor', x, r.bottom - 4);
}

/// Das Wort liegt hinter dem Quadrat: innen nur blass zu sehen.
void _hinter(_Stift s, double x, double y) {
  final r = _q(x, y);
  s.kasten(r);
  s.c.save();
  s.c.clipRect(r.inflate(1), clipOp: ClipOp.difference);
  s.wort('hinter', x, y);
  s.c.restore();
  s.c.save();
  s.c.clipRect(r.deflate(1));
  s.wort('hinter', x, y, deckkraft: .55);
  s.c.restore();
}

void _zwischen(_Stift s, double y) {
  s.kasten(_q(13, y, 22));
  s.kasten(_q(99, y, 22));
  s.wort('zwischen', 56, y);
}

extension on _Stift {
  void kastenOhneUnten(Rect r) => c.drawPath(
      Path()
        ..moveTo(r.left, r.bottom)
        ..lineTo(r.left, r.top)
        ..lineTo(r.right, r.top)
        ..lineTo(r.right, r.bottom),
      schwarz);

  void kastenOhneOben(Rect r) => c.drawPath(
      Path()
        ..moveTo(r.left, r.top)
        ..lineTo(r.left, r.bottom)
        ..lineTo(r.right, r.bottom)
        ..lineTo(r.right, r.top),
      schwarz);

  /// Becken mit Wellen als Oberfläche; Oberkante bei [y].
  void wasser(double links, double rechts, double y) {
    c.drawPath(
        Path()
          ..moveTo(links, y)
          ..lineTo(links, y + 30)
          ..lineTo(rechts, y + 30)
          ..lineTo(rechts, y),
        schwarz);
    final w = Path()..moveTo(links, y + 4);
    const n = 4;
    final b = (rechts - links) / n;
    for (var i = 0; i < n; i++) {
      w.relativeQuadraticBezierTo(b / 4, -5, b / 2, 0);
      w.relativeQuadraticBezierTo(b / 4, 5, b / 2, 0);
    }
    c.drawPath(w, schwarz);
  }

  void boden() => strich(22, 66, 90, 66);
  void decke() => strich(22, 8, 90, 8);

  /// Stuhl von der Seite und jemand darauf.
  void sitz() {
    strich(44, 24, 44, 66); // Lehne und Hinterbein
    strich(44, 48, 68, 48); // Sitz
    strich(68, 48, 68, 66);
    c.drawCircle(const Offset(53, 18), 6, schwarz);
    c.drawPath(
        Path()
          ..moveTo(52, 25)
          ..lineTo(52, 44)
          ..lineTo(74, 44)
          ..lineTo(74, 62),
        schwarz);
  }

  /// Glühbirne: Kreis und Fassung.
  void lampe() {
    c.drawCircle(const Offset(56, 34), 14, schwarz);
    kasten(const Rect.fromLTWH(50, 48, 12, 12));
  }

  /// Boden eines Raums, der nach hinten schmaler wird.
  void raum() => c.drawPath(
      Path()
        ..moveTo(42, 12)
        ..lineTo(70, 12)
        ..lineTo(98, 66)
        ..lineTo(14, 66)
        ..close(),
      schwarz);

  /// Ein Bild an einem Nagel.
  void haengt() {
    c.drawPath(
        Path()
          ..moveTo(42, 32)
          ..lineTo(56, 9)
          ..lineTo(70, 32),
        schwarz);
    kasten(const Rect.fromLTWH(38, 32, 36, 26));
  }

  /// Ein Schlüssel im Schloss.
  void steckt(double x) {
    kasten(const Rect.fromLTWH(60, 18, 34, 40));
    strich(x, 38, x + 30, 38);
    c.drawCircle(Offset(x - 7, 38), 7, schwarz);
  }
}

/// Zeitstrahl, Satzfelder, Vergleich.
extension on _Stift {
  /// Senkrechte Grenze auf der Zeitlinie.
  void grenze(double x, [double y = 38]) => c.drawLine(Offset(x, y - 10),
      Offset(x, y + 10), schwarz..strokeWidth = 4);

  /// Blasse Zeitlinie; [jetzt] = Strich für «jetzt».
  void zeit({double? jetzt, double y = 38}) {
    c.drawLine(Offset(6, y), Offset(106, y), schwarz..strokeWidth = 1);
    if (jetzt != null) grenze(jetzt, y);
  }

  void dauer(double x1, double x2, [double y = 38]) =>
      c.drawLine(Offset(x1, y), Offset(x2, y), farbig..strokeWidth = 5);

  void kreis(double x, double y, double r) =>
      c.drawCircle(Offset(x, y), r, schwarz);

  void kreuz(double x, double y, [double r = 9]) {
    c.drawLine(Offset(x - r, y - r), Offset(x + r, y + r), farbig);
    c.drawLine(Offset(x - r, y + r), Offset(x + r, y - r), farbig);
  }

  /// Ein Satz als Felder: `.` Feld · `V` Verb(teil) · `o` Konnektor ·
  /// Leerzeichen = Lücke. Gibt die Mitten der Verbfelder zurück.
  List<double> satz(String felder, {double y = 38}) {
    const h = 18.0, abstand = 3.0, luecke = 5.0;
    final n = felder.replaceAll(' ', '').length;
    final l = felder.length - n;
    final b = math.min(
        22.0, (106 - (n - 1) * abstand - l * luecke) / n);
    var x = (112 - (n * b + (n - 1) * abstand + l * luecke)) / 2;
    final verben = <double>[];
    for (final f in felder.split('')) {
      if (f == ' ') {
        x += luecke;
        continue;
      }
      final r = Rect.fromLTWH(x, y - h / 2, b, h);
      switch (f) {
        case 'V':
          c.drawRect(r, Paint()..color = akzent);
          verben.add(r.center.dx);
        case 'o':
          c.drawCircle(r.center, math.min(b, h) / 2, farbig);
        default:
          kasten(r);
      }
      x += b + abstand;
    }
    return verben;
  }

  /// Klammer über zwei Verbteilen.
  void klammer(List<double> x, {double y = 38}) => c.drawPath(
      Path()
        ..moveTo(x.first, y - 13)
        ..lineTo(x.first, y - 21)
        ..lineTo(x.last, y - 21)
        ..lineTo(x.last, y - 13),
      farbig);

  void balken(double x, double hoehe, {bool voll = false}) {
    final r = Rect.fromLTWH(x, 66 - hoehe, 16, hoehe);
    voll ? c.drawRect(r, Paint()..color = akzent) : kasten(r);
  }
}

// ── Die Bilder ───────────────────────────────────────────────────────────────

final Map<String, _Zeichner> _bilder = {
  // Wo? und Wohin? als Zeichen
  'ort': (s) {
    s.c.drawCircle(const Offset(56, 38), 20, s.schwarz);
    s.punkt(56, 38);
  },
  'ziel': (s) {
    s.pfeil(24, 48, 76, 44, ueber: const Offset(54, 2));
    s.punkt(80, 56);
  },

  // Wo?
  'wo_in': (s) {
    s.kasten(_q(56, 38));
    s.wort('in', 56, 38);
  },
  'wo_an': (s) {
    s.kasten(_q(46, 38));
    s.wort('an', 63, 38, links: true);
  },
  'wo_auf': (s) {
    s.kasten(_q(56, 48));
    s.wort('auf', 56, 25);
  },
  'wo_ueber': (s) {
    s.kasten(_q(56, 56));
    s.wort('über', 56, 16);
  },
  'wo_unter': (s) {
    s.kasten(_q(56, 20));
    s.wort('unter', 56, 60);
  },
  'wo_vor': (s) => _vor(s, 56, 38),
  'wo_hinter': (s) => _hinter(s, 56, 38),
  'wo_neben': (s) {
    s.kasten(_q(32, 38));
    s.wort('neben', 58, 38, links: true);
  },
  'wo_zwischen': (s) => _zwischen(s, 38),

  // Wohin?
  'wohin_in': (s) {
    s.kastenOhneOben(_q(56, 54));
    s.wort('in', 32, 16);
    s.pfeil(42, 18, 56, 52, ueber: const Offset(56, 18));
  },
  'wohin_an': (s) {
    s.kasten(_q(32, 38));
    s.pfeil(76, 38, 52, 38);
    s.wort('an', 82, 38, links: true);
  },
  'wohin_auf': (s) {
    s.kasten(_q(56, 56));
    s.wort('auf', 56, 33);
    s.pfeil(26, 6, 42, 24);
  },
  'wohin_ueber': (s) {
    s.kasten(_q(50, 56));
    s.wort('über', 50, 14);
    s.pfeil(90, 58, 70, 24);
  },
  'wohin_unter': (s) {
    s.kasten(_q(50, 20));
    s.wort('unter', 50, 62);
    s.pfeil(90, 18, 73, 52);
  },
  'wohin_vor': (s) {
    _vor(s, 62, 34);
    s.pfeil(24, 26, 44, 50, ueber: const Offset(24, 50));
  },
  'wohin_hinter': (s) {
    _hinter(s, 50, 34);
    s.pfeil(60, 66, 82, 40, ueber: const Offset(84, 66));
  },
  'wohin_neben': (s) {
    s.kasten(_q(30, 28));
    s.wort('neben', 60, 32, links: true);
    s.pfeil(30, 62, 74, 46, ueber: const Offset(68, 66));
  },
  'wohin_zwischen': (s) {
    _zwischen(s, 52);
    s.pfeil(56, 8, 56, 38);
  },

  // Bewegung an einem Ort oder zu einem Ort
  'bewegung_drin': (s) {
    s.kasten(const Rect.fromLTWH(20, 10, 72, 56));
    s.pfeil(32, 50, 78, 28, ueber: const Offset(52, 6));
  },
  'bewegung_hinein': (s) {
    s.kasten(const Rect.fromLTWH(48, 10, 56, 56));
    s.pfeil(8, 38, 76, 38);
  },

  // am, im, auf dem Wasser
  'wasser_am': (s) {
    s.wasser(50, 106, 34);
    s.wort('am', 30, 48);
  },
  'wasser_im': (s) {
    s.wasser(24, 88, 28);
    s.wort('im', 56, 46);
  },
  'wasser_auf': (s) {
    s.wasser(24, 88, 34);
    s.wort('auf', 56, 24);
  },

  // Positionsverben: so ist es — so kommt es hin
  'stehen': (s) {
    s.boden();
    s.kasten(const Rect.fromLTWH(46, 24, 20, 41));
  },
  'stellen': (s) {
    s.boden();
    s.kasten(const Rect.fromLTWH(46, 28, 20, 37));
    s.pfeil(56, 2, 56, 20);
  },
  'liegen': (s) {
    s.boden();
    s.kasten(const Rect.fromLTWH(34, 49, 44, 16));
  },
  'legen': (s) {
    s.boden();
    s.kasten(const Rect.fromLTWH(34, 49, 44, 16));
    s.pfeil(56, 12, 56, 38);
  },
  'sitzen': (s) => s.sitz(),
  'setzen': (s) {
    s.sitz();
    s.pfeil(92, 10, 68, 36, ueber: const Offset(72, 10));
  },
  'haengen': (s) {
    s.decke();
    s.haengt();
  },
  'haengen_wohin': (s) {
    s.decke();
    s.haengt();
    s.pfeil(90, 60, 90, 22);
  },
  'stecken': (s) => s.steckt(50),
  'stecken_wohin': (s) {
    s.steckt(24);
    s.pfeil(24, 58, 52, 58);
  },

  // Zeit: Anfang, Ende, Dauer
  'zeit_bis': (s) {
    s.pfeil(14, 38, 72, 38);
    s.grenze(80);
  },
  'zeit_ab': (s) {
    s.grenze(28);
    s.pfeil(34, 38, 96, 38);
  },
  'zeit_seit': (s) {
    s.zeit(jetzt: 84);
    s.dauer(28, 78);
    s.punkt(26, 38, 6);
  },
  'zeit_von_bis': (s) {
    s.grenze(24);
    s.dauer(30, 82);
    s.grenze(88);
  },
  'zeit_zwischen': (s) {
    s.pfeil(6, 38, 26, 38);
    s.grenze(34);
    s.grenze(78);
    s.pfeil(106, 38, 86, 38);
    s.punkt(56, 38, 5);
  },
  'zeit_vor': (s) {
    s.zeit(jetzt: 74);
    s.dauer(22, 64);
  },
  'zeit_nach': (s) {
    s.zeit(jetzt: 38);
    s.dauer(48, 90);
  },
  'zeit_vor_jetzt': (s) {
    s.zeit(jetzt: 78, y: 50);
    s.pfeil(74, 36, 36, 42, ueber: const Offset(54, 10));
    s.punkt(32, 50, 5);
  },
  'zeit_in': (s) {
    s.zeit(jetzt: 34, y: 50);
    s.pfeil(38, 36, 76, 42, ueber: const Offset(58, 10));
    s.punkt(80, 50, 5);
  },
  'zeit_punkt': (s) {
    s.zeit();
    s.punkt(56, 38, 6);
  },
  'zeit_gleichzeitig': (s) {
    s.strich(20, 30, 92, 30);
    s.dauer(20, 92, 46);
  },
  'zeit_mittendrin': (s) {
    s.strich(14, 30, 98, 30);
    s.punkt(56, 46, 6);
  },
  'zeit_gleich_danach': (s) {
    s.strich(12, 38, 52, 38);
    s.grenze(56);
    s.pfeil(62, 38, 98, 38);
  },
  'zeit_stufen': (s) {
    s.c.drawPath(
        Path()
          ..moveTo(10, 60)
          ..lineTo(54, 60)
          ..lineTo(54, 38)
          ..lineTo(100, 38),
        s.schwarz);
    s.wort('1', 32, 48);
    s.wort('2', 78, 26);
  },
  'zeit_jetzt': (s) {
    s.zeit(jetzt: 56);
    s.c.drawCircle(const Offset(56, 38), 8, s.farbig);
  },
  'zeit_frueher': (s) {
    s.zeit(jetzt: 78);
    s.punkt(32, 38, 6);
  },
  'zeit_spaeter': (s) {
    s.zeit(jetzt: 34);
    s.punkt(80, 38, 6);
  },
  'zeit_fertig_bis': (s) {
    s.zeit(jetzt: 24);
    s.punkt(64, 38, 6);
    s.grenze(88);
  },

  // Präpositionen mit Dativ
  'aus': (s) {
    s.kastenOhneOben(_q(40, 52));
    s.pfeil(40, 52, 74, 20, ueber: const Offset(42, 12));
    s.wort('aus', 82, 38, links: true);
  },
  'von': (s) {
    s.kasten(_q(24, 38));
    s.pfeil(44, 48, 100, 48);
    s.wort('von', 72, 30);
  },
  'bei': (s) {
    s.kasten(_q(38, 38));
    s.punkt(62, 47, 5);
    s.wort('bei', 74, 30, links: true);
  },
  'mit': (s) {
    s.kreis(26, 38, 11);
    s.kreis(86, 38, 11);
    s.strich(37, 38, 40, 38);
    s.strich(72, 38, 75, 38);
    s.wort('mit', 56, 38);
  },
  'nach': (s) {
    s.pfeil(8, 48, 66, 48);
    s.wort('nach', 36, 30);
    s.kreis(90, 42, 16);
    s.punkt(90, 42, 3);
  },
  'zu': (s) {
    s.pfeil(8, 48, 70, 48);
    s.wort('zu', 38, 30);
    s.kasten(_q(92, 42));
  },

  // Präpositionen mit Akkusativ
  'durch': (s) {
    s.kasten(_q(56, 44));
    s.pfeil(12, 44, 98, 44);
    s.wort('durch', 56, 14);
  },
  'um': (s) {
    s.kasten(_q(56, 40, 22));
    s.c.drawArc(Rect.fromCircle(center: const Offset(56, 40), radius: 27),
        -1.0, 5.2, false, s.farbig);
    s.pfeil(36, 22, 42, 17);
    s.wort('um', 98, 14);
  },
  'gegen': (s) {
    s.pfeil(8, 48, 70, 48);
    s.wort('gegen', 40, 28);
    s.c.drawLine(const Offset(80, 14), const Offset(80, 66),
        s.schwarz..strokeWidth = 5);
  },
  'ohne': (s) {
    s.kreis(26, 46, 11);
    s.kreis(84, 46, 11);
    s.kreuz(84, 46, 13);
    s.wort('ohne', 56, 18);
  },
  'entlang': (s) {
    s.strich(8, 32, 104, 32);
    s.strich(8, 20, 104, 20);
    s.pfeil(12, 44, 96, 44);
    s.wort('entlang', 56, 62);
  },
  'gegenueber': (s) {
    s.kasten(_q(20, 38, 24));
    s.kasten(_q(92, 38, 24));
    s.pfeil(56, 38, 40, 38);
    s.pfeil(56, 38, 72, 38);
  },
  'vorbei': (s) {
    s.kasten(_q(56, 28));
    s.pfeil(10, 58, 98, 58);
  },
  'innerhalb': (s) {
    s.kreis(56, 38, 24);
    s.punkt(56, 38, 5);
  },
  'ausserhalb': (s) {
    s.kreis(42, 38, 24);
    s.punkt(86, 38, 5);
  },

  // hin, her, rein, raus, rauf, runter — der Punkt bin ich
  'hin': (s) {
    s.punkt(24, 38, 6);
    s.pfeil(36, 38, 94, 38);
  },
  'her': (s) {
    s.punkt(24, 38, 6);
    s.pfeil(94, 38, 40, 38);
  },
  'rein': (s) {
    s.kasten(const Rect.fromLTWH(50, 12, 52, 52));
    s.punkt(76, 38, 6);
    s.pfeil(8, 38, 62, 38);
  },
  'raus': (s) {
    s.kasten(const Rect.fromLTWH(10, 12, 52, 52));
    s.pfeil(36, 38, 100, 38);
  },
  'oben': (s) {
    s.strich(24, 38, 88, 38);
    s.punkt(56, 20, 6);
  },
  'unten': (s) {
    s.strich(24, 38, 88, 38);
    s.punkt(56, 56, 6);
  },
  'nach_oben': (s) {
    s.strich(20, 66, 92, 66);
    s.pfeil(56, 60, 56, 12);
  },
  'nach_links': (s) {
    s.punkt(92, 38, 5);
    s.pfeil(82, 38, 22, 38);
  },
  'nach_unten': (s) {
    s.strich(20, 10, 92, 10);
    s.pfeil(56, 16, 56, 64);
  },
  'nach_rechts': (s) {
    s.punkt(20, 38, 5);
    s.pfeil(30, 38, 90, 38);
  },
  'links': (s) {
    s.strich(56, 10, 56, 66);
    s.punkt(32, 38, 6);
  },
  'rechts': (s) {
    s.strich(56, 10, 56, 66);
    s.punkt(80, 38, 6);
  },
  // Ein Raum von vorne gesehen: unten und breit = nah, oben und schmal = weit
  'vorne': (s) {
    s.raum();
    s.punkt(56, 54, 8);
  },
  'hinten': (s) {
    s.raum();
    s.punkt(56, 22, 4);
  },
  'nach_vorne': (s) {
    s.raum();
    s.pfeil(56, 18, 56, 58);
  },
  'nach_hinten': (s) {
    s.raum();
    s.pfeil(56, 60, 56, 20);
  },
  'ueberall': (s) {
    s.kasten(const Rect.fromLTWH(22, 8, 68, 60));
    for (final x in const [36.0, 56.0, 76.0]) {
      for (final y in const [22.0, 38.0, 54.0]) {
        s.punkt(x, y);
      }
    }
  },
  'irgendwo': (s) {
    s.kasten(const Rect.fromLTWH(22, 8, 68, 60));
    s.wort('?', 56, 38);
  },
  'nirgendwo': (s) {
    s.kasten(const Rect.fromLTWH(22, 8, 68, 60));
    s.kreuz(56, 38, 12);
  },

  // an, aus · auf, zu · da, weg: so ist es gerade
  'licht_an': (s) {
    s.lampe();
    s.punkt(56, 34, 13);
    for (var i = 0; i < 7; i++) {
      final w = math.pi * (.85 + i * 1.3 / 6);
      s.c.drawLine(Offset(56 + 20 * math.cos(w), 34 + 20 * math.sin(w)),
          Offset(56 + 28 * math.cos(w), 34 + 28 * math.sin(w)), s.farbig);
    }
  },
  'licht_aus': (s) => s.lampe(),
  'tuer_zu': (s) {
    s.boden();
    s.kasten(const Rect.fromLTWH(40, 12, 32, 54));
    s.punkt(65, 40, 3);
  },
  'tuer_auf': (s) {
    s.boden();
    s.kasten(const Rect.fromLTWH(40, 12, 32, 54));
    // Türblatt, nach vorne geöffnet
    s.c.drawPath(
        Path()
          ..moveTo(40, 12)
          ..lineTo(20, 20)
          ..lineTo(20, 74)
          ..lineTo(40, 66),
        s.schwarz);
    s.punkt(25, 47, 3);
  },
  'ist_da': (s) {
    s.kasten(_q(56, 38, 44));
    s.punkt(56, 38, 10);
  },
  'ist_weg': (s) {
    s.kasten(_q(38, 38, 44));
    s.pfeil(38, 38, 92, 38);
    s.punkt(102, 38, 6);
  },

  // Satzfelder: gefüllt = Verb, Kreis = Konnektor
  'satz_verb_1': (s) => s.satz('V...'),
  'satz_verb_2': (s) => s.satz('.V..'),
  'satz_klammer': (s) => s.klammer(s.satz('.V.V')),
  'satz_position_0': (s) => s.satz('.V. o .V.'),
  'satz_position_1': (s) => s.satz('.V. oV.'),
  'satz_nebensatz': (s) => s.satz('.V. o.V'),
  'satz_nebensatz_zuerst': (s) => s.satz('o.V V.'),

  // Vergleich
  'gleich_viel': (s) {
    s.balken(34, 36);
    s.balken(62, 36, voll: true);
    s.strich(24, 66, 88, 66);
  },
  'mehr': (s) {
    s.balken(34, 48, voll: true);
    s.balken(62, 26);
    s.strich(24, 66, 88, 66);
  },
  'weniger': (s) {
    s.balken(34, 26, voll: true);
    s.balken(62, 48);
    s.strich(24, 66, 88, 66);
  },
  'am_meisten': (s) {
    s.balken(22, 20);
    s.balken(48, 34);
    s.balken(74, 54, voll: true);
    s.strich(14, 66, 98, 66);
  },
  'je_desto': (s) {
    s.pfeil(16, 60, 46, 20);
    s.pfeil(66, 60, 96, 20);
  },

  // sich oder jemand anderes
  'selbst': (s) {
    s.punkt(56, 52, 7);
    s.c.drawPath(
        Path()
          ..moveTo(47, 46)
          ..cubicTo(22, 8, 90, 8, 68, 42),
        s.farbig);
    s.pfeil(71, 36, 66, 45);
  },
  'andere_person': (s) {
    s.punkt(24, 38, 7);
    s.pfeil(38, 38, 72, 38);
    s.kreis(88, 38, 8);
  },
  'gegenseitig': (s) {
    s.punkt(22, 38, 7);
    s.punkt(90, 38, 7);
    s.pfeil(32, 28, 80, 30, ueber: const Offset(56, 10));
    s.pfeil(80, 48, 32, 46, ueber: const Offset(56, 66));
  },

  // Zweiteilige Konnektoren
  'beides': (s) {
    s.punkt(28, 38, 12);
    s.wort('+', 56, 38);
    s.punkt(84, 38, 12);
  },
  'beides_nicht': (s) {
    s.kreis(28, 38, 12);
    s.kreuz(28, 38, 14);
    s.kreis(84, 38, 12);
    s.kreuz(84, 38, 14);
  },
  'eins_von_zwei': (s) {
    s.punkt(28, 38, 12);
    s.wort('/', 56, 38);
    s.kreis(84, 38, 12);
  },
  'plus_minus': (s) {
    s.kreis(28, 38, 14);
    s.strich(21, 38, 35, 38);
    s.kreis(84, 38, 14);
    s.wort('+', 84, 38);
  },
};
