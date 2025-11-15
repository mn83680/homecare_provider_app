import 'package:flutter/material.dart';

import '../../domain/entities/review.dart';
import 'review_card.dart';

class ReviewsList extends StatelessWidget {
  final List<Review> reviews;

  const ReviewsList({super.key, required this.reviews});

  @override
  Widget build(BuildContext context) {
    if (reviews.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Text('No reviews yet.'),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: reviews.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final r = reviews[index];
        return ReviewCard(review: r);
      },
    );
  }
}
