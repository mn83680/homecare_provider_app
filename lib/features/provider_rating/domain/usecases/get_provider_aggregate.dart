import '../entities/provider_aggregate.dart';
import '../repository/rating_repository.dart';

class GetProviderAggregateUseCase {
  final RatingRepository repository;

  GetProviderAggregateUseCase(this.repository);

  Future<List<ProviderAggregate>> call({
    required int providerId,
    int page = 1,
    int limit = 1,
  }) {
    return repository.getProviderAggregates(
      providerId: providerId,
      page: page,
      limit: limit,
    );
  }
}
