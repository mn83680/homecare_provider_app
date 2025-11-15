// lib/features/provider_rating/data/models/review_model.dart
import '../../domain/entities/review.dart';

class ReviewModel extends Review {
  ReviewModel({
    required super.id,
    required super.customerId,
    required super.rating,
    required super.reviewText,
    required super.providerId,
    required super.requestId,
    super.sentimentScore,
    super.sentiment,
    required super.isVisible,
    required super.createdAt,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: json['id'],
      customerId: json['customer_id'],
      rating: json['rating'],
      reviewText: json['review_text'],
      providerId: json['provider_id'],
      requestId: json['request_id'],
      sentimentScore: json['sentiment_score'] != null
          ? (json['sentiment_score'] as num).toDouble()
          : null,
      sentiment: json['sentiment'],
      isVisible: json['is_visible'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}
