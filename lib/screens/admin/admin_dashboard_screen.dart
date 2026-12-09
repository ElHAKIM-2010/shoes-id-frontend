import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../config/app_theme.dart';
import '../../models/shoe.dart';
import '../../models/order.dart';
import '../../providers/auth_provider.dart';
import '../../services/api_exception.dart';
import '../../services/shoe_service.dart';
import '../../services/order_service.dart';
import '../../services/payment_service.dart';
import '../../utils/money_formatter.dart';
import '../../widgets/message_state.dart';
import '../../widgets/status_badge.dart';
import 'admin_order_detail_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  final VoidCallback onOpenShoes;
  final VoidCallback onOpenOrders;
  final VoidCallback onOpenPayments;

  const AdminDashboardScreen({
    super.key,
    required this.onOpenShoes,
    required this.onOpenOrders,
    required this.onOpenPayments,
  });

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  late final ShoeService _shoeService;
  late final OrderService _orderService;
  late final PaymentService _paymentService;

  List<ShoeItem> _shoes = [];
  List<Order> _orders = [];
  List<PendingPayment> _payments = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _shoeService = context.read<ShoeService>();
    _orderService = context.read<OrderService>();
    _paymentService = context.read<PaymentService>();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final results = await Future.wait<Object>([
        _shoeService.fetchShoes(),
        _orderService.fetchOrders(),
        _paymentService.fetchPendingPayments(),
      ]);
      if (!mounted) return;

      setState(() {
        _shoes = results[0] as List<ShoeItem>;
        _orders = results[1] as List<Order>;
        _payments = results[2] as List<PendingPayment>;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _errorMessage = error.message);
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final activeOrders = _orders
        .where(
          (order) =>
              order.orderStatus == OrderStatus.waiting ||
              order.orderStatus == OrderStatus.processing ||
              order.orderStatus == OrderStatus.packed ||
              order.orderStatus == OrderStatus.ready ||
              order.orderStatus == OrderStatus.delivering,
        )
        .toList();
    final paidOrders = _orders.where(
      (order) => order.paymentStatus == PaymentStatus.paid,
    );
    final revenue = paidOrders.fold<double>(
      0,
      (total, order) => total + order.totalPrice,
    );

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Ringkasan', style: TextStyle(fontWeight: FontWeight.w900)),
        leading: const BackButton(color: AppColors.ink),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: _loadDashboard,
          child: _isLoading
              ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
              : _errorMessage != null
              ? MessageState(
                  icon: Icons.wifi_off_rounded,
                  title: 'Ringkasan belum bisa dimuat',
                  message: _errorMessage!,
                  actionLabel: 'Coba lagi',
                  onAction: _loadDashboard,
                )
              : ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: AppColors.gradient,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x40FF6B00),
                            blurRadius: 20,
                            offset: Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Halo, ${auth.user?.firstName ?? 'Admin'}.',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.85),
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Selamat menyeduh hari ini.',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 26,
                              height: 1.1,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.6,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            DateFormat(
                              'EEEE, dd MMMM yyyy',
                              'id_ID',
                            ).format(DateTime.now()),
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.8),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _StatCard(
                            label: 'Pesanan aktif',
                            value: '${activeOrders.length}',
                            icon: Icons.local_shipping_outlined,
                            onTap: widget.onOpenOrders,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _StatCard(
                            label: 'Perlu verifikasi',
                            value: '${_payments.length}',
                            icon: Icons.fact_check_outlined,
                            onTap: widget.onOpenPayments,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _StatCard(
                            label: 'Sepatu tersedia',
                            value:
                                '${_shoes.where((shoe) => shoe.isAvailable).length}/${_shoes.length}',
                            icon: Icons.directions_run_outlined,
                            onTap: widget.onOpenShoes,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _StatCard(
                            label: 'Total lunas',
                            value: formatRupiah(revenue),
                            icon: Icons.payments_outlined,
                            onTap: widget.onOpenPayments,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 26),
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Pesanan berjalan',
                            style: TextStyle(
                              color: AppColors.ink,
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: widget.onOpenOrders,
                          child: const Text(
                            'Lihat semua',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (activeOrders.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: cardDecoration(),
                        child: const Center(
                          child: Text(
                            'Belum ada pesanan aktif. Pesanan baru akan muncul di sini.',
                            style: TextStyle(color: AppColors.slate),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )
                    else
                      for (final order in activeOrders.take(5))
                        Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: _DashboardOrderTile(
                            order: order,
                            onTap: () {
                              Navigator.of(context).push<void>(
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      AdminOrderDetailScreen(orderId: order.id),
                                ),
                              );
                            },
                          ),
                        ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final VoidCallback onTap;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: cardDecoration(),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.fog),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: AppColors.primaryDark, size: 22),
              ),
              const SizedBox(height: 14),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  value,
                  style: const TextStyle(
                    color: AppColors.ink,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.slate,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashboardOrderTile extends StatelessWidget {
  final Order order;
  final VoidCallback onTap;

  const _DashboardOrderTile({required this.order, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: cardDecoration(),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.fog),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pesanan #${order.id}',
                      style: const TextStyle(
                        color: AppColors.ink,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${order.orderType.label}, ${formatRupiah(order.totalPrice)}',
                      style: const TextStyle(
                        color: AppColors.slate,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              StatusBadge.order(order.orderStatus),
            ],
          ),
        ),
      ),
    );
  }
}