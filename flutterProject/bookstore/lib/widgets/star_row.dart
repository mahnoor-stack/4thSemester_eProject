// Shows e.g. ★★★★☆ for a rating like 4.3. Used on Book Detail and in reviews.
import 'package:bookstore/theme/app_colors.dart';
import 'package:flutter/material.dart';

class StarRow extends StatelessWidget {
  final double rating; // 0 - 5
  final double size;

  const StarRow({super.key, required this.rating, this.size = 18});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        IconData icon;
        if (rating >= i + 1) {
          icon = Icons.star_rounded;
        } else if (rating >= i + 0.5) {
          icon = Icons.star_half_rounded;
        } else {
          icon = Icons.star_outline_rounded;
        }
        return Icon(icon, size: size, color: AppColors.warning);
      }),
    );
  }
}
