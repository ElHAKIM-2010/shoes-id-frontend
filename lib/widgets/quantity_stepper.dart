import 'package:flutter/material.dart';

import '../config/app_theme.dart';
import 'pressable_scale.dart';

class QuantityStepper extends StatelessWidget {
  final int quantity;
  final VoidCallback? onDecrement;
  final VoidCallback? onIncrement;

  const QuantityStepper({
    super.key,
    required this.quantity,
    required this.onDecrement,
    required this.onIncrement,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.ash,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          PressableScale(
            enabled: onDecrement != null,
            child: IconButton(
              tooltip: 'Kurangi jumlah',
              onPressed: onDecrement,
              icon: const Icon(Icons.remove_rounded, size: 18),
              color: AppColors.ink,
            ),
          ),
          SizedBox(
            width: 26,
            child: Text(
              '$quantity',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.ink,
                fontWeight: FontWeight.w900,
                fontSize: 15,
              ),
            ),
          ),
          PressableScale(
            enabled: onIncrement != null,
            child: IconButton(
              tooltip: 'Tambah jumlah',
              onPressed: onIncrement,
              icon: const Icon(Icons.add_rounded, size: 18),
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}