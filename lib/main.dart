import 'package:flutter/material.dart';

import 'common.dart';
import 'data.dart';
import 'product.dart';
import 'rack.dart';

final rackKey = GlobalKey<RackScreenState>();

void main() {
  runApp(const OffdayApp());
}

class OffdayApp extends StatelessWidget {
  const OffdayApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Offday — New collection',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Inter',
        scaffoldBackgroundColor: Pal.bg,
        colorScheme: ColorScheme.fromSeed(seedColor: Pal.text, surface: Pal.bg),
        splashFactory: NoSplash.splashFactory,
        highlightColor: Colors.transparent,
      ),
      builder: (context, child) => ColoredBox(
        color: const Color(0xFFE9E2D8),
        child: Stack(children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: ClipRect(child: child),
            ),
          ),
          const Positioned.fill(child: TouchLayer()),
        ]),
      ),
      home: _Home(key: const ValueKey('home')),
    );
  }
}

class _Home extends StatefulWidget {
  const _Home({super.key});
  @override
  State<_Home> createState() => _HomeState();
}

class _HomeState extends State<_Home> {
  @override
  void initState() {
    super.initState();
    if (Uri.base.queryParameters.containsKey('demo')) {
      WidgetsBinding.instance.addPostFrameCallback((_) => runDemo());
    }
  }

  @override
  Widget build(BuildContext context) => RackScreen(key: rackKey);
}

Future<void> _wait(int ms) => Future<void>.delayed(Duration(milliseconds: ms));

Offset _center(GlobalKey k, [Offset Function(Size s)? at]) {
  final box = k.currentContext!.findRenderObject()! as RenderBox;
  return box.localToGlobal(at == null ? box.size.center(Offset.zero) : at(box.size));
}

Future<void> _tap(Offset p) async {
  touch.value = (p, null);
  await _wait(170);
}

/// Deterministic walkthrough used for recordings: `?demo=1`.
Future<void> runDemo() async {
  await _wait(1500);
  final rack = rackKey.currentState!;
  final c = rackKey.currentContext!.size!;
  // Browse the rail with a swipe.
  touch.value = (Offset(c.width * 0.82, c.height * 0.42), Offset(c.width * 0.22, c.height * 0.42));
  await _wait(250);
  await rack.scrollTo(rack.scrollForPiece(7), const Duration(milliseconds: 2100));
  await _wait(300);
  await _tap(rack.pieceCenter(8));
  rack.select(8); // Cocoa: turn it.
  await _wait(1900);
  touch.value = (Offset(c.width * 0.2, c.height * 0.42), Offset(c.width * 0.85, c.height * 0.42));
  await _wait(200);
  rack.select(null);
  await rack.scrollTo(0, const Duration(milliseconds: 1700));
  await _wait(350);
  await _tap(rack.pieceCenter(1));
  rack.select(1); // Heather.
  await _wait(1500);
  await _tap(rack.pieceCenter(1));
  rack.open(1); // Look closer.
  await _wait(1900);
  final pdp = productKey.currentState!;
  Offset dot(int i) => _center(railKey, (s) => Offset(s.width / 2 - 12, 17 + 34.0 * i));
  Offset size(int i) => _center(sizeKey, (s) => Offset(4 + (s.width - 8) / 4 * (i + 0.5), s.height / 2));
  await _tap(dot(1));
  pdp.setDye(1); // Cobalt
  await _wait(1700);
  await _tap(dot(2));
  pdp.setDye(2); // Tangerine
  await _wait(1500);
  await _tap(size(2));
  pdp.setSize(2);
  await _wait(650);
  await _tap(size(3));
  pdp.setSize(3);
  await _wait(900);
  final art = _center(artKey);
  touch.value = (art + const Offset(70, 0), art - const Offset(70, 0));
  await _wait(150);
  await pdp.turnTo(true);
  await _wait(1500);
  touch.value = (art - const Offset(70, 0), art + const Offset(70, 0));
  await _wait(150);
  await pdp.turnTo(false);
  await _wait(800);
  await _tap(_center(addKey));
  await pdp.addToBag();
  await _wait(700);
  await _tap(const Offset(36, 32));
  rackKey.currentContext!.mounted ? Navigator.of(rackKey.currentContext!).pop() : null;
  await _wait(800);
  rack.select(null);
  await _wait(1800);
}
