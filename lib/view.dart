import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'art.dart';
import 'state.dart';

/// Bir tasarımı çizer: fotoğraf veya çizim, perde, çerçeve ve yazı bloğu.
class DesignView extends StatelessWidget {
  final Design design;
  final int? selected;
  final ValueChanged<int>? onTapLayer;
  final ValueChanged<double>? onDragY;
  final VoidCallback? onTapEmpty;

  const DesignView({
    super.key,
    required this.design,
    this.selected,
    this.onTapLayer,
    this.onDragY,
    this.onTapEmpty,
  });

  Widget? _scrim(Design d) {
    final k = d.dim * (d.photo == null && d.asset == null ? 0.5 : 1.0);
    if (d.scrim == 'none' || k <= 0) return null;
    if (d.scrim == 'light') {
      return ColoredBox(color: Color.fromRGBO(255, 255, 255, k));
    }
    if (d.scrim == 'full') {
      return ColoredBox(color: Color.fromRGBO(0, 0, 0, k * 0.8));
    }
    final top = d.scrim == 'top';
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: top ? Alignment.bottomCenter : Alignment.topCenter,
          end: top ? Alignment.topCenter : Alignment.bottomCenter,
          colors: [
            const Color.fromRGBO(0, 0, 0, 0),
            Color.fromRGBO(0, 0, 0, k * 0.55),
            Color.fromRGBO(0, 0, 0, k),
          ],
          stops: const [0.3, 0.65, 1],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final d = design;
    return LayoutBuilder(builder: (context, box) {
      final w = box.maxWidth;
      final h = box.maxHeight;
      final u = w / 300;
      final art = CustomPaint(painter: ArtPainter(d.art, d.bgA, d.bgB, d.seed));
      final ax = d.align == TextAlign.center
          ? 0.0
          : (d.align == TextAlign.right ? 1.0 : -1.0);
      final cross = d.align == TextAlign.center
          ? CrossAxisAlignment.center
          : (d.align == TextAlign.right
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start);

      Widget layer(int i) {
        final l = d.layers[i];
        final title = l.role == 1;
        final kicker = l.role == 0;
        final color = d.band
            ? (title ? const Color(0xFF141C30) : Colors.white)
            : (kicker ? d.accent : l.color);
        final light = color.computeLuminance() > 0.5;
        final size = (title ? l.size * d.titleScale : l.size) * u;
        var text = l.text;
        if (kicker || (title && d.upper)) text = trUpper(text);
        Widget t = Text(
          text,
          textAlign: d.align,
          textScaler: TextScaler.noScaling,
          style: GoogleFonts.getFont(
            title ? d.titleFont : d.bodyFont,
            fontSize: size,
            color: color,
            fontWeight: title
                ? FontWeight.w700
                : (kicker ? FontWeight.w700 : FontWeight.w500),
            height: title ? 1.08 : 1.3,
            letterSpacing: kicker ? size * 0.28 : null,
            shadows: (d.band || !light)
                ? null
                : [Shadow(blurRadius: 10 * u, color: Colors.black38)],
          ),
        );
        t = Container(
          margin: EdgeInsets.only(bottom: (title ? 5 : 3) * u),
          padding: EdgeInsets.symmetric(
              horizontal: (d.band ? 9 : 2) * u, vertical: (d.band ? 4 : 1) * u),
          decoration: BoxDecoration(
            color: d.band
                ? (title ? d.accent : const Color.fromRGBO(20, 28, 48, 0.9))
                : null,
            border: Border.all(
                color: selected == i ? Colors.white : Colors.transparent,
                width: 1.5),
          ),
          child: t,
        );
        if (onTapLayer != null) {
          t = GestureDetector(onTap: () => onTapLayer!(i), child: t);
        }
        if (title && d.rule && !d.band) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: cross,
            children: [
              t,
              Container(
                width: 42 * u,
                height: 3.5 * u,
                margin: EdgeInsets.only(top: 3 * u, bottom: 9 * u),
                color: d.accent,
              ),
            ],
          );
        }
        return t;
      }

      final scrim = _scrim(d);
      return Stack(
        fit: StackFit.expand,
        children: [
          if (d.photo != null)
            Image.file(
              File(d.photo!),
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => art,
            )
          else if (d.asset != null)
            Image.asset(
              'assets/arka/${d.asset}.jpg',
              fit: BoxFit.cover,
              cacheWidth: (w * 3).round().clamp(64, 1080).toInt(),
              errorBuilder: (_, __, ___) => art,
            )
          else
            art,
          if (scrim != null) scrim,
          if (d.frame)
            Padding(
              padding: EdgeInsets.all(13 * u),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(
                      color: d.scrim == 'light'
                          ? const Color.fromRGBO(30, 42, 68, 0.6)
                          : const Color.fromRGBO(255, 255, 255, 0.75),
                      width: 1.2 * u),
                ),
              ),
            ),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTapEmpty,
            onVerticalDragUpdate: onDragY == null
                ? null
                : (g) => onDragY!(g.delta.dy / (h / 2)),
            child: Padding(
              padding: EdgeInsets.all(26 * u),
              child: Align(
                alignment: Alignment(ax, d.posY),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: cross,
                  children: [
                    for (var i = 0; i < d.layers.length; i++) layer(i),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    });
  }
}
