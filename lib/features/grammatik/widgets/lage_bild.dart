// FILE: lib/features/grammatik/widgets/lage_bild.dart
// PURPOSE: Kleine Zeichnungen für Ort und Richtung (Lukas 2026-12-29,
//          docs/zukunft/BILDER.md): ein leeres Quadrat, das Wort steht dort,
//          wo die Sache ist; bei «Wohin?» führt ein Pfeil hin. Dazu die
//          Positionsverben. Die Daten nennen nur einen Code (`bild`), alles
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
};
