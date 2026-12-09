import 'package:flutter/material.dart';

import '../config/app_theme.dart';
import '../models/shoe.dart';
import '../utils/money_formatter.dart';
import 'pressable_scale.dart';

class ShoeCard extends StatelessWidget {
  final ShoeItem shoe;
  final VoidCallback? onTap;
  final bool showLike;

  const ShoeCard({
    super.key,
    required this.shoe,
    this.onTap,
    this.showLike = false,
  });

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      enabled: onTap != null,
      onTap: onTap,
      child: Semantics(
        label: 'ShoeListTile ${shoe.name}',
        child: Container(
          decoration: cardDecoration(),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 168,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _ShoeImage(shoe: shoe),
                    if (showLike)
                      Positioned(
                        top: 12,
                        right: 12,
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: const BoxDecoration(
                            color: AppColors.paper,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Color(0x1A000000),
                                blurRadius: 8,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.favorite_outline_rounded,
                            color: AppColors.ink,
                            size: 18,
                          ),
                        ),
                      ),
                    if (!shoe.isAvailable)
                      Positioned(
                        bottom: 12,
                        left: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.ink.withValues(alpha: 0.85),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Text(
                            'HABIS',
                            style: TextStyle(
                              color: AppColors.paper,
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      shoe.brand.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      shoe.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.ink,
                        fontSize: 15,
                        height: 1.25,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Ukuran ${shoe.sizes.take(3).join('/')}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.slate,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            formatRupiah(shoe.price),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.ink,
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ),
                        if (shoe.isAvailable)
                          Container(
                            width: 8,
                            height: 8,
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
            ],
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
            color: AppColors.primary.withValues(alpha: 0.6),
            size: 34,
          ),
        ),
      ),
    );
  }
}
