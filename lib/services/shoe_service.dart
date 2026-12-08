import '../models/shoe.dart';
import 'api_client.dart';
import 'api_exception.dart';

class ShoeService {
  final ApiClient _api;

  ShoeService(this._api);

  Future<List<ShoeItem>> fetchShoes() async {
    final response = await _api.get('/api/shoes');
    final data = response['data'];

    if (data is! List) {
      throw const ApiException('Daftar sepatu tidak dapat dibaca');
    }

    return data
        .whereType<Map>()
        .map((item) => ShoeItem.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  Future<ShoeItem> fetchShoeById(int id) async {
    final response = await _api.get('/api/shoes/$id');
    final data = response['data'];

    if (data is! Map<String, dynamic>) {
      throw const ApiException('Detail sepatu tidak dapat dibaca');
    }

    return ShoeItem.fromJson(data);
  }

  Future<int> createShoe({
    required String name,
    String? description,
    required double price,
    String? imageUrl,
    required String category,
    String brand = 'Nike',
    String sizes = '40,41,42,43,44',
    bool isAvailable = true,
  }) async {
    final response = await _api.post(
      '/api/shoes',
      body: _shoePayload(
        name: name,
        description: description,
        price: price,
        imageUrl: imageUrl,
        category: category,
        brand: brand,
        sizes: sizes,
        isAvailable: isAvailable,
      ),
    );
    final id = int.tryParse(response['id']?.toString() ?? '');

    if (id == null) {
      throw const ApiException('ID sepatu baru tidak diterima dari server');
    }

    return id;
  }

  Future<void> updateShoe(
    int id, {
    required String name,
    String? description,
    required double price,
    String? imageUrl,
    required String category,
    required bool isAvailable,
    String brand = 'Nike',
    String sizes = '40,41,42,43,44',
  }) async {
    await _api.put(
      '/api/shoes/$id',
      body: _shoePayload(
        name: name,
        description: description,
        price: price,
        imageUrl: imageUrl,
        category: category,
        brand: brand,
        sizes: sizes,
        isAvailable: isAvailable,
      ),
    );
  }

  Future<void> deleteShoe(int id) async {
    await _api.delete('/api/shoes/$id');
  }

  Map<String, dynamic> _shoePayload({
    required String name,
    String? description,
    required double price,
    String? imageUrl,
    required String category,
    String brand = 'Nike',
    String sizes = '40,41,42,43,44',
    required bool isAvailable,
  }) {
    final cleanDescription = description?.trim();
    final cleanImageUrl = imageUrl?.trim();
    final cleanBrand = brand.trim();
    final cleanSizes = sizes.trim();

    return {
      'name': name.trim(),
      'description': cleanDescription == null || cleanDescription.isEmpty
          ? null
          : cleanDescription,
      'price': price,
      'image_url': cleanImageUrl == null || cleanImageUrl.isEmpty
          ? null
          : cleanImageUrl,
      'category': category.trim(),
      'brand': cleanBrand.isEmpty ? 'Nike' : cleanBrand,
      'sizes': cleanSizes.isEmpty ? '40,41,42,43,44' : cleanSizes,
      'is_available': isAvailable,
    };
  }
}
