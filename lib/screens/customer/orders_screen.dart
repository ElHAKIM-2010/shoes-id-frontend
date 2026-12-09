import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../config/app_theme.dart';
import '../../models/order.dart';
import '../../services/api_exception.dart';
import '../../services/order_service.dart';
import '../../utils/money_formatter.dart';
import '../../widgets/message_state.dart';
import '../../widgets/status_badge.dart';
import 'order_detail_screen.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  static const _pageSize = 20;

  late final OrderService _orderService;

  List<Order> _orders = [];
  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _hasMore = false;
  int _page = 1;
  int _requestId = 0;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _orderService = context.read<OrderService>();
    _loadOrders();
  }

  Future<void> _loadOrders({bool reset = true}) async {
    final requestId = ++_requestId;
    final targetPage = reset ? 1 : _page + 1;

    setState(() {
      if (reset) {
        _isLoading = true;
      } else {
        _isLoadingMore = true;
      }
      _errorMessage = null;
    });

    try {
      final result = await _orderService.fetchOrdersPage(
        page: targetPage,
        limit: _pageSize,
      );
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _orders = reset ? result.orders : [..._orders, ...result.orders];
        _page = result.page;
        _hasMore = result.hasMore;
      });
    } on ApiException catch (error) {
      if (!mounted || requestId != _requestId) return;
      if (reset) {
        setState(() => _errorMessage = error.message);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error.message),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    } finally {
      if (mounted && requestId == _requestId) {
        setState(() {
          _isLoading = false;
          _isLoadingMore = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Pesanan saya', style: TextStyle(fontWeight: FontWeight.w900)),
        leading: const BackButton(color: AppColors.ink),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: _loadOrders,
          child: _isLoading
              ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
              : _errorMessage != null
              ? MessageState(
                  icon: Icons.wifi_off_rounded,
                  title: 'Pesanan belum bisa dimuat',
                  message: _errorMessage!,
                  actionLabel: 'Coba lagi',
                  onAction: _loadOrders,
                )
              : _orders.isEmpty
              ? MessageState(
                  icon: Icons.receipt_long_outlined,
                  title: 'Belum ada pesanan',
                  message: 'Pesanan yang kamu buat akan muncul di sini.',
                  actionLabel: 'Muat ulang',
                  onAction: _loadOrders,
                )
              : ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                  itemCount: _orders.length + (_hasMore ? 1 : 0),
                  separatorBuilder: (_, _) => const SizedBox(height: 14),
                  itemBuilder: (context, index) {
                    if (index >= _orders.length) {
                      return OutlinedButton.icon(
                        onPressed: _isLoadingMore
                            ? null
                            : () => _loadOrders(reset: false),
                        icon: _isLoadingMore
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.expand_more_rounded),
                        label: Text(
                          _isLoadingMore ? 'Memuat...' : 'Muat lebih banyak',
                        ),
                      );
                    }

                    final order = _orders[index];
                    return _OrderTile(
                      order: order,
                      onTap: () {
                        Navigator.of(context).push<void>(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                OrderDetailScreen(orderId: order.id),
                          ),
                        );
                      },
                    );
                  },
                ),
        ),
      ),
    );
  }
}

class _OrderTile extends StatelessWidget {
  final Order order;
  final VoidCallback onTap;

  const _OrderTile({required this.order, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: cardDecoration(),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.fog),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Pesanan #${order.id}',
                      style: const TextStyle(
                        color: AppColors.ink,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Text(
                    formatRupiah(order.totalPrice),
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                DateFormat(
                  'dd MMM yyyy, HH:mm',
                  'id_ID',
                ).format(order.createdAt),
                style: const TextStyle(color: AppColors.slate, fontSize: 12),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  StatusBadge.order(order.orderStatus),
                  StatusBadge.payment(order.paymentStatus),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}