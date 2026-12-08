import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shoesid/models/shoe.dart';
import 'package:shoesid/models/order.dart';
import 'package:shoesid/models/user.dart';
import 'package:shoesid/providers/auth_provider.dart';
import 'package:shoesid/providers/cart_provider.dart';
import 'package:shoesid/screens/admin/admin_dashboard_screen.dart';
import 'package:shoesid/screens/admin/admin_home_screen.dart';
import 'package:shoesid/screens/admin/admin_orders_screen.dart';
import 'package:shoesid/screens/admin/admin_payments_screen.dart';
import 'package:shoesid/screens/admin/admin_shell.dart';
import 'package:shoesid/screens/customer/account_screen.dart';
import 'package:shoesid/screens/customer/cart_screen.dart';
import 'package:shoesid/screens/customer/customer_shell.dart';
import 'package:shoesid/services/api_client.dart';
import 'package:shoesid/services/auth_service.dart';
import 'package:shoesid/services/shoe_service.dart';
import 'package:shoesid/services/order_service.dart';
import 'package:shoesid/services/payment_service.dart';
import 'package:shoesid/services/session_storage.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAuthService extends AuthService {
  final String role;

  _FakeAuthService(SessionStorage session, this.role)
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
    return AppUser(id: 9, name: 'Shoes User', email: email, role: role);
  }
}

class _FakeShoeService extends ShoeService {
  final List<ShoeItem> shoes;

  _FakeShoeService(this.shoes, SessionStorage session)
    : super(ApiClient(session));

  @override
  Future<List<ShoeItem>> fetchShoes() async => shoes;
}

class _FakeOrderService extends OrderService {
  _FakeOrderService(SessionStorage session) : super(ApiClient(session));

  @override
  Future<List<Order>> fetchOrders() async => [];
}

class _FakePaymentService extends PaymentService {
  _FakePaymentService(SessionStorage session) : super(ApiClient(session));

  @override
  Future<List<PendingPayment>> fetchPendingPayments() async => [];
}

Future<CartProvider> _pumpShell(
  WidgetTester tester,
  Widget shell,
  String role,
) async {
  tester.view.physicalSize = const Size(800, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  SharedPreferences.setMockInitialValues({});
  final session = SessionStorage();
  await session.load();
  final auth = AuthProvider(_FakeAuthService(session, role));
  await auth.login('shoes@example.com', 'rahasia123');
  final cart = CartProvider();
  final shoes = [
    ShoeItem(
      id: 1,
      name: 'Americano',
      description: 'Sepatu hitam klasik',
      price: 16000,
      imageUrl: null,
      category: 'Running',
      isAvailable: true,
      createdAt: null,
    ),
  ];

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>.value(value: auth),
        ChangeNotifierProvider<CartProvider>.value(value: cart),
        Provider<ShoeService>.value(value: _FakeShoeService(shoes, session)),
        Provider<OrderService>.value(value: _FakeOrderService(session)),
        Provider<PaymentService>.value(value: _FakePaymentService(session)),
      ],
      child: MaterialApp(home: shell),
    ),
  );
  await tester.pumpAndSettle();
  return cart;
}

Future<void> _openTab(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label)),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  testWidgets('customer bottom navigation opens cart and account', (
    tester,
  ) async {
    final cart = await _pumpShell(tester, const CustomerShell(), 'customer');

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Beranda'), findsOneWidget);
    expect(find.text('Pesanan'), findsOneWidget);

    cart.add(
      ShoeItem(
        id: 1,
        name: 'Nike Air Max',
        description: null,
        price: 16000,
        imageUrl: null,
        category: 'Running',
        isAvailable: true,
        createdAt: null,
      ),
      '42',
    );
    await tester.pump();

    expect(
      find.descendant(of: find.byType(NavigationBar), matching: find.text('1')),
      findsOneWidget,
    );

    await _openTab(tester, 'Keranjang');
    expect(find.byType(CartScreen), findsOneWidget);
    expect(find.text('Nike Air Max'), findsOneWidget);

    await _openTab(tester, 'Akun');
    expect(find.byType(AccountScreen), findsOneWidget);
    expect(find.text('Shoes User'), findsOneWidget);
  });

  testWidgets('admin bottom navigation opens operational tabs', (tester) async {
    await _pumpShell(tester, const AdminShell(), 'admin');

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(AdminDashboardScreen), findsOneWidget);

    await _openTab(tester, 'Sepatu');
    expect(find.byType(AdminHomeScreen), findsOneWidget);

    await _openTab(tester, 'Pesanan');
    expect(find.byType(AdminOrdersScreen), findsOneWidget);

    await _openTab(tester, 'Pembayaran');
    expect(find.byType(AdminPaymentsScreen), findsOneWidget);
    expect(find.text('Gak ada pembayaran pending'), findsOneWidget);
  });
}
