// lib/features/provider_rating/data/repositories/rating_repository_impl.dart
import '../../domain/entities/review.dart';
import '../../domain/entities/provider_aggregate.dart';
import '../../domain/repository/rating_repository.dart';
import '../datasource/rating_remote_data_source.dart';
import '../models/provider_aggregate_model.dart';
import '../models/review_model.dart';

class RatingRepositoryImpl implements RatingRepository {
  final RatingRemoteDataSource remoteDataSource;

  RatingRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<Review>> getReviews({
    required int providerId,
    int page = 1,
    int limit = 50,
  }) async {
    final List<ReviewModel> models =
    await remoteDataSource.getProviderReviews(
      providerId: providerId,
      page: page,
      limit: limit,
    );

    // upcast من ReviewModel إلى Review
    return List<Review>.from(models);
  }

  @override
  Future<List<ProviderAggregate>> getProviderAggregates({
    required int providerId,
    int page = 1,
    int limit = 1,
  }) async {
    final List<ProviderAggregateModel> models =
    await remoteDataSource.getProviderAggregates(
      providerId: providerId,
      page: page,
      limit: limit,
    );

    // upcast من ProviderAggregateModel إلى ProviderAggregate
    return List<ProviderAggregate>.from(models);
  }
}
