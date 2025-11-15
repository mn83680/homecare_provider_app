// lib/features/provider_rating/domain/repository/rating_repository.dart
import '../entities/provider_aggregate.dart';
import '../entities/review.dart';

abstract class RatingRepository {
  Future<List<Review>> getReviews({
    required int providerId,
    int page,
    int limit,
  });

  Future<List<ProviderAggregate>> getProviderAggregates({
    required int providerId,
    int page,
    int limit,
  });
}
