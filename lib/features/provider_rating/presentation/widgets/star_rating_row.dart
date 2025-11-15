import 'package:flutter/material.dart';

class StarRatingRow extends StatelessWidget {
  final double rating;
  final double size;
  final bool fullWidth;

  const StarRatingRow({
    super.key,
    required this.rating,
    this.size = 20,
    this.fullWidth = false,
  });

  @override
  Widget build(BuildContext context) {
    final fullStars = rating.floor().clamp(0, 5);

    final row = Row(
      mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment:
      fullWidth ? MainAxisAlignment.center : MainAxisAlignment.start,
      children: List.generate(5, (index) {
        if (index < fullStars) {
          return Icon(Icons.star, size: size, color: Colors.amber);
        } else {
          return Icon(Icons.star_border, size: size, color: Colors.grey);
        }
      }),
    );

    if (fullWidth) {
      // للتأكيد على أنّه بعرض الكرت/الشاشة
      return SizedBox(width: double.infinity, child: row);
    }
    return row;
  }
}
