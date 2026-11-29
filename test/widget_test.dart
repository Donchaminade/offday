import 'package:flutter_test/flutter_test.dart';
import 'package:offday/data.dart';

void main() {
  test('ten pieces, four sizes, four dyes', () {
    expect(pieces.length, 10);
    expect(pieces[1].title, 'Heather Hoodie');
    expect(pieces[1].priceLabel, r'$79.00');
    expect(sizes.map((s) => s.label).toList(), ['S', 'M', 'L', 'XL']);
    expect(dyes.map((d) => d.name).toList(), ['Original', 'Cobalt', 'Tangerine', 'Pink']);
  });

  test('bag merges identical lines', () {
    final b = Bag();
    b.add(pieces[1], dyes[2], sizes[3]);
    b.add(pieces[1], dyes[2], sizes[3]);
    expect(b.count, 2);
    expect(b.total, 158);
  });
}
