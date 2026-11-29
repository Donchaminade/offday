import 'package:flutter/material.dart';

import 'data.dart';

bool reduceMotion(BuildContext c) => MediaQuery.maybeDisableAnimationsOf(c) ?? false;

TextStyle sans(double size, {Color color = Pal.text, FontWeight w = FontWeight.w400, double ls = 0, double? h}) =>
    TextStyle(fontFamily: 'Inter', fontSize: size, color: color, fontWeight: w, letterSpacing: ls, height: h);

TextStyle serif(double size, {Color color = Pal.text, double ls = -0.2, double? h}) =>
    TextStyle(fontFamily: 'Serif', fontSize: size, color: color, letterSpacing: ls, height: h);

TextStyle caps(double size, {Color color = Pal.muted, double ls = 2.4, FontWeight w = FontWeight.w500}) =>
    sans(size, color: color, ls: ls, w: w);

/// Bag glyph with a live count badge.
class BagIcon extends StatelessWidget {
  const BagIcon({super.key, this.size = 21});
  final double size;
  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: bag,
      builder: (context, _) => Stack(clipBehavior: Clip.none, children: [
        ThinIcon(Glyph.bag, size: size),
        Positioned(
          right: -4,
          top: -3,
          child: TweenAnimationBuilder<double>(
            key: ValueKey(bag.count),
            tween: Tween(begin: bag.count == 0 ? 1 : 1.6, end: 1),
            duration: const Duration(milliseconds: 420),
            curve: Curves.easeOutBack,
            builder: (c, s, child) => Transform.scale(scale: s, child: child),
            child: Container(
              width: 12,
              height: 12,
              alignment: Alignment.center,
              decoration: const BoxDecoration(color: Pal.black, shape: BoxShape.circle),
              child: Text('${bag.count}', style: sans(7.5, color: Colors.white, w: FontWeight.w600, h: 1)),
            ),
          ),
        ),
      ]),
    );
  }
}

class Tap extends StatelessWidget {
  const Tap({super.key, required this.onTap, required this.child, this.label});
  final VoidCallback onTap;
  final Widget child;
  final String? label;
  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: label,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap, child: child),
        ),
      );
}

void toast(BuildContext context, String msg) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(msg, style: sans(13, color: Colors.white)),
      behavior: SnackBarBehavior.floating,
      backgroundColor: Pal.black,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      duration: const Duration(milliseconds: 1800),
    ));
}

enum Glyph { search, person, bag }

/// Hairline icons like the reel's header.
class ThinIcon extends StatelessWidget {
  const ThinIcon(this.glyph, {super.key, this.size = 20, this.color = Pal.text});
  final Glyph glyph;
  final double size;
  final Color color;
  @override
  Widget build(BuildContext context) =>
      SizedBox(width: size, height: size, child: CustomPaint(painter: _GlyphPainter(glyph, color)));
}

class _GlyphPainter extends CustomPainter {
  _GlyphPainter(this.g, this.color);
  final Glyph g;
  final Color color;
  @override
  void paint(Canvas canvas, Size s) {
    final u = s.width / 20;
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.35 * u
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    switch (g) {
      case Glyph.search:
        canvas.drawCircle(Offset(8.6 * u, 8.6 * u), 5.6 * u, p);
        canvas.drawLine(Offset(12.8 * u, 12.8 * u), Offset(17 * u, 17 * u), p);
      case Glyph.person:
        canvas.drawCircle(Offset(10 * u, 7 * u), 3.4 * u, p);
        final path = Path()
          ..moveTo(3.6 * u, 17.2 * u)
          ..cubicTo(4.4 * u, 12.6 * u, 15.6 * u, 12.6 * u, 16.4 * u, 17.2 * u);
        canvas.drawPath(path, p);
      case Glyph.bag:
        final body = RRect.fromRectAndRadius(Rect.fromLTRB(4 * u, 6.6 * u, 16 * u, 17.4 * u), Radius.circular(1.6 * u));
        canvas.drawRRect(body, p);
        final h = Path()
          ..moveTo(7.2 * u, 8.6 * u)
          ..lineTo(7.2 * u, 5.4 * u)
          ..arcToPoint(Offset(12.8 * u, 5.4 * u), radius: Radius.circular(2.8 * u))
          ..lineTo(12.8 * u, 8.6 * u);
        canvas.drawPath(h, p);
    }
  }

  @override
  bool shouldRepaint(_GlyphPainter o) => o.g != g || o.color != color;
}

/// Demo-only touch marker: (from, to). `to` set means a swipe.
final touch = ValueNotifier<(Offset, Offset?)?>(null);

class TouchLayer extends StatelessWidget {
  const TouchLayer({super.key});
  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ValueListenableBuilder<(Offset, Offset?)?>(
        valueListenable: touch,
        builder: (context, t, _) {
          if (t == null) return const SizedBox.expand();
          final (a, b) = t;
          return TweenAnimationBuilder<double>(
            key: ValueKey(t),
            tween: Tween(begin: 0, end: 1),
            duration: Duration(milliseconds: b == null ? 420 : 620),
            curve: Curves.easeInOutCubic,
            builder: (context, u, _) {
              final pos = b == null ? a : Offset.lerp(a, b, u)!;
              final s = b == null ? 0.7 + 0.3 * Curves.easeOutBack.transform(u) : 1.0;
              final o = b == null ? (u < 0.75 ? 1.0 : (1 - u) / 0.25) : (u < 0.85 ? 1.0 : (1 - u) / 0.15);
              return Stack(children: [
                Positioned(
                  left: pos.dx - 22,
                  top: pos.dy - 22,
                  child: Opacity(
                    opacity: o.clamp(0.0, 1.0) * 0.9,
                    child: Transform.scale(
                      scale: s,
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0x55FFFFFF),
                          border: Border.all(color: const Color(0x66000000), width: 1.2),
                          boxShadow: const [BoxShadow(color: Color(0x22000000), blurRadius: 10)],
                        ),
                      ),
                    ),
                  ),
                ),
              ]);
            },
          );
        },
      ),
    );
  }
}
