import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/app_theme.dart';
import '../../models/order.dart';
import '../../providers/cart_provider.dart';
import '../../services/api_exception.dart';
import '../../services/order_service.dart';
import '../../utils/money_formatter.dart';
import '../../widgets/primary_button.dart';
import 'order_detail_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _recipientNameController = TextEditingController();
  final _recipientPhoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _notesController = TextEditingController();

  final String _idempotencyKey = _createIdempotencyKey();

  OrderType _orderType = OrderType.pickup;
  PaymentMethod _paymentMethod = PaymentMethod.qris;
  bool _isSubmitting = false;
  String? _errorMessage;

  static String _createIdempotencyKey() {
    final random = Random.secure();
    return List.generate(
      32,
      (_) => random.nextInt(16).toRadixString(16),
    ).join();
  }

  @override
  void dispose() {
    _recipientNameController.dispose();
    _recipientPhoneController.dispose();
    _addressController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final cart = context.read<CartProvider>();
    if (cart.isEmpty) {
      setState(() => _errorMessage = 'Keranjang kosong nih.');
      return;
    }

    if (!(_formKey.currentState?.validate() ?? false)) return;

    FocusScope.of(context).unfocus();
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      final order = await context.read<OrderService>().createOrder(
        orderType: _orderType,
        recipientName: _orderType == OrderType.delivery
            ? _recipientNameController.text
            : null,
        recipientPhone: _orderType == OrderType.delivery
            ? _recipientPhoneController.text
            : null,
        deliveryAddress: _orderType == OrderType.delivery
            ? _addressController.text
            : null,
        paymentMethod: _paymentMethod,
        notes: _notesController.text,
        idempotencyKey: _idempotencyKey,
        items: cart.lines
            .map(
              (line) => OrderInputItem(
                shoeId: line.shoe.id,
                size: line.size,
                quantity: line.quantity,
              ),
            )
            .toList(),
      );

      if (!mounted) return;
      cart.clear();

      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          backgroundColor: AppColors.paper,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          icon: const Icon(
            Icons.check_circle_outline_rounded,
            color: AppColors.success,
            size: 46,
          ),
          title: const Text(
            'Pesanan masuk!',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          content: Text(
            'Order #${order.id} udah masuk. Lanjut bayar dan tunggu diproses ya.',
            style: const TextStyle(
              color: AppColors.slate,
              fontSize: 14,
            ),
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Lihat pesanan'),
            ),
          ],
        ),
      );

      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => OrderDetailScreen(orderId: order.id),
        ),
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _errorMessage = error.message);
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Checkout',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        leading: const BackButton(color: AppColors.ink),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            children: [
              if (_errorMessage != null) ...[
                _ErrorBanner(message: _errorMessage!),
                const SizedBox(height: 16),
              ],
              _SectionCard(
                title: 'RINGKASAN PESANAN',
                child: Column(
                  children: [
                    for (final line in cart.lines)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.asset(
                                'assets/images/shoes.jpg',
                                width: 48,
                                height: 48,
                                fit: BoxFit.cover,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${line.shoe.name} (ukuran ${line.size})',
                                    style: const TextStyle(
                                      color: AppColors.ink,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${line.quantity}x ${formatRupiah(line.shoe.price)}',
                                    style: const TextStyle(
                                      color: AppColors.slate,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              formatRupiah(line.subtotal),
                              style: const TextStyle(
                                color: AppColors.ink,
                                fontWeight: FontWeight.w800,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    const Divider(height: 24),
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Total',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                        ),
                        Text(
                          formatRupiah(cart.subtotal),
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _SectionCard(
                title: '01 · Cara terima barang',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 10,
                      children: [
                        for (final type in OrderType.values)
                          ChoiceChip(
                            avatar: Icon(
                              switch (type) {
                                OrderType.pickup => Icons.storefront_outlined,
                                OrderType.delivery =>
                                    Icons.local_shipping_outlined,
                              },
                              size: 18,
                              color: _orderType == type
                                  ? AppColors.paper
                                  : AppColors.ink,
                            ),
                            label: Text(
                              type.label,
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: _orderType == type
                                    ? AppColors.paper
                                    : AppColors.ink,
                              ),
                            ),
                            selected: _orderType == type,
                            onSelected: _isSubmitting
                                ? null
                                : (_) => setState(() => _orderType = type),
                          ),
                      ],
                    ),
                    if (_orderType == OrderType.delivery) ...[
                      const SizedBox(height: 18),
                      _InputField(
                        controller: _recipientNameController,
                        label: 'Nama penerima',
                        hint: 'Nama orang yang menerima pesanan',
                        icon: Icons.person_outline_rounded,
                        validator: (value) {
                          final text = value?.trim() ?? '';
                          if (text.isEmpty) {
                            return 'Nama penerima wajib diisi';
                          }
                          if (text.length > 100) {
                            return 'Nama penerima maksimal 100 karakter';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      _InputField(
                        controller: _recipientPhoneController,
                        label: 'Nomor HP/WA penerima',
                        hint: 'Contoh: 081234567890',
                        icon: Icons.phone_outlined,
                        keyboardType: TextInputType.phone,
                        validator: (value) {
                          final text = value?.trim() ?? '';
                          if (text.isEmpty) {
                            return 'Nomor HP penerima wajib diisi';
                          }
                          if (text.length > 30) {
                            return 'Nomor HP maksimal 30 karakter';
                          }
                          if (!RegExp(r'^[0-9+()\-\s]+$').hasMatch(text)) {
                            return 'Nomor HP hanya boleh berisi angka dan simbol +()-';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      _InputField(
                        controller: _addressController,
                        label: 'Alamat pengiriman',
                        hint:
                            'Nama jalan, nomor rumah, RT/RW, kelurahan, kota',
                        icon: Icons.home_outlined,
                        maxLines: 3,
                        validator: (value) {
                          final text = value?.trim() ?? '';
                          if (text.isEmpty) {
                            return 'Alamat pengiriman wajib diisi';
                          }
                          if (text.length > 500) {
                            return 'Alamat maksimal 500 karakter';
                          }
                          return null;
                        },
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _SectionCard(
                title: '02 · Pembayaran',
                child: Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final method in PaymentMethod.values)
                      ChoiceChip(
                        avatar: Icon(_paymentIcon(method), size: 18),
                        label: Text(
                          method.label,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: _paymentMethod == method
                                ? AppColors.paper
                                : AppColors.ink,
                          ),
                        ),
                        selected: _paymentMethod == method,
                        onSelected: _isSubmitting
                            ? null
                            : (_) => setState(() => _paymentMethod = method),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _SectionCard(
                title: '03 · Catatan',
                child: _InputField(
                  controller: _notesController,
                  label: 'Catatan tambahan',
                  hint: 'Contoh: kurang manis atau tanpa es',
                  icon: Icons.notes_rounded,
                  maxLines: 3,
                ),
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                label: 'Pesan sekarang',
                icon: Icons.check_rounded,
                isLoading: _isSubmitting,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _paymentIcon(PaymentMethod method) {
    return switch (method) {
      PaymentMethod.cash => Icons.payments_outlined,
      PaymentMethod.qris => Icons.qr_code_rounded,
      PaymentMethod.transfer => Icons.account_balance_outlined,
    };
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;

  const _SectionCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AppColors.ink,
              fontSize: 15,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _InputField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final int? maxLines;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;

  const _InputField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    this.maxLines,
    this.keyboardType,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines ?? 1,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: AppColors.primary),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String message;

  const _ErrorBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.danger.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.danger.withValues(alpha: 0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: AppColors.danger,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: AppColors.danger,
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}