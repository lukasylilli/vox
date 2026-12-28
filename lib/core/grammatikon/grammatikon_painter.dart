// FILE: lib/core/grammatikon/grammatikon_painter.dart
// PURPOSE: Zeichnet das Grammatikon-Symbol (فاز V, Stufe ۱ — V.icon aus dem PLAN).
//          Liest NUR aus GrammatikonSpec (Geometrie/Farben) + GrammatikonDescriptor
//          (vom Resolver). Verwendung überall:
//              WortSymbol(card: karte, size: 24)
//              WortSymbol(card: karte, kasus: 'dativ', size: 36)  // flektiert
//          Design ändern = nur GrammatikonSpec/Resolver, alle Wort-JSONs bleiben.
//          (Port von WortSymbol.js — react-native-svg → Flutter CustomPainter.)
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'grammatikon_resolver.dart';
import 'grammatikon_spec.dart';

/// Fertiges Widget: rendert das grammatische Symbol automatisch aus der Karte.
class WortSymbol extends StatelessWidget {
  final Map<String, dynamic> card;
  final double size;
  final String kasus;
  final String numerus;
  final String? genus;
  final String? form;
  final bool attributiv;

  const WortSymbol({
    super.key,
    required this.card,
    this.size = 24,
    this.kasus = 'nominativ',
    this.numerus = 'singular',
    this.genus,
    this.form,
    this.attributiv = false,
  });

  @override
  Widget build(BuildContext context) {
    final descriptor = GrammatikonResolver.resolve(
      card,
      GrammatikonContext(
        kasus: kasus,
        numerus: numerus,
        genus: genus,
        form: form,
        attributiv: attributiv,
      ),
    );
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: GrammatikonPainter(descriptor)),
    );
  }
}

/// Zeichnet ein Grammatikon-Symbol direkt aus einem Descriptor — für den
/// Katalog (grammatikon_katalog.dart), die Anleitung und Grammatikseiten.
class GrammatikonFormSymbol extends StatelessWidget {
  final GrammatikonDescriptor descriptor;
  final double size;

  const GrammatikonFormSymbol(this.descriptor, {super.key, this.size = 18});

  @override
  Widget build(BuildContext context) => SizedBox(
        width: size,
        height: size,
        child: CustomPaint(painter: GrammatikonPainter(descriptor)),
      );
}

class GrammatikonPainter extends CustomPainter {
  final GrammatikonDescriptor d;
  const GrammatikonPainter(this.d);

  static const double _vb = GrammatikonSpec.viewBox; // 100
  static const double _c = _vb / 2; // Mittelpunkt 50
  static const Color _schwarz = GrammatikonSpec.kontur;
  static const Color _weiss = GrammatikonSpec.weiss;

  @override
  void paint(Canvas canvas, Size size) {
    if (d.shape == GrammatikonDescriptor.keinSymbol) return;
    canvas.save();
    canvas.scale(size.width / _vb, size.height / _vb);
    _zeichneKachel(canvas);
    const rest = _vb * (1 - GrammatikonSpec.symbolAnteil) / 2;
    canvas.translate(rest, rest);
    canvas.scale(GrammatikonSpec.symbolAnteil);
    switch (d.shape) {
      case 'kapsel':
        _zeichneKapsel(canvas);
      case 'linie_mitte': // gleichwertige Sätze
        _zeichneLinie(canvas, const [50], 18, 82);
      case 'linie_ende': // Verb ans Ende
        _zeichneLinie(canvas, const [70], 18, 81);
      case 'linie_doppel': // zweiteilig
        _zeichneLinie(canvas, const [32, 68], 8, 92);
      case 'kreis_mit_linie':
        _rand(canvas, _kreis(24, x: 38), GrammatikonSpec.rahmenNormal);
        canvas.drawLine(const Offset(62, _c), const Offset(94, _c),
            _strich(GrammatikonSpec.linienBreite));
      case 'stern':
        _zeichneStern(canvas);
      default:
        d.color == GrammatikonSpec.verb
            ? _zeichneVerb(canvas)
            : _zeichneGrundform(canvas);
    }
    canvas.restore();
  }

  void _zeichneKachel(Canvas canvas) {
    const b = GrammatikonSpec.kachelRandBreite;
    final kachel = RRect.fromRectAndRadius(
        const Rect.fromLTRB(b / 2, b / 2, _vb - b / 2, _vb - b / 2),
        const Radius.circular(GrammatikonSpec.kachelRadius));
    canvas.drawRRect(kachel, Paint()..color = _weiss);
    canvas.drawRRect(
        kachel,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = b
          ..color = GrammatikonSpec.kachelRand);
  }

  // ── Werkzeug ───────────────────────────────────────────────────
  Paint _strich(double breite, [Color farbe = _schwarz]) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = breite
    ..color = farbe;

  void _flaeche(Canvas canvas, Path path, Color farbe) =>
      canvas.drawPath(path, Paint()..color = farbe);

  void _rand(Canvas canvas, Path path, double breite,
          [Color farbe = _schwarz]) =>
      canvas.drawPath(path, _strich(breite, farbe));

  Path _kreis(double r, {double x = _c, double y = _c}) =>
      Path()..addOval(Rect.fromCircle(center: Offset(x, y), radius: r));

  /// Grundform um ([x], 50) mit halber Seite [r]: Form = Kasus.
  Path _form(String shape, double r, {double x = _c}) {
    const y = _c;
    switch (shape) {
      case 'raute':
        final q = r * 1.3;
        return Path()
          ..moveTo(x, y - q)
          ..lineTo(x + q, y)
          ..lineTo(x, y + q)
          ..lineTo(x - q, y)
          ..close();
      case 'dreieck_links':
        final h = r * 1.1;
        return Path()
          ..moveTo(x - h, y)
          ..lineTo(x + r, y - h)
          ..lineTo(x + r, y + h)
          ..close();
      case 'ellipse': // Auge mit zwei Spitzen
        final w = r * 1.4, k = r * 0.6, h = r * 1.15;
        return Path()
          ..moveTo(x - w, y)
          ..cubicTo(x - k, y - h, x + k, y - h, x + w, y)
          ..cubicTo(x + k, y + h, x - k, y + h, x - w, y)
          ..close();
      case 'kreis':
        return _kreis(r, x: x);
      default:
        return Path()
          ..addRect(Rect.fromCircle(center: Offset(x, y), radius: r));
    }
  }

  /// Schwarze Partizip-Streifen: senkrecht = I, schräg = II.
  void _streifen(Canvas canvas, Path form, double r,
      {double x = _c, double abstand = 0.55, int seiten = 1}) {
    canvas.save();
    canvas.clipPath(form);
    canvas.translate(x, _c);
    if (d.fuellung.startsWith('streifen_diagonal')) canvas.rotate(-math.pi / 4);
    for (var i = -seiten; i <= seiten; i++) {
      canvas.drawLine(Offset(i * r * abstand, -_vb),
          Offset(i * r * abstand, _vb), _strich(GrammatikonSpec.streifenBreite));
    }
    canvas.restore();
  }

  // ── Nomen, Artikel, Adjektiv, Pronomen, Zahl, Adverb ───────────
  double get _radius {
    if (d.shape == 'kreis') return GrammatikonSpec.adverbRadius;
    if (d.fuellung == 'wuerfel') return GrammatikonSpec.zahlRadius;
    return switch (d.groesse) {
      'klein' => GrammatikonSpec.artikelRadius,
      'mittel' => GrammatikonSpec.adjektivRadius,
      _ => GrammatikonSpec.nomenRadius,
    };
  }

  void _zeichneGrundform(Canvas canvas) {
    final r = _radius;
    final form = _form(d.shape, r);
    final rand = GrammatikonSpec.rahmenBreite(d.rahmen);
    switch (d.fuellung) {
      case 'voll':
        _flaeche(canvas, form, d.color);
      case 'voll_rand':
        _flaeche(canvas, form, d.color);
        _rand(canvas, form, rand);
      case 'halb_unten':
        canvas.save();
        canvas.clipPath(form);
        canvas.drawRect(const Rect.fromLTRB(0, _c, _vb, _vb),
            Paint()..color = d.color);
        canvas.restore();
        _rand(canvas, form, rand);
      case 'endung':
        _zeichneEndung(canvas, form, r);
        _rand(canvas, form, rand);
      case 'streifen_vertikal_endung':
      case 'streifen_diagonal_endung':
        _streifen(canvas, form, r, x: _c - r * 0.35, abstand: 0.42, seiten: 2);
        _zeichneEndung(canvas, form, r);
        _rand(canvas, form, rand);
      case 'streifen_vertikal':
      case 'streifen_diagonal':
        if (d.color != _schwarz) _flaeche(canvas, form, d.color);
        _streifen(canvas, form, r);
        _rand(canvas, form, rand);
      case 'doppel_hohl':
      case 'doppel_voll':
      case 'doppel_innen':
        final innen = _form(d.shape, GrammatikonSpec.doppelRadius,
            x: d.shape == 'dreieck_links' ? _c + 3 : _c);
        if (d.fuellung == 'doppel_voll') _flaeche(canvas, form, d.color);
        if (d.fuellung == 'doppel_innen') _flaeche(canvas, innen, d.color);
        _rand(canvas, form, rand);
        _rand(canvas, innen, rand);
      case 'verb_innen': // Verb als Nomen: grauer Verb-Kreis im Nomen
        _flaeche(canvas, form, d.color);
        final verb = _kreis(r / 2, x: d.shape == 'dreieck_links' ? _c + 6 : _c);
        _flaeche(canvas, verb, GrammatikonSpec.verb);
        _rand(canvas, verb, GrammatikonSpec.rahmenNormal, _weiss);
      case 'wuerfel':
        _rand(canvas, form, rand);
        for (final p in const [-15.0, 0.0, 15.0]) {
          canvas.drawCircle(
              Offset(_c + p, _c + p), 5.5, Paint()..color = _schwarz);
        }
      default: // hohl
        _rand(canvas, form, rand);
    }
  }

  /// Rechtes Stück farbig = die Endung: nur sie zeigt das Genus.
  void _zeichneEndung(Canvas canvas, Path form, double r) {
    final x = _c +
        r *
            switch (d.shape) {
              'raute' => 0.25,
              'dreieck_links' => 0.35,
              'ellipse' => 0.4,
              _ => 0.3,
            };
    canvas.save();
    canvas.clipPath(form);
    canvas.drawRect(Rect.fromLTRB(x, 0, _vb, _vb), Paint()..color = d.color);
    canvas.drawLine(Offset(x, 0), Offset(x, _vb), _strich(3));
    canvas.restore();
  }

  // ── Verb ───────────────────────────────────────────────────────
  /// Umriss des Verbs: glatt, sechs Wellen, oder nur rechts Wellen.
  Path _verbUmriss(double r, {double x = _c, String? shape}) {
    final s = shape ?? d.shape;
    if (s == 'kreis') return _kreis(r, x: x);
    final path = Path();
    for (var grad = 0; grad <= 360; grad += 3) {
      final a = grad * math.pi / 180;
      // Bei ±105° ist die Welle null: dort geht sie glatt in den Kreis über.
      final welle = s == 'blob_wellig' || grad <= 105 || grad >= 255;
      final rr = r * (1 + (welle ? 0.18 * math.cos(6 * a) : 0));
      final p = Offset(x + rr * math.cos(a), _c + rr * math.sin(a));
      grad == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    return path..close();
  }

  void _zeichneVerb(Canvas canvas) {
    const r = GrammatikonSpec.verbRadius;
    switch (d.innen) {
      case 'praefix_aussen': // trennbar: das Präfix liegt außen, mit Lücke
        _flaeche(canvas, _kreis(18, x: 24), d.color);
        _flaeche(canvas, _verbUmriss(r + 5, x: 60), _weiss);
        _flaeche(canvas, _verbUmriss(r, x: 60), d.color);
        return;
      case 'praefix_innen': // untrennbar: das Präfix liegt innen
        _flaeche(canvas, _verbUmriss(r), d.color);
        _rand(canvas, _kreis(14, x: 37), 4, _weiss);
        return;
      case 'praefix_beides': // beides möglich: das Präfix liegt am Rand
        _flaeche(canvas, _verbUmriss(r, x: 58), d.color);
        _flaeche(canvas, _kreis(16, x: 28), d.color);
        _rand(canvas, _kreis(16, x: 28), 4, _weiss);
        return;
    }
    if (d.fuellung == 'leer') {
      _rand(canvas, _verbUmriss(r - 1), GrammatikonSpec.hilfsverbRand, d.color);
      return;
    }
    final umriss = _verbUmriss(r);
    _flaeche(canvas, umriss, d.color);
    if (d.fuellung == 'loch') _flaeche(canvas, _verbUmriss(14), _weiss);
    if (d.fuellung.startsWith('streifen')) _streifen(canvas, umriss, r);
    switch (d.marker) {
      case 'praesens':
        _zeichneZeiger(canvas, voll: true);
      case 'praeteritum':
        _zeichneZeiger(canvas, voll: true, zurueck: true);
      case 'konjunktiv1':
        _zeichneZeiger(canvas, voll: false);
      case 'konjunktiv2':
        _zeichneZeiger(canvas, voll: false, zurueck: true, anzahl: 2);
      case 'ausrufezeichen':
        final schwarz = Paint()..color = _schwarz;
        canvas.drawRect(const Rect.fromLTWH(45, 18, 10, 26), schwarz);
        canvas.drawCircle(const Offset(_c, 55), 6, schwarz);
    }
  }

  /// Zeiger wie an der Uhr: gerade = jetzt, [zurueck] = Vergangenheit;
  /// nicht [voll] = Konjunktiv (nicht wirklich).
  void _zeichneZeiger(Canvas canvas,
      {required bool voll, bool zurueck = false, int anzahl = 1}) {
    canvas.save();
    canvas.translate(_c, _c);
    if (zurueck) canvas.rotate(-math.pi / 4);
    for (var i = 0; i < anzahl; i++) {
      final x = (i - (anzahl - 1) / 2) * 16;
      final zeiger = Path()..addRect(Rect.fromLTWH(x - 6.5, -36, 13, 27));
      _flaeche(canvas, zeiger, voll ? _schwarz : _weiss);
      _rand(canvas, zeiger, 3);
    }
    canvas.restore();
  }

  // ── Präposition, Konnektor, Partikel ───────────────────────────
  void _zeichneKapsel(Canvas canvas) {
    final innen = d.innen;
    if (d.fuellung == 'voll_rand' && innen != null) {
      // Mit Artikel verschmolzen (aufs, zum): die farbige Kasusform schließt
      // die Kapsel rechts ab, so wie der Artikel das Wort abschließt.
      final ende = innen == 'dreieck_links' ? 88.0 : 72.0;
      canvas.drawPath(
          Path()
            ..moveTo(ende, 30)
            ..lineTo(28, 30)
            ..arcToPoint(const Offset(28, 70),
                radius: const Radius.circular(20), clockwise: false)
            ..lineTo(ende, 70),
          _strich(GrammatikonSpec.rahmenNormal));
      final form = _form(innen, 17.5, x: 71);
      _flaeche(canvas, form, d.color);
      _rand(canvas, form, GrammatikonSpec.rahmenNormal);
      return;
    }
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            const Rect.fromLTRB(8, 30, 92, 70), const Radius.circular(20)),
        _strich(GrammatikonSpec.rahmenNormal));
    if (innen == null) return;
    if (innen == 'beide') {
      // Wechselpräposition: zwei Richtungen (wo? wohin?).
      for (final (x, dx) in const [(30.0, -8.0), (70.0, 8.0)]) {
        canvas.drawPath(
            Path()
              ..moveTo(x, 40)
              ..lineTo(x + dx, _c)
              ..lineTo(x, 60),
            _strich(GrammatikonSpec.linienBreite));
      }
      return;
    }
    _rand(canvas, _form(innen, 11.5, x: 66), GrammatikonSpec.rahmenNormal);
  }

  void _zeichneLinie(
      Canvas canvas, List<double> mulden, double von, double bis) {
    const y = 44.0, r = 11.0;
    final path = Path()..moveTo(von, y);
    for (final x in mulden) {
      path
        ..lineTo(x - r, y)
        ..arcToPoint(Offset(x + r, y),
            radius: const Radius.circular(r), clockwise: false);
    }
    path.lineTo(bis, y);
    canvas.drawPath(path,
        _strich(GrammatikonSpec.linienBreite)..strokeCap = StrokeCap.round);
  }

  void _zeichneStern(Canvas canvas) {
    const r = 20.0;
    for (final a in const [math.pi / 2, math.pi / 6, -math.pi / 6]) {
      final v = Offset(r * math.cos(a), r * math.sin(a));
      canvas.drawLine(
          const Offset(_c, _c) - v, const Offset(_c, _c) + v, _strich(8));
    }
  }

  @override
  bool shouldRepaint(GrammatikonPainter old) => old.d != d;
}
