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
      appBar: AppBar(title: const Text('Detail Sepatu')),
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
                          color: AppColors.darkBrown,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          formatRupiah(shoe.price),
                          style: const TextStyle(
                            color: AppColors.paper,
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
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
                                color: AppColors.muted,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.2,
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
                          color: AppColors.darkBrown,
                          fontSize: 27,
                          height: 1.12,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.2,
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Row(
                        children: [
                          SizedBox(
                            width: 5,
                            height: 20,
                            child: ColoredBox(color: AppColors.darkBrown),
                          ),
                          SizedBox(width: 10),
                          Text(
                            'Tentang Sepatu',
                            style: TextStyle(
                              color: AppColors.darkBrown,
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        shoe.description ??
                            'Deskripsi sepatu belum ditambahkan.',
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 14,
                          height: 1.6,
                        ),
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'Pilih ukuran (EUR)',
                        style: TextStyle(
                          color: AppColors.darkBrown,
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final size in shoe.sizes)
                            GestureDetector(
                              onTap: shoe.isAvailable
                                  ? () => setState(() => _selectedSize = size)
                                  : null,
                              child: Container(
                                width: 54,
                                height: 46,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: _selectedSize == size
                                      ? AppColors.darkBrown
                                      : AppColors.paper,
                                  border: Border.all(
                                    color: AppColors.darkBrown,
                                    width: _selectedSize == size ? 1.5 : 1,
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  size,
                                  style: TextStyle(
                                    color: _selectedSize == size
                                        ? AppColors.paper
                                        : AppColors.darkBrown,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: shoe.isAvailable
                                  ? AppColors.success
                                  : AppColors.danger,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              shoe.isAvailable
                                  ? 'Sepatu ini tersedia untuk dibeli.'
                                  : 'Sepatu ini sedang habis.',
                              style: const TextStyle(
                                color: AppColors.darkBrown,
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
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
              decoration: const BoxDecoration(
                color: AppColors.paper,
                border: Border(top: BorderSide(color: AppColors.line)),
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
                              color: AppColors.sepatu,
                              fontWeight: FontWeight.w700,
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
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isAvailable
            ? AppColors.success.withValues(alpha: 0.1)
            : AppColors.danger.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        isAvailable ? 'Tersedia' : 'Habis',
        style: TextStyle(
          color: isAvailable ? AppColors.success : AppColors.danger,
          fontSize: 11,
          fontWeight: FontWeight.w700,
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
            color: AppColors.sepatu.withValues(alpha: 0.72),
            size: 48,
          ),
        ),
      ),
    );
  }
}
