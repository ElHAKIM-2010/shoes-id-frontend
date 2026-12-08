import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shoesid/config/app_theme.dart';
import 'package:shoesid/models/shoe.dart';
import 'package:shoesid/models/order.dart';
import 'package:shoesid/providers/cart_provider.dart';
import 'package:shoesid/screens/customer/checkout_screen.dart';
import 'package:shoesid/screens/customer/order_detail_screen.dart';
import 'package:shoesid/services/api_client.dart';
import 'package:shoesid/services/order_service.dart';
import 'package:shoesid/services/payment_service.dart';
import 'package:shoesid/services/session_storage.dart';
import 'package:shoesid/widgets/primary_button.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeOrderService extends OrderService {
  final Map<int, ShoeItem> shoes;
  late Order createdOrder;
  String? capturedSize;
  String? capturedRecipientName;
  String? capturedRecipientPhone;
  String? capturedAddress;
  String? capturedNotes;
  String? capturedIdempotencyKey;
  PaymentMethod? capturedPaymentMethod;

  _FakeOrderService(SessionStorage session, this.shoes)
    : super(ApiClient(session));

  @override
  Future<Order> createOrder({
    required OrderType orderType,
    String? recipientName,
    String? recipientPhone,
    String? deliveryAddress,
    required PaymentMethod paymentMethod,
    String? notes,
    required List<OrderInputItem> items,
    String? idempotencyKey,
  }) async {
    capturedSize = items.isEmpty ? null : items.first.size;
    capturedRecipientName = recipientName;
    capturedRecipientPhone = recipientPhone;
    capturedAddress = deliveryAddress;
    capturedNotes = notes;
    capturedPaymentMethod = paymentMethod;
    capturedIdempotencyKey = idempotencyKey;

    final orderItems = items.map((input) {
      final shoe = shoes[input.shoeId]!;
      return OrderItem(
        id: input.shoeId,
        orderId: null,
        shoeId: shoe.id,
        shoeName: shoe.name,
        size: input.size,
        quantity: input.quantity,
        price: shoe.price,
        subtotal: shoe.price * input.quantity,
      );
    }).toList();

    createdOrder = Order(
      id: 77,
      userId: 9,
      orderType: orderType,
      recipientName: recipientName,
      recipientPhone: recipientPhone,
      deliveryAddress: deliveryAddress,
      totalPrice: orderItems.fold<double>(
        0,
        (total, item) => total + item.subtotal,
      ),
      paymentMethod: paymentMethod,
      paymentStatus: PaymentStatus.unpaid,
      paymentProofUrl: null,
      orderStatus: OrderStatus.waiting,
      notes: notes,
      createdAt: DateTime(2026, 11, 28, 10, 30),
      items: orderItems,
    );
    return createdOrder;
  }

  @override
  Future<Order> fetchOrder(int id) async => createdOrder;
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  testWidgets('completes pickup checkout with selected size', (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    final session = SessionStorage();
    await session.load();
    final shoe = ShoeItem(
      id: 1,
      name: 'Nike Air Max',
      description: null,
      price: 16000,
      imageUrl: null,
      category: 'Running',
      isAvailable: true,
      createdAt: null,
    );
    final cart = CartProvider()
      ..add(shoe, '42')
      ..add(shoe, '42');
    final orderService = _FakeOrderService(session, {shoe.id: shoe});

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<CartProvider>.value(value: cart),
          Provider<OrderService>.value(value: orderService),
          Provider<PaymentService>.value(
            value: PaymentService(ApiClient(session)),
          ),
        ],
        child: MaterialApp(theme: AppTheme.light, home: const CheckoutScreen()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ChoiceChip, 'Ambil di Toko'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Titip dibungkus kado');
    await tester.ensureVisible(find.byType(PrimaryButton));
    await tester.tap(find.byType(PrimaryButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(orderService.createdOrder.orderType, OrderType.pickup);
    expect(orderService.capturedSize, '42');
    expect(orderService.capturedNotes, 'Titip dibungkus kado');
    expect(orderService.capturedPaymentMethod, PaymentMethod.qris);
    expect(orderService.capturedIdempotencyKey, isNotNull);
    expect(orderService.capturedIdempotencyKey!.length, 32);
    expect(cart.isEmpty, isTrue);
    expect(find.text('Pesanan masuk!'), findsOneWidget);

    await tester.tap(find.text('Lihat pesanan'));
    await tester.pumpAndSettle();

    expect(find.byType(OrderDetailScreen), findsOneWidget);
    expect(find.widgetWithText(AppBar, 'Pesanan #77'), findsOneWidget);
    expect(find.text('Rincian pesanan'), findsOneWidget);
  });

  testWidgets('validates and sends delivery address details', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    final session = SessionStorage();
    await session.load();
    final shoe = ShoeItem(
      id: 1,
      name: 'Nike Air Max',
      description: null,
      price: 16000,
      imageUrl: null,
      category: 'Running',
      isAvailable: true,
      createdAt: null,
    );
    final cart = CartProvider()..add(shoe, '42');
    final orderService = _FakeOrderService(session, {shoe.id: shoe});

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<CartProvider>.value(value: cart),
          Provider<OrderService>.value(value: orderService),
          Provider<PaymentService>.value(
            value: PaymentService(ApiClient(session)),
          ),
        ],
        child: MaterialApp(theme: AppTheme.light, home: const CheckoutScreen()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ChoiceChip, 'Diantar'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byType(PrimaryButton));
    await tester.tap(find.byType(PrimaryButton));
    await tester.pumpAndSettle();

    expect(find.text('Nama penerima wajib diisi'), findsOneWidget);
    expect(find.text('Nomor HP penerima wajib diisi'), findsOneWidget);
    expect(find.text('Alamat pengiriman wajib diisi'), findsOneWidget);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Budi');
    await tester.enterText(fields.at(1), '081234567890');
    await tester.enterText(fields.at(2), 'Jl. Merdeka No. 10, Bandung');
    await tester.enterText(fields.at(3), 'Titip satpam');
    await tester.ensureVisible(find.byType(PrimaryButton));
    await tester.tap(find.byType(PrimaryButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(orderService.createdOrder.orderType, OrderType.delivery);
    expect(orderService.capturedRecipientName, 'Budi');
    expect(orderService.capturedRecipientPhone, '081234567890');
    expect(orderService.capturedAddress, 'Jl. Merdeka No. 10, Bandung');
    expect(orderService.capturedNotes, 'Titip satpam');
    expect(find.text('Pesanan masuk!'), findsOneWidget);

    await tester.tap(find.text('Lihat pesanan'));
    await tester.pumpAndSettle();

    expect(find.text('Pengiriman'), findsOneWidget);
    expect(find.text('Jl. Merdeka No. 10, Bandung'), findsOneWidget);
  });
}
