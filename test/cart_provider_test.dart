import 'package:flutter_test/flutter_test.dart';
import 'package:shoesid/models/shoe.dart';
import 'package:shoesid/providers/cart_provider.dart';

ShoeItem _shoe({
  required int id,
  required String name,
  required double price,
  bool isAvailable = true,
}) {
  return ShoeItem(
    id: id,
    name: name,
    description: null,
    price: price,
    imageUrl: null,
    category: 'Running',
    isAvailable: isAvailable,
    createdAt: null,
  );
}

void main() {
  test('adds available shoes and calculates quantities and subtotal', () {
    final cart = CartProvider();
    final americano = _shoe(id: 1, name: 'Nike Air Max', price: 16000);
    final matcha = _shoe(id: 2, name: 'Nike Dunk', price: 23000);

    cart.add(americano, '42');
    cart.add(americano, '42');
    cart.add(matcha, '42');

    expect(cart.itemCount, 3);
    expect(cart.quantityOf(1, '42'), 2);
    expect(cart.subtotal, 55000);
    expect(cart.lines, hasLength(2));
  });

  test('ignores unavailable shoes and caps quantity at 99', () {
    final cart = CartProvider();
    final unavailable = _shoe(
      id: 1,
      name: 'Sepatu Habis',
      price: 10000,
      isAvailable: false,
    );
    final available = _shoe(id: 2, name: 'Sepatu Aktif', price: 10000);

    cart.add(unavailable, '42');
    expect(cart.isEmpty, isTrue);

    for (var index = 0; index < 105; index++) {
      cart.add(available, '42');
    }
    expect(cart.quantityOf(2, '42'), 99);
    expect(cart.itemCount, 99);
  });

  test('decrements to removal and clears all lines', () {
    final cart = CartProvider();
    final shoe = _shoe(id: 1, name: 'Nike Air Max', price: 16000);

    cart.add(shoe, '42');
    cart.add(shoe, '42');
    cart.decrement(cart.lines.single);
    expect(cart.quantityOf(shoe.id, '42'), 1);

    cart.decrement(cart.lines.single);
    expect(cart.isEmpty, isTrue);
    expect(cart.subtotal, 0);

    cart.add(shoe, '42');
    cart.clear();
    expect(cart.lines, isEmpty);
  });
}
