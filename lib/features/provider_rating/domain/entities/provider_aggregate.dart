class ProviderAggregate {
  final int id;
  final int providerId;
  final double averageRating;
  final int totalReviews;
  final DateTime lastUpdated;

  ProviderAggregate({
    required this.id,
    required this.providerId,
    required this.averageRating,
    required this.totalReviews,
    required this.lastUpdated,
  });
}
