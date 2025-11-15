import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../cubit/provider_rating__cubit.dart';
import '../../cubit/provider_rating__state.dart';
import '../../domain/entities/review.dart';
import '../widgets/rating_summary_card.dart';
import '../widgets/rating_breakdown_card.dart';
import '../widgets/reviews_list.dart';

class ProviderRatingPage extends StatefulWidget {
  final int providerId;

  const ProviderRatingPage({super.key, required this.providerId});

  @override
  State<ProviderRatingPage> createState() => _ProviderRatingPageState();
}

class _ProviderRatingPageState extends State<ProviderRatingPage> {
  @override
  void initState() {
    super.initState();
    context.read<ProviderRatingCubit>().loadProviderRating(widget.providerId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Provider Rating'),
      ),
      body: BlocBuilder<ProviderRatingCubit, ProviderRatingState>(
        builder: (context, state) {
          if (state is ProviderRatingLoading ||
              state is ProviderRatingInitial) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is ProviderRatingError) {
            return Center(child: Text('Error: ${state.message}'));
          } else if (state is ProviderRatingLoaded) {
            final avg = state.averageRating;
            final totalReviews = state.totalReviews;
            final breakdown = state.breakdown;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RatingSummaryCard(
                    average: avg,
                    totalReviews: totalReviews,
                  ),
                  const SizedBox(height: 16),
                  RatingBreakdownCard(
                    breakdown: breakdown,
                    totalReviews: totalReviews,
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'All Reviews',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ReviewsList(reviews: state.reviews as List<Review>),
                ],
              ),
            );
          }
          return const SizedBox();
        },
      ),
    );
  }
}
