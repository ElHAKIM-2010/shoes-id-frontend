import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shoesid/models/shoe.dart';
import 'package:shoesid/providers/auth_provider.dart';
import 'package:shoesid/screens/customer/customer_home_screen.dart';
import 'package:shoesid/screens/shoe_detail_screen.dart';
import 'package:shoesid/services/api_client.dart';
import 'package:shoesid/services/auth_service.dart';
import 'package:shoesid/services/shoe_service.dart';
import 'package:shoesid/services/session_storage.dart';
import 'package:shoesid/widgets/shoe_card.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeShoeService extends ShoeService {
  final List<ShoeItem> shoes;

  _FakeShoeService(this.shoes) : super(ApiClient(SessionStorage()));

  @override
  Future<List<ShoeItem>> fetchShoes() async => shoes;
}

void main() {
  testWidgets('customer can open shoe details', (tester) async {
    tester.view.physicalSize = const Size(800, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    final session = SessionStorage();
    await session.load();
    final shoes = [
      ShoeItem(
        id: 1,
        name: 'Americano',
        description: 'Sepatu hitam klasik',
        price: 15000,
        imageUrl: null,
        category: 'Running',
        isAvailable: true,
        createdAt: null,
      ),
    ];

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthProvider>(
            create: (_) =>
                AuthProvider(AuthService(ApiClient(session), session)),
          ),
          Provider<ShoeService>.value(value: _FakeShoeService(shoes)),
        ],
        child: const MaterialApp(home: CustomerHomeScreen()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ShoeCard, 'Americano'));
    await tester.pumpAndSettle();

    expect(find.byType(ShoeDetailScreen), findsOneWidget);
    expect(find.text('Detail Sepatu'), findsOneWidget);
    expect(find.text('Sepatu hitam klasik'), findsOneWidget);
    expect(find.text('Sepatu ini tersedia untuk dibeli.'), findsOneWidget);
    expect(find.text('Edit Sepatu'), findsNothing);

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.byType(CustomerHomeScreen), findsOneWidget);
  });

  testWidgets('filters real shoe list by search query', (tester) async {
    tester.view.physicalSize = const Size(800, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    final session = SessionStorage();
    await session.load();

    final shoes = [
      ShoeItem(
        id: 1,
        name: 'Americano',
        description: 'Sepatu hitam klasik',
        price: 15000,
        imageUrl: null,
        category: 'Running',
        isAvailable: true,
        createdAt: null,
      ),
      ShoeItem(
        id: 2,
        name: 'Matcha Latte',
        description: 'Matcha creamy',
        price: 22000,
        imageUrl: null,
        category: 'Lifestyle',
        isAvailable: true,
        createdAt: null,
      ),
    ];

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthProvider>(
            create: (_) =>
                AuthProvider(AuthService(ApiClient(session), session)),
          ),
          Provider<ShoeService>.value(value: _FakeShoeService(shoes)),
        ],
        child: const MaterialApp(home: CustomerHomeScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.widgetWithText(ShoeCard, 'Americano'), findsOneWidget);
    expect(find.widgetWithText(ShoeCard, 'Matcha Latte'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Americano');
    await tester.pumpAndSettle();

    expect(find.widgetWithText(ShoeCard, 'Americano'), findsOneWidget);
    expect(find.widgetWithText(ShoeCard, 'Matcha Latte'), findsNothing);
    expect(find.text('1 sepatu'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'tidak ada');
    await tester.pumpAndSettle();

    expect(find.text('Gak ketemu'), findsOneWidget);

    await tester.ensureVisible(find.text('Reset filter'));
    await tester.tap(find.text('Reset filter'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(ShoeCard, 'Americano'), findsOneWidget);
    expect(find.widgetWithText(ShoeCard, 'Matcha Latte'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Lifestyle'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(ShoeCard, 'Matcha Latte'), findsOneWidget);
    expect(find.widgetWithText(ShoeCard, 'Americano'), findsNothing);
    expect(find.text('1 sepatu'), findsOneWidget);
  });
}
