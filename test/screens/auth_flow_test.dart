import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shoesid/app.dart';
import 'package:shoesid/models/shoe.dart';
import 'package:shoesid/models/order.dart';
import 'package:shoesid/models/user.dart';
import 'package:shoesid/providers/auth_provider.dart';
import 'package:shoesid/providers/cart_provider.dart';
import 'package:shoesid/screens/admin/admin_shell.dart';
import 'package:shoesid/screens/auth/login_screen.dart';
import 'package:shoesid/screens/customer/customer_home_screen.dart';
import 'package:shoesid/screens/customer/customer_shell.dart';
import 'package:shoesid/config/app_theme.dart';
import 'package:shoesid/services/api_client.dart';
import 'package:shoesid/services/auth_service.dart';
import 'package:shoesid/services/shoe_service.dart';
import 'package:shoesid/services/order_service.dart';
import 'package:shoesid/services/payment_service.dart';
import 'package:shoesid/services/session_storage.dart';
import 'package:shoesid/widgets/auth_scaffold.dart';
import 'package:shoesid/widgets/primary_button.dart';
import 'package:shoesid/widgets/pressable_scale.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAuthService extends AuthService {
  final String role;

  _FakeAuthService(SessionStorage session, {this.role = 'customer'})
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
    return AppUser(id: 9, name: 'Admin Shoes.id', email: email, role: role);
  }

  @override
  Future<AppUser> register(String name, String email, String password) async {
    return AppUser(id: 1, name: name, email: email, role: role);
  }
}

class _FakeShoeService extends ShoeService {
  _FakeShoeService(SessionStorage session) : super(ApiClient(session));

  @override
  Future<List<ShoeItem>> fetchShoes() async => [];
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

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  testWidgets('register closes auth route and opens customer home', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    final session = SessionStorage();
    await session.load();
    final auth = AuthProvider(_FakeAuthService(session));
    await auth.restoreSession();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthProvider>.value(value: auth),
          Provider<ShoeService>.value(value: _FakeShoeService(session)),
          ChangeNotifierProvider<CartProvider>(create: (_) => CartProvider()),
          Provider<OrderService>.value(value: _FakeOrderService(session)),
          Provider<PaymentService>.value(value: _FakePaymentService(session)),
        ],
        child: const MaterialApp(home: AuthGate()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);

    await tester.tap(find.text('Daftar'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Customer Baru');
    await tester.enterText(fields.at(1), 'baru@example.com');
    await tester.enterText(fields.at(2), 'rahasia123');
    await tester.enterText(fields.at(3), 'rahasia123');

    await tester.tap(find.text('Daftar sekarang'));
    await tester.pumpAndSettle();

    expect(find.byType(RegisterScreen), findsNothing);
    expect(find.byType(CustomerHomeScreen), findsOneWidget);
    expect(find.textContaining('Customer.'), findsOneWidget);
  });

  testWidgets('admin login opens admin shell', (tester) async {
    tester.view.physicalSize = const Size(800, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    final session = SessionStorage();
    await session.load();
    final auth = AuthProvider(_FakeAuthService(session, role: 'admin'));
    await auth.restoreSession();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthProvider>.value(value: auth),
          Provider<ShoeService>.value(value: _FakeShoeService(session)),
          ChangeNotifierProvider<CartProvider>(create: (_) => CartProvider()),
          Provider<OrderService>.value(value: _FakeOrderService(session)),
          Provider<PaymentService>.value(value: _FakePaymentService(session)),
        ],
        child: const MaterialApp(home: AuthGate()),
      ),
    );
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'admin@example.com');
    await tester.enterText(fields.at(1), 'rahasia123');
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();

    expect(find.byType(AdminShell), findsOneWidget);
    expect(find.byType(CustomerShell), findsNothing);
    expect(find.text('Halo, Admin.'), findsOneWidget);
  });

  testWidgets('auth layout shows the sepatu photo on mobile and desktop', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: AuthScaffold(
          title: 'Selamat datang\nkembali.',
          subtitle: 'Masuk untuk lanjut memesan sepatu favorit kamu.',
          child: const SizedBox(height: 160),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final sepatuPhoto = find.byWidgetPredicate(
      (widget) =>
          widget is Image &&
          widget.image is AssetImage &&
          (widget.image as AssetImage).assetName ==
              'assets/images/shoes.jpg',
    );
    expect(sepatuPhoto, findsOneWidget);
    expect(tester.takeException(), isNull);

    tester.view.physicalSize = const Size(1280, 800);
    await tester.pumpAndSettle();

    expect(sepatuPhoto, findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('primary button scales while pressed and springs back', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Center(
            child: PrimaryButton(label: 'Coba animasi', onPressed: () {}),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final scaleFinder = find.descendant(
      of: find.byType(PressableScale),
      matching: find.byType(AnimatedScale),
    );
    final gesture = await tester.startGesture(
      tester.getCenter(find.text('Coba animasi')),
    );
    await tester.pump();

    expect(tester.widget<AnimatedScale>(scaleFinder).scale, lessThan(1));

    await gesture.up();
    await tester.pumpAndSettle();

    expect(tester.widget<AnimatedScale>(scaleFinder).scale, 1);
  });
}
