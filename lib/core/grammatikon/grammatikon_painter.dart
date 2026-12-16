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

/// Zeichnet ein Grammatikon-Symbol direkt aus einem Descriptor — für
/// Etiketten auf Grammatikseiten (siehe grammatikon_etiketten.dart).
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

  @override
  void paint(Canvas canvas, Size size) {
    if (d.shape == GrammatikonDescriptor.keinSymbol) return;
    canvas.scale(size.width / _vb, size.height / _vb);

    final konturPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = GrammatikonSpec.rahmenNormal
      ..strokeJoin = StrokeJoin.round
      ..color = GrammatikonSpec.kontur;

    switch (d.shape) {
      case 'kapsel':
        _zeichneKapsel(canvas, konturPaint);
        return;
      case 'blob_wellig':
        _zeichneBlob(canvas, wellig: true);
        _zeichneRing(canvas);
        return;
      case 'blob_halb': // gemischtes Verb: rechts wellig, links glatt
        _zeichneVerbUmriss(canvas, _blobPfad(zacken: 10, amplitude: 4, nurRechts: true));
        _zeichneRing(canvas);
        return;
      case 'blob_irregulaer': // ganz unregelmäßig (sein/haben/werden …)
        _zeichneVerbUmriss(canvas, _blobPfad(zacken: 10, amplitude: 4),
            randBreite: GrammatikonSpec.rahmenDick);
        _zeichneRing(canvas);
        return;
      // ── Nur Etiketten (Grammatikseiten), nie Wortsymbol ──
      case 'wechsel_kreis':
        _zeichneWechselKreis(canvas);
        return;
      case 'hilfsverb_sein':
      case 'hilfsverb_haben':
        _zeichneHilfsverb(canvas, sein: d.shape == 'hilfsverb_sein');
        return;
      case 'dativ_akkusativ':
        _zeichneDativAkkusativ(canvas);
        return;
      case 'kurve_u_doppel':
        _zeichneKurveUDoppel(canvas, konturPaint);
        return;
      case 'kurve_welle_punkt':
        _zeichneKurve(canvas, konturPaint, welle: true);
        canvas.drawCircle(const Offset(_c - 34, _c), 5, Paint()..color = GrammatikonSpec.kontur);
        return;
      case 'blob_zahnrad':
        _zeichneZahnrad(canvas);
        return;
      case 'doppel_kreis':
        _zeichneDoppel(canvas, blob: false);
        return;
      case 'doppel_blob':
        _zeichneDoppel(canvas, blob: true);
        return;
      case 'kurve_u':
        _zeichneKurve(canvas, konturPaint, welle: false);
        return;
      case 'kurve_welle':
        _zeichneKurve(canvas, konturPaint, welle: true);
        return;
      case 'kreis_mit_linie':
        _zeichneKreisMitLinie(canvas, konturPaint);
        return;
      case 'stern':
        _zeichneStern(canvas);
        return;
    }

    // Geschlossene Grundformen (quadrat/raute/dreieck_links/ellipse/kreis):
    final path = _grundformPfad(d.shape);
    _fuelle(canvas, path);
    if (d.shape == 'kreis') _zeichneRing(canvas); // untrennbar regelmäßig
    if (d.marker == 'ausrufezeichen') _zeichneAusrufezeichen(canvas);
  }

  // ── Geschlossene Grundformen ───────────────────────────────────
  Path _grundformPfad(String shape) {
    final path = Path();
    switch (shape) {
      case 'raute':
        // Raute = Quadrat um 45° gedreht: Ecken oben/rechts/unten/links.
        final r = GrammatikonSpec.quadratSeite / 2 * math.sqrt2;
        path
          ..moveTo(_c, _c - r)
          ..lineTo(_c + r, _c)
          ..lineTo(_c, _c + r)
          ..lineTo(_c - r, _c)
          ..close();
      case 'dreieck_links':
        final h = GrammatikonSpec.dreieckHoehe;
        final half = h / 2;
        path
          ..moveTo(_c - half, _c) // Spitze links
          ..lineTo(_c + half, _c - half)
          ..lineTo(_c + half, _c + half)
          ..close();
      case 'ellipse':
        path.addOval(Rect.fromCenter(
          center: const Offset(_c, _c),
          width: GrammatikonSpec.ellipseRx * 2,
          height: GrammatikonSpec.ellipseRy * 2,
        ));
      case 'kreis':
        path.addOval(Rect.fromCircle(
            center: const Offset(_c, _c), radius: GrammatikonSpec.kreisRadius));
      case 'quadrat':
      default:
        final s = GrammatikonSpec.quadratSeite;
        path.addRect(Rect.fromCenter(center: const Offset(_c, _c), width: s, height: s));
    }
    return path;
  }

  // ── Füllungen anwenden ─────────────────────────────────────────
  void _fuelle(Canvas canvas, Path path) {
    final fill = Paint()
      ..style = PaintingStyle.fill
      ..color = d.color;
    final kontur = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = GrammatikonSpec.rahmenNormal
      ..strokeJoin = StrokeJoin.round
      ..color = d.fuellung == 'voll' ? d.color : GrammatikonSpec.kontur;

    switch (d.fuellung) {
      case 'voll':
        canvas.drawPath(path, fill);
      case 'hohl':
        canvas.drawPath(path, kontur);
      case 'halb_unten':
        canvas.save();
        canvas.clipPath(path);
        canvas.drawRect(const Rect.fromLTRB(0, _c, _vb, _vb), fill);
        canvas.restore();
        canvas.drawPath(path, kontur..color = GrammatikonSpec.kontur);
      case 'streifen_vertikal':
        _streifen(canvas, path, diagonal: false);
      case 'streifen_diagonal':
        _streifen(canvas, path, diagonal: true);
      case 'doppel_voll':
        // Form-in-Form (Pronomen): äußere hohl, innere voll.
        canvas.drawPath(path, kontur..color = d.color);
        final inner = _skaliere(path, GrammatikonSpec.doppelInnenFaktor);
        canvas.drawPath(inner, fill);
      default:
        canvas.drawPath(path, fill);
    }
  }

  void _streifen(Canvas canvas, Path path, {required bool diagonal}) {
    canvas.save();
    canvas.clipPath(path);
    final p = Paint()
      ..color = d.color
      ..strokeWidth = GrammatikonSpec.streifenBreite
      ..style = PaintingStyle.stroke;
    if (diagonal) {
      canvas.translate(_c, _c);
      canvas.rotate(GrammatikonSpec.diagonalGrad * math.pi / 180);
      canvas.translate(-_c, -_c);
    }
    for (double x = -_vb; x < _vb * 2; x += GrammatikonSpec.streifenAbstand) {
      canvas.drawLine(Offset(x, -_vb), Offset(x, _vb * 2), p);
    }
    canvas.restore();
    // Kontur obendrauf.
    canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = GrammatikonSpec.rahmenNormal
          ..color = GrammatikonSpec.kontur);
  }

  Path _skaliere(Path path, double faktor) {
    final bounds = path.getBounds();
    final m = Matrix4.identity()
      ..translateByDouble(bounds.center.dx, bounds.center.dy, 0, 1)
      ..scaleByDouble(faktor, faktor, 1, 1)
      ..translateByDouble(-bounds.center.dx, -bounds.center.dy, 0, 1);
    return path.transform(m.storage);
  }

  // ── Sonderformen ───────────────────────────────────────────────
  void _zeichneKapsel(Canvas canvas, Paint kontur) {
    final rect = Rect.fromCenter(
      center: const Offset(_c, _c),
      width: GrammatikonSpec.kapselRx * 2,
      height: GrammatikonSpec.kapselRy * 2,
    );
    canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(GrammatikonSpec.kapselRy)), kontur);

    final innenFill = Paint()..color = GrammatikonSpec.kontur;
    const g = 14.0; // Innenform-Halbgröße
    switch (d.innen) {
      case 'raute':
        final p = Path()
          ..moveTo(_c, _c - g)
          ..lineTo(_c + g, _c)
          ..lineTo(_c, _c + g)
          ..lineTo(_c - g, _c)
          ..close();
        canvas.drawPath(p, innenFill);
      case 'ellipse':
        canvas.drawOval(
            Rect.fromCenter(center: const Offset(_c, _c), width: g * 2.4, height: g * 1.4),
            innenFill);
      case 'leer': // Konnektor-Etikett «Präposition»: nur die Kapsel
        break;
      case 'beide': // Wechselpräposition: senkrechte Trennlinie
        canvas.drawLine(const Offset(_c, _c - g), const Offset(_c, _c + g),
            Paint()..strokeWidth = 4..color = GrammatikonSpec.kontur);
      default: // dreieck_links (Dativ)
        final p = Path()
          ..moveTo(_c - g, _c)
          ..lineTo(_c + g, _c - g)
          ..lineTo(_c + g, _c + g)
          ..close();
        canvas.drawPath(p, innenFill);
    }
  }

  void _zeichneBlob(Canvas canvas, {required bool wellig}) {
    _zeichneVerbUmriss(
        canvas, _blobPfad(zacken: wellig ? 10 : 8, amplitude: wellig ? 4 : 3));
  }

  /// Füllt einen Verb-Umriss wie bisher [_zeichneBlob]; [randBreite] > 0
  /// zieht zusätzlich einen schwarzen Rand (irregulär = dicker Rand).
  void _zeichneVerbUmriss(Canvas canvas, Path path, {double randBreite = 0}) {
    final voll = d.fuellung != 'hohl';
    canvas.drawPath(
        path,
        Paint()
          ..style = voll ? PaintingStyle.fill : PaintingStyle.stroke
          ..strokeWidth = GrammatikonSpec.rahmenNormal
          ..color = voll ? d.color : GrammatikonSpec.kontur);
    if (d.fuellung == 'streifen_vertikal' || d.fuellung == 'streifen_diagonal') {
      _streifen(canvas, path, diagonal: d.fuellung == 'streifen_diagonal');
    }
    if (randBreite > 0) {
      canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = randBreite
            ..strokeJoin = StrokeJoin.round
            ..color = GrammatikonSpec.kontur);
    }
    if (d.marker == 'ausrufezeichen') _zeichneAusrufezeichen(canvas);
  }

  /// Innerer Ring eines Verbs ([GrammatikonDescriptor.innen]):
  /// 'ring_mitte' = trennbar (wie doppel_*), 'ring_rand' = untrennbar
  /// (Ring klebt innen am linken Rand: das Präfix ist fest verbunden).
  void _zeichneRing(Canvas canvas) {
    final innen = d.innen;
    if (innen != 'ring_mitte' && innen != 'ring_rand') return;
    const r = GrammatikonSpec.kreisRadius * GrammatikonSpec.doppelInnenFaktor;
    final mitte = innen == 'ring_rand'
        ? const Offset(_c - GrammatikonSpec.kreisRadius + r + GrammatikonSpec.ringRandAbstand, _c)
        : const Offset(_c, _c);
    canvas.drawCircle(
        mitte,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = GrammatikonSpec.rahmenNormal
          ..color = d.fuellung != 'hohl' ? GrammatikonSpec.weiss : GrammatikonSpec.kontur);
  }

  Path _blobPfad({required int zacken, required double amplitude, bool nurRechts = false}) {
    final r = GrammatikonSpec.kreisRadius;
    final path = Path();
    for (int i = 0; i <= 360; i += 6) {
      final rad = i * math.pi / 180;
      final wobble = nurRechts && math.cos(rad) <= 0
          ? 0.0
          : amplitude * math.sin(zacken * rad);
      final rr = r + wobble;
      final x = _c + rr * math.cos(rad);
      final y = _c + rr * math.sin(rad);
      i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
    }
    path.close();
    return path;
  }

  void _zeichneZahnrad(Canvas canvas) {
    // Modalverb: kreis mit Zahnrad-Kontur (6 Zähne).
    final path = _blobPfad(zacken: 6, amplitude: 6);
    canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = GrammatikonSpec.rahmenNormal
          ..color = GrammatikonSpec.kontur);
  }

  void _zeichneDoppel(Canvas canvas, {required bool blob}) {
    final outer = blob ? _blobPfad(zacken: 10, amplitude: 3) : _grundformPfad('kreis');
    final voll = d.fuellung != 'hohl';
    final aussen = Paint()
      ..style = voll ? PaintingStyle.fill : PaintingStyle.stroke
      ..strokeWidth = GrammatikonSpec.rahmenNormal
      ..color = voll ? d.color : GrammatikonSpec.kontur;
    canvas.drawPath(outer, aussen);
    // Innerer Kreis (Kontur), zeigt "zusammengesetzt/trennbar".
    canvas.drawCircle(
        const Offset(_c, _c),
        GrammatikonSpec.kreisRadius * GrammatikonSpec.doppelInnenFaktor,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = GrammatikonSpec.rahmenNormal
          ..color = voll ? GrammatikonSpec.weiss : GrammatikonSpec.kontur);
  }

  // ── Etiketten-Formen (nur Grammatikseiten) ─────────────────────
  void _zeichneWechselKreis(Canvas canvas) {
    // Wechselpräfix: Kreis, Ring links fest, rechts gestrichelt.
    canvas.drawCircle(const Offset(_c, _c), GrammatikonSpec.kreisRadius, Paint()..color = d.color);
    const r = GrammatikonSpec.kreisRadius * GrammatikonSpec.doppelInnenFaktor;
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = GrammatikonSpec.rahmenNormal
      ..color = GrammatikonSpec.weiss;
    final rect = Rect.fromCircle(center: const Offset(_c, _c), radius: r);
    canvas.drawArc(rect, math.pi / 2, math.pi, false, ring);
    const stuecke = 5;
    for (int i = 0; i < stuecke; i++) {
      final start = -math.pi / 2 + i * math.pi / stuecke;
      canvas.drawArc(rect, start, math.pi / stuecke / 2, false, ring);
    }
  }

  void _zeichneHilfsverb(Canvas canvas, {required bool sein}) {
    // Perfekt mit sein = Pfeil (Bewegung/Zustandswechsel), mit haben = Punkt.
    const r = GrammatikonSpec.kreisRadius;
    canvas.drawCircle(const Offset(_c, _c), r, Paint()..color = d.color);
    final weiss = Paint()..color = GrammatikonSpec.weiss;
    if (sein) {
      canvas.drawLine(const Offset(_c - 14, _c), const Offset(_c + 8, _c),
          Paint()
            ..strokeWidth = 4
            ..color = GrammatikonSpec.weiss);
      canvas.drawPath(
          Path()
            ..moveTo(_c + 15, _c)
            ..lineTo(_c + 3, _c - 9)
            ..lineTo(_c + 3, _c + 9)
            ..close(),
          weiss);
    } else {
      canvas.drawCircle(const Offset(_c, _c), r * 0.36, weiss);
    }
  }

  void _zeichneDativAkkusativ(Canvas canvas) {
    // Etikett «Dativ + Akkusativ»: kleines ◀ links, kleine ◆ rechts.
    final fill = Paint()..color = d.color;
    const g = 17.0;
    canvas.drawPath(
        Path()
          ..moveTo(_c - 2 * g - 2, _c)
          ..lineTo(_c - 4, _c - g)
          ..lineTo(_c - 4, _c + g)
          ..close(),
        fill);
    canvas.drawPath(
        Path()
          ..moveTo(_c + g + 4, _c - g)
          ..lineTo(_c + 2 * g + 4, _c)
          ..lineTo(_c + g + 4, _c + g)
          ..lineTo(_c + 4, _c)
          ..close(),
        fill);
  }

  void _zeichneKurveUDoppel(Canvas canvas, Paint kontur) {
    // Doppelkonnektor (entweder … oder): zwei kleine U nebeneinander.
    for (final dx in const [-18.0, 18.0]) {
      final path = Path()
        ..moveTo(_c + dx - 14, _c - 8)
        ..lineTo(_c + dx - 14, _c + 2)
        ..quadraticBezierTo(_c + dx - 14, _c + 14, _c + dx, _c + 14)
        ..quadraticBezierTo(_c + dx + 14, _c + 14, _c + dx + 14, _c + 2)
        ..lineTo(_c + dx + 14, _c - 8);
      canvas.drawPath(path, kontur..strokeWidth = 3);
    }
  }

  void _zeichneKurve(Canvas canvas, Paint kontur, {required bool welle}) {
    final path = Path()..moveTo(_c - 34, _c);
    if (welle) {
      path
        ..quadraticBezierTo(_c - 17, _c - 20, _c, _c)
        ..quadraticBezierTo(_c + 17, _c + 20, _c + 34, _c);
    } else {
      // offenes U
      path
        ..lineTo(_c - 34, _c + 16)
        ..quadraticBezierTo(_c - 34, _c + 28, _c, _c + 28)
        ..quadraticBezierTo(_c + 34, _c + 28, _c + 34, _c + 16)
        ..lineTo(_c + 34, _c);
    }
    canvas.drawPath(path, kontur..strokeWidth = 3);
  }

  void _zeichneKreisMitLinie(Canvas canvas, Paint kontur) {
    canvas.drawCircle(const Offset(_c, _c), GrammatikonSpec.kreisRadius, kontur);
    canvas.drawLine(const Offset(_c + GrammatikonSpec.kreisRadius, _c),
        const Offset(_vb - 4, _c), kontur);
  }

  void _zeichneStern(Canvas canvas) {
    final tp = TextPainter(
      text: TextSpan(
        text: '*',
        style: TextStyle(
            color: d.color, fontSize: 90, fontWeight: FontWeight.bold, height: 1),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(_c - tp.width / 2, _c - tp.height * 0.42));
  }

  void _zeichneAusrufezeichen(Canvas canvas) {
    final tp = TextPainter(
      text: const TextSpan(
        text: '!',
        style: TextStyle(
            color: GrammatikonSpec.weiss, fontSize: 42, fontWeight: FontWeight.bold, height: 1),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(_c - tp.width / 2, _c - tp.height / 2));
  }

  @override
  bool shouldRepaint(GrammatikonPainter old) =>
      old.d.shape != d.shape ||
      old.d.fuellung != d.fuellung ||
      old.d.color != d.color ||
      old.d.marker != d.marker ||
      old.d.innen != d.innen;
}
