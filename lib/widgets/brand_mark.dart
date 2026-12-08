import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../config/app_theme.dart';

class BrandMark extends StatelessWidget {
  final bool showName;
  final double iconSize;

  const BrandMark({super.key, this.showName = true, this.iconSize = 42});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: iconSize,
          height: iconSize,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xFF000000),
            borderRadius: BorderRadius.circular(iconSize * 0.3),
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
                  color: AppColors.darkBrown,
                  fontSize: iconSize * 0.42,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.6,
                ),
              ),
              Text(
                'Sneakers Nike pilihan',
                style: TextStyle(
                  color: AppColors.mocha,
                  fontSize: iconSize * 0.25,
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
