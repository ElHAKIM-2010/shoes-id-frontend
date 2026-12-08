import 'package:flutter/material.dart';

import '../config/app_theme.dart';
import '../models/shoe.dart';
import '../utils/money_formatter.dart';
import 'pressable_scale.dart';

class ShoeCard extends StatelessWidget {
  final ShoeItem shoe;
  final VoidCallback? onTap;

  const ShoeCard({super.key, required this.shoe, this.onTap});

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      enabled: onTap != null,
      child: Material(
        color: AppColors.paper,
        elevation: 0,
        shadowColor: AppColors.darkBrown.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.line),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  flex: 5,
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(7),
                    ),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        _ShoeImage(shoe: shoe),
                        if (!shoe.isAvailable)
                          Align(
                            alignment: Alignment.topRight,
                            child: Container(
                              margin: const EdgeInsets.all(9),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.darkBrown.withValues(
                                  alpha: 0.86,
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'Habis',
                                style: TextStyle(
                                  color: AppColors.paper,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  flex: 6,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 11, 12, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          shoe.category.toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.caramel,
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          shoe.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.darkBrown,
                            fontSize: 15,
                            height: 1.2,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.1,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Ukuran ${shoe.sizes.take(3).join('/')}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.muted,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Spacer(),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                formatRupiah(shoe.price),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppColors.sepatu,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.3,
                                ),
                              ),
                            ),
                            if (shoe.isAvailable)
                              Container(
                                width: 7,
                                height: 7,
                                decoration: const BoxDecoration(
                                  color: AppColors.success,
                                  shape: BoxShape.circle,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ShoeImage extends StatelessWidget {
  final ShoeItem shoe;

  const _ShoeImage({required this.shoe});

  @override
  Widget build(BuildContext context) {
    if (shoe.imageUrl == null) {
      return _ShoePlaceholder();
    }

    return Image.network(
      shoe.imageUrl!,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => _ShoePlaceholder(),
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return _ShoePlaceholder();
      },
    );
  }
}

class _ShoePlaceholder extends StatelessWidget {
  const _ShoePlaceholder();

  @override
  Widget build(BuildContext context) {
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
            size: 34,
          ),
        ),
      ),
    );
  }
}
