import 'package:flutter/material.dart';

import '../config/app_theme.dart';
import '../models/order.dart';

class StatusBadge extends StatelessWidget {
  final String label;
  final Color color;
  final IconData icon;

  const StatusBadge({
    super.key,
    required this.label,
    required this.color,
    required this.icon,
  });

  factory StatusBadge.order(OrderStatus status) {
    return StatusBadge(
      label: status.label,
      color: switch (status) {
        OrderStatus.waiting => AppColors.warn,
        OrderStatus.processing => AppColors.primary,
        OrderStatus.packed => AppColors.warn,
        OrderStatus.ready => AppColors.success,
        OrderStatus.delivering => AppColors.primary,
        OrderStatus.completed => AppColors.success,
        OrderStatus.cancelled => AppColors.danger,
      },
      icon: switch (status) {
        OrderStatus.waiting => Icons.schedule_rounded,
        OrderStatus.processing => Icons.directions_run_outlined,
        OrderStatus.packed => Icons.inventory_2_outlined,
        OrderStatus.ready => Icons.storefront_outlined,
        OrderStatus.delivering => Icons.local_shipping_outlined,
        OrderStatus.completed => Icons.check_circle_outline_rounded,
        OrderStatus.cancelled => Icons.cancel_outlined,
      },
    );
  }

  factory StatusBadge.payment(PaymentStatus status) {
    return StatusBadge(
      label: status.label,
      color: switch (status) {
        PaymentStatus.unpaid => AppColors.warn,
        PaymentStatus.pending => AppColors.primary,
        PaymentStatus.paid => AppColors.success,
        PaymentStatus.rejected => AppColors.danger,
      },
      icon: switch (status) {
        PaymentStatus.unpaid => Icons.schedule_rounded,
        PaymentStatus.pending => Icons.hourglass_top_rounded,
        PaymentStatus.paid => Icons.check_circle_outline_rounded,
        PaymentStatus.rejected => Icons.cancel_outlined,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}