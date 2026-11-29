import 'package:flutter/material.dart';

import 'common.dart';
import 'data.dart';
import 'hoodie.dart';

Future<T?> _sheet<T>(BuildContext context, Widget Function(BuildContext) b) => showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Pal.bg,
      barrierColor: const Color(0x55000000),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
      builder: (c) => SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(c).height * 0.86),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              margin: const EdgeInsets.only(top: 10, bottom: 6),
              width: 36,
              height: 4,
              decoration: BoxDecoration(color: const Color(0xFFD9D3CA), borderRadius: BorderRadius.circular(2)),
            ),
            Flexible(child: b(c)),
          ]),
        ),
      ),
    );

class _Thumb extends StatelessWidget {
  const _Thumb(this.piece, {this.dye});
  final Piece piece;
  final Dye? dye;
  @override
  Widget build(BuildContext context) => Container(
        width: 56,
        height: 64,
        decoration: BoxDecoration(color: const Color(0xFFEDE7DE), borderRadius: BorderRadius.circular(12)),
        clipBehavior: Clip.antiAlias,
        child: OverflowBox(
          maxWidth: 74,
          maxHeight: 99,
          alignment: const Alignment(0, -0.35),
          child: HoodieArt(piece: piece, turn: 1, dye: dye, shadow: false),
        ),
      );
}

void showSearchSheet(BuildContext context, ValueChanged<int> onOpen) {
  _sheet<void>(context, (c) => _SearchBody(onOpen: (i) {
        Navigator.of(c).pop();
        onOpen(i);
      }));
}

class _SearchBody extends StatefulWidget {
  const _SearchBody({required this.onOpen});
  final ValueChanged<int> onOpen;
  @override
  State<_SearchBody> createState() => _SearchBodyState();
}

class _SearchBodyState extends State<_SearchBody> {
  String q = '';
  @override
  Widget build(BuildContext context) {
    final hits = [
      for (var i = 0; i < pieces.length; i++)
        if (pieces[i].title.toLowerCase().contains(q.toLowerCase())) i
    ];
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 6, 20, 16 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Search', style: serif(28)),
        const SizedBox(height: 12),
        TextField(
          autofocus: false,
          onChanged: (v) => setState(() => q = v),
          cursorColor: Pal.text,
          style: sans(14),
          decoration: InputDecoration(
            hintText: 'Charcoal, sage, cocoa…',
            hintStyle: sans(14, color: Pal.faint),
            prefixIcon: const Icon(Icons.search, size: 19, color: Pal.muted),
            filled: true,
            fillColor: Colors.white.withValues(alpha: 0.7),
            contentPadding: const EdgeInsets.symmetric(vertical: 12),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: const BorderSide(color: Pal.line)),
            enabledBorder:
                OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: const BorderSide(color: Pal.line)),
            focusedBorder:
                OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: const BorderSide(color: Pal.text)),
          ),
        ),
        const SizedBox(height: 10),
        Flexible(
          child: hits.isEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: 28),
                  child: Center(child: Text('No piece matches “$q”.', style: sans(13, color: Pal.muted))),
                )
              : ListView(shrinkWrap: true, children: [
                  for (final i in hits)
                    Tap(
                      onTap: () => widget.onOpen(i),
                      label: pieces[i].title,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(children: [
                          _Thumb(pieces[i]),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(pieces[i].title, style: serif(20)),
                              Text('${pieces[i].number.toString().padLeft(2, '0')} / ${pieces.length}',
                                  style: caps(9, ls: 1.4)),
                            ]),
                          ),
                          Text(pieces[i].priceLabel, style: sans(13)),
                        ]),
                      ),
                    ),
                ]),
        ),
      ]),
    );
  }
}

void showAccountSheet(BuildContext context) {
  _sheet<void>(
    context,
    (c) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 20),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Account', style: serif(28)),
        const SizedBox(height: 4),
        Text('Signed in as guest', style: sans(12.5, color: Pal.muted)),
        const SizedBox(height: 14),
        for (final (icon, label, msg) in [
          (Icons.receipt_long_outlined, 'Orders', 'No orders yet.'),
          (Icons.favorite_border, 'Saved pieces', 'Nothing saved yet.'),
          (Icons.straighten, 'Size guide', 'S 54/68 · M 57/70 · L 60/72 · XL 63/74 cm'),
          (Icons.local_shipping_outlined, 'Shipping & returns', 'Free returns within 30 days.'),
        ])
          Tap(
            label: label,
            onTap: () => toast(c, msg),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Pal.line))),
              child: Row(children: [
                Icon(icon, size: 19, color: Pal.text),
                const SizedBox(width: 14),
                Expanded(child: Text(label, style: sans(14))),
                const Icon(Icons.chevron_right, size: 18, color: Pal.faint),
              ]),
            ),
          ),
      ]),
    ),
  );
}

void showBagSheet(BuildContext context) {
  _sheet<void>(context, (c) => const _BagBody());
}

class _BagBody extends StatelessWidget {
  const _BagBody();
  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: bag,
      builder: (context, _) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 6, 20, 18),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text('Bag', style: serif(28)),
            const SizedBox(width: 10),
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text('${bag.count} ${bag.count == 1 ? 'piece' : 'pieces'}', style: sans(12, color: Pal.muted)),
            ),
          ]),
          const SizedBox(height: 10),
          if (bag.lines.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 30),
              child: Center(child: Text('Your bag is empty.', style: sans(13, color: Pal.muted))),
            )
          else
            Flexible(
              child: ListView(shrinkWrap: true, children: [
                for (final l in bag.lines)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    child: Row(children: [
                      _Thumb(l.piece, dye: l.dye),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(l.piece.title, style: serif(19)),
                          Text('${l.colorName} · ${l.size.label}', style: sans(11.5, color: Pal.muted)),
                        ]),
                      ),
                      _Qty(l),
                      const SizedBox(width: 12),
                      SizedBox(width: 58, child: Text(money(l.piece.price * l.qty), textAlign: TextAlign.right, style: sans(13))),
                    ]),
                  ),
              ]),
            ),
          const SizedBox(height: 10),
          Container(height: 1, color: Pal.line),
          const SizedBox(height: 12),
          Row(children: [
            Text('Subtotal', style: sans(13, color: Pal.muted)),
            const Spacer(),
            Text(money(bag.total), style: sans(15, w: FontWeight.w600)),
          ]),
          const SizedBox(height: 14),
          Tap(
            label: 'Checkout',
            onTap: () {
              if (bag.lines.isEmpty) {
                toast(context, 'Add a piece first.');
                return;
              }
              Navigator.of(context).pop();
              bag.clear();
              toast(context, 'Order placed. Thank you!');
            },
            child: Container(
              height: 52,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: bag.lines.isEmpty ? const Color(0xFFBDB8B0) : Pal.black,
                borderRadius: BorderRadius.circular(26),
              ),
              child: Text('Checkout', style: sans(14, color: Colors.white, w: FontWeight.w600)),
            ),
          ),
        ]),
      ),
    );
  }
}

class _Qty extends StatelessWidget {
  const _Qty(this.l);
  final BagLine l;
  @override
  Widget build(BuildContext context) {
    Widget b(IconData i, int d) => Tap(
          label: d > 0 ? 'More' : 'Less',
          onTap: () => bag.setQty(l, l.qty + d),
          child: Padding(padding: const EdgeInsets.all(6), child: Icon(i, size: 14, color: Pal.text)),
        );
    return Container(
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), border: Border.all(color: Pal.line)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        b(Icons.remove, -1),
        Text('${l.qty}', style: sans(12.5)),
        b(Icons.add, 1),
      ]),
    );
  }
}
