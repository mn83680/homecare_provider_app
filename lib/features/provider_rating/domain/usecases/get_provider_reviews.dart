import '../entities/review.dart';
import '../repository/rating_repository.dart';

class GetProviderReviewsUseCase {
  final RatingRepository repository;

  GetProviderReviewsUseCase(this.repository);

  Future<List<Review>> call({
    required int providerId,
    int page = 1,
    int limit = 50,
  }) {
    return repository.getReviews(
      providerId: providerId,
      page: page,
      limit: limit,
    );
  }
}
