import 'package:flutter_test/flutter_test.dart';
import 'package:shoesid/models/shoe.dart';

void main() {
  test('parses shoe fields returned by MySQL API', () {
    final shoe = ShoeItem.fromJson({
      'id': 3,
      'name': 'Americano',
      'description': 'Sepatu hitam klasik',
      'price': '15000.00',
      'image_url': '',
      'category': 'Running',
      'is_available': 1,
      'created_at': '2026-11-21T04:14:11.000Z',
    });

    expect(shoe.id, 3);
    expect(shoe.name, 'Americano');
    expect(shoe.price, 15000);
    expect(shoe.category, 'Running');
    expect(shoe.isAvailable, isTrue);
    expect(shoe.imageUrl, isNull);
    expect(shoe.createdAt?.year, 2026);
  });

  test('parses unavailable shoe with empty description', () {
    final shoe = ShoeItem.fromJson({
      'id': 9,
      'name': 'Es Teh',
      'description': null,
      'price': 10000,
      'image_url': null,
      'category': 'Lifestyle',
      'is_available': 0,
      'created_at': null,
    });

    expect(shoe.isAvailable, isFalse);
    expect(shoe.description, isNull);
    expect(shoe.imageUrl, isNull);
    expect(shoe.createdAt, isNull);
  });
}
