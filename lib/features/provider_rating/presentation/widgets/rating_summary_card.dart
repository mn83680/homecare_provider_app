import 'package:flutter/material.dart';

import 'star_rating_row.dart';

class RatingSummaryCard extends StatelessWidget {
  final double average;
  final int totalReviews;

  const RatingSummaryCard({
    super.key,
    required this.average,
    required this.totalReviews,
  });

  @override
  Widget build(BuildContext context) {
    final displayText =
    totalReviews == 0 ? 'N/A' : average.toStringAsFixed(1);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
        child: Column(
          children: [
            Text(
              displayText,
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.indigo,
              ),
            ),
            const SizedBox(height: 8),
            const SizedBox(height: 4),
            StarRatingRow(
              rating: average,
              size: 28,
              fullWidth: true, // 👈 هنا بعرض الكرت/الصفحة
            ),
            const SizedBox(height: 8),
            Text(
              '$totalReviews review${totalReviews == 1 ? '' : 's'}',
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }
}
