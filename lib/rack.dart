import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/scheduler.dart';

import 'common.dart';
import 'data.dart';
import 'hoodie.dart';
import 'product.dart';
import 'sheets.dart';

const kTurnGrow = 0.15;

class _Tw {
  double from = 0, to = 0, t0 = 0, dur = 1;
  double value(double now) {
    final u = ((now - t0) / dur).clamp(0.0, 1.0);
    return from + (to - from) * Curves.easeInOutCubic.transform(u);
  }

  bool done(double now) => now - t0 >= dur;
}

class RackScreen extends StatefulWidget {
  const RackScreen({super.key});
  @override
  State<RackScreen> createState() => RackScreenState();
}

class RackScreenState extends State<RackScreen> with TickerProviderStateMixin {
  late final Ticker _ticker;
  late final AnimationController _scroll = AnimationController.unbounded(vsync: this)..addListener(_wake);
  double _now = 0;
  final _turn = List.generate(pieces.length, (_) => _Tw());
  final _swing = List.filled(pieces.length, 0.0);
  final _swingV = List.filled(pieces.length, 0.0);
  int? selected;
  double _lastScroll = 0, _scrollVel = 0;
  bool _opening = false;
  Size _size = Size.zero;
  double _lineY = 0, _boxH = 0;
  Offset pieceCenter(int i) => Offset(screenX(i), _lineY + _boxH * (0.40 + 0.05 * turnOf(i)));

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_tick)..start();
    // The rail settles with a light sway when the page opens.
    for (var i = 0; i < pieces.length; i++) {
      _swing[i] = (i.isEven ? 1 : -1) * (0.05 + 0.012 * (i % 3));
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _scroll.dispose();
    super.dispose();
  }

  double _base = 0;

  void _wake() {
    if (!_ticker.isActive) {
      // A restarted ticker counts from zero again: keep one continuous clock.
      _base = _now;
      _ticker.start();
    }
  }

  void _tick(Duration d) {
    final now = _base + d.inMicroseconds / 1e6;
    final dt = (now - _now).clamp(0.0, 0.05);
    _now = now;
    // Pendulum per piece, pushed by scroll speed.
    final v = dt > 0 ? (_scroll.value - _lastScroll) / dt : 0.0;
    _lastScroll = _scroll.value;
    _scrollVel += (v - _scrollVel) * math.min(1, dt * 12);
    var active = !_scroll.isAnimating ? false : true;
    for (var i = 0; i < pieces.length; i++) {
      final k = 46.0 + (i % 3) * 9;
      final target = (_scrollVel * 0.00009).clamp(-0.16, 0.16);
      final a = -k * (_swing[i] - target) - 3.6 * _swingV[i];
      _swingV[i] += a * dt;
      _swing[i] += _swingV[i] * dt;
      if (_swing[i].abs() > 0.0005 || _swingV[i].abs() > 0.002) active = true;
      if (!_turn[i].done(now)) active = true;
    }
    setState(() {});
    if (!active && !_opening) _ticker.stop();
  }


  // ---- layout -----------------------------------------------------------
  double get _w => _size.width;
  double get _spacing => _w * 0.27;
  double get _pad => _w * 0.23;
  double get _extra => _w * 0.22;
  double contentX(int i) => _pad + i * _spacing;
  double get _minScroll => 0;
  double get _maxScroll => contentX(pieces.length - 1) - _w + _pad;

  double turnOf(int i) => _turn[i].value(_now);

  double screenX(int i) {
    var x = contentX(i) - _scroll.value;
    for (var j = 0; j < pieces.length; j++) {
      if (j == i) continue;
      final t = turnOf(j);
      if (t > 0) x += (i > j ? 1 : -1) * _extra * t;
    }
    return x;
  }

  void _animTurn(int i, double to, {double dur = 0.72}) {
    final tw = _turn[i];
    tw.from = tw.value(_now);
    tw.to = to;
    tw.t0 = _now;
    tw.dur = reduceMotion(context) ? 0.25 : dur;
    _wake();
  }

  void kick(int i, [double amount = 1.4]) {
    _swingV[i] += amount;
    _wake();
  }

  void select(int? i) {
    if (selected == i) return;
    final prev = selected;
    selected = i;
    if (prev != null) _animTurn(prev, 0);
    if (i != null) {
      _animTurn(i, 1);
      kick(i, 1.6);
      final target = (contentX(i) - _w / 2).clamp(_minScroll - _w, _maxScroll + _w);
      _scroll.animateTo(target, duration: const Duration(milliseconds: 720), curve: Curves.easeInOutCubic);
    }
    setState(() {});
  }

  Future<void> open(int i) async {
    if (selected != i) select(i);
    _opening = true;
    _wake();
    await Navigator.of(context).push(productRoute(pieces[i]));
    _opening = false;
    _wake();
  }

  Future<void> scrollTo(double target, Duration d) =>
      _scroll.animateTo(target.clamp(_minScroll, _maxScroll), duration: d, curve: Curves.easeInOutCubic);

  double get scrollValue => _scroll.value;
  double scrollForPiece(int i) => contentX(i) - _w / 2;

  int? _hit(Offset p, double lineY, double boxW) {
    int? best;
    var bestD = double.infinity;
    for (var i = 0; i < pieces.length; i++) {
      final t = turnOf(i);
      final scale = 1 + kTurnGrow * t;
      final half = boxW * scale * (0.20 + 0.23 * t) + 6;
      final cx = screenX(i);
      final dx = (p.dx - cx).abs();
      final bottom = lineY + boxW / kArtAspect * scale * 0.92;
      if (dx < half && p.dy > lineY - 10 && p.dy < bottom && dx < bestD) {
        best = i;
        bestD = dx;
      }
    }
    return best;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Pal.bg,
      body: LayoutBuilder(builder: (context, c) {
        _size = c.biggest;
        final w = c.maxWidth, h = c.maxHeight;
        final top = MediaQuery.paddingOf(context).top;
        final compact = h < 720;
        final lineY = top + (compact ? 136 : 168);
        final bottomBlock = compact ? 112.0 : 132.0;
        final avail = h - lineY - bottomBlock - 24;
        final boxW = math.min(w * 0.68, avail / ((1 + kTurnGrow) * 0.93) * kArtAspect);
        final boxH = boxW / kArtAspect;
        _lineY = lineY;
        _boxH = boxH;
        final sel = selected;
        return Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFF7F2EC), Color(0xFFF4EFE8), Color(0xFFEFE9E0)],
              stops: [0, 0.55, 1],
            ),
          ),
          child: Stack(children: [
            // Soft light pooled behind the rail.
            Positioned(
              left: -w * 0.2,
              right: -w * 0.2,
              top: lineY - 40,
              height: boxH * 1.5,
              child: const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(colors: [Color(0x66FFFFFF), Color(0x00FFFFFF)], radius: 0.6),
                ),
              ),
            ),
            Positioned.fill(child: CustomPaint(painter: _LinePainter(lineY))),
            // The pieces.
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapUp: (d) {
                  final i = _hit(d.localPosition, lineY, boxW);
                  if (i == null) {
                    select(null);
                  } else if (selected == i && turnOf(i) > 0.6) {
                    open(i);
                  } else {
                    select(i);
                  }
                },
                onHorizontalDragStart: (_) {
                  _scroll.stop();
                  if (selected != null) select(null);
                },
                onHorizontalDragUpdate: (d) {
                  var v = _scroll.value - d.delta.dx;
                  if (v < _minScroll) v = _scroll.value - d.delta.dx * 0.35;
                  if (v > _maxScroll) v = _scroll.value - d.delta.dx * 0.35;
                  _scroll.value = v;
                },
                onHorizontalDragEnd: (d) {
                  final v = -d.velocity.pixelsPerSecond.dx;
                  final sim = FrictionSimulation(0.12, _scroll.value, v);
                  final end = sim.finalX;
                  if (end < _minScroll || end > _maxScroll || _scroll.value < _minScroll || _scroll.value > _maxScroll) {
                    final target = end.clamp(_minScroll, _maxScroll);
                    _scroll.animateWith(SpringSimulation(
                        const SpringDescription(mass: 1, stiffness: 120, damping: 22), _scroll.value, target, v));
                  } else {
                    _scroll.animateWith(sim);
                  }
                },
                child: Stack(clipBehavior: Clip.none, children: [
                  for (final i in _paintOrder())
                    if (screenX(i) > -boxW && screenX(i) < w + boxW) _piece(i, lineY, boxW, boxH, w),
                ]),
              ),
            ),
            // Header.
            Positioned(
              left: 22,
              right: 18,
              top: top + 26,
              child: Row(children: [
                Text('Offday', style: serif(30, ls: -0.4, h: 1)),
                const Spacer(),
                Tap(
                    label: 'Search',
                    onTap: () => showSearchSheet(context, (i) => open(i)),
                    child: const Padding(padding: EdgeInsets.all(8), child: ThinIcon(Glyph.search, size: 21))),
                Tap(
                    label: 'Account',
                    onTap: () => showAccountSheet(context),
                    child: const Padding(
                        padding: EdgeInsets.all(8), child: ThinIcon(Glyph.person, size: 21))),
                Tap(
                    label: 'Bag',
                    onTap: () => showBagSheet(context),
                    child: const Padding(padding: EdgeInsets.fromLTRB(8, 8, 6, 8), child: BagIcon())),
              ]),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: top + 84,
              child: Center(
                child: Text('NEW COLLECTION  ·  HEAVYWEIGHT FLEECE', style: caps(9.5, ls: 2.6, color: const Color(0xFF8B867F))),
              ),
            ),
            // Bottom block.
            Positioned(
              left: 22,
              right: 22,
              bottom: 22 + MediaQuery.paddingOf(context).bottom,
              child: _BottomBlock(selected: sel, progress: _progress(), onShop: () => open(sel ?? _centerPiece())),
            ),
          ]),
        );
      }),
    );
  }

  int _centerPiece() {
    var best = 0;
    var bd = double.infinity;
    for (var i = 0; i < pieces.length; i++) {
      final d = (screenX(i) - _w / 2).abs();
      if (d < bd) {
        bd = d;
        best = i;
      }
    }
    return best;
  }

  double _progress() {
    if (selected != null) return selected! / (pieces.length - 1);
    final m = _maxScroll;
    return m <= 0 ? 0 : (_scroll.value / m).clamp(0.0, 1.0);
  }

  Iterable<int> _paintOrder() {
    final order = List.generate(pieces.length, (i) => i);
    order.sort((a, b) => turnOf(a).compareTo(turnOf(b)));
    return order;
  }

  Widget _piece(int i, double lineY, double boxW, double boxH, double w) {
    final t = turnOf(i);
    final scale = 1 + kTurnGrow * t;
    final cx = screenX(i);
    final sag = _LinePainter.sagAt(cx, w);
    final art = HoodieArt(
      piece: pieces[i],
      turn: t,
      tagOpacity: 1,
      swing: _swing[i],
    );
    final isSel = selected == i;
    return Positioned(
      left: cx - boxW / 2,
      top: lineY + sag - boxH * 0.047,
      width: boxW,
      height: boxH,
      child: Transform.scale(
        scale: scale,
        alignment: kHook,
        child: isSel
            ? Hero(
                tag: 'hoodie-${pieces[i].number}',
                flightShuttleBuilder: (ctx, anim, dir, from, to) => AnimatedBuilder(
                  animation: anim,
                  builder: (c, _) => Material(
                    type: MaterialType.transparency,
                    child: HoodieArt(piece: pieces[i], turn: 1, tagOpacity: (1 - anim.value * 2.5).clamp(0, 1)),
                  ),
                ),
                child: art,
              )
            : art,
      ),
    );
  }
}

class _LinePainter extends CustomPainter {
  _LinePainter(this.y);
  final double y;
  static double sagAt(double x, double w) {
    final u = (x - w / 2) / (w * 0.9);
    return 7 * (1 - (u * u).clamp(0, 1));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final p = Path()..moveTo(-4, y + sagAt(-4, size.width));
    for (var x = 0.0; x <= size.width + 4; x += 6) {
      p.lineTo(x, y + sagAt(x, size.width));
    }
    canvas.drawPath(
        p.shift(const Offset(0, 3)),
        Paint()
          ..color = const Color(0x14000000)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2));
    canvas.drawPath(
        p,
        Paint()
          ..color = const Color(0xFF9F9B95)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3);
    canvas.drawPath(
        p.shift(const Offset(0, -0.4)),
        Paint()
          ..color = const Color(0x88FFFFFF)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.4);
  }

  @override
  bool shouldRepaint(_LinePainter old) => old.y != y;
}

class _BottomBlock extends StatelessWidget {
  const _BottomBlock({required this.selected, required this.progress, required this.onShop});
  final int? selected;
  final double progress;
  final VoidCallback onShop;

  @override
  Widget build(BuildContext context) {
    final p = selected == null ? null : pieces[selected!];
    return Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 420),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, a) => FadeTransition(
              opacity: a,
              child: SlideTransition(position: Tween(begin: const Offset(0, 0.25), end: Offset.zero).animate(a), child: child),
            ),
            layoutBuilder: (cur, prev) => Stack(alignment: Alignment.bottomLeft, children: [...prev, ?cur]),
            child: p == null
                ? Row(key: const ValueKey('hint'), crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Container(margin: const EdgeInsets.only(top: 7, right: 10), width: 14, height: 1, color: Pal.faint),
                    Text('Tap a piece to turn it,\nagain to look closer', style: sans(11, color: Pal.muted, h: 1.55)),
                  ])
                : Column(key: ValueKey(p.number), crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(p.title, style: serif(27, h: 1.05)),
                    const SizedBox(height: 4),
                    Text(p.priceLabel, style: sans(11.5, color: Pal.muted)),
                  ]),
          ),
          const SizedBox(height: 14),
          Row(children: [
            SizedBox(
              width: 58,
              height: 2,
              child: Stack(children: [
                Container(color: const Color(0xFFE1DBD2)),
                Align(
                  alignment: Alignment(-1 + 2 * progress, 0),
                  child: Container(width: 20, color: Pal.text),
                ),
              ]),
            ),
            const SizedBox(width: 12),
            Text('${pieces.length} pieces', style: sans(10, color: Pal.faint)),
          ]),
        ]),
      ),
      Column(crossAxisAlignment: CrossAxisAlignment.end, mainAxisSize: MainAxisSize.min, children: [
        Text('Crafted in heavyweight fleece.\nCut oversized. Made to last.',
            textAlign: TextAlign.right, style: sans(10.5, color: Pal.muted, h: 1.55)),
        const SizedBox(height: 12),
        Tap(
          label: 'Shop the collection',
          onTap: onShop,
          child: Container(
            padding: const EdgeInsets.only(bottom: 5),
            decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Pal.text, width: 0.8))),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Text('Shop the collection', style: sans(12, w: FontWeight.w500)),
              const SizedBox(width: 10),
              const Icon(Icons.arrow_forward, size: 13, color: Pal.text),
            ]),
          ),
        ),
      ]),
    ]);
  }
}
