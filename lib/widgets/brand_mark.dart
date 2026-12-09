import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../config/app_theme.dart';

class BrandMark extends StatelessWidget {
  final bool showName;
  final double iconSize;
  final bool onDark;

  const BrandMark({
    super.key,
    this.showName = true,
    this.iconSize = 42,
    this.onDark = false,
  });

  @override
  Widget build(BuildContext context) {
    final nameColor = onDark ? Colors.white : AppColors.ink;
    final taglineColor = onDark
        ? const Color(0xFFFECDA8)
        : AppColors.slate;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: iconSize,
          height: iconSize,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: AppColors.gradient,
            borderRadius: BorderRadius.circular(iconSize * 0.3),
            boxShadow: const [
              BoxShadow(
                color: Color(0x40FF6B00),
                blurRadius: 12,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: SvgPicture.asset(
            'assets/images/nike_swoosh.svg',
            width: iconSize * 0.68,
            height: iconSize * 0.68,
            fit: BoxFit.contain,
            colorFilter: const ColorFilter.mode(
              Colors.white,
              BlendMode.srcIn,
            ),
          ),
        ),
        if (showName) ...[
          SizedBox(width: iconSize * 0.26),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Shoes.id',
                style: TextStyle(
                  color: nameColor,
                  fontSize: iconSize * 0.44,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.8,
                ),
              ),
              Text(
                'Sneakers Nike pilihan',
                style: TextStyle(
                  color: taglineColor,
                  fontSize: iconSize * 0.25,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}