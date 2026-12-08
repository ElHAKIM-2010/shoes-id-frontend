import 'package:flutter/foundation.dart';

import '../models/shoe.dart';

class CartLine {
  final ShoeItem shoe;
  final String size;
  final int quantity;

  const CartLine({
    required this.shoe,
    required this.size,
    required this.quantity,
  });

  String get key => '${shoe.id}_$size';

  double get subtotal => shoe.price * quantity;
}

class CartProvider extends ChangeNotifier {
  final Map<String, CartLine> _lines = {};

  List<CartLine> get lines => _lines.values.toList(growable: false);
  bool get isEmpty => _lines.isEmpty;
  int get itemCount =>
      _lines.values.fold(0, (total, line) => total + line.quantity);
  double get subtotal =>
      _lines.values.fold(0, (total, line) => total + line.subtotal);

  int quantityOf(int shoeId, String size) =>
      _lines['${shoeId}_$size']?.quantity ?? 0;

  void add(ShoeItem shoe, String size) {
    if (!shoe.isAvailable) return;
    final key = '${shoe.id}_$size';
    final current = _lines[key]?.quantity ?? 0;
    if (current >= 99) return;

    _lines[key] = CartLine(shoe: shoe, size: size, quantity: current + 1);
    notifyListeners();
  }

  void increment(CartLine line) {
    final current = _lines[line.key];
    if (current == null || current.quantity >= 99) return;

    _lines[line.key] = CartLine(
      shoe: current.shoe,
      size: current.size,
      quantity: current.quantity + 1,
    );
    notifyListeners();
  }

  void decrement(CartLine line) {
    final current = _lines[line.key];
    if (current == null) return;

    if (current.quantity <= 1) {
      _lines.remove(line.key);
    } else {
      _lines[line.key] = CartLine(
        shoe: current.shoe,
        size: current.size,
        quantity: current.quantity - 1,
      );
    }
    notifyListeners();
  }

  void remove(CartLine line) {
    if (_lines.remove(line.key) != null) {
      notifyListeners();
    }
  }

  void clear() {
    if (_lines.isEmpty) return;
    _lines.clear();
    notifyListeners();
  }
}
