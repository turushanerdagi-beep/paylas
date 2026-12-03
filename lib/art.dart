import 'dart:math';

import 'package:flutter/material.dart';

/// Fotoğraf yokken şablonun arka planını çizer.
class ArtPainter extends CustomPainter {
  final String art;
  final Color a;
  final Color b;
  final int seed;

  const ArtPainter(this.art, this.a, this.b, this.seed);

  Paint _fill(Color c, [double alpha = 1]) => Paint()
    ..color = Color.fromRGBO(
        (c.r * 255).round(), (c.g * 255).round(), (c.b * 255).round(), alpha);

  Paint _stroke(double alpha, double width) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..color = Color.fromRGBO(255, 255, 255, alpha);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rect = Offset.zero & size;
    final diagonal = art == 'blocks' || art == 'rings' || art == 'burst';
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: diagonal ? Alignment.topLeft : Alignment.topCenter,
          end: diagonal ? Alignment.bottomRight : Alignment.bottomCenter,
          colors: [a, b],
        ).createShader(rect),
    );
    canvas.save();
    canvas.clipRect(rect);
    final r = Random(seed);
    const white = Colors.white;
    switch (art) {
      case 'sunrise':
        final c = Offset(w * 0.5, h * 0.6);
        canvas.drawCircle(c, w * 0.52, _fill(white, 0.08));
        canvas.drawCircle(c, w * 0.38, _fill(white, 0.10));
        canvas.drawCircle(c, w * 0.24, _fill(const Color(0xFFFFF1C9), 0.95));
        final hill1 = Path()
          ..moveTo(0, h * 0.68)
          ..quadraticBezierTo(w * 0.3, h * 0.58, w * 0.62, h * 0.67)
          ..quadraticBezierTo(w * 0.85, h * 0.73, w, h * 0.64)
          ..lineTo(w, h)
          ..lineTo(0, h)
          ..close();
        canvas.drawPath(hill1, _fill(b, 1));
        canvas.drawPath(hill1, _fill(Colors.black, 0.18));
        final hill2 = Path()
          ..moveTo(0, h * 0.78)
          ..quadraticBezierTo(w * 0.4, h * 0.68, w, h * 0.8)
          ..lineTo(w, h)
          ..lineTo(0, h)
          ..close();
        canvas.drawPath(hill2, _fill(Colors.black, 0.28));
        break;
      case 'waves':
        canvas.drawCircle(Offset(w * 0.76, h * 0.2), w * 0.11,
            _fill(const Color(0xFFFFF1C9), 0.9));
        canvas.drawCircle(Offset(w * 0.76, h * 0.2), w * 0.19, _fill(white, 0.10));
        for (var i = 0; i < 6; i++) {
          final y0 = h * (0.52 + 0.085 * i);
          final amp = h * 0.014;
          final phase = i * 1.3;
          final path = Path()..moveTo(0, y0);
          for (var x = 0.0; x <= w; x += w / 40) {
            path.lineTo(x, y0 + sin(x / w * 2 * pi * 1.6 + phase) * amp);
          }
          path
            ..lineTo(w, h)
            ..lineTo(0, h)
            ..close();
          canvas.drawPath(path, _fill(i.isEven ? white : b, 0.10 + 0.03 * i));
        }
        break;
      case 'night':
        for (var i = 0; i < 90; i++) {
          canvas.drawCircle(Offset(r.nextDouble() * w, r.nextDouble() * h * 0.8),
              w * (0.002 + r.nextDouble() * 0.005), _fill(white, 0.3 + r.nextDouble() * 0.6));
        }
        final m = Offset(w * 0.72, h * 0.18);
        canvas.drawCircle(m, w * 0.2, _fill(white, 0.06));
        final moon = Path.combine(
          PathOperation.difference,
          Path()..addOval(Rect.fromCircle(center: m, radius: w * 0.11)),
          Path()
            ..addOval(Rect.fromCircle(
                center: m + Offset(w * 0.05, -w * 0.02), radius: w * 0.1)),
        );
        canvas.drawPath(moon, _fill(const Color(0xFFFFF1C9), 0.95));
        break;
      case 'confetti':
        const palette = [
          Colors.white, Color(0xFFFFD166), Color(0xFFEF476F), Color(0xFF06D6A0), Color(0xFF7FC4E8),
        ];
        for (var i = 0; i < 80; i++) {
          final p = Offset(r.nextDouble() * w, (pow(r.nextDouble(), 1.6) * h).toDouble());
          final s = w * (0.012 + r.nextDouble() * 0.022);
          final paint = _fill(palette[r.nextInt(palette.length)], 0.9);
          if (r.nextBool()) {
            canvas.drawCircle(p, s * 0.5, paint);
          } else {
            canvas.save();
            canvas.translate(p.dx, p.dy);
            canvas.rotate(r.nextDouble() * pi);
            canvas.drawRRect(
                RRect.fromRectAndRadius(
                    Rect.fromCenter(center: Offset.zero, width: s * 1.8, height: s * 0.6),
                    Radius.circular(s * 0.2)),
                paint);
            canvas.restore();
          }
        }
        break;
      case 'geo':
        final s = w / 4;
        final pen = _stroke(0.16, w * 0.004);
        for (var y = 0.0; y < h + s; y += s) {
          for (var x = 0.0; x < w + s; x += s) {
            final c = Offset(x, y);
            final rr = s * 0.36;
            canvas.drawRect(Rect.fromCircle(center: c, radius: rr), pen);
            canvas.save();
            canvas.translate(c.dx, c.dy);
            canvas.rotate(pi / 4);
            canvas.drawRect(Rect.fromCircle(center: Offset.zero, radius: rr), pen);
            canvas.restore();
            canvas.drawCircle(c + Offset(s / 2, s / 2), s * 0.06, _fill(white, 0.18));
          }
        }
        break;
      case 'flag':
        final c = Offset(w * 0.4, h * 0.2);
        final crescent = Path.combine(
          PathOperation.difference,
          Path()..addOval(Rect.fromCircle(center: c, radius: w * 0.14)),
          Path()
            ..addOval(Rect.fromCircle(
                center: c + Offset(w * 0.035, 0), radius: w * 0.112)),
        );
        canvas.drawPath(crescent, _fill(white));
        final sc = c + Offset(w * 0.165, 0);
        final star = Path();
        for (var i = 0; i < 10; i++) {
          final rad = i.isEven ? w * 0.07 : w * 0.0268;
          final ang = pi + i * pi / 5;
          final p = sc + Offset(cos(ang) * rad, sin(ang) * rad);
          if (i == 0) {
            star.moveTo(p.dx, p.dy);
          } else {
            star.lineTo(p.dx, p.dy);
          }
        }
        star.close();
        canvas.drawPath(star, _fill(white));
        for (var i = 0; i < 3; i++) {
          final y0 = h * (0.5 + 0.16 * i);
          final path = Path()..moveTo(0, y0);
          path.quadraticBezierTo(w * 0.3, y0 - h * 0.07, w * 0.55, y0);
          path.quadraticBezierTo(w * 0.8, y0 + h * 0.07, w, y0 - h * 0.02);
          path
            ..lineTo(w, h)
            ..lineTo(0, h)
            ..close();
          canvas.drawPath(path, _fill(Colors.black, 0.07));
        }
        break;
      case 'rings':
        final c = Offset(w * 0.88, h * 0.1);
        for (var i = 1; i <= 7; i++) {
          canvas.drawCircle(c, w * 0.12 * i, _stroke(0.2 - i * 0.02, w * 0.005));
        }
        canvas.drawCircle(c, w * 0.07, _fill(white, 0.9));
        for (var y = 0; y < 5; y++) {
          for (var x = 0; x < 5; x++) {
            canvas.drawCircle(
                Offset(w * (0.08 + x * 0.045), h * 0.42 + w * y * 0.045),
                w * 0.006, _fill(white, 0.35));
          }
        }
        break;
      case 'blocks':
        canvas.drawPath(
            Path()
              ..moveTo(w, h * 0.12)
              ..lineTo(w, h)
              ..lineTo(w * 0.15, h)
              ..close(),
            _fill(Colors.black, 0.2));
        canvas.drawPath(
            Path()
              ..moveTo(w * 0.62, 0)
              ..lineTo(w * 0.8, 0)
              ..lineTo(0, h * 0.62)
              ..lineTo(0, h * 0.48)
              ..close(),
            _fill(white, 0.08));
        canvas.drawRect(
            Rect.fromLTWH(w * 0.74, h * 0.07, w * 0.16, w * 0.16),
            _stroke(0.5, w * 0.006));
        canvas.drawRect(
            Rect.fromLTWH(w * 0.7, h * 0.07 + w * 0.04, w * 0.16, w * 0.16),
            _fill(white, 0.14));
        break;
      case 'burst':
        final c = Offset(w * 0.5, h * 0.38);
        final len = h * 1.2;
        for (var i = 0; i < 28; i += 2) {
          final a0 = i * pi / 14;
          final a1 = (i + 1) * pi / 14;
          canvas.drawPath(
              Path()
                ..moveTo(c.dx, c.dy)
                ..lineTo(c.dx + cos(a0) * len, c.dy + sin(a0) * len)
                ..lineTo(c.dx + cos(a1) * len, c.dy + sin(a1) * len)
                ..close(),
              _fill(white, 0.08));
        }
        canvas.drawCircle(c, w * 0.3, _fill(white, 0.10));
        canvas.drawCircle(c, w * 0.3, _stroke(0.5, w * 0.006));
        break;
      default:
        canvas.drawCircle(Offset(w * 0.9, h * 0.08), w * 0.5, _fill(white, 0.07));
        canvas.drawCircle(Offset(w * 0.05, h * 0.95), w * 0.6, _fill(Colors.black, 0.10));
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(ArtPainter old) =>
      old.art != art || old.a != a || old.b != b || old.seed != seed;
}
