import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shoesid/models/shoe.dart';
import 'package:shoesid/models/user.dart';
import 'package:shoesid/providers/auth_provider.dart';
import 'package:shoesid/screens/admin/admin_home_screen.dart';
import 'package:shoesid/screens/admin/admin_shoe_form_screen.dart';
import 'package:shoesid/screens/shoe_detail_screen.dart';
import 'package:shoesid/services/api_client.dart';
import 'package:shoesid/services/auth_service.dart';
import 'package:shoesid/services/shoe_service.dart';
import 'package:shoesid/services/session_storage.dart';
import 'package:shoesid/widgets/primary_button.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAuthService extends AuthService {
  _FakeAuthService(SessionStorage session)
    : super(
        ApiClient(
          session,
          client: MockClient((_) async => http.Response('{}', 200)),
        ),
        session,
      );

  @override
  bool get hasSession => false;

  @override
  Future<AppUser> login(String email, String password) async {
    return const AppUser(
      id: 9,
      name: 'Admin Shoes.id',
      email: 'admin@example.com',
      role: 'admin',
    );
  }
}

class _FakeShoeService extends ShoeService {
  final List<ShoeItem> shoes;

  _FakeShoeService(this.shoes, SessionStorage session)
    : super(ApiClient(session));

  @override
  Future<List<ShoeItem>> fetchShoes() async => List<ShoeItem>.of(shoes);

  @override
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
    final shoe = ShoeItem(
      id: 99,
      name: name,
      description: description,
      price: price,
      imageUrl: imageUrl,
      category: category,
      brand: brand,
      sizes: sizes
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList(),
      isAvailable: isAvailable,
      createdAt: null,
    );
    shoes.add(shoe);
    return shoe.id;
  }

  @override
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
    final index = shoes.indexWhere((shoe) => shoe.id == id);
    shoes[index] = ShoeItem(
      id: id,
      name: name,
      description: description,
      price: price,
      imageUrl: imageUrl,
      category: category,
      brand: brand,
      sizes: sizes
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList(),
      isAvailable: isAvailable,
      createdAt: shoes[index].createdAt,
    );
  }

  @override
  Future<void> deleteShoe(int id) async {
    shoes.removeWhere((shoe) => shoe.id == id);
  }
}

ShoeItem _shoe({
  required int id,
  required String name,
  required double price,
  required String category,
  bool isAvailable = true,
}) {
  return ShoeItem(
    id: id,
    name: name,
    description: 'Deskripsi $name',
    price: price,
    imageUrl: null,
    category: category,
    isAvailable: isAvailable,
    createdAt: null,
  );
}

Future<_FakeShoeService> _pumpAdminHome(WidgetTester tester) async {
  tester.view.physicalSize = const Size(800, 1200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  SharedPreferences.setMockInitialValues({});
  final session = SessionStorage();
  await session.load();
  final auth = AuthProvider(_FakeAuthService(session));
  await auth.login('admin@example.com', 'rahasia123');
  final shoeService = _FakeShoeService([
    _shoe(id: 1, name: 'Americano', price: 15000, category: 'Running'),
    _shoe(id: 2, name: 'Matcha Latte', price: 22000, category: 'Lifestyle'),
  ], session);

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>.value(value: auth),
        Provider<ShoeService>.value(value: shoeService),
      ],
      child: const MaterialApp(home: AdminHomeScreen()),
    ),
  );
  await tester.pumpAndSettle();

  return shoeService;
}

void main() {
  testWidgets('admin can open details and edit from there', (tester) async {
    final shoeService = await _pumpAdminHome(tester);

    await tester.tap(find.text('Americano'));
    await tester.pumpAndSettle();

    expect(find.byType(ShoeDetailScreen), findsOneWidget);
    expect(find.text('Detail Sepatu'), findsOneWidget);
    expect(find.text('Deskripsi Americano'), findsOneWidget);

    await tester.ensureVisible(find.text('Edit Sepatu'));
    await tester.tap(find.text('Edit Sepatu'));
    await tester.pumpAndSettle();

    expect(find.byType(AdminShoeFormScreen), findsOneWidget);
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(2), '18000');
    await tester.tap(find.byType(PrimaryButton));
    await tester.pumpAndSettle();

    expect(find.byType(ShoeDetailScreen), findsNothing);
    expect(find.byType(AdminHomeScreen), findsOneWidget);
    expect(shoeService.shoes.first.price, 18000);
  });

  testWidgets('sepatu shoe uses the local photo when URL is empty', (
    tester,
  ) async {
    await _pumpAdminHome(tester);

    final localPhoto = find.byWidgetPredicate(
      (widget) =>
          widget is Image &&
          widget.image is AssetImage &&
          (widget.image as AssetImage).assetName ==
              'assets/images/shoes.jpg',
    );
    expect(localPhoto, findsWidgets);

    await tester.tap(find.text('Americano'));
    await tester.pumpAndSettle();

    expect(localPhoto, findsWidgets);
  });

  testWidgets('admin sees guidance when photo URL is not a direct image', (
    tester,
  ) async {
    await _pumpAdminHome(tester);
    await tester.tap(find.text('Tambah'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(
      fields.at(4),
      'https://example.com/blog/artikel-sepatu',
    );
    await tester.pumpAndSettle();

    expect(find.text('Foto belum bisa dimuat'), findsOneWidget);
    expect(find.textContaining('Klik kanan foto'), findsOneWidget);
  });

  testWidgets('admin can create a shoe', (tester) async {
    final shoeService = await _pumpAdminHome(tester);

    await tester.tap(find.text('Tambah'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Sepatu Baru');
    await tester.enterText(fields.at(1), 'Running');
    await tester.enterText(fields.at(2), '16000');
    await tester.enterText(fields.at(3), 'Sepatu racikan baru');
    await tester.tap(find.byType(PrimaryButton));
    await tester.pumpAndSettle();

    expect(find.text('Sepatu Baru'), findsOneWidget);
    expect(shoeService.shoes.any((shoe) => shoe.name == 'Sepatu Baru'), isTrue);
  });

  testWidgets('admin can edit a shoe and mark it unavailable', (tester) async {
    final shoeService = await _pumpAdminHome(tester);

    await tester.ensureVisible(find.byTooltip('Edit Americano'));
    await tester.tap(find.byTooltip('Edit Americano'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Americano Premium');
    await tester.enterText(fields.at(2), '17000');
    await tester.tap(find.byType(SwitchListTile));
    await tester.tap(find.byType(PrimaryButton));
    await tester.pumpAndSettle();

    expect(find.text('Americano Premium'), findsOneWidget);
    expect(find.text('Habis'), findsOneWidget);
    expect(shoeService.shoes.first.price, 17000);
    expect(shoeService.shoes.first.isAvailable, isFalse);
  });

  testWidgets('admin can delete a shoe after confirmation', (tester) async {
    final shoeService = await _pumpAdminHome(tester);

    await tester.ensureVisible(find.byTooltip('Hapus Americano'));
    await tester.tap(find.byTooltip('Hapus Americano'));
    await tester.pumpAndSettle();

    expect(find.text('Hapus sepatu ini?'), findsOneWidget);
    await tester.tap(find.text('Hapus'));
    await tester.pumpAndSettle();

    expect(find.text('Americano'), findsNothing);
    expect(shoeService.shoes.any((shoe) => shoe.id == 1), isFalse);
  });
}
