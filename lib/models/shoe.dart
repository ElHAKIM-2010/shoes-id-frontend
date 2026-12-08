class ShoeItem {
  final int id;
  final String name;
  final String? description;
  final double price;
  final String? imageUrl;
  final String category;
  final String brand;
  final List<String> sizes;
  final bool isAvailable;
  final DateTime? createdAt;

  const ShoeItem({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.category,
    this.brand = 'Nike',
    this.sizes = const ['40', '41', '42', '43', '44'],
    required this.isAvailable,
    required this.createdAt,
  });

  factory ShoeItem.fromJson(Map<String, dynamic> json) {
    final rawImage = json['image_url']?.toString().trim();
    final rawDescription = json['description']?.toString().trim();
    final rawCreatedAt = json['created_at']?.toString();
    final rawBrand = json['brand']?.toString().trim();
    final rawSizes = json['sizes'];
    final parsedSizes = <String>[];
    if (rawSizes is List) {
      for (final value in rawSizes) {
        final token = value.toString().trim();
        if (token.isNotEmpty && !parsedSizes.contains(token)) {
          parsedSizes.add(token);
        }
      }
    } else if (rawSizes != null) {
      for (final token in rawSizes.toString().split(',')) {
        final trimmed = token.trim();
        if (trimmed.isNotEmpty && !parsedSizes.contains(trimmed)) {
          parsedSizes.add(trimmed);
        }
      }
    }

    return ShoeItem(
      id: int.parse(json['id'].toString()),
      name: json['name'].toString(),
      description: rawDescription == null || rawDescription.isEmpty
          ? null
          : rawDescription,
      price: double.parse(json['price'].toString()),
      imageUrl: rawImage == null || rawImage.isEmpty ? null : rawImage,
      category: json['category']?.toString() ?? 'Lainnya',
      brand: rawBrand == null || rawBrand.isEmpty ? 'Nike' : rawBrand,
      sizes: parsedSizes.isEmpty
          ? const ['40', '41', '42', '43', '44']
          : parsedSizes,
      isAvailable:
          json['is_available'] == true ||
          json['is_available'] == 1 ||
          json['is_available'] == '1' ||
          json['is_available'] == 'true',
      createdAt: rawCreatedAt == null ? null : DateTime.tryParse(rawCreatedAt),
    );
  }
}
