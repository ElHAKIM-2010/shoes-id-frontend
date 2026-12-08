import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shoesid/services/api_client.dart';
import 'package:shoesid/services/shoe_service.dart';
import 'package:shoesid/services/session_storage.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SessionStorage session;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    session = SessionStorage();
    await session.load();
  });

  test('creates shoe and returns inserted id', () async {
    late http.Request capturedRequest;
    final service = ShoeService(
      ApiClient(
        session,
        client: MockClient((request) async {
          capturedRequest = request;
          return http.Response(
            jsonEncode({'success': true, 'id': 12}),
            201,
            headers: {'content-type': 'application/json'},
          );
        }),
      ),
    );

    final id = await service.createShoe(
      name: '  Sepatu Shoes  ',
      description: '  Sepatu gula aren  ',
      price: 18000,
      imageUrl: '  ',
      category: ' Running ',
      isAvailable: true,
    );

    expect(id, 12);
    expect(capturedRequest.method, 'POST');
    expect(capturedRequest.url.path, '/api/shoes');
    expect(jsonDecode(capturedRequest.body), {
      'name': 'Sepatu Shoes',
      'description': 'Sepatu gula aren',
      'price': 18000,
      'image_url': null,
      'category': 'Running',
      'brand': 'Nike',
      'sizes': '40,41,42,43,44',
      'is_available': true,
    });
  });

  test('updates shoe through PUT endpoint', () async {
    late http.Request capturedRequest;
    final service = ShoeService(
      ApiClient(
        session,
        client: MockClient((request) async {
          capturedRequest = request;
          return http.Response(
            jsonEncode({'success': true}),
            200,
            headers: {'content-type': 'application/json'},
          );
        }),
      ),
    );

    await service.updateShoe(
      12,
      name: 'Matcha Latte',
      description: null,
      price: 22000,
      imageUrl: 'https://example.com/matcha.jpg',
      category: 'Lifestyle',
      isAvailable: false,
    );

    expect(capturedRequest.method, 'PUT');
    expect(capturedRequest.url.path, '/api/shoes/12');
    expect(jsonDecode(capturedRequest.body), {
      'name': 'Matcha Latte',
      'description': null,
      'price': 22000,
      'image_url': 'https://example.com/matcha.jpg',
      'category': 'Lifestyle',
      'brand': 'Nike',
      'sizes': '40,41,42,43,44',
      'is_available': false,
    });
  });

  test('deletes shoe through DELETE endpoint', () async {
    late http.Request capturedRequest;
    final service = ShoeService(
      ApiClient(
        session,
        client: MockClient((request) async {
          capturedRequest = request;
          return http.Response(
            jsonEncode({'success': true}),
            200,
            headers: {'content-type': 'application/json'},
          );
        }),
      ),
    );

    await service.deleteShoe(12);

    expect(capturedRequest.method, 'DELETE');
    expect(capturedRequest.url.path, '/api/shoes/12');
    expect(capturedRequest.body, isEmpty);
  });
}
