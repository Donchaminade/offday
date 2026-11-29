import 'package:flutter/material.dart';

class Pal {
  static const bg = Color(0xFFF5F0E9);
  static const bgTop = Color(0xFFF8F4EE);
  static const text = Color(0xFF1B1A18);
  static const muted = Color(0xFF8E8A84);
  static const faint = Color(0xFFB9B4AD);
  static const line = Color(0xFFE3DDD4);
  static const black = Color(0xFF141312);
}

class Piece {
  final int number;
  final String name;
  final int price;
  final Color tint;
  final bool whiteStrings;
  const Piece(this.number, this.name, this.price, this.tint, {this.whiteStrings = true});
  String get title => '$name Hoodie';
  String get priceLabel => '\$$price.00';
}

/// Heather is the undyed base garment.
const heather = Color(0xFFC4C4C6);

const pieces = <Piece>[
  Piece(1, 'Charcoal', 89, Color(0xFF39393B)),
  Piece(2, 'Heather', 79, heather),
  Piece(3, 'Royal', 95, Color(0xFF233987)),
  Piece(4, 'Forest', 92, Color(0xFF2C5236)),
  Piece(5, 'Oat', 85, Color(0xFFE6DDCB)),
  Piece(6, 'Burgundy', 88, Color(0xFF8E1B27)),
  Piece(7, 'Slate', 82, Color(0xFF6E7277)),
  Piece(8, 'Sage', 69, Color(0xFFA9BCA2)),
  Piece(9, 'Cocoa', 84, Color(0xFF6B452F)),
  Piece(10, 'Ivory', 89, Color(0xFFF4F1EA)),
];

class Dye {
  final String name;
  final Color? color; // null = the piece's original colour
  const Dye(this.name, this.color);
}

const dyes = <Dye>[
  Dye('Original', null),
  Dye('Cobalt', Color(0xFF1652FF)),
  Dye('Tangerine', Color(0xFFFF7A0E)),
  Dye('Pink', Color(0xFFE5197A)),
];

class SizeSpec {
  final String label;
  final int chest;
  final int length;
  const SizeSpec(this.label, this.chest, this.length);
}

const sizes = <SizeSpec>[
  SizeSpec('S', 54, 68),
  SizeSpec('M', 57, 70),
  SizeSpec('L', 60, 72),
  SizeSpec('XL', 63, 74),
];

class BagLine {
  final Piece piece;
  final Dye dye;
  final SizeSpec size;
  int qty;
  BagLine(this.piece, this.dye, this.size, [this.qty = 1]);
  String get key => '${piece.number}-${dye.name}-${size.label}';
  String get colorName => dye.color == null ? piece.name : dye.name;
}

/// Tiny app state: the bag.
class Bag extends ChangeNotifier {
  final lines = <BagLine>[];
  int get count => lines.fold(0, (a, l) => a + l.qty);
  int get total => lines.fold(0, (a, l) => a + l.qty * l.piece.price);
  void add(Piece p, Dye d, SizeSpec s) {
    final k = '${p.number}-${d.name}-${s.label}';
    final i = lines.indexWhere((l) => l.key == k);
    if (i >= 0) {
      lines[i].qty++;
    } else {
      lines.add(BagLine(p, d, s));
    }
    notifyListeners();
  }

  void setQty(BagLine l, int q) {
    if (q <= 0) {
      lines.remove(l);
    } else {
      l.qty = q;
    }
    notifyListeners();
  }

  void clear() {
    lines.clear();
    notifyListeners();
  }
}

final bag = Bag();

String money(int v) => '\$$v.00';
