// lib/features/provider_rating/presentation/cubit/provider_rating_cubit.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:homeprovider/features/provider_rating/cubit/provider_rating__state.dart';

import '../domain/entities/review.dart';
import '../domain/entities/provider_aggregate.dart';
import '../domain/usecases/get_provider_aggregate.dart';
import '../domain/usecases/get_provider_reviews.dart';

class ProviderRatingCubit extends Cubit<ProviderRatingState> {
  final GetProviderReviewsUseCase getProviderReviewsUseCase;
  final GetProviderAggregateUseCase getProviderAggregateUseCase;

  ProviderRatingCubit({
    required this.getProviderReviewsUseCase,
    required this.getProviderAggregateUseCase,
  }) : super(ProviderRatingInitial());

  Future<void> loadProviderRating(int providerId) async {
    emit(ProviderRatingLoading());
    try {
      final reviewsFuture = getProviderReviewsUseCase(
        providerId: providerId,
        page: 1,
        limit: 50,
      );
      final aggregatesFuture = getProviderAggregateUseCase(
        providerId: providerId,
        page: 1,
        limit: 1,
      );

      final results = await Future.wait([
        reviewsFuture,
        aggregatesFuture,
      ]);

      final List<Review> reviews = results[0] as List<Review>;
      final List<ProviderAggregate> aggregates =
      results[1] as List<ProviderAggregate>;

      final aggregate = aggregates.isNotEmpty ? aggregates.first : null;

      final Map<int, int> breakdown = {5: 0, 4: 0, 3: 0, 2: 0, 1: 0};
      for (final r in reviews) {
        breakdown[r.rating] = (breakdown[r.rating] ?? 0) + 1;
      }

      emit(ProviderRatingLoaded(
        aggregate: aggregate,
        reviews: reviews,
        breakdown: breakdown,
      ));
    } catch (e) {
      emit(ProviderRatingError(e.toString()));
    }
  }
}
