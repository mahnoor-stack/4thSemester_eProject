// One place for "what colour / icon is each order status?"
import 'package:bookstore/theme/app_colors.dart';
import 'package:flutter/material.dart';

Color orderStatusColor(String status) {
  switch (status) {
    case 'Processing':
      return AppColors.primaryBlue;
    case 'Shipped':
      return const Color(0xFF8264FF);
    case 'Delivered':
      return AppColors.success;
    case 'Cancelled':
      return AppColors.danger;
    default:
      return AppColors.warning; // Pending
  }
}

IconData orderStatusIcon(String status) {
  switch (status) {
    case 'Processing':
      return Icons.inventory_2_outlined;
    case 'Shipped':
      return Icons.local_shipping_outlined;
    case 'Delivered':
      return Icons.check_circle_outline_rounded;
    case 'Cancelled':
      return Icons.cancel_outlined;
    default:
      return Icons.hourglass_top_rounded; // Pending
  }
}

String orderStatusHelp(String status) {
  switch (status) {
    case 'Processing':
      return 'We are packing your books.';
    case 'Shipped':
      return 'Your order is on its way.';
    case 'Delivered':
      return 'Delivered. Enjoy reading!';
    case 'Cancelled':
      return 'This order was cancelled.';
    default:
      return 'We received your order.';
  }
}
