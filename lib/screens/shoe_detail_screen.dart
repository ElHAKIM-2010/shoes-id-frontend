import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/app_theme.dart';
import '../models/shoe.dart';
import '../providers/cart_provider.dart';
import '../utils/money_formatter.dart';
import '../widgets/primary_button.dart';
import '../widgets/quantity_stepper.dart';
import 'admin/admin_shoe_form_screen.dart';

class ShoeDetailScreen extends StatefulWidget {
  final ShoeItem shoe;
  final bool isAdmin;

  const ShoeDetailScreen({super.key, required this.shoe, this.isAdmin = false});

  @override
  State<ShoeDetailScreen> createState() => _ShoeDetailScreenState();
}

class _ShoeDetailScreenState extends State<ShoeDetailScreen> {
  late String _selectedSize;

  @override
  void initState() {
    super.initState();
    _selectedSize = widget.shoe.sizes.isNotEmpty
        ? widget.shoe.sizes.first
        : '42';
  }

  @override
  Widget build(BuildContext context) {
    final shoe = widget.shoe;
    final isAdmin = widget.isAdmin;
    final cart = context.watch<CartProvider?>();
    final quantity = cart?.quantityOf(shoe.id, _selectedSize) ?? 0;

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Detail Sepatu',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        leading: const BackButton(color: AppColors.ink),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_rounded, color: AppColors.ink),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                Stack(
                  children: [
                    AspectRatio(
                      aspectRatio: 1,
                      child: _DetailImage(shoe: shoe),
                    ),
                    Positioned(
                      left: 16,
                      bottom: 16,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.ink,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x30000000),
                              blurRadius: 12,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Text(
                          formatRupiah(shoe.price),
                          style: const TextStyle(
                            color: AppColors.paper,
                            fontSize: 17,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${shoe.brand} • ${shoe.category.toUpperCase()}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.4,
                              ),
                            ),
                          ),
                          _AvailabilityBadge(isAvailable: shoe.isAvailable),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        shoe.name,
                        style: const TextStyle(
                          color: AppColors.ink,
                          fontSize: 28,
                          height: 1.1,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.6,
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Tentang Sepatu',
                        style: TextStyle(
                          color: AppColors.ink,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.2,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        shoe.description ??
                            'Deskripsi sepatu belum ditambahkan.',
                        style: const TextStyle(
                          color: AppColors.slate,
                          fontSize: 14,
                          height: 1.7,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 26),
                      const Text(
                        'Pilih ukuran (EUR)',
                        style: TextStyle(
                          color: AppColors.ink,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.2,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          for (final size in shoe.sizes)
                            GestureDetector(
                              onTap: shoe.isAvailable
                                  ? () => setState(() => _selectedSize = size)
                                  : null,
                              child: Container(
                                width: 60,
                                height: 56,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: _selectedSize == size
                                      ? AppColors.primary
                                      : AppColors.paper,
                                  border: Border.all(
                                    color: _selectedSize == size
                                        ? AppColors.primary
                                        : AppColors.fog,
                                    width: _selectedSize == size ? 1.5 : 1.2,
                                  ),
                                  borderRadius: BorderRadius.circular(14),
                                  boxShadow: _selectedSize == size
                                      ? const [
                                          BoxShadow(
                                            color: Color(0x30FF6B00),
                                            blurRadius: 10,
                                            offset: Offset(0, 4),
                                          ),
                                        ]
                                      : null,
                                ),
                                child: Text(
                                  size,
                                  style: TextStyle(
                                    color: _selectedSize == size
                                        ? AppColors.paper
                                        : AppColors.ink,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: shoe.isAvailable
                                  ? AppColors.success
                                  : AppColors.danger,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              shoe.isAvailable
                                  ? 'Sepatu ini tersedia untuk dibeli.'
                                  : 'Sepatu ini sedang habis.',
                              style: const TextStyle(
                                color: AppColors.ink,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (isAdmin || (cart != null && shoe.isAvailable))
            Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
              decoration: cardDecoration(
                color: AppColors.paper,
                radius: 0,
                border: const Border(
                  top: BorderSide(color: AppColors.fog),
                ),
              ),
              child: isAdmin
                  ? FilledButton.icon(
                      onPressed: () => _editShoe(context),
                      icon: const Icon(Icons.edit_outlined, size: 20),
                      label: const Text('Edit Sepatu'),
                    )
                  : quantity == 0
                  ? PrimaryButton(
                      label: 'Tambah ke keranjang',
                      icon: Icons.add_shopping_cart_rounded,
                      onPressed: () => cart!.add(shoe, _selectedSize),
                    )
                  : Row(
                      children: [
                        Expanded(
                          child: Text(
                            '$quantity sudah di keranjang',
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        QuantityStepper(
                          quantity: quantity,
                          onDecrement: () => cart!.decrement(
                            CartLine(
                              shoe: shoe,
                              size: _selectedSize,
                              quantity: quantity,
                            ),
                          ),
                          onIncrement: () => cart!.increment(
                            CartLine(
                              shoe: shoe,
                              size: _selectedSize,
                              quantity: quantity,
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
        ],
      ),
    );
  }

  Future<void> _editShoe(BuildContext context) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => AdminShoeFormScreen(
          shoe: widget.shoe,
          categories: [widget.shoe.category],
        ),
      ),
    );

    if (changed == true && context.mounted) {
      Navigator.of(context).pop(true);
    }
  }
}

class _AvailabilityBadge extends StatelessWidget {
  final bool isAvailable;

  const _AvailabilityBadge({required this.isAvailable});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: isAvailable
            ? AppColors.success.withValues(alpha: 0.1)
            : AppColors.danger.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isAvailable
              ? AppColors.success.withValues(alpha: 0.3)
              : AppColors.danger.withValues(alpha: 0.3),
        ),
      ),
      child: Text(
        isAvailable ? 'Tersedia' : 'Habis',
        style: TextStyle(
          color: isAvailable ? AppColors.success : AppColors.danger,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _DetailImage extends StatelessWidget {
  final ShoeItem shoe;

  const _DetailImage({required this.shoe});

  @override
  Widget build(BuildContext context) {
    if (shoe.imageUrl != null) {
      return Image.network(
        shoe.imageUrl!,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _placeholder(),
        loadingBuilder: (_, child, progress) =>
            progress == null ? child : _placeholder(),
      );
    }

    return _placeholder();
  }

  Widget _placeholder() {
    return Image.asset(
      'assets/images/shoes.jpg',
      fit: BoxFit.cover,
      excludeFromSemantics: true,
      errorBuilder: (_, _, _) => ColoredBox(
        color: const Color(0xFFF5F5F5),
        child: Center(
          child: Icon(
            Icons.directions_run_rounded,
            color: AppColors.primary.withValues(alpha: 0.6),
            size: 48,
          ),
        ),
      ),
    );
  }
}