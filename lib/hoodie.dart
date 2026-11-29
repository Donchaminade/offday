import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'data.dart';

/// Canvas of every hoodie asset: 864 x 1152, the hook tip sits at (0.5, 0.047).
const double kArtAspect = 864 / 1152;
const Alignment kHook = Alignment(0, -0.9);

enum View { side, front, sideBack, back }

/// Relative width of the garment inside the canvas, per view.
const _garmentWidth = {View.side: 0.40, View.front: 0.86, View.sideBack: 0.40, View.back: 0.86};

ColorFilter tintFilter(Color c) {
  // Assets are neutral grey with a fabric mean of 0.74. Multiply by the target
  // colour, plus a little extra contrast on dark colours so folds keep reading.
  final r = c.r, g = c.g, b = c.b;
  final l = 0.2126 * r + 0.7152 * g + 0.0722 * b;
  final k = 0.42 * (1 - l) * (1 - l);
  double s(double ch) => ch / 0.74 + k;
  final o = -0.74 * k * 255;
  return ColorFilter.matrix(<double>[
    s(r), 0, 0, 0, o, //
    s(g), 0, 0, 0, o, //
    s(b), 0, 0, 0, o, //
    0, 0, 0, 1, 0,
  ]);
}

const _shadowFilter = ColorFilter.matrix(<double>[
  0, 0, 0, 0, 40, //
  0, 0, 0, 0, 30, //
  0, 0, 0, 0, 20, //
  0, 0, 0, 0.30, 0,
]);

String _asset(View v, String layer) {
  final n = switch (v) {
    View.side || View.sideBack => 'side',
    View.front => 'front',
    View.back => 'back',
  };
  return 'assets/img/${n}_$layer.webp';
}

bool _isLight(Color c) => (0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b) > 0.30;

/// One garment, one view, one colour (no hanger, no shadow).
class _Fabric extends StatelessWidget {
  const _Fabric(this.view, this.tint, this.strings);
  final View view;
  final Color tint;
  final Color strings;
  // The print sits on the fleece, under the drawstrings.
  @override
  Widget build(BuildContext context) {
    final fabric = ColorFiltered(
      colorFilter: tintFilter(tint),
      child: Image.asset(_asset(view, 'fabric'), fit: BoxFit.fill, gaplessPlayback: true),
    );
    if (view != View.front) return Stack(fit: StackFit.expand, children: [fabric, _Print(view, tint)]);
    return Stack(fit: StackFit.expand, children: [
      fabric,
      _Print(view, tint),
      ColorFiltered(
        colorFilter: tintFilter(strings),
        child: Image.asset('assets/img/front_strings.webp', fit: BoxFit.fill, gaplessPlayback: true),
      ),
    ]);
  }
}

/// A dye front rising from the hem to the hood, slightly diagonal and wavy.
class DyeClipper extends CustomClipper<Path> {
  DyeClipper(this.p, {this.under = false});
  final double p;
  final bool under;
  static double edgeY(double x, Size s, double p) {
    final amp = s.height * 0.028 * math.sin(math.pi * p.clamp(0.0, 1.0));
    final base = s.height * (0.97 - p * 1.12);
    final tilt = (x / s.width - 0.5) * s.height * 0.10 * (1 - p);
    return base + tilt + amp * math.sin(x / s.width * math.pi * 2.6 + p * 9);
  }

  @override
  Path getClip(Size s) {
    final path = Path()..moveTo(0, under ? 0 : s.height);
    for (var i = 0; i <= 40; i++) {
      final x = s.width * i / 40;
      path.lineTo(x, edgeY(x, s, p));
    }
    path
      ..lineTo(s.width, under ? 0 : s.height)
      ..close();
    return path;
  }

  @override
  bool shouldReclip(DyeClipper old) => old.p != p;
}

class _Print extends StatelessWidget {
  const _Print(this.view, this.tint);
  final View view;
  final Color tint;
  @override
  Widget build(BuildContext context) {
    final ink = _isLight(tint) ? const Color(0xFF2B2B2D) : const Color(0xFFEDEBE6);
    if (view == View.front) {
      return Align(
        alignment: const Alignment(0.02, -0.17),
        child: FractionallySizedBox(
          widthFactor: 0.40,
          child: FittedBox(
            child: Opacity(
              opacity: 0.93,
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const FlutterLogo(size: 40),
                const SizedBox(width: 6),
                Text('Flutter',
                    style: TextStyle(decoration: TextDecoration.none, 
                        fontFamily: 'Inter', fontSize: 40, fontWeight: FontWeight.w600, color: ink, letterSpacing: -0.6, height: 1)),
              ]),
            ),
          ),
        ),
      );
    }
    if (view == View.back) {
      return Align(
        alignment: const Alignment(0, -0.22),
        child: FractionallySizedBox(
          widthFactor: 0.30,
          child: AspectRatio(
            aspectRatio: 1,
            child: FittedBox(
              child: Opacity(
                opacity: 0.9,
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: ink, width: 2.4)),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text('EST. 2026', style: TextStyle(decoration: TextDecoration.none, fontFamily: 'Inter', fontSize: 7, letterSpacing: 2.2, color: ink)),
                    const SizedBox(height: 4),
                    Text('Offday', style: TextStyle(decoration: TextDecoration.none, fontFamily: 'Serif', fontSize: 34, color: ink, height: 1)),
                    const SizedBox(height: 4),
                    Text('MADE TO LAST', style: TextStyle(decoration: TextDecoration.none, fontFamily: 'Inter', fontSize: 7, letterSpacing: 2.2, color: ink)),
                  ]),
                ),
              ),
            ),
          ),
        ),
      );
    }
    return const SizedBox.shrink();
  }
}

class KraftTag extends StatelessWidget {
  const KraftTag(this.price, {super.key});
  final int price;
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 30,
      height: 40,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
            begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFF3E6C8), Color(0xFFE6D2AA)]),
        borderRadius: BorderRadius.circular(2),
        boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 3, offset: Offset(1, 1.5))],
      ),
      child: Column(children: [
        const SizedBox(height: 3),
        Container(
          width: 4,
          height: 4,
          decoration: const BoxDecoration(color: Color(0xFFB59A6A), shape: BoxShape.circle),
        ),
        const SizedBox(height: 3),
        const Text('OFFDAY',
            style: TextStyle(decoration: TextDecoration.none, fontFamily: 'Inter', fontSize: 4.2, letterSpacing: 0.9, color: Color(0xFF5E5340), fontWeight: FontWeight.w600)),
        const SizedBox(height: 2),
        Text('\$$price', style: const TextStyle(decoration: TextDecoration.none, fontFamily: 'Serif', fontSize: 12.5, color: Color(0xFF3A3226), height: 1)),
      ]),
    );
  }
}

/// A hoodie on its hanger. [turn]: 0 side, 1 front, 1.5 side (turning), 2 back.
/// When [dyeFrom] is set, [dyeProgress] wipes the new colour over it.
class HoodieArt extends StatelessWidget {
  const HoodieArt({
    super.key,
    required this.piece,
    this.turn = 0,
    this.dye,
    this.dyeFrom,
    this.dyeProgress = 1,
    this.tagOpacity = 0,
    this.swing = 0,
    this.shadow = true,
    this.dyeFade = false,
  });

  final bool dyeFade;

  final Piece piece;
  final double turn;
  final Dye? dye;
  final Dye? dyeFrom;
  final double dyeProgress;
  final double tagOpacity;
  final double swing;
  final bool shadow;

  Color _fabric(Dye? d) => d?.color ?? piece.tint;
  Color _strings(Dye? d) => d?.color ?? (piece.whiteStrings ? const Color(0xFFF7F6F2) : piece.tint);

  Widget _viewLayer(View v, double opacity, double squeeze, double blur) {
    if (opacity <= 0.001) return const SizedBox.shrink();
    final to = dye;
    Widget fabric = _Fabric(v, _fabric(to), _strings(to));
    if (dyeFrom != null && dyeProgress < 1 && dyeFade) {
      fabric = Stack(fit: StackFit.expand, children: [
        _Fabric(v, _fabric(dyeFrom), _strings(dyeFrom)),
        Opacity(opacity: dyeProgress.clamp(0.0, 1.0), child: fabric),
      ]);
    } else if (dyeFrom != null && dyeProgress < 1) {
      final p = Curves.easeInOutCubic.transform(dyeProgress.clamp(0.0, 1.0));
      fabric = Stack(fit: StackFit.expand, children: [
        ClipPath(clipper: DyeClipper(p, under: true), child: _Fabric(v, _fabric(dyeFrom), _strings(dyeFrom))),
        ClipPath(
          clipper: DyeClipper(p),
          child: _WetEdge(p: p, child: fabric),
        ),
      ]);
    }
    Widget layer = Stack(fit: StackFit.expand, children: [
      if (shadow)
        Transform.translate(
          offset: const Offset(0, 0),
          child: FractionalTranslation(
            translation: const Offset(0.04, 0.03),
            child: ImageFiltered(
              imageFilter: ui.ImageFilter.blur(sigmaX: 9, sigmaY: 9),
              child: ColorFiltered(colorFilter: _shadowFilter, child: Image.asset(_asset(v, 'fabric'), fit: BoxFit.fill)),
            ),
          ),
        ),
      fabric,
      Image.asset(_asset(v, 'hanger'), fit: BoxFit.fill, gaplessPlayback: true),
    ]);
    if (v == View.sideBack) layer = Transform.flip(flipX: true, child: layer);
    if (blur > 0.2) {
      layer = ImageFiltered(imageFilter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: 0.01), child: layer);
    }
    return Opacity(
      opacity: opacity.clamp(0.0, 1.0),
      child: Transform(alignment: Alignment.center, transform: Matrix4.diagonal3Values(squeeze, 1, 1), child: layer),
    );
  }

  @override
  Widget build(BuildContext context) {
    const keys = [(0.0, View.side), (1.0, View.front), (1.5, View.sideBack), (2.0, View.back)];
    final t = turn.clamp(0.0, 2.0);
    var i = 0;
    while (i < keys.length - 2 && t > keys[i + 1].$1) {
      i++;
    }
    final a = keys[i], b = keys[i + 1];
    final u = ((t - a.$1) / (b.$1 - a.$1)).clamp(0.0, 1.0);
    final wa = _garmentWidth[a.$2]!, wb = _garmentWidth[b.$2]!;
    final fadeB = Curves.easeInOut.transform(u);
    final blur = math.sin(math.pi * u) * 3.2;
    final children = <Widget>[];
    if (u < 0.999) children.add(_viewLayer(a.$2, 1 - fadeB, ui.lerpDouble(1, wb / wa, u)!, blur));
    if (u > 0.001) children.add(_viewLayer(b.$2, fadeB, ui.lerpDouble(wa / wb, 1, u)!, blur));

    // Kraft tag: on the hood in profile, at the neck from the front.
    final front = (t - 0).clamp(0.0, 1.0);
    if (tagOpacity > 0.01) {
      children.add(LayoutBuilder(builder: (c, box) {
        final w = box.maxWidth;
        final tagW = w * 0.135;
        final x = ui.lerpDouble(0.47, 0.5, front)! * w;
        final y = ui.lerpDouble(0.155, 0.165, front)! * box.maxHeight;
        return Stack(children: [
          Positioned(
            left: w * 0.5 - 0.5,
            top: box.maxHeight * 0.09,
            child: Opacity(
              opacity: tagOpacity,
              child: Transform.rotate(
                angle: -0.08,
                alignment: Alignment.topCenter,
                child: Container(width: 1, height: y - box.maxHeight * 0.09 + 2, color: const Color(0x99D8CBB0)),
              ),
            ),
          ),
          Positioned(
            left: x - tagW / 2,
            top: y,
            width: tagW,
            child: Opacity(
              opacity: tagOpacity,
              child: Transform.rotate(
                angle: ui.lerpDouble(0.06, -0.04, front)!,
                alignment: Alignment.topCenter,
                child: FittedBox(child: KraftTag(piece.price)),
              ),
            ),
          ),
        ]);
      }));
    }

    return AspectRatio(
      aspectRatio: kArtAspect,
      child: Transform.rotate(
        angle: swing,
        alignment: kHook,
        child: Stack(fit: StackFit.expand, clipBehavior: Clip.none, children: children),
      ),
    );
  }
}

class _WetEdge extends StatelessWidget {
  const _WetEdge({required this.p, required this.child});
  final double p;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    if (p <= 0.01 || p >= 0.99) return child;
    final top = 0.97 - p * 1.12; // fraction of height where the front sits
    return ShaderMask(
      blendMode: BlendMode.modulate,
      shaderCallback: (r) => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: const [Color(0xFFFFFFFF), Color(0xFFB8B8B8), Color(0xFFE6E6E6), Color(0xFFFFFFFF)],
        stops: [
          (top - 0.08).clamp(0.0, 1.0),
          (top + 0.02).clamp(0.0, 1.0),
          (top + 0.06).clamp(0.0, 1.0),
          (top + 0.16).clamp(0.0, 1.0),
        ],
      ).createShader(r),
      child: child,
    );
  }
}
