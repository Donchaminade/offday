import 'package:flutter/material.dart';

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
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: ClipRect(child: child),
          ),
        ),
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

/// Deterministic walkthrough used for recordings: `?demo=1`.
Future<void> runDemo() async {
  await _wait(1400);
  final rack = rackKey.currentState!;
  // Browse the rail.
  await rack.scrollTo(rack.scrollForPiece(7), const Duration(milliseconds: 2200));
  await _wait(250);
  rack.select(8); // Cocoa: turn it.
  await _wait(1700);
  rack.select(null);
  await _wait(350);
  await rack.scrollTo(0, const Duration(milliseconds: 1700));
  await _wait(300);
  rack.select(1); // Heather.
  await _wait(1500);
  rack.open(1); // Look closer.
  await _wait(1900);
  final pdp = productKey.currentState!;
  pdp.setDye(1); // Cobalt
  await _wait(1700);
  pdp.setDye(2); // Tangerine
  await _wait(1500);
  pdp.setSize(2);
  await _wait(650);
  pdp.setSize(3);
  await _wait(900);
  await pdp.turnTo(true);
  await _wait(1500);
  await pdp.turnTo(false);
  await _wait(700);
  await pdp.addToBag();
  await _wait(900);
}
