import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'common.dart';
import 'data.dart';
import 'hoodie.dart';
import 'sheets.dart';

final productKey = GlobalKey<ProductPageState>();
final railKey = GlobalKey();
final sizeKey = GlobalKey();
final addKey = GlobalKey();
final artKey = GlobalKey();

Route<void> productRoute(Piece p) => PageRouteBuilder<void>(
      opaque: false,
      transitionDuration: const Duration(milliseconds: 760),
      reverseTransitionDuration: const Duration(milliseconds: 560),
      pageBuilder: (c, a, b) => ProductPage(key: productKey, piece: p),
    );

class ProductPage extends StatefulWidget {
  const ProductPage({super.key, required this.piece});
  final Piece piece;
  @override
  State<ProductPage> createState() => ProductPageState();
}

enum AddState { idle, adding, added }

class ProductPageState extends State<ProductPage> with TickerProviderStateMixin {
  int dye = 0;
  int? _dyeFrom;
  int size = 1;
  AddState add = AddState.idle;
  late final AnimationController _dyeCtl =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1050), value: 1);
  late final AnimationController _turnCtl =
      AnimationController(vsync: this, lowerBound: 1, upperBound: 2, value: 1, duration: const Duration(milliseconds: 820));
  bool get showingBack => _turnCtl.value > 1.5;

  @override
  void dispose() {
    _dyeCtl.dispose();
    _turnCtl.dispose();
    super.dispose();
  }

  void setDye(int i) {
    if (i == dye) return;
    setState(() {
      _dyeFrom = dye;
      dye = i;
    });
    _dyeCtl.duration = Duration(milliseconds: reduceMotion(context) ? 260 : 1050);
    _dyeCtl.forward(from: 0);
  }

  void setSize(int i) => setState(() => size = i);

  Future<void> turnTo(bool back) async {
    final d = reduceMotion(context) ? const Duration(milliseconds: 200) : const Duration(milliseconds: 820);
    await _turnCtl.animateTo(back ? 2 : 1, duration: d, curve: Curves.easeInOutCubic);
    setState(() {});
  }

  Future<void> addToBag() async {
    if (add != AddState.idle) return;
    setState(() => add = AddState.adding);
    await Future<void>.delayed(const Duration(milliseconds: 1100));
    if (!mounted) return;
    bag.add(widget.piece, dyes[dye], sizes[size]);
    setState(() => add = AddState.added);
    await Future<void>.delayed(const Duration(milliseconds: 1300));
    if (!mounted) return;
    setState(() => add = AddState.idle);
  }

  @override
  Widget build(BuildContext context) {
    final route = ModalRoute.of(context)!;
    final anim = route.animation!;
    final p = widget.piece;
    return AnimatedBuilder(
      animation: Listenable.merge([anim, _dyeCtl, _turnCtl]),
      builder: (context, _) {
        final a = anim.value;
        return LayoutBuilder(builder: (context, c) {
          final w = c.maxWidth, h = c.maxHeight;
          final top = MediaQuery.paddingOf(context).top;
          final bottomPad = MediaQuery.paddingOf(context).bottom;
          final k = h < 720 ? 0.55 : 1.0;
          final below = 418.0 - 128 * (1 - k);
          final lineY = top + 62;
          final avail = h - lineY - below - bottomPad;
          final scrolls = avail < 230;
          final artH = math.max(avail, 230.0);
          final boxH = math.min(artH / 0.86, w * 0.74 / kArtAspect);
          final boxW = boxH * kArtAspect;
          final pageH = scrolls ? lineY + artH + below + bottomPad : h;

          Widget fadeUp(double start, Widget child) {
            final u = Curves.easeOutCubic.transform(((a - start) / (1 - start)).clamp(0.0, 1.0));
            return Opacity(opacity: u, child: Transform.translate(offset: Offset(0, 24 * (1 - u)), child: child));
          }

          final content = SizedBox(
            height: pageH,
            child: Stack(children: [
              Positioned.fill(child: CustomPaint(painter: _PdpLine(lineY, Curves.easeOut.transform(a)))),
              // The hoodie.
              Positioned(
                left: (w - boxW) / 2,
                top: lineY - boxH * 0.047,
                width: boxW,
                height: boxH,
                child: GestureDetector(
                  key: artKey,
                  onHorizontalDragUpdate: (d) {
                    _turnCtl.value = (_turnCtl.value - d.delta.dx / (boxW * 0.9)).clamp(1.0, 2.0);
                  },
                  onHorizontalDragEnd: (d) {
                    final v = d.velocity.pixelsPerSecond.dx;
                    final back = v.abs() > 200 ? v < 0 : _turnCtl.value > 1.5;
                    turnTo(back);
                  },
                  onTap: () => turnTo(!showingBack),
                  child: Hero(
                    tag: 'hoodie-${p.number}',
                    child: HoodieArt(
                      piece: p,
                      turn: _turnCtl.value,
                      dye: dyes[dye],
                      dyeFrom: _dyeFrom == null ? null : dyes[_dyeFrom!],
                      dyeProgress: _dyeCtl.value,
                      dyeFade: reduceMotion(context),
                    ),
                  ),
                ),
              ),
              // Colour rail.
              Positioned(
                right: 14,
                top: lineY + boxH * 0.20,
                child: fadeUp(0.45, _ColorRail(key: railKey, selected: dye, onPick: setDye)),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: scrolls ? lineY + artH : null,
                bottom: scrolls ? null : 14 + bottomPad,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                  child: Column(children: [
                    fadeUp(0.40, Text('${p.number.toString().padLeft(2, '0')}  /  ${pieces.length}', style: caps(10, ls: 1.6))),
                    SizedBox(height: 10 * k),
                    fadeUp(0.45, FittedBox(child: Text(p.title, style: serif(40, h: 1.0, ls: -0.6)))),
                    SizedBox(height: 10 * k),
                    fadeUp(0.5, Text(p.priceLabel, style: sans(15, color: const Color(0xFF55524D)))),
                    SizedBox(height: 14 * k),
                    fadeUp(0.52, _Pager(back: _turnCtl.value - 1)),
                    SizedBox(height: 10 * k),
                    fadeUp(
                        0.54,
                        Tap(
                          onTap: () => turnTo(!showingBack),
                          label: 'Turn',
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            const Icon(Icons.swipe_outlined, size: 14, color: Color(0xFF55524D)),
                            const SizedBox(width: 6),
                            Text('${showingBack ? 'Back' : 'Front'}  ·  swipe to turn',
                                style: sans(11.5, color: const Color(0xFF55524D))),
                          ]),
                        )),
                    SizedBox(height: 26 * k),
                    fadeUp(
                        0.58,
                        Row(children: [
                          Text('SIZE', style: caps(10, color: Pal.text, ls: 2, w: FontWeight.w600)),
                          const Spacer(),
                          Text('Chest ${sizes[size].chest} cm · Length ${sizes[size].length} cm',
                              style: sans(11, color: const Color(0xFF6D6963))),
                        ])),
                    SizedBox(height: 10 * k),
                    fadeUp(0.6, _SizePicker(key: sizeKey, selected: size, onPick: setSize)),
                    SizedBox(height: 16 * k),
                    fadeUp(0.64, _AddButton(key: addKey, state: add, onTap: addToBag)),
                    SizedBox(height: 18 * k),
                    fadeUp(
                        0.68,
                        Column(children: [
                          Container(height: 1, color: const Color(0xFFE6E0D7)),
                          SizedBox(height: 14 * k),
                          Text('Heavyweight 480gsm brushed fleece. Dropped shoulder, oversized fit, ribbed cuffs and hem.',
                              textAlign: TextAlign.center, style: sans(11.5, color: Pal.faint, h: 1.6)),
                        ])),
                  ]),
                ),
              ),
            ]),
          );

          return Stack(children: [
            // The rack stays visible behind while the sheet settles.
            Positioned.fill(
              child: IgnorePointer(
                child: Opacity(
                  opacity: Curves.easeInOut.transform(a),
                  child: const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFFF8F4EE), Color(0xFFF4EFE8), Color(0xFFF0EAE1)],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: Material(
                type: MaterialType.transparency,
                child: scrolls ? SingleChildScrollView(child: content) : content,
              ),
            ),
            // Top bar.
            Positioned(
              left: 16,
              right: 16,
              top: top + 12,
              child: fadeUp(
                  0.3,
                  Row(children: [
                    _RoundButton(
                        label: 'Close',
                        onTap: () => Navigator.of(context).maybePop(),
                        child: const Icon(Icons.keyboard_arrow_down_rounded, size: 22, color: Pal.text)),
                    const Spacer(),
                    _RoundButton(label: 'Bag', onTap: () => showBagSheet(context), child: const BagIcon(size: 18)),
                  ])),
            ),
          ]);
        });
      },
    );
  }
}

class _PdpLine extends CustomPainter {
  _PdpLine(this.y, this.reveal);
  final double y, reveal;
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Color.fromRGBO(159, 155, 149, reveal)
      ..strokeWidth = 1.3
      ..style = PaintingStyle.stroke;
    final p = Path()
      ..moveTo(0, y + 4)
      ..quadraticBezierTo(size.width / 2, y - 3, size.width, y + 4);
    canvas.drawPath(p, paint);
  }

  @override
  bool shouldRepaint(_PdpLine o) => o.y != y || o.reveal != reveal;
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.child, required this.onTap, required this.label});
  final Widget child;
  final VoidCallback onTap;
  final String label;
  @override
  Widget build(BuildContext context) => Tap(
        label: label,
        onTap: onTap,
        child: Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xE6FFFFFF),
            shape: BoxShape.circle,
            boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 12, offset: Offset(0, 3))],
            border: Border.all(color: const Color(0x0F000000)),
          ),
          child: child,
        ),
      );
}

class _ColorRail extends StatelessWidget {
  const _ColorRail({super.key, required this.selected, required this.onPick});
  final int selected;
  final ValueChanged<int> onPick;
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 64,
      child: Column(children: [
        for (var i = 0; i < dyes.length; i++)
          Tap(
            label: dyes[i].name,
            onTap: () => onPick(i),
            child: SizedBox(
              width: 40,
              height: 34,
              child: Center(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 320),
                  curve: Curves.easeOutBack,
                  width: i == selected ? 26 : 14,
                  height: i == selected ? 26 : 14,
                  padding: EdgeInsets.all(i == selected ? 3.5 : 0),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: i == selected ? const Color(0xFF2A2826) : Colors.transparent, width: 1.2),
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: dyes[i].color ?? const Color(0xFFC9C8C9),
                      boxShadow: const [BoxShadow(color: Color(0x22000000), blurRadius: 3, offset: Offset(0, 1))],
                    ),
                  ),
                ),
              ),
            ),
          ),
        const SizedBox(height: 4),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 260),
          child: Text(dyes[selected].name.toUpperCase(), key: ValueKey(selected), style: caps(7.5, ls: 1.4)),
        ),
      ]),
    );
  }
}

class _Pager extends StatelessWidget {
  const _Pager({required this.back});
  final double back; // 0 front, 1 back
  @override
  Widget build(BuildContext context) {
    Widget dot(double on) => Container(
          margin: const EdgeInsets.symmetric(horizontal: 2),
          width: 5 + 11 * on,
          height: 4,
          decoration: BoxDecoration(
            color: Color.lerp(const Color(0xFFD3CEC6), Pal.text, on),
            borderRadius: BorderRadius.circular(2),
          ),
        );
    return Row(mainAxisSize: MainAxisSize.min, children: [dot(1 - back), dot(back)]);
  }
}

class _SizePicker extends StatelessWidget {
  const _SizePicker({super.key, required this.selected, required this.onPick});
  final int selected;
  final ValueChanged<int> onPick;
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 46,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(23),
        border: Border.all(color: const Color(0xFFE3DDD4)),
        color: const Color(0x66FFFFFF),
      ),
      child: LayoutBuilder(builder: (context, c) {
        final cw = c.maxWidth / sizes.length;
        return Stack(children: [
          AnimatedPositioned(
            duration: const Duration(milliseconds: 380),
            curve: Curves.easeOutBack,
            left: cw * selected + 4,
            top: 0,
            bottom: 0,
            width: cw - 8,
            child: Container(decoration: BoxDecoration(color: Pal.black, borderRadius: BorderRadius.circular(19))),
          ),
          Row(children: [
            for (var i = 0; i < sizes.length; i++)
              Expanded(
                child: Tap(
                  label: 'Size ${sizes[i].label}',
                  onTap: () => onPick(i),
                  child: Center(
                    child: AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 240),
                      style: sans(12.5,
                          color: i == selected ? Colors.white : const Color(0xFF8A857E),
                          w: i == selected ? FontWeight.w600 : FontWeight.w400),
                      child: Text(sizes[i].label),
                    ),
                  ),
                ),
              ),
          ]),
        ]);
      }),
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({super.key, required this.state, required this.onTap});
  final AddState state;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final busy = state == AddState.adding;
    return Tap(
      label: 'Add to bag',
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 360),
        curve: Curves.easeOutCubic,
        height: 54,
        decoration: BoxDecoration(
          color: busy ? const Color(0xFF55524E) : Pal.black,
          borderRadius: BorderRadius.circular(27),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: busy ? 0.08 : 0.18), blurRadius: 18, offset: const Offset(0, 8)),
          ],
        ),
        alignment: Alignment.center,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 280),
          transitionBuilder: (c, a) => FadeTransition(
              opacity: a,
              child: SlideTransition(position: Tween(begin: const Offset(0, 0.4), end: Offset.zero).animate(a), child: c)),
          child: switch (state) {
            AddState.idle => Row(key: const ValueKey('i'), mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.shopping_bag_outlined, size: 16, color: Colors.white),
                const SizedBox(width: 10),
                Text('Add to bag', style: sans(14, color: Colors.white, w: FontWeight.w600)),
              ]),
            AddState.adding => Text('Adding...', key: const ValueKey('a'), style: sans(14, color: Colors.white, w: FontWeight.w600)),
            AddState.added => Row(key: const ValueKey('d'), mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.check_rounded, size: 17, color: Colors.white),
                const SizedBox(width: 8),
                Text('Added to bag', style: sans(14, color: Colors.white, w: FontWeight.w600)),
              ]),
          },
        ),
      ),
    );
  }
}
