import 'package:flutter/material.dart';

class RatingBreakdownCard extends StatelessWidget {
  final Map<int, int> breakdown;
  final int totalReviews;

  const RatingBreakdownCard({
    super.key,
    required this.breakdown,
    required this.totalReviews,
  });

  double _ratio(int rating) {
    if (totalReviews == 0) return 0;
    return (breakdown[rating] ?? 0) / totalReviews;
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Rating Breakdown',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            for (int rating = 5; rating >= 1; rating--) ...[
              Row(
                children: [
                  SizedBox(
                    width: 32,
                    child: Text('$rating ★'),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: _ratio(rating),
                        minHeight: 6,
                        backgroundColor: Colors.grey.shade200,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 24,
                    child: Text(
                      '${breakdown[rating] ?? 0}',
                      textAlign: TextAlign.right,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    );
  }
}
