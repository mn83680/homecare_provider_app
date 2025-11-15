import '../../domain/entities/provider_aggregate.dart';

class ProviderAggregateModel extends ProviderAggregate {
  ProviderAggregateModel({
    required super.id,
    required super.providerId,
    required super.averageRating,
    required super.totalReviews,
    required super.lastUpdated,
  });

  factory ProviderAggregateModel.fromJson(Map<String, dynamic> json) {
    return ProviderAggregateModel(
      id: json['id'],
      providerId: json['provider_id'],
      averageRating: (json['average_rating'] ?? 0).toDouble(),
      totalReviews: json['total_reviews'] ?? 0,
      lastUpdated: DateTime.parse(json['last_updated']),
    );
  }
}
